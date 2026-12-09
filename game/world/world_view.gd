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
# Steady turning (9 Dec list, i_spin): the way "up" points is taken once, when a key or
# the stick starts pointing a new way, and kept while it is held. Holding right walks
# the cube to the right in a straight line while the camera swings round behind it;
# it no longer turns in circles. A short tap turns the cube the whole way.
var face_target := PI         # the facing the cube turns toward, held after a tap
var travel_yaw := PI          # the way the cube last really went; the camera follows it
var move_frame := PI          # the way "up" meant when the current press began
var frame_key := -99          # which of 8 ways the press points (-99: no press)
var cam_off := 0.0            # the camera's sideways swing from straight behind
var bridge_push := 0.0        # seconds the cube has pushed into a bridge end
var _cam_look := Vector3.ZERO  # the point the camera looks at, eased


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
	# The walking cube's own light, high under the roof and soft: close over the cube
	# it turned the cube's top and the floor round it white (owner's list, 9 Dec).
	var follow_light := Look.omni("follow_light")
	follow_light.position = Vector3(0, Look.number("follow_light_height", 2.3), 0)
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
	face_target = facing
	travel_yaw = facing
	move_frame = facing
	frame_key = -99
	cam_off = 0.0
	bridge_push = 0.0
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
		# Up goes the way the camera is turning to look when the press begins, and that
		# way is kept while the press is held (steady turning, see face_target).
		var key := press_key(input)
		if key != frame_key:
			frame_key = key
			move_frame = travel_yaw
		var dir := walk_direction(move_frame, input)
		face_target = atan2(dir.x, dir.y)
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
		# The camera follows the way the cube really goes, and only where there is room
		# to go on: stepping to the side of a passage, or pushing into a wall, turns the
		# cube but not the view, so the child does not end up staring at the wall.
		var went := pos2() - from
		if went.length() > 0.3 * sp * delta and map.clear_run(pos2(), went.normalized(), tv("camera_follow_room")) >= tv("camera_follow_room"):
			travel_yaw = atan2(went.x, went.y)
		moved_dir = dir
		hop += delta * 13.0
		cube.position.y = 0.12 * absf(sin(hop))
		step_clock -= delta
		if step_clock <= 0.0:
			var running := Input.is_action_pressed("run")
			step_clock = 0.22 if running else 0.32
			Sound.play("step_run" if running else "step_stone")
		_check_bridge(dir, delta)
	else:
		cube.position.y = move_toward(cube.position.y, 0.0, delta)
		moved_dir = Vector2.ZERO
		frame_key = -99
		bridge_push = 0.0
	# The cube keeps turning after a short tap, so one tap turns it the whole way.
	yaw = lerp_angle(yaw, face_target, minf(1.0, delta * 12.0))
	cube.rotation.y = yaw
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


## A crossing starts only after the cube has pushed on at the bridge end for a moment
## (tuning "bridge_start_hold"), so turning near a bridge end no longer sends the cube
## back over by mistake (9 Dec list, i_rebridge).
func _check_bridge(dir: Vector2, delta: float) -> void:
	var hit := map.bridge_end_at(pos2())
	if hit.is_empty():
		bridge_push = 0.0
		return
	var b: Dictionary = hit["bridge"]
	var start: Vector2 = b["a"] if hit["from_a"] else b["b"]
	var other: Vector2 = b["b"] if hit["from_a"] else b["a"]
	if dir.dot((other - start).normalized()) <= 0.5:
		bridge_push = 0.0
		return
	bridge_push += delta
	if bridge_push >= tv("bridge_start_hold"):
		bridge_push = 0.0
		active = false
		want_bridge.emit(String(b["id"]), bool(hit["from_a"]))


## Which of eight ways a press points, so a new way can be told from the same one held.
static func press_key(input: Vector2) -> int:
	return posmod(int(round(atan2(input.x, -input.y) / (PI / 4.0))), 8)


## The way to walk on the floor for a press, with "up" meaning the facing `frame`.
static func walk_direction(frame: float, input: Vector2) -> Vector2:
	var fwd := Vector2(sin(frame), cos(frame))
	var right := Vector2(-fwd.y, fwd.x)
	return (fwd * -input.y + right * input.x).normalized() * minf(1.0, input.length())


## How far behind the cube the camera can stand looking the way `angle` faces: it never
## goes through a wall or out over a gap (as the sample did), keeps clear of the side
## walls (9 Dec list, i_cam: walls filled the sides), and does not leave a big room
## (hall, quiz room, combat room) through a doorway into a narrow passage.
func room_behind(p: Vector2, angle: float) -> float:
	var fx := sin(angle)
	var fz := cos(angle)
	var start := map.region_at(p)
	var kind := String(map.region_info(p).get("kind", ""))
	var big := kind in ["hall", "dot", "combat"]
	var home := start
	var back := 0.6
	var q := 0.6
	while q <= tv("camera_back_max"):
		var c := Vector2(p.x - fx * q, p.y - fz * q)
		var id := map.region_at(c)
		if not map.walkable(c) or (id != home and not map.near_door(c, 1.3)):
			break
		if big and id != start:
			break
		if kind != "hall" and _lamp_between(p, c):
			break     # looking back into the hall from a passage: stop short of its lamps
		home = id
		back = q
		q += 0.2
	return back


## Whether one of the hall's karma lamps stands close to the line from the cube to a
## camera spot (the camera stops short of it, so a lamp never fills the picture).
func _lamp_between(p: Vector2, c: Vector2) -> bool:
	for l in map.lamps:
		var lp: Vector2 = l["pos"]
		if lp.distance_to(Geometry2D.get_closest_point_to_segment(lp, p, c)) < tv("camera_lamp_clear"):
			return true
		if lp.distance_to(c) < tv("camera_lamp_room"):
			return true     # the camera itself would stand at the lamp's side
	return false


## The camera's swing from straight behind: when the space right behind the cube is
## short (a wall, a doorway, a small room), it looks a little from one side, where there
## is more room, so the cube is not seen from just above (9 Dec list, i_cam).
func best_swing(p: Vector2, angle: float) -> float:
	if room_behind(p, angle) >= tv("camera_room_ok"):
		return 0.0
	var pen := tv("camera_swing_cost")
	var best := cam_off
	var best_score := room_behind(p, angle + cam_off) - pen * absf(cam_off) + 0.4   # stay put unless clearly better
	for off in [0.0, -0.4, 0.4, -0.8, 0.8, -1.2, 1.2, -1.57, 1.57]:
		var score := room_behind(p, angle + float(off)) - pen * absf(float(off))
		if score > best_score:
			best_score = score
			best = float(off)
	return best


## Moves a camera spot sideways (across the way it looks) until it is clear of both
## side walls, so a wall never fills half the picture (9 Dec list, i_cam).
func off_walls(c: Vector2, angle: float) -> Vector2:
	var side := Vector2(-cos(angle), sin(angle))
	var clear := tv("camera_side_clear")
	for i in range(8):
		var left_ok := map.walkable(c + side * clear)
		var right_ok := map.walkable(c - side * clear)
		if left_ok == right_ok:
			break     # both clear, or a gap too narrow to help: leave it
		c += side * (-0.1 if not left_ok else 0.1)
	return c


func _update_camera(delta: float, snap: bool) -> void:
	var d := wrapf(travel_yaw - cam_yaw, -PI, PI)
	cam_yaw += d * minf(1.0, delta * tv("turn_rate"))
	var p := pos2()
	var want_off := best_swing(p, cam_yaw)
	cam_off = want_off if snap else lerp_angle(cam_off, want_off, minf(1.0, delta * 2.5))
	var view := cam_yaw + cam_off
	var fx := sin(view)
	var fz := cos(view)
	var back := maxf(tv("camera_back_min"), room_behind(p, view) - 0.45)
	var spot := off_walls(Vector2(p.x - fx * back, p.y - fz * back), view)
	var target := Vector3(spot.x, tv("camera_height"), spot.y)
	var kk := back / 5.75
	var look := Vector3(p.x + fx * (0.6 + 3.4 * kk), 0.5 + 0.8 * kk, p.y + fz * (0.6 + 3.4 * kk))
	# At a fight door the camera stands to the side, so the child sees both cubes side by
	# side, as in the video (9 Dec list, i_cam / fight door view).
	var door := _door_view(p)
	if not door.is_empty():
		target = door["pos"]
		look = door["look"]
	if snap:
		camera.position = target
		_cam_look = look
	else:
		camera.position = camera.position.lerp(target, minf(1.0, delta * 6.0))
		_cam_look = _cam_look.lerp(look, minf(1.0, delta * 7.0))
	camera.look_at(_cam_look, Vector3.UP)
	_place_gunas(delta, snap)



## The view from the side of the cube and the karma at a combat room's carpet, or {}.
func _door_view(p: Vector2) -> Dictionary:
	var info := map.region_info(p)
	if String(info.get("kind", "")) != "combat":
		return {}
	var c := map.combat_room(String(info["karma"]))
	if p.distance_to(c["carpet"]) > tv("door_view_reach") or not dungeon.karma_cubes[c["karma"]].visible:
		return {}
	var k: Vector2 = c["karma_spot"]
	var mid := (p + k) * 0.5
	var across := (k - p).normalized()
	var at := mid
	var most := -1.0
	for side: Vector2 in [Vector2(-across.y, across.x), Vector2(across.y, -across.x)]:
		# Stand on the side with more floor, clear of the wall.
		var dist := 0.6
		while dist + 0.2 <= tv("door_view_back") and map.walkable(mid + side * (dist + 0.2 + tv("camera_side_clear"))):
			dist += 0.2
		if dist > most:
			most = dist
			at = mid + side * dist
	return {"pos": Vector3(at.x, tv("door_view_height"), at.y), "look": Vector3(mid.x, 0.6, mid.y)}


## Freed Gunas trail round the cube; they keep out of the camera's way so they never
## fill the picture in a small room (9 Dec list, i_gunacam).
func _place_gunas(delta: float, snap: bool) -> void:
	var lead := cube.position + Vector3(0, 1.6, 0)
	var r := tv("guna_ring")
	var keep := tv("guna_camera_clear")
	for i in range(gunas.size()):
		var g := gunas[i]
		var a := Time.get_ticks_msec() / 1000.0 * 1.3 + i * TAU / maxf(1.0, gunas.size())
		var want := lead + Vector3(cos(a) * r, 0.25 * sin(a * 2.0), sin(a) * r)
		want = clear_of(want, camera.position, keep)
		g.position = want if snap else g.position.lerp(want, minf(1.0, delta * 4.0))


## `pos` moved straight away from `eye` until it is at least `keep` from it.
static func clear_of(pos: Vector3, eye: Vector3, keep: float) -> Vector3:
	var off := pos - eye
	if off.length() >= keep:
		return pos
	if off.length() < 0.001:
		off = Vector3(0, -1, 0)
	return eye + off.normalized() * keep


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
