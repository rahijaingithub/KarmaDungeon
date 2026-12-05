class_name ScreenBase
extends Control
## A flat screen (REQ-START-24). Tells Main what the child chose through `done`.

signal done(result: Dictionary)

var t: Tables


func _init() -> void:
	t = Game.tables()
	theme = UI.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func say(key: String, values: Dictionary = {}) -> String:
	return t.say(key, values)


func finish(result: Dictionary) -> void:
	done.emit(result)


## A night backdrop with soft stars, the look of the start screens.
func night_backdrop() -> void:
	var bg := UI.backdrop(Color("#1b1f45"))
	add_child(bg)
	var stars := StarField.new()
	stars.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(stars)


func heading(text: String) -> Label:
	var l := UI.label(text, 40, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	l.set_anchors_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = 28
	add_child(l)
	return l


func back_button(on_press: Callable) -> Button:
	var b := UI.button(say("back"), func() -> void:
		Sound.play("ui_back")
		on_press.call(), 20)
	b.position = Vector2(24, 24)
	add_child(b)
	return b
