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
	var pans: Array[float] = []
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
		var room_was := w._dolly_room
		var faced := w.view_yaw()
		for step: Array in [["move_right", 0.5], ["move_up", 0.8], ["move_left", 0.5], ["move_up", 0.6], ["move_right", 0.4]]:
			Input.action_press(step[0])
			for f in range(int(float(step[1]) / DT)):
				w.walk_step(DT)
				var now := w.camera.position - w.cube.position
				# A change to or from a fight room's camera is a cut under a dip of the light.
				# Inside one, the camera stands by the wall: there its own turning is what shows.
				var facing := w.view_yaw()
				if w._cut > 0.25 and w._cut < 0.5:
					pass     # the light is down
				elif room_was == w._dolly_room and room_was != "":
					pans.append(absf(wrapf(facing - faced, -PI, PI)) / DT)
				elif room_was == w._dolly_room:
					turns.append(absf(Vector2(last.x, last.z).angle_to(Vector2(now.x, now.z))) / DT)
				room_was = w._dolly_room
				faced = facing
				last = now
				if not (w._cut > 0.25 and w._cut < 0.5) and lm.region_at(Vector2(w.camera.position.x, w.camera.position.z)) == 0 and w.camera.position.y < float(lm.L["wall_height"]):
					in_wall += 1
					places[i] = int(places.get(i, 0)) + 1     # where in a wall
			Input.action_release(step[0])
	turns.append_array(pans)
	turns.sort()
	pans.sort()
	gut.p("in fight rooms, pan 95%%: %.2f, 99%%: %.2f, most %.2f of %d" % [pans[int(pans.size() * 0.95)], pans[int(pans.size() * 0.99)], pans[-1], pans.size()])
	var n := turns.size()
	gut.p("turn 95%%: %.2f, 99%%: %.2f, most %.2f; in a wall %d of %d %s" % [turns[int(n * 0.95)], turns[int(n * 0.99)], turns[-1], in_wall, n, places])
	assert_lt(turns[int(n * 0.99)], 4.0, "a calm turn (was 6.4 radians a second)")
	assert_lt(pans[-1], 3.4, "the fight room camera never spins")
	assert_lt(in_wall, 28, "hardly ever in a wall (was 42)")


## A fight room's own camera: always inside its room, off both cubes, and never with the
## karma right between it and the child's cube (2026-12-26).
func test_fight_room_camera_stays_in_its_room_and_sees_the_cube() -> void:
	var w := make_world()
	var shut := 0
	var seen := 0
	var where := {}
	for c: Dictionary in lm.combat:
		w.active = true
		w.place(c["carpet"], 0.0)
		var room := lm.region_rect(int(c["id"]))
		for step: String in ["move_down", "move_left", "move_up", "move_right"]:
			Input.action_press(step)
			for f in range(45):
				w.walk_step(DT)
				if w._dolly_room == "" or lm.region_at(w.pos2()) != int(c["id"]):
					continue
				var cam := Vector2(w.camera.position.x, w.camera.position.z)
				seen += 1
				assert_true(room.has_point(cam), "%s: in its room" % c["karma"])
				# How high the line of sight passes over the karma: its body is about 0.9 m.
				var far := cam.distance_to(w.pos2())
				var at_k := (Vector2(c["karma_spot"]) - cam).dot((w.pos2() - cam) / far)
				var over := lerpf(w.camera.position.y, 0.7, clampf(at_k / far, 0.0, 1.0))
				if over < 1.0 and WorldView.beside(cam, w.pos2(), c["karma_spot"], 0.45) != Vector2.ZERO:
					shut += 1
					where["%s %s" % [c["karma"], step]] = int(where.get("%s %s" % [c["karma"], step], 0)) + 1
			Input.action_release(step)
	gut.p("karma in the way %d of %d %s" % [shut, seen, where])
	assert_gt(seen, 400)
	assert_lt(shut, int(seen * 0.05), "the karma hardly ever hides the cube")


func test_the_way_past_a_thing() -> void:
	var to := WorldView.beside(Vector2.ZERO, Vector2(0, 4), Vector2(0.2, 2), 1.0)
	assert_lt(to.x, -1.0, "steps away from the side the thing is on")
	assert_eq(WorldView.beside(Vector2.ZERO, Vector2(0, 4), Vector2(1.5, 2), 1.0), Vector2.ZERO, "already clear")
	assert_eq(WorldView.beside(Vector2.ZERO, Vector2(0, 4), Vector2(0, 6), 1.0), Vector2.ZERO, "behind the cube")


func test_prompt_pill_never_shows_empty() -> void:
	var h := Hud.new()
	h.setup(lm)
	add_child_autofree(h)
	h.show_prompt("Press")
	assert_true(h.prompt.visible)
	h.show_prompt("")
	assert_false(h.prompt.visible, "gone in the same picture as its words")


## The pages' material: solid boxes are tablets, clear ones glass (2026-12-26).
func test_pages_are_drawn_as_tablets_and_glass() -> void:
	assert_eq((UI.box(Color(0.2, 0.2, 0.5, 1.0), Color.WHITE, 2, 10) as Slab).kind, Slab.Kind.TABLET)
	assert_eq((UI.box(Color(0.2, 0.2, 0.5, 0.6), Color.WHITE, 2, 10) as Slab).kind, Slab.Kind.GLASS)
	assert_eq((UI.box(Color(0.2, 0.2, 0.5, 0.1), Color.WHITE, 2, 10) as Slab).kind, Slab.Kind.PLAIN)


## Without a screen no cube picture can be taken: the pages draw the flat cube instead.
func test_cube_pictures_fall_back_without_a_screen() -> void:
	if DisplayServer.get_name() == "headless":
		assert_null(Portrait.of(Color("#6fb8ff"), "", "calm"))
	else:
		pass_test("has a screen")


## The mark made to be seen from above is not a lump in the sky of a quiz room.
func test_siddhashila_waits_for_the_ending() -> void:
	var w := make_world()
	assert_false(w.dungeon.siddhashila.visible, "not while walking")
	var b := TitleBackdrop.make(t, lm)
	add_child_autofree(b)
	assert_true(b.dungeon.siddhashila.visible, "seen from above on the title page")


## The puzzles' pieces: a bed of sand covers its own squares and not the ones between.
func test_sand_lies_only_on_its_squares() -> void:
	var cells: Array = [Vector2i(1, 1), Vector2i(2, 1), Vector2i(5, 1)]
	var bed := PuzzleProps.sand_bed(cells, 1.5, PuzzleView.cell_pos, null)
	autofree(bed)
	var top := {}
	var tools := MeshDataTool.new()
	tools.create_from_surface(bed.mesh as ArrayMesh, 0)
	for f in range(tools.get_face_count()):
		var mid := Vector3.ZERO
		for k in range(3):
			mid += tools.get_vertex(tools.get_face_vertex(f, k)) / 3.0
		for c in range(0, 8):
			var at := PuzzleView.cell_pos(c, 1)
			if absf(mid.x - at.x) < 0.4 and absf(mid.z - at.z) < 0.4:
				top[c] = true
	assert_eq(top.size(), 3, "three squares of sand: %s" % [top.keys()])


## Turning right round in a passage, the camera is never seen outside its walls.
func test_turning_round_in_a_passage_stays_inside() -> void:
	var w := make_world()
	for at: Vector2 in [Vector2(0.0, -14.0), Vector2(14.0, 0.0), Vector2(0.5, 16.0), Vector2(-15.0, -0.5)]:
		w.active = true
		w.place(at, atan2(at.x, at.y))
		for step: String in ["move_up", "move_down", "move_down", "move_up"]:
			Input.action_press(step)
			for f in range(45):
				w.walk_step(DT)
				var cam := Vector2(w.camera.position.x, w.camera.position.z)
				# While the light is right down nothing is seen.
				if not (w._cut > 0.25 and w._cut < 0.5):
					assert_ne(lm.region_at(cam), 0, "%s %s picture %d: inside" % [at, step, f])
			Input.action_release(step)
			w.walk_step(DT)


## At the ending Siddhashila stands upright among the stars: the crescent open upward,
## its three dots under it, all facing the camera (DEC-119).
func test_siddhashila_stands_up_at_the_ending() -> void:
	var sd: Dictionary = lm.L["siddhashila"]
	var mid := (float(sd["crescent_z"]) + float(sd["dots_z"])) * 0.5
	var home := Vector3(0, 46, -60)
	var at := EndingView.stand_up(home, mid, 1.7)
	var foot := at * Vector3(0, 0.5, float(sd["crescent_z"]) + float(sd["crescent_radius"]))
	var tip := at * Vector3(float(sd["crescent_radius"]), 0.5, float(sd["crescent_z"]))
	var dot := at * Vector3(0, 0.5, float(sd["dots_z"]))
	assert_gt(tip.y, foot.y + 5.0, "open upward")
	assert_gt(foot.y, dot.y + 2.0, "the dots are under it")
	assert_almost_eq(foot.z, dot.z, 0.01, "in one upright plane")
	assert_gt(tip.x, 0.0, "not turned back to front")
	assert_almost_eq(at * Vector3(0, 0.5, mid), home, Vector3.ONE * 0.01)


## No quiz room's name on the map lies over a bridge or a karma's dot.
func test_map_names_lie_clear() -> void:
	var mv := MapView.new()
	mv.map = lm
	for d in lm.dots:
		var c: Vector2 = d["centre"]
		var side := mv.label_side(c, float(d["r"]))
		var spot := c + side * (float(d["r"]) + 6.0)
		for b in lm.bridges:
			assert_gt(Geometry2D.get_closest_point_to_segment(spot, b["a"], b["b"]).distance_to(spot), 2.0, "clear of the bridges at %s" % c)
	# The small map holds the whole dungeon, its south arm too.
	var low := 0.0
	for r in lm.rects:
		if String(r["kind"]) != "landing":
			low = maxf(low, float(r["z1"]))
	assert_lt(152.0 + low * 3.1, 266.0 - 2.0, "the south arm is inside the small map")
	mv.free()


## The moon's disc is hidden behind a page's veil, and back when the page closes.
func test_the_moon_is_back_after_a_page() -> void:
	make_world()
	var before := Night._pages
	var page := ScreenBase.Backdrop.new()
	add_child(page)
	assert_eq(float(Night._sky_mat.get_shader_parameter("moon_clear")), 0.0)
	remove_child(page)
	page.free()
	assert_eq(Night._pages, before, "every page that opens also closes")
	assert_eq(float(Night._sky_mat.get_shader_parameter("moon_clear")), 1.0 if before == 0 else 0.0)


## The cube's feet show behind as well as in front, step in turn while it walks, and
## come to rest when it stands.
func test_the_feet_step_while_walking() -> void:
	var c := CubeActor.make(Color("#ff8f6b"))
	add_child_autofree(c)
	c.set_process(false)
	assert_eq(c.feet.size(), 2)
	var apart := 0.0
	for i in range(60):
		c.position.z += 4.0 * DT
		c._process(DT)
		apart = maxf(apart, absf(c.feet[0].position.z - c.feet[1].position.z))
	assert_gt(apart, 0.2, "one foot before the other")
	for i in range(90):
		c._process(DT)
	assert_almost_eq(c.feet[0].position.z, 0.0, 0.01, "at rest")
	assert_almost_eq(c.feet[0].position.y, 0.14, 0.01, "on the floor")
