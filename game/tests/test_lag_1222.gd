extends GutTest
## Owner, 2026-12-22: "Game speed, I feel bit lag not serious." (DEC-117)
## 1. The walking cube and camera move on every picture drawn, not only on Godot's
##    60 fixed steps a second, and walk the same way at any picture rate.
## 2. The log book (?log, --log) records the speed: pictures a second, long pictures,
##    and the log book's own time.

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


## Walks right for `seconds` at `rate` pictures a second, as the engine would call it.
func walk_at(w: WorldView, rate: float, seconds: float) -> Array[float]:
	var moves: Array[float] = []
	Input.action_press("move_right")
	var n := roundi(seconds * rate)
	for i in range(n):
		var before := w.cube.position
		w._process(1.0 / rate)
		moves.append((w.cube.position - before).length())
	Input.action_release("move_right")
	return moves


func test_the_cube_moves_on_every_picture_at_144() -> void:
	var w := make_world()
	w.place(Vector2(-3.0, 3.0), PI * 0.5)
	var moves := walk_at(w, 144.0, 0.5)
	for i in range(moves.size()):
		assert_gt(moves[i], 0.0, "picture %d of 144 a second moves the cube" % i)


func test_the_camera_moves_on_every_picture_at_120() -> void:
	var w := make_world()
	w.place(Vector2(-3.0, 3.0), PI * 0.5)
	Input.action_press("move_right")
	var still := 0
	for i in range(60):
		var before := w.camera.position
		w._process(1.0 / 120.0)
		if (w.camera.position - before).length() < 0.00001:
			still += 1
	Input.action_release("move_right")
	assert_eq(still, 0, "the camera follows on every picture")


func test_time_not_pictures_same_walk_at_30_60_and_144() -> void:
	var ends: Array[Vector2] = []
	for rate in [30.0, 60.0, 144.0]:
		var w := make_world()
		w.place(Vector2(-3.0, 3.0), PI * 0.5)
		walk_at(w, rate, 1.0)
		ends.append(w.pos2())
	assert_gt(ends[1].distance_to(Vector2(-3.0, 3.0)), 2.0, "a second of walking goes a good way")
	assert_almost_eq(ends[0].distance_to(ends[1]), 0.0, 0.05, "30 a second walks as far as 60")
	assert_almost_eq(ends[2].distance_to(ends[1]), 0.0, 0.05, "144 a second walks as far as 60")


func test_a_long_picture_is_cut_into_fixed_slices() -> void:
	# A 0.1 s picture is the same as six 1/60 s steps, so a slow picture never takes
	# one long stride through a wall or past a bridge end.
	var a := make_world()
	var b := make_world()
	a.place(Vector2(-3.0, 3.0), PI * 0.5)
	b.place(Vector2(-3.0, 3.0), PI * 0.5)
	Input.action_press("move_right")
	a._process(0.1)
	for i in range(6):
		b.walk_step(DT)
	Input.action_release("move_right")
	assert_almost_eq(a.pos2().x, b.pos2().x, 0.0001)
	assert_almost_eq(a.pos2().y, b.pos2().y, 0.0001)


func test_a_long_picture_does_not_cross_a_wall() -> void:
	var w := make_world()
	w.place(Vector2(0.0, 0.0), PI * 0.5)
	# Walking right for a long time, one picture of 3 seconds: the cube stops at the
	# hall's wall as it does step by step.
	var step_by_step := make_world()
	step_by_step.place(Vector2(0.0, 0.0), PI * 0.5)
	Input.action_press("move_right")
	w._process(3.0)
	for i in range(180):
		step_by_step.walk_step(DT)
	Input.action_release("move_right")
	assert_almost_eq(w.pos2().x, step_by_step.pos2().x, 0.0001, "the same place as 180 steps")
	assert_true(lm.walkable(w.pos2()), "still on the floor")


func test_no_walking_while_not_active() -> void:
	var w := make_world()
	w.place(Vector2(-3.0, 3.0), PI * 0.5)
	w.active = false
	var moves := walk_at(w, 60.0, 0.3)
	for m in moves:
		assert_eq(m, 0.0)


# ---- the log book's speed lines ----

func test_speed_line_every_five_seconds() -> void:
	var book := PlayLog.new()
	book.speed = PlayLog.new_speed()
	var lines: Array[Dictionary] = []
	for i in range(330):            # 5.5 seconds at 60 a second
		lines.append_array(book.note_picture(1000.0 / 60.0))
	assert_eq(lines.size(), 1, "one speed line in 5.5 seconds")
	var l := lines[0]
	assert_eq(String(l["what"]), "speed")
	assert_almost_eq(float(l["pictures_per_second"]), 60.0, 0.5)
	assert_eq(int(l["over_33_ms"]), 0)
	book.free()


func test_slow_pictures_are_counted_and_a_long_one_gets_its_own_line() -> void:
	var book := PlayLog.new()
	book.speed = PlayLog.new_speed()
	var lines: Array[Dictionary] = []
	for i in range(100):
		lines.append_array(book.note_picture(16.7))
	lines.append_array(book.note_picture(40.0))
	lines.append_array(book.note_picture(60.0))
	lines.append_array(book.note_picture(150.0, true))
	assert_eq(lines.size(), 1, "only the 150 ms picture so far")
	assert_eq(String(lines[0]["what"]), "long picture")
	assert_true(bool(lines[0]["log_book_screenshot_just_before"]))
	while lines.size() < 2:
		lines.append_array(book.note_picture(16.7))
	var s := lines[1]
	assert_eq(String(s["what"]), "speed")
	assert_eq(int(s["over_33_ms"]), 3, "40, 60 and 150 ms")
	assert_eq(int(s["over_50_ms"]), 2, "60 and 150 ms")
	assert_almost_eq(float(s["longest_ms"]), 150.0, 0.01)
	assert_eq(int(s["over_100_ms"]), 1)
	book.free()


func test_a_slow_computer_does_not_fill_the_book() -> void:
	var book := PlayLog.new()
	book.speed = PlayLog.new_speed()
	var long_lines := 0
	var speed_line := {}
	for i in range(40):             # 40 pictures of 150 ms: 6 seconds
		for l: Dictionary in book.note_picture(150.0):
			if String(l["what"]) == "long picture":
				long_lines += 1
			else:
				speed_line = l
	assert_between(long_lines, 5, 7, "about one long-picture line a second")
	assert_eq(int(speed_line.get("over_100_ms", 0)), 34, "the speed line counts them all")
	book.free()


func test_a_hidden_tab_is_not_counted_as_slow() -> void:
	var book := PlayLog.new()
	book.speed = PlayLog.new_speed()
	assert_eq(book.note_picture(5000.0).size(), 0, "the game hidden for 5 s says nothing")
	assert_eq(int(book.speed["pictures"]), 0)
	book.free()


func test_book_page_sums_up_the_speed() -> void:
	var lines := [
		{"what": "speed", "pictures_per_second": 58.0, "over_100_ms": 0},
		{"what": "speed", "pictures_per_second": 42.0, "over_100_ms": 1},
		{"what": "long picture", "ms": 180.0},
	]
	var html := PlayLog.speed_summary(lines)
	assert_string_contains(html, "lowest <b>42</b>")
	assert_string_contains(html, "average <b>50</b>")
	assert_string_contains(html, "100 ms: <b>1</b>")
	assert_string_contains(PlayLog.speed_summary([]), "not recorded")
