extends GutTest
## The final full play (9 December): every bridge end can be crossed with the key that
## points at it on the screen, and the camera never drops onto the cube in the hall's
## corners.

const DT := 1.0 / 60.0

var t: Tables
var lm: LayoutMap


func before_all() -> void:
	t = Game.tables()
	Controls.setup()
	lm = LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)


func make_world() -> WorldView:
	var w := WorldView.make(t, lm, Color("#ff8f6b"))
	add_child_autofree(w)
	return w


func settle(w: WorldView, frames: int) -> void:
	for i in range(frames):
		w._physics_process(DT)


func hold(w: WorldView, action: String, seconds: float) -> void:
	Input.action_press(action)
	var s := 0.0
	while s < seconds:
		w._physics_process(DT)
		s += DT
	Input.action_release(action)


## A child steering to a bridge with the arrow keys: the key that points at the bridge's
## end on the screen while it is still far, then the one that points along the bridge,
## each checked again every 0.15 s. True if a crossing starts within `seconds`.
func steer_to(w: WorldView, start: Vector2, dir: Vector2, seconds: float) -> bool:
	var got := [false]
	var on := func(_id: String, _from_a: bool) -> void: got[0] = true
	w.want_bridge.connect(on)
	var key := ""
	var s := 0.0
	var next := 0.0
	while s < seconds and not got[0]:
		if s >= next:
			var to_end := start - w.pos2()
			var want := screen_key(w, to_end.normalized() if to_end.length() > 1.0 else dir)
			if want == "":
				want = "move_up"
			if want != key:
				if key != "":
					Input.action_release(key)
				key = want
				Input.action_press(key)
			next = s + 0.15
		w._physics_process(DT)
		s += DT
	if key != "":
		Input.action_release(key)
	w.want_bridge.disconnect(on)
	return got[0]


## The middle of the room a bridge end is in (a quiz room or a fight room).
func room_centre(info: Dictionary, near: Vector2) -> Vector2:
	if String(info.get("kind", "")) == "dot":
		for d in lm.dots:
			if int(d["room"]) == int(info.get("room", 0)):
				return d["centre"]
	if String(info.get("kind", "")) == "combat":
		return lm.combat_room(String(info["karma"]))["centre"]
	return near


## Whether holding `key` for `seconds` starts a crossing (counted afresh each time;
## a watched signal stays "emitted" for the rest of the test).
func crossed(w: WorldView, key: String, seconds: float) -> bool:
	var got := [false]
	var on := func(_id: String, _from_a: bool) -> void: got[0] = true
	w.want_bridge.connect(on)
	hold(w, key, seconds)
	w.want_bridge.disconnect(on)
	return got[0]


## The arrow key that points most at `dir` on the screen, or "" when that is down
## (toward the camera): a child turns round first, and a push toward the screen is
## refused on purpose (play test 2).
func screen_key(w: WorldView, dir: Vector2) -> String:
	var v := w.view_yaw()
	var fwd := Vector2(sin(v), cos(v))
	var right := Vector2(-fwd.y, fwd.x)
	if dir.dot(fwd) < -0.7:
		return ""
	if absf(dir.dot(right)) > absf(dir.dot(fwd)):
		return "move_right" if dir.dot(right) > 0.0 else "move_left"
	return "move_up"


func test_every_bridge_end_starts_with_the_key_that_points_at_it() -> void:
	var w := make_world()
	var tried := 0
	for b: Dictionary in lm.bridges:
		for from_a: bool in [true, false]:
			var start: Vector2 = b["a"] if from_a else b["b"]
			var other: Vector2 = b["b"] if from_a else b["a"]
			var dir := (other - start).normalized()
			# Standing just before the end, looking each of the four ways the child may
			# have been walking (along a corridor past a side door, or straight at it).
			for facing: float in [0.0, PI / 2.0, PI, -PI / 2.0]:
				var at := start - dir * 0.8
				if not lm.walkable(at):
					continue
				w.active = true
				w.place(at, facing)
				settle(w, 20)
				var key := screen_key(w, dir)
				if key == "":
					continue
				assert_true(crossed(w, key, 1.4), "%s from %s, facing %.2f, key %s" % [b["id"], "a" if from_a else "b", facing, key])
				tried += 1
	assert_gt(tried, 20, "many bridge ends and facings were tried")


## Owner, 2026-12-22: "Bridges to the room struggle to activate sometimes because of
## camera position". From every bridge end, with the camera looking each of eight
## ways, the key that points most at the bridge on the screen, held, starts the
## crossing: the key toward the camera ("down") too, which in a quiz room never did.
func test_every_bridge_end_starts_whichever_way_the_camera_looks() -> void:
	var w := make_world()
	var tried := 0
	var down := 0
	for b: Dictionary in lm.bridges:
		for from_a: bool in [true, false]:
			var start: Vector2 = b["a"] if from_a else b["b"]
			var other: Vector2 = b["b"] if from_a else b["a"]
			var dir := (other - start).normalized()
			var at := start - dir * 0.8
			if not lm.walkable(at):
				continue
			for i in range(8):
				w.active = true
				w.place(at, i * PI / 4.0)
				settle(w, 60)
				var v := w.view_yaw()
				var fwd := Vector2(sin(v), cos(v))
				var right := Vector2(-fwd.y, fwd.x)
				var key := ""
				var most := -9.0
				for k: Array in [["move_up", fwd], ["move_down", -fwd], ["move_right", right], ["move_left", -right]]:
					if dir.dot(k[1]) > most:
						most = dir.dot(k[1])
						key = k[0]
				assert_true(crossed(w, key, 2.5), "%s from %s, facing %d, key %s" % [b["id"], "a" if from_a else "b", i, key])
				tried += 1
				if key == "move_down":
					down += 1
	assert_gt(tried, 150, "every bridge end and camera direction was tried")
	assert_gt(down, 20, "including pushes toward the camera")


func test_walking_up_to_any_bridge_a_little_to_the_side_starts_it() -> void:
	# As a child does it. In a room: from near the room's middle, a little to one side,
	# turned toward the bridge. In a corridor: walking along it, level with the side
	# door, a little before or past it. Then the arrow key that points at the bridge on
	# the screen, held, pushing on at the room's rim or the door.
	var w := make_world()
	var tried := 0
	for b: Dictionary in lm.bridges:
		for from_a: bool in [true, false]:
			var start: Vector2 = b["a"] if from_a else b["b"]
			var other: Vector2 = b["b"] if from_a else b["a"]
			var dir := (other - start).normalized()
			var side := Vector2(-dir.y, dir.x)
			var here := lm.region_info(start - dir * 0.3)
			var kind := String(here.get("kind", ""))
			for lateral: float in [0.9, -0.9]:
				var at := Vector2.INF
				var facing := atan2(dir.x, dir.y)
				if kind == "corridor":
					at = start - dir * 1.4 + side * lateral
					facing = atan2(side.x, side.y) * signf(-lateral) if lateral != 0.0 else facing
				else:
					var centre := room_centre(here, start)
					at = centre + (start - centre).normalized().orthogonal() * lateral * 0.6
					var to_end := start - at
					facing = atan2(to_end.x, to_end.y)
				if not lm.walkable(at):
					continue
				w.active = true
				w.place(at, facing)
				settle(w, 20)
				var key := screen_key(w, dir)
				if key == "":
					continue
				assert_true(steer_to(w, start, dir, 4.0), "%s from %s (%s), %.1f to the side, first key %s" % [b["id"], "a" if from_a else "b", kind, lateral, key])
				tried += 1
	assert_gt(tried, 20, "many bridge ends were walked up to")


func test_a_corridor_side_door_to_a_quiz_room_starts_a_crossing() -> void:
	var w := make_world()
	w.place(Vector2(15.3, -0.6), PI / 2.0)     # East Arm, by the door to the North-East Quiz Room
	settle(w, 30)
	var hit := lm.bridge_end_at(Vector2(15.3, -0.6), 3.0)
	assert_false(hit.is_empty(), "a bridge end is near")
	var b: Dictionary = hit["bridge"]
	var start: Vector2 = b["a"] if hit["from_a"] else b["b"]
	var other: Vector2 = b["b"] if hit["from_a"] else b["a"]
	var key := screen_key(w, (other - start).normalized())
	assert_true(key in ["move_left", "move_right", "move_up"], "a side or forward key")
	watch_signals(w)
	hold(w, key, 1.6)
	assert_signal_emitted(w, "want_bridge", "pushing toward the side door crosses")


func test_hall_corners_keep_the_camera_well_back() -> void:
	var w := make_world()
	for c: Array in [[Vector2(3.6, 3.6), 0.0, "move_right"], [Vector2(-3.6, -3.6), PI, "move_left"],
			[Vector2(3.6, -3.6), PI, "move_right"], [Vector2(-3.6, 3.6), 0.0, "move_left"]]:
		w.place(c[0], c[1])
		settle(w, 30)
		hold(w, c[2], 0.1)
		settle(w, 90)
		var cam := Vector2(w.camera.position.x, w.camera.position.z)
		assert_gt(cam.distance_to(w.pos2()), 3.0, "the camera stands well back at %s" % [c[0]])
		for l in lm.lamps:
			assert_gt(cam.distance_to(Vector2(l["pos"])), 0.7, "and not at a lamp's side at %s" % [c[0]])


func test_a_lamp_beside_the_cube_does_not_block_every_view() -> void:
	# The line from the cube goes away from a lamp right beside it: not "between".
	assert_false(WorldView.ahead_on_line(Vector2(0.3, 0.3), Vector2.ZERO, Vector2(-3, -3), 0.35))
	assert_true(WorldView.ahead_on_line(Vector2(-1.5, -1.5), Vector2.ZERO, Vector2(-3, -3), 0.35))
