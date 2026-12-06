extends GutTest
## The data files (TECHNICAL_DESIGN.md 7.3, "Data files").

var t: Tables
var errors: Array[String] = []


func before_all() -> void:
	var r := DataLoader.load_tables()
	t = r["tables"]
	errors = r["errors"]


func test_every_data_file_loads_and_passes_its_checks() -> void:
	assert_eq(errors, [] as Array[String], "data file problems: %s" % [errors])


func test_req_move_01_02_fourteen_moves_seven_each_group() -> void:
	assert_eq(t.moves.size(), 14)
	var shed := 0
	for m in t.move_order:
		if t.is_shedding(m):
			shed += 1
	assert_eq(shed, 7)
	assert_eq(t.basic_moves("shedding"), ["Push", "Dash", "Stomp"] as Array[String])
	assert_eq(t.basic_moves("shielding"), ["Jelly", "Hop Away", "Heal"] as Array[String])


func test_req_move_02_energy_each_shedding_move_sheds() -> void:
	var want := {"Push": 2, "Dash": 2, "Stomp": 3, "Cover": 2, "Sticky": 2, "Hot and Cold": 3, "Big Press": 3}
	for m in want:
		assert_eq(int(t.moves[m]["sheds"]), want[m], m)


func test_req_move_07_heal_restores_3() -> void:
	assert_eq(t.heals("Heal"), 3)


## REQ-MOVE-08 written out a second time, all 49 numbers, cell by cell (2.8, guard 2).
func test_req_move_08_energy_table_cell_by_cell() -> void:
	var cols := ["Jelly", "Hop Away", "Rock", "Anchor", "Fog", "Shape-Shift", "No shield"]
	var rows := {
		"Push": [1, 0, 0, 0, 1, 2, 2],
		"Dash": [1, 2, 0, 1, 0, 2, 2],
		"Stomp": [0, 3, 1, 2, 0, 0, 3],
		"Cover": [2, 2, 2, 0, 1, 0, 2],
		"Sticky": [2, 0, 1, 2, 0, 1, 2],
		"Hot and Cold": [3, 0, 3, 2, 2, 1, 3],
		"Big Press": [0, 3, 2, 0, 3, 0, 3],
	}
	var count := 0
	for r in rows:
		for i in range(7):
			assert_eq(int(t.table[r][cols[i]]), int(rows[r][i]), "%s against %s" % [r, cols[i]])
			count += 1
	assert_eq(count, 49)


func test_req_karma_02_colours() -> void:
	var want := {"Mohaniya": "#17171c", "Jnanavaraniya": "#1f3f9a", "Darshanavaraniya": "#6d717e",
		"Antaraya": "#4b2a7a", "Vedaniya": "#e0a526", "Ayu": "#9c4a24", "Nama": "#2fbf4f", "Gotra": "#c27a3a"}
	for k in want:
		assert_eq(t.karma_by_name[k]["colour"], want[k], k)


func test_req_karma_05_gunas_and_req_fight_12_signatures() -> void:
	var want := {
		"Jnanavaraniya": ["Cover", "Fog", "Anant Gyan"], "Darshanavaraniya": ["Fog", "Cover", "Anant Darshan"],
		"Mohaniya": ["Sticky", "Hot and Cold", "Samyaktva"], "Antaraya": ["Rock", "Anchor", "Anant Virya"],
		"Vedaniya": ["Hot and Cold", "Sticky", "Avyabadhatva"], "Ayu": ["Anchor", "Rock", "Avagahanatva"],
		"Nama": ["Shape-Shift", "Big Press", "Sukshmatva"], "Gotra": ["Big Press", "Shape-Shift", "Agurulaghutva"],
	}
	for k in want:
		var row: Dictionary = t.karma_by_name[k]
		assert_eq([row["signature"], row["borrowed"], row["guna"]], want[k], k)


func test_req_dun_04_arms_hold_their_karmas() -> void:
	assert_eq(t.karmas_of_arm("north"), ["Jnanavaraniya", "Darshanavaraniya"] as Array[String])
	assert_eq(t.karmas_of_arm("east"), ["Mohaniya", "Vedaniya"] as Array[String])
	assert_eq(t.karmas_of_arm("south"), ["Antaraya", "Ayu"] as Array[String])
	assert_eq(t.karmas_of_arm("west"), ["Nama", "Gotra"] as Array[String])


func test_req_move_04_every_move_given_by_exactly_one_room() -> void:
	var count := {}
	for r in t.rooms:
		for m in t.room_moves(int(r["number"])):
			count[m] = int(count.get(m, 0)) + 1
	for m in t.move_order:
		assert_eq(int(count.get(m, 0)), 1, m)


func test_req_move_04_room_table() -> void:
	assert_eq(t.room_moves(1), ["Anchor", "Big Press", "Push"] as Array[String])
	assert_eq(t.room_moves(2), ["Fog", "Rock", "Hop Away", "Heal"] as Array[String])
	assert_eq(t.room_moves(3), ["Hot and Cold", "Cover", "Stomp"] as Array[String])
	assert_eq(t.room_moves(4), ["Shape-Shift", "Sticky", "Jelly", "Dash"] as Array[String])


func test_req_dun_05_06_room_names_by_corner() -> void:
	assert_eq(t.room(1)["name"], "North-East Quiz Room")
	assert_eq(t.room(2)["name"], "South-East Quiz Room")
	assert_eq(t.room(3)["name"], "South-West Quiz Room")
	assert_eq(t.room(4)["name"], "North-West Quiz Room")


func test_req_start_12_five_cube_colours_no_amber() -> void:
	var names := []
	for c in t.palette["cube_colours"]:
		names.append(c["name"])
	assert_eq(names, ["Coral", "Mint", "Sky", "Lilac", "Rose"])


func test_req_text_03_shedding_lines_say_up_to() -> void:
	for m in t.move_order:
		if t.is_shedding(m):
			assert_string_contains(String(t.moves[m]["line"]), "Sheds up to %d energy." % int(t.moves[m]["sheds"]))
	assert_string_contains(String(t.moves["Heal"]["line"]), "Restores 3 energy.")


func test_req_text_02_kevalgyan_meaning() -> void:
	assert_eq(t.say("keval_meaning"), "Absolute Knowledge")


func test_req_start_20_goal_words() -> void:
	assert_eq(t.say("goal_text"), "Defeat the eight karmas that hold your soul. Each one you defeat frees a Guna. Free all eight to attain Moksha, then rise to Siddhashila.")


func test_req_cred_02_03_credit_lines() -> void:
	assert_eq(t.say("credits_developed"), "Developed by Rahi Jain and Shweta Ajmera, Digamber Paathshala, JSOT")
	assert_eq(t.say("credits_ideation"), "Ideation by Melody Zhong, Anthony Zhong and Rahi Jain")


func test_req_cred_04_no_mention_of_bheel_se_mahavir() -> void:
	for f in DataLoader.FILES:
		var text := FileAccess.get_file_as_string("res://data/%s.json" % f).to_lower()
		assert_false(text.contains("bheel"), f)


func test_check_finds_a_broken_table() -> void:
	var r := DataLoader.load_tables()
	var broken: Tables = r["tables"]
	broken.moves.erase("Fog")
	broken.move_order.erase("Fog")
	assert_gt(broken.check().size(), 0)


## Walking with the controller: the left stick and the D-pad, as in Path to Moksha
## (REQ-CTRL-02; owner, 2026-12-06: "Yes, add D-pad").
func test_req_ctrl_02_dpad_and_stick_walk() -> void:
	Controls.setup()
	var dpad := {"move_up": JOY_BUTTON_DPAD_UP, "move_down": JOY_BUTTON_DPAD_DOWN, "move_left": JOY_BUTTON_DPAD_LEFT, "move_right": JOY_BUTTON_DPAD_RIGHT}
	for action: String in dpad:
		var has_button := false
		var has_stick := false
		for ev in InputMap.action_get_events(action):
			if ev is InputEventJoypadButton and (ev as InputEventJoypadButton).button_index == dpad[action]:
				has_button = true
			if ev is InputEventJoypadMotion and (ev as InputEventJoypadMotion).axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
				has_stick = true
		assert_true(has_button, action + " has its D-pad button")
		assert_true(has_stick, action + " has the left stick")
