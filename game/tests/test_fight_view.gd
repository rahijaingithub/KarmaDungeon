extends GutTest
## The fight screen's own behaviour, found in the full play of 2026-12-09: the round
## shown, no choosing during the opening words, the highlight A presses, the tie
## box's first button, the pre-fight pop-up's first highlight and the words for a
## child with fewer than four moves.

var t: Tables


func before_all() -> void:
	Controls.setup()     # the keys must be there whichever test file runs first
	t = Game.tables()


func before_each() -> void:
	Session.current = {}           # nothing is saved by these tests
	Session.run = RunState.begin(t, "kid", StartingMoves.finish(t, "", ""))


func _fight(four: Array[String]) -> FightView:
	var f := FightView.make("Jnanavaraniya", four, Color("#ff8f6b"))
	add_child_autofree(f)
	return f


func test_round_shown_never_runs_ahead_or_past_the_last() -> void:
	var f := _fight(["Push", "Jelly", "Heal", "Dash"] as Array[String])
	assert_eq(f.round_shown(), 1, "round 1 during the opening")
	f.round_started = 3
	assert_eq(f.round_shown(), 3)
	f.round_started = 5
	assert_eq(f.round_shown(), 4, "never Round 5 of 4")


func test_no_move_can_be_chosen_during_the_opening_words() -> void:
	var f := _fight(["Push", "Jelly", "Heal", "Dash"] as Array[String])
	assert_true(f.busy, "locked while the opening words show")
	f._choose("Push")
	var k := InputEventKey.new()
	k.keycode = KEY_1
	k.pressed = true
	f._unhandled_input(k)
	assert_eq(f.fs.round_no, 0, "no round was played early")
	await wait_seconds(3.3)
	assert_false(f.busy, "round 1 has started")
	assert_eq(f.round_started, 1)
	f._choose("Push")
	assert_eq(f.fs.round_no, 1, "round 1 played")
	assert_eq(f.round_shown(), 1, "still Round 1 while its result shows")


func test_highlight_always_on_a_move_A_can_pick() -> void:
	var f := _fight(["Push", "Jelly", "Heal", "Dash"] as Array[String])
	await wait_seconds(3.3)
	get_viewport().gui_release_focus()      # as after a mouse click on a used move or on nothing
	f._keep_focus()
	var owner_now := get_viewport().gui_get_focus_owner()
	assert_eq(owner_now, f.child_buttons["Push"], "the first move left gets the highlight")
	f.fs.child_left.erase("Push")
	f.round_started = 0
	f.busy = true
	f._next_round()
	assert_eq((f.child_buttons["Push"] as Button).focus_mode, Control.FOCUS_NONE, "a used move can't take the highlight")
	assert_eq(get_viewport().gui_get_focus_owner(), f.child_buttons["Jelly"])


func test_tie_box_highlights_try_again_first() -> void:
	var holder := Control.new()
	add_child_autofree(holder)
	var box := Dialogs.confirm(holder, t.say("tie_title"), t.say("tie_again"), t.say("tie_leave"), func() -> void: pass, func() -> void: pass)
	var tile := FightView.focus_first_tile(box)
	assert_not_null(tile)
	assert_eq(tile.caption, t.say("tie_again"))
	assert_eq(get_viewport().gui_get_focus_owner(), tile)


func test_fewer_than_four_moves_are_told_in_the_opening() -> void:
	var f := _fight(["Push", "Jelly"] as Array[String])
	assert_eq(f.before_words(), t.say("fight_before_few_claude", {"n": 2}))
	assert_string_contains(f.before_words(), "You take 2")
	var g := _fight(["Push", "Jelly", "Heal", "Dash"] as Array[String])
	assert_eq(g.before_words(), t.say("fight_before"), "the approved line with four moves")


func test_floating_number_shows_the_energy_lost() -> void:
	var f := _fight(["Push", "Jelly", "Heal", "Dash"] as Array[String])
	assert_eq(f.float_number(f.foe, 4).text, "-4")
	assert_eq(f.float_number(f.child, 0).text, "0", "a blocked move shows 0")


func test_prefight_popup_first_fight_highlights_a_move_not_fight() -> void:
	var run := Session.run
	run.held = ["Push", "Jelly", "Heal", "Dash", "Rock"] as Array[String]
	run.last_four = [] as Array[String]
	var p := PrefightPopup.make("Antaraya", run)
	add_child_autofree(p)
	assert_true(p.go.disabled, "four not chosen yet")
	assert_eq(p.first_focus(), p.buttons[p.order[0]])
	assert_eq(get_viewport().gui_get_focus_owner(), p.buttons[p.order[0]])


func test_prefight_popup_with_last_fights_four_highlights_fight() -> void:
	var run := Session.run
	run.held = ["Push", "Jelly", "Heal", "Dash", "Rock"] as Array[String]
	run.last_four = ["Push", "Jelly", "Heal", "Dash"] as Array[String]
	var p := PrefightPopup.make("Antaraya", run)
	add_child_autofree(p)
	assert_false(p.go.disabled)
	assert_eq(p.first_focus(), p.go)


func test_prefight_preview_shows_this_fights_karma_colour() -> void:
	var run := Session.run
	run.held = ["Push", "Jelly", "Heal", "Dash", "Rock"] as Array[String]
	var p := PrefightPopup.make("Mohaniya", run)
	add_child_autofree(p)
	assert_eq(p.preview.karma_colour, Color(String(t.karma_by_name["Mohaniya"]["colour"])))
	assert_eq(Portrait.karma_of(p.preview.karma_colour), "Mohaniya", "so its picture wears its own headgear")
