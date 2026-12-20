extends GutTest
## Owner, 2026-12-18: the controller's buttons should do what they do in Path to
## Moksha; the full screen box did not work from the controller; and a log book of
## every press, where it was pressed, the time and a screenshot.


func after_each() -> void:
	Controls.web = OS.has_feature("web")
	Controls.apply_pads()


func _button(dev: int, index: int) -> InputEventJoypadButton:
	var b := InputEventJoypadButton.new()
	b.device = dev
	b.button_index = index as JoyButton
	b.pressed = true
	return b


## Owner, 2026-12-20, with a photo of the controller: blue A and green B choose, red
## START only goes back, L and R do nothing; the grey D-pad, the yellow C buttons and
## the stick move through options and walk. Exe numbers: blue 0, green 1, red 5,
## C up 6, down 2, left 3, right 4 (data/controls.json "pads").
func test_retro_bit_buttons_on_the_exe() -> void:
	Controls.setup()
	Controls.web = false
	Controls.apply_pads({0: "Retro-bit Controller"})
	assert_eq(String(Controls.pad_kind_of[0]), "retro_bit")
	for i in [0, 1]:
		assert_true(_button(0, i).is_action("choose"), "button %d chooses" % i)
		assert_true(_button(0, i).is_action("ui_accept"), "button %d presses a highlighted button" % i)
		assert_false(_button(0, i).is_action("back"))
	assert_true(_button(0, 5).is_action("back"), "red goes back")
	assert_true(_button(0, 5).is_action("ui_cancel"))
	assert_true(_button(0, 5).is_action("menu"), "red opens the stop box, as Escape does")
	assert_false(_button(0, 5).is_action("choose"), "red no longer chooses")
	for i in [9, 10]:
		assert_false(_button(0, i).is_action("back"), "L and R do nothing")
	var moves := {"move_up": [11, 6], "move_down": [12, 2], "move_left": [13, 3], "move_right": [14, 4]}
	for a in moves:
		for i in moves[a]:
			assert_true(_button(0, i).is_action(a), "button %d: %s" % [i, a])
			assert_true(_button(0, i).is_action("ui" + String(a).substr(4)), "button %d moves through options" % i)
	assert_false(_button(0, 4).is_action("map"), "C right does not open the map")
	assert_false(_button(0, 6).is_action("menu"), "C up does not open the stop box")


## On the web the browser gives this controller raw numbers (recorded on the owner's
## PC, 2026-12-20): blue 2, green 1, red 12, C up 9, down 3, left 0, right 8, and the
## D-pad as one dial on axis 9.
func test_retro_bit_buttons_on_the_web() -> void:
	Controls.setup()
	Controls.web = true
	Controls.apply_pads({0: "Controller (Dinput) (Vendor: 2563 Product: 0575)"})
	assert_eq(String(Controls.pad_kind_of[0]), "retro_bit")
	for i in [2, 1]:
		assert_true(_button(0, i).is_action("choose"), "button %d chooses" % i)
	assert_true(_button(0, 12).is_action("back"), "red goes back")
	assert_false(_button(0, 12).is_action("choose"))
	var moves := {"move_up": 9, "move_down": 3, "move_left": 0, "move_right": 8}
	for a in moves:
		assert_true(_button(0, moves[a]).is_action(a), "C button %d: %s" % [moves[a], a])
	# The dial: down, then down-left, then let go.
	Controls.hat_last.clear()
	var dial := 9
	var seen: Array = []
	for v in [0.142857, 0.428571, 3.285714]:
		var m := InputEventJoypadMotion.new()
		m.device = 0
		m.axis = dial as JoyAxis
		m.axis_value = v
		for e in Controls.hat_events(m):
			seen.append([(e as InputEventJoypadButton).button_index, e.pressed])
			if e.pressed:
				assert_true(e.is_action("ui_" + ["up", "down", "left", "right"][[21, 22, 23, 24].find(int((e as InputEventJoypadButton).button_index))]))
	assert_eq(seen, [[22, true], [23, true], [22, false], [23, false]])
	var neutral := InputEventJoypadMotion.new()
	neutral.axis = dial as JoyAxis
	neutral.axis_value = 3.285714
	assert_false(Controls.is_any_press(neutral), "a dial let go is not a press")
	Controls.web = false
	assert_eq(Controls.hat_events(neutral).size(), 0, "the exe has no dial to turn")


func test_other_controllers_keep_their_buttons() -> void:
	Controls.setup()
	Controls.apply_pads({0: "Retro-bit Controller", 1: "Xbox 360 Controller"})
	assert_eq(String(Controls.pad_kind_of[1]), "")
	assert_true(_button(1, 1).is_action("back"), "B still goes back on other controllers")
	assert_false(_button(1, 1).is_action("choose"))
	assert_true(_button(1, 0).is_action("choose"))
	assert_false(_button(1, 5).is_action("choose"))
	assert_true(_button(0, 1).is_action("choose"), "while the Retro-bit's 1 chooses")


func test_no_controller_named_means_the_usual_buttons_for_all() -> void:
	Controls.setup()
	Controls.apply_pads({3: "Some Gamepad"})
	assert_true(_button(3, 1).is_action("back"))
	Controls.apply_pads({})
	assert_true(_button(5, 0).is_action("choose"), "with nothing plugged in, any controller works")
	assert_true(_button(5, 1).is_action("ui_cancel"))


func test_names_are_found_in_longer_browser_names() -> void:
	Controls.setup()
	assert_eq(Controls.kind_for("Retro-bit Controller (Vendor: 2563 Product: 0575)"), "retro_bit")
	assert_eq(Controls.kind_for("Xbox 360 Controller"), "")


func test_full_screen_box_shows_a_refused_request() -> void:
	var was := bool(Main.settings.get("full_screen", false))
	var page := TitleScreen.new()
	add_child_autofree(page)
	await get_tree().process_frame
	assert_false(page.full_note.visible)
	# Here, as on the web after a controller button, the window does not change.
	page.full_box.button_pressed = true
	await get_tree().create_timer(0.7).timeout
	if not Main.is_full_screen():
		assert_false(page.full_box.button_pressed, "the box goes back when full screen was refused")
		assert_true(page.full_note.visible, "and says what works")
	Main.set_full_screen(was)


func test_log_book_writes_presses_with_place_and_time() -> void:
	var book := PlayLog.new()
	add_child_autofree(book)
	var k := InputEventKey.new()
	k.keycode = KEY_ENTER
	k.pressed = true
	assert_eq(book.describe(k), "key Enter")
	k.pressed = false
	assert_eq(book.describe(k), "", "letting go is not written")
	var b := _button(0, 1)
	assert_string_contains(book.describe(b), "controller button 1")
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_Y
	stick.axis_value = -0.9
	assert_string_contains(book.describe(stick), "stick or trigger 1 pushed -")
	assert_eq(book.describe(stick), "", "a stick held the same way is one press")
	stick.axis_value = 0.0
	assert_eq(book.describe(stick), "")
	assert_true(PlayLog.actions_of(_button(-1, 0)).has("choose"))
	var n1 := book.write({"what": "press", "press": "key Enter", "takes_as": ["choose"], "place": "TitleScreen", "highlight": "Tile \"Play\""})
	var n2 := book.write({"what": "after", "of": n1, "place": "TitleScreen", "highlight": "Tile \"Play\"", "changed": false})
	assert_eq(n2, n1 + 1)
	var html := book.book_html()
	assert_string_contains(html, "key Enter")
	assert_string_contains(html, "choose")
	assert_string_contains(html, "nothing changed", "a press that changed nothing stands out")
	var dir := book.dir
	book.queue_free()
	await get_tree().process_frame
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir + "/" + f)
	DirAccess.remove_absolute(dir)
