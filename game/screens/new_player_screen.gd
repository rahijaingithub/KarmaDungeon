class_name NewPlayerScreen
extends ScreenBase
## A new player picks a cube colour and gives a name (REQ-START-11, -12, -13, -26).
## Five colours; a colour used by another child is not marked as taken. With a
## controller the name is picked from a letter board on screen.

var colour := ""
var name_box: LineEdit
var err: Label
var colour_buttons: Array[Button] = []


func _ready() -> void:
	night_backdrop()
	heading(say("pick_colour_claude"))
	back_button(func() -> void: finish({"go": "back"}))
	var col := UI.vbox(16)
	col.custom_minimum_size = Vector2(900, 0)
	var colours := UI.hbox(16)
	colours.alignment = BoxContainer.ALIGNMENT_CENTER
	for c in t.palette["cube_colours"]:
		var hex := String(c["colour"])
		var b := Button.new()
		b.custom_minimum_size = Vector2(120, 120)
		b.toggle_mode = true
		b.tooltip_text = String(c["name"])
		var icon := CubeIcon.make(Color(hex), 100)
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.add_child(icon)
		b.pressed.connect(func() -> void: pick(hex, b))
		colours.add_child(b)
		colour_buttons.append(b)
	col.add_child(colours)
	col.add_child(UI.label(say("type_name_claude"), 24, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	name_box = LineEdit.new()
	name_box.max_length = Names.MAX_LETTERS
	name_box.custom_minimum_size = Vector2(420, 56)
	name_box.add_theme_font_size_override("font_size", 30)
	name_box.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	name_box.text_changed.connect(on_text)
	name_box.text_submitted.connect(func(_s: String) -> void: submit())
	col.add_child(name_box)
	# The letter board: A to Z, 0 to 9 and space (DEC-101).
	var board := GridContainer.new()
	board.columns = 13
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var keys := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	for i in range(keys.length()):
		var ch := keys.substr(i, 1)
		var k := UI.button(ch, func() -> void: type_letter(ch), 18)
		k.custom_minimum_size = Vector2(52, 44)
		board.add_child(k)
	var sp := UI.button("Space", func() -> void: type_letter(" "), 16)
	board.add_child(sp)
	var del := UI.button("Delete", func() -> void: name_box.text = name_box.text.substr(0, maxi(0, name_box.text.length() - 1)), 16)
	board.add_child(del)
	col.add_child(board)
	err = UI.label("", 22, Color("#ffb3b3"), HORIZONTAL_ALIGNMENT_CENTER)
	col.add_child(err)
	var ok := UI.button(say("done_claude"), submit, 26)
	ok.custom_minimum_size = Vector2(220, 56)
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(ok)
	var c := UI.centre(col)
	c.offset_top = 60
	add_child(c)
	pick(String(t.palette["cube_colours"][0]["colour"]), colour_buttons[0])
	colour_buttons[0].grab_focus()


func pick(hex: String, b: Button) -> void:
	colour = hex
	for other in colour_buttons:
		other.button_pressed = other == b


func on_text(s: String) -> void:
	var clean := Names.filter(s)
	if clean != s:
		var caret := name_box.caret_column
		name_box.text = clean
		name_box.caret_column = mini(caret, clean.length())
	err.text = ""
	Sound.play("ui_type")


func type_letter(ch: String) -> void:
	if name_box.text.length() < Names.MAX_LETTERS:
		name_box.text += ch
	err.text = ""


func submit() -> void:
	var problem := Session.make_player(name_box.text, colour)
	if problem != "":
		err.text = say(problem)
		Sound.play("ui_error")
		return
	finish({"go": "made"})


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back") and not name_box.has_focus():
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
