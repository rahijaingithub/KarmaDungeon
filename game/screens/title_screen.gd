class_name TitleScreen
extends ScreenBase
## The title page (REQ-START-01, -03, -06, -07; REQ-CRED-01 to -03). As in the
## approved video (the title page of prototypes/dungeon_walkthrough/index.html,
## startHud(), title along the top): the name on a dark sign with a gold frame under
## the Siddhashila mark, the menu on the right, the full screen tick box under it and
## the credits at the bottom right. The dungeon animation behind it is drawn by Main
## (REQ-START-04, -05).


const DARK := Color(0.063, 0.078, 0.141, 0.88)

var full_box: Button
## Under the full screen box when the browser said no (owner, 2026-12-18).
var full_note: Label
## Seconds left before the box is checked against the real window.
var full_wait := 0.0
## The menu button used last, so coming back from How to play or Settings keeps the
## highlight there instead of jumping back to Play.
static var last_go := "play"


func _ready() -> void:
	make_stage()
	var strip := CreditStrip.new()
	strip.set_anchors_preset(Control.PRESET_FULL_RECT)
	strip.lines = [say("credits_ideation"), say("credits_developed")]
	add_child(strip)
	var sign_box := Sign.new()
	sign_box.title = say("game_name")
	sign_box.line = say("title_line")
	place(sign_box, 230, 10, 500, 132)

	var items := [["menu_play", "play"], ["menu_howto", "howto"], ["menu_settings", "settings"], ["menu_quit", "quit"]]
	var first: ScreenBase.Tile = null
	for i in range(items.size()):
		var what := String(items[i][1])
		var b := vbutton(say(String(items[i][0])), func() -> void:
			TitleScreen.last_go = what
			finish({"go": what}), 20.0, 12.0)
		b.painter = paint_menu
		place(b, 724, 152 + i * 54, 204, 44)
		if first == null or what == last_go:
			first = b
	var fb := ScreenBase.Tile.new()
	fb.toggle_mode = true
	fb.caption = say("full_screen")
	fb.button_pressed = Main.is_full_screen()
	fb.painter = paint_tick
	fb.toggled.connect(func(on: bool) -> void:
		Sound.play("ui_confirm")
		Main.set_full_screen(on)
		full_wait = 0.5)
	place(fb, 724, 366, 204, 40)
	full_box = fb
	full_note = UI.label(say("full_screen_web_claude"), int(12 * ScreenBase.K), ScreenBase.C_SOFT, HORIZONTAL_ALIGNMENT_LEFT, 204 * ScreenBase.K)
	full_note.visible = false
	full_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(full_note, 724, 410)
	first.grab_focus()


## The box shows the real window. A browser allows full screen only right after a key
## or a click, so a controller press can be refused; the box then goes back and the
## note says what works. Leaving full screen with Esc unticks it too.
func _process(delta: float) -> void:
	if full_box == null:
		return
	if full_wait > 0.0:
		full_wait -= delta
		if full_wait > 0.0:
			return
		if full_box.button_pressed and not Main.is_full_screen():
			full_note.visible = true
	if full_box.button_pressed != Main.is_full_screen():
		full_box.set_pressed_no_signal(Main.is_full_screen())
		full_box.queue_redraw()
	if Main.is_full_screen():
		full_note.visible = false


## A menu button on the title page: see-through dark, cream with gold when highlighted.
func paint_menu(b: ScreenBase.Tile) -> void:
	var f := b.lit()
	var k := b.press * 3.0 * ScreenBase.K if f else 0.0
	var r := Rect2(Vector2(-k, -k), b.size + Vector2(2 * k, 2 * k))
	ScreenBase.rr(b, r, 12 * ScreenBase.K, ScreenBase.C_PAPER if f else DARK, ScreenBase.C_FOCUS if f else Color("#5a5490"), (4.0 if f else 2.0) * ScreenBase.K)
	ScreenBase.txt(b, b.caption, b.size * 0.5 + Vector2(0, 1), 20 * ScreenBase.K, ScreenBase.C_INK if f else ScreenBase.C_SOFT, HORIZONTAL_ALIGNMENT_CENTER, 700)


## The full screen tick box.
func paint_tick(b: ScreenBase.Tile) -> void:
	var f := b.lit()
	ScreenBase.rr(b, Rect2(Vector2.ZERO, b.size), 12 * ScreenBase.K, Color(0.953, 0.89, 0.753, 0.18) if f else Color(0.063, 0.078, 0.141, 0.6), ScreenBase.C_FOCUS if f else Color(0, 0, 0, 0), 3.0 * ScreenBase.K)
	var k := b.press * 2.0 * ScreenBase.K if f else 0.0
	var bx := 12 * ScreenBase.K
	var by := 10 * ScreenBase.K
	var on := b.button_pressed
	ScreenBase.rr(b, Rect2(bx - k, by - k, 22 * ScreenBase.K + 2 * k, 22 * ScreenBase.K + 2 * k), 5 * ScreenBase.K, ScreenBase.C_FOCUS if on else ScreenBase.C_WELL, ScreenBase.C_FOCUS if f else ScreenBase.C_DIM, 2.0 * ScreenBase.K)
	if on:
		b.draw_polyline(PackedVector2Array([Vector2(bx + 5 * ScreenBase.K, by + 11 * ScreenBase.K), Vector2(bx + 9.5 * ScreenBase.K, by + 16 * ScreenBase.K), Vector2(bx + 17 * ScreenBase.K, by + 6 * ScreenBase.K)]), ScreenBase.C_INK, 3.5 * ScreenBase.K, true)
	ScreenBase.txt(b, b.caption, Vector2(bx + 34 * ScreenBase.K, by + 12 * ScreenBase.K), 18 * ScreenBase.K, ScreenBase.C_FOCUS if f else ScreenBase.C_SOFT, HORIZONTAL_ALIGNMENT_LEFT, 700)


## The title as a sign: a dark plaque with a gold frame, the Siddhashila mark above
## the name, and the line under it.
class Sign extends Control:
	var title := ""
	var line := ""

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fill := NameFill.new()
		fill.set_anchors_preset(Control.PRESET_FULL_RECT)
		fill.title = title
		add_child(fill)

	func _draw() -> void:
		var k := ScreenBase.K
		var r := Rect2(Vector2.ZERO, size)
		for i in range(5):
			var g := (i + 1) * 3.0 * k
			ScreenBase.rr(self, r.grow(g), 16 * k + g, Color(0, 0, 0, 0.12 - i * 0.02))
		# Solid, so the moving dungeon behind does not show through as dark shapes.
		ScreenBase.rr(self, r, 16 * k, Color(0.055, 0.063, 0.125, 1.0))
		ScreenBase.rr(self, r, 16 * k, Color(0, 0, 0, 0), Color("#c99a3c"), 3 * k)
		ScreenBase.rr(self, Rect2(6 * k, 6 * k, size.x - 12 * k, size.y - 12 * k), 11 * k, Color(0, 0, 0, 0), Color(0.914, 0.769, 0.416, 0.45), 1.5 * k)
		var cx := size.x * 0.5
		var my := 20 * k
		var gold := Color("#e9c46a")
		draw_arc(Vector2(cx, my - 6 * k), 9 * k, 0.15 * PI, 0.85 * PI, 16, gold, 3 * k, true)
		for dx in [-8.0, 0.0, 8.0]:
			draw_circle(Vector2(cx + dx * k, my + 10 * k), 2.4 * k, gold)
		# The name's dark edge and soft glow; the gold fill is drawn by NameFill.
		var f := ScreenBase.weight_font(900)
		var px := int(52 * k)
		var w := f.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var base := Vector2(cx - w * 0.5, NameFill.middle() + (f.get_ascent(px) - f.get_descent(px)) * 0.5)
		for g in [26, 18, 12]:
			draw_string_outline(f, base, title, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(g * k), Color(1, 0.84, 0.47, 0.1))
		draw_string_outline(f, base, title, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(7 * k), Color("#2a1606"))
		ScreenBase.txt(self, line, Vector2(cx, size.y - 19 * k), 13 * k, Color("#e8dcc0"), HORIZONTAL_ALIGNMENT_CENTER, 700)


## The name in gold, light at the top and deep at the bottom (the sample's gradient).
class NameFill extends Control:
	var title := ""

	static func middle() -> float:
		return (37.0 + 26.0) * ScreenBase.K

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var px := 52.0 * ScreenBase.K
		var sh := Shader.new()
		sh.code = """shader_type canvas_item;
uniform float y0;
uniform float y1;
varying float ly;
void vertex() { ly = VERTEX.y; }
void fragment() {
	float q = clamp((ly - y0) / (y1 - y0), 0.0, 1.0);
	vec3 a = vec3(1.0, 0.957, 0.769);
	vec3 b = vec3(0.949, 0.78, 0.353);
	vec3 c = vec3(0.788, 0.522, 0.165);
	vec3 g = q < 0.55 ? mix(a, b, q / 0.55) : mix(b, c, (q - 0.55) / 0.45);
	COLOR = vec4(g, texture(TEXTURE, UV).a * COLOR.a);
}"""
		var mat := ShaderMaterial.new()
		mat.shader = sh
		mat.set_shader_parameter("y0", middle() - px * 0.5)
		mat.set_shader_parameter("y1", middle() + px * 0.5)
		material = mat

	func _draw() -> void:
		ScreenBase.txt(self, title, Vector2(size.x * 0.5, middle()), 52 * ScreenBase.K, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 900)


## The credits at the bottom right, on a soft dark strip so they read over the hall.
class CreditStrip extends Control:
	var lines: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()

	func _draw() -> void:
		var k := ScreenBase.K
		var w := size.x
		var h := size.y
		var cw := 452 * k
		var y0 := h - 78 * k
		var y1 := y0 + 46 * k
		var x0 := w - cw
		var xm := x0 + cw * 0.35
		var clear := Color(0.031, 0.039, 0.078, 0.0)
		var mid := Color(0.031, 0.039, 0.078, 0.7)
		var end := Color(0.031, 0.039, 0.078, 0.8)
		draw_polygon(PackedVector2Array([Vector2(x0, y0), Vector2(xm, y0), Vector2(xm, y1), Vector2(x0, y1)]), PackedColorArray([clear, mid, mid, clear]))
		draw_polygon(PackedVector2Array([Vector2(xm, y0), Vector2(w, y0), Vector2(w, y1), Vector2(xm, y1)]), PackedColorArray([mid, end, end, mid]))
		for i in range(lines.size()):
			var at := Vector2(w - 16 * k, h - (64 - 18 * i) * k)
			ScreenBase.txt(self, String(lines[i]), at + Vector2(1, 1.5), 12 * k, Color(0, 0, 0, 0.8), HORIZONTAL_ALIGNMENT_RIGHT, 600)
			ScreenBase.txt(self, String(lines[i]), at, 12 * k, Color("#d4c8a8"), HORIZONTAL_ALIGNMENT_RIGHT, 600)
