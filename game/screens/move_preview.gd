class_name MovePreview
extends Control
## A short preview of a move (REQ-START-16, REQ-MOVE-05), drawn flat in a dark box
## as in the approved video (start screens sample, movePreview()): "Preview: name"
## on top, the child's cube and a karma cube on a floor line acting the move out
## (a 2.8 second loop), and two lines under it. The full 3D look of each move is in
## the fight. Sizes follow the sample's 244 x 200 box, scaled to this control.

const LOOP := 2.8

var move := ""
var time := 0.0
var t: Tables


func _ready() -> void:
	t = Game.tables()
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_move(m: String) -> void:
	move = m
	time = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


static func hit(p: float, a: float, b: float) -> float:
	return clampf((p - a) / (b - a), 0.0, 1.0)


## The first and second sentence of a move's line, without the full stops.
static func sentences(line: String) -> PackedStringArray:
	var out := PackedStringArray()
	for s in line.split(". ", false):
		out.append(s.trim_suffix("."))
	return out


func _draw() -> void:
	var u := size.x / 244.0
	var w := 244.0
	var h := size.y / u
	ScreenBase.rr(self, Rect2(Vector2.ZERO, size), 14 * u, Color("#171b3a"), Color("#4d477a"), 2 * u)
	if move == "" or not t.is_move(move):
		return
	ScreenBase.txt(self, t.say("preview_video", {"move": move}), Vector2(w * 0.5, 22) * u, 17 * u, Color("#ffe9a8"), HORIZONTAL_ALIGNMENT_CENTER, 800)
	var col := Color(String(Session.current.get("colour", "#6fb8ff")))
	var fy := h - 62.0
	var cx := 58.0
	var kx := w - 56.0
	var sz := 42.0
	var p := fmod(time, LOOP) / LOOP
	var gap := kx - cx - sz - 2.0
	draw_line(Vector2(14, fy + 2) * u, Vector2(w - 14, fy + 2) * u, Color("#4d477a"), 3 * u)
	var ux := cx
	var uy := fy - sz * 0.42
	var kxx := kx
	var ksy := 1.0
	var calm := false
	var custom := false
	var tint := col
	var lunge := sin(PI * hit(p, 0.12, 0.7)) * gap
	match move:
		"Push":
			ux += sin(PI * hit(p, 0.12, 0.8)) * gap
			kxx += sin(PI * hit(p, 0.42, 0.85)) * 14.0
		"Dash":
			var f := hit(p, 0.3, 0.4)
			var b := hit(p, 0.5, 0.9)
			ux += (f - b) * gap
			kxx += sin(PI * hit(p, 0.4, 0.8)) * 14.0
			if f > 0.0 and f < 1.0:
				for k in range(3):
					draw_line(Vector2(ux - 30, uy - 10 + k * 10) * u, Vector2(ux - 58, uy - 10 + k * 10) * u, Color(1, 0.914, 0.659, 0.8), 3 * u)
		"Stomp":
			var tt := hit(p, 0.12, 0.55)
			var b := hit(p, 0.72, 0.98)
			ux += (tt - b) * (kx - cx)
			uy += -sin(PI * tt) * 62.0 - (tt - b) * (sz * 0.72)
			ksy = 1.0 - 0.38 * sin(PI * hit(p, 0.53, 0.8))
			if tt >= 1.0 and b <= 0.0:
				uy += (1.0 - ksy) * sz * 0.7
		"Jelly":
			custom = true
			_jelly_scene(u, p, ux, uy, kx, fy, sz, col)
		"Hop Away":
			kxx -= lunge
			var tt := hit(p, 0.2, 0.78)
			uy -= sin(PI * tt) * 60.0
			ux -= sin(PI * tt) * 22.0
		"Heal":
			calm = true
			for k in range(3):
				var q := fmod(p * 2.0 + k / 3.0, 1.0)
				var c := Vector2(ux - 22 + k * 22, uy - 22 - q * 40) * u
				var g := Color(Color("#5fd6a0"), 1.0 - q)
				draw_rect(Rect2(c - Vector2(2, 7) * u, Vector2(4, 14) * u), g)
				draw_rect(Rect2(c - Vector2(7, 2) * u, Vector2(14, 4) * u), g)
			var n := 2 + mini(3, int(floor(p * 4.5)))
			for k in range(6):
				ScreenBase.rr(self, Rect2(Vector2(w * 0.5 - 63 + k * 21, 40) * u, Vector2(17, 9) * u), 3 * u, Color("#5fd6a0") if k < n else Color("#2a2f55"))
		_:
			# A move won later: a small sign of it on the cube (the fight shows it in full).
			match move:
				"Rock":
					tint = Color("#9b9dab")
					calm = true
				"Anchor":
					tint = Color("#8a4b2a")
				"Fog":
					tint.a = 0.35 + 0.3 * cos(p * TAU)
				"Sticky":
					ux += sin(PI * hit(p, 0.12, 0.6)) * gap
				"Big Press":
					ux += sin(PI * hit(p, 0.12, 0.8)) * gap * 0.6
				"Hot and Cold":
					tint = Color("#ff7a4a") if p < 0.5 else Color("#9fdcff")
				"Cover":
					ux += sin(PI * hit(p, 0.12, 0.8)) * gap
				"Shape-Shift":
					calm = p > 0.5
	if not custom:
		ScreenBase.karma_cube(self, Vector2(kxx, fy - sz * 0.5) * u, sz * u, Color("#3f6fd8"), ksy)
		CubeIcon.draw_cube(self, Vector2(ux, uy) * u, sz * u, tint, calm)
	var parts := sentences(String(t.moves[move]["line"]))
	var first := parts[0] if parts.size() > 0 else ""
	var l1 := first
	var l2 := t.say("shielding")
	if t.is_shedding(move):
		l1 = t.say("preview_takes_video", {"n": int(t.moves[move].get("sheds", 0))})
		l2 = first
	_fit(l1, Vector2(w * 0.5, h - 36) * u, 12 * u, Color("#d7dcf5"), 600, (w - 12) * u)
	_fit(l2, Vector2(w * 0.5, h - 18) * u, 12 * u, Color("#8f96c0"), 600, (w - 12) * u)


## Words centred at a point, made a little smaller if they would not fit.
func _fit(s: String, at: Vector2, px: float, col: Color, weight: int, max_w: float) -> void:
	var tw := ScreenBase.text_width(s, px, weight)
	var fs := px * minf(1.0, max_w / maxf(1.0, tw))
	ScreenBase.txt(self, s, at, fs, col, HORIZONTAL_ALIGNMENT_CENTER, weight)


## Jelly: the cube turns soft, the karma bumps in and dents it, the cube wobbles and
## settles, the karma bounces off (sample movePreview(), idx 3).
func _jelly_scene(u: float, p: float, ux: float, uy: float, kx: float, fy: float, sz: float, col: Color) -> void:
	var a := hit(p, 0.22, 0.45)
	var c := hit(p, 0.45, 0.53)
	var r := hit(p, 0.53, 0.82)
	var j := hit(p, 0.03, 0.18) - hit(p, 0.9, 0.99)
	var touch := ux + sz + 2.0
	var hop := 0.0
	var kxx := kx
	if p < 0.45:
		kxx = kx - a * a * (kx - touch)
	elif p < 0.53:
		kxx = touch - sin(PI * c) * 0.3 * sz
	else:
		var e := 1.0 - (1.0 - r) * (1.0 - r)
		kxx = touch + e * (kx - touch)
		hop = -sin(PI * r) * 30.0
	var tt := maxf(0.0, (p - 0.45) * LOOP)
	var on := 1.0 if p > 0.45 else 0.0
	var t2 := maxf(0.0, tt - 0.08 * LOOP)
	var dent := sin(PI * c) * 0.38 if p < 0.53 else -0.14 * exp(-3.5 * t2) * sin(15.0 * t2)
	var shear := on * -0.34 * exp(-1.7 * tt) * sin(10.0 * tt) + j * 0.04 * sin(time * 4.3)
	var sq := on * 0.22 * exp(-2.3 * tt) * sin(14.0 * tt) + j * 0.05 * sin(time * 5.5)
	_jelly(u, ux, uy, sz, col, j, dent, shear, sq, on * 0.07 * exp(-2.0 * tt) + j * 0.015)
	if p > 0.45 and p < 0.6:
		var q := hit(p, 0.45, 0.6)
		for k in [-1, 0, 1]:
			draw_arc(Vector2(touch + sz * 0.05, fy - sz * 0.45 + k * 4) * u, (10 + q * 26) * u, -0.5 + k * 0.6, -0.1 + k * 0.6, 10, Color(1, 0.914, 0.659, 1.0 - q), 3 * u, true)
	ScreenBase.karma_cube(self, Vector2(kxx, fy - sz * 0.5 + hop) * u, sz * u, Color("#3f6fd8"), 1.0 - 0.15 * sin(PI * c))


## The child's cube gone soft (sample jelly()): a see-through body that dents, sways
## from its base and squashes, with a shine and bubbles inside.
func _jelly(u: float, x: float, y: float, s: float, col: Color, j: float, dent: float, shear: float, sq: float, rip: float) -> void:
	var a := s * 0.5
	var b := s * 0.42
	var bot := y + b
	var at := func(px: float, py: float) -> Vector2:
		var hh := maxf(0.0, (b - py) / (2.0 * b))
		var side := maxf(0.0, px / a)
		var wave := rip * s * sin(hh * 7.0 - time * 19.0) * hh
		var X := x + px * (1.0 + sq + wave / s * signf(px)) - dent * s * exp(-pow(py / (b * 0.75), 2.0)) * pow(side, 3.0) + shear * s * pow(hh, 1.6)
		return Vector2(X, bot - (b - py) * (1.0 - sq)) * u
	var picture := Portrait.of(Color(col, 1.0), "", "ouch" if dent > 0.12 else "open")
	if picture != null:
		_jelly_picture(picture, at, s, col.a * (1.0 - 0.24 * j))
		for k in range(4):
			var q := fmod(time * 0.35 + k * 0.27, 1.0)
			draw_circle(at.call((-0.25 + k * 0.17) * s, b - q * 2.0 * b), s * (0.03 + 0.012 * k) * u, Color(1, 1, 1, 0.38 * j), true, -1.0, true)
		return
	var pts := PackedVector2Array()
	for i in range(72):
		var th := TAU * i / 72.0
		var cc := cos(th)
		var sn := sin(th)
		pts.append(at.call(a * signf(cc) * pow(absf(cc), 0.35), b * signf(sn) * pow(absf(sn), 0.35)))
	draw_colored_polygon(pts, Color(col, 1.0 - 0.3 * j))
	var ring := pts.duplicate()
	ring.append(pts[0])
	draw_polyline(ring, Color(0.235, 0.118, 0, 0.45), 3 * u, true)
	for k in range(4):
		var q := fmod(time * 0.35 + k * 0.27, 1.0)
		draw_circle(at.call((-0.25 + k * 0.17) * s, b - q * 2.0 * b), s * (0.03 + 0.012 * k) * u, Color(1, 1, 1, 0.5 * j))
	ScreenBase.ellipse(self, at.call(-0.22 * s, -0.27 * s), s * 0.13 * u, s * 0.06 * u, -0.5, Color(1, 1, 1, 0.6 * j))
	var f: Vector2 = at.call(-dent * s * 0.2, 0.0) / u
	var ink := Color("#3b2507")
	for dx in [-0.2, 0.2]:
		var e := Vector2(f.x + dx * s * (1.0 + sq), f.y - 0.04 * s)
		if dent > 0.12:
			var kk := 1.0 if dx < 0.0 else -1.0
			draw_polyline(PackedVector2Array([Vector2(e.x - kk * 0.06 * s, e.y - 0.06 * s) * u, Vector2(e.x + kk * 0.04 * s, e.y) * u, Vector2(e.x - kk * 0.06 * s, e.y + 0.06 * s) * u]), ink, 3 * u, true)
		else:
			ScreenBase.ellipse(self, e * u, 0.07 * s * u, 0.09 * s * (1.0 - sq) * u, 0.0, ink)
	draw_arc((f + Vector2(0, 0.12 * s)) * u, 0.07 * s * u, 0.1 * PI, 0.9 * PI, 12, ink, maxf(2.0, s / 40.0) * u, true)
	for dx in [-0.33, 0.33]:
		ScreenBase.ellipse(self, (f + Vector2(dx * s, 0.1 * s)) * u, 0.07 * s * u, 0.045 * s * u, 0.0, Color(1, 0.37, 0.31, 0.5))
	var top: Vector2 = at.call(0.0, -b)
	var rot := shear * 2.2
	var leaf := Color("#58c15a")
	draw_line(top, top + Vector2(0, -s * 0.14 * u).rotated(rot), leaf, maxf(2.0, s / 30.0) * u, true)
	for k in [-1.0, 1.0]:
		ScreenBase.ellipse(self, top + Vector2(k * 0.1 * s, -s * 0.18).rotated(rot) * u, 0.11 * s * u, 0.045 * s * u, k * -0.5 + rot, leaf)


## The real cube's picture, bent like jelly: a net of small squares, each corner moved
## the way the jelly moves there.
func _jelly_picture(picture: Texture2D, at: Callable, s: float, alpha: float) -> void:
	const N := 16
	var side := s * Portrait.TALL / 1.7
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for iy in range(N + 1):
		for ix in range(N + 1):
			var q := Vector2(ix, iy) / N
			uvs.append(q)
			pts.append(at.call((q.x - 0.5) * side, (q.y - Portrait.foot_down()) * side + 0.46 * s))
	for iy in range(N):
		for ix in range(N):
			var a := iy * (N + 1) + ix
			idx.append_array([a, a + 1, a + N + 1, a + 1, a + N + 2, a + N + 1])
	var cols := PackedColorArray()
	cols.resize(pts.size())
	cols.fill(Color(1, 1, 1, alpha))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), idx, pts, cols, uvs, PackedInt32Array(), PackedFloat32Array(), picture.get_rid())
