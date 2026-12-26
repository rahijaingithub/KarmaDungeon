extends GutTest
## "Stop for now?" in a fight, and the fight problems found in the scenario tests of
## 2026-12-09: a won fight counted as left (a move taken), the round playing on under
## the box, boxes stacked, the box losing its highlight; the pre-fight pop-up with no
## way back; dark karmas' energy dots; the door prompt with no Shedding move.

var t: Tables


func before_all() -> void:
	Controls.setup()
	t = Game.tables()


func before_each() -> void:
	Session.current = {}           # nothing is saved by these tests
	Session.run = RunState.begin(t, "standard", StartingMoves.finish(t, "", ""))


func _fight(four: Array[String]) -> FightView:
	var f := FightView.make("Jnanavaraniya", four, Color("#ff8f6b"))
	add_child_autofree(f)
	return f


## Presses the box's "Keep playing" as the child would.
func _keep_playing(box: Control) -> void:
	for n in box.find_children("*", "", true, false):
		if n is ScreenBase.Tile and (n as ScreenBase.Tile).caption == t.say("stop_no"):
			(n as ScreenBase.Tile).pressed.emit()
			return
	fail_test("no Keep playing button")


func test_stop_is_not_offered_once_the_fight_is_decided() -> void:
	var f := _fight(["Push", "Jelly", "Heal", "Dash"] as Array[String])
	await wait_seconds(3.3)
	f.fs.result = "won"            # a round has decided it; its show is still playing
	var held_before := Session.run.held.size()
	assert_null(f.open_stop(), "no Stop box once the fight is decided")
	assert_false(f.paused)
	assert_eq(Session.run.held.size(), held_before, "no move taken")


func test_stop_box_stops_the_whole_round() -> void:
	var f := _fight(["Push", "Jelly", "Heal", "Dash"] as Array[String])
	await wait_seconds(3.3)
	f._choose("Push")              # round 1 starts playing its moves
	assert_eq(f.fs.round_no, 1)
	var box := f.open_stop()
	assert_not_null(box)
	assert_eq(f.process_mode, Node.PROCESS_MODE_DISABLED, "the round's tweens and waits stop")
	await wait_seconds(8.0)        # far longer than a round's show
	assert_eq(f.round_started, 1, "round 2 did not start under the box")
	assert_false(f.finished)
	assert_true(is_instance_valid(box) and box.is_inside_tree(), "the box is still open")
	assert_null(f.open_stop(), "never a second box")
	_keep_playing(box)
	await wait_seconds(8.0)
	assert_gt(f.round_started, 1, "the round carries on once the box closes")


func test_stop_box_keeps_its_highlight_through_the_opening() -> void:
	var f := _fight(["Push", "Jelly", "Heal", "Dash"] as Array[String])
	await wait_seconds(0.3)        # Esc during the opening words
	var box := f.open_stop()
	assert_not_null(box)
	var focus := get_viewport().gui_get_focus_owner()
	assert_not_null(focus)
	assert_true(box.is_ancestor_of(focus), "the box has the highlight")
	await wait_seconds(4.0)        # the opening would have started round 1 by now
	assert_true(box.is_ancestor_of(get_viewport().gui_get_focus_owner()), "round 1 did not take the highlight")
	assert_true(f.busy, "round 1 has not started")


func test_keep_playing_gives_the_moves_back_the_highlight() -> void:
	var f := _fight(["Push", "Jelly", "Heal", "Dash"] as Array[String])
	await wait_seconds(3.3)
	var box := f.open_stop()
	_keep_playing(box)
	assert_false(f.paused)
	assert_eq(get_viewport().gui_get_focus_owner(), f.child_buttons["Push"])


func test_full_energy_dots_stand_clear_of_empty_ones_for_every_karma() -> void:
	for k in t.karma_by_name:
		var c := FightView.pip_colour(Color(String(t.karma_by_name[k]["colour"])))
		assert_gte(FightView.contrast(c, FightView.DOT_EMPTY), FightView.DOT_CONTRAST, k)
	for hex in ["#ff8f6b", "#5fd6a0", "#6fb8ff", "#b99cff", "#ff8fc4"]:
		assert_gte(FightView.contrast(FightView.pip_colour(Color(hex)), FightView.DOT_EMPTY), FightView.DOT_CONTRAST, hex)


func test_prefight_popup_can_be_left_with_nothing_lost() -> void:
	Session.run.held = ["Push", "Jelly", "Heal", "Dash", "Big Press", "Fog"] as Array[String]
	var p := PrefightPopup.make("Jnanavaraniya", Session.run)
	add_child_autofree(p)
	var got := {}
	p.done.connect(func(r: Dictionary) -> void: got.merge(r))
	var k := InputEventAction.new()
	k.action = "back"
	k.pressed = true
	p._unhandled_input(k)
	assert_eq(String(got.get("go", "")), "back")
	assert_false(p.ring.running, "the 20-second clock stopped")
	assert_eq(Session.run.held.size(), 6, "nothing lost")


func test_door_prompt_says_why_with_no_shedding_move() -> void:
	Controls.setup()
	var lm := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	var w := WorldView.make(t, lm, Color("#ff8f6b"))
	add_child_autofree(w)
	var c := lm.combat_room("Jnanavaraniya")
	w.place(c["carpet"], 0.0)
	Session.run.held = ["Jelly", "Heal"] as Array[String]
	w.refresh_prompt()
	assert_eq(w.prompt, t.say("no_shedding_1") + "\n" + t.say("no_shedding_2"))
	assert_true(w.prompt_action.is_empty(), "Enter starts no fight")
	Session.run.held = ["Push", "Heal"] as Array[String]
	w.refresh_prompt()
	assert_eq(w.prompt, t.say("enter_fight_claude", {"karma": "Jnanavaraniya"}))
	(w.dungeon.karma_cubes["Jnanavaraniya"] as Node3D).visible = false     # defeated
	w.refresh_prompt()
	assert_eq(w.prompt, "", "a defeated karma's prompt goes")
