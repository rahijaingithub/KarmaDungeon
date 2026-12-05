class_name ReadyScreen
extends ScreenBase
## "Ready" before play; a child with a saved run gets "Continue" (REQ-START-22), and
## may start again from zero (REQ-START-23; REQ-SAVE-05, -06).

var confirm: Control


func _ready() -> void:
	night_backdrop()
	var p: Dictionary = Session.current
	heading(String(p.get("name", "")))
	var col := UI.vbox(18)
	var first: Button = null
	var icon := CubeIcon.make(Color(String(p.get("colour", "#6fb8ff"))), 140)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(icon)
	if Session.has_run():
		var r := Session.run
		col.add_child(UI.label("%s. %d of 8 karmas, score %d" % [say("mode_kid" if r.mode == "kid" else "mode_standard"), r.defeated.size(), r.score()], 22, UI.CREAM, HORIZONTAL_ALIGNMENT_CENTER))
		var c := UI.button(say("continue"), func() -> void: finish({"go": "continue"}), 28)
		c.custom_minimum_size = Vector2(280, 60)
		col.add_child(c)
		col.add_child(UI.button(say("restart_claude"), ask_restart, 22))
		first = c
	else:
		var r := UI.button(say("ready"), func() -> void: finish({"go": "new_run"}), 28)
		r.custom_minimum_size = Vector2(280, 60)
		col.add_child(r)
		first = r
	back_button(func() -> void: finish({"go": "back"}))
	add_child(UI.centre(col))
	first.grab_focus()


func ask_restart() -> void:
	confirm = Dialogs.confirm(self, say("restart_ask"), say("restart_yes"), say("restart_no"),
		func() -> void:
			Session.drop_run()
			finish({"go": "new_run"}),
		func() -> void: pass)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back") and confirm == null:
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
