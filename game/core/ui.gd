class_name UI
extends RefCounted
## Small helpers that build the flat screens in code (TECHNICAL_DESIGN.md 3.2:
## "Godot's own controls with a theme made in code"). No picture files.

const INK := Color("#2b2140")
const CREAM := Color("#fff6e4")
const PAPER := Color("#f3e3c0")
const BROWN := Color("#6b3d16")
const NIGHT := Color("#171b3a")
const NIGHT_PANEL := Color(0.09, 0.106, 0.227, 0.92)
const GOLD := Color("#ffe9a8")
const LILAC := Color("#b9a2ff")
const SHED := Color("#e0565b")
const SHIELD := Color("#3fae6a")
const FOCUS := Color("#ffd86b")

static var _theme: Theme


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font_size = 22
	# The samples behind the approved video write most words in Segoe UI at weight
	# 600 (DEC-090); Selawik is its free look-alike (core/fonts.gd).
	t.default_font = Fonts.weight(600)
	t.set_color("font_color", "Label", CREAM)
	t.set_color("font_color", "Button", INK)
	t.set_color("font_hover_color", "Button", INK)
	t.set_color("font_pressed_color", "Button", INK)
	t.set_color("font_focus_color", "Button", INK)
	t.set_color("font_disabled_color", "Button", Color(0.3, 0.27, 0.35))
	t.set_stylebox("normal", "Button", box(Color("#fff1cf"), Color("#c99b5a"), 3, 14))
	t.set_stylebox("hover", "Button", box(Color("#ffe6a8"), Color("#c99b5a"), 3, 14))
	t.set_stylebox("pressed", "Button", box(Color("#ffd27a"), BROWN, 3, 14))
	t.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), FOCUS, 4, 16))
	t.set_stylebox("disabled", "Button", box(Color("#d9cfbd"), Color("#a89c86"), 3, 14))
	t.set_stylebox("normal", "LineEdit", box(Color("#fffaf0"), Color("#c99b5a"), 3, 12))
	t.set_stylebox("focus", "LineEdit", box(Color(0, 0, 0, 0), FOCUS, 4, 12))
	t.set_color("font_color", "LineEdit", INK)
	t.set_color("caret_color", "LineEdit", INK)
	t.set_color("font_placeholder_color", "LineEdit", Color(0.45, 0.4, 0.5))
	t.set_stylebox("panel", "PanelContainer", box(NIGHT_PANEL, Color("#5a5490"), 2, 18))
	t.set_color("font_color", "CheckBox", CREAM)
	t.set_color("font_hover_color", "CheckBox", GOLD)
	t.set_color("font_focus_color", "CheckBox", GOLD)
	t.set_color("font_pressed_color", "CheckBox", CREAM)
	t.set_color("font_hover_pressed_color", "CheckBox", GOLD)
	t.set_stylebox("normal", "CheckBox", StyleBoxEmpty.new())
	t.set_stylebox("focus", "CheckBox", box(Color(0, 0, 0, 0), FOCUS, 2, 8))
	t.set_color("font_color", "RichTextLabel", CREAM)
	t.set_color("default_color", "RichTextLabel", CREAM)
	_theme = t
	return t


## A box for a control: solid ones are tablets, dark see-through ones are smoked glass
## (Slab), an outline alone stays a plain line.
static func box(fill: Color, border: Color, width: int, radius: int, pad: int = 10) -> StyleBox:
	var kind := Slab.Kind.PLAIN
	if fill.a >= 0.97:
		kind = Slab.Kind.TABLET
	elif fill.a > 0.35:
		kind = Slab.Kind.GLASS
	var s := Slab.make(fill, border, float(width), float(radius), float(pad), kind)
	s.content_margin_left = pad + 4
	s.content_margin_right = pad + 4
	return s


## A label. wrap_width > 0 wraps the words inside that width.
static func label(text: String, size: int = 22, colour: Color = CREAM, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, wrap_width: float = 0.0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.horizontal_alignment = align
	if wrap_width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(wrap_width, 0)
	return l


static func button(text: String, on_press: Callable, size: int = 22) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.pressed.connect(func() -> void: Sound.play("ui_confirm"))
	b.pressed.connect(on_press)
	b.focus_mode = Control.FOCUS_ALL
	return b


## A move button: red for Shedding, green for Shielding (REQ-FIGHT-22).
static func move_button(text: String, shedding: bool, on_press: Callable, size: int = 20) -> Button:
	var b := button(text, on_press, size)
	var c := SHED if shedding else SHIELD
	b.add_theme_stylebox_override("normal", box(c, c.darkened(0.35), 3, 14))
	b.add_theme_stylebox_override("hover", box(c.lightened(0.15), c.darkened(0.35), 3, 14))
	b.add_theme_stylebox_override("pressed", box(c.darkened(0.15), Color.WHITE, 3, 14))
	b.add_theme_stylebox_override("disabled", box(c.darkened(0.55), c.darkened(0.6), 3, 14))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.45))
	return b


static func panel(fill: Color = NIGHT_PANEL, border: Color = Color("#5a5490"), radius: int = 18) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(fill, border, 2, radius, 16))
	return p


static func vbox(gap: int = 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v


static func hbox(gap: int = 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	return h


## A full-screen background colour rectangle.
static func backdrop(colour: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = colour
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func centre(child: Control) -> CenterContainer:
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(child)
	return c
