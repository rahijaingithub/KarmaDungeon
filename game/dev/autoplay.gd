extends Node
## Builder's tool, not shipped (dev/ is left out of every build). Runs the game on
## this PC, follows a list of steps, saves pictures, then quits. Steps file lines:
##   key NAME [seconds]    press a key (held for the seconds given)
##   press NAME / lift NAME  hold a key down while the next steps run / let it go
##   click X Y             click at a point of the 1280 x 720 picture
##   wait SECONDS
##   shot NAME             save a picture as NAME.png
##   run GDSCRIPT_EXPR     not used; see the "do" lines
##   do ACTION ARGS        a shortcut that sets up the game (see _do)
##   pad N [seconds]       a controller button (Godot JoyButton number)
##   type TEXT             type letters

var steps: PackedStringArray
var out_dir := ""
var main: Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	steps = FileAccess.get_file_as_string(args[0]).split("\n")
	out_dir = args[1]
	DirAccess.make_dir_recursive_absolute(out_dir)
	SaveStore.root = "user://karma_dungeon_dev"
	# Runs at the same time keep apart: KD_SAVE_DIR=name gives this run its own saves.
	if OS.get_environment("KD_SAVE_DIR") != "":
		SaveStore.root = "user://karma_dungeon_dev_" + OS.get_environment("KD_SAVE_DIR")
	if args.size() > 2 and args[2] == "fresh":
		_wipe(ProjectSettings.globalize_path(SaveStore.root))
	var scene_path := args[3] if args.size() > 3 else "res://screens/main.tscn"
	AudioHub.trace = true     # every sound and music change is printed ("sound ..." lines)
	main = load(scene_path).instantiate()
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	for raw in steps:
		var line := raw.strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		var p := line.split(" ", false)
		match p[0]:
			"wait":
				await get_tree().create_timer(float(p[1])).timeout
			"shot":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(out_dir.path_join(p[1] + ".png"))
				print("shot ", p[1])
			"key":
				await _key(p[1], float(p[2]) if p.size() > 2 else 0.08)
			"press", "lift":     # hold a key down (press) while other steps run, then let go (lift)
				var e := InputEventKey.new()
				e.physical_keycode = OS.find_keycode_from_string(p[1])
				e.keycode = e.physical_keycode
				e.pressed = p[0] == "press"
				Input.parse_input_event(e)
			"pad":     # a controller button (Godot JoyButton number) held for a time
				var b := InputEventJoypadButton.new()
				b.button_index = int(p[1]) as JoyButton
				b.pressed = true
				Input.parse_input_event(b)
				await get_tree().create_timer(float(p[2]) if p.size() > 2 else 0.08).timeout
				var up := InputEventJoypadButton.new()
				up.button_index = b.button_index
				up.pressed = false
				Input.parse_input_event(up)
			"click":
				await _click(Vector2(float(p[1]), float(p[2])))
			"type":
				for ch in line.substr(5):
					await _key(ch if ch != " " else "Space", 0.05)
			"do":
				_do(p)
			"probe":     # probe : how much faster the picture gets with each kind of thing hidden
				await _probe()
			"until":     # until WHAT [seconds] : wait for a moment of the game (see _ready_for)
				var limit := float(p[p.size() - 1]) if p.size() > 2 and p[p.size() - 1].is_valid_float() else 40.0
				var t0 := Time.get_ticks_msec()
				while not _ready_for(p) and Time.get_ticks_msec() - t0 < limit * 1000.0:
					await get_tree().process_frame
				print("until %s %s %.1fs" % [" ".join(p.slice(1)), "ok" if _ready_for(p) else "TIMED OUT", (Time.get_ticks_msec() - t0) / 1000.0])
	get_tree().quit()


func _frame_ms(seconds: float) -> float:
	await get_tree().create_timer(0.3).timeout
	var n := 0
	var t0 := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < int(seconds * 1e6):
		await get_tree().process_frame
		n += 1
	return (Time.get_ticks_usec() - t0) / 1000.0 / maxf(1.0, n)


func _probe() -> void:
	var w := main.get("world") as WorldView
	var all := w.find_children("*", "", true, false)
	var kinds := {}
	for n in all:
		var k := n.get_class()
		if n is MeshInstance3D:
			var m := (n as MeshInstance3D).material_override as BaseMaterial3D
			if m == null and (n as MeshInstance3D).mesh != null and (n as MeshInstance3D).mesh.get_surface_count() > 0:
				m = (n as MeshInstance3D).mesh.surface_get_material(0) as BaseMaterial3D
			if m != null and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				k += "_see_through"
			if m != null and m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
				k += "_unshaded"
		if not kinds.has(k):
			kinds[k] = []
		kinds[k].append(n)
	# Big see-through or unlit things one by one too (their size on screen is what costs).
	for n in all:
		if n is GeometryInstance3D and (n as GeometryInstance3D).get_aabb().size.length() > 30.0:
			kinds["big %s %s %s" % [n.name, n.get_class(), (n as GeometryInstance3D).get_aabb().size]] = [n]
	kinds["whole dungeon"] = [w.dungeon]
	for k in kinds:
		var list: Array = kinds[k]
		var shown: Array = []
		for n in list:
			if n is Node3D and (n as Node3D).visible:
				shown.append(n)
		if shown.is_empty():
			continue
		var before := await _frame_ms(0.8)
		for n in shown:
			(n as Node3D).visible = false
		var hidden := await _frame_ms(0.8)
		for n in shown:
			(n as Node3D).visible = true
		var after := await _frame_ms(0.8)
		print("probe %s x%d: shown %.0f ms, hidden %.0f ms (x%.1f)" % [k, shown.size(), (before + after) * 0.5, hidden, (before + after) * 0.5 / maxf(1.0, hidden)])
	var e := w.env.environment
	for f in ["glow_enabled", "fog_enabled", "ssao_enabled", "sdfgi_enabled", "ssr_enabled", "volumetric_fog_enabled"]:
		if e.get(f) == true:
			e.set(f, false)
			print("probe env %s off: %.1f ms" % [f, await _frame_ms(1.5)])
			e.set(f, true)
	print("probe base again %.1f ms" % await _frame_ms(1.5))


## free: walking, nothing open; fight: a fight waiting for a move; fightbox: the
## fight's last box; box: a box over the walking view; screen NAME: that page shown;
## ending: the ending playing.
func _ready_for(p: PackedStringArray) -> bool:
	var fade_rect: ColorRect = main.get("fade_rect")
	var clear := fade_rect.color.a < 0.01
	var mode_node: Node = main.get("mode_node")
	var f := mode_node as FightView
	match p[1]:
		"free":
			var w := main.get("world") as WorldView
			return clear and mode_node == null and main.get("overlay") == null and w != null and w.visible and w.active
		"fight":
			return clear and f != null and not f.busy and not f.finished and f.fs.round_no == 0
		"fightbox":
			var o := get_viewport().gui_get_focus_owner()
			return f != null and f.finished and o != null and not f.child_buttons.values().has(o)
		"box":
			return clear and main.get("overlay") != null
		"screen":
			var s: Node = main.get("screen")
			return clear and s != null and s.get_script() != null and (s.get_script() as Script).get_global_name() == p[2]
		"ending":
			return mode_node is EndingView
	return true


func _wipe(path: String) -> void:
	var d := DirAccess.open(path)
	if d == null:
		return
	for f in d.get_files():
		d.remove(f)
	for sub in d.get_directories():
		_wipe(path.path_join(sub))
		d.remove(sub)


func _key(key_name: String, hold: float) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = OS.find_keycode_from_string(key_name)
	e.keycode = e.physical_keycode
	if key_name.length() == 1:
		e.unicode = key_name.unicode_at(0)
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().create_timer(hold).timeout
	var u := e.duplicate() as InputEventKey
	u.pressed = false
	Input.parse_input_event(u)
	await get_tree().create_timer(0.05).timeout


func _click(at: Vector2) -> void:
	var scale_to := Vector2(get_viewport().get_visible_rect().size) / Vector2(1280, 720)
	var pos := at * scale_to
	var m := InputEventMouseMotion.new()
	m.position = pos
	Input.parse_input_event(m)
	await get_tree().create_timer(0.05).timeout
	var b := InputEventMouseButton.new()
	b.position = pos
	b.button_index = MOUSE_BUTTON_LEFT
	b.pressed = true
	Input.parse_input_event(b)
	await get_tree().create_timer(0.08).timeout
	var u := b.duplicate() as InputEventMouseButton
	u.pressed = false
	Input.parse_input_event(u)
	await get_tree().create_timer(0.1).timeout


## Shortcuts to reach a part of the game quickly.
func _do(p: PackedStringArray) -> void:
	var t := Game.tables()
	match p[1]:
		"give":
			for m in p[2].split(","):
				Session.run.gain_move(t, m.replace("_", " "))
			Session.save()
			main.call("refresh_world")
		"defeat":
			for k in p[2].split(","):
				Session.run.fight_ended(t, k, "won", ["Push"], Session.rng)
			Session.save()
			main.call("refresh_world")
		"goto":
			var w: WorldView = main.get("world")
			w.place(Vector2(float(p[2]), float(p[3])), float(p[4]) if p.size() > 4 else PI)
		"look":
			Look.level = int(p[2])
		"players":
			var names := ["Aarav", "Diya", "Mira", "Kiaan", "Anaya", "Vihaan", "Ishita", "Arjun", "Saanvi", "Reyansh"]
			var cols := ["#ff8f6b", "#5fd6a0", "#6fb8ff", "#b99cff", "#ff8fc4"]
			for i in range(int(p[2])):
				Session.make_player("%s %d" % [names[i % 10], i], cols[i % 5])
		"moksha":
			main.call("_moksha")
		"keval":
			main.call("_kevalgyan", 200)
		"watch":     # do watch : the speed watch stops, so a slow recording keeps the High look
			for w in get_tree().root.find_children("*", "SpeedWatch", true, false):
				w.set_process(false)
		"level":     # do level N : 0 High, 1 Middle, 2 Low (the picture levels), as the speed watch sets them
			Look.level = int(p[2])
			Look.apply(get_tree().root)
		"spot":
			main.call("show_spot", int(p[2]))
		"walk":
			main.call("start_walk")
		"facedoor":     # do facedoor KARMA : where a won fight leaves the cube
			main.call("_face_room_door", p[2])
		"where":     # do where : prints the cube's place, facing and the camera
			var wv: WorldView = main.get("world")
			print("where cube=", wv.pos2(), " yaw=", snappedf(wv.yaw, 0.01), " cam=", wv.camera.position, " view=", snappedf(wv.view_yaw(), 0.01), " off=", snappedf(wv.cam_off, 0.01), " active=", wv.active, " held=", wv.walk_held, " in=", Input.get_vector("move_left", "move_right", "move_up", "move_down"))
		"foe_energy":      # in a fight: set the karma's energy and keep only a move that cannot block, so the next hit decides it
			var f := main.get("mode_node") as FightView
			if f != null:
				f.fs.karma_energy = int(p[2])
				if p.size() > 3 and p[3] == "shed":
					for m in f.fs.karma_left.duplicate():
						if not t.is_shedding(m) and f.fs.karma_left.size() > 1:
							f.fs.karma_left.erase(m)
				f._update_dots()
		"stats":     # do stats LABEL : memory and object counts, for the long-play check
			print("stats %s proc=%.1fms phys=%.1fms objs=%d nodes=%d orphans=%d res=%d mem=%.1fMB vmem=%.1fMB fps=%d draws=%d save=%dB" % [p[2],
				Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
				Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
				Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
				Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6,
				Engine.get_frames_per_second(), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				JSON.stringify(Session.current).length()])
			if p.size() > 3 and p[3] == "orphans":
				Node.print_orphan_nodes()
		"newrun":     # do newrun NAME kid|standard : a new player and a fresh run, into the walking view
			var cols2 := ["#ff8f6b", "#5fd6a0", "#6fb8ff", "#b99cff", "#ff8fc4"]
			var said := Session.make_player(p[2], cols2[Session.profiles.size() % 5])
			if said != "":
				print("newrun refused: ", said)
			Session.start_run(p[3], StartingMoves.finish(t, "", ""))
			main.call("fade", Callable(main, "enter_world"))
		"again":     # do again kid|standard : the chosen player starts a new run
			Session.start_run(p[2], StartingMoves.finish(t, "", ""))
			main.call("fade", Callable(main, "enter_world"))
		"fight":     # do fight KARMA : walk into that karma's fight (as at its door)
			main.call("_on_want_fight", p[2])
		"bridge":     # do bridge ID a|b : step onto a bridge
			(main.get("world") as WorldView).active = false     # as when the cube walks onto it itself
			main.call("_on_want_bridge", p[2], p[3] == "a")
		"bridgeflip":     # on a bridge: it flips now
			var bv := main.get("mode_node") as BridgeView
			if bv != null:
				bv.model.flipped = true
		"bridgecross":     # on a bridge: the cube is at the far end now
			var bv2 := main.get("mode_node") as BridgeView
			if bv2 != null:
				bv2.model.s = 1.0
		"puzzle":     # do puzzle N : walk into puzzle room N
			main.call("_on_want_puzzle", int(p[2]))
		"solve":     # in a puzzle: solve it the WAY given (rooms.json "ways")
			var pv := main.get("mode_node") as PuzzleView
			if pv != null:
				pv.call("_solved", p[2])
		"quiz":     # do quiz N : open the quiz of room N
			main.call("_on_want_quiz", int(p[2]))
		"clock":     # do clock SECONDS : the run's combat time so far
			Session.run.combat_seconds = float(p[2])
			Session.save()
		"audio":     # do audio : prints what music and sounds are playing now
			var hub: AudioHub = main.get("audio")
			var busy: Array = []
			for sp in hub.sfx_players:
				if sp.playing:
					busy.append(sp.stream.resource_path.get_file())
			print("audio music=", hub.music_name, " playing=", hub.music_player.playing, " at=", snappedf(hub.music_player.get_playback_position(), 0.1),
				" layer=", hub.layer_player.playing, " music_db=", snappedf(hub.music_player.volume_db, 0.1), " ducked=", hub.ducked, " sfx=", busy)
		"call":     # do call FUNC ARGS : calls a function of Main (numbers and true/false are read as such)
			var args: Array = []
			for a in p.slice(3):
				if a.is_valid_int():
					args.append(int(a))
				elif a == "true" or a == "false":
					args.append(a == "true")
				else:
					args.append(a)
			main.callv(p[2], args)
		"endpage":     # do endpage : straight to the end page, without the ending's film
			main.call("_show_end_page", Session.finish_run())
		"mode":     # do mode standard|kid : changes the run's mode, then saves
			Session.run.mode = p[2]
			Session.save()
		"my_energy":     # in a fight: set the child's energy and keep the karma's Shedding moves only
			var fv := main.get("mode_node") as FightView
			if fv != null:
				fv.fs.child_energy = int(p[2])
				for m in fv.fs.karma_left.duplicate():
					if not t.is_shedding(m) and fv.fs.karma_left.size() > 1:
						fv.fs.karma_left.erase(m)
				fv._update_dots()
		"fall":     # on a bridge: the cube flips now
			var bv := main.get("mode_node") as BridgeView
			if bv != null:
				bv.call("_fall")
		"solvefirst":     # solvefirst : in a puzzle, solved the room's first way now
			var pv := main.get("mode_node") as PuzzleView
			if pv != null:
				var ways: Dictionary = t.room(pv.room)["ways"]
				pv.call("_solved", String(ways.keys()[0]))
		"block":     # do block : a folder where the player's next save goes, so saves fail (a full disk)
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(
					SaveStore.profile_path(String(Session.current.get("id", ""))) + ".new"))
		"close":     # do close : the window's X: the close request goes round, then the game ends
			print("CLOSE now")
			get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
			get_tree().quit()
		"quit":     # do quit : a clean quit with no close request
			print("QUIT now")
			get_tree().quit()
		"kill":     # do kill : ends the game at once, as a crash or Task Manager would (no clean quit)
			print("KILL now")
			OS.kill(OS.get_process_id())
		"state":     # do state : prints the chosen player's saved facts, as the file holds them
			var file := SaveStore.profile_path(String(Session.current.get("id", "")))
			print("STATE screen=", main.get("screen").get_class() if main.get("screen") != null else "none",
				" script=", (main.get("screen").get_script() as Script).resource_path if main.get("screen") != null and main.get("screen").get_script() != null else "",
				" mode_node=", (main.get("mode_node").get_script() as Script).resource_path if main.get("mode_node") != null else "none",
				" overlay=", main.get("overlay") != null)
			print("STATE file=", FileAccess.get_file_as_string(file))
			print("STATE files=", DirAccess.get_files_at(SaveStore.profiles_dir()))
		"at":     # do at fight KARMA | quiz N | puzzle N | bridge ID a|b : stand at that spot, facing it
			var lm: LayoutMap = main.get("map")
			var wv: WorldView = main.get("world")
			match p[2]:
				"fight":
					var c := lm.combat_room(p[3])
					var to: Vector2 = c["karma_spot"] - c["carpet"]
					wv.place(c["carpet"], atan2(to.x, to.y))
				"quiz", "puzzle":
					var d := lm.dot_room(int(p[3]))
					var spot: Vector2 = d["board"] if p[2] == "quiz" else d["puzzle"]
					var to2: Vector2 = spot - Vector2(d["centre"])
					wv.place(spot - to2.normalized() * 1.1, atan2(to2.x, to2.y))     # in front of it, where a child stops
				"bridge":
					var b := lm.bridge(p[3])
					var from_a := p[4] == "a"
					var s: Vector2 = b["a"] if from_a else b["b"]
					var o: Vector2 = b["b"] if from_a else b["a"]
					var dir := (o - s).normalized()
					wv.place(s - dir * 0.3, atan2(dir.x, dir.y))
			wv.refresh_prompt()
		"newkid":     # do newkid NAME [kid|standard] : a new player straight into the dungeon
			var id := Session.make_player(p[2], "#ff8f6b")
			Session.choose(id)
			Session.start_run(p[3] if p.size() > 3 else "kid", ["Push", "Jelly"])
			main.call("enter_world")
		"screen":     # do screen : prints the screen, window and picture sizes
			print("where screen=", DisplayServer.screen_get_size(), " window=", get_window().size, " mode=", DisplayServer.window_get_mode(), " picture=", get_viewport().get_visible_rect().size, " look=", Look.level, " fps=", Engine.get_frames_per_second())
		"window":     # do window W H : the window's size
			get_window().size = Vector2i(int(p[2]), int(p[3]))
		"winmode":     # do winmode N : 0 windowed, 1 minimized, 2 maximized, 3 full screen
			DisplayServer.window_set_mode(int(p[2]) as DisplayServer.WindowMode)
		"go":     # do go FUNC [ARG] : calls main.FUNC with a whole number, "s:WORD" as words, or {"go": ARG}
			if p.size() > 3 and p[3].is_valid_int():
				main.call(p[2], int(p[3]))
			elif p.size() > 3 and p[3].begins_with("s:"):
				main.call(p[2], p[3].substr(2))
			elif p.size() > 3:
				main.call(p[2], {"go": p[3]})
			else:
				main.call(p[2])
		"bridgeback":     # do bridgeback ID a|b fell|crossed|back : where a bridge leaves the cube
			var lm: LayoutMap = main.get("map")
			var b := lm.bridge(p[2])
			if p[4] == "crossed":
				main.call("_land_after", b, p[3] == "a")
			else:
				main.call("_step_back_from", b, p[3] == "a", p[4] == "fell")
