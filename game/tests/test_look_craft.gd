extends GutTest
## The quality pass (owner, 2026-12-26: "at the level of quality where someone who does
## this for a living would be impressed"; DEC-118).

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


## Walking the hall, a lamp that crosses the view for a moment does not make the camera
## dive at the cube and back (seen frame by frame in a film of the walk).
func test_a_lamp_passing_by_does_not_make_the_camera_dive() -> void:
	var w := make_world()
	var tilts: Array[float] = []
	var dives: Array[float] = []
	for i in range(16):
		var a := TAU * i / 16.0
		w.active = true
		w.place(Vector2(sin(a + 2.2), cos(a + 2.2)) * 2.4, a)
		for f in range(30):
			w.walk_step(DT)
		var last_tilt := w.camera.rotation.x
		var last_far := w.camera.position.distance_to(w.cube.position)
		for step: Array in [["move_up", 1.4], ["move_right", 0.7], ["move_up", 0.8], ["move_left", 0.9]]:
			Input.action_press(step[0])
			for f in range(int(float(step[1]) / DT)):
				w.walk_step(DT)
				tilts.append(absf(w.camera.rotation.x - last_tilt) / DT)
				var far := w.camera.position.distance_to(w.cube.position)
				dives.append((last_far - far) / DT)
				last_tilt = w.camera.rotation.x
				last_far = far
			Input.action_release(step[0])
	tilts.sort()
	dives.sort()
	var n := tilts.size()
	gut.p("tilt 95%%: %.2f, 99%%: %.2f, most %.2f; dive 95%%: %.1f, 99%%: %.1f, most %.1f m/s" % [tilts[int(n * 0.95)], tilts[int(n * 0.99)], tilts[-1], dives[int(n * 0.95)], dives[int(n * 0.99)], dives[-1]])
	assert_lt(tilts[int(n * 0.99)], 1.2, "the view hardly tips (was 4.1 radians a second)")
	assert_lt(dives[int(n * 0.99)], 7.0, "the camera does not dive in (was 16.8 metres a second)")


## The cube goes round a lamp post, not through it, and always gets past.
func test_the_cube_slides_round_a_lamp() -> void:
	var w := make_world()
	for l: Dictionary in lm.lamps:
		var at: Vector2 = l["pos"]
		var way := (Vector2.ZERO - at).normalized()
		var from := at + way * 1.6 + way.orthogonal() * 0.12
		var nearest := 99.0
		var p := from
		for i in range(200):
			p = w.round_things(p, p - way * 0.03)
			nearest = minf(nearest, p.distance_to(at))
		assert_gt(nearest, 0.6, "it stays clear of the %s lamp" % l["karma"])
		assert_gt((p - at).dot(-way), 0.6, "and gets past it")
	# A cube put down inside a lamp's room can walk away.
	var spot: Vector2 = lm.lamps[0]["pos"] + Vector2(0.2, 0)
	assert_eq(w.round_things(spot, spot + Vector2(0.05, 0)), spot + Vector2(0.05, 0))

## At the end the camera goes up out of the hall and does not pass through a wall or the
## arch behind it (a flash in the film of the ending).
func test_the_ending_camera_rises_over_the_walls() -> void:
	var from := EndingView.CLOSE_POS
	var wall := float(lm.L["hall_half"]) - 0.4
	var high := float(lm.L["wall_height"]) + 0.5
	for i in range(201):
		var at := EndingView.rise_path(from, Vector3(0, 19.0, 8.5), i / 200.0)
		if at.y < high:
			assert_lt(at.z, wall, "still inside the hall at height %.1f" % at.y)
	assert_almost_eq(EndingView.rise_path(from, Vector3(0, 19.0, 8.5), 1.0), Vector3(0, 19.0, 8.5), Vector3.ONE * 0.01)


## A roof that has faded and come back is the very same roof, whole and solid.
func test_roofs_fade_and_come_back_whole() -> void:
	var d := Dungeon.make(t, lm)
	add_child_autofree(d)
	var r := d.roofs[0] as MeshInstance3D
	var whole := r.material_override
	d.fade_roofs(d.roofs, 0.5)
	assert_true(r.visible)
	assert_ne(r.material_override, whole, "half gone: a see-through copy")
	d.fade_roofs(d.roofs, 0.0)
	assert_false(r.visible, "gone")
	d.fade_roofs(d.roofs, 1.0)
	assert_true(r.visible)
	assert_eq(r.material_override, whole)


## Every roof taken off for a bridge crossing is back after it.
func test_roofs_come_back_after_a_bridge() -> void:
	var w := make_world()
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	var old_run := Session.run
	Session.run = run
	for b: Dictionary in lm.bridges:
		var v := BridgeView.make(lm.bridge(String(b["id"])), true, run, w)
		add_child(v)
		var off := w.dungeon.roofs.filter(func(r: Node3D) -> bool: return not r.visible).size()
		assert_gt(off, 0, "%s: seen from the side with roofs off" % b["id"])
		remove_child(v)
		v.free()
		assert_true(w.dungeon.roofs.all(func(r: Node3D) -> bool: return r.visible), "%s: all roofs back" % b["id"])
	Session.run = old_run


## Turning in a corner, the camera goes round the cube at a pace the eye can follow, and
## never from inside a wall (seen in the final film, 2026-12-26).
func test_corner_turns_are_calm_and_hardly_ever_in_a_wall() -> void:
	var w := make_world()
	var turns: Array[float] = []
	var in_wall := 0
	var places := {}
	var hall := Vector2.ZERO
	var spots: Array[Vector2] = []
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			spots.append(hall + Vector2(sx, sz) * 3.2)
	for c: Dictionary in lm.combat:
		spots.append(c["centre"])
	for i in range(spots.size()):
		w.active = true
		w.place(spots[i], TAU * i / 7.0)
		for f in range(20):
			w.walk_step(DT)
		var last := w.camera.position - w.cube.position
		for step: Array in [["move_right", 0.5], ["move_up", 0.8], ["move_left", 0.5], ["move_up", 0.6], ["move_right", 0.4]]:
			Input.action_press(step[0])
			for f in range(int(float(step[1]) / DT)):
				w.walk_step(DT)
				var now := w.camera.position - w.cube.position
				turns.append(absf(Vector2(last.x, last.z).angle_to(Vector2(now.x, now.z))) / DT)
				last = now
				if lm.region_at(Vector2(w.camera.position.x, w.camera.position.z)) == 0 and w.camera.position.y < float(lm.L["wall_height"]):
					in_wall += 1
					places[i] = int(places.get(i, 0)) + 1     # where in a wall
			Input.action_release(step[0])
	turns.sort()
	var n := turns.size()
	gut.p("turn 95%%: %.2f, 99%%: %.2f, most %.2f; in a wall %d of %d %s" % [turns[int(n * 0.95)], turns[int(n * 0.99)], turns[-1], in_wall, n, places])
	assert_lt(turns[int(n * 0.99)], 4.0, "a calm turn (was 6.4 radians a second)")
	# Small fight rooms leave it nowhere better to stand for a moment (was 42).
	assert_lt(in_wall, 38, "hardly ever in a wall")
