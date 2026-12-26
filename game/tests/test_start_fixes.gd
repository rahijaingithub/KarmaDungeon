extends GutTest
## The start-screen fixes from the wide test of 9 December 2026: typing starts at
## once, letters go into the box, lines move with the stage, B erases a letter, a
## long name fits its card, Back works on the Goal and starting-moves pages, and a
## search with no match says so.

var t: Tables


func before_all() -> void:
	Controls.setup()     # the keys must be there whichever test file runs first
	t = DataLoader.load_tables()["tables"]


func _key(ch: String, echo := false) -> InputEventKey:
	var e := InputEventKey.new()
	e.pressed = true
	e.echo = echo
	e.unicode = ch.unicode_at(0)
	return e


func _back() -> InputEventAction:
	var e := InputEventAction.new()
	e.action = "back"
	e.pressed = true
	return e


func test_typed_letter_takes_letters_and_digits_only() -> void:
	assert_eq(ScreenBase.typed_letter(_key("m")), "m")
	assert_eq(ScreenBase.typed_letter(_key("7")), "7")
	assert_eq(ScreenBase.typed_letter(_key(" ")), "", "space still picks a card")
	assert_eq(ScreenBase.typed_letter(_key("!")), "", "not a name letter")
	assert_eq(ScreenBase.typed_letter(_key("m", true)), "", "a held key does not repeat into the box")
	assert_eq(ScreenBase.typed_letter(_back()), "")


func test_lines_sit_on_the_stage_not_the_window_top() -> void:
	var s := ScreenBase.new()
	add_child_autofree(s)
	s.night_backdrop()
	var l := s.line_at("Arrow keys", 462.0, 14.0, Color.WHITE)
	assert_eq(l.get_parent(), s.stage, "the hint line moves with the centred stage")


func test_new_player_b_erases_then_goes_back() -> void:
	var s := NewPlayerScreen.new()
	add_child_autofree(s)
	var went := [""]
	s.done.connect(func(r: Dictionary) -> void: went[0] = String(r["go"]))
	s.name_box.text = "GHI"
	assert_eq(s.b_button(), "erase")
	assert_eq(s.name_box.text, "GH", "B takes off the last letter")
	assert_eq(went[0], "", "the page stays")
	s.name_box.text = ""
	assert_eq(s.b_button(), "back")
	assert_eq(went[0], "back", "with nothing typed B goes back")


func test_new_player_letters_on_a_card_go_into_the_name_box() -> void:
	var s := NewPlayerScreen.new()
	add_child_autofree(s)
	s.colour_buttons[0].grab_focus()
	s._unhandled_input(_key("M"))
	assert_eq(s.name_box.text, "M")
	assert_true(s.name_box.has_focus(), "the box has the highlight")
	assert_true(s.name_box.is_editing(), "and takes the next letters itself")


func test_long_name_takes_two_lines_on_its_card() -> void:
	var px := 25.0 * ScreenBase.K
	var max_w := (ProfilesScreen.CW - 20.0) * ScreenBase.K
	var one := ProfilesScreen.name_lines("MIRA", px, max_w)
	assert_eq(one.size(), 1)
	var two := ProfilesScreen.name_lines("WWWWWWWWWWWW", px, max_w)
	assert_eq(two.size(), 2)
	assert_eq("".join(two), "WWWWWWWWWWWW", "no letter lost")
	for l in two:
		assert_true(ScreenBase.text_width(l, px, 800) <= max_w, "each line fits the card")
	var spaced := ProfilesScreen.name_lines("WWWWW WWWWWW", px, max_w)
	assert_eq(spaced[0], "WWWWW", "a space near the middle is used")


func test_search_with_no_match_says_so() -> void:
	assert_eq(ProfilesScreen.no_match_line(t, "", 0), "", "nothing typed: no words")
	assert_eq(ProfilesScreen.no_match_line(t, "Di", 2), "", "found: no words")
	var s := ProfilesScreen.no_match_line(t, "QQQ", 0)
	assert_ne(s, "")
	assert_true(s.contains("QQQ"), "names what was typed")


func test_goal_back_goes_back_not_into_the_game() -> void:
	var s := GoalScreen.new()
	add_child_autofree(s)
	var went := [""]
	s.done.connect(func(r: Dictionary) -> void: went[0] = String(r["go"]))
	s._unhandled_input(_back())
	assert_eq(went[0], "back")


func test_start_moves_has_a_way_back_and_keeps_picks() -> void:
	var shed := StartingMoves.shedding_options(t)
	var shield := StartingMoves.shielding_options(t)
	var s := StartMovesScreen.new()
	s.kept = [shed[1], shield[2]]
	add_child_autofree(s)
	assert_eq(String(s.picks["shedding"]), shed[1], "the moves picked before are kept")
	assert_eq(String(s.picks["shielding"]), shield[2])
	assert_true((s.buttons[shed[1]] as Button).has_focus(), "the kept Shedding move is highlighted")
	var went := [""]
	s.done.connect(func(r: Dictionary) -> void: went[0] = String(r["go"]))
	s._unhandled_input(_back())
	assert_eq(went[0], "back")


func test_mode_page_highlights_the_mode_chosen_before() -> void:
	var s := ModeScreen.new()
	s.kept_mode = "standard"
	add_child_autofree(s)
	var f := s.get_viewport().gui_get_focus_owner() as ScreenBase.Tile
	assert_not_null(f)
	assert_eq(String(f.data), "standard")
