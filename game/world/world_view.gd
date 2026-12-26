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
var wide: WideView      # keeps the camera's width of view; its angle widens when close (close_fov)
var env: WorldEnvironment
var gunas: Array[Node3D] = []
var active := true:
	set(v):
		# Back in the world after a box, a quiz or a puzzle, Enter or A is not heard for
		# a moment: an A pressed to close "New move!" re-opened the puzzle the cube
		# still stood on (final play, 9 Dec).
		if v and not active:
			choose_ready_at = Time.get_ticks_msec() / 1000.0 + float(tuning.get("choose_after_resume", {}).get("value", 0.4))
			# A walking key still held from before (closing a quiz, a fight's box, a bridge
			# crossing) is not walked on until it is let go: it had carried the cube into
			# the quiz board, behind a karma or into a crate corner (wide test, 9 Dec).
			walk_held = Input.get_vector("move_left", "move_right", "move_up", "move_down").length() > 0.15
		active = v
var choose_ready_at := 0.0
var walk_held := false         # a key held from before the world came back; ignored till let go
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
var toward_clock := 0.0       # seconds the cube has walked on toward the screen
var _cam_look := Vector3.ZERO  # the point the camera looks at, eased
# The camera's place round the cube, eased with a gentle start and stop: its angle
# (seen from above), flat distance and height, each with its speed.
var _orbit := Vector3.ZERO      # x: angle, y: flat distance, z: height
var _orbit_v := Vector3.ZERO
var _in_way := 0.0               # how long a thing has stood in the camera's way, 0 to 1
var _room_key := "?"          # the room whose big name is hidden (the cube is in it)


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
	env.environment = Look.dungeon_environment()
	add_child(env)
	dungeon = Dungeon.make(t, map)
	# Made to be seen from above (title page, ending). From a walkway it was seen edge on,
	# a yellow lump over the clouds, so it waits for the ending (2026-12-26).
	dungeon.siddhashila.visible = false
	add_child(dungeon)
	Paint.in_dungeon = true      # the cube takes the light of the lanterns it walks under
	cube = CubeActor.make(cube_colour, "", CubeActor.world_size())
	Paint.in_dungeon = false
	cube.floor_at_zero = true
	add_child(cube)
	# The walking cube's own light, high under the roof and soft: close over the cube
	# it turned the cube's top and the floor round it white (owner's list, 9 Dec).
	var follow_light := Look.omni("follow_light")
	follow_light.position = Vector3(0, Look.number("follow_light_height", 2.3), 0)
	cube.add_child(follow_light)
	camera = Camera3D.new()
	camera.fov = tv("camera_fov")
	wide = WideView.under(camera)
	camera.near = 0.1
	camera.far = 400
	add_child(camera)
	camera.current = true


func place(p: Vector2, facing: float) -> void:
	_room_seen.clear()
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
	_update_room_name()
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


## The walking input, or none while a key held from before is still down; letting
## go of every walking key ends that.
func held_input(input: Vector2) -> Vector2:
	if walk_held:
		if input.length() <= 0.15:
			walk_held = false
		return Vector2.ZERO
	return input


## The walking runs once for every picture drawn, not at Godot's fixed 60 steps a
## second. With the fixed steps the cube and the camera moved on only some pictures
## on a screen faster than 60 a second (on 144 a second, they stood still on more than
## half of them), which the eye reads as a slight lag (owner, 2026-12-22: "I feel bit
## lag not serious"). A long picture is cut into slices of at most STEP_MOST, so the
## walk, the walls and the bridges work exactly as with the fixed steps (DEC-117).
const STEP_MOST := 1.0 / 60.0


func _process(delta: float) -> void:
	var left := delta
	while left > 0.0:
		var d := minf(left, STEP_MOST)
		walk_step(d)
		left -= d


## One slice of walking, `delta` seconds long (at most STEP_MOST).
func walk_step(delta: float) -> void:
	if not active:
		return
	var input := held_input(Input.get_vector("move_left", "move_right", "move_up", "move_down"))
	var moving := input.length() > 0.15
	if moving:
		# Up goes the way the camera is turning to look when the press begins, and that
		# way is kept while the press is held (steady turning, see face_target).
		var key := press_key(input)
		if key != frame_key:
			frame_key = key
			# "Up" is the way the picture looks when the press begins (the camera's own
			# facing on the floor, its side swing and the fight-door view included), so
			# right always starts the cube to the right of the screen (play test 2, 9 Dec).
			move_frame = view_yaw()
		var dir := steer_to_bridge(pos2(), walk_direction(move_frame, input))
		face_target = atan2(dir.x, dir.y)
		var sp := (tv("run_speed") if Input.is_action_pressed("run") else tv("walk_speed")) * speed_factor
		var step := dir * sp * delta
		var from := pos2()
		var to := round_things(from, from + step)
		if fits(from, to):
			_move_to(to)
		elif fits(from, Vector2(to.x, from.y)):
			_move_to(Vector2(to.x, from.y))
		elif fits(from, Vector2(from.x, to.y)):
			_move_to(Vector2(from.x, to.y))
		# The camera follows the way the cube really goes, and only where there is room
		# to go on: stepping to the side of a passage, or pushing into a wall, turns the
		# cube but not the view, so the child does not end up staring at the wall.
		var went := pos2() - from
		var room_on := went.length() > 0.3 * sp * delta \
				and map.clear_run(pos2(), went.normalized(), tv("camera_follow_room")) >= tv("camera_follow_room")
		if room_on and follows(atan2(went.x, went.y), cam_yaw + cam_off, deg_to_rad(tv("camera_follow_angle"))):
			travel_yaw = atan2(went.x, went.y)
			toward_clock = 0.0
		elif room_on and String(map.region_info(pos2()).get("kind", "")) != "dot":
			# Walking on toward the screen, the camera comes round behind the cube after a
			# moment, so it is not left in front with the cube coming ever closer (owner,
			# 2026-12-18: "do not quickly change itself to get behind cube at a
			# distance"). Not in the quiz rooms, where it would look at a bridge.
			toward_clock += delta
			if toward_clock >= tv("camera_turn_round_after"):
				travel_yaw = atan2(went.x, went.y)
				toward_clock = 0.0
		else:
			toward_clock = 0.0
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
		toward_clock = 0.0
	# The cube keeps turning after a short tap, so one tap turns it the whole way.
	yaw = lerp_angle(yaw, face_target, minf(1.0, delta * 12.0))
	cube.rotation.y = yaw
	_update_camera(delta, false)
	_update_prompt()
	_update_room_name()


## Whether the cube may step from `from` to `to`: on floor and through doors
## (cube_radius), and with its whole body clear of the walls (cube_wall_reach). The
## walls are 0.34 m thick on the floor's edge and the cube 1.22 m wide, so with only
## cube_radius its body went about a third of a metre into a wall (owner, 2026-12-18:
## "Cube gets merged with walls."). A step that leaves the cube no nearer a wall is
## always allowed, so a cube put down near one can walk away; close by a door the old
## rule holds (cube_door_ease). Quiz rooms have no walls
## (their edge is open), so there only cube_radius counts.
func fits(from: Vector2, to: Vector2) -> bool:
	if not map.can_stand(from, to, tv("cube_radius")):
		return false
	# Right by a door the cube may come as close as before, so it still reaches a
	# bridge end beside the door post and goes through narrow doors.
	if map.near_door(to, tv("cube_door_ease")):
		return true
	var reach := tv("cube_wall_reach")
	var gap := wall_gap(to, reach)
	return gap >= reach - 0.02 or gap >= wall_gap(from, reach) - 0.001


## A step led round the things that stand on the floor (lamps, pillars, crates, a karma's
## cube): the cube slides along them instead of going through. A cube that is already
## inside one's room may always walk away from it.
func round_things(from: Vector2, to: Vector2) -> Vector2:
	if dungeon == null:
		return to
	for s: Array in dungeon.solids:
		var at: Vector2 = s[0]
		var shown := s[2] as Node3D
		if absf(at.x - to.x) > 1.0 or absf(at.y - to.y) > 1.0 or (shown != null and not shown.visible):
			continue
		if at.distance_to(to) < minf(float(s[1]), at.distance_to(from)):
			to = push_out(to, at, minf(float(s[1]), at.distance_to(from)))
	return to


## How far the nearest wall is from `p`, looked for in eight ways, up to `reach`.
func wall_gap(p: Vector2, reach: float) -> float:
	var home := map.region_at(p)
	if home <= 0 or String(map.regions[home]["kind"]) == "dot":
		return reach
	# The walls are straight, so a wall nearer than `reach` one way means the point at
	# `reach` that way is past it: most steps only look at the eight far points, and
	# only a way with a wall is searched (halving) for how near it is. Looking every
	# 5 cm all the way took 0.4 ms a step (speed walk, 18 Dec).
	var least := reach
	for i in range(8):
		var d := Vector2.from_angle(i * PI / 4.0)
		if _open(p + d * least, home):
			continue
		var lo := 0.0
		var hi := least
		while hi - lo > 0.01:
			var mid := (lo + hi) * 0.5
			if _open(p + d * mid, home):
				lo = mid
			else:
				hi = mid
		least = lo
	return least


func _open(q: Vector2, home: int) -> bool:
	if not map.walkable(q):
		return false
	var id := map.region_at(q)
	return id == home or map.near_door(q)


## The big name of the room the cube is in is hidden (final play, 9 Dec).
func _update_room_name() -> void:
	# The name of the room the cube is in, and of the room the camera stands in, are
	# hidden: walking out of a fight room the camera stayed inside, and the big name
	# showed cut off by the wall ("Jnanavaraniya Ro"; wide test, 9 Dec).
	var keys: Array[String] = [room_key_at(pos2())]
	if camera != null:
		keys.append(room_key_at(Vector2(camera.position.x, camera.position.z)))
	var key := ",".join(keys)
	if key != _room_key and dungeon != null:
		_room_key = key
		dungeon.hide_room_names(keys)


## The key of the room at a place ("combat:Ayu", "dot:2"), or "" outside rooms.
func room_key_at(p: Vector2) -> String:
	var info := map.region_info(p)
	match String(info.get("kind", "")):
		"combat":
			return "combat:" + String(info.get("karma", ""))
		"dot":
			return "dot:%d" % int(info.get("room", 0))
	return ""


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
	var hit := bridge_ahead(pos2())
	if hit.is_empty():
		bridge_push = 0.0
		return
	var b: Dictionary = hit["bridge"]
	var start: Vector2 = b["a"] if hit["from_a"] else b["b"]
	var other: Vector2 = b["b"] if hit["from_a"] else b["a"]
	if dir.dot((other - start).normalized()) <= 0.5:
		bridge_push = 0.0
		return
	# Walking toward the screen into a bridge end starts a crossing only after a longer
	# push: a short step back was the child going somewhere else (play test 2, 9 Dec,
	# a quiz room's bridge by mistake). Refusing it outright left a quiz room's bridge
	# that lay toward the camera impossible to start, as the camera does not come round
	# in the quiz rooms (owner, 2026-12-22: "Bridges to the room struggle to activate
	# sometimes because of camera position").
	var yv := view_yaw()
	var toward := dir.dot(Vector2(sin(yv), cos(yv))) < tv("bridge_view_dot")
	bridge_push += delta
	if bridge_push >= tv("bridge_start_hold_toward" if toward else "bridge_start_hold"):
		bridge_push = 0.0
		active = false
		want_bridge.emit(String(b["id"]), bool(hit["from_a"]))


## The bridge whose end the cube at `p` stands in front of, as bridge_end_at gives it,
## or {}: within `bridge_push_reach` before the end along the bridge, and within
## `bridge_push_side` to either side of it. A cube stopped at a quiz room's rim, a
## little to one side of a bridge, is about 1 m short of the end point, so measuring
## from the point alone never let a bridge start from a room (final play, 9 Dec).
func bridge_ahead(p: Vector2) -> Dictionary:
	for b in map.bridges:
		for from_a: bool in [true, false]:
			var start: Vector2 = b["a"] if from_a else b["b"]
			var other: Vector2 = b["b"] if from_a else b["a"]
			var dir := (other - start).normalized()
			var rel := p - start
			var along := rel.dot(dir)
			if along > -tv("bridge_push_reach") and along < 0.5 and absf(rel.dot(Vector2(-dir.y, dir.x))) < tv("bridge_push_side"):
				return {"bridge": b, "from_a": from_a}
	return {}


## A push roughly toward a bridge the cube stands in front of (bridge_ahead) is turned
## to go along the bridge and toward its middle line, so the cube lines itself up with
## the bridge instead of sliding along a room's rim or a corridor wall and away from
## it (final play, 9 Dec). A push toward the camera is lined up too (owner, 2026-12-22).
func steer_to_bridge(p: Vector2, dir: Vector2) -> Vector2:
	var hit := bridge_ahead(p)
	if hit.is_empty() or dir == Vector2.ZERO:
		return dir
	# Only when the push is blocked (a rim or a wall): free walking goes exactly the
	# screen's way (play test 2).
	if map.can_stand(p, p + dir.normalized() * 0.15, tv("cube_radius")):
		return dir
	var b: Dictionary = hit["bridge"]
	var start: Vector2 = b["a"] if hit["from_a"] else b["b"]
	var other: Vector2 = b["b"] if hit["from_a"] else b["a"]
	var bdir := (other - start).normalized()
	if dir.normalized().dot(bdir) <= 0.5:
		return dir
	var side := Vector2(-bdir.y, bdir.x)
	var lat := (p - start).dot(side)
	var steer := bdir - side * clampf(lat * 1.5, -1.0, 1.0)
	return steer.normalized() * dir.length()


## A facing for a cube put down at `p` with open floor ahead and room behind for the
## camera: the saved facing if it has both, else the straight way that has the most
## (play test 2, 9 Dec: after Continue the cube faced a wall, or stood with its back to
## a room's edge and the camera right on it).
func view_facing(p: Vector2, prefer: Vector2) -> Vector2:
	var best := prefer
	var most := -1.0
	for d: Vector2 in [prefer, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var score := minf(map.clear_run(p, d), 3.0) + minf(map.clear_run(p, -d), tv("camera_room_ok"))
		if d == prefer:
			score += 0.5
		if score > most:
			most = score
			best = d
	return best


## The way the camera looks, flat on the floor, as a facing (PI = north). This is what
## "up" on the screen means at this moment.
func view_yaw() -> float:
	var f := -camera.global_transform.basis.z if camera.is_inside_tree() else -camera.transform.basis.z
	if Vector2(f.x, f.z).length() < 0.05:
		return travel_yaw     # looking straight down: keep the last way
	return atan2(f.x, f.z)


## Whether the camera turns to follow travel the way `went`: only travel that goes
## away from the camera or to the side, never back toward it. Walking toward the screen
## (down) used to swing the camera right round, so "up" then pointed back the way the
## cube came; in a quiz room that pointed it at a bridge (play test 2, 9 Dec).
static func follows(went: float, cam: float, most: float) -> bool:
	return absf(wrapf(went - cam, -PI, PI)) <= most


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
func room_behind(p: Vector2, angle: float, walls_only := false) -> float:
	# The same place and way give the same answer: while the cube stands still the
	# camera asks the same questions every step (long play, 9 Dec). The way is rounded
	# to a thousandth of a radian, so a camera easing to rest still finds its answers.
	if p != _room_p:
		_room_p = p
		_room_seen.clear()
	var way := snappedf(wrapf(angle, -PI, PI), 0.001)
	var a := way + (100.0 if walls_only else 0.0)
	if _room_seen.has(a):
		return _room_seen[a]
	if _room_seen.size() > 400:
		_room_seen.clear()
	var back := _room_behind(p, way, walls_only)
	_room_seen[a] = back
	return back


## Answers already found for this place: way -> room. Cleared when the cube moves or is
## put somewhere (a defeated karma's cube no longer stands in the way).
var _room_p := Vector2(INF, INF)
var _room_seen: Dictionary = {}


func _room_behind(p: Vector2, angle: float, walls_only := false) -> float:
	var fx := sin(angle)
	var fz := cos(angle)
	var start := map.region_at(p)
	var kind := String(map.region_info(p).get("kind", ""))
	var big := kind in ["hall", "dot", "combat"]
	# A quiz room is an open round floor: behind a cube that has just come off one of
	# its bridges, the camera may stand out over that bridge. Kept on the landing, it
	# stood right on the cube, with the crates filling the side (round 5, 9 Dec).
	var room := int(map.region_info(p).get("room", 0)) if kind == "dot" else 0
	var home := start
	var back := 0.6
	var q := 0.6
	var most := tv("camera_back_max")
	var near := [] if walls_only else _props_near(p, most)
	while q <= most:
		var c := Vector2(p.x - fx * q, p.y - fz * q)
		var id := map.region_at(c)
		var air := room > 0 and not map.walkable(c) and map.over_bridge(c, room, tv("camera_bridge_half"))
		if air:
			id = start
		elif not map.walkable(c) or (id != home and not map.near_door(c, 1.3)):
			break
		if big and id != start:
			break
		if _blocked_by(near, p, c):
			break     # stop short of a hall lamp, a pillar, crate or board
		home = id
		back = q
		q += 0.2
	return back


## The hall lamps and quiz-room things that could stand in the camera's way from `p`
## out to `reach`, each as [place, clear, room, skip when at the cube]. Only these are
## checked step by step: checking every lamp and prop at every step of every look the
## camera tried took up to 50 ms a step by bridge ends, in quiz rooms and in the
## hall's corners, and the picture dropped to a few frames a second (long play, 9 Dec).
## The answers are the same as _prop_between's.
func _props_near(p: Vector2, reach: float) -> Array:
	var out: Array = []
	var lamp_clear := tv("camera_lamp_clear")
	var lamp_room := tv("camera_lamp_room")
	for l in map.lamps:
		var lp: Vector2 = l["pos"]
		if lp.distance_to(p) <= reach + maxf(lamp_clear, lamp_room):
			out.append([lp, lamp_clear, lamp_room, false])
	if dungeon == null:
		return out
	for pr in dungeon.camera_props:
		var at: Vector2 = pr["pos"]
		var shown := pr.get("node") as Node3D
		if shown != null and not shown.visible:
			continue     # a defeated karma is gone
		var clear := float(pr["clear"])
		var room := float(pr["room"])
		if at.distance_to(p) <= reach + maxf(clear, room):
			out.append([at, clear, room, true])
	return out


func _blocked_by(near: Array, p: Vector2, c: Vector2) -> bool:
	if near.is_empty():
		return false
	var skip := tv("camera_prop_skip")
	for e: Array in near:
		var at: Vector2 = e[0]
		if bool(e[3]) and at.distance_to(p) < 0.3:
			continue
		var clear := float(e[1])
		if clear > 0.0 and ahead_on_line(at, p, c, skip) and at.distance_to(Geometry2D.get_closest_point_to_segment(at, p, c)) < clear:
			return true
		if at.distance_to(c) < float(e[2]):
			return true
	return false


## Whether a thing the camera keeps clear of stands close to the line from the cube to
## a camera spot, or right beside the spot: the hall's karma lamps (with their stars),
## and a quiz room's pillars, crates and board. The camera stops short of it, so none
## fills the picture or stands between the camera and the cube (9 Dec list, i_cam; play
## test 2: in the hall's corners a lamp hid the cube; the quiz board). Then the camera
## swings to look from where there is room (best_swing), often from the hall's middle.
## A lamp or arm sign right by the camera is hidden as well (Dungeon.near_hide).
func _prop_between(p: Vector2, c: Vector2) -> bool:
	for l in map.lamps:
		var lp: Vector2 = l["pos"]
		# A lamp right beside the cube that the line goes away from is not "between":
		# before, with the cube by a lamp every line counted as blocked, so in the hall's
		# corners the camera dropped right onto the cube (final play, 9 Dec).
		if ahead_on_line(lp, p, c, tv("camera_prop_skip")) and lp.distance_to(Geometry2D.get_closest_point_to_segment(lp, p, c)) < tv("camera_lamp_clear"):
			return true
		if lp.distance_to(c) < tv("camera_lamp_room"):
			return true     # the camera itself would stand at the lamp's side
	if dungeon == null:
		return false
	for pr in dungeon.camera_props:
		var at: Vector2 = pr["pos"]
		if at.distance_to(p) < 0.3:
			continue
		var shown := pr.get("node") as Node3D
		if shown != null and not shown.visible:
			continue     # a defeated karma is gone
		var clear := float(pr["clear"])
		if clear > 0.0 and ahead_on_line(at, p, c, tv("camera_prop_skip")) and at.distance_to(Geometry2D.get_closest_point_to_segment(at, p, c)) < clear:
			return true
		if at.distance_to(c) < float(pr["room"]):
			return true
	return false


## Whether a thing at `at` lies along the line from the cube `p` toward the camera spot
## `c`, past the cube by more than `camera_prop_skip` (tuning), not beside or behind it.
static func ahead_on_line(at: Vector2, p: Vector2, c: Vector2, skip: float) -> bool:
	var seg := c - p
	if seg.length() < 0.001:
		return false
	return (at - p).dot(seg.normalized()) > skip


## The camera's swing from straight behind: when the space right behind the cube is
## short (a wall, a doorway, a small room), it looks a little from one side, where there
## is more room, so the cube is not seen from just above (9 Dec list, i_cam).
func best_swing(p: Vector2, angle: float) -> float:
	# The hall asks for more room: its lamps stand near the walls, and a camera close
	# behind the cube there shows a lamp's head filling the picture (final play, 9 Dec).
	# Only in the hall's corners, where its lamps stand.
	var kind := String(map.region_info(p).get("kind", ""))
	var hall := kind == "hall" and minf(absf(p.x), absf(p.y)) > tv("hall_corner")
	var ok := tv("camera_room_ok_hall" if hall else "camera_room_ok")
	# In a fight room or a quiz room the camera looks for a far view sooner (owner,
	# 2026-12-20: "Make sure Camera is at sufficient distance all time").
	if kind in ["combat", "dot"]:
		ok = maxf(ok, tv("camera_room_ok_rooms"))
	if room_behind(p, angle) >= ok:
		return 0.0
	var pen := tv("camera_swing_cost")
	var best := cam_off
	var best_score := room_behind(p, angle + cam_off) - pen * absf(cam_off) + 0.4   # stay put unless clearly better
	var offs := [0.0, -0.4, 0.4, -0.8, 0.8, -1.2, 1.2, -1.57, 1.57]
	# Standing still it may look from in front, where the room is; not in a fight room,
	# where the karma would end up behind the camera.
	if moved_dir == Vector2.ZERO and kind != "combat":
		offs += [-2.2, 2.2, PI]
	# In the hall the camera may also look from the hall's middle, the way with the most
	# room, between the lamps (final play, 9 Dec: in the corners it dropped onto the cube).
	var middle := NAN
	if hall:
		middle = wrapf(atan2(p.x, p.y) - angle, -PI, PI)
		offs.append(middle)
	for off in offs:
		var score := room_behind(p, angle + float(off)) - pen * absf(float(off))
		if float(off) == middle:
			# The view from the hall's middle costs no swing and is preferred: other long
			# views there end in an arm's doorway, with its wall edge filling one side.
			score = room_behind(p, angle + middle) + tv("camera_hall_middle_bonus")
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
	var follow := travel_yaw
	var aim := board_aim(pos2())
	if moved_dir == Vector2.ZERO and not is_nan(aim):
		follow = aim
	var d := wrapf(follow - cam_yaw, -PI, PI)
	cam_yaw += d * minf(1.0, delta * tv("turn_rate"))
	var p := pos2()
	var own := room_camera(p, delta, snap)
	if _fresh_view:
		_fresh_view = false
		snap = true
		if own.is_empty():
			cam_yaw = follow
	elif own.is_empty() and not snap and _cut >= 1.0 and moved_dir != Vector2.ZERO and no_way_round(p, follow):
		_cut = 0.0
		_turn_cut = true
	var want_off := best_swing(p, cam_yaw) if own.is_empty() else 0.0
	if not own.is_empty():
		# The room's camera decides the view; "up" and the way out follow from it.
		cam_yaw = float(own["yaw"])
		travel_yaw = cam_yaw
		cam_off = 0.0
	if absf(want_off) > 1.6:
		# A big swing becomes the camera's new way to look, eased round from where it is,
		# so it does not swing back as soon as the cube moves on (play test 2, 9 Dec).
		cam_yaw = wrapf(cam_yaw + want_off, -PI, PI)
		cam_off -= want_off
		travel_yaw = cam_yaw
		want_off = 0.0
	cam_off = want_off if snap else lerp_angle(cam_off, want_off, minf(1.0, delta * tv("camera_swing_rate")))
	var view := cam_yaw + cam_off
	var fx := sin(view)
	var fz := cos(view)
	# A lamp or pillar that crosses the view for a moment does not pull the camera in:
	# only one that stays in the way does, gently. A wall still does at once. Before, a
	# lamp passing by made the camera dive at the cube and back within a third of a
	# second (seen frame by frame, 2026-12-26).
	var clear_room := room_behind(p, view, true)
	var room := room_behind(p, view)
	var hidden := room < clear_room - 0.3
	if snap:
		_in_way = 1.0 if hidden else 0.0
	else:
		_in_way = move_toward(_in_way, 1.0 if hidden else 0.0, delta / tv("camera_thing_patience"))
	room = lerpf(clear_room, room, smoothstep(0.4, 1.0, _in_way))
	var back := maxf(tv("camera_back_min"), room - 0.45)
	var spot := off_walls(Vector2(p.x - fx * back, p.y - fz * back), view)
	# With little room behind, the camera also rises (under the roofs), so it stays
	# further from the cube (owner, 2026-12-20: "sufficient distance all time").
	var rise := 1.0 - smoothstep(tv("camera_fov_close_at"), tv("camera_fov_far_at"), back)
	var target := Vector3(spot.x, lerpf(tv("camera_height"), tv("camera_height_close"), rise), spot.y)
	var kk := back / 5.75
	var look := Vector3(p.x + fx * (0.6 + 3.4 * kk), 0.5 + 0.8 * kk, p.y + fz * (0.6 + 3.4 * kk))
	# At a fight door the camera stands to the side, so the child sees both cubes side by
	# side, as in the video (9 Dec list, i_cam / fight door view).
	if not own.is_empty():
		target = own["pos"]
		look = own["look"]
	var door := _door_view(p)
	_turn_faces(door, delta, snap)
	var want := Vector3(atan2(target.x - p.x, target.z - p.y), Vector2(target.x - p.x, target.z - p.y).length(), target.y)
	if snap:
		_slide_v = Vector3.ZERO
		_pan_v = 0.0
		_orbit = want
		_orbit_v = Vector3.ZERO
		camera.position = target
		_cam_look = look
	elif not own.is_empty():
		# Straight across its own room's floor: the room is one plain box, so this never
		# meets a wall; circling the cube did (2026-12-26).
		var ease_to := tv("room_camera_rate")
		var ax := smooth_damp(camera.position.x, target.x, _slide_v.x, ease_to, delta)
		var ay := smooth_damp(camera.position.y, target.y, _slide_v.y, ease_to, delta)
		var az := smooth_damp(camera.position.z, target.z, _slide_v.z, ease_to, delta)
		camera.position = Vector3(ax.x, ay.x, az.x)
		_slide_v = Vector3(ax.y, ay.y, az.y)
		# It turns its head at a pace the eye can follow, never spinning when the cube
		# walks by right under it.
		var here2 := Vector2(ax.x, az.x)
		var to_look := Vector2(look.x, look.z) - here2
		var was := Vector2(_cam_look.x, _cam_look.z) - here2
		var now_yaw := atan2(was.x, was.y)
		var to_yaw := now_yaw + wrapf(atan2(to_look.x, to_look.y) - now_yaw, -PI, PI)
		var yy := smooth_damp(now_yaw, to_yaw, _pan_v, tv("room_camera_rate"), delta)
		var cap := tv("room_camera_pan_most")
		if absf(yy.x - now_yaw) > cap * delta:
			yy = Vector2(now_yaw + signf(yy.x - now_yaw) * cap * delta, signf(yy.x - now_yaw) * cap)
		_pan_v = yy.y
		var out := lerpf(was.length(), maxf(1.9, to_look.length()), minf(1.0, delta * 5.0))
		_cam_look = Vector3(here2.x + sin(yy.x) * out, lerpf(_cam_look.y, look.y, minf(1.0, delta * 5.0)), here2.y + cos(yy.x) * out)
	else:
		# The camera goes round the cube at its distance, easing in and out, so a
		# swing behind the cube never passes right by it: going straight from spot to
		# spot it passed 0.4 m from the cube and the view whipped round (owner,
		# 2026-12-22: "Camera angle do not change as smoothly with player controls").
		# It moves with the cube, so it keeps up with a faster cube (after Kevalgyan).
		var rate := tv("camera_orbit_rate")
		want.x = _orbit.x + wrapf(want.x - _orbit.x, -PI, PI)
		if _turn_cut:
			# It waits on its side while the light dips, out of the walls there.
			want = Vector3(_orbit.x, minf(_orbit.y, maxf(1.0, room_behind(p, _orbit.x + PI, true) - 0.3)), _orbit.z)
		var a := smooth_damp(_orbit.x, want.x, _orbit_v.x, rate, delta)
		# Never faster than the eye can follow: in a corner it swung a third of the way
		# round and back in under half a second (seen frame by frame, 2026-12-26).
		var most := tv("camera_orbit_most")
		if absf(a.x - _orbit.x) > most * delta:
			a = Vector2(_orbit.x + signf(a.x - _orbit.x) * most * delta, signf(a.x - _orbit.x) * most)
		# Its distance eases faster than its angle: coming in (a wall behind), so it
		# does not lag into the wall; going out, so it is soon well back again.
		# Fast only when it would stand in a wall where it is now; else it comes in gently.
		# On a big swing it first comes in to the tightest distance on its way round, so it
		# does not cut through a wall's corner (2026-12-26).
		var swing := want.x - _orbit.x
		if absf(swing) > tv("camera_big_swing"):
			for i in range(1, 6):
				want.y = minf(want.y, maxf(1.6, room_behind(p, _orbit.x + PI + swing * i / 6.0, true) - 0.3))
		var pressed := want.y < _orbit.y and room_behind(p, _orbit.x + PI, true) - 0.3 < _orbit.y
		var dd := smooth_damp(_orbit.y, want.y, _orbit_v.y, rate * (4.0 if pressed else (0.75 if want.y < _orbit.y else 1.5)), delta)
		var h := smooth_damp(_orbit.z, want.z, _orbit_v.z, rate, delta)
		_orbit = Vector3(wrapf(a.x, -PI, PI), dd.x, h.x)
		_orbit_v = Vector3(a.y, dd.y, h.y)
		camera.position = Vector3(p.x + sin(_orbit.x) * _orbit.y, _orbit.z, p.y + cos(_orbit.x) * _orbit.y)
		# Its path never passes through a pillar or a karma: easing round, it had cut
		# through a quiz room's pillar (wide test, 9 Dec).
		camera.position = keep_off_props(camera.position)
		_cam_look = _cam_look.lerp(look, minf(1.0, delta * 7.0))
	camera.look_at(_cam_look, Vector3.UP)
	var dist := Vector2(camera.position.x - p.x, camera.position.z - p.y).length()
	wide.set_fov(close_fov(dist))
	_place_gunas(delta, snap)


## One step of a smooth follow with no overshoot (a critically damped spring): from
## `cur`, moving at `vel`, toward `target`; `rate` is how quickly it gets there (about
## 4.7 / rate seconds to come within 5%). Returns [new value, new speed].
static func smooth_damp(cur: float, target: float, vel: float, rate: float, dt: float) -> Vector2:
	var x := rate * dt
	var e := 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
	var change := cur - target
	var temp := (vel + rate * change) * dt
	return Vector2(target + (change + temp) * e, (vel - rate * temp) * e)


## The walking camera's angle of view: wider when it has to stand close to the cube
## (a fight room, a wall right behind), so the cube does not fill the picture and more
## of the room shows (owner, 2026-12-20: "camera is too close", in the Antaraya Room).
func close_fov(dist: float) -> float:
	var k := smoothstep(tv("camera_fov_close_at"), tv("camera_fov_far_at"), dist)
	return lerpf(tv("camera_fov_close"), tv("camera_fov"), k)



## A fight room's own camera, or {} anywhere else. The rooms are small, so the camera
## does not chase the cube there: it stands on one side of the room, the side with the
## most floor, turns to keep the cube and the karma in view, and is only nudged along the
## wall when the cube walks right up to it. Before, the best side was worked out anew for
## every picture, and the camera jumped from one side to the other (2026-12-26).
var _dolly := Vector2.ZERO
var _dolly_room := ""
var _dolly_homes := {}
var _slide_v := Vector3.ZERO   # how fast the room camera is sliding
var _pan_v := 0.0              # and turning


func room_camera(p: Vector2, delta: float, snap: bool) -> Dictionary:
	var karma := _room_with_camera(p, delta, snap)
	if karma == "":
		_dolly_room = ""
		return {}
	var c := map.combat_room(karma)
	if not _dolly_homes.has(karma):
		_dolly_homes[karma] = _room_side(c)
	var home: Vector2 = _dolly_homes[karma]
	if snap or _dolly_room != karma:
		_dolly = home
	_dolly_room = karma
	_dolly = _dolly.lerp(home, minf(1.0, delta * tv("room_camera_return")))
	var inside := map.region_rect(int(c["id"])).grow(-tv("camera_side_clear"))
	var k: Vector2 = c["karma_spot"]
	var here: bool = dungeon.karma_cubes[karma].visible
	for i in range(4):
		_dolly = push_out(_dolly, p, tv("room_camera_near"))
		if here:
			_dolly = push_out(_dolly, k, tv("room_camera_karma"))
			_dolly += beside(_dolly, p, k, tv("room_camera_clear_line"))
		_dolly = _dolly.clamp(inside.position, inside.end)
	# It looks between the two cubes; with the karma gone, a little toward the middle.
	var other: Vector2 = k if here else c["carpet"]
	# The nearer the cube is to the camera, the more it looks at the cube alone.
	var mid := p.lerp(other, (0.5 if here else 0.2) * smoothstep(1.8, 4.2, _dolly.distance_to(p)))
	var near := smoothstep(tv("room_camera_near") + 1.6, tv("room_camera_near") - 0.4, _dolly.distance_to(p))
	var to := mid - _dolly
	return {"pos": Vector3(_dolly.x, lerpf(tv("room_camera_height"), tv("camera_height_close"), near), _dolly.y),
		"look": Vector3(mid.x, 0.6, mid.y), "yaw": atan2(to.x, to.y)}


## The step sideways that lets a camera at `from` see past `thing` to `to` by `clear`
## metres (nothing if it does not stand between them).
static func beside(from: Vector2, to: Vector2, thing: Vector2, clear: float) -> Vector2:
	var line := to - from
	var along := line.normalized()
	var at := (thing - from).dot(along)
	if at <= 0.0 or at >= line.length():
		return Vector2.ZERO
	var off := thing - (from + along * at)
	if off.length() >= clear:
		return Vector2.ZERO
	var away := -off.normalized() if off.length() > 0.01 else along.orthogonal()
	# The camera is the far end of the line, so it moves further than the gap it needs.
	return away * (clear - off.length()) * line.length() / maxf(0.5, line.length() - at)


## Whether the camera would have to pass through a wall to come round behind a cube at `p`
## that now goes the way `goal`: turning right round in a passage 3 m wide, it was outside
## the dungeon for most of a second (seen frame by frame, 2026-12-26). Then the view
## changes under a dip of the light instead.
func no_way_round(p: Vector2, goal: float) -> bool:
	var swing := wrapf(goal + PI - _orbit.x, -PI, PI)
	if absf(swing) < tv("camera_cut_from") or String(map.region_info(p).get("kind", "")) != "corridor":
		return false
	for i in range(1, 6):
		if room_behind(p, _orbit.x + PI + swing * i / 6.0, true) < tv("camera_cut_room"):
			return true
	return false


## The way to look on stepping out of a fight room: along the passage, with room for the
## camera behind the cube and the longest view ahead, not at the wall across it or back
## through the door posts (2026-12-26).
func open_way(p: Vector2) -> float:
	var best := yaw
	var most := -99.0
	for i in range(4):
		var a := i * PI * 0.5
		var score := minf(room_behind(p, a, true), 5.0) + 0.25 * map.clear_run(p, Vector2(sin(a), cos(a)), 12.0)
		if score > most:
			most = score
			best = a
	return best


## Whose fight room's camera shows the cube at `p` ("" : the walking camera). Going from
## one to the other is a cut under a quick, soft dip of the light, not a flight through
## the wall between them; the way the held key walks the cube stays the same. A step back
## and forth on the threshold changes nothing.
var _cut := 1.0                # 0 to 1: how far the dip has come; 1 is done
var _veil: ColorRect
var _turn_cut := false         # the dip is for turning right round in a narrow passage


func _room_with_camera(p: Vector2, delta: float, snap: bool) -> String:
	var info := map.region_info(p)
	var now := String(info["karma"]) if String(info.get("kind", "")) == "combat" else ""
	if snap:
		_cut = 1.0
		_turn_cut = false
		_show_dip()
		return now
	var want := _dolly_room
	if now != _dolly_room:
		# A little past the doorway decides, each way, so standing in it never flickers;
		# before that the door posts and walls would hide the cube.
		var edge: Rect2 = map.region_rect(int(map.combat_room(now if now != "" else _dolly_room)["id"]))
		var past := edge.grow(-0.08).has_point(p) if now != "" else not edge.grow(0.2).has_point(p)
		if past:
			want = now
	var half := 0.36
	if _cut >= 1.0:
		if want == _dolly_room:
			return want
		_cut = 0.0
	var before := _cut
	_cut = minf(1.0, _cut + delta / tv("room_camera_dip"))
	_show_dip()
	if before < half and _cut >= half and _turn_cut:
		_turn_cut = false
		_fresh_view = true
		if want == _dolly_room:
			return want
	if before < half and _cut >= half and want != _dolly_room:
		_fresh_view = true
		if want == "":
			cam_yaw = open_way(p)
			travel_yaw = cam_yaw
		return want
	return _dolly_room


var _fresh_view := false       # the next picture starts from its new spot, not eased


func _show_dip() -> void:
	if _veil == null:
		if _cut >= 1.0:
			return
		var layer := CanvasLayer.new()
		layer.layer = 0
		_veil = ColorRect.new()
		_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
		_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_veil)
		add_child(layer)
	var dark := smoothstep(0.0, 0.33, _cut) * (1.0 - smoothstep(0.42, 1.0, _cut))
	_veil.color = Color(0.03, 0.02, 0.09, dark)
	_veil.visible = _cut < 1.0


## The spot on the bridge side of a fight room, so its camera sees the doorway to the
## corridor and a cube that leaves by it: inside the room (never out in its doorway: play
## test 2, 9 Dec, a door post hid the child's cube), clear of the walls; a little toward a
## corner if that is further.
func _room_side(c: Dictionary) -> Vector2:
	var p: Vector2 = c["carpet"]
	var k: Vector2 = c["karma_spot"]
	var mid := (p + k) * 0.5
	var at := mid
	var most := -99.0
	for side: Vector2 in [Vector2(c["u_dir"])]:
		for tilt: float in [0.0, 0.5, -0.5]:
			var dirv := side.rotated(tilt)
			var dist := 0.6
			while dist + 0.2 <= tv("door_view_back"):
				var q := mid + dirv * (dist + 0.2 + tv("camera_side_clear"))
				if not map.walkable(q) or map.region_at(q) != int(c["id"]):
					break
				dist += 0.2
			var score := dist - 0.4 * absf(tilt)
			if score > most:
				most = score
				at = mid + dirv * dist
	return at


## At a fight room's carpet, with its karma still there: whose it is, or {}.
func _door_view(p: Vector2) -> Dictionary:
	var info := map.region_info(p)
	if String(info.get("kind", "")) != "combat":
		return {}
	var c := map.combat_room(String(info["karma"]))
	if p.distance_to(c["carpet"]) > tv("door_view_reach") or not dungeon.karma_cubes[c["karma"]].visible:
		return {}
	return {"karma": String(c["karma"]), "karma_spot": c["karma_spot"]}


## Standing at a quiz board, the camera looks at the board's face, from the room's
## middle out, so the board is seen face on, not edge on (play test 2, 9 Dec). NAN when
## not at a board.
func board_aim(p: Vector2) -> float:
	var info := map.region_info(p)
	if String(info.get("kind", "")) != "dot":
		return NAN
	var d := map.dot_room(int(info["room"]))
	# The quiz board, or the puzzle corner with its crates (after a puzzle the cube
	# stands there, and crates filled the sides of the picture).
	for key in ["board", "puzzle"]:
		var at: Vector2 = d[key]
		if p.distance_to(at) < tv("board_view_reach"):
			var out: Vector2 = at - d["centre"]
			return atan2(out.x, out.y)
	return NAN


## At a fight door's carpet both cubes turn part way from each other toward the camera,
## as in the fight's side view, so both faces show, never the karma's back (play test 2,
## 9 Dec). Away from the carpet the karma turns back to face its carpet.
var _faced_karma := ""


func _turn_faces(door: Dictionary, delta: float, snap: bool) -> void:
	var k := minf(1.0, delta * 5.0) if not snap else 1.0
	if door.is_empty():
		if _faced_karma != "":
			var c := map.combat_room(_faced_karma)
			var kc: Node3D = dungeon.karma_cubes[_faced_karma]
			var carpet: Vector2 = c["carpet"]
			var spot: Vector2 = c["karma_spot"]
			kc.rotation.y = atan2(carpet.x - spot.x, carpet.y - spot.y)
			_faced_karma = ""
		return
	_faced_karma = String(door["karma"])
	var kcube: Node3D = dungeon.karma_cubes[_faced_karma]
	var ks: Vector2 = door["karma_spot"]
	var cam := Vector2(camera.position.x, camera.position.z)
	var turn := tv("door_face_turn")
	kcube.rotation.y = lerp_angle(kcube.rotation.y, face_part_way(ks, pos2(), cam, turn), k)
	if moved_dir == Vector2.ZERO:
		face_target = face_part_way(pos2(), ks, cam, turn)


## The facing from `at` toward `other`, turned at most `turn` radians toward `cam`.
static func face_part_way(at: Vector2, other: Vector2, cam: Vector2, turn: float) -> float:
	var to_other := atan2(other.x - at.x, other.y - at.y)
	var to_cam := atan2(cam.x - at.x, cam.y - at.y)
	return to_other + clampf(wrapf(to_cam - to_other, -PI, PI), -turn, turn)


## Freed Gunas trail round the cube; they keep out of the camera's way so they never
## fill the picture in a small room (9 Dec list, i_gunacam).
func _place_gunas(delta: float, snap: bool) -> void:
	var lead := cube.position + Vector3(0, 1.6, 0)
	var r := tv("guna_ring")
	var keep := tv("guna_camera_clear")
	var head := cube.position + Vector3(0, 1.0, 0)
	for i in range(gunas.size()):
		var g := gunas[i]
		var a := Time.get_ticks_msec() / 1000.0 * 1.3 + i * TAU / maxf(1.0, gunas.size())
		var want := lead + Vector3(cos(a) * r, 0.25 * sin(a * 2.0), sin(a) * r)
		want.y += guna_lift(a, want, camera.position, head, tv("guna_line_clear"))
		want = clear_of(want, camera.position, keep)
		var at := want if snap else g.position.lerp(want, minf(1.0, delta * 4.0))
		# On its way in, too: a newly freed Guna flew in past the lens (play test 2).
		at = off_view_line(at, camera.position, cube.position + Vector3(0, 1.0, 0), tv("guna_line_clear"))
		g.position = clear_of(at, camera.position, keep)


## The camera spot moved out, along the floor, from any pillar, karma cube or lamp it
## stands too close to (each thing's "room" in palette.json camera_props).
func keep_off_props(at: Vector3) -> Vector3:
	if dungeon == null:
		return at
	var flat := Vector2(at.x, at.z)
	for pr in dungeon.camera_props:
		var shown := pr.get("node") as Node3D
		if shown != null and not shown.visible:
			continue
		flat = push_out(flat, pr["pos"], float(pr["room"]))
	return Vector3(flat.x, at.y, flat.y)


## `p` moved straight away from `from` until it is at least `room` from it.
static func push_out(p: Vector2, from: Vector2, room: float) -> Vector2:
	var off := p - from
	if room <= 0.0 or off.length() >= room:
		return p
	if off.length() < 0.001:
		off = Vector2(0, 1)
	return from + off.normalized() * room


## How far a circling Guna at ring angle `a` rises as it passes in front of the cube:
## nothing at the sides and back, smoothly up to `keep` over the line from the camera
## to the cube's head straight in front, so it glides over the line instead of being
## shoved off it (owner, 2026-12-18: "The guna balls circling the cube stutters when
## while circling it comens between the player and cube").
static func guna_lift(a: float, at: Vector3, eye: Vector3, head: Vector3, keep: float) -> float:
	var cam_a := atan2(eye.z - head.z, eye.x - head.x)
	var near := 1.0 - smoothstep(0.0, 1.0, absf(wrapf(a - cam_a, -PI, PI)))
	if near <= 0.0:
		return 0.0
	var flat_eye := Vector2(eye.x - head.x, eye.z - head.z).length()
	var flat_at := Vector2(at.x - head.x, at.z - head.z).length()
	var line_y := head.y + (eye.y - head.y) * clampf(flat_at / maxf(0.001, flat_eye), 0.0, 1.0)
	return maxf(0.0, line_y + keep - at.y) * near


## A Guna between the camera and the cube is lifted above the line from the camera
## to the cube's head, so it never hides the cube or fills the picture (wide test,
## 9 Dec: with the faster cube in a quiz room, big Gunas filled the screen).
## It is pushed straight out from the line to `keep`, and the room narrows to nothing
## near the cube's head, so a circling Guna glides round the line. Before, one just
## inside the room jumped up to `keep` above the line, and the next step fell back,
## so it stuttered as it passed in front of the cube (owner, 2026-12-18).
static func off_view_line(pos: Vector3, eye: Vector3, head: Vector3, keep: float) -> Vector3:
	var seg := head - eye
	var u := clampf((pos - eye).dot(seg) / maxf(0.0001, seg.length_squared()), 0.0, 1.0)
	if u <= 0.0 or u >= 0.85:
		return pos
	var room := keep * clampf((0.85 - u) / 0.25, 0.0, 1.0)
	var near := eye + seg * u
	var off := pos - near
	if off.length() >= room:
		return pos
	if off.length() < 0.001:
		off = Vector3.UP
	return near + off.normalized() * room


## `pos` moved straight away from `eye` until it is at least `keep` from it.
static func clear_of(pos: Vector3, eye: Vector3, keep: float) -> Vector3:
	var off := pos - eye
	if off.length() >= keep:
		return pos
	if off.length() < 0.001:
		off = Vector3(0, -1, 0)
	return eye + off.normalized() * keep


## Works the prompt out again now, even while the world is paused (a defeated
## karma's "Press Enter to fight" had stayed through the Kevalgyan message).
func refresh_prompt() -> void:
	_update_prompt()


func _update_prompt() -> void:
	var p := pos2()
	var text := ""
	var action := {}
	var info := map.region_info(p)
	match String(info.get("kind", "")):
		"combat":
			var c := map.combat_room(String(info["karma"]))
			if p.distance_to(c["carpet"]) < 1.9 and dungeon.karma_cubes[c["karma"]].visible:
				if Session.run != null and not LineupRules.can_enter_combat(t, Session.run.held):
					# No Shedding move: the prompt itself says why (the approved words),
					# not "Press Enter to fight" (2026-12-09).
					text = t.say("no_shedding_1") + "\n" + t.say("no_shedding_2")
				else:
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
		if Time.get_ticks_msec() / 1000.0 < choose_ready_at:
			return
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


## A place saved on a quiz room's puzzle pad or at its quiz board comes back at the
## room's middle instead: Continue had started on the pad with the camera against the
## crates, and an Enter there opened the puzzle at once (final play, 9 Dec).
func off_pads(p: Vector2) -> Vector2:
	for dot in map.dots:
		for spot: String in ["puzzle", "board"]:
			if p.distance_to(dot[spot]) < tv("board_view_reach") + 0.3:
				return dot["centre"]
	return p


func restore_position(d: Dictionary) -> void:
	if d.has("x"):
		var p := off_pads(Vector2(float(d["x"]), float(d["z"])))
		if map.walkable(p):
			# Come back facing open floor: a cube saved facing a side wall used to come
			# back with the camera staring at that wall (play test 2, 9 Dec).
			var y := float(d.get("yaw", PI))
			var face := view_facing(p, Vector2(sin(y), cos(y)))
			# In a fight room the cube comes back on the carpet facing the room's door,
			# with the camera behind it over the room, as after a won fight: elsewhere
			# in the small room the camera came back low and right on the cube (final
			# play, 9 Dec).
			var info := map.region_info(p)
			if String(info.get("kind", "")) == "combat":
				var c := map.combat_room(String(info["karma"]))
				for b: Dictionary in map.bridges:
					if String(b.get("karma", "")) == String(info["karma"]):
						var to: Vector2 = Vector2(b["b"]) - Vector2(c["carpet"])
						if to.length() > 0.5:
							place(c["carpet"], atan2(to.x, to.y))
							return
			place(p, atan2(face.x, face.y))
			return
	place(Vector2(0, 1.5), PI)
