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
	get_tree().quit()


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
		"level":
			main.call("set_level", int(p[2]))
		"spot":
			main.call("show_spot", int(p[2]))
		"walk":
			main.call("start_walk")
		"facedoor":     # do facedoor KARMA : where a won fight leaves the cube
			main.call("_face_room_door", p[2])
		"where":     # do where : prints the cube's place, facing and the camera
			var wv: WorldView = main.get("world")
			print("where cube=", wv.pos2(), " yaw=", snappedf(wv.yaw, 0.01), " cam=", wv.camera.position, " view=", snappedf(wv.view_yaw(), 0.01), " off=", snappedf(wv.cam_off, 0.01))
		"foe_energy":      # in a fight: set the karma's energy and keep only a move that cannot block, so the next hit decides it
			var f := main.get("mode_node") as FightView
			if f != null:
				f.fs.karma_energy = int(p[2])
				if p.size() > 3 and p[3] == "shed":
					for m in f.fs.karma_left.duplicate():
						if not t.is_shedding(m) and f.fs.karma_left.size() > 1:
							f.fs.karma_left.erase(m)
				f._update_dots()
		"bridgeback":     # do bridgeback ID a|b fell|crossed|back : where a bridge leaves the cube
			var lm: LayoutMap = main.get("map")
			var b := lm.bridge(p[2])
			if p[4] == "crossed":
				main.call("_land_after", b, p[3] == "a")
			else:
				main.call("_step_back_from", b, p[3] == "a", p[4] == "fell")
