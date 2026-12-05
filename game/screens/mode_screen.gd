class_name ModeScreen
extends ScreenBase
## Kid mode or standard mode, chosen at the start of every run. The screen does not
## say what differs (REQ-START-14, -15).


func _ready() -> void:
	night_backdrop()
	heading(say("mode_title_claude"))
	back_button(func() -> void: finish({"go": "back"}))
	var row := UI.hbox(40)
	for pair in [["mode_kid", "kid"], ["mode_standard", "standard"]]:
		var m := String(pair[1])
		var b := UI.button(say(String(pair[0])), func() -> void: finish({"go": "mode", "mode": m}), 30)
		b.custom_minimum_size = Vector2(300, 160)
		row.add_child(b)
	add_child(UI.centre(row))
	(row.get_child(0) as Control).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
