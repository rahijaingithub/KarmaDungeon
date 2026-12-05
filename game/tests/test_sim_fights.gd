extends GutTest
## Same fights, both sides (TECHNICAL_DESIGN.md 2.8, guard 3): the simulator's worked
## fights, made by tools/checks/make_sim_fights.py, played through game/rules/.

var t: Tables


func before_all() -> void:
	t = DataLoader.load_tables()["tables"]


func test_simulator_worked_fights_give_the_same_energies() -> void:
	var d = DataLoader.read_json("res://tests/data/sim_fights.json")
	assert_true(d is Dictionary, "sim_fights.json is readable")
	var fights: Array = d["fights"]
	assert_eq(fights.size(), 96)
	for f in fights:
		var karma_moves := []
		for r in f["rounds"]:
			karma_moves.append(r["karma"])
		# The karma's line-up only needs the moves it plays.
		var fs := FightState.start(t, f["karma"], f["child_four"], karma_moves, f["boosted"])
		for r in f["rounds"]:
			var got := fs.play_round_with(t, r["child"], r["karma"])
			assert_eq([got["child_energy"], got["karma_energy"]], [int(r["child_energy"]), int(r["karma_energy"])],
				"%s, %s v %s" % [f["karma"], r["child"], r["karma"]])
