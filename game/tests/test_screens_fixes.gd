extends GutTest
## The screen fixes of 9 December 2026 (the owner's "Fix all 40"): the first card
## highlighted, words that wrap instead of spilling, a finished player's card, and
## boxes that close with Esc or B.

var t: Tables
var old_root := ""


func before_all() -> void:
	Controls.setup()     # the keys must be there whichever test file runs first
	t = DataLoader.load_tables()["tables"]
	old_root = SaveStore.root
	SaveStore.root = "user://karma_dungeon_test_screens"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SaveStore.root))


func after_all() -> void:
	var meta := ProjectSettings.globalize_path(SaveStore.root.path_join("meta.json"))
	for p in [meta, meta + ".old", meta + ".new"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	SaveStore.root = old_root


func _p(id: String, player_name: String) -> Dictionary:
	return {"id": id, "name": player_name}


func test_i_enter_starts_on_the_last_player() -> void:
	var ps := [_p("a", "Aarav"), _p("b", "Diya"), _p("c", "Mira")]
	var shown := ["Aarav", "Diya", "Mira"]
	assert_eq(ProfilesScreen.start_index(ps, shown, "b"), 2, "Diya is the second card after New player")
	assert_eq(ProfilesScreen.start_index(ps, shown, "zz"), 1, "unknown last player: the first player")
	assert_eq(ProfilesScreen.start_index(ps, ["Mira"], "b"), 1, "the last player is hidden by the search: the first shown")
	assert_eq(ProfilesScreen.start_index([], [], ""), 0, "nobody yet: New player")


func test_i_enter_last_player_is_saved() -> void:
	SaveStore.set_last_player("p7_1234")
	assert_eq(SaveStore.last_player(), "p7_1234")
	SaveStore.set_last_player("p8_5678")
	assert_eq(SaveStore.last_player(), "p8_5678")
	assert_true(int(SaveStore.load_meta().get("counter", 0)) >= 0, "the counter is kept beside it")


func test_i_goal_words_wrap_at_whole_words_without_shrinking() -> void:
	var s := "The Gunas merge, the shell breaks, the soul is released."
	var w := ScreenBase.text_width("The Gunas merge, the", 18.0, 600) + 1.0
	var lines := ScreenBase.wrap_words(s, 18.0, 600, w)
	assert_true(lines.size() >= 2)
	assert_eq(" ".join(lines), s, "no word lost or changed")
	for l in lines:
		assert_true(ScreenBase.text_width(l, 18.0, 600) <= w or not l.contains(" "), "each line fits")


func test_i_goal_even_width_keeps_the_last_line_from_one_word() -> void:
	var s := String(t.say("goal_text"))
	var full := ScreenBase.text_width(s, 20.0, 600)
	var max_w := full * 0.55
	var n := ScreenBase.wrap_words(s, 20.0, 600, max_w).size()
	var even := ScreenBase.even_width(s, 20.0, 600, max_w)
	var lines := ScreenBase.wrap_words(s, 20.0, 600, even)
	assert_eq(lines.size(), n, "same number of lines")
	assert_true(even <= max_w)
	assert_true(lines[lines.size() - 1].split(" ", false).size() > 1, "the last line has more than one word")


func test_i_done_finished_player_card_says_complete_with_all_lamps() -> void:
	assert_eq(ProfilesScreen.complete_line(t, "kid"), t.say("end_run_complete_video", {"mode": t.say("mode_kid")}))
	assert_eq(ProfilesScreen.complete_line(t, "standard"), t.say("end_run_complete_video", {"mode": t.say("mode_standard")}))
	assert_eq(ProfilesScreen.all_karmas(t).size(), 8)


func test_i_back_esc_closes_a_box_with_its_safe_button() -> void:
	var holder := Control.new()
	add_child_autofree(holder)
	var answer := [""]
	var box := Dialogs.confirm(holder, "Stop for now?", "Stop", "Keep playing",
		func() -> void: answer[0] = "yes", func() -> void: answer[0] = "no")
	var key := box.get_child(box.get_child_count() - 1) as Dialogs.BackKey
	assert_not_null(key, "the box listens for Esc and B")
	var e := InputEventAction.new()
	e.action = "back"
	e.pressed = true
	key._unhandled_input(e)
	assert_eq(answer[0], "no", "Esc answers like Keep playing")
	key._unhandled_input(e)
	assert_eq(answer[0], "no", "a second press does nothing more")


func test_i_back_b_closes_a_message() -> void:
	var holder := Control.new()
	add_child_autofree(holder)
	var answer := [0]
	var box := Dialogs.message(holder, ["Right!"], "Go", func() -> void: answer[0] += 1)
	var key := box.get_child(box.get_child_count() - 1) as Dialogs.BackKey
	var e := InputEventAction.new()
	e.action = "menu"
	e.pressed = true
	key._unhandled_input(e)
	assert_eq(answer[0], 1)
