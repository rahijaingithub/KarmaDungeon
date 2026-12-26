extends GutTest
## The walking camera and controls (9 December list: i_cam, i_spin, i_gunacam, i_fall,
## i_rebridge; REQ-DUN-13).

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
		w.walk_step(DT)
		s += DT
	Input.action_release(action)


func test_press_key_tells_ways_apart() -> void:
	assert_eq(WorldView.press_key(Vector2(1, 0)), WorldView.press_key(Vector2(0.9, 0.05)), "the same way held")
	assert_ne(WorldView.press_key(Vector2(1, 0)), WorldView.press_key(Vector2(0, -1)), "right is not up")


func test_walk_direction_is_from_the_frame() -> void:
	var east := WorldView.walk_direction(PI, Vector2(1, 0))
	assert_almost_eq(east.x, 1.0, 0.001, "facing north, right is east")
	assert_almost_eq(east.y, 0.0, 0.001)
	var north := WorldView.walk_direction(PI, Vector2(0, -1))
	assert_almost_eq(north.y, -1.0, 0.001, "facing north, up is north")


func test_i_spin_holding_right_walks_straight() -> void:
	var w := make_world()
	w.place(Vector2(-3.0, 0.0), PI)
	hold(w, "move_right", 1.0)
	var p := w.pos2()
	assert_gt(p.x, 2.0, "walked a long way right")
	assert_almost_eq(p.y, 0.0, 0.05, "in a straight line, not round in circles")


func test_i_spin_a_tap_turns_the_whole_way() -> void:
	var w := make_world()
	w.place(Vector2(0.0, 0.0), PI)
	hold(w, "move_right", 0.1)
	for i in range(60):
		w.walk_step(DT)
	assert_almost_eq(wrapf(w.yaw - PI / 2.0, -PI, PI), 0.0, 0.05, "the cube ends facing right (east)")


func test_i_spin_pushing_into_a_wall_does_not_turn_the_view() -> void:
	var w := make_world()
	w.place(Vector2(0.0, -10.0), PI)    # North Arm passage, looking up it
	hold(w, "move_right", 1.0)
	assert_almost_eq(wrapf(w.cam_yaw - PI, -PI, PI), 0.0, 0.1, "the camera still looks up the passage")


func test_i_cam_camera_stays_in_the_hall() -> void:
	var w := make_world()
	w.place(Vector2(0.0, 1.5), PI)
	assert_lt(w.camera.position.z, float(lm.L["hall_half"]), "not out in the doorway behind")
	assert_gt(w.camera.position.z, 3.0, "but well back from the cube")


func test_i_cam_camera_keeps_off_the_side_walls() -> void:
	var w := make_world()
	w.place(Vector2(1.05, -12.0), PI)   # hugging the east wall of the North Arm
	var clear := w.tv("camera_side_clear")
	var ch := float(lm.L["corridor_half"])
	assert_lt(absf(w.camera.position.x), ch - clear + 0.05, "the camera stands clear of the wall")


func test_i_cam_short_room_behind_swings_the_camera() -> void:
	var w := make_world()
	w.place(Vector2(13.0, -25.8), PI)   # just off the bridge into a combat room
	var back := Vector2(w.camera.position.x, w.camera.position.z).distance_to(w.pos2())
	assert_gt(back, 2.0, "the camera finds room to one side, not right on top of the cube")


func test_i_cam_fight_door_shows_both_cubes_from_the_side() -> void:
	var w := make_world()
	var c := lm.combat_room(String(t.karmas_of_arm("north")[0]))
	w.place(c["carpet"], 0.0)
	var mid: Vector2 = (Vector2(c["carpet"]) + Vector2(c["karma_spot"])) * 0.5
	var across: Vector2 = (Vector2(c["karma_spot"]) - Vector2(c["carpet"])).normalized()
	var to_cam := (Vector2(w.camera.position.x, w.camera.position.z) - mid).normalized()
	assert_lt(absf(to_cam.dot(across)), 0.6, "the camera looks across the pair, from the side")


func test_i_gunacam_gunas_keep_clear_of_the_camera() -> void:
	var w := make_world()
	w.place(Vector2(13.0, -25.8), PI)
	w.set_gunas(["Jnanavaraniya", "Darshanavaraniya", "Mohaniya"])
	w._update_camera(1.0, true)
	for g in w.gunas:
		assert_gt(g.position.distance_to(w.camera.position), w.tv("guna_camera_clear") - 0.01)


func test_clear_of_moves_a_point_away() -> void:
	var p := WorldView.clear_of(Vector3(0.5, 0, 0), Vector3.ZERO, 2.0)
	assert_almost_eq(p.length(), 2.0, 0.001)
	assert_eq(WorldView.clear_of(Vector3(3, 0, 0), Vector3.ZERO, 2.0), Vector3(3, 0, 0))


func test_i_rebridge_a_short_push_does_not_start_a_crossing() -> void:
	var w := make_world()
	var b := lm.bridge("north_link")
	var start: Vector2 = b["a"]
	var dir: Vector2 = (Vector2(b["b"]) - start).normalized()
	w.place(start - dir * 1.0, atan2(dir.x, dir.y))
	# The key that points at the bridge on the screen (the camera may look from the
	# side in a narrow passage; keys follow the screen, play test 2).
	var v := w.view_yaw()
	var fwd := Vector2(sin(v), cos(v))
	var right := Vector2(-fwd.y, fwd.x)
	var key := "move_up"
	if absf(dir.dot(right)) > absf(dir.dot(fwd)):
		key = "move_right" if dir.dot(right) > 0.0 else "move_left"
	watch_signals(w)
	hold(w, key, 0.3)
	assert_signal_not_emitted(w, "want_bridge", "a short push at the end does not start it")
	hold(w, key, 1.6)
	assert_signal_emitted(w, "want_bridge", "pushing on starts the crossing")


func test_i_fall_open_facing_never_faces_a_near_wall() -> void:
	var b := lm.bridge("north_link")
	var start: Vector2 = b["a"]
	var dir: Vector2 = (Vector2(b["b"]) - start).normalized()
	var at := start - dir * 1.3
	var face := lm.open_facing(at, -dir)
	assert_gt(lm.clear_run(at, face), 3.0, "faces a way with room, not the passage's far wall")
	assert_lt(lm.clear_run(at, -dir), 3.0, "(the old facing was a near wall)")


## Owner, 2026-12-22: "Camera angle do not change as smoothly with player controls, it
## makes it tricky to move around the halls and central zone". A child walks the hall
## and an arm, changing keys often (toward the screen too). The camera goes round the
## cube instead of passing by it, so it never whips round or comes right up to the
## cube. Before: up to 54 turns-per-second-like whips (radians per second), sharp
## jolts of 2,300, and 5 cm from the cube.
func test_the_camera_turns_smoothly_while_the_child_walks_the_hall() -> void:
	var w := make_world()
	var fastest := 0.0
	var dips_in_hall := 0
	var jolts: Array[float] = []
	var nearest := 99.0
	var starts := [[Vector2(0, 0), 0.0], [Vector2(0, 2), PI], [Vector2(-2, -2), PI / 2], [Vector2(2.5, 1), -PI / 2], [Vector2(0, -8), PI], [Vector2(8, 0), -PI / 2], [Vector2(0, 0), PI / 4]]
	var plans := [
		[[["move_up"], 1.2], [["move_right"], 1.0], [["move_up"], 0.8], [["move_left"], 1.4], [["move_down"], 0.6], [["move_up"], 0.8], [[], 0.5]],
		[[["move_up", "move_right"], 1.0], [["move_left"], 0.7], [["move_up", "move_left"], 1.0], [["move_down"], 1.0], [["move_right"], 1.0], [[], 0.5]],
		[[["move_right"], 2.0], [["move_down"], 1.2], [["move_left"], 2.0], [[], 0.5]],
	]
	for st: Array in starts:
		for pl: Array in plans:
			w.active = true
			w.place(st[0], st[1])
			for f in range(30):
				w.walk_step(DT)
			var last_yaw := w.view_yaw()
			var last_turn := 0.0
			for step: Array in pl:
				for k: String in step[0]:
					Input.action_press(k)
				var s := 0.0
				while s < float(step[1]):
					w.walk_step(DT)
					s += DT
					var turn := wrapf(w.view_yaw() - last_yaw, -PI, PI) / DT
					# Turning right round in a passage is a cut under a dip of the light
					# (DEC-119); never in the hall.
					if w._cut < 0.05 and w._turn_cut and String(lm.region_info(w.pos2()).get("kind", "")) == "hall":
						dips_in_hall += 1
					if w._cut > 0.25 and w._cut < 0.5:
						last_yaw = w.view_yaw()
						last_turn = 0.0
						continue
					fastest = maxf(fastest, absf(turn))
					jolts.append(absf(turn - last_turn) / DT)
					last_yaw = w.view_yaw()
					last_turn = turn
					nearest = minf(nearest, Vector2(w.camera.position.x - w.pos2().x, w.camera.position.z - w.pos2().y).length())
				for k: String in step[0]:
					Input.action_release(k)
	jolts.sort()
	assert_eq(dips_in_hall, 0, "in the hall the view always turns, never cuts")
	assert_lt(fastest, 25.0, "the view never whips round (was 54)")
	assert_lt(jolts[int(jolts.size() * 0.99)], 150.0, "hardly any sharp jolts (was 195 at the 99th in 100)")
	assert_gt(nearest, 0.8, "the camera never comes right up to the cube (was 0.05 m)")


func test_smooth_damp_gets_there_without_overshoot() -> void:
	var x := 0.0
	var v := 0.0
	var most := 0.0
	for i in range(120):
		var r := WorldView.smooth_damp(x, 1.0, v, 8.0, DT)
		x = r.x
		v = r.y
		most = maxf(most, x)
	assert_almost_eq(x, 1.0, 0.01, "it gets there in 2 seconds")
	assert_lte(most, 1.0001, "and never goes past")
