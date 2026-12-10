extends GutTest
## The code read of 9 December 2026 (owner: "Keep testing"): a damaged field in one
## save file stopped every player loading; a bad meta counter gave new players order
## 0; a box from outside the fight could not keep the highlight.

var t: Tables
var old_root := ""


func before_all() -> void:
	t = Game.tables()
	old_root = SaveStore.root
	SaveStore.root = "user://karma_dungeon_test_round4"
	_wipe()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SaveStore.profiles_dir()))


func after_all() -> void:
	_wipe()
	SaveStore.root = old_root


func _wipe() -> void:
	var base := ProjectSettings.globalize_path(SaveStore.root)
	for sub in [SaveStore.profiles_dir(), SaveStore.root]:
		var d := DirAccess.open(ProjectSettings.globalize_path(sub))
		if d != null:
			for f in d.get_files():
				d.remove(f)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveStore.profiles_dir()))
	DirAccess.remove_absolute(base)


func _good(id: String, order: int) -> Dictionary:
	return {"save_version": 1, "id": id, "name": "P" + id, "colour": "#6fb8ff", "made_order": order,
		"latest": null, "best": {},
		"run": {"mode": "standard", "starting": ["Push", "Jelly"], "held": ["Push", "Jelly"],
			"defeated": [], "kevalgyan": false, "bridges": {}, "room_won": {}, "scored": {"quiz": 25},
			"combat_seconds": 12.5, "last_four": [], "hall_message_shown": true,
			"position": {"x": 0.0, "z": 1.0, "yaw": 3.14}, "fight_mark": {}, "finished": false}}


func _write(id: String, d: Variant) -> void:
	var f := FileAccess.open(SaveStore.profile_path(id), FileAccess.WRITE)
	f.store_string(d if d is String else JSON.stringify(d))
	f.close()


# ---------- the readers ----------

func test_readers_give_the_fallback_for_wrong_kinds() -> void:
	assert_eq(SaveRead.int_of({}, 7), 7)
	assert_eq(SaveRead.int_of([1], 7), 7)
	assert_eq(SaveRead.int_of(null, 7), 7)
	assert_eq(SaveRead.int_of(3.9, 7), 3)
	assert_eq(SaveRead.int_of("12", 7), 12)
	assert_eq(SaveRead.int_of(1.0e30, 7), 7, "a huge number is not trusted")
	assert_eq(SaveRead.num([1], 2.5), 2.5)
	assert_eq(SaveRead.num(4, 2.5), 4.0)
	assert_false(SaveRead.flag("yes"))
	assert_false(SaveRead.flag(1))
	assert_true(SaveRead.flag(true))
	assert_eq(SaveRead.text([1], "x"), "x")
	assert_eq(SaveRead.list(null), [])
	assert_eq(SaveRead.table([1]), {})


# ---------- one bad field never stops the file loading ----------

func _decode(d: Dictionary) -> Dictionary:
	return SaveCodec.decode_profile(t, JSON.stringify(d))


func test_every_bad_value_the_tester_found_still_loads() -> void:
	var cases := {
		"made_order {}": func(d: Dictionary) -> void: d["made_order"] = {},
		"save_version [1]": func(d: Dictionary) -> void: d["save_version"] = [1],
		"run.starting null": func(d: Dictionary) -> void: d["run"]["starting"] = null,
		"run.combat_seconds [1]": func(d: Dictionary) -> void: d["run"]["combat_seconds"] = [1],
		"run.scored.x {}": func(d: Dictionary) -> void: d["run"]["scored"]["x"] = {},
		"run.held a word": func(d: Dictionary) -> void: d["run"]["held"] = "Push",
		"run.defeated a number": func(d: Dictionary) -> void: d["run"]["defeated"] = 5,
		"run.kevalgyan a word": func(d: Dictionary) -> void: d["run"]["kevalgyan"] = "yes",
		"run.bridges odd": func(d: Dictionary) -> void: d["run"]["bridges"] = {"north_link": {"tried": "x", "crossed": []}},
		"run.room_won odd": func(d: Dictionary) -> void: d["run"]["room_won"] = {"x": ["Push"], "2": "Push"},
		"run.position words": func(d: Dictionary) -> void: d["run"]["position"] = {"x": "a", "z": []},
		"run.finished a list": func(d: Dictionary) -> void: d["run"]["finished"] = [true],
		"best.kid.score a word": func(d: Dictionary) -> void: d["best"] = {"kid": {"score": "lots"}},
		"latest.score a list": func(d: Dictionary) -> void: d["latest"] = {"mode": "kid", "score": [5], "seconds": {}},
		"pending_end odd": func(d: Dictionary) -> void: d["pending_end"] = {"score": {}, "scored": {"a": []}, "kevalgyan": 1},
		"colour a number": func(d: Dictionary) -> void: d["colour"] = 12,
		"name a number": func(d: Dictionary) -> void: d["name"] = 42,
	}
	for label in cases:
		var d := _good("c1", 3)
		(cases[label] as Callable).call(d)
		var r := _decode(d)
		assert_true(r["ok"], "loads with " + label)
		if r["ok"]:
			var p: Dictionary = r["profile"]
			assert_true(p["made_order"] is int, label + ": order is a number")
			if p["run"] != null:
				var run := RunState.from_dict(t, p["run"])
				assert_true(run.combat_seconds >= 0.0, label)


func test_bad_position_is_dropped_not_kept() -> void:
	var d := _good("c2", 1)
	d["run"]["position"] = {"x": "a", "z": 2}
	var run := RunState.from_dict(t, d["run"])
	assert_eq(run.position, {})
	d["run"]["position"] = {"x": 1, "z": 2.5}
	run = RunState.from_dict(t, d["run"])
	assert_eq(run.position, {"x": 1.0, "z": 2.5, "yaw": PI})


func test_one_damaged_file_does_not_hide_the_others() -> void:
	_write("good1", _good("good1", 1))
	var odd := _good("odd2", 2)
	odd["made_order"] = {}
	odd["run"]["combat_seconds"] = [1]
	_write("odd2", odd)
	_write("broken3", "{ this is not json")
	var r := SaveStore.load_profiles(t)
	var ids: Array = []
	for p in r["profiles"]:
		ids.append(String(p["id"]))
	assert_true(ids.has("good1"), "the good player loads")
	assert_true(ids.has("odd2"), "a player with odd fields still loads")
	assert_eq(r["bad"], ["broken3"], "only the unreadable file is set aside")
	assert_true(FileAccess.file_exists(SaveStore.profile_path("broken3") + ".bad"))


func test_bad_meta_counter_is_rebuilt_from_the_players() -> void:
	_write("m1", _good("m1", 9))
	var f := FileAccess.open(SaveStore.root.path_join("meta.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"save_version": 1, "counter": [3], "last_player": ["x"]}))
	f.close()
	var n := SaveStore.next_count()
	assert_gt(n, 9, "a new player is ranked after every existing one")
	assert_eq(SaveStore.next_count(), n + 1, "and the counter is saved")
	assert_eq(SaveStore.last_player(), "", "a last player that is not text is ignored")


# ---------- a box from outside the fight keeps the highlight ----------

func test_fight_leaves_the_highlight_to_an_outside_box() -> void:
	Session.current = {}
	Session.run = RunState.begin(t, "standard", StartingMoves.finish(t, "", ""))
	var f := FightView.make("Jnanavaraniya", ["Push", "Jelly", "Heal", "Dash"] as Array[String], Color("#ff8f6b"))
	add_child_autofree(f)
	await wait_seconds(3.4)          # past the opening words; moves can be chosen
	var outside := CanvasLayer.new()
	outside.layer = 10
	add_child_autofree(outside)
	var box := Button.new()
	box.text = "Carry on"
	outside.add_child(box)
	box.grab_focus()
	await wait_frames(5)
	assert_eq(get_viewport().gui_get_focus_owner(), box, "the outside box keeps the highlight")
	assert_true(f.box_elsewhere())
	var before := f.fs.child_left.size()
	var e := InputEventKey.new()
	e.keycode = KEY_1
	e.pressed = true
	f._unhandled_input(e)
	await wait_frames(2)
	assert_eq(f.fs.child_left.size(), before, "the number keys play no move under the box")
	box.queue_free()
	await wait_frames(3)
	assert_false(f.box_elsewhere())
	var held_focus := get_viewport().gui_get_focus_owner()
	assert_true(held_focus is Button and f.child_buttons.values().has(held_focus), "the highlight comes back to a move")


# ---------- odd input: names and the big map ----------

func test_unusable_letters_are_found() -> void:
	assert_true(Names.has_unusable("José"))
	assert_true(Names.has_unusable("राहुल"))
	assert_true(Names.has_unusable("Mira😀"))
	assert_false(Names.has_unusable("Mira 2"))
	assert_eq(Names.filter("José"), "Jos", "the owner's letter rule is kept")
	assert_ne(t.say("name_letters_claude"), "name_letters_claude", "the line exists")


func test_map_closes_once_for_two_keys_in_one_frame() -> void:
	Controls.setup()
	var c := MapCloser.new()
	add_child_autofree(c)
	watch_signals(c)
	var esc := InputEventAction.new()
	esc.action = "back"
	esc.pressed = true
	var enter := InputEventAction.new()
	enter.action = "choose"
	enter.pressed = true
	c._unhandled_input(esc)
	c._unhandled_input(enter)
	assert_signal_emit_count(c, "closed", 1)


# ---------- the old-and-broken-saves tester's cases ----------

func test_more_bad_values_still_load() -> void:
	var cases := {
		"run.held null": func(d: Dictionary) -> void: d["run"]["held"] = null,
		"run.kevalgyan maybe": func(d: Dictionary) -> void: d["run"]["kevalgyan"] = "maybe",
		"run.finished yes": func(d: Dictionary) -> void: d["run"]["finished"] = "yes",
		"bridge tried a word": func(d: Dictionary) -> void: d["run"]["bridges"] = {"north_link": {"tried": "yes", "crossed": false}},
		"combat_seconds {}": func(d: Dictionary) -> void: d["run"]["combat_seconds"] = {},
		"a scored value [1]": func(d: Dictionary) -> void: d["run"]["scored"] = {"quiz": [1]},
	}
	for label in cases:
		var d := _good("c3", 4)
		(cases[label] as Callable).call(d)
		var r := _decode(d)
		assert_true(r["ok"], "loads with " + label)
		if r["ok"] and r["profile"]["run"] != null:
			var run := RunState.from_dict(t, r["profile"]["run"])
			assert_false(run.kevalgyan, label)
			assert_false(run.finished, label)


func test_position_with_words_falls_back_to_the_hall() -> void:
	var d := _good("c4", 1)
	d["run"]["position"] = {"x": "a", "z": null}
	var run := RunState.from_dict(t, d["run"])
	assert_eq(run.position, {}, "no place: Welcome back and Continue use the Central Hall")


func test_ids_are_safe_and_taken_from_the_file_name() -> void:
	assert_eq(SaveStore.safe_id("../../escape"), "escape")
	assert_eq(SaveStore.safe_id("p7_1234"), "p7_1234")
	assert_eq(SaveStore.safe_id("../.."), "player")
	assert_false(SaveStore.profile_path("../../escape").contains(".."), "never a path out of the folder")
	var a := _good("dupA", 11)
	a["id"] = "same"
	var b := _good("dupB", 12)
	b["id"] = "same"
	b["name"] = "Other"
	_write("dupA", a)
	_write("dupB", b)
	var ev := _good("ev", 13)
	ev["id"] = "../../escape"
	ev["name"] = "Esc"
	_write("ev", ev)
	var ids: Array = []
	for p in SaveStore.load_profiles(t)["profiles"]:
		ids.append(String(p["id"]))
	assert_true(ids.has("dupA") and ids.has("dupB"), "both players with the same id inside are listed")
	assert_true(ids.has("ev"), "the id comes from the file's own name")


func test_names_must_be_text_or_digits() -> void:
	assert_eq(SaveCodec.name_of(null), "")
	assert_eq(SaveCodec.name_of(123.0), "123")
	assert_eq(SaveCodec.name_of(7), "7")
	assert_eq(SaveCodec.name_of([1]), "")
	assert_eq(SaveCodec.name_of(" Mira "), "Mira")
	var d := _good("c5", 1)
	d["name"] = null
	assert_false(_decode(d)["ok"], "a player with no name is unreadable, not \"<null>\"")


func test_last_player_number_is_safe() -> void:
	var f := FileAccess.open(SaveStore.root.path_join("meta.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"save_version": 1, "counter": 3, "last_player": 5}))
	f.close()
	assert_eq(SaveStore.last_player(), "5")
	SaveStore.set_last_player("p1_0001")
	assert_eq(SaveStore.last_player(), "p1_0001")
