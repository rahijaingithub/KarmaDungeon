extends GutTest
## Owner, 2026-12-18: the controller's buttons should do what they do in Path to
## Moksha; the full screen box did not work from the controller; and a log book of
## every press, where it was pressed, the time and a screenshot.


func after_each() -> void:
	Controls.apply_pads()


func _button(dev: int, index: int) -> InputEventJoypadButton:
	var b := InputEventJoypadButton.new()
	b.device = dev
	b.button_index = index as JoyButton
	b.pressed = true
	return b


func test_retro_bit_buttons_match_path_to_moksha() -> void:
	Controls.setup()
	Controls.apply_pads({0: "Retro-bit Controller"})
	assert_eq(String(Controls.pad_kind_of[0]), "retro_bit")
	# Path to Moksha on this controller: 0 jumps and chooses, 1 and 5 choose, 9 and 10 go back.
	for i in [0, 1, 5]:
		assert_true(_button(0, i).is_action("choose"), "button %d chooses" % i)
		assert_true(_button(0, i).is_action("ui_accept"), "button %d presses a highlighted button" % i)
		assert_false(_button(0, i).is_action("back"), "button %d does not go back" % i)
	for i in [9, 10]:
		assert_true(_button(0, i).is_action("back"), "button %d goes back" % i)
		assert_true(_button(0, i).is_action("ui_cancel"))
		assert_false(_button(0, i).is_action("choose"))
	# What Path to Moksha has no button for stays as on other controllers.
	assert_true(_button(0, JOY_BUTTON_DPAD_UP).is_action("move_up"))
	assert_true(_button(0, JOY_BUTTON_BACK).is_action("map"))
	assert_true(_button(0, JOY_BUTTON_START).is_action("menu"))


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
