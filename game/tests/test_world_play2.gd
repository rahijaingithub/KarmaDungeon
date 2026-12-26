extends GutTest
## The walking view after the second play test (9 December): keys always go the screen's
## way, the camera keeps out of the way of the room's things, the fight door shows both
## faces, Continue faces open floor, the title page shows no signs.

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


## The camera's right and forward on the floor, as the picture shows them.
func screen_axes(w: WorldView) -> Array[Vector2]:
	var b := w.camera.global_transform.basis
	var right := Vector2(b.x.x, b.x.z).normalized()
	var fwd := Vector2(-b.z.x, -b.z.z).normalized()
	return [right, fwd]


func test_every_key_goes_the_screens_way_for_every_camera_swing() -> void:
	var w := make_world()
	var spots := [[Vector2(0, 1.5), PI], [Vector2(13.5, -25.4), PI], [Vector2(13.0, -25.8), PI],
		[Vector2(18.1, -13.1), 0.0], [Vector2(20, 0.6), -PI / 2.0], [Vector2(11.5, -27.05), PI]]
	for s: Array in spots:
		w.place(s[0], s[1])
		# The camera where the game puts it, then swung right round the cube.
		var cams: Array[Vector3] = [w.camera.position]
		for i in range(9):
			var a := float(s[1]) + i * TAU / 9.0
			cams.append(Vector3(s[0].x - sin(a) * 3.0, 2.95, s[0].y - cos(a) * 3.0))
		for off: Vector3 in cams:
			w.camera.position = off
			w.camera.look_at(Vector3(s[0].x, 0.6, s[0].y), Vector3.UP)
			var axes := screen_axes(w)
			var frame := w.view_yaw()
			var right := WorldView.walk_direction(frame, Vector2(1, 0))
			var up := WorldView.walk_direction(frame, Vector2(0, -1))
			assert_gt(right.dot(axes[0]), 0.95, "right goes right on the screen at %s, camera %s" % [s[0], off])
			assert_gt(up.dot(axes[1]), 0.95, "up goes into the screen at %s, camera %s" % [s[0], off])


func test_pressing_right_in_a_small_room_moves_the_cube_right_on_screen() -> void:
	var w := make_world()
	w.place(Vector2(13.5, -25.4), PI)     # back near a fight room's wall: the camera swings
	for i in range(30):
		w.walk_step(DT)
	var right := screen_axes(w)[0]
	var from := w.pos2()
	# A short push: right here leads straight at the bridge door, where a blocked push
	# is steered onto the bridge on purpose (final play, 9 Dec); the first step shows
	# the screen's way.
	hold(w, "move_right", 0.06)
	var went := w.pos2() - from
	assert_gt(went.length(), 0.2, "it moved")
	assert_gt(went.normalized().dot(right), 0.9, "to the right of the picture, not into it")


func test_walking_toward_the_screen_does_not_swing_the_camera_round() -> void:
	assert_false(WorldView.follows(0.0, PI, deg_to_rad(115.0)), "straight at the camera: not followed")
	assert_true(WorldView.follows(PI / 2.0, PI, deg_to_rad(115.0)), "to the side: followed")
	var w := make_world()
	w.place(Vector2(0, -2.0), PI)
	for i in range(30):
		w.walk_step(DT)
	var before := w.view_yaw()
	# A short step toward the screen; walking on longer brings the camera round behind
	# the cube (owner, 2026-12-18; test_owner_1218.gd).
	hold(w, "move_down", 0.2)
	for i in range(30):
		w.walk_step(DT)
	assert_almost_eq(wrapf(w.view_yaw() - before, -PI, PI), 0.0, 0.2, "the camera still looks the same way")


func test_walking_down_into_a_bridge_end_does_not_start_a_crossing() -> void:
	var w := make_world()
	var b := lm.bridge("north_1")
	var start: Vector2 = b["a"]
	var dir: Vector2 = (Vector2(b["b"]) - start).normalized()
	# The cube faces away from the bridge, so "down" walks it back into the bridge end.
	w.place(start - dir * 0.3, atan2(-dir.x, -dir.y))
	watch_signals(w)
	hold(w, "move_down", 1.0)
	assert_signal_not_emitted(w, "want_bridge", "backing into a bridge by mistake does not cross it")


func test_stop_and_map_work_on_a_bridge() -> void:
	var src := FileAccess.get_file_as_string("res://core/main.gd")
	assert_true(src.contains("var on_bridge := mode_node is BridgeView"), "Esc and M are heard while a bridge is crossed")
	assert_true(src.contains("func _hold(on: bool)"), "the bridge holds still under the box")


func test_quiz_board_and_puzzle_corner_are_looked_at_face_on() -> void:
	var w := make_world()
	var d := lm.dot_room(1)
	var aim := w.board_aim(d["board"])
	var out: Vector2 = Vector2(d["board"]) - Vector2(d["centre"])
	assert_almost_eq(wrapf(aim - atan2(out.x, out.y), -PI, PI), 0.0, 0.01, "from the room's middle out to the board")
	assert_false(is_nan(w.board_aim(d["puzzle"])), "the puzzle corner too")
	assert_true(is_nan(w.board_aim(d["centre"])), "not in the middle of the room")


func test_camera_keeps_clear_of_quiz_room_pillars() -> void:
	var w := make_world()
	assert_gt(w.dungeon.camera_props.size(), 20, "pillars, boards and crates are known")
	for pr: Dictionary in w.dungeon.camera_props:
		var at: Vector2 = pr["pos"]
		var room := float(pr["room"])
		if room > 0.0:
			assert_true(w._prop_between(at + Vector2(3, 0), at + Vector2(room * 0.5, 0)), "a camera spot by a prop is refused")


func test_fight_door_turns_both_faces_toward_the_camera() -> void:
	var cam := Vector2(0, -3)
	var f := WorldView.face_part_way(Vector2(-1, 0), Vector2(1, 0), cam, 0.85)
	var to_other := atan2(2.0, 0.0)
	assert_almost_eq(absf(wrapf(f - to_other, -PI, PI)), 0.85, 0.001, "turned the fight's side-view amount")
	var to_cam := atan2(1.0, -3.0)
	assert_lt(absf(wrapf(f - to_cam, -PI, PI)), absf(wrapf(to_other - to_cam, -PI, PI)), "toward the camera")
	var w := make_world()
	var c := lm.combat_room("Mohaniya")
	w.place(c["carpet"], PI)
	for i in range(60):
		w.walk_step(DT)
	var k: Node3D = w.dungeon.karma_cubes["Mohaniya"]
	var kf := Vector2(sin(k.rotation.y), cos(k.rotation.y))
	var to_camera := (Vector2(w.camera.position.x, w.camera.position.z) - Vector2(c["karma_spot"])).normalized()
	assert_gt(kf.dot(to_camera), 0.3, "the karma's face is toward the camera, not its back")


func test_door_view_stays_inside_the_fight_room() -> void:
	var w := make_world()
	for c: Dictionary in lm.combat:
		w.place(c["carpet"], PI)
		w._update_camera(1.0, true)
		var cam := Vector2(w.camera.position.x, w.camera.position.z)
		assert_eq(lm.region_at(cam), lm.region_at(c["carpet"]), "the camera is in %s's room" % c["karma"])


func test_continue_faces_open_floor_with_room_behind() -> void:
	var w := make_world()
	w.restore_position({"x": 20.0, "z": 1.05, "yaw": 0.0})    # saved facing the East Arm's side wall
	var f := Vector2(sin(w.yaw), cos(w.yaw))
	assert_gt(lm.clear_run(w.pos2(), f), 2.5, "faces along the passage, not the wall")


func test_title_page_shows_no_signs_or_names() -> void:
	var b := TitleBackdrop.make(t, lm)
	add_child_autofree(b)
	assert_true(b.dungeon.signs_off)
	for l in b.dungeon.door_signs + b.dungeon.name_labels:
		assert_false(l.visible, "no sign or name under the title sign")
	# No karma lamp fills the title page: along the whole walk none is both near and in
	# front of the camera (the walk now starts in the hall, 2026-12-26).
	var s := 0.0
	while s < b.path_len:
		var v := b.walk_view(s)
		var look := (v[1] - v[0]).normalized()
		for l: Dictionary in lm.lamps:
			var to := Vector3(l["pos"].x, 1.5, l["pos"].y) - v[0]
			if to.length() < 2.6:
				assert_gt(rad_to_deg(look.angle_to(to)), 42.0, "a lamp near the camera is past the picture's edge")
		s += 0.2


func test_lamps_lanterns_and_halos_hide_right_by_the_camera() -> void:
	var w := make_world()
	var hidden := 0
	var halos := 0
	for n in w.dungeon.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if g is Sprite3D and g.visibility_range_begin > 2.0:
			halos += 1
		elif g.visibility_range_begin > 1.0 and g.visibility_range_begin < 3.0:
			hidden += 1
	assert_gt(hidden, 40, "lamp pieces, arm signs and lanterns hide up close")
	assert_gt(halos, 20, "halos hide sooner")


func test_points_tag_is_drawn_over_every_box() -> void:
	var h := Hud.new()
	add_child_autofree(h)
	h.points(25, "points")
	var layer := h.get_node_or_null("Tags") as CanvasLayer
	assert_not_null(layer, "the tag has its own layer")
	assert_gt(layer.layer, 1, "above the boxes (layer 1)")
	assert_eq(layer.get_child_count(), 1)
