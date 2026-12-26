extends GutTest


func before_all() -> void:
	Controls.setup()     # the keys must be there whichever test file runs first


## Random-input test, 9 December: keys pressed while a page changes must never leave
## the keyboard and controller dead with nothing highlighted.


func _page() -> ScreenBase:
	var p := ScreenBase.new()
	var hidden := Button.new()
	hidden.visible = false
	p.add_child(hidden)
	var off := Button.new()
	off.disabled = true
	p.add_child(off)
	var box := VBoxContainer.new()
	var first := Button.new()
	first.name = "First"
	box.add_child(first)
	box.add_child(Button.new())
	p.add_child(box)
	add_child_autofree(p)
	return p


func test_first_focusable_skips_hidden_and_switched_off() -> void:
	var p := _page()
	var c := p.first_focusable()
	assert_not_null(c)
	assert_eq(String(c.name), "First")


func test_finished_page_ignores_input_that_frame() -> void:
	var p := _page()
	p.finish({"go": "back"})
	assert_true(p.muted, "no keys after finish")
	assert_false(p.is_processing_input())
	await get_tree().process_frame
	await get_tree().process_frame
	assert_false(p.muted, "a kept page gets keys back next frame")


func test_arrow_with_nothing_highlighted_gives_the_highlight_back() -> void:
	var p := _page()
	var owner_now := get_viewport().gui_get_focus_owner()
	if owner_now != null:
		owner_now.release_focus()
	var e := InputEventAction.new()
	e.action = "ui_down"
	e.pressed = true
	var keeper: Node = null
	for c in p.get_children():
		if c is ScreenBase.FocusKeeper:
			keeper = c
	assert_not_null(keeper, "every page has a focus keeper")
	keeper.call("_unhandled_input", e)
	var now := get_viewport().gui_get_focus_owner()
	assert_not_null(now, "something is highlighted again")
	if now != null:
		assert_eq(String(now.name), "First")
