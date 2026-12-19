extends GutTest
## Puzzle models (TECHNICAL_DESIGN.md 7.3 "Bridge and puzzle models"; 8.4 time, not
## pictures). Walks are given as directions, one square each.

var cfg: Dictionary
const R := Vector2i(1, 0)
const L := Vector2i(-1, 0)
const D := Vector2i(0, 1)
const U := Vector2i(0, -1)


func before_all() -> void:
	cfg = DataLoader.load_tables()["tables"].puzzles


## Takes one step in a direction and lets the time run until the cube stands still.
func step(m: GridWalker, dir: Vector2i, dt: float = 1.0 / 60.0) -> Array[String]:
	var seen: Array[String] = []
	m.advance(dt, dir)
	seen.append_array(m.events)
	var guard := 0
	while (m.moving() or m.rest > 0.0) and guard < 1000:
		m.advance(dt, Vector2i.ZERO)
		seen.append_array(m.events)
		guard += 1
	return seen


func walk(m: GridWalker, dirs: Array, dt: float = 1.0 / 60.0) -> Array[String]:
	var seen: Array[String] = []
	for d in dirs:
		seen.append_array(step(m, d, dt))
	return seen


func test_req_puz_08_crate_slides_one_square() -> void:
	var m := PuzzleLamps.new(cfg)
	walk(m, [R, R, R, U, U])            # to (3,1), beside crate C at (4,1)
	assert_eq(Vector2i(m.c, m.r), Vector2i(3, 1))
	walk(m, [R])
	assert_eq(m.crates[2], Vector2i(5, 1), "pushed one square")
	assert_eq(Vector2i(m.c, m.r), Vector2i(4, 1))
	assert_true(m.lamp_lit(2))


func test_req_puz_08_crate_cannot_enter_a_wall_or_another_crate() -> void:
	var m := PuzzleLamps.new(cfg)
	walk(m, [R, R, R, R, R, U])          # to (5,2), right of crate A at (4,2), B at (3,2)
	assert_eq(Vector2i(m.c, m.r), Vector2i(5, 2))
	var ev := walk(m, [L])
	assert_eq(m.crates[0], Vector2i(4, 2), "stuck: crate B is in the way")
	assert_eq(Vector2i(m.c, m.r), Vector2i(5, 2))
	assert_true(ev.has("crate_stuck:0"))


func test_req_puz_08_way_1_all_lamps_uncovered() -> void:
	var m := PuzzleLamps.new(cfg)
	walk(m, [R, R, U, U, R])             # (3,1)
	walk(m, [R])                         # C to (5,1)
	walk(m, [D])                         # A to (4,3)
	walk(m, [L])                         # B to (2,2)
	assert_eq(m.solved, "crates")
	for i in range(3):
		assert_true(m.lamp_lit(i))


func test_req_puz_08_way_2_lever_lifts_every_crate() -> void:
	var m := PuzzleLamps.new(cfg)
	walk(m, [D, R, R, R, R, R, R, R, R, U, U, L, U, U])
	assert_eq(Vector2i(m.c, m.r), Vector2i(7, 0))
	walk(m, [R])
	assert_eq(m.solved, "lever")
	assert_true(m.all_lit())


func test_req_puz_09_touching_a_sweet_sends_back_and_loses_nothing() -> void:
	var m := PuzzleSweets.new(cfg)
	walk(m, [R])                         # (1,2)
	var hit := false
	for i in range(600):
		m.advance(1.0 / 60.0, R if m.c < 2 else Vector2i.ZERO)
		if m.events.has("touched"):
			hit = true
			break
	assert_true(hit, "standing in a lane, a sweet comes")
	assert_eq(Vector2i(m.c, m.r), m.start)


func test_req_puz_09_buttons_in_order_close_the_chute() -> void:
	var m := PuzzleSweets.new(cfg)
	m.slow_sweets = 0.0                  # stop the sweets so only the buttons are tested
	walk(m, [U])                         # (0,1)
	var ev := walk(m, [R])               # pink (1,1) first: wrong, pops back up
	assert_true(ev.has("button_wrong:pink"))
	assert_eq(m.pressed.size(), 0)
	walk(m, [D, D, R, R])                # yellow (3,3)
	walk(m, [U, U, R, R])                # teal (5,1)
	walk(m, [L, L, L, L])                # pink (1,1)
	assert_eq(m.pressed, ["yellow", "teal", "pink"] as Array[String])
	assert_true(m.chute_closed)
	assert_eq(m.solved, "buttons")
	assert_eq(m.sweets().size(), 0)


func test_req_puz_09_lanes_way_far_door() -> void:
	var m := PuzzleSweets.new(cfg)
	m.slow_sweets = 0.0
	walk(m, [R, R, R, R, R, R, R, R])
	assert_eq(m.solved, "lanes")


## The sand timer is 9 seconds (4.5 in the sample, doubled: owner, 2026-12-18) and
## soft sand 1.72 s a square (0.86 in the sample, doubled: owner, 2026-12-19,
## "Yes make sand slower"), so the straight way through the sand is too late again.
func test_req_puz_11_soft_sand_is_too_slow_firm_path_is_in_time() -> void:
	var m := PuzzleGates.new(cfg)
	assert_eq(m.sand_seconds, 9.0)
	assert_eq(m.slow_step, 1.72)
	var ev := walk(m, [R, R, R])         # through the sand from the start, too late
	assert_true(ev.has("missed"), "the first gate has shut")
	assert_eq(Vector2i(m.c, m.r), m.start)
	assert_eq(m.sand, 0.0, "the timer turns over")
	m = PuzzleGates.new(cfg)
	walk(m, [D, R, R, R, U, U, R, R, R, D, D, R, R])
	assert_eq(m.solved, "gates")


func test_req_puz_12_15_quiet_pad_fills_only_while_nothing_is_pressed() -> void:
	var m := PuzzleRoom4.new(cfg)
	m.theta = 1.0
	walk(m, [D, R, R, R, R, U])          # onto the centre pad (4,2)
	if m.c != 4:
		m.place(Vector2i(4, 2))
	assert_true(m.on_pad())
	for i in range(120):
		m.advance(1.0 / 60.0, Vector2i.ZERO)
	var after_still := m.fill
	assert_gt(after_still, 0.3)
	m.pressing = true
	for i in range(60):
		m.advance(1.0 / 60.0, Vector2i.ZERO)
	assert_lt(m.fill, after_still, "any press drains the light")
	m.pressing = false
	for i in range(600):
		m.advance(1.0 / 60.0, Vector2i.ZERO)
	assert_eq(m.solved, "quiet_pad")


func test_req_puz_16_17_18_clear_lane() -> void:
	var m := PuzzleRoom4.new(cfg)
	m.theta = 30.0 * PI / 180.0          # the lane has just turned green
	assert_true(m.lane_safe())
	walk(m, [R, R, R, R, R, R, R, R])
	assert_eq(m.solved, "clear_lane")
	m = PuzzleRoom4.new(cfg)
	m.theta = 160.0 * PI / 180.0         # the pack is about to sweep the lane
	var ev := walk(m, [R, R, R, R, R, R, R, R])
	assert_true(ev.has("bumped"), "a bump sends the cube back")
	assert_eq(m.solved, "")


func test_req_puz_18_lane_open_about_1_3_seconds_every_10() -> void:
	var m := PuzzleRoom4.new(cfg)
	var open := 0.0
	for i in range(600):
		m.theta += 1.0 / 60.0 * TAU / m.lap
		if m.lane_safe():
			open += 1.0 / 60.0
	assert_almost_eq(open, 1.33, 0.05)


func test_req_puz_02_no_moves_needed() -> void:
	# The models take no moves at all: a cube holding nothing solves each one.
	var m := PuzzleLamps.new(cfg)
	walk(m, [D, R, R, R, R, R, R, R, R, U, U, L, U, U, R])
	assert_eq(m.solved, "lever")


## REQ-PERF-02: the same walk at 60 and at 30 steps a second gives the same yes and
## no results.
func test_req_perf_02_puzzles_same_at_60_and_30() -> void:
	for dt in [1.0 / 60.0, 1.0 / 30.0]:
		var g := PuzzleGates.new(cfg)
		walk(g, [D, R, R, R, U, U, R, R, R, D, D, R, R], dt)
		assert_eq(g.solved, "gates", "gates at dt %s" % dt)
		var g2 := PuzzleGates.new(cfg)
		assert_true(walk(g2, [R, R, R], dt).has("missed"), "sand miss at dt %s" % dt)
		var q := PuzzleRoom4.new(cfg)
		q.theta = 30.0 * PI / 180.0
		walk(q, [R, R, R, R, R, R, R, R], dt)
		assert_eq(q.solved, "clear_lane", "lane at dt %s" % dt)
		var p := PuzzleRoom4.new(cfg)
		p.place(Vector2i(4, 2))
		var t := 0.0
		while t < 5.2:
			p.advance(dt, Vector2i.ZERO)
			t += dt
		assert_eq(p.solved, "quiet_pad", "pad full in 5 s at dt %s" % dt)
