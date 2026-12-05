extends GutTest
## The rope bridge swing (TECHNICAL_DESIGN.md 7.3, 8.4; REQ-BRIDGE-03, -07, -08).

var tuning: Dictionary


func before_all() -> void:
	tuning = DataLoader.read_json("res://data/tuning.json")


func run(mode: String, push: float, running: bool, seconds: float, dt: float, keval: bool = false) -> BridgeModel:
	var m := BridgeModel.make(tuning, mode, 8.0, keval)
	var t := 0.0
	while t < seconds and not m.flipped and not m.at_far_end():
		m.step(dt, push, running)
		t += dt
	return m


func test_req_bridge_03_standing_still_settles() -> void:
	var m := BridgeModel.make(tuning, "standard", 8.0, false)
	m.a = 0.5
	for i in range(300):
		m.step(1.0 / 60.0, 0.0, false)
	assert_lt(m.a, 0.5)
	m.gust = 0.0
	m.a = 0.5
	for i in range(600):
		m.step(1.0 / 60.0, 0.0, false)
	assert_lt(m.a, 0.01, "settles when the cube stands still")


func test_req_bridge_07_kid_mode_walking_never_flips() -> void:
	assert_true(run("kid", 1.0, false, 10.0, 1.0 / 60.0).at_far_end())
	assert_true(run("kid", 1.0, true, 10.0, 1.0 / 60.0).at_far_end(), "even running")


func test_req_bridge_08_standard_mode_running_flips() -> void:
	assert_true(run("standard", 1.0, true, 10.0, 1.0 / 60.0).flipped)


func test_req_bridge_08_gusts_only_in_standard() -> void:
	assert_eq(BridgeModel.make(tuning, "kid", 8.0, false).gust, 0.0)
	assert_gt(BridgeModel.make(tuning, "standard", 8.0, false).gust, 0.0)


func test_req_bridge_06_three_to_four_seconds_walking() -> void:
	var m := BridgeModel.make(tuning, "kid", 8.0, false)
	var t := 0.0
	while not m.at_far_end():
		m.step(1.0 / 60.0, 1.0, false)
		t += 1.0 / 60.0
	assert_between(t, 3.0, 4.0)


func test_req_kev_04_faster_after_kevalgyan() -> void:
	var a := BridgeModel.make(tuning, "kid", 8.0, false)
	var b := BridgeModel.make(tuning, "kid", 8.0, true)
	assert_almost_eq(b.step(0.1, 1.0, false) / a.step(0.1, 1.0, false), 1.2, 0.001)


func test_req_perf_02_bridge_same_at_60_and_30() -> void:
	for case in [["kid", false], ["kid", true], ["standard", true]]:
		var a := run(case[0], 1.0, case[1], 10.0, 1.0 / 60.0)
		var b := run(case[0], 1.0, case[1], 10.0, 1.0 / 30.0)
		assert_eq(a.flipped, b.flipped, str(case))
		assert_eq(a.at_far_end(), b.at_far_end(), str(case))
