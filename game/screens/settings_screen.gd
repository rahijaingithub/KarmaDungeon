class_name SettingsScreen
extends ScreenBase
## Settings: one slider for music, one for sounds, and mute (REQ-START-02). Kept for
## the computer, not for each child (REQ-SAVE-09). Full screen is on the title page.


func _ready() -> void:
	night_backdrop()
	heading(say("settings_title"))
	var p := UI.panel()
	var col := UI.vbox(18)
	col.custom_minimum_size = Vector2(520, 0)
	p.add_child(col)
	var s := Main.settings
	for pair in [["settings_music", "music"], ["settings_sounds", "sounds"]]:
		var key := String(pair[1])
		var row := UI.hbox(16)
		var l := UI.label(say(String(pair[0])), 24)
		l.custom_minimum_size = Vector2(140, 0)
		row.add_child(l)
		var sl := HSlider.new()
		sl.min_value = 0
		sl.max_value = 1
		sl.step = 0.05
		sl.value = float(s[key])
		sl.custom_minimum_size = Vector2(320, 32)
		sl.value_changed.connect(func(v: float) -> void: Main.change_setting(key, v))
		row.add_child(sl)
		col.add_child(row)
	var mute := CheckBox.new()
	mute.text = say("settings_mute")
	mute.add_theme_font_size_override("font_size", 24)
	mute.button_pressed = bool(s["mute"])
	mute.toggled.connect(func(on: bool) -> void: Main.change_setting("mute", on))
	col.add_child(mute)
	var b := UI.button(say("back"), func() -> void: finish({"go": "back"}))
	col.add_child(b)
	add_child(UI.centre(p))
	(col.get_child(0).get_child(1) as Control).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
