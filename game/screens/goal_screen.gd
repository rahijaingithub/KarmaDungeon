class_name GoalScreen
extends ScreenBase
## The game goal, shown before the game starts (REQ-START-20, -21): the approved
## words and four goals, each appearing in turn with its own sound (REQ-SND-10).
## Drawn like "Your goal" in the approved video (start screens sample, 'objective'):
## four numbered panels, each lighting up in turn with a small moving picture:
## the eight karmas, the eight lamps lighting, Moksha (the Gunas merge, the shell
## breaks, the soul is released) and the soul rising to Siddhashila. The approved
## goal words sit under the panels, then the button.

const PW := 218.0

var shown := 0
var timer := 0.0
var go: Button
var panels: Array[Control] = []
var lit_at: Array[float] = []
var tint := Color("#6fb8ff")


func _ready() -> void:
	night_backdrop()
	heading(say("goal_title"))
	back_button(func() -> void: finish({"go": "back"}))
	tint = Color(String(Session.current.get("colour", "#6fb8ff")))
	for i in range(4):
		var pc := Control.new()
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.draw.connect(paint.bind(i, pc))
		pc.modulate.a = 0.25
		place(pc, 0, 0, 960, 540)
		panels.append(pc)
	# Balanced lines, so "Siddhashila." is not left alone on the last line.
	var ww := even_width(say("goal_text"), 15 * K, 600, 860 * K) / K + 4.0
	var words := UI.label(say("goal_text"), int(15 * K), C_LILAC, HORIZONTAL_ALIGNMENT_CENTER, ww * K)
	words.add_theme_font_override("font", weight_font(600))
	words.add_theme_constant_override("line_spacing", int(-3 * K))
	place(words, 480 - ww * 0.5, 396)
	go = vbutton(say("ready"), func() -> void: finish({"go": "next"}))
	place(go, 480 - 120, 444, 240, 50)
	go.grab_focus()


func _process(delta: float) -> void:
	timer += delta
	var goals: Array = t.text["goals"]
	if shown < goals.size() and timer > 0.6 + shown * 0.8:
		lit_at.append(timer)
		Sound.play("goal_step")
		panels[shown].modulate.a = 1.0
		shown += 1
	for pc in panels:
		pc.queue_redraw()


static func hit(p: float, a: float, b: float) -> float:
	return clampf((p - a) / (b - a), 0.0, 1.0)


func paint(i: int, art: Control) -> void:
	var goals: Array = t.text["goals"]
	if i >= goals.size():
		return
	var on := i < shown
	var tl := timer - lit_at[i] if on else 0.0
	var x := (22.0 + i * 232.0) * K
	var y := 88.0 * K
	var w := PW * K
	rr(art, Rect2(x, y, w, 304 * K), 18 * K, C_PANEL, C_EDGE, 2 * K)
	art.draw_circle(Vector2(x + 28 * K, y + 28 * K), 16 * K, C_FOCUS)
	txt(art, str(i + 1), Vector2(x + 28 * K, y + 29 * K), 18 * K, C_INK, HORIZONTAL_ALIGNMENT_CENTER, 800)
	# Each line of the words under a goal wraps inside its card (the letters are
	# wider than the video's, and words are never shrunk). The title moves up to make
	# room when there are three lines.
	var whole := say("goal_sub_%d_video" % (i + 1)).replace("\n", " ")
	var sub := wrap_words(whole, 14 * K, 600, even_width(whole, 14 * K, 600, w - 22 * K))
	var top := 246.0 if sub.size() <= 2 else 236.0
	txt(art, String(goals[i]), Vector2(x + w * 0.5, y + top * K), 19 * K, C_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 800)
	for k in range(sub.size()):
		var sy := (top + 24.0 + k * 18.0) if sub.size() > 1 else 276.0
		txt(art, sub[k], Vector2(x + w * 0.5, y + sy * K), 14 * K, C_SOFT, HORIZONTAL_ALIGNMENT_CENTER, 600)
	match i:
		0:
			for k in range(t.karmas.size()):
				var kc := Color(String(t.karmas[k]["colour"]))
				var c := Vector2(x + (40.0 + (k % 4) * 46.0) * K, y + (100.0 + int(k / 4.0) * 60.0 + sin(timer * 3.0 + k) * 3.0) * K)
				karma_cube(art, c, 34 * K, kc)
		1:
			var n := clampi(int(floor(tl * 2.6)), 0, 8) if on else 0
			var lit_names: Array = []
			for k in range(n):
				lit_names.append(String(t.karmas[k]["name"]))
			lamp_row(art, t, x + w * 0.5, y + 140 * K, 9 * K, 24 * K, lit_names)
		2:
			_moksha(art, x + w * 0.5, y + 140 * K, fmod(tl / 6.5, 1.0) if on else 0.0)
		3:
			_rise(art, x + w * 0.5, y, fmod(tl / 5.5, 1.0) if on else 0.0)


## A released soul: a small white light (as in the gameplay ending).
func _soul(art: Control, c: Vector2, r: float, alpha: float) -> void:
	glow(art, c, r, r * 2.2, Color(1, 0.945, 0.753, 0.9 * alpha))
	art.draw_circle(c, r, Color(1, 0.984, 0.902, alpha))


## Goal 3: the eight Gunas circle the cube and merge into it, the cube shines, its
## shell breaks apart and the soul is released.
func _moksha(art: Control, cx: float, cy: float, tt: float) -> void:
	var merge := hit(tt, 0.12, 0.34)
	var shine := hit(tt, 0.3, 0.46)
	var brk := hit(tt, 0.46, 0.66)
	var m2 := merge * merge
	if merge < 1.0:
		for k in range(8):
			var an := k * PI / 4.0 + timer * (1.4 + 3.0 * m2)
			var rad := 66.0 * K * (1.0 - m2)
			var kc := Color(String(t.karmas[k]["colour"]))
			lamp(art, Vector2(cx + cos(an) * rad, cy + sin(an) * rad * 0.75), 8 * K, Color(kc, 1.0 - 0.6 * m2), true)
	if brk <= 0.0:
		glow(art, Vector2(cx, cy), 24 * K, (10.0 + 40.0 * shine) * K * 0.6, Color(1, 0.953, 0.753))
		CubeIcon.draw_cube(art, Vector2(cx, cy), 58 * K, tint, true, Vector2(1.0 + 0.03 * shine * sin(timer * 40.0), 1.0))
		if shine > 0.0:
			rr(art, Rect2(cx - 29 * K, cy - 24 * K, 58 * K, 49 * K), 13 * K, Color(1, 0.969, 0.863, 0.75 * shine))
	else:
		for k in range(12):
			var an := k * PI / 6.0 + 0.3
			var d := (10.0 + 80.0 * brk) * K
			var p := Vector2(cx + cos(an) * d, cy + sin(an) * d * 0.8 + 30.0 * K * brk * brk)
			art.draw_set_transform(p, an + brk * 5.0)
			art.draw_rect(Rect2(-7 * K, -5 * K, 14 * K, 10 * K), Color(tint, maxf(0.0, 1.0 - brk * 1.1)))
		art.draw_set_transform(Vector2.ZERO)
		_soul(art, Vector2(cx, cy), (9.0 + 2.0 * sin(timer * 3.0)) * K, minf(1.0, brk * 2.0))


## Goal 4: the soul rises out of the Central Hall, north past the three dots, and
## rests at Siddhashila in the crescent; the crescent glows.
func _rise(art: Control, cx: float, y: float, tt: float) -> void:
	var hy := y + 192 * K
	var arm := 30.0 * K
	for k in range(4):
		var r := PI * 0.5 * k
		art.draw_polyline(PackedVector2Array([Vector2(cx, hy), Vector2(cx, hy) + Vector2(0, -arm).rotated(r), Vector2(cx, hy) + Vector2(arm, -arm).rotated(r)]), Color(0.541, 0.498, 0.816, 0.55), 7 * K)
	rr(art, Rect2(cx - 6 * K, hy - 6 * K, 12 * K, 12 * K), 3 * K, Color("#f1e3c4"))
	var go2 := hit(tt, 0.12, 0.72)
	var e := go2 * go2 * (3.0 - 2.0 * go2)
	var rest := hit(tt, 0.72, 0.85)
	var ry := y + 66 * K
	var gold := Color("#e9c46a")
	if rest > 0.0:
		for g in range(4):
			art.draw_arc(Vector2(cx, y + 50 * K), 30 * K, 0.12 * PI, 0.88 * PI, 24, Color(1, 0.914, 0.659, 0.12 * rest), (6.0 + g * 6.0) * K, true)
	art.draw_arc(Vector2(cx, y + 50 * K), 30 * K, 0.12 * PI, 0.88 * PI, 24, gold, 6 * K, true)
	for dx in [-14.0, 0.0, 14.0]:
		art.draw_circle(Vector2(cx + dx * K, y + 116 * K), 4 * K, gold)
	var sy := hy + (ry - hy) * e + sin(PI * e) * -6.0 * K
	var sr := (6.0 + 3.0 * sin(PI * e)) * K
	if e > 0.0 and e < 1.0:
		for k in range(1, 6):
			var q := maxf(0.0, e - k * 0.04)
			_soul(art, Vector2(cx, hy + (ry - hy) * q), 2.2 * K, 0.25 * (1.0 - k / 6.0))
	if tt < 0.12:
		_soul(art, Vector2(cx, hy), maxf(0.01, 6.0 * K * hit(tt, 0.0, 0.12)), hit(tt, 0.0, 0.12))
	else:
		_soul(art, Vector2(cx, sy), sr, 1.0)
	if rest > 0.0:
		for k in range(6):
			var an := k * PI / 3.0 + timer
			star(art, Vector2(cx + cos(an) * 26 * K, ry + sin(an) * 16 * K), 4 * K, Color(1, 0.824, 0.247, 0.8 * rest))


## Esc or B goes back to the starting moves, the child's two moves kept (approved
## controls, 2026-11-22: "Esc or B button to go back"). It used to start the game.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
