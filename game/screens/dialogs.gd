class_name Dialogs
extends RefCounted
## Small boxes over the screen: "Stop for now?", start again, the tie, messages.


## A box with lines of text and two buttons. Returns the box (removed on answer).
static func confirm(parent: Node, text: String, yes_text: String, no_text: String, on_yes: Callable, on_no: Callable, extra: String = "", title: String = "") -> Control:
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.08, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	var p := UI.panel(Color("#f3e3c0"), Color("#6b3d16"), 18)
	var col := UI.vbox(14)
	col.custom_minimum_size = Vector2(560, 0)
	if title != "":
		col.add_child(UI.label(title, 34, Color("#6b3d16"), HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UI.label(text, 24, UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 540))
	if extra != "":
		col.add_child(UI.label(extra, 24, Color("#b3261e"), HORIZONTAL_ALIGNMENT_CENTER, 540))
	var row := UI.hbox(20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var yes := UI.button(yes_text, func() -> void:
		shade.queue_free()
		on_yes.call(), 24)
	var no := UI.button(no_text, func() -> void:
		shade.queue_free()
		on_no.call(), 24)
	yes.custom_minimum_size = Vector2(200, 54)
	no.custom_minimum_size = Vector2(200, 54)
	row.add_child(yes)
	row.add_child(no)
	col.add_child(row)
	p.add_child(col)
	shade.add_child(UI.centre(p))
	parent.add_child(shade)
	no.grab_focus()
	return shade


## A message box with one button.
static func message(parent: Node, lines: Array, button_text: String, on_ok: Callable, title: String = "") -> Control:
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.08, 0.5)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	var p := UI.panel(Color("#f3e3c0"), Color("#6b3d16"), 18)
	var col := UI.vbox(12)
	col.custom_minimum_size = Vector2(560, 0)
	if title != "":
		col.add_child(UI.label(title, 36, Color("#6b3d16"), HORIZONTAL_ALIGNMENT_CENTER))
	for l in lines:
		col.add_child(UI.label(String(l), 24, UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 540))
	var ok := UI.button(button_text, func() -> void:
		shade.queue_free()
		on_ok.call(), 24)
	ok.custom_minimum_size = Vector2(200, 54)
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(ok)
	p.add_child(col)
	shade.add_child(UI.centre(p))
	parent.add_child(shade)
	ok.grab_focus()
	return shade
