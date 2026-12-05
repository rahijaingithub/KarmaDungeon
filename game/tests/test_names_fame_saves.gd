extends GutTest
## Names, Hall of Fame, results and saving (TECHNICAL_DESIGN.md 7.3).

var t: Tables


func before_all() -> void:
	t = DataLoader.load_tables()["tables"]


func test_req_start_26_twelve_letters_and_allowed_characters() -> void:
	assert_eq(Names.filter("Aarav_Jain!!"), "AaravJain")
	assert_eq(Names.filter("ABCDEFGHIJKLMNOP"), "ABCDEFGHIJKL")
	assert_eq(Names.filter("Mira 2"), "Mira 2")
	assert_eq(Names.check("", []), "name_empty")
	assert_eq(Names.check("   ", []), "name_empty")
	assert_eq(Names.check("Mira", []), "")


func test_req_start_26_same_name_ignores_capitals_and_end_spaces() -> void:
	assert_eq(Names.check("mira ", ["Mira"]), "name_taken")
	assert_eq(Names.check("MIRA", ["Mira"]), "name_taken")
	assert_eq(Names.check("Mira2", ["Mira"]), "")


func test_req_start_09_search_contains_ignoring_capitals() -> void:
	assert_eq(Names.search(["Aarav", "Diya", "Mira", "Kiaan"], "IA"), ["Kiaan"] as Array[String])
	assert_eq(Names.search(["Aarav", "Diya"], "a"), ["Aarav", "Diya"] as Array[String])
	assert_eq(Names.search(["Aarav", "Diya"], ""), ["Aarav", "Diya"] as Array[String])


func entry(key: String, kid_score: int, kid_order: int) -> Dictionary:
	return {"key": key, "name": key, "colour": "#ffffff", "best": {"kid": {"score": kid_score, "score_order": kid_order}}}


func test_req_end_05_08_top_ten_highest_first_earlier_stays_higher() -> void:
	var entries := []
	for i in range(14):
		entries.append(entry("p%d" % i, 1000 + (i % 5) * 10, i))
	var rows := HallOfFame.build(entries, "kid")
	assert_eq(rows.size(), 10)
	assert_eq(rows[0]["score"], 1040)
	assert_eq(rows[0]["key"], "p4", "p4 set 1040 before p9")
	assert_eq(rows[1]["key"], "p9")
	assert_eq(rows[0]["place"], 1)
	for i in range(9):
		assert_true(rows[i]["score"] >= rows[i + 1]["score"])


func test_req_end_06_each_child_once_per_mode() -> void:
	var entries := [entry("a", 900, 1), {"key": "b", "name": "b", "colour": "", "best": {"standard": {"score": 1200, "score_order": 2}}}]
	var kid := HallOfFame.build(entries, "kid")
	var std := HallOfFame.build(entries, "standard")
	assert_eq(kid.size(), 1)
	assert_eq(std.size(), 1)
	assert_true(HallOfFame.has_place(entries, "b"))
	assert_false(HallOfFame.has_place(entries, "c"))


func test_req_score_11_best_kept_apart_for_each_mode() -> void:
	var p := {}
	var r := Results.finish_run(p, "kid", 1500, 300, 1)
	assert_true(r["new_best_score"])
	r = Results.finish_run(p, "kid", 1400, 250, 2)
	assert_false(r["new_best_score"])
	assert_true(r["new_best_time"])
	assert_eq(p["best"]["kid"]["score"], 1500)
	assert_eq(p["best"]["kid"]["seconds"], 250)
	assert_eq(p["latest"]["score"], 1400)
	Results.finish_run(p, "standard", 900, 400, 3)
	assert_eq(p["best"]["kid"]["score"], 1500)
	assert_eq(p["best"]["standard"]["score"], 900)


func profile_with_run(run: RunState) -> Dictionary:
	return {"save_version": 1, "id": "p1", "name": "Mira", "colour": "#6fb8ff", "made_order": 3,
		"latest": null, "best": {}, "run": run.to_dict()}


func round_trip(p: Dictionary) -> Dictionary:
	var r := SaveCodec.decode_profile(t, SaveCodec.encode_profile(p))
	assert_true(r["ok"], str(r))
	return r["profile"]


func test_req_save_02_fresh_run_round_trip() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	var back := round_trip(profile_with_run(run))
	assert_eq(back["run"], run.to_dict())
	assert_eq(back["name"], "Mira")


func test_req_save_02_mid_run_round_trip() -> void:
	var run := RunState.begin(t, "standard", ["Dash", "Heal"])
	var r := RandomNumberGenerator.new()
	run.solve_puzzle(t, 2, "lanes")
	run.fight_ended(t, "Antaraya", "won", ["Dash", "Heal", "Hop Away"], r)
	run.bridge_done(t, "north_c1", true)
	run.bridge_done(t, "north_c2", false)
	run.add_combat_time(37.5)
	run.position = {"x": 3.5, "z": -12.0, "yaw": 1.2}
	run.fight_started("Ayu")
	var back := round_trip(profile_with_run(run))
	var again := RunState.from_dict(t, back["run"])
	assert_eq(again.to_dict(), run.to_dict())
	assert_eq(again.score(), run.score())


func test_req_save_02_finished_run_round_trip() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	var r := RandomNumberGenerator.new()
	for k in t.karma_by_name:
		run.fight_ended(t, k, "won", ["Push"], r)
	run.finish(t)
	var back := round_trip(profile_with_run(run))
	assert_eq(RunState.from_dict(t, back["run"]).to_dict(), run.to_dict())


func test_save_cut_off_empty_and_nonsense_files_do_not_crash() -> void:
	var text := SaveCodec.encode_profile(profile_with_run(RunState.begin(t, "kid", ["Push", "Jelly"])))
	for bad in [text.substr(0, int(text.length() / 2.0)), "", "nonsense {{{", "[1, 2, 3]", "{\"name\": 5}"]:
		var r := SaveCodec.decode_profile(t, bad)
		assert_false(r["ok"], bad.substr(0, 20))
		assert_eq(r["error"], "unreadable")


func test_save_old_version_brought_up() -> void:
	var old := '{"id": "p9", "name": "Diya", "colour": "#ff8f6b", "run": {"mode": "kid", "held": ["Push", "Jelly"]}}'
	var r := SaveCodec.decode_profile(t, old)
	assert_true(r["ok"])
	assert_eq(r["profile"]["save_version"], SaveCodec.VERSION)
	assert_eq(r["profile"]["run"]["held"], ["Push", "Jelly"])


func test_save_newer_version_left_alone() -> void:
	var r := SaveCodec.decode_profile(t, '{"save_version": 99, "id": "p1", "name": "Mira"}')
	assert_false(r["ok"])
	assert_eq(r["error"], "newer")


func test_save_unknown_moves_and_karmas_are_dropped() -> void:
	var r := SaveCodec.decode_profile(t, '{"save_version": 1, "id": "p1", "name": "Mira", "run": {"held": ["Push", "Laser"], "defeated": ["Nobody", "Ayu"], "kevalgyan": true}}')
	assert_true(r["ok"])
	assert_eq(r["profile"]["run"]["held"], ["Push"])
	assert_eq(r["profile"]["run"]["defeated"], ["Ayu"])
	assert_false(r["profile"]["run"]["kevalgyan"], "Kevalgyan only by the rule")


func test_save_thirty_profiles() -> void:
	var names := []
	for i in range(30):
		var run := RunState.begin(t, "kid" if i % 2 == 0 else "standard", ["Push", "Jelly"])
		var p := {"save_version": 1, "id": "p%d" % i, "name": "Child %d" % i, "colour": "#6fb8ff", "made_order": i,
			"latest": null, "best": {}, "run": run.to_dict()}
		var back := round_trip(p)
		names.append(back["name"])
	assert_eq(names.size(), 30)
	assert_eq(Names.check("child 7", names), "name_taken")


func test_kept_places_round_trip() -> void:
	var kept := [{"key": "p1", "name": "Mira", "colour": "#6fb8ff", "best": {"kid": {"score": 1200, "score_order": 4, "seconds": 300, "seconds_order": 4}}}]
	var back := SaveCodec.decode_kept(SaveCodec.encode_kept(kept))
	assert_eq(back, kept)
	assert_eq(SaveCodec.decode_kept("junk"), [])
