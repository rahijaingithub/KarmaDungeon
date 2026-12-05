class_name FightView
extends Node3D
## The fight in its own view (REQ-DUN-14, -15; REQ-FIGHT-01 to -29). A side view with
## the two cubes facing each other; the camera rests there and may move a little
## during a move (REQ-FIGHT-21; DEC-067). Buttons for both sides' four moves, red for
## Shedding and green for Shielding, the round, the combat clock, energy dots and a
## caption each round (REQ-FIGHT-22). Moves are chosen blind: both sides pick, then
## both are shown (REQ-FIGHT-03). Every result comes from FightState (rules).

signal ended(result: Dictionary)

const CHILD_X := -2.3
const KARMA_X := 2.3

var t: Tables
var karma := ""
var four: Array[String] = []
var fs: FightState
var child: CubeActor
var foe: CubeActor
var child_colour: Color
var camera: Camera3D
var ui: CanvasLayer
var round_label: Label
var clock_label: Label
var caption: Label
var child_dots: Array[Panel] = []
var karma_dots: Array[Panel] = []
var child_buttons: Dictionary = {}
var karma_buttons: Dictionary = {}
var busy := false
var paused := false
var round_time := 0.0
var shown_clock := 0.0
var rng := RandomNumberGenerator.new()
var defeated: Array = []
var boosted: Array[String] = []
var mode := "kid"
var cam_home := Vector3(0, 1.9, 7.6)
var finished := false


static func make(karma_name: String, child_four: Array[String], cube_colour: Color) -> FightView:
	var f := FightView.new()
	f.t = Game.tables()
	f.karma = karma_name
	f.four = child_four
	f.child_colour = cube_colour
	return f


func _ready() -> void:
	rng.randomize()
	var run := Session.run
	mode = run.mode
	defeated = run.defeated.duplicate()
	boosted = run.boosted(t)
	shown_clock = run.combat_seconds
	var kfour := KarmaLineup.pick(t, karma, rng)
	fs = FightState.start(t, karma, four, kfour, boosted)
	_build_arena()
	_build_ui()
	_say(FightWords.opening(t, karma))
	Sound.music("combat")
	Sound.play("fight_start")
	Sound.karma("karma_voice", karma)
	await MoveFx.wait(self, 1.6)
	if not is_inside_tree():
		return
	_say(t.say("fight_before"))
	await MoveFx.wait(self, 1.3)
	_next_round()


func _build_arena() -> void:
	var env := WorldEnvironment.new()
	env.environment = Look.environment(Color("#3a2f6e"))
	env.environment.ambient_light_energy = 0.32
	add_child(env)
	add_child(Look.sun())
	var kcol := Color(String(t.karma_by_name[karma]["colour"]))
	add_child(Shapes.box(Vector3(14, 0.2, 8), Shapes.textured(Color("#b89a7a"), 31, 0.2, 0.25, 0.8), Vector3(0, -0.1, 0)))
	add_child(Shapes.box(Vector3(6.4, 0.03, 2.2), Shapes.mat(Color("#c8323a"), 0.8), Vector3(0, 0.015, 0.4)))
	add_child(Shapes.box(Vector3(6.6, 0.02, 2.4), Shapes.mat(Color("#e9c46a"), 0.6), Vector3(0, 0.008, 0.4)))
	var wall := Shapes.brick_mat(Color("#6c5fb4"), 0.42)
	add_child(Shapes.box(Vector3(14, 4.2, 0.4), wall, Vector3(0, 2.1, -3.6)))
	for x in [-6.8, 6.8]:
		add_child(Shapes.box(Vector3(0.4, 4.2, 8), wall, Vector3(x, 2.1, 0)))
	# The pillar by the back wall that a covered cube wanders into (Combat §3).
	add_child(Shapes.cylinder(0.45, 0.5, 4.0, Shapes.mat(Color("#a49ae0"), 0.7), Vector3(KARMA_X - 0.2, 2.0, -2.9), 16))
	var banner := Shapes.box(Vector3(1.6, 2.2, 0.05), Shapes.mat(kcol.lightened(0.15), 0.8), Vector3(0, 2.4, -3.38))
	add_child(banner)
	var hg := Headgear.make(karma, kcol)
	hg.position = Vector3(0, 2.4, -3.2)
	add_child(hg)
	for x in [-4.5, 4.5]:
		var l := OmniLight3D.new()
		l.position = Vector3(x, 3.4, 1.0)
		l.omni_range = 9.0
		l.light_energy = 1.3
		l.light_color = Color("#ffe8c8")
		add_child(l)
	child = CubeActor.make(child_colour)
	child.position = Vector3(CHILD_X, 0, 0.4)
	child.rotation.y = PI * 0.5
	child.set_meta("home", child.position)
	add_child(child)
	foe = CubeActor.make(kcol, karma)
	foe.position = Vector3(KARMA_X, 0, 0.4)
	foe.rotation.y = -PI * 0.5
	foe.set_meta("home", foe.position)
	foe.set_face("calm")
	add_child(foe)
	if Session.run.kevalgyan:
		child.set_glow(true, Color("#ffe9a8"), 0.6)
	camera = Camera3D.new()
	camera.fov = 50
	add_child(camera)
	camera.position = cam_home
	camera.look_at(Vector3(0, 1.0, 0.4))
	camera.current = true


func _build_ui() -> void:
	ui = CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	var root := Control.new()
	root.theme = UI.theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	var top := UI.hbox(30)
	top.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top.position = Vector2(-260, 14)
	round_label = UI.label("", 26, UI.GOLD)
	clock_label = UI.label("", 26, UI.CREAM)
	top.add_child(round_label)
	top.add_child(clock_label)
	root.add_child(top)
	for side in [0, 1]:
		var box := UI.vbox(6)
		var name_text := String(Session.current.get("name", "You")) if side == 0 else karma
		box.add_child(UI.label(name_text, 22, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		var dots := UI.hbox(6)
		dots.alignment = BoxContainer.ALIGNMENT_CENTER
		for i in range(int(t.fight["energy_cap"])):
			var d := Panel.new()
			d.custom_minimum_size = Vector2(22, 22)
			dots.add_child(d)
			(child_dots if side == 0 else karma_dots).append(d)
		box.add_child(dots)
		box.set_anchors_preset(Control.PRESET_TOP_LEFT if side == 0 else Control.PRESET_TOP_RIGHT)
		box.position = Vector2(40, 70) if side == 0 else Vector2(-260, 70)
		box.custom_minimum_size = Vector2(220, 0)
		root.add_child(box)
	for side in [0, 1]:
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		var moves: Array[String] = four if side == 0 else fs.karma_four
		for m in moves:
			var label := Boosts.shown_name(t, m, defeated) if side == 0 else m
			if side == 1 and m == fs.signature:
				label = "%s (signature)" % m
			var b := UI.move_button(label, t.is_shedding(m), func() -> void: _choose(m), 18)
			b.custom_minimum_size = Vector2(190, 52)
			if side == 0 and boosted.has(m):
				b.text = "%s\n%s" % [Boosts.guna_name(t, m), m]
				b.add_theme_color_override("font_outline_color", Color(Boosts.glow_colour(t, m)).lightened(0.5))
				b.add_theme_constant_override("outline_size", 4)
			if side == 1:
				b.focus_mode = Control.FOCUS_NONE
				b.mouse_filter = Control.MOUSE_FILTER_IGNORE
				karma_buttons[m] = b
			else:
				child_buttons[m] = b
			grid.add_child(b)
		grid.set_anchors_preset(Control.PRESET_BOTTOM_LEFT if side == 0 else Control.PRESET_BOTTOM_RIGHT)
		grid.position = Vector2(30, -150) if side == 0 else Vector2(-420, -150)
		root.add_child(grid)
	caption = UI.label("", 22, UI.CREAM, HORIZONTAL_ALIGNMENT_CENTER, 760)
	caption.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	caption.position = Vector2(-380, -200)
	caption.add_theme_stylebox_override("normal", UI.box(Color(0.06, 0.07, 0.15, 0.85), Color(0, 0, 0, 0), 0, 10, 8))
	root.add_child(caption)
	_update_dots()
	_update_clock()


func _say(text: String) -> void:
	caption.text = text


func _update_dots() -> void:
	for i in range(child_dots.size()):
		_dot(child_dots[i], i < fs.child_energy, child_colour)
		_dot(karma_dots[i], i < fs.karma_energy, Color("#ffd23f"))


func _dot(p: Panel, on: bool, c: Color) -> void:
	p.add_theme_stylebox_override("panel", UI.box(c if on else Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.6), 2, 11, 0))


func _update_clock() -> void:
	clock_label.text = t.say("fight_clock_claude", {"time": Main.clock_text(int(shown_clock + round_time))})


func _process(delta: float) -> void:
	if not paused and not finished:
		round_time += delta
		_update_clock()


func _next_round() -> void:
	if fs.is_over():
		return
	round_label.text = t.say("fight_round_label_claude", {"n": fs.round_no + 1, "of": fs.rounds})
	_say(t.say("fight_round", {"n": fs.round_no + 1}))
	busy = false
	for m in child_buttons:
		var b: Button = child_buttons[m]
		b.disabled = not fs.child_left.has(m)
	if fs.child_left.is_empty():
		# No move left: the child's cube does nothing, the karma still plays (DEC-057).
		busy = true
		await MoveFx.wait(self, 1.0)
		_play("")
		return
	for m in four:
		if fs.child_left.has(m):
			(child_buttons[m] as Button).grab_focus()
			break


func _choose(m: String) -> void:
	if busy or paused or finished or not fs.child_left.has(m):
		return
	busy = true
	Sound.play("fight_pick")
	_play(m)


func _play(m: String) -> void:
	var ev := fs.play_round(t, m, rng)
	var km := String(ev["karma_move"])
	if m != "":
		(child_buttons[m] as Button).modulate = Color(1.3, 1.3, 1.3)
	(karma_buttons[km] as Button).modulate = Color(1.3, 1.3, 1.3)
	var lines := FightWords.round_lines(t, ev, karma, defeated)
	_say(lines[0])
	Sound.play("fight_reveal")
	await MoveFx.wait(self, 1.0)
	if bool(ev["child_boosted"]) or bool(ev["karma_boosted"]):
		Sound.play("fight_guna_glow")
	var glow_child := Color(Boosts.glow_colour(t, m)) if bool(ev["child_boosted"]) else Color.TRANSPARENT
	var glow_karma := Color(String(t.karma_by_name[karma]["colour"])).lightened(0.3) if bool(ev["karma_boosted"]) else Color.TRANSPARENT
	# Shields first, then the Shedding moves act.
	var poses: Array = []
	if t.is_shielding(m):
		poses.append([child, m, bool(ev["child_boosted"]), glow_child])
	if t.is_shielding(km):
		poses.append([foe, km, bool(ev["karma_boosted"]), glow_karma])
	for p in poses:
		Sound.play("move_" + String(p[1]).to_lower().replace(" ", "_").replace("-", "_"))
		await MoveFx.shield_on(p[0], p[1], p[2], p[3])
	if int(ev["child_heal"]) > 0 or m == "Heal":
		MoveFx.heal(child)
	if int(ev["karma_heal"]) > 0 or km == "Heal":
		MoveFx.heal(foe)
	camera.create_tween().tween_property(camera, "position", cam_home + Vector3(0, -0.1, -0.6), 0.4)
	if t.is_shedding(m):
		Sound.play("move_" + m.to_lower().replace(" ", "_").replace("-", "_"))
		await MoveFx.shed(child, foe, m, bool(ev["child_boosted"]), glow_child, int(ev["karma_loss"]))
	if t.is_shedding(km):
		Sound.play("move_" + km.to_lower().replace(" ", "_").replace("-", "_"))
		await MoveFx.shed(foe, child, km, bool(ev["karma_boosted"]), glow_karma, int(ev["child_loss"]))
	camera.create_tween().tween_property(camera, "position", cam_home, 0.5)
	if int(ev["child_loss"]) > 0 or int(ev["karma_loss"]) > 0:
		Sound.play("fight_hit")
	elif t.is_shedding(m) or t.is_shedding(km):
		Sound.play("fight_blocked")
	for i in range(1, lines.size()):
		_say(lines[i])
		await MoveFx.wait(self, 1.1)
	_update_dots()
	if (fs.child_energy == 1 or fs.karma_energy == 1) and not fs.is_over():
		Sound.play("fight_energy_low")
	for p in poses:
		await MoveFx.shield_off(p[0], p[1], child_colour if p[0] == child else foe.colour)
	if m != "":
		(child_buttons[m] as Button).modulate = Color(1, 1, 1, 0.35)
	(karma_buttons[km] as Button).modulate = Color(1, 1, 1, 0.35)
	# The round is finished: its time is saved with the mark (DEC-101).
	Session.fight_round(round_time)
	shown_clock += round_time
	round_time = 0.0
	if fs.is_over():
		_finish(ev)
	else:
		_next_round()


func _finish(ev: Dictionary) -> void:
	finished = true
	var result := fs.result
	var out := Session.fight_end(karma, result, four)
	var lines := FightWords.end_lines(t, ev, karma, mode, String(out.get("lost", "")))
	match result:
		"won":
			Sound.play("karma_pop")
			Fx.dust(foe, foe.colour, 60)
			var tw := create_tween()
			tw.tween_property(foe.pivot, "scale", Vector3.ONE * 0.01, 1.0).set_delay(0.4)
			var g := GunaLight.make(t, karma)
			g.position = foe.position + Vector3(0, 0.8, 0)
			add_child(g)
			create_tween().tween_property(g, "position", foe.position + Vector3(0, 2.6, 0), 1.6).set_delay(0.8)
			Sound.play("guna_freed")
		"lost":
			Sound.play("fight_lose")
		"tie":
			Sound.play("fight_tie")
	_say("\n".join(lines))
	await MoveFx.wait(self, 2.2)
	if result == "tie":
		Dialogs.confirm(ui, t.say("tie_title"), t.say("tie_again"), t.say("tie_leave"),
			func() -> void: ended.emit({"result": "tie", "again": true, "out": out}),
			func() -> void: ended.emit({"result": "tie", "again": false, "out": out}))
		return
	Dialogs.message(ui, lines, t.say("card_go_claude"), func() -> void: ended.emit({"result": result, "out": out}))


## Esc or the menu button: the "Stop for now?" box; the clock stops while it is open
## (REQ-FIGHT-29; DEC-086, DEC-095).
func _unhandled_input(event: InputEvent) -> void:
	if finished or paused:
		return
	if event.is_action_pressed("menu") or event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		paused = true
		var warn := t.say("stop_fight_warning") if mode == "standard" else ""
		Dialogs.confirm(ui, t.say("stop_text"), t.say("stop_yes"), t.say("stop_no"),
			func() -> void:
				finished = true
				var out := Session.fight_left(karma, four)
				ended.emit({"result": "left", "out": out}),
			func() -> void:
				paused = false
				for m in four:
					if fs.child_left.has(m) and not busy:
						(child_buttons[m] as Button).grab_focus()
						break, warn, t.say("stop_title"))
	elif event is InputEventKey and (event as InputEventKey).pressed and not busy:
		var k := (event as InputEventKey).keycode
		if k >= KEY_1 and k <= KEY_4:
			var i := k - KEY_1
			if i < four.size():
				_choose(four[i])
