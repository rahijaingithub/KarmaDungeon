extends GutTest
## Owner's test, 18 December: "Cube gets merged with walls.", "Camera is slow. It is
## too close to cube many times and do not quickly change itself to get behind cube at
## a distance", and "The guna balls circling the cube stutters when while circling it
## comens between the player and cube".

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


func test_cube_body_stays_out_of_a_corridor_wall() -> void:
	var w := make_world()
	var reach := w.tv("cube_wall_reach")
	# The east arm's corridor runs along x, its walls on the floor's edge at z = -1.5
	# and 1.5 (corridor_half). A spot on it with no door near.
	var x := 6.0
	while lm.near_door(Vector2(x, -1.5), 2.5) or lm.near_door(Vector2(x, 1.5), 2.5):
		x += 0.5
	assert_lt(x, 30.0, "found a plain stretch of corridor")
	for side in [-1.0, 1.0]:
		var p := Vector2(x, 0.0)
		for i in range(100):
			var to := p + Vector2(0, side * 0.05)
			if w.fits(p, to):
				p = to
		assert_gt(absf(p.y), 0.5, "it walked up to the wall")
		assert_lt(absf(p.y), 1.5 - reach + 0.06, "but its body stays out of the wall")


func test_a_cube_put_near_a_wall_can_walk_away() -> void:
	var w := make_world()
	w.place(Vector2(9.0, -1.05), PI)       # nearer the wall than the body allows
	var from := w.pos2()
	hold(w, "move_down", 0.3)
	assert_gt(w.pos2().distance_to(from), 0.5, "it walked away from the wall")


func test_wall_gap_sees_walls_but_not_open_floor() -> void:
	var w := make_world()
	var reach := w.tv("cube_wall_reach")
	assert_almost_eq(w.wall_gap(Vector2(9.0, 0.0), reach), reach, 0.001, "middle of the corridor: no wall near")
	assert_lt(w.wall_gap(Vector2(9.0, -1.05), reach), 0.5, "a wall just above")


func test_camera_comes_round_behind_a_cube_walking_toward_the_screen() -> void:
	var w := make_world()
	# Down the east corridor, facing east (+x), the camera behind to the west.
	w.place(Vector2(12.0, 0.0), PI * 0.5)
	for i in range(60):
		w.walk_step(DT)
	assert_gt(sin(w.view_yaw()), 0.9, "looking east to start")
	# Walk west, toward the screen, for two seconds.
	Input.action_press("move_down")
	for i in range(120):
		w.walk_step(DT)
	Input.action_release("move_down")
	assert_lt(sin(w.view_yaw()), -0.7, "the camera has come round behind the cube, looking west")


func test_camera_turns_twice_as_fast_as_the_sample() -> void:
	var w := make_world()
	assert_almost_eq(w.tv("turn_rate"), 6.4, 0.001)


func test_a_circling_guna_glides_past_the_view_line() -> void:
	var eye := Vector3(0, 2.95, 3.0)
	var head := Vector3(0, 1.0, 0)
	var centre := Vector3(0, 1.6, 0)
	var last := Vector3.INF
	var most := 0.0
	for i in range(721):
		var a := i * TAU / 720.0
		var p := centre + Vector3(cos(a) * 0.9, 0.0, sin(a) * 0.9)
		p.y += WorldView.guna_lift(a, p, eye, head, 0.8)
		p = WorldView.off_view_line(p, eye, head, 0.8)
		if last != Vector3.INF:
			most = maxf(most, p.distance_to(last))
		last = p
	# Each of the 720 steps moves the ring point 0.008 m; no step jumps.
	assert_lt(most, 0.08, "no jump as the Guna passes in front of the cube")
	var front := centre + Vector3(0, 0, 0.9)
	var lifted := front.y + WorldView.guna_lift(PI * 0.5, front, eye, head, 0.8)
	assert_gt(lifted, 1.0 + 1.95 * 0.3 + 0.7, "right in front it is well above the line to the cube's head")


## Owner, 2026-12-18: "Why the siddhshila has two dots. It should have only one dot."
## No soul waits in the crescent; the child's soul is the one dot, at the ending.
func test_no_soul_waits_at_siddhashila() -> void:
	var w := make_world()
	var sd: Dictionary = lm.L["siddhashila"]
	var spot := Vector3(0, float(sd["soul_y"]) + 1.0, float(sd["crescent_z"]))
	var found := 0
	for n in w.dungeon.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		if m.global_position.distance_to(spot) > 12.0:
			continue
		for p: Vector3 in m.mesh.get_faces():
			if (m.global_transform * p).distance_to(spot) < 3.0:
				found += 1
				break
	assert_eq(found, 0, "nothing in the crescent before the ending")
	assert_gt(EndingView.SOUL.v, 0.95, "the soul is a white light")
	assert_lt(EndingView.SOUL.s, 0.1)


## Owner, 2026-12-20: "camera is too close" (the Antaraya Room). Standing close, the
## walking camera widens its view, so the cube is smaller in the picture.
func test_close_camera_widens_its_view() -> void:
	var w := WorldView.new()
	w.tuning = DataLoader.read_json("res://data/tuning.json")
	assert_almost_eq(w.close_fov(1.0), w.tv("camera_fov_close"), 0.01)
	assert_almost_eq(w.close_fov(6.0), w.tv("camera_fov"), 0.01)
	var mid := w.close_fov(2.66)    # the fight door's side view in the Antaraya Room
	assert_true(mid > w.tv("camera_fov") + 8.0, "the door view is wider: %s" % mid)
	w.free()


## Owner, 2026-12-22: "about 2/3 size" (from pictures at three sizes). The dungeon's
## cubes are smaller; the fight screen keeps the sample's size; the cube still squashes
## around its own size and keeps clear of walls by its own half width.
func test_dungeon_cubes_are_about_two_thirds_size() -> void:
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	var ws := float(tuning["cube_world_scale"]["value"])
	assert_almost_eq(CubeActor.world_size(), ws, 0.001)
	assert_almost_eq(ws / CubeActor.SCALE, 2.0 / 3.0, 0.04, "about 2/3 of the old size")
	var w := make_world()
	assert_almost_eq(w.cube.pivot.scale.x, ws, 0.001, "the walking cube")
	var k: CubeActor = w.dungeon.karma_cubes.values()[0]
	assert_almost_eq(k.pivot.scale.x, ws, 0.001, "a karma cube at its door")
	w.cube.squash(0.2)
	assert_almost_eq(w.cube.pivot.scale.y, ws * 0.8, 0.001, "squash keeps the small size")
	var fight_cube := CubeActor.make(Color("#ff8f6b"))
	assert_almost_eq(fight_cube.pivot.scale.x, CubeActor.SCALE, 0.001, "the fight screen's size")
	fight_cube.free()
	var half := CubeActor.BODY.x * ws * 0.5
	assert_gt(w.tv("cube_wall_reach"), half + 0.17, "the body stays out of a wall")
	assert_lt(w.tv("cube_radius"), half, "doors feel easy")
