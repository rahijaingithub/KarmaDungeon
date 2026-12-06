class_name StarField
extends Control
## Soft twinkling dots behind a screen. Drawn in code; no pictures. (The approved
## video's start screens do not show them; kept for any screen that wants them.)

var pts: Array[Vector3] = []
var time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := RandomNumberGenerator.new()
	r.seed = 11
	for i in range(90):
		pts.append(Vector3(r.randf(), r.randf(), r.randf() * TAU))


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	for p in pts:
		var a := 0.35 + 0.35 * sin(time * 1.3 + p.z)
		draw_circle(Vector2(p.x * size.x, p.y * size.y), 1.6 + p.z * 0.25, Color(1, 0.95, 0.8, a))
