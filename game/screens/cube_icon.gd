class_name CubeIcon
extends Control
## The child's cube drawn flat, as the start screens sample drew it
## (prototypes/dungeon_walkthrough/index.html line 1123).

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
	var c := Vector2(size.x * 0.5, size.y * 0.58)
	var body := Rect2(c.x - s / 2, c.y - s * 0.42, s, s * 0.84)
	var sb := StyleBoxFlat.new()
	sb.bg_color = colour
	sb.set_corner_radius_all(int(s * 0.22))
	sb.border_color = Color(0.24, 0.12, 0, 0.45)
	sb.set_border_width_all(3)
	sb.anti_aliasing = true
	draw_style_box(sb, body)
	var ink := Color("#3b2507")
	for dx in [-0.2, 0.2]:
		if calm:
			draw_arc(Vector2(c.x + dx * s, c.y - 0.02 * s), 0.07 * s, PI, TAU, 10, ink, 3.0, true)
		else:
			draw_circle(Vector2(c.x + dx * s, c.y - 0.04 * s), 0.065 * s, ink)
	draw_arc(Vector2(c.x, c.y + 0.12 * s), 0.07 * s, 0.1 * PI, 0.9 * PI, 10, ink, maxf(2.0, s / 40.0), true)
	for dx in [-0.33, 0.33]:
		draw_circle(Vector2(c.x + dx * s, c.y + 0.1 * s), 0.055 * s, Color(1, 0.37, 0.31, 0.5))
	var leaf := Color("#58c15a")
	draw_line(Vector2(c.x, c.y - s * 0.42), Vector2(c.x, c.y - s * 0.56), leaf, maxf(2.0, s / 30.0))
	for k in [-1.0, 1.0]:
		draw_circle(Vector2(c.x + k * 0.1 * s, c.y - s * 0.6), 0.07 * s, leaf)
