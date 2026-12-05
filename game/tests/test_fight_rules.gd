extends GutTest
## Fight rules (TECHNICAL_DESIGN.md 7.3, "Fight rules" and "Boosts").

var t: Tables
const COLS := ["Jelly", "Hop Away", "Rock", "Anchor", "Fog", "Shape-Shift", "Heal"]


func before_all() -> void:
	t = DataLoader.load_tables()["tables"]


## COMBAT_DRAFT.md 4a, first table: the Shedding move boosted. [without, with].
func test_req_move_10_boosted_shedding_cell_by_cell() -> void:
	var want := {
		"Cover": [[2, 4], [2, 4], [2, 4], [0, 0], [1, 3], [0, 0], [2, 4]],
		"Sticky": [[2, 4], [0, 0], [1, 3], [2, 4], [0, 0], [1, 3], [2, 4]],
		"Hot and Cold": [[3, 5], [0, 0], [3, 5], [2, 4], [2, 4], [1, 3], [3, 5]],
		"Big Press": [[0, 0], [3, 5], [2, 4], [0, 0], [3, 5], [0, 0], [3, 5]],
	}
	for shed in want:
		for i in range(7):
			assert_eq(FightRules.shed_amount(t, shed, COLS[i], false, false), want[shed][i][0], "%s v %s" % [shed, COLS[i]])
			assert_eq(FightRules.shed_amount(t, shed, COLS[i], true, false), want[shed][i][1], "boosted %s v %s" % [shed, COLS[i]])


## COMBAT_DRAFT.md 4a, second table: the Shielding move boosted (blocks 2 more).
func test_req_move_10_boosted_shielding_cell_by_cell() -> void:
	var rows := ["Push", "Dash", "Stomp", "Cover", "Sticky", "Hot and Cold", "Big Press"]
	# [Rock, Anchor, Fog, Shape-Shift] with the shield boosted.
	var want := {
		"Push": [0, 0, 0, 0], "Dash": [0, 0, 0, 0], "Stomp": [0, 0, 0, 0], "Cover": [0, 0, 0, 0],
		"Sticky": [0, 0, 0, 0], "Hot and Cold": [1, 0, 0, 0], "Big Press": [0, 0, 1, 0],
	}
	var shields := ["Rock", "Anchor", "Fog", "Shape-Shift"]
	for shed in rows:
		for i in range(4):
			assert_eq(FightRules.shed_amount(t, shed, shields[i], false, true), want[shed][i], "%s v boosted %s" % [shed, shields[i]])


## REQ-MOVE-11: both boosted, block first. Table 2 -> 0, table 3 -> 3; every cell.
func test_req_move_11_both_boosted_block_first_every_cell() -> void:
	for shed in ["Cover", "Sticky", "Hot and Cold", "Big Press"]:
		for shield in ["Rock", "Anchor", "Fog", "Shape-Shift"]:
			var n := int(t.table[shed][shield])
			var left := maxi(0, n - 2)
			var want := left + 2 if left > 0 else 0
			assert_eq(FightRules.shed_amount(t, shed, shield, true, true), want, "%s v %s" % [shed, shield])
	assert_eq(FightRules.shed_amount(t, "Cover", "Rock", true, true), 0, "table 2 becomes 0")
	assert_eq(FightRules.shed_amount(t, "Hot and Cold", "Rock", true, true), 3, "table 3 becomes 3")


func test_req_move_09_basic_moves_never_boosted() -> void:
	for m in ["Push", "Dash", "Stomp", "Jelly", "Hop Away", "Heal"]:
		assert_eq(t.karma_of_signature(m), "", m)
		assert_eq(Boosts.guna_name(t, m), "", m)


func test_req_fight_05_shedding_against_shielding_uses_table() -> void:
	var r := FightRules.round_result(t, "Dash", "Hop Away", false, false, 6, 6)
	assert_eq(r["karma_loss"], 2)
	assert_eq(r["karma_energy"], 4)
	assert_eq(r["child_energy"], 6)
	r = FightRules.round_result(t, "Rock", "Stomp", false, false, 6, 6)
	assert_eq(r["child_loss"], 1)


func test_req_fight_06_shedding_against_shedding_both_lose_no_shield() -> void:
	var r := FightRules.round_result(t, "Push", "Stomp", false, false, 6, 6)
	assert_eq(r["child_energy"], 3)
	assert_eq(r["karma_energy"], 4)
	r = FightRules.round_result(t, "Cover", "Big Press", true, true, 6, 6)
	assert_eq(r["karma_loss"], 4)
	assert_eq(r["child_loss"], 5)


func test_req_fight_07_shielding_against_shielding_nothing_heal_heals() -> void:
	var r := FightRules.round_result(t, "Jelly", "Rock", false, true, 5, 5)
	assert_eq([r["child_energy"], r["karma_energy"]], [5, 5])
	r = FightRules.round_result(t, "Heal", "Fog", false, false, 2, 5)
	assert_eq([r["child_energy"], r["karma_energy"]], [5, 5])


func test_req_fight_08_heal_before_loss_and_never_above_6() -> void:
	var r := FightRules.round_result(t, "Heal", "Stomp", false, false, 2, 6)
	assert_eq(r["child_energy"], 2, "2 + 3 = 5, then Stomp sheds 3 (no shield)")
	r = FightRules.round_result(t, "Heal", "Push", false, false, 1, 6)
	assert_eq(r["child_energy"], 2, "heal first saves the cube: 1 + 3 - 2")
	r = FightRules.round_result(t, "Heal", "Jelly", false, false, 5, 6)
	assert_eq(r["child_energy"], 6, "never above 6")
	r = FightRules.round_result(t, "Push", "Heal", false, false, 6, 6)
	assert_eq(r["karma_energy"], 4, "Heal is no shield: 6 + 0 - 2")


func test_req_move_07_heal_gives_no_protection() -> void:
	var r := FightRules.round_result(t, "Heal", "Hot and Cold", false, true, 6, 6)
	assert_eq(r["child_loss"], 5, "boosted Hot and Cold against no shield")


func test_req_fight_09_zero_is_defeat_both_zero_tie() -> void:
	assert_eq(FightRules.outcome(0, 3, 2, 4), "lost")
	assert_eq(FightRules.outcome(3, 0, 2, 4), "won")
	assert_eq(FightRules.outcome(0, 0, 2, 4), "tie")
	assert_eq(FightRules.outcome(3, 3, 2, 4), "")


func test_req_fight_10_more_energy_wins_at_the_end() -> void:
	assert_eq(FightRules.outcome(4, 2, 4, 4), "won")
	assert_eq(FightRules.outcome(2, 4, 4, 4), "lost")
	assert_eq(FightRules.outcome(3, 3, 4, 4), "tie")


func test_req_fight_26_no_move_left_karma_still_plays() -> void:
	var f := FightState.start(t, "Gotra", ["Push"], ["Big Press", "Jelly", "Stomp", "Heal"], [])
	f.play_round_with(t, "Push", "Jelly")
	var r := f.play_round_with(t, "", "Stomp")
	assert_eq(r["child_loss"], 3, "a full unshielded shed")
	assert_eq(f.child_energy, 3)


func test_req_fight_01_four_rounds_each_move_once() -> void:
	var f := FightState.start(t, "Nama", ["Push", "Jelly", "Hop Away", "Heal"], ["Shape-Shift", "Jelly", "Hop Away", "Heal"], [])
	for m in ["Jelly", "Hop Away", "Heal"]:
		f.play_round_with(t, m, m)
	assert_false(f.is_over())
	assert_eq(f.child_left, ["Push"] as Array[String])
	f.play_round_with(t, "Push", "Shape-Shift")
	assert_true(f.is_over())
	assert_eq(f.round_no, 4)
	assert_eq(f.result, "tie", "Push against boosted Shape-Shift sheds 0; 6 against 6")


func test_req_fight_13_signature_boosted_for_the_karma() -> void:
	var f := FightState.start(t, "Jnanavaraniya", ["Jelly", "Push"], ["Cover", "Jelly", "Hop Away", "Heal"], [])
	var r := f.play_round_with(t, "Jelly", "Cover")
	assert_true(r["karma_boosted"])
	assert_eq(r["child_loss"], 4, "Cover against Jelly is 2, boosted 4")


func test_req_karma_07_guna_boosts_childs_copy_of_signature() -> void:
	var boosted := Boosts.boosted_moves(t, ["Mohaniya"])
	assert_eq(boosted, ["Sticky"] as Array[String])
	var f := FightState.start(t, "Nama", ["Sticky", "Jelly"], ["Shape-Shift", "Push", "Hop Away", "Heal"], boosted)
	var r := f.play_round_with(t, "Sticky", "Heal")
	assert_eq(r["karma_loss"], 4)


func test_req_move_12_boosted_name_takes_guna_name() -> void:
	assert_eq(Boosts.shown_name(t, "Cover", ["Jnanavaraniya"]), "Anant Gyan")
	assert_eq(Boosts.shown_name(t, "Cover", []), "Cover")
	assert_eq(Boosts.shown_name(t, "Push", ["Jnanavaraniya"]), "Push")


func test_req_move_13_glow_is_the_gunas_colour() -> void:
	assert_eq(Boosts.glow_colour(t, "Sticky"), "#17171c")
	assert_eq(Boosts.glow_colour(t, "Push"), "")


func test_req_fight_02_each_cube_starts_with_6() -> void:
	var f := FightState.start(t, "Ayu", ["Push"], ["Anchor", "Push", "Jelly", "Heal"], [])
	assert_eq([f.child_energy, f.karma_energy], [6, 6])
