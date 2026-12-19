extends GutTest
## Fifth test round, 9 Dec: the camera, the window and held keys.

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


func hold(w: WorldView, action: String, seconds: float) -> void:
	Input.action_press(action)
	var s := 0.0
	while s < seconds:
		w._physics_process(DT)
		s += DT
	Input.action_release(action)


func test_over_bridge_is_only_that_rooms_bridges() -> void:
	var b := lm.bridge("north_link")
	var mid: Vector2 = (Vector2(b["a"]) + Vector2(b["b"])) * 0.5
	assert_true(lm.over_bridge(mid, int(b["room"]), 0.7), "over the middle of the north-east room's bridge")
	assert_false(lm.over_bridge(mid, int(b["room"]) % 4 + 1, 0.7), "not another room's bridge")
	assert_false(lm.over_bridge(mid + Vector2(2, 0), int(b["room"]), 0.7), "not out to the side")


func test_quiz_landing_camera_stands_back_over_the_bridge() -> void:
	var w := make_world()
	for id in ["north_link", "east_link", "south_link", "west_link"]:
		var b := lm.bridge(id)
		var a: Vector2 = b["a"]
		var e: Vector2 = b["b"]
		var dir := (e - a).normalized()
		var at := e + dir * 2.4     # where Main._land_after puts the cube
		var back := w.room_behind(at, atan2(dir.x, dir.y))
		assert_gt(back, 4.0, "%s: room behind a cube just off the bridge (was 2.2)" % id)


func test_landing_in_a_fight_room_reaches_the_carpet_view() -> void:
	var w := make_world()
	var reach := w.tv("door_view_reach")
	for id in ["north_1", "north_2", "east_1", "south_2", "west_1"]:
		var b := lm.bridge(id)
		var e: Vector2 = b["b"]
		var dir := (e - Vector2(b["a"])).normalized()
		var c := lm.combat_room(String(b["karma"]))
		var at := Main.toward_carpet(e + dir * 1.3, c["carpet"], reach - 0.15)
		assert_lt(at.distance_to(c["carpet"]), reach, "%s: close enough for the side view of both cubes" % id)
		assert_true(lm.walkable(at), "%s: on the floor" % id)
		assert_eq(String(lm.region_info(at).get("kind", "")), "combat", "%s: inside the fight room" % id)


func test_toward_carpet_leaves_a_near_spot_alone() -> void:
	var near := Vector2(1, 0)
	assert_eq(Main.toward_carpet(near, Vector2.ZERO, 1.5), near)
	assert_almost_eq(Main.toward_carpet(Vector2(4, 0), Vector2.ZERO, 1.5).x, 1.5, 0.001)


func test_crossing_a_corridor_does_not_turn_the_view_to_the_wall() -> void:
	var w := make_world()
	# The east arm's corridor runs along x; the cube against its north wall, facing east.
	w.place(Vector2(9.0, -1.05), PI * 0.5)
	for i in range(30):
		w._physics_process(DT)
	var before := w.view_yaw()
	hold(w, "move_right", 1.5)
	for i in range(60):
		w._physics_process(DT)
	assert_gt(w.pos2().y, 0.6, "the cube went across to the south wall (its body stops at the wall: cube_wall_reach)")
	assert_almost_eq(wrapf(w.view_yaw() - before, -PI, PI), 0.0, 0.3, "the view still looks down the corridor, not at the wall")


func test_wide_view_keeps_the_width_in_narrow_pictures() -> void:
	var wide: Array = WideView.fit(62.0, 16.0 / 9.0)
	assert_eq(int(wide[0]), Camera3D.KEEP_HEIGHT)
	assert_almost_eq(float(wide[1]), 62.0, 0.001)
	var wider: Array = WideView.fit(62.0, 2.5)
	assert_eq(int(wider[0]), Camera3D.KEEP_HEIGHT, "a wider picture shows more at the sides")
	var four_three: Array = WideView.fit(62.0, 4.0 / 3.0)
	assert_eq(int(four_three[0]), Camera3D.KEEP_WIDTH, "a 4:3 picture keeps the width")
	var across := 2.0 * atan(tan(deg_to_rad(62.0) * 0.5) * 16.0 / 9.0)
	assert_almost_eq(float(four_three[1]), rad_to_deg(across), 0.01, "the same width of view as 16:9")


func test_every_game_camera_has_a_wide_view_keeper() -> void:
	var w := make_world()
	var found := false
	for c in w.camera.get_children():
		if c is WideView:
			found = true
	assert_true(found, "the walking camera")


func test_fight_room_door_signs_hide_from_inside() -> void:
	var w := make_world()
	var d := w.dungeon
	var own: Array[Label3D] = []
	for l in d.sign_room:
		if String(d.sign_room[l]) == "combat:Mohaniya":
			own.append(l)
	assert_eq(own.size(), 2, "the outer and the inner door")
	d.hide_room_names(["combat:Mohaniya"] as Array[String])
	for l in own:
		assert_false(d.sign_shown(l, 6.0, 1000.0), "not shown from inside the Mohaniya Room")
	d.hide_room_names(["", ""] as Array[String])
	for l in own:
		assert_true(d.sign_shown(l, 6.0, 1000.0), "shown from the corridor")
	var other: Label3D = null
	for l in d.door_signs:
		if not d.sign_room.has(l):
			other = l
	assert_not_null(other)
	d.hide_room_names(["", ""] as Array[String])
	assert_true(d.sign_shown(other, 6.0, 1000.0), "a corridor's bridge sign is shown outside any room")


func test_held_key_after_a_bridge_waits_for_a_let_go() -> void:
	var w := make_world()
	w.active = false
	Input.action_press("move_left")
	w.active = true
	var at := w.pos2()
	for i in range(60):
		w._physics_process(DT)
	assert_eq(w.pos2(), at, "the key held from the bridge does not walk the cube")
	Input.action_release("move_left")
	w._physics_process(DT)
	hold(w, "move_left", 0.4)
	assert_ne(w.pos2(), at, "pressed again, it walks")
