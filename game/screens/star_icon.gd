class_name StarIcon
extends Control
## A small gold star drawn in code, as on the video's boosted move buttons (sample
## fightOverlay: fill #ffd23f, brown edge).

var radius := 10.0


static func make(size_px: int) -> StarIcon:
	var s := StarIcon.new()
	s.radius = size_px * 0.5
	s.custom_minimum_size = Vector2(size_px, size_px)
	s.size = s.custom_minimum_size
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s


func _draw() -> void:
	var pts := PackedVector2Array()
	var c := Vector2(radius, radius)
	for k in range(10):
		var q := radius * (0.45 if k % 2 == 1 else 1.0)
		var a := -PI / 2.0 + k * PI / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * q)
	draw_colored_polygon(pts, Color("#ffd23f"))
	pts.append(pts[0])
	draw_polyline(pts, Color("#5c3a00"), 1.5, true)
