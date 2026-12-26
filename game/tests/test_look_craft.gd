extends GutTest
## The quality pass (owner, 2026-12-26: "at the level of quality where someone who does
## this for a living would be impressed"; DEC-119).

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
