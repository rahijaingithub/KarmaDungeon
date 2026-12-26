class_name ScreenBase
extends Control
## A flat screen (REQ-START-24). Tells Main what the child chose through `done`.
## The look follows the start screens sample behind the approved video
## (prototypes/start_screens/index.html: rr, txt, button, cube, lamp, karma, star,
## backdrop; DEC-090). That sample is 960 x 540; the game is 1280 x 720, so every
## sample number is multiplied by K = 4/3.

signal done(result: Dictionary)

const K := 4.0 / 3.0
# The sample's colours.
const C_BTN := Color("#2a2f55")
const C_EDGE := Color("#4d477a")
const C_PAPER := Color("#f3e3c0")
const C_FOCUS := Color("#ffd23f")
const C_GOLD := Color("#ffe9a8")
const C_SOFT := Color("#d7dcf5")
const C_NIGHT := Color("#0d1020")
const C_TOP := Color("#171b3a")
const C_PANEL := Color("#23284c")
const C_WELL := Color("#15182e")
const C_DIM := Color("#8f96c0")
const C_LILAC := Color("#b9a2ff")
const C_INK := Color("#3a2408")
const C_INK2 := Color("#6b3d16")
const C_CREAM := Color("#fbeccb")
const C_DARK := Color("#10131f")
const C_RED := Color("#ff7b6b")


## True while the dungeon rests behind the page (Main.set_screen): the page's own night
## then lets it show through.
static var live_view := false

var t: Tables
## The 1280 x 720 stage, kept in the middle when the window is wider or taller.
var stage: Control
## True from finish() to the next frame: the page takes no keys (see _mute_input).
var muted := false


func _init() -> void:
	t = Game.tables()
	theme = UI.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(FocusKeeper.new())


## Gives the highlight back when nothing has it: an arrow, Enter, Space or a
## controller button then highlights the page's first button, so the keyboard and
## controller never go dead (random-input test, 9 Dec).
class FocusKeeper extends Node:
	const KEYS := ["ui_up", "ui_down", "ui_left", "ui_right", "ui_accept", "ui_focus_next"]

	func _unhandled_input(event: InputEvent) -> void:
		var page := get_parent() as ScreenBase
		if page == null or page.muted or page.is_queued_for_deletion():
			return
		if not page.is_visible_in_tree() or get_viewport().gui_get_focus_owner() != null:
			return
		var wanted := false
		for k in KEYS:
			if event.is_action_pressed(k):
				wanted = true
		if not wanted:
			return
		var c := page.first_focusable()
		if c != null:
			c.grab_focus()
			get_viewport().set_input_as_handled()


func say(key: String, values: Dictionary = {}) -> String:
	return t.say(key, values)


func finish(result: Dictionary) -> void:
	_mute_input()
	done.emit(result)


## A page that has finished stays in the tree until the end of the frame. Keys that
## arrive in that frame must not reach it, or it can take the highlight from the new
## page and leave nothing highlighted (random-input test, 9 Dec, seed 113). Input
## comes back next frame for a page that is kept.
func _mute_input() -> void:
	muted = true
	set_process_input(false)
	set_process_unhandled_input(false)
	set_process_unhandled_key_input(false)
	if is_inside_tree():
		get_tree().process_frame.connect(_unmute_input, CONNECT_ONE_SHOT)


func _unmute_input() -> void:
	if is_inside_tree() and not is_queued_for_deletion():
		muted = false
		set_process_input(true)
		set_process_unhandled_input(true)
		set_process_unhandled_key_input(true)


## The first control on this page that can take the highlight: shown, focusable and
## not switched off. Used when nothing has the highlight.
func first_focusable(from: Node = self) -> Control:
	for c in from.get_children():
		if c is Control:
			var ctl := c as Control
			if not ctl.is_visible_in_tree():
				continue
			var off := ctl is BaseButton and (ctl as BaseButton).disabled
			if ctl.focus_mode != Control.FOCUS_NONE and not off:
				return ctl
		var deeper := first_focusable(c)
		if deeper != null:
			return deeper
	return null


## The sample's backdrop: a dark blue fall of colour (sample backdrop()). Also makes
## the stage.
func night_backdrop() -> void:
	var bg := Backdrop.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	make_stage()


## The centred 1280 x 720 stage that the screen's parts are placed on.
func make_stage() -> Control:
	if stage != null:
		return stage
	stage = Control.new()
	stage.set_anchors_preset(Control.PRESET_CENTER)
	stage.offset_left = -640
	stage.offset_right = 640
	stage.offset_top = -360
	stage.offset_bottom = 360
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	return stage


## Puts a control on the stage at sample coordinates (multiplied by K here).
func place(c: Control, x: float, y: float, w: float = -1.0, h: float = -1.0) -> Control:
	make_stage().add_child(c)
	c.position = Vector2(x, y) * K
	if w > 0.0 and h > 0.0:
		c.size = Vector2(w, h) * K
		c.custom_minimum_size = c.size
	return c


## A line of words across the stage, centred at sample height y. It sits on the
## centred stage, so on a 4:3 or tall window it moves with the cards and never lands
## on them (it was tied to the window's top before).
func line_at(text: String, y: float, px: float, col: Color, weight: int = 600) -> Label:
	var l := UI.label(text, int(px * K), col, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_font_override("font", weight_font(weight))
	make_stage().add_child(l)
	l.anchor_left = 0.0
	l.anchor_right = 1.0
	l.anchor_top = 0.0
	l.anchor_bottom = 0.0
	l.offset_left = 0.0
	l.offset_right = 0.0
	l.offset_top = y * K - px * K * 0.72
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## The sample's heading: 34 px, heaviest weight, light gold, centred at y 52.
func heading(text: String) -> Label:
	return line_at(text, 52.0, 34.0, C_GOLD, 800)


## The line under the heading: 18 px, soft blue-white, centred at y 90.
func subheading(text: String) -> Label:
	return line_at(text, 90.0, 18.0, C_SOFT)


## The control hints at the foot of the start screens (sample hints()).
func hints(y: float = 462.0) -> Label:
	return line_at(say("start_hints_video"), y, 14.0, C_DIM)


## A typing box takes letters as soon as it has the highlight. Since Godot 4.4 a
## LineEdit given the highlight by the keyboard or controller waits for Enter before
## it takes letters; a child would type and see nothing (full play, 9 Dec).
static func type_on_focus(box: LineEdit) -> void:
	box.focus_entered.connect(func() -> void:
		if not box.is_editing():
			box.edit())


## The letter or digit a key press types, or "" (space and other keys give "").
## Used to send letters typed while a card is highlighted into the page's box.
static func typed_letter(event: InputEvent) -> String:
	if not (event is InputEventKey):
		return ""
	var k := event as InputEventKey
	if not k.pressed or k.echo or k.ctrl_pressed or k.alt_pressed or k.meta_pressed or k.unicode <= 32:
		return ""
	var ch := String.chr(k.unicode)
	return ch if Names.allowed_char(ch) else ""


## A small Back button in the top corner, for the mouse (Esc and B also go back).
func back_button(on_press: Callable) -> Button:
	var b := vbutton(say("back"), func() -> void:
		Sound.play("ui_back")
		on_press.call(), 15.0, 10.0, false)
	b.position = Vector2(18, 18)
	b.size = Vector2(96, 40)
	b.custom_minimum_size = b.size
	add_child(b)
	return b


## The sample's button: dark with a thin edge, cream with a gold edge when it has
## the highlight (keyboard, controller or mouse). Sizes in sample pixels.
func vbutton(label: String, on_press: Callable, px: float = 22.0, radius: float = 14.0, confirm_sound: bool = true) -> Tile:
	var b := Tile.new()
	b.caption = label
	b.font_px = px * K
	b.radius = radius * K
	b.painter = func(x: Tile) -> void: Tile.paint_button(x)
	if confirm_sound:
		b.pressed.connect(func() -> void: Sound.play("ui_confirm"))
	b.pressed.connect(on_press)
	return b


# ---------- drawing, shared by the start screens ----------

## The game's font at a weight like the sample's (600, 700, 800, 300).
static func weight_font(weight: int = 600) -> Font:
	return Fonts.weight(weight)


## Words centred on (or starting at, or ending at) a point, like the sample's txt().
static func txt(ci: CanvasItem, s: String, at: Vector2, px: float, col: Color, align: int = HORIZONTAL_ALIGNMENT_CENTER, weight: int = 600) -> void:
	var f := weight_font(weight)
	var fs := int(round(px))
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := at.x
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		x -= w * 0.5
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		x -= w
	var base := at.y + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5
	ci.draw_string(f, Vector2(x, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


static func text_width(s: String, px: float, weight: int = 600) -> float:
	return weight_font(weight).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(px))).x


## Words broken into lines no wider than max_w, at whole words; the letters keep
## their size (words are never shrunk to fit).
static func wrap_words(s: String, px: float, weight: int, max_w: float) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for word in s.split(" ", false):
		var next_line := word if line == "" else line + " " + word
		if line != "" and text_width(next_line, px, weight) > max_w:
			out.append(line)
			line = word
		else:
			line = next_line
	if line != "":
		out.append(line)
	return out


## The narrowest width that keeps the same number of lines as wrapping at max_w, so
## a last line is not left with one word.
static func even_width(s: String, px: float, weight: int, max_w: float) -> float:
	var n := wrap_words(s, px, weight, max_w).size()
	if n <= 1:
		return minf(max_w, text_width(s, px, weight) + 2.0)
	var lo := max_w * 0.4
	var hi := max_w
	for i in range(14):
		var mid := (lo + hi) * 0.5
		if wrap_words(s, px, weight, mid).size() > n:
			lo = mid
		else:
			hi = mid
	return hi


## A rounded box like the sample's rr(): the edge sits half outside, as on a canvas. A
## solid one is a real tablet (Slab); a see-through or tiny one stays plain.
static func rr(ci: CanvasItem, r: Rect2, radius: float, fill: Color, edge: Color = Color(0, 0, 0, 0), lw: float = 0.0) -> void:
	var look := Slab.kind_of(r, fill)
	if look == Slab.Kind.TABLET and fill.is_equal_approx(C_WELL):
		look = Slab.Kind.WELL
	ci.draw_style_box(Slab.make(fill, edge, lw, radius, 0.0, look), r)


## A filled ellipse, turned by rot.
static func ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, rot: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(28):
		var a := TAU * i / 28.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	ci.draw_colored_polygon(pts, col)


## A soft glow that fades out smoothly (the sample's shadowBlur).
static func glow(ci: CanvasItem, c: Vector2, r: float, blur: float, col: Color) -> void:
	var far := r + blur * 1.25
	ci.draw_texture_rect(_radial("glow"), Rect2(c - Vector2(far, far), Vector2(far, far) * 2.0), false, Color(col, minf(1.0, col.a * 0.8)))


static var _radials := {}


## Round pictures worked out once: "glow" fades out from its middle; "ball" is the light
## and shade that make a flat disc look like a glass ball.
static func _radial(which: String) -> Texture2D:
	if _radials.has(which):
		return _radials[which]
	var g := Gradient.new()
	var x := GradientTexture2D.new()
	x.fill = GradientTexture2D.FILL_RADIAL
	x.width = 128
	x.height = 128
	if which == "glow":
		g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.62), Color(1, 1, 1, 0.26), Color(1, 1, 1, 0.07), Color(1, 1, 1, 0)])
		x.fill_from = Vector2(0.5, 0.5)
		x.fill_to = Vector2(1.0, 0.5)
	else:
		g.offsets = PackedFloat32Array([0.0, 0.16, 0.45, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.0), Color(0, 0, 0.08, 0.55)])
		x.fill_from = Vector2(0.36, 0.30)
		x.fill_to = Vector2(0.95, 0.95)
	x.gradient = g
	_radials[which] = x
	return x


## A disc as a small glass ball.
static func ball(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in range(28):
		var d := Vector2.from_angle(TAU * i / 28.0)
		pts.append(c + d * r)
		uvs.append(Vector2(0.5, 0.5) + d * 0.5)
	ci.draw_circle(c, r, col, true, -1.0, true)
	ci.draw_colored_polygon(pts, Color(1, 1, 1, col.a), uvs, _radial("ball"))


## A small Guna lamp in its karma's colour (the sample's lamp()).
static func lamp(ci: CanvasItem, c: Vector2, r: float, col: Color, lit: bool) -> void:
	var dark := col.get_luminance() < 0.25
	if lit:
		glow(ci, c, r, r * 1.6, Color("#e6e9ff") if dark else col)
		ball(ci, c, r, col)
		ci.draw_arc(c, r, 0, TAU, 32, Color("#fff3c0"), 1.5 * K, true)
	else:
		ci.draw_circle(c, r, C_WELL)
		ci.draw_arc(c, r, 0, TAU, 32, Color(Color("#8a8fb0") if dark else col, 0.75), 2.0 * K, true)


## The eight lamps in a row, lit for the karmas defeated (the sample's lampRow()).
static func lamp_row(ci: CanvasItem, tables: Tables, cx: float, y: float, r: float, gap: float, defeated: Array) -> void:
	for i in range(tables.karmas.size()):
		var k: Dictionary = tables.karmas[i]
		lamp(ci, Vector2(cx + (i - 3.5) * gap, y), r, Color(String(k["colour"])), defeated.has(String(k["name"])))


## A plain karma cube with a cross face (the sample's karma()).
static func karma_cube(ci: CanvasItem, c: Vector2, s: float, col: Color, squash: float = 1.0) -> void:
	var sx := 1.0 + (1.0 - squash) * 0.5
	var named := Portrait.karma_of(Color(col, 1.0))
	var picture := Portrait.of(Color(col, 1.0), named if named != "" else "any")
	if picture != null:
		Portrait.draw(ci, picture, c, s, Vector2(sx, squash), col.a)
		return
	var foot := c.y + s * 0.5
	var w := s * sx
	var h := s * squash
	var dark := col.get_luminance() < 0.25
	var ink := Color("#e6e9ff") if dark else Color("#0e1c44")
	rr(ci, Rect2(c.x - w * 0.5, foot - h, w, h), s * 0.18, col, Color(0.9, 0.91, 1, 0.85) if dark else Color(0.04, 0.08, 0.2, 0.55), (2.5 if dark else 3.0) * s / 42.0)
	var m := func(px: float, py: float) -> Vector2: return Vector2(c.x + px * s * sx, foot - h * 0.5 + py * s * squash)
	var lw := maxf(1.5, 3.0 * s / 56.0)
	ci.draw_line(m.call(-0.32, -0.2), m.call(-0.08, -0.1), ink, lw, true)
	ci.draw_line(m.call(0.32, -0.2), m.call(0.08, -0.1), ink, lw, true)
	for dx in [-0.2, 0.2]:
		ci.draw_circle(m.call(dx, 0.02), s * 0.06, ink)
	ci.draw_arc(m.call(0.0, 0.3), s * 0.1, 1.1 * PI, 1.9 * PI, 12, ink, lw, true)


## A five-point star (the sample's star()).
static func star(ci: CanvasItem, c: Vector2, r: float, fill: Color = Color("#ffd23f")) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var a := -PI * 0.5 + i * PI / 5.0
		var q := r * 0.45 if i % 2 == 1 else r
		pts.append(c + Vector2(cos(a), sin(a)) * q)
	ci.draw_colored_polygon(pts, fill)
	pts.append(pts[0])
	ci.draw_polyline(pts, Color("#8a5a00"), 1.5, true)


## A tick mark, drawn (so no font needs the sign).
static func tick(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_polyline(PackedVector2Array([c + Vector2(-0.45, 0.0) * r, c + Vector2(-0.1, 0.35) * r, c + Vector2(0.5, -0.4) * r]), col, maxf(2.0, r * 0.28), true)


## The sample's backdrop.
class Backdrop extends Control:
	## How much of the dungeon behind it is veiled, from the top to the foot of the page:
	## most where the heading and the hints are read.
	const VEIL := [0.70, 0.52, 0.50, 0.62, 0.86]

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _enter_tree() -> void:
		Night.veil(true)

	func _exit_tree() -> void:
		Night.veil(false)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var live := ScreenBase.live_view
		for i in range(VEIL.size() - 1):
			var y0 := h * i / (VEIL.size() - 1)
			var y1 := h * (i + 1) / (VEIL.size() - 1)
			var c0 := Color(ScreenBase.C_TOP.lerp(ScreenBase.C_NIGHT, y0 / h), VEIL[i] if live else 1.0)
			var c1 := Color(ScreenBase.C_TOP.lerp(ScreenBase.C_NIGHT, y1 / h), VEIL[i + 1] if live else 1.0)
			draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(w, y0), Vector2(w, y1), Vector2(0, y1)]), PackedColorArray([c0, c0, c1, c1]))
		# The sample's faint swastika is left out: the panels hid most of it, so only
		# stray grey blocks showed (owner's list, 9 Dec, "i_ghost").

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()


## A highlightable piece of a start screen: a button with no theme look, drawn by a
## painter function like the sample draws its boxes. Keyboard, controller and mouse
## work as on any Button; the mouse moves the highlight when it passes over.
class Tile extends Button:
	var painter: Callable          # func(tile: Tile) -> void
	var caption := ""
	var font_px := 22.0 * ScreenBase.K
	var radius := 14.0 * ScreenBase.K
	var selected := false
	var press := 0.0
	var data: Variant = null

	func _init() -> void:
		focus_mode = Control.FOCUS_ALL
		for s in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		mouse_entered.connect(func() -> void:
			if not disabled:
				grab_focus())
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)
		toggled.connect(func(_on: bool) -> void: queue_redraw())
		pressed.connect(_pop)

	func lit() -> bool:
		return has_focus()

	func _pop() -> void:
		var tw := create_tween()
		tw.tween_method(func(v: float) -> void:
			press = sin(PI * v)
			queue_redraw(), 0.0, 1.0, 0.22)

	func _draw() -> void:
		if painter.is_valid():
			painter.call(self)

	## The sample's button(): grows a little when pressed.
	static func paint_button(b: Tile) -> void:
		var f := b.lit()
		var k := 1.0 + 0.04 * b.press if f else 1.0
		var bs := b.size * k
		var r := Rect2((b.size - bs) * 0.5, bs)
		ScreenBase.rr(b, r, b.radius, ScreenBase.C_PAPER if f else ScreenBase.C_BTN, ScreenBase.C_FOCUS if f else ScreenBase.C_EDGE, (5.0 if f else 2.0) * ScreenBase.K * minf(1.0, b.size.y / (44.0 * ScreenBase.K)))
		ScreenBase.txt(b, b.caption, b.size * 0.5 + Vector2(0, 1), b.font_px, ScreenBase.C_INK if f else ScreenBase.C_SOFT, HORIZONTAL_ALIGNMENT_CENTER, 700)
