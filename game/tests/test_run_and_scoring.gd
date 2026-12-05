extends GutTest
## Rewards, scoring, Kevalgyan, map state (TECHNICAL_DESIGN.md 7.3).

var t: Tables


func before_all() -> void:
	t = DataLoader.load_tables()["tables"]


func rng(seed_value: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r


func choice(room: int, mode: String, result: String, karma: String = "") -> Dictionary:
	for c in Rewards.quiz_choices(t, room, mode):
		if c["result"] == result and (karma == "" or c.get("karma", "") == karma):
			return c
	return {}


func test_req_quiz_01_02_four_choices_two_right_one_none_one_wrong() -> void:
	for room in range(1, 5):
		for mode in ["kid", "standard"]:
			var kinds := {}
			var cs := Rewards.quiz_choices(t, room, mode)
			assert_eq(cs.size(), 4)
			for c in cs:
				kinds[c["result"]] = int(kinds.get(c["result"], 0)) + 1
			assert_eq(kinds, {"right": 2, "none": 1, "wrong": 1}, "room %d %s" % [room, mode])


func test_req_quiz_03_which_right_choice_gives_which_move() -> void:
	var want := {"Jnanavaraniya": "Anchor", "Darshanavaraniya": "Big Press", "Mohaniya": "Fog", "Vedaniya": "Rock",
		"Antaraya": "Hot and Cold", "Ayu": "Cover", "Nama": "Shape-Shift", "Gotra": "Sticky"}
	for room in range(1, 5):
		for c in Rewards.quiz_choices(t, room, "kid"):
			if c["result"] == "right":
				assert_eq(c["move"], want[c["karma"]], c["karma"])


func test_req_quiz_08_kid_choices_name_no_karma() -> void:
	for room in range(1, 5):
		for c in Rewards.quiz_choices(t, room, "kid"):
			for k in t.karma_by_name:
				assert_false(String(c["text"]).contains(k), "room %d: %s" % [room, c["text"]])


func test_req_quiz_09_standard_choices_name_four_different_karmas() -> void:
	for room in range(1, 5):
		var named := {}
		for c in Rewards.quiz_choices(t, room, "standard"):
			var first := String(c["text"]).split(",")[0]
			assert_true(t.karma_by_name.has(first), first)
			named[first] = true
		assert_eq(named.size(), 4, "room %d" % room)


func test_req_quiz_10_room_3_question_is_the_owners() -> void:
	assert_string_contains(Rewards.quiz_question(t, 3, "kid"), "A cube is on a train ride. It wants to run and play, but it has to stay in its seat.")


func test_req_text_04_teaching_lines_capital_and_full_stop() -> void:
	for room in range(1, 5):
		var line := Rewards.teaching_line(t, room)
		assert_true(line.length() > 3)
		assert_eq(line.substr(0, 1), line.substr(0, 1).to_upper())
		assert_true(line.ends_with("."), line)


func test_req_quiz_02_right_answer_gives_move_and_25() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	var r := run.answer_quiz(t, choice(1, "kid", "right", "Jnanavaraniya"), rng(1))
	assert_eq(r["move"], "Anchor")
	assert_true(r["new"])
	assert_eq(r["points"], 25)
	assert_true(run.held.has("Anchor"))


func test_req_quiz_06_move_already_held_gives_nothing() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	run.answer_quiz(t, choice(1, "kid", "right", "Jnanavaraniya"), rng(1))
	var r := run.answer_quiz(t, choice(1, "kid", "right", "Jnanavaraniya"), rng(1))
	assert_false(r["new"])
	assert_eq(r["points"], 0)
	assert_eq(run.score(), 25)


func test_req_quiz_02_wrong_answer_strips_one_move_none_does_nothing() -> void:
	var run := RunState.begin(t, "standard", ["Push", "Jelly"])
	var r := run.answer_quiz(t, choice(2, "standard", "none"), rng(1))
	assert_eq(run.held.size(), 2)
	assert_eq(r["kind"], "none")
	r = run.answer_quiz(t, choice(2, "standard", "wrong"), rng(1))
	assert_eq(run.held.size(), 1)
	assert_true(["Push", "Jelly"].has(r["lost"]))
	run.answer_quiz(t, choice(2, "standard", "wrong"), rng(1))
	r = run.answer_quiz(t, choice(2, "standard", "wrong"), rng(1))
	assert_eq(r["lost"], "", "no move to lose")


func test_req_score_12_each_move_scores_once() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	run.answer_quiz(t, choice(2, "kid", "right", "Mohaniya"), rng(1))
	run.lose_move("Fog")
	var r := run.answer_quiz(t, choice(2, "kid", "right", "Mohaniya"), rng(1))
	assert_true(r["new"], "won back in its room (REQ-MOVE-18)")
	assert_eq(r["points"], 0, "points for an answer only once")
	assert_eq(run.score(), 25)


func test_req_score_12_starting_move_scores_50_once_after_lost_and_won_back() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	var r := run.solve_puzzle(t, 1, "crates")
	assert_eq(r["points"], 0, "held starting move gives nothing")
	run.lose_move("Push")
	r = run.solve_puzzle(t, 1, "lever")
	assert_eq(r["points"], 50)
	run.lose_move("Push")
	r = run.solve_puzzle(t, 1, "crates")
	assert_eq(r["points"], 0, "once")


func test_req_puz_05_06_each_way_gives_one_move() -> void:
	var want := {[1, "crates"]: "Push", [1, "lever"]: "Push", [2, "lanes"]: "Hop Away", [2, "buttons"]: "Heal",
		[3, "gates"]: "Stomp", [4, "quiet_pad"]: "Jelly", [4, "clear_lane"]: "Dash"}
	for k in want:
		var run := RunState.begin(t, "kid", [])
		var r := run.solve_puzzle(t, k[0], k[1])
		assert_eq(r["move"], want[k])
		assert_eq(run.held.size(), 1, "one move per solve")
		assert_eq(r["points"], 50)


func test_req_score_01_karma_100_and_req_fight_25_stays_defeated() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	var r := run.fight_ended(t, "Nama", "won", ["Push", "Jelly"], rng(1))
	assert_eq(r["points"], 100)
	assert_eq(r["guna"], "Sukshmatva")
	r = run.fight_ended(t, "Nama", "won", ["Push", "Jelly"], rng(1))
	assert_eq(r["points"], 0)
	assert_eq(run.defeated, ["Nama"] as Array[String])


func test_req_move_17_tie_costs_nothing() -> void:
	var run := RunState.begin(t, "standard", ["Push", "Jelly", "Heal", "Rock", "Fog"])
	run.held.append_array(["Dash"])
	var r := run.fight_ended(t, "Ayu", "tie", ["Push", "Jelly", "Heal", "Rock"], rng(1))
	assert_eq(r["lost"], "")
	assert_eq(run.held.size(), 6)


func test_req_move_16_lost_fight_standard_takes_one() -> void:
	var run := RunState.begin(t, "standard", ["Push", "Jelly", "Heal", "Rock", "Fog"])
	var r := run.fight_ended(t, "Ayu", "lost", ["Push", "Jelly", "Heal", "Rock"], rng(1))
	assert_ne(r["lost"], "")
	assert_eq(run.held.size(), 4)
	assert_true(run.held.has("Push"))


func test_req_fight_17_last_four_kept() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	run.fight_ended(t, "Ayu", "lost", ["Push", "Jelly"], rng(1))
	assert_eq(run.last_four, ["Push", "Jelly"] as Array[String])


func test_req_score_04_05_bridge_values_and_first_try_only() -> void:
	var kid := RunState.begin(t, "kid", [])
	assert_eq(kid.bridge_done(t, "b1", true), 10)
	assert_eq(kid.bridge_done(t, "b1", true), 0, "once")
	assert_eq(kid.bridge_done(t, "b2", false), 0)
	assert_eq(kid.bridge_done(t, "b2", true), 0, "first try failed: no bonus for that bridge (REQ-BRIDGE-10)")
	var std := RunState.begin(t, "standard", [])
	assert_eq(std.bridge_done(t, "b1", true), 20)
	kid.kevalgyan = true
	std.kevalgyan = true
	assert_eq(kid.bridge_done(t, "b3", true), 15)
	assert_eq(std.bridge_done(t, "b3", true), 30)


func test_req_score_06_07_moksha_and_time_bonus_never_below_zero() -> void:
	var run := RunState.begin(t, "kid", [])
	run.add_combat_time(250.7)
	var r := run.finish(t)
	assert_eq(r["moksha"], 300)
	assert_eq(r["time_bonus"], 350)
	var slow := RunState.begin(t, "kid", [])
	slow.add_combat_time(900.0)
	assert_eq(slow.finish(t)["time_bonus"], 0)


func test_req_score_08_points_never_taken_away() -> void:
	var run := RunState.begin(t, "standard", ["Push", "Jelly", "Heal", "Rock", "Fog"])
	run.answer_quiz(t, choice(1, "standard", "right", "Jnanavaraniya"), rng(1))
	var before := run.score()
	run.answer_quiz(t, choice(1, "standard", "wrong"), rng(2))
	run.fight_ended(t, "Ayu", "lost", ["Push", "Jelly", "Heal", "Rock"], rng(1))
	assert_eq(run.score(), before)
	assert_eq(run.award("quiz:Anchor", 999), 0)


func test_req_kev_01_02_every_order_of_the_right_four() -> void:
	var four := ["Jnanavaraniya", "Darshanavaraniya", "Mohaniya", "Antaraya"]
	var count := 0
	for a in four:
		for b in four:
			for c in four:
				for d in four:
					var order := [a, b, c, d]
					var uniq := {}
					for x in order:
						uniq[x] = true
					if uniq.size() != 4:
						continue
					count += 1
					assert_true(Kevalgyan.reached_now(t, order), str(order))
					assert_true(Kevalgyan.reached(t, order + ["Ayu", "Nama"]))
	assert_eq(count, 24)


func test_req_kev_02_any_other_first_four_never() -> void:
	assert_false(Kevalgyan.reached(t, ["Jnanavaraniya", "Darshanavaraniya", "Mohaniya", "Ayu", "Antaraya"]))
	assert_false(Kevalgyan.reached(t, ["Vedaniya", "Jnanavaraniya", "Darshanavaraniya", "Mohaniya", "Antaraya"]))
	assert_false(Kevalgyan.still_possible(t, ["Nama"]))
	assert_true(Kevalgyan.still_possible(t, ["Mohaniya", "Antaraya"]))


func test_req_kev_01_run_gets_200_once_at_the_fourth() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	var got := 0
	for k in ["Antaraya", "Mohaniya", "Darshanavaraniya", "Jnanavaraniya", "Ayu"]:
		var r := run.fight_ended(t, k, "won", ["Push"], rng(1))
		got += int(r["keval_points"])
	assert_true(run.kevalgyan)
	assert_eq(got, 200)
	var no := RunState.begin(t, "kid", ["Push", "Jelly"])
	for k in ["Antaraya", "Nama", "Mohaniya", "Darshanavaraniya", "Jnanavaraniya"]:
		no.fight_ended(t, k, "won", ["Push"], rng(1))
	assert_false(no.kevalgyan)


func test_req_dun_20_stages_by_room() -> void:
	assert_eq(MapState.stages(t, 1), 3)
	assert_eq(MapState.stages(t, 2), 4)
	assert_eq(MapState.stages(t, 3), 3)
	assert_eq(MapState.stages(t, 4), 4)


func test_req_dun_21_held_on_entry_counts() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	run.enter_room(t, 1)
	assert_eq(MapState.dimmed(run.room_won, 1), 1, "Push")
	run.enter_room(t, 4)
	assert_eq(MapState.dimmed(run.room_won, 4), 1, "Jelly")
	assert_eq(MapState.dimmed(run.room_won, 2), 0)


func test_req_dun_25_stays_dimmed_after_a_loss() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	run.answer_quiz(t, choice(2, "kid", "right", "Mohaniya"), rng(1))
	assert_eq(MapState.dimmed(run.room_won, 2), 1)
	run.lose_move("Fog")
	assert_eq(MapState.dimmed(run.room_won, 2), 1)


func test_req_dun_19_karma_dots() -> void:
	assert_eq(MapState.karma_dot([], "Ayu"), "bright")
	assert_eq(MapState.karma_dot(["Ayu"], "Ayu"), "faded")


func test_req_fight_28_left_fight_standard_counts_as_lost_kid_nothing() -> void:
	var std := RunState.begin(t, "standard", ["Push", "Jelly", "Heal", "Rock", "Fog"])
	std.fight_started("Ayu")
	assert_ne(std.settle_left_fight(t, rng(1)), "")
	assert_eq(std.held.size(), 4)
	assert_true(std.fight_mark.is_empty())
	assert_eq(std.settle_left_fight(t, rng(1)), "", "never charged twice")
	var kid := RunState.begin(t, "kid", ["Push", "Jelly", "Heal", "Rock", "Fog"])
	kid.fight_started("Ayu")
	assert_eq(kid.settle_left_fight(t, rng(1)), "")
	assert_eq(kid.held.size(), 5)
	assert_true(kid.fight_mark.is_empty())
