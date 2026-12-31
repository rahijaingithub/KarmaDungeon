class_name Main
extends Node
## The game's root (TECHNICAL_DESIGN.md 2.5 "Router", 2.7). Moves between the flat
## screens, the walking view and each mode's own view, with fades (REQ-DUN-15).
## Scenes ask Session to change the run; Main only decides what shows next.

static var settings: Dictionary = {}
static var instance: Main
static var from_hub := false        # opened from the build-step pages

var t: Tables
var map: LayoutMap
var ui: CanvasLayer
var top: CanvasLayer
var fade_rect: ColorRect
var screen: Control
var overlay: Control
var world: WorldView
var hud: Hud
var mode_node: Node
var backdrop: Node3D
var audio: AudioHub
var big_map: MapView
var pending_card: Array = []   # cards to show one after another
var speed: SpeedWatch


static func clock_text(seconds: int) -> String:
	return "%d:%02d" % [int(seconds / 60.0), seconds % 60]


static func is_full_screen() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN


## Asks for full screen or a window. On the web the browser may say no: it allows full
## screen only right after a key or a click, never after a controller button (owner,
## 2026-12-18: "Pressing Full Screen button from controller is not working"). The
## setting keeps what was asked; the title page's box shows what really happened.
static func set_full_screen(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
	change_setting("full_screen", on)


## Settings are kept for the computer, not for each child (REQ-SAVE-09).
static func change_setting(key: String, value: Variant) -> void:
	settings[key] = value
	SaveStore.save_settings(settings)
	if instance != null and instance.audio != null:
		instance.audio.apply(settings)


func _ready() -> void:
	# The link opens the game. While the game is being built, its build-step pages
	# open with "?dev" at the end of the link.
	if OS.has_feature("web") and not from_hub:
		# Ask for a word, not true/false: the browser hands true/false back as a number,
		# and comparing a number with true stopped the game before the title (owner,
		# 2026-12-05: it did not open on Brave).
		var dev := str(JavaScriptBridge.eval(
				"new URLSearchParams(location.search).has('dev') ? 'yes' : 'no'", true))
		if dev == "yes":
			get_tree().change_scene_to_file.call_deferred("res://screens/hub.tscn")
			return
	instance = self
	StartWatch.mark("ready")
	if OS.is_debug_build():
		add_child(StartWatch.new())
	# Ask the browser once to keep this site's data (TECHNICAL_DESIGN.md 4.6). It lowers
	# the risk of the browser clearing saved characters by itself; it cannot stop a
	# person clearing them.
	if OS.has_feature("web"):
		JavaScriptBridge.eval(
				"if (navigator.storage && navigator.storage.persist) { navigator.storage.persist(); } 0", true)
		# One tab saves; a save the browser did not keep is told (web test, 9 Dec).
		WebGuard.start()
		add_child(WebGuard.new())
	t = Game.tables()
	StartWatch.mark("tables")
	Controls.setup()
	# A controller plugged in later gets its own buttons too (owner, 2026-12-18). A
	# method, not a lambda: a lambda left on the Input signal crashed the game as it
	# quit (GitHub's Mac start check, 19 Dec).
	Input.joy_connection_changed.connect(_on_joy_changed)
	if SaveStore.root == "user://karma_dungeon":
		SaveStore.move_old_saves()
	# A window too small makes the words unreadable (wide test, 9 Dec: 640 x 360).
	if not OS.has_feature("web"):
		var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
		var least: Array = tuning.get("window_min_size", {}).get("value", [800, 450])
		get_window().min_size = Vector2i(int(least[0]), int(least[1]))
	settings = SaveStore.load_settings()
	Look.level = clampi(int(settings.get("look_level", 0)), 0, 2)
	audio = AudioHub.new()
	add_child(audio)
	audio.apply(settings)
	audio.unpack_title_song()
	StartWatch.mark("audio")
	ui = CanvasLayer.new()
	ui.layer = 1
	add_child(ui)
	top = CanvasLayer.new()
	top.layer = 10
	add_child(top)
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0.05, 0.04, 0.12, 0.0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(fade_rect)
	speed = SpeedWatch.new()
	add_child(speed)
	map = LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	StartWatch.mark("map")
	Session.ensure_loaded()
	StartWatch.mark("saves")
	if bool(settings.get("full_screen", false)) and not OS.has_feature("web"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	get_viewport().gui_focus_changed.connect(func(_c: Control) -> void: Sound.play("ui_move"))
	# The log book for test play: "?log" on the link, "--log" for the exe (owner, 2026-12-18).
	if PlayLog.wanted():
		add_child(PlayLog.new())
	show_title()


func _on_joy_changed(_dev: int, _on: bool) -> void:
	Controls.apply_pads()


# ---------- fades and screens ----------

func fade(then: Callable) -> void:
	var tw := create_tween()
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	speed.pause(true)
	Sound.play("view_change")
	tw.tween_property(fade_rect, "color:a", 1.0, 0.35)
	tw.tween_callback(then)
	tw.tween_property(fade_rect, "color:a", 0.0, 0.35)
	tw.tween_callback(func() -> void:
		fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		speed.pause(false))


func set_screen(s: Control) -> void:
	if screen != null:
		screen.queue_free()
	screen = s
	if backdrop != null:
		backdrop.resting = not (s is TitleScreen)
	ScreenBase.live_view = s != null and backdrop != null and backdrop.visible
	if s != null:
		ui.add_child(s)


func clear_world() -> void:
	if world != null:
		world.queue_free()
		world = null
	if hud != null:
		hud.queue_free()
		hud = null
	if mode_node != null:
		mode_node.queue_free()
		mode_node = null
	if overlay != null:
		overlay.queue_free()
		overlay = null
	if big_map != null:
		big_map.queue_free()
		big_map = null
	Session.position_source = Callable()
	# Leaving the dungeon by any way (Stop on a rope bridge too) ends the bridge's
	# lowered music and the run's Kevalgyan layer (sound test, 9 Dec: after Stop on a
	# bridge the title and every later track stayed low).
	if audio != null:
		audio.duck(false)
		audio.set_layer(false)


func show_title() -> void:
	clear_world()
	if backdrop == null:
		backdrop = TitleBackdrop.make(t, map)
		StartWatch.mark("backdrop built")
		StartWatch.try_out(backdrop)
		add_child(backdrop)
	backdrop.visible = true
	audio.set_layer(false)
	var s := TitleScreen.new()
	s.done.connect(_on_title)
	set_screen(s)
	Sound.music("song_title")
	# Only test builds say this; GitHub's start check looks for it (web_start_check.py).
	if OS.is_debug_build():
		print("KD_START_OK title")
	StartWatch.mark("title shown")


func _on_title(r: Dictionary) -> void:
	match String(r["go"]):
		"play":
			Session.load_all()
			show_profiles()
		"howto":
			Sound.music("title")      # nobody sings while a child reads
			var s := HowToScreen.new()
			s.done.connect(func(_r: Dictionary) -> void: show_title())
			set_screen(s)
		"settings":
			var s := SettingsScreen.new()
			s.done.connect(func(_r: Dictionary) -> void: show_title())
			set_screen(s)
		"quit":
			# The exe closes; the web version stays on the title page (REQ-START-25).
			if OS.has_feature("web"):
				show_title()
			else:
				get_tree().quit()


func show_profiles() -> void:
	var s := ProfilesScreen.new()
	s.done.connect(_on_profiles)
	set_screen(s)


func _on_profiles(r: Dictionary) -> void:
	match String(r["go"]):
		"back":
			show_title()
		"new":
			var n := NewPlayerScreen.new()
			n.done.connect(_on_new_player)
			set_screen(n)
		"chosen":
			Session.choose(String(r["id"]))
			if not Session.pending_end().is_empty():
				fade(func() -> void: _show_end_page(Session.pending_end()))
			elif Session.has_run():
				show_ready()
			else:
				show_mode()


func _on_new_player(r: Dictionary) -> void:
	if r["go"] == "made":
		show_mode()
	else:
		show_profiles()


func show_ready() -> void:
	var s := ReadyScreen.new()
	s.done.connect(_on_ready_screen)
	set_screen(s)


func _on_ready_screen(r: Dictionary) -> void:
	match String(r["go"]):
		"continue":
			fade(enter_world)
		"new_run":
			show_mode()
		_:
			show_profiles()


func show_mode(kept_mode: String = "") -> void:
	Sound.music("song_title")
	var s := ModeScreen.new()
	s.kept_mode = kept_mode
	s.done.connect(func(r: Dictionary) -> void:
		if r["go"] == "mode":
			show_start_moves(String(r["mode"]))
		else:
			show_profiles())
	set_screen(s)


## Mode, then the starting moves, then the Goal page. Back on the moves page goes to
## the mode page; back on the Goal page goes to the moves page with the two moves
## kept (approved controls: "Esc or B button to go back").
func show_start_moves(mode: String, kept: Array = []) -> void:
	Sound.music("title")      # the moves and the goals are for reading
	var s := StartMovesScreen.new()
	s.kept = kept
	s.done.connect(func(r: Dictionary) -> void:
		if String(r["go"]) == "back":
			show_mode(mode)
			return
		var moves: Array = r["moves"]
		var g := GoalScreen.new()
		g.done.connect(func(gr: Dictionary) -> void:
			if String(gr.get("go", "")) == "back":
				show_start_moves(mode, moves)
				return
			Session.start_run(mode, moves)
			fade(enter_world))
		set_screen(g))
	set_screen(s)


# ---------- the walking view ----------

func enter_world() -> void:
	set_screen(null)
	if backdrop != null:
		backdrop.visible = false
	clear_world()
	var run := Session.run
	world = WorldView.make(t, map, Color(String(Session.current.get("colour", "#6fb8ff"))))
	add_child(world)
	Look.apply(world)
	world.restore_position(run.position)
	world.can_enter = _gate
	world.want_fight.connect(_on_want_fight)
	world.want_quiz.connect(_on_want_quiz)
	world.want_puzzle.connect(_on_want_puzzle)
	world.want_bridge.connect(_on_want_bridge)
	world.entered_dot.connect(func(room: int) -> void:
		Session.run.enter_room(t, room)
		Session.save())
	world.prompt_changed.connect(func(text: String) -> void: hud.show_prompt(text))
	world.blocked.connect(func(text: String) -> void: hud.say(text, 4.0))
	hud = Hud.new()
	ui.add_child(hud)
	hud.setup(map)
	Session.position_source = world.save_position
	refresh_world()
	audio.unpack_walking_tracks()
	# A run that reached Kevalgyan keeps its bright layer when it is opened again.
	audio.set_layer(run.kevalgyan)
	area_music()
	# Kid mode, first time in the hall: the hint about the four starred lamps (REQ-KEV-07).
	if run.mode == "kid" and not run.hall_message_shown:
		run.hall_message_shown = true
		Session.save()
		hud.say(t.say("keval_hint_kid"), 8.0)
	_resume_moments()


## A run opened after the game was closed at a big moment (2026-12-09): all eight
## karmas defeated but the ending not reached goes straight on to Moksha; Kevalgyan
## reached but its message never closed shows the glow and the message again (the
## points were given once and are not given again).
func _resume_moments() -> void:
	var run := Session.run
	if run == null:
		return
	if run.needs_moksha(t):
		run.keval_seen = true
		world_pause(true)
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			if world != null and Session.run == run:
				_moksha())
	elif run.keval_unseen():
		world_pause(true)
		get_tree().create_timer(0.8).timeout.connect(func() -> void:
			if world != null and Session.run == run:
				_kevalgyan(int(run.scored.get("kevalgyan", 0))))


func refresh_world() -> void:
	var run := Session.run
	if world == null or run == null:
		return
	world.dungeon.show_progress(run.defeated, run.mode == "kid", Kevalgyan.still_possible(t, run.defeated))
	world.dungeon.show_left(run.held)
	world.set_gunas(run.defeated)
	world.speed_factor = float(t.scoring.get("kevalgyan_speed_factor", 1.2)) if run.kevalgyan else 1.0
	world.cube.set_glow(run.kevalgyan, Color("#ffe9a8"), 0.6)
	hud.update_counts(run)


func _process(_delta: float) -> void:
	if world != null and world.visible and hud != null and Session.run != null:
		hud.map_view.refresh(world.pos2(), world.yaw, Session.run, world.place_name())
		hud.update_counts(Session.run)
		# Only while the cube walks: the quiz and a bridge keep their own music.
		if world.active and mode_node == null and overlay == null:
			area_music()


## The music of where the cube stands (Sound §2): the Central Hall's, or its arm's in
## the arm's corridor, quiz room and fight rooms. After a puzzle or a fight in an arm
## it had been the hall's until the cube walked back to the corridor (sound test, 9 Dec).
func area_music() -> void:
	if world == null:
		return
	var info := map.region_info(world.pos2())
	var arm := String(info.get("arm", ""))
	if String(info.get("kind", "")) == "hall":
		Sound.music("hall")
	elif arm != "":
		Sound.music("arm_" + arm)
	elif audio != null and audio.music_name == "":
		Sound.music("hall")


## A child with no Shedding move cannot enter a combat room; the game says why
## (REQ-FIGHT-15). A defeated karma's room can still be walked through.
func _gate(info: Dictionary) -> String:
	if String(info.get("kind", "")) != "combat":
		return ""
	if LineupRules.can_enter_combat(t, Session.run.held):
		Sound.karma("karma_tune", String(info["karma"]))
		return ""
	if Session.run.is_defeated(String(info.get("karma", ""))):
		return ""
	return t.say("no_shedding_1") + " " + t.say("no_shedding_2")


func world_pause(on: bool) -> void:
	if world != null:
		world.active = not on


## Whether a box (a message or a question) is open on the top layer, above every
## screen: the web save warnings use it. While one is open the fight leaves the
## highlight and the number keys to it (code read, 9 Dec).
static func top_box_open() -> bool:
	if instance == null or instance.top == null:
		return false
	for c in instance.top.get_children():
		if c != instance.fade_rect and c is Control and (c as Control).visible and not c.is_queued_for_deletion():
			return true
	return false


## Puts the dungeon back on screen after a fight, puzzle, quiz, bridge or pop-up:
## the world and the HUD shown, the walking camera current (Godot otherwise falls
## back to any other camera, such as the hidden title backdrop's: code read, 9 Dec,
## a tie's "Try again" then Back left a still title view), and the door prompt fresh.
## `with_hud` false keeps the HUD hidden, for a pop-up opening straight away.
func restore_world_view(with_hud: bool = true) -> void:
	if world == null:
		return
	world.visible = true
	if hud != null:
		hud.visible = with_hud
	if world.camera != null:
		world.camera.current = true
	world.refresh_prompt()
	if with_hud:
		area_music()


## The window's X (or Alt+F4) while walking: the cube's place is saved before the
## game closes, so next time it starts where the child stopped, not at the last room
## (close test, 9 Dec). Only while walking: a fight, puzzle or bridge keeps its own
## rules for being closed.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and world != null and mode_node == null and Session.has_run():
		Session.save(true)


## On the web a controller's D-pad may come as one dial: it is turned into D-pad presses
## here, before anything else reads it (Controls.hat_events; owner's Retro-bit, 2026-12-20).
func _input(event: InputEvent) -> void:
	for e in Controls.hat_events(event):
		Input.parse_input_event(e)


func _unhandled_input(event: InputEvent) -> void:
	if world == null or not world.visible or overlay != null:
		return
	# On a rope bridge the run goes on too (REQ-CTRL-07: "Stop for now?" during a run;
	# REQ-DUN-22: the big map). The bridge holds still while a box is open.
	var on_bridge := mode_node is BridgeView and not (mode_node as BridgeView).done
	if not world.active and not on_bridge:
		return
	if event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		_stop_box()
	elif event.is_action_pressed("map"):
		get_viewport().set_input_as_handled()
		_open_big_map()


## Holds the game still under a box: the walking world, or the rope bridge being
## crossed (its swing and gusts wait too).
func _hold(on: bool) -> void:
	if mode_node is BridgeView and not (mode_node as BridgeView).done:
		mode_node.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	else:
		world_pause(on)


## "Stop for now?" (REQ-CTRL-07): the run is kept; the child carries on next time.
## Stopping on a rope bridge counts as walking back off it (no try is used): the cube
## is saved at the bridge end it started from.
func _stop_box() -> void:
	_hold(true)
	overlay = Dialogs.confirm(ui, WebGuard.stop_words(t), t.say("stop_yes"), t.say("stop_no"),
		func() -> void:
			overlay = null
			if mode_node is BridgeView:
				var v := mode_node as BridgeView
				_step_back_from(v.bridge, v.from_a)
			Session.save()
			fade(show_title),
		func() -> void:
			overlay = null
			_hold(false), "", t.say("stop_title"))


## The full-size map with the legend: M, or Back on a controller (REQ-DUN-22).
func _open_big_map() -> void:
	_hold(true)
	Sound.play("map_open")
	big_map = MapView.new()
	big_map.map = map
	big_map.t = t
	big_map.big = true
	big_map.set_anchors_preset(Control.PRESET_FULL_RECT)
	big_map.offset_left = 40
	big_map.offset_top = 30
	big_map.offset_right = -40
	big_map.offset_bottom = -30
	ui.add_child(big_map)
	big_map.refresh(world.pos2(), world.yaw, Session.run, world.place_name())
	overlay = big_map
	var closer := MapCloser.new()
	closer.closed.connect(func() -> void:
		if big_map == null:
			return
		big_map.queue_free()
		big_map = null
		overlay = null
		_hold(false))
	big_map.add_child(closer)


# ---------- quiz ----------

func _on_want_quiz(room: int) -> void:
	world_pause(true)
	hud.visible = false
	var q := QuizPanel.open(room, Session.run.mode)
	# The quiz has its own quiet music (Sound §2); it never played (sound test, 9 Dec).
	Sound.music("quiz")
	overlay = q
	ui.add_child(q)
	q.done.connect(func(r: Dictionary) -> void:
		q.queue_free()
		overlay = null
		restore_world_view()
		if r["go"] == "answer":
			_quiz_answer(room, r["choice"])
		else:
			world_pause(false))


## The quiz closes after every answer and shows what happened (REQ-QUIZ-04;
## words DRAFTS_ROUND5.md 1.6). Saved after every answer (REQ-SAVE-07).
func _quiz_answer(_room: int, choice: Dictionary) -> void:
	var run := Session.run
	var r := run.answer_quiz(t, choice, Session.rng)
	Session.save()
	var lines: Array = []
	var cards: Array = []
	var tag := 0
	match String(r["kind"]):
		"right":
			lines.append(t.say("quiz_right_kid", {"karma": r["karma"]}) if run.mode == "kid" else t.say("quiz_right_std"))
			if not r["new"]:
				lines.append(t.say("quiz_already"))
			elif int(r["points"]) > 0:
				lines.append(t.say("quiz_points"))
				tag = int(r["points"])
			else:
				lines.append(t.say("quiz_points_once"))
			if r["new"]:
				cards.append([r["move"], false])
			Sound.play("quiz_right")
		"none":
			lines.append(t.say("quiz_none"))
			Sound.play("quiz_neutral")
		"wrong":
			if String(r["lost"]) != "":
				lines.append(t.say("quiz_wrong"))
				cards.append([r["lost"], true])
			else:
				lines.append(t.say("quiz_wrong_nothing"))
			# The teaching line of the room's wrong choice (REQ-TEXT-04).
			lines.append(Rewards.teaching_line(t, _room))
			Sound.play("quiz_wrong")
	overlay = Dialogs.message(ui, lines, t.say("card_go_claude"), func() -> void:
		overlay = null
		_show_cards(cards, func() -> void:
			refresh_world()
			# The points tag pops once the boxes are gone, in the world, not behind the
			# dimmed box as a grey ghost (play test 2, 9 Dec).
			hud.points(tag, t.say("score_points_claude"))
			world_pause(false)))


func _show_cards(cards: Array, then: Callable) -> void:
	if cards.is_empty():
		then.call()
		return
	var c: Array = cards.pop_front()
	var card := MoveCard.make(String(c[0]), bool(c[1]))
	overlay = card
	ui.add_child(card)
	card.done.connect(func(_r: Dictionary) -> void:
		card.queue_free()
		overlay = null
		_show_cards(cards, then))


# ---------- puzzles ----------

func _on_want_puzzle(room: int) -> void:
	world_pause(true)
	fade(func() -> void:
		world.visible = false
		hud.visible = false
		var p := PuzzleView.make(room)
		mode_node = p
		add_child(p)
		p.ended.connect(_on_puzzle_ended))


func _on_puzzle_ended(r: Dictionary) -> void:
	fade(func() -> void:
		mode_node.queue_free()
		mode_node = null
		restore_world_view()
		var lines: Array = []
		var cards: Array = []
		var tag := 0
		if r.get("solved", false):
			var res: Dictionary = r["result"]
			if res["new"]:
				cards.append([res["move"], false])
				tag = int(res["points"])
			# A move already held: the puzzle's own banner said "Already held, nothing
			# new", so the world says nothing more (it was said twice).
		if lines.is_empty():
			_show_cards(cards, func() -> void:
				hud.points(tag, t.say("score_puzzle_video"))
				refresh_world()
				world_pause(false))
		else:
			overlay = Dialogs.message(ui, lines, t.say("card_go_claude"), func() -> void:
				overlay = null
				refresh_world()
				world_pause(false)))


# ---------- bridges ----------

func _on_want_bridge(id: String, from_a: bool) -> void:
	var b := map.bridge(id)
	var going_to_combat := String(b["to"]) == "combat" and from_a
	if going_to_combat and not Session.run.is_defeated(String(b["karma"])) and not LineupRules.can_enter_combat(t, Session.run.held):
		hud.say(t.say("no_shedding_1") + " " + t.say("no_shedding_2"), 4.0)
		_step_back_from(b, from_a)
		world_pause(false)
		return
	# The world stays in sight: the bridge is crossed in its own place in the dungeon.
	fade(func() -> void:
		hud.visible = false
		audio.duck(true)
		var v := BridgeView.make(b, from_a, Session.run, world)
		mode_node = v
		add_child(v)
		Look.apply(v)
		v.ended.connect(func(outcome: int) -> void: _on_bridge_ended(b, from_a, outcome))
		v.flipped.connect(func() -> void: _on_bridge_flipped(b)))


## The try is used the moment the cube flips, and saved then: the fall takes about
## a second and a half to show, and closing the game in that time had handed the
## first try back, bonus and all (close test, 9 Dec). The cube is saved at the
## bridge end it started from, where a fall puts it back.
func _on_bridge_flipped(b: Dictionary) -> void:
	if Session.run == null:
		return
	Session.run.bridge_done(t, String(b["id"]), false)
	Session.save(true)


## Puts the cube back beside the bridge end it started from. After a fall it faces the
## bridge, ready to try again; otherwise it faces the way with the most room, never
## a near wall (9 Dec list, i_fall: it used to face the dark side wall).
func _step_back_from(b: Dictionary, from_a: bool, fell := false) -> void:
	var start: Vector2 = b["a"] if from_a else b["b"]
	var other: Vector2 = b["b"] if from_a else b["a"]
	var dir := (other - start).normalized()
	var at := start - dir * 1.3
	var face := dir if fell else map.open_facing(at, -dir)
	world.place(at, atan2(face.x, face.y))


## Puts the cube just past the far end of a bridge it crossed, facing on if there is
## room ahead, else the way with the most room (9 Dec list, i_fall).
func _land_after(b: Dictionary, from_a: bool) -> void:
	var end: Vector2 = b["b"] if from_a else b["a"]
	var start: Vector2 = b["a"] if from_a else b["b"]
	var dir := (end - start).normalized()
	var at := end + dir * 1.3
	var info := map.region_info(at)
	if String(info.get("kind", "")) == "dot":
		at = end + dir * 2.4   # a step further in, so the camera behind is not on the edge
	var face := map.open_facing(at, dir)
	if String(info.get("kind", "")) == "combat":
		# In a fight room the cube turns to the karma's carpet, so the karma is in the
		# picture (play test 2, 9 Dec: it faced the side wall and the karma was cut off).
		var c := map.combat_room(String(info["karma"]))
		# A step on, to the edge of the carpet, so the camera shows the two cubes side by
		# side (the fight door view). Just inside the door the camera stood in the
		# doorway, the wall filled a third of the picture and the karma was cut off
		# (round 5, 9 Dec).
		at = Main.toward_carpet(at, c["carpet"], world.tv("door_view_reach") - 0.15)
		var to: Vector2 = c["karma_spot"] - at
		if to.length() > 0.5:
			face = to.normalized()
	world.place(at, atan2(face.x, face.y))


## `at` moved straight toward `carpet` until it is no more than `reach` from it.
static func toward_carpet(at: Vector2, carpet: Vector2, reach: float) -> Vector2:
	var off := at - carpet
	if off.length() <= reach:
		return at
	return carpet + off.normalized() * reach


## After a won fight the cube stands on its carpet facing the room's door, the way
## out, with the camera behind it in the room. It used to stay turned to where the
## karma stood, with the camera close above it (play test 2, 9 Dec).
func _face_room_door(karma: String) -> void:
	var c := map.combat_room(karma)
	for b: Dictionary in map.bridges:
		if String(b.get("karma", "")) == karma:
			var carpet: Vector2 = c["carpet"]
			var door: Vector2 = b["b"]
			var to := door - carpet
			if to.length() > 0.5:
				world.place(carpet, atan2(to.x, to.y))
			return


## Saved after every bridge, a fall on the first try included, so closing the game
## cannot hand back a first try (TECHNICAL_DESIGN.md 4.3). Walking back off the start
## is not a try.
func _on_bridge_ended(b: Dictionary, from_a: bool, outcome: int) -> void:
	var crossed := outcome == 1
	var pts := 0
	# A fall was already counted and saved when the cube flipped (_on_bridge_flipped);
	# counting it here too made "Falls" go up by two (merge of round-5 fixes, 10 Dec).
	if crossed:
		pts = Session.run.bridge_done(t, String(b["id"]), crossed)
		# Saved at once, before the fade: a crossing and its bonus are kept even if the
		# game is closed in the next moment (close test, 9 Dec). The place is saved
		# again below, once the cube stands past the bridge.
		Session.save(true)
	fade(func() -> void:
		mode_node.queue_free()
		mode_node = null
		audio.duck(false)
		restore_world_view()
		if outcome == 0:
			Sound.play("bridge_respawn")
		if crossed:
			_land_after(b, from_a)
		else:
			# A fall puts the cube back where it started (REQ-BRIDGE-04). Walking back
			# off the start (outcome -1) is not a fall.
			_step_back_from(b, from_a, outcome == 0)
		Session.save()
		if pts > 0:
			Sound.play("bridge_bonus")
			hud.points(pts, t.say("score_bridge_video"))
		refresh_world()
		world_pause(false))


# ---------- fights ----------

func _on_want_fight(karma: String) -> void:
	var run := Session.run
	if run.is_defeated(karma):
		return
	if not LineupRules.can_enter_combat(t, run.held):
		hud.say(t.say("no_shedding_1") + " " + t.say("no_shedding_2"), 4.0)
		return
	world_pause(true)
	Session.save()
	if LineupRules.needs_popup(t, run.held):
		hud.visible = false
		var p := PrefightPopup.make(karma, run)
		overlay = p
		ui.add_child(p)
		p.done.connect(func(r: Dictionary) -> void:
			p.queue_free()
			overlay = null
			if String(r.get("go", "")) == "back":     # left the pop-up: no fight, nothing lost
				restore_world_view()
				world_pause(false)
				return
			_start_fight(karma, r["four"], float(r["seconds"])))
	else:
		_start_fight(karma, LineupRules.all_held(run.held), 0.0)


func _start_fight(karma: String, four: Array[String], popup_seconds: float) -> void:
	Session.fight_begin(karma, popup_seconds)
	fade(func() -> void:
		world.visible = false
		hud.visible = false
		var f := FightView.make(karma, four, Color(String(Session.current.get("colour", "#6fb8ff"))))
		mode_node = f
		add_child(f)
		Look.apply(f)
		f.ended.connect(func(r: Dictionary) -> void: _on_fight_ended(karma, r)))


func _on_fight_ended(karma: String, r: Dictionary) -> void:
	var result := String(r["result"])
	var out: Dictionary = r.get("out", {})
	if result == "left":
		fade(func() -> void:
			mode_node.queue_free()
			mode_node = null
			show_title())
		return
	if result == "tie" and bool(r.get("again", false)):
		mode_node.queue_free()
		mode_node = null
		restore_world_view(false)
		# _on_want_fight pauses the world again; if it can't start the fight, the
		# child must be able to walk (it returns before pausing).
		world_pause(false)
		_on_want_fight(karma)
		return
	fade(func() -> void:
		mode_node.queue_free()
		mode_node = null
		restore_world_view()
		refresh_world()
		world.refresh_prompt()        # a defeated karma's fight prompt goes now
		if out.get("moksha", false):
			_moksha()
			return
		# A lost fight shows only its approved caption in the fight (DRAFTS_ROUND5 1.5).
		var cards: Array = []
		if int(out.get("points", 0)) + int(out.get("bonus", 0)) > 0:
			hud.points(int(out.get("points", 0)) + int(out.get("bonus", 0)), t.say("score_points_claude"))
		if result == "won":
			Sound.play("lamp_light")
			Sound.play("fight_win")
			Sound.karma("karma_tune", karma, "_lit")
			_face_room_door(karma)
		_show_cards(cards, func() -> void:
			if out.get("kevalgyan", false):
				_kevalgyan(int(out.get("keval_points", 0)))
			else:
				world_pause(false)))


## Kevalgyan: the message, the glow, the faster cube (REQ-KEV-03, -04; words 1.1).
## The child first sees the cube start to glow, with the "+200" tag over it and
## nothing in the way; then the message comes, in the top half so the glowing cube
## stays in sight below it (playtest of 2026-12-09, items i_keval).
func _kevalgyan(points: int) -> void:
	# Held still however it is reached, so the cube cannot walk on under the card.
	world_pause(true)
	Sound.play("kevalgyan")
	audio.set_layer(true)
	refresh_world()
	hud.say("")
	var tag_time := hud.points(points, t.say("keval_title"))
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	# The message waits until the "+200" tag has gone, so the tag never sits on its
	# yellow banner (final play, 9 Dec).
	var wait := maxf(float(tuning.get("keval_glow_wait", {}).get("value", 1.8)), tag_time + 0.1)
	var tw := create_tween()
	tw.tween_method(func(e: float) -> void: world.cube.set_glow(true, Color("#ffe9a8"), e), 0.0, 1.4, wait * 0.6)
	tw.tween_method(func(e: float) -> void: world.cube.set_glow(true, Color("#ffe9a8"), e), 1.4, 0.6, wait * 0.4)
	tw.tween_callback(func() -> void:
		overlay = Dialogs.message(ui, [t.say("keval_meaning"), t.say("keval_text")], t.say("card_go_claude"), func() -> void:
			overlay = null
			if Session.run != null:
				Session.run.keval_seen = true
				Session.save()
			world_pause(false), t.say("keval_title"))
		Main.card_to_top_half(overlay))


## Moves a titled message card from below the middle of the screen to just under
## its banner, so what is in the lower half (the player cube) stays in sight.
static func card_to_top_half(shade: Control) -> void:
	for c in shade.get_children():
		if c is CenterContainer:
			var holder := c as CenterContainer
			holder.anchor_top = 0.0
			holder.offset_top = 158.0 * Hud.K
			holder.anchor_bottom = 0.6
			holder.offset_bottom = 0.0


# ---------- the end ----------

func _moksha() -> void:
	if Session.run == null or Session.run.finished or world == null:
		return
	var end := Session.finish_run()
	world_pause(true)
	audio.set_layer(false)
	hud.visible = false
	var e := EndingView.make(t, map, world)
	mode_node = e
	add_child(e)
	e.ended.connect(func() -> void:
		fade(func() -> void:
			mode_node.queue_free()
			mode_node = null
			_show_end_page(end)))


## The end page, then the Hall of Fame or the title page. Once a button is pressed the
## page counts as seen; until then it comes back if the game is closed (2026-12-09).
func _show_end_page(end: Dictionary) -> void:
	clear_world()
	if backdrop != null:
		backdrop.visible = true      # the quiet view over the clouds, veiled
	var page := EndScreen.make(end)
	page.done.connect(func(r: Dictionary) -> void:
		Session.clear_pending_end()
		# The video's end page has two buttons: Hall of Fame and Title page.
		if String(r.get("go", "")) == "title":
			fade(show_title)
			return
		var fame := FameScreen.make(String(end["mode"]), String(Session.current.get("id", "")))
		fame.done.connect(func(_r2: Dictionary) -> void: fade(show_title))
		set_screen(fame))
	set_screen(page)
