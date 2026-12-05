class_name Ring
extends Control
## A countdown ring drawn in code (REQ-START-18, REQ-FIGHT-18). Counts real seconds.

signal finished

var seconds := 20.0
var left := 20.0
var running := false
var colour := Color("#ffe9a8")


func start(total: float) -> void:
	seconds = total
	left = total
	running = true
	custom_minimum_size = Vector2(84, 84)


func stop() -> void:
	running = false


func _process(delta: float) -> void:
	if running:
		var before := ceili(left)
		left -= delta
		if ceili(left) != before and left <= 5.0 and left > 0.0:
			Sound.play("ui_countdown")
		if left <= 0.0:
			left = 0.0
			running = false
			finished.emit()
		queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.42
	draw_arc(c, r, 0, TAU, 48, Color(1, 1, 1, 0.18), 8.0, true)
	var frac := left / maxf(0.01, seconds)
	draw_arc(c, r, -PI * 0.5, -PI * 0.5 + TAU * frac, 48, colour, 8.0, true)
	var f := ThemeDB.fallback_font
	var s := str(int(ceil(left)))
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	draw_string(f, c + Vector2(-w * 0.5, 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, colour)
