class_name NewPlayerScreen
extends ScreenBase
## A new player picks a cube colour and gives a name (REQ-START-11, -12, -13, -26).
## Five colours; a colour used by another child is not marked as taken. With a
## controller the name is picked from a letter board on screen.
## Drawn like "Pick your cube" and "What is your name?" in the approved video
## (start screens sample, 'cubepick' and 'name'). The game keeps both on one page:
## the cube cards on top, the name box with the cube beside it, the letter board
## (A to Z, 0 to 9 and space, DEC-101), then Erase and Done.

const KEYS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
const COLS := 13

var colour := ""
var name_box: LineEdit
var err: Label
var colour_buttons: Array[Button] = []
var name_cube: CubeIcon


func _ready() -> void:
	night_backdrop()
	heading(say("pick_colour_claude"))
	subheading(say("cube_sub_video"))
	back_button(func() -> void: finish({"go": "back"}))
	var cols: Array = t.palette["cube_colours"]
	var cw := 92.0
	var step := 104.0
	var x0 := 480.0 - (cols.size() * step - (step - cw)) * 0.5
	for i in range(cols.size()):
		var c: Dictionary = cols[i]
		var hex := String(c["colour"])
		var b := Tile.new()
		b.toggle_mode = true
		b.caption = String(c["name"])
		b.data = Color(hex)
		b.painter = paint_colour
		b.pressed.connect(func() -> void: pick(hex, b))
		place(b, x0 + i * step, 108, cw, 118)
		colour_buttons.append(b)
	name_cube = CubeIcon.make(Color(String(cols[0]["colour"])), 58 * K)
	place(name_cube, 276 - 58, 236, 58, 58)
	name_box = LineEdit.new()
	name_box.max_length = Names.MAX_LETTERS
	name_box.add_theme_font_override("font", weight_font(800))
	name_box.add_theme_font_size_override("font_size", int(30 * K))
	name_box.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_box.text_changed.connect(on_text)
	name_box.text_submitted.connect(func(_s: String) -> void: submit())
	name_box.focus_entered.connect(func() -> void: style_box(true))
	name_box.focus_exited.connect(func() -> void: style_box(false))
	name_box.placeholder_text = say("type_name_claude")
	type_on_focus(name_box)
	place(name_box, 286, 240, 388, 52)
	style_box(false)
	# The letter board: A to Z, 0 to 9 and space (DEC-101).
	var kw := 52.0
	var ks := 58.0
	var bx := 480.0 - (COLS * ks - (ks - kw)) * 0.5
	var row_start: Tile = null
	for i in range(KEYS.length() + 1):
		var ch := KEYS.substr(i, 1) if i < KEYS.length() else " "
		var k := Tile.new()
		k.caption = ch
		k.painter = paint_key
		k.pressed.connect(func() -> void:
			Sound.play("ui_confirm")
			type_letter(ch))
		var w := kw if ch != " " else kw + ks
		place(k, bx + (i % COLS) * ks, 306 + int(i / float(COLS)) * 44, w, 38)
		if i % COLS == 0:
			row_start = k
		# Right from the space key, the last key, goes round to the start of its row; it
		# jumped up to Z (final play, 9 Dec).
		if ch == " " and row_start != null:
			k.focus_neighbor_right = k.get_path_to(row_start)
	var erase := vbutton(say("erase_video"), erase_letter, 18.0)
	place(erase, 230, 448, 130, 46)
	var ok := vbutton(say("done_claude"), submit, 22.0)
	place(ok, 380, 448, 220, 46)
	err = line_at("", 506.0, 16.0, Color("#ffb3b3"), 700)
	line_at(say("name_sub_video"), 526.0, 13.0, C_DIM)
	pick(String(cols[0]["colour"]), colour_buttons[0])
	colour_buttons[0].grab_focus()


## The name box: cream with an edge, gold while typing (sample 'name').
func style_box(on: bool) -> void:
	var sb := UI.box(C_PAPER, C_FOCUS if on else Color("#c99b5a"), int((4.0 if on else 3.0) * K), int(12 * K))
	name_box.add_theme_stylebox_override("normal", sb)
	name_box.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	name_box.add_theme_color_override("font_color", C_INK)
	name_box.add_theme_color_override("caret_color", C_INK)
	name_box.add_theme_color_override("font_placeholder_color", Color(0.54, 0.42, 0.23, 0.7))


## A cube card: cream when highlighted or chosen; the chosen one has a tick.
func paint_colour(b: Tile) -> void:
	var f := b.lit()
	var on := b.button_pressed
	var k := b.press * 4 * K if f else 0.0
	var r := Rect2(-k, -k, b.size.x + 2 * k, b.size.y + 2 * k)
	var edge := C_FOCUS if f else (Color("#c99b5a") if on else C_EDGE)
	rr(b, r, 16 * K, C_PAPER if (f or on) else C_PANEL, edge, (5.0 if f else (3.0 if on else 2.0)) * K)
	CubeIcon.draw_cube(b, Vector2(b.size.x * 0.5, 54 * K), 58 * K, b.data as Color)
	txt(b, b.caption, Vector2(b.size.x * 0.5, 100 * K), 15 * K, C_INK if (f or on) else C_CREAM, HORIZONTAL_ALIGNMENT_CENTER, 800)
	if on:
		var c := Vector2(b.size.x - 14 * K, 14 * K)
		b.draw_circle(c, 10 * K, C_FOCUS)
		tick(b, c, 9 * K, C_DARK)


## A letter key (sample 'name'): gold when highlighted.
func paint_key(b: Tile) -> void:
	var f := b.lit()
	rr(b, Rect2(Vector2.ZERO, b.size), 10 * K, C_FOCUS if f else C_BTN, Color.WHITE if f else C_EDGE, (4.0 if f else 2.0) * K)
	var ink := C_INK if f else C_SOFT
	if b.caption == " ":
		# The space key: a drawn space mark, no word.
		var c := b.size * 0.5
		var w := 22 * K
		b.draw_polyline(PackedVector2Array([c + Vector2(-w, -4 * K), c + Vector2(-w, 5 * K), c + Vector2(w, 5 * K), c + Vector2(w, -4 * K)]), ink, 3 * K, true)
	else:
		txt(b, b.caption, b.size * 0.5 + Vector2(0, 1), 20 * K, ink, HORIZONTAL_ALIGNMENT_CENTER, 700)


func pick(hex: String, b: Button) -> void:
	colour = hex
	for other in colour_buttons:
		other.button_pressed = other == b
		other.queue_redraw()
	name_cube.colour = Color(hex)
	name_cube.queue_redraw()


func on_text(s: String) -> void:
	var clean := Names.filter(s)
	if clean != s:
		var caret := name_box.caret_column
		name_box.text = clean
		name_box.caret_column = mini(caret, clean.length())
	# A letter the name cannot hold (é, Hindi, an emoji) used to vanish with no word;
	# the child now hears which letters a name can use (odd-input test, 9 Dec).
	err.text = say("name_letters_claude") if Names.has_unusable(s) else ""
	Sound.play("ui_type")


func type_letter(ch: String) -> void:
	if name_box.text.length() < Names.MAX_LETTERS:
		name_box.text += ch
		name_box.caret_column = name_box.text.length()
	err.text = ""


func erase_letter() -> void:
	name_box.text = name_box.text.substr(0, maxi(0, name_box.text.length() - 1))
	name_box.caret_column = name_box.text.length()
	err.text = ""


## The controller's B erases the last letter, as on a console's letter board; with
## nothing typed it goes back. Before, B threw the typed name away (full play, 9 Dec).
## Returns what B did: "erase" or "back".
func b_button() -> String:
	if name_box.text != "":
		erase_letter()
		Sound.play("ui_back")
		return "erase"
	finish({"go": "back"})
	return "back"


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		b_button()


func submit() -> void:
	var problem := Session.make_player(name_box.text, colour)
	if problem != "":
		err.text = say(problem)
		Sound.play("ui_error")
		return
	finish({"go": "made"})


func _unhandled_input(event: InputEvent) -> void:
	# A letter typed while a cube card or key is highlighted goes into the name box
	# (the page says "Type on the keyboard"); the box then keeps the typing.
	var ch := typed_letter(event)
	if ch != "" and not name_box.is_editing():
		get_viewport().set_input_as_handled()
		name_box.grab_focus()
		if not name_box.is_editing():
			name_box.edit()
		type_letter(ch)
		return
	if event.is_action_pressed("back") and not name_box.has_focus():
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
