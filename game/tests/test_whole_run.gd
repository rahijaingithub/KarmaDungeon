extends GutTest
## Whole run, rules only (TECHNICAL_DESIGN.md 7.3): from two starting moves to Moksha,
## with the final score worked out by hand.

var t: Tables


func before_all() -> void:
	t = DataLoader.load_tables()["tables"]


func test_whole_run_kid_mode_with_kevalgyan() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 42
	var run := RunState.begin(t, "kid", StartingMoves.finish(t, "", ""))
	assert_eq(run.held, ["Push", "Jelly"] as Array[String])
	run.enter_room(t, 1)
	for c in Rewards.quiz_choices(t, 1, "kid"):
		if c["result"] == "right":
			run.answer_quiz(t, c, r)                 # Anchor +25, Big Press +25
	run.solve_puzzle(t, 1, "crates")                 # Push already held: 0
	for b in ["b1", "b2", "b3"]:
		run.bridge_done(t, b, true)                  # 3 x 10
	for k in ["Jnanavaraniya", "Darshanavaraniya", "Mohaniya", "Antaraya"]:
		run.add_combat_time(40.0)
		run.fight_ended(t, k, "won", ["Push", "Anchor", "Big Press", "Jelly"], r)   # 4 x 100, then Kevalgyan 200
	assert_true(run.kevalgyan)
	run.bridge_done(t, "b4", true)                   # 15 after Kevalgyan
	run.bridge_done(t, "b5", true)                   # 15
	run.bridge_done(t, "b6", false)                  # fell: nothing
	for k in ["Vedaniya", "Ayu", "Nama", "Gotra"]:
		run.add_combat_time(35.0)
		run.fight_ended(t, k, "won", ["Push", "Anchor", "Big Press", "Jelly"], r)   # 4 x 100
	var end := run.finish(t)                         # Moksha 300; time bonus 600 - 300 = 300
	assert_eq(end["time_bonus"], 300)
	# 50 + 30 + 400 + 200 + 30 + 400 + 300 + 300
	assert_eq(run.score(), 1710)


func test_whole_run_standard_mode_without_kevalgyan() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var run := RunState.begin(t, "standard", StartingMoves.finish(t, "Stomp", "Heal"))
	run.solve_puzzle(t, 4, "clear_lane")             # Dash +50
	run.bridge_done(t, "b1", true)                   # 20
	for k in ["Nama", "Gotra", "Vedaniya", "Ayu", "Jnanavaraniya", "Darshanavaraniya", "Mohaniya", "Antaraya"]:
		run.add_combat_time(100.0)
		run.fight_ended(t, k, "won", ["Stomp", "Heal", "Dash"], r)
	assert_false(run.kevalgyan)
	run.finish(t)                                    # time 800 s: bonus 0
	assert_eq(run.score(), 50 + 20 + 800 + 300)
