extends GutTest
## The owner's play notes of 22 December: fight bonuses (issue 3) and the moves left
## in a quiz and puzzle room (issue 4). Owner's answers: "100 in all", "words OK".

var t: Tables


func before_all() -> void:
	t = Game.tables()


func rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 1
	return r


func test_a_knockout_with_full_energy_gives_100_in_all() -> void:
	var run := RunState.begin(t, "kid", ["Push"])
	var full := int(t.fight["starting_energy"])
	var out := run.fight_ended(t, "Nama", "won", ["Push"], rng(), full, 0)
	assert_eq(out["bonus_kind"], "knockout")
	assert_eq(out["bonus"], 100, "100 in all, not 50 + 100")
	assert_eq(run.score(), 200, "100 for the karma and 100 for the knockout")


func test_energy_down_to_0_gives_50() -> void:
	var run := RunState.begin(t, "kid", ["Push"])
	var out := run.fight_ended(t, "Nama", "won", ["Push"], rng(), 2, 0)
	assert_eq(out["bonus_kind"], "drained")
	assert_eq(out["bonus"], 50)
	assert_eq(run.score(), 150)


func test_a_win_on_more_energy_after_the_last_round_gives_no_bonus() -> void:
	var run := RunState.begin(t, "kid", ["Push"])
	var out := run.fight_ended(t, "Nama", "won", ["Push"], rng(), 5, 3)
	assert_eq(out["bonus"], 0)
	assert_eq(run.score(), 100)


func test_the_bonus_is_given_once_per_karma_and_shows_on_the_end_card() -> void:
	var run := RunState.begin(t, "kid", ["Push"])
	run.fight_ended(t, "Nama", "won", ["Push"], rng(), 6, 0)
	var again := run.fight_ended(t, "Nama", "won", ["Push"], rng(), 6, 0)
	assert_eq(again["bonus"], 0, "a karma already defeated gives nothing more")
	var lines := FightWords.bonus_lines(t, {"bonus": 100, "bonus_kind": "knockout"})
	assert_eq(lines, ["Knockout with full energy: +100 bonus points"] as Array[String])
	lines = FightWords.bonus_lines(t, {"bonus": 50, "bonus_kind": "drained"})
	assert_eq(lines, ["Energy down to 0: +50 bonus points"] as Array[String])
	assert_true(FightWords.bonus_lines(t, {"bonus": 0}).is_empty())


func test_the_fight_passes_its_end_energies_and_the_end_page_has_a_bonus_line() -> void:
	var src := FileAccess.get_file_as_string("res://modes/fight_view.gd")
	assert_true(src.contains("Session.fight_end(karma, result, four, fs.child_energy, fs.karma_energy)"))
	var end_src := FileAccess.get_file_as_string("res://screens/end_screen.gd")
	assert_true(end_src.contains("end_bonus_claude"))


func test_answers_left_counts_the_room_s_quiz_moves_not_held() -> void:
	var r1 := t.room(1)
	var moves: Array = []
	for k in r1["quiz"]:
		moves.append(String(r1["quiz"][k]))
	assert_eq(Rewards.quiz_left(t, 1, []), 2, "a room has 2 answers that win moves")
	assert_eq(Rewards.quiz_left(t, 1, [moves[0]]), 1)
	assert_eq(Rewards.quiz_left(t, 1, moves), 0)


func test_ways_left_counts_the_puzzle_ways_whose_move_is_not_held() -> void:
	assert_eq(Rewards.ways_left(t, 2, []), Vector2i(2, 2), "Rolling Sweets has two ways")
	assert_eq(Rewards.ways_left(t, 2, ["Heal"]), Vector2i(1, 2))
	assert_eq(Rewards.ways_left(t, 3, []), Vector2i(1, 1), "Closing Gates has one way")
	assert_eq(Rewards.ways_left(t, 1, ["Push"]), Vector2i(0, 2), "both Covered Lamps ways give Push")


func test_each_quiz_board_shows_its_answers_left() -> void:
	var lm := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	var d := Dungeon.make(t, lm)
	add_child_autofree(d)
	assert_eq(d.board_labels.size(), 4, "a line on each of the four boards")
	d.show_left([])
	assert_eq((d.board_labels[1] as Label3D).text, "Answers left: 2")


func test_the_new_words_are_there() -> void:
	assert_eq(t.say("puzzle_left_claude", {"n": 1, "total": 2}), "Ways left: 1 of 2")
	assert_eq(t.say("howto_left_claude"), "Each quiz room has 2 answers and 1 or 2 puzzle ways that win moves. The room shows how many are left.")
	var src := FileAccess.get_file_as_string("res://screens/howto_screen.gd")
	assert_true(src.contains("howto_left_claude"), "How to play shows the moves-left line")
