class_name HowToScreen
extends ScreenBase
## How to play (REQ-TEXT-01, part 1.3 as approved).


func _ready() -> void:
	night_backdrop()
	heading(say("howto_title"))
	back_button(func() -> void: finish({"go": "back"}))
	var col := UI.vbox(10)
	col.custom_minimum_size = Vector2(900, 0)
	for part in t.text["howto"]:
		if String(part[0]) != "":
			col.add_child(UI.label(String(part[0]), 24, UI.GOLD))
		col.add_child(UI.label(String(part[1]), 20, UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT, 900))
	var c := UI.centre(col)
	c.offset_top = 60
	add_child(c)
	var b := UI.button(say("back"), func() -> void: finish({"go": "back"}))
	b.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	b.position = Vector2(-40, -70)
	add_child(b)
	b.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
