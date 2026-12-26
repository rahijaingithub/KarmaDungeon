class_name CubeIcon
extends Control
## The child's cube drawn flat, as the start screens sample draws it
## (prototypes/start_screens/index.html, cube()): a rounded body, two eyes, a smile,
## pink cheeks and a green sprout.

var colour := Color("#6fb8ff")
var calm := false


static func make(c: Color, px: float = 72.0) -> CubeIcon:
	var i := CubeIcon.new()
	i.colour = c
	i.custom_minimum_size = Vector2(px, px)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


func _draw() -> void:
	var s := minf(size.x, size.y) * 0.8
	draw_cube(self, Vector2(size.x * 0.5, size.y * 0.58), s, colour, calm)


## Draws the cube on any canvas item. `c` is the middle of the body and `s` its
## width, as in the sample; `stretch` squashes or stretches it from its foot.
static func draw_cube(ci: CanvasItem, c: Vector2, s: float, col: Color, is_calm: bool = false, stretch: Vector2 = Vector2.ONE, alpha: float = 1.0) -> void:
	var picture := Portrait.of(Color(col, 1.0), "", "calm" if is_calm else "open")
	if picture != null:
		Portrait.draw(ci, picture, c, s, stretch, alpha * col.a)
		return
	var foot := c.y + s * 0.42
	var m := func(px: float, py: float) -> Vector2:
		return Vector2(c.x + px * stretch.x, foot + (py - s * 0.42) * stretch.y)
	var body := Rect2(m.call(-s * 0.5, -s * 0.42), Vector2(s * stretch.x, s * 0.84 * stretch.y))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col, col.a * alpha)
	sb.set_corner_radius_all(int(s * 0.22))
	sb.border_color = Color(0.24, 0.12, 0, 0.45 * alpha)
	var lw := clampf(s / 25.0, 1.0, 4.0)
	sb.set_border_width_all(int(round(lw)))
	sb.set_expand_margin_all(lw * 0.5)
	sb.anti_aliasing = true
	sb.corner_detail = 10
	ci.draw_style_box(sb, body)
	var ink := Color(Color("#3b2507"), alpha)
	for dx in [-0.2, 0.2]:
		if is_calm:
			ci.draw_arc(m.call(dx * s, -0.02 * s), 0.07 * s, PI, TAU, 12, ink, maxf(1.5, s / 34.0), true)
		else:
			ScreenBase.ellipse(ci, m.call(dx * s, -0.04 * s), 0.07 * s * stretch.x, 0.09 * s * stretch.y, 0.0, ink)
	ci.draw_arc(m.call(0.0, 0.12 * s), 0.07 * s, 0.1 * PI, 0.9 * PI, 12, ink, maxf(1.5, s / 40.0), true)
	for dx in [-0.33, 0.33]:
		ScreenBase.ellipse(ci, m.call(dx * s, 0.1 * s), 0.07 * s, 0.045 * s, 0.0, Color(1, 0.37, 0.31, 0.5 * alpha))
	var leaf := Color(Color("#58c15a"), alpha)
	ci.draw_line(m.call(0.0, -s * 0.42), m.call(0.0, -s * 0.56), leaf, maxf(1.5, s / 30.0), true)
	for k in [-1.0, 1.0]:
		ScreenBase.ellipse(ci, m.call(k * 0.1 * s, -s * 0.6), 0.11 * s, 0.045 * s, k * -0.5, leaf)
