extends GutTest
## Line-ups, the karma's four, losing moves (TECHNICAL_DESIGN.md 7.3).

var t: Tables


func before_all() -> void:
	t = DataLoader.load_tables()["tables"]


func rng(seed_value: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r


func test_req_fight_04_at_least_one_shedding_at_most_three_shielding() -> void:
	var held := ["Push", "Jelly", "Hop Away", "Heal", "Rock", "Stomp"]
	assert_true(LineupRules.is_legal(t, ["Push", "Jelly", "Hop Away", "Heal"], held))
	assert_false(LineupRules.is_legal(t, ["Jelly", "Hop Away", "Heal", "Rock"], held), "no Shedding move")
	assert_true(LineupRules.is_legal(t, ["Push", "Stomp", "Jelly", "Rock"], held))
	assert_false(LineupRules.is_legal(t, ["Push", "Jelly", "Hop Away"], held), "fewer than 4 while more are held")
	assert_false(LineupRules.is_legal(t, ["Push", "Push", "Jelly", "Heal"], held), "a move twice")
	assert_false(LineupRules.is_legal(t, ["Push", "Dash", "Jelly", "Heal"], held), "a move not held")


func test_req_fight_15_no_shedding_move_no_entry() -> void:
	assert_false(LineupRules.can_enter_combat(t, ["Jelly", "Heal"]))
	assert_false(LineupRules.can_enter_combat(t, []))
	assert_true(LineupRules.can_enter_combat(t, ["Jelly", "Dash"]))


func test_req_fight_16_popup_only_above_four() -> void:
	assert_false(LineupRules.needs_popup(t, ["Push", "Jelly", "Heal", "Rock"]))
	assert_true(LineupRules.needs_popup(t, ["Push", "Jelly", "Heal", "Rock", "Fog"]))
	assert_true(LineupRules.is_legal(t, ["Push", "Jelly"], ["Push", "Jelly"]), "fights with all it has")


func test_req_fight_17_tray_starts_with_last_fights_moves_still_held() -> void:
	assert_eq(LineupRules.first_tray(["Push", "Fog", "Jelly", "Rock"], ["Push", "Jelly", "Rock", "Heal", "Stomp"]), ["Push", "Jelly", "Rock"] as Array[String])


func test_req_fight_18_time_out_uses_the_last_four() -> void:
	var held := ["Push", "Jelly", "Heal", "Rock", "Stomp", "Fog"]
	var last := ["Stomp", "Fog", "Rock", "Heal"]
	assert_eq(LineupRules.timeout_lineup(t, LineupRules.first_tray(last, held), held), ["Stomp", "Fog", "Rock", "Heal"] as Array[String])


func test_req_fight_19_time_out_without_full_last_four_fills_first_held() -> void:
	var held := ["Jelly", "Heal", "Push", "Rock", "Fog", "Dash"]
	assert_eq(LineupRules.timeout_lineup(t, [], held), ["Push", "Jelly", "Heal", "Rock"] as Array[String], "first held, Shedding kept")
	assert_eq(LineupRules.timeout_lineup(t, ["Fog"], held), ["Fog", "Push", "Jelly", "Heal"] as Array[String])
	var four := LineupRules.timeout_lineup(t, ["Jelly", "Heal", "Rock"], held)
	assert_true(LineupRules.is_legal(t, four, held), str(four))
	assert_eq(four, ["Jelly", "Heal", "Rock", "Push"] as Array[String])


func test_req_fight_19_time_out_always_legal() -> void:
	var r := rng(7)
	var all := t.move_order.duplicate()
	for i in range(300):
		var held: Array = []
		var n := r.randi_range(5, 14)
		var bag := all.duplicate()
		while held.size() < n:
			held.append(bag.pop_at(r.randi_range(0, bag.size() - 1)))
		if not LineupRules.can_enter_combat(t, held):
			continue
		var tray: Array = []
		for m in held:
			if r.randf() < 0.3 and tray.size() < 4:
				tray.append(m)
		var four := LineupRules.timeout_lineup(t, tray, held)
		assert_true(LineupRules.is_legal(t, four, held), "%s from %s" % [four, held])


func test_req_fight_12_signature_always_and_others_from_the_seven() -> void:
	var r := rng(11)
	for k in t.karmas:
		var kname := String(k["name"])
		var pool := KarmaLineup.pool(t, kname)
		assert_eq(pool.size(), 7, kname)
		for i in range(60):
			var four := KarmaLineup.pick(t, kname, r)
			assert_eq(four.size(), 4)
			assert_eq(four[0], k["signature"], kname)
			for j in range(1, 4):
				assert_true(pool.has(four[j]), "%s picked %s" % [kname, four[j]])
			assert_true(LineupRules.count_shedding(t, four) >= 1)
			assert_true(4 - LineupRules.count_shedding(t, four) <= 3)


func test_req_fight_27_new_random_set_each_try() -> void:
	var r := rng(3)
	var seen := {}
	for i in range(40):
		seen[str(KarmaLineup.pick(t, "Mohaniya", r))] = true
	assert_gt(seen.size(), 5, "different line-ups over 40 tries")


func test_req_fight_14_karmas_never_stronger_with_gunas() -> void:
	# The karma's pick takes no Guna or run data at all; same seed, same four.
	var a := KarmaLineup.pick(t, "Ayu", rng(5))
	var b := KarmaLineup.pick(t, "Ayu", rng(5))
	assert_eq(a, b)


func test_req_move_16_standard_mode_only_with_five_or_more() -> void:
	var r := rng(1)
	assert_eq(MoveLoss.after_lost_fight(t, "standard", ["Push", "Jelly", "Heal", "Rock"], r), "", "4 held")
	assert_ne(MoveLoss.after_lost_fight(t, "standard", ["Push", "Jelly", "Heal", "Rock", "Fog"], r), "", "5 held")


func test_req_move_16_never_the_last_shedding_move() -> void:
	var r := rng(2)
	for i in range(200):
		var lost := MoveLoss.after_lost_fight(t, "standard", ["Push", "Jelly", "Heal", "Rock", "Fog"], r)
		assert_ne(lost, "Push")
	var seen := {}
	for i in range(200):
		seen[MoveLoss.after_lost_fight(t, "standard", ["Push", "Dash", "Heal", "Rock", "Fog"], r)] = true
	assert_true(seen.has("Push") and seen.has("Dash"), "with two Shedding moves either may go")


func test_req_move_17_kid_mode_costs_nothing() -> void:
	assert_eq(MoveLoss.after_lost_fight(t, "kid", ["Push", "Jelly", "Heal", "Rock", "Fog", "Dash"], rng(1)), "")


func test_req_quiz_05_strip_may_take_any_move() -> void:
	var r := rng(4)
	var seen := {}
	for i in range(400):
		seen[MoveLoss.quiz_strip(["Push", "Jelly", "Cover"], r)] = true
	assert_eq(seen.size(), 3)
	assert_eq(MoveLoss.quiz_strip([], r), "")


func test_req_start_16_17_19_27_starting_moves() -> void:
	assert_eq(StartingMoves.shedding_options(t), ["Push", "Dash", "Stomp"] as Array[String])
	assert_eq(StartingMoves.shielding_options(t), ["Jelly", "Hop Away", "Heal"] as Array[String])
	assert_eq(StartingMoves.finish(t, "", ""), ["Push", "Jelly"] as Array[String])
	assert_eq(StartingMoves.finish(t, "Stomp", ""), ["Stomp", "Jelly"] as Array[String])
	assert_eq(StartingMoves.finish(t, "", "Heal"), ["Push", "Heal"] as Array[String])
	assert_eq(StartingMoves.finish(t, "Dash", "Hop Away"), ["Dash", "Hop Away"] as Array[String])
	assert_eq(StartingMoves.finish(t, "Cover", "Rock"), ["Push", "Jelly"] as Array[String], "special moves cannot be picked")
