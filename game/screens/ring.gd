class_name Ring
extends Control
## A countdown ring drawn in code (REQ-START-18, REQ-FIGHT-18). Counts real seconds.
## Looks like the round timer of the start screens sample: a dark disc, a gold arc
## that turns red in the last 5 seconds, and the seconds left in the middle.
## With `plain` on, it is the hold-to-remove ring: no disc, a light track.

signal finished

var seconds := 20.0
var left := 20.0
var running := false
var colour := Color("#ffd23f")
var plain := false
var time := 0.0


func start(total: float) -> void:
	seconds = total
	left = total
	running = true
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(92, 92)


func stop() -> void:
	running = false


func _process(delta: float) -> void:
	time += delta
	if running:
		var before := ceili(left)
		left -= delta
		# The countdown tick is for the choosing rings only (Sound §3 and §5); the
		# hold-to-remove ring has its own rising tone (sound test, 10 Dec: both played).
		if not plain and ceili(left) != before and left <= 5.0 and left > 0.0:
			Sound.play("ui_countdown")
		if left <= 0.0:
			left = 0.0
			running = false
			finished.emit()
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var frac := left / maxf(0.01, seconds)
	var s := str(int(ceil(left)))
	if plain:
		var r := minf(size.x, size.y) * 0.5 - 6.0
		draw_arc(c, r, 0, TAU, 64, Color(1, 1, 1, 0.25), 10.0, true)
		draw_arc(c, r, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - frac), 64, colour, 10.0, true)
		ScreenBase.txt(self, s, c + Vector2(0, 1), 30.0 * ScreenBase.K, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 800)
		return
	var outer := minf(size.x, size.y) * 0.5 - 1.0
	var r2 := outer * 27.0 / 34.0
	var lw := outer * 7.0 / 34.0
	var low := left <= 5.0
	draw_circle(c, outer, Color("#171b3a"))
	draw_arc(c, outer - 1.0, 0, TAU, 64, Color("#4d477a"), 2.0, true)
	draw_arc(c, r2, 0, TAU, 64, Color("#2a2f55"), lw, true)
	var arc_col := Color("#ff7b6b") if low else colour
	if frac > 0.0:
		draw_arc(c, r2, -PI * 0.5, -PI * 0.5 + TAU * frac, 64, arc_col, lw, true)
	var pulse := 1.0 + 0.08 * maxf(0.0, sin(time * PI * 2.0)) if low and running else 1.0
	ScreenBase.txt(self, s, c + Vector2(0, 1), outer * 24.0 / 34.0 * pulse, Color("#ff7b6b") if low else Color("#fbeccb"), HORIZONTAL_ALIGNMENT_CENTER, 800)
