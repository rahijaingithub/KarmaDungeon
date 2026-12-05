class_name WorldView
extends Node3D
## The walking view: the dungeon, the child's cube, its Gunas and the camera close
## behind it (REQ-DUN-13). Movement goes by time, never by pictures (REQ-PERF-02).
## It never changes the run; it tells Main what the child wants to do.

signal want_fight(karma: String)
signal want_quiz(room: int)
signal want_puzzle(room: int)
signal want_bridge(bridge_id: String, from_a: bool)
signal entered_dot(room: int)
signal prompt_changed(text: String)
signal blocked(text: String)

var t: Tables
var map: LayoutMap
var dungeon: Dungeon
var cube: CubeActor
var camera: Camera3D
var env: WorldEnvironment
var gunas: Array[Node3D] = []
var active := true
var yaw := PI                 # the way the cube faces; PI = north (-z)
var cam_yaw := PI
var speed_factor := 1.0       # 1.2 after Kevalgyan (REQ-KEV-04)
var tuning: Dictionary
var prompt := ""
var prompt_action := {}
var last_dot := 0
var hop := 0.0
var moved_dir := Vector2.ZERO
var can_enter: Callable          # (region info) -> "" or the words that say why not
var blocked_said := 0.0
var step_clock := 0.0


static func make(tables: Tables, layout_map: LayoutMap, cube_colour: Color) -> WorldView:
	var w := WorldView.new()
	w.t = tables
	w.map = layout_map
	w.build(cube_colour)
	return w


func tv(key: String) -> float:
	return float(tuning.get(key, {}).get("value", 0.0))


func build(cube_colour: Color) -> void:
	tuning = DataLoader.read_json("res://data/tuning.json")
	env = WorldEnvironment.new()
	env.environment = Look.environment()
	add_child(env)
	add_child(Look.sun())
	dungeon = Dungeon.make(t, map)
	add_child(dungeon)
	cube = CubeActor.make(cube_colour)
	add_child(cube)
	var follow_light := OmniLight3D.new()
	follow_light.position = Vector3(0, 2.3, 0)
	follow_light.omni_range = 7.0
	follow_light.light_energy = 1.1
	follow_light.light_color = Color("#ffe2b0")
	cube.add_child(follow_light)
	camera = Camera3D.new()
	camera.fov = 62
	camera.near = 0.1
	camera.far = 200
	add_child(camera)
	camera.current = true


func place(p: Vector2, facing: float) -> void:
	cube.position = Vector3(p.x, 0, p.y)
	yaw = facing
	cam_yaw = facing
	cube.rotation.y = yaw
	if is_inside_tree():
		_update_camera(1.0, true)
	for g in gunas:
		g.position = cube.position + Vector3(0, 1.5, 0)


func pos2() -> Vector2:
	return Vector2(cube.position.x, cube.position.z)


## The freed Gunas follow the cube as small lights (REQ-KARMA-06, -08; DEC-099).
func set_gunas(defeated: Array) -> void:
	for g in gunas:
		g.queue_free()
	gunas.clear()
	for k in defeated:
		var g := GunaLight.make(t, String(k))
		g.position = cube.position + Vector3(0, 1.6, 0)
		add_child(g)
		gunas.append(g)


func _physics_process(delta: float) -> void:
	if not active:
		return
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var moving := input.length() > 0.15
	if moving:
		# Camera-relative: up goes the way the camera looks.
		var fwd := Vector2(sin(cam_yaw), cos(cam_yaw))
		var right := Vector2(-fwd.y, fwd.x)
		var dir := (fwd * -input.y + right * input.x).normalized() * minf(1.0, input.length())
		var sp := (tv("run_speed") if Input.is_action_pressed("run") else tv("walk_speed")) * speed_factor
		var step := dir * sp * delta
		var from := pos2()
		var r := tv("cube_radius")
		var to := from + step
		if map.can_stand(from, to, r):
			_move_to(to)
		elif map.can_stand(from, Vector2(to.x, from.y), r):
			_move_to(Vector2(to.x, from.y))
		elif map.can_stand(from, Vector2(from.x, to.y), r):
			_move_to(Vector2(from.x, to.y))
		var want := atan2(dir.x, dir.y)
		yaw = lerp_angle(yaw, want, minf(1.0, delta * 12.0))
		cube.rotation.y = yaw
		moved_dir = dir
		hop += delta * 13.0
		cube.position.y = 0.12 * absf(sin(hop))
		step_clock -= delta
		if step_clock <= 0.0:
			var running := Input.is_action_pressed("run")
			step_clock = 0.22 if running else 0.32
			Sound.play("step_run" if running else "step_stone")
		_check_bridge(dir)
	else:
		cube.position.y = move_toward(cube.position.y, 0.0, delta)
		moved_dir = Vector2.ZERO
	_update_camera(delta, false)
	_update_prompt()


func _move_to(p: Vector2) -> void:
	var old := map.region_at(pos2())
	var nid := map.region_at(p)
	if nid != old and nid > 0 and can_enter.is_valid():
		var why := String(can_enter.call(map.regions[nid]))
		if why != "":
			var now := Time.get_ticks_msec() / 1000.0
			if now - blocked_said > 3.0:
				blocked_said = now
				blocked.emit(why)
			return
	if nid != old and nid > 0 and old > 0:
		Sound.play("door_pass")
	cube.position.x = p.x
	cube.position.z = p.y
	var info := map.region_info(p)
	if info.get("kind", "") == "dot":
		var room := int(info.get("room", 0))
		if room != last_dot:
			last_dot = room
			entered_dot.emit(room)
	else:
		last_dot = 0


func _check_bridge(dir: Vector2) -> void:
	var hit := map.bridge_end_at(pos2())
	if hit.is_empty():
		return
	var b: Dictionary = hit["bridge"]
	var start: Vector2 = b["a"] if hit["from_a"] else b["b"]
	var other: Vector2 = b["b"] if hit["from_a"] else b["a"]
	if dir.dot((other - start).normalized()) > 0.5:
		active = false
		want_bridge.emit(String(b["id"]), bool(hit["from_a"]))


func _update_camera(delta: float, snap: bool) -> void:
	var d := wrapf(yaw - cam_yaw, -PI, PI)
	cam_yaw += d * minf(1.0, delta * tv("turn_rate"))
	var fx := sin(cam_yaw)
	var fz := cos(cam_yaw)
	var p := pos2()
	var back := 0.6
	var home := map.region_at(p)
	var q := 0.6
	# The camera never goes through a wall or out over the gap (as the sample did).
	while q <= tv("camera_back_max"):
		var c := Vector2(p.x - fx * q, p.y - fz * q)
		var id := map.region_at(c)
		if not map.walkable(c) or (id != home and not map.near_door(c, 1.3)):
			break
		home = id
		back = q
		q += 0.2
	back = maxf(0.9, back - 0.45)
	var target := Vector3(p.x - fx * back, tv("camera_height"), p.y - fz * back)
	var kk := back / 5.75
	var look := Vector3(p.x + fx * (0.6 + 3.4 * kk), 0.5 + 0.8 * kk, p.y + fz * (0.6 + 3.4 * kk))
	if snap:
		camera.position = target
	else:
		camera.position = camera.position.lerp(target, minf(1.0, delta * 6.0))
	camera.look_at(look, Vector3.UP)
	# Gunas trail behind the cube.
	var lead := cube.position + Vector3(0, 1.6, 0)
	for i in range(gunas.size()):
		var g := gunas[i]
		var a := Time.get_ticks_msec() / 1000.0 * 1.3 + i * TAU / maxf(1.0, gunas.size())
		var want := lead + Vector3(cos(a) * 0.9, 0.25 * sin(a * 2.0), sin(a) * 0.9)
		g.position = want if snap else g.position.lerp(want, minf(1.0, delta * 4.0))


func _update_prompt() -> void:
	var p := pos2()
	var text := ""
	var action := {}
	var info := map.region_info(p)
	match String(info.get("kind", "")):
		"combat":
			var c := map.combat_room(String(info["karma"]))
			if p.distance_to(c["carpet"]) < 1.9 and dungeon.karma_cubes[c["karma"]].visible:
				text = t.say("enter_fight_claude", {"karma": c["karma"]})
				action = {"fight": c["karma"]}
		"dot":
			var d := map.dot_room(int(info["room"]))
			if p.distance_to(d["board"]) < 1.6:
				text = t.say("enter_quiz_claude")
				action = {"quiz": d["room"]}
			elif p.distance_to(d["puzzle"]) < 1.6:
				text = t.say("enter_puzzle_claude")
				action = {"puzzle": d["room"]}
	if text != prompt:
		if text != "":
			Sound.play("prompt_show")
		prompt = text
		prompt_changed.emit(text)
	prompt_action = action


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event.is_action_pressed("choose") and not prompt_action.is_empty():
		get_viewport().set_input_as_handled()
		if prompt_action.has("fight"):
			want_fight.emit(String(prompt_action["fight"]))
		elif prompt_action.has("quiz"):
			want_quiz.emit(int(prompt_action["quiz"]))
		elif prompt_action.has("puzzle"):
			want_puzzle.emit(int(prompt_action["puzzle"]))


func place_name() -> String:
	var n := map.region_name(pos2())
	return n if n != "" else "Rope bridge"


func save_position() -> Dictionary:
	return {"x": cube.position.x, "z": cube.position.z, "yaw": yaw}


func restore_position(d: Dictionary) -> void:
	if d.has("x"):
		var p := Vector2(float(d["x"]), float(d["z"]))
		if map.walkable(p):
			place(p, float(d.get("yaw", PI)))
			return
	place(Vector2(0, 1.5), PI)
