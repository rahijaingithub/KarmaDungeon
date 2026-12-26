class_name MoveCard
extends ScreenBase
## The "New move" card: the cube doing the move once, the move's name, Shedding or
## Shielding, one line on what it does, and a button to carry on (REQ-MOVE-05).
## The same card shows "Move lost" with the move's name (REQ-QUIZ-04).
## The look is the approved video's card (DEC-090; sample moveCard()): a dark card,
## the title in big letters, a framed flat picture of the child's cube doing the
## move to a karma cube, the name with a coloured tag, and a "Carry on" button.
## Colours are the sample's, put through the video's colour grade (grade()).

var move := ""
var lost := false
var scene: Scene
var shown := 0.0
var title: Control


static func make(move_name: String, is_lost: bool) -> MoveCard:
	var c := MoveCard.new()
	c.move = move_name
	c.lost = is_lost
	return c


## The video's colour grade over the whole picture (look C: brightness 1.22,
## contrast 1.12, saturation 1.4), so the sample's colours look as they do there.
static func grade(c: Color) -> Color:
	var v := Vector3(c.r, c.g, c.b) * 1.22
	v = (v - Vector3(0.5, 0.5, 0.5)) * 1.12 + Vector3(0.5, 0.5, 0.5)
	v = v.clamp(Vector3.ZERO, Vector3.ONE)
	var s := 1.4
	var r := (0.213 + 0.787 * s) * v.x + (0.715 - 0.715 * s) * v.y + (0.072 - 0.072 * s) * v.z
	var g := (0.213 - 0.213 * s) * v.x + (0.715 + 0.285 * s) * v.y + (0.072 - 0.072 * s) * v.z
	var b := (0.213 - 0.213 * s) * v.x + (0.715 - 0.715 * s) * v.y + (0.072 + 0.928 * s) * v.z
	return Color(clampf(r, 0, 0.99), clampf(g, 0, 0.99), clampf(b, 0, 0.99), c.a)


static func gc(hex: String) -> Color:
	return MoveCard.grade(Color(hex))


func _ready() -> void:
	add_child(UI.backdrop(Color(0.01, 0.02, 0.07, 0.8)))
	make_stage()
	var card := Control.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.draw.connect(func() -> void: _draw_card(card))
	place(card, 0, 0, 960, 540)
	scene = Scene.new()
	scene.move = move
	scene.lost = lost
	scene.size_k = K
	scene.colour = Color(String(Session.current.get("colour", "#6fb8ff")))
	place(scene, 260, 110, 440, 190)
	title = Control.new()
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.draw.connect(func() -> void:
		ScreenBase.txt(title, say("card_lost" if lost else "card_new"), Vector2.ZERO, 44 * K,
			gc("#ff9c8f") if lost else gc("#ffe9a8"), HORIZONTAL_ALIGNMENT_CENTER, 800))
	place(title, 480, 54)
	title.scale = Vector2.ZERO
	var b := vbutton(say("card_go_claude"), func() -> void: finish({"go": "ok"}), 22.0)
	b.painter = func(x: ScreenBase.Tile) -> void: MoveCard.paint_button(x)
	place(b, 370, 441, 220, 40)
	b.grab_focus()
	if lost:
		Sound.play("move_lost")
	else:
		Sound.play("move_won")
		Sound.play("move_new_show")


func _process(delta: float) -> void:
	shown += delta
	if title != null:
		title.scale = Vector2.ONE * minf(1.0, shown * 3.0)
	queue_redraw()
	if stage != null:
		for c in stage.get_children():
			if c is Control and c != scene:
				(c as Control).queue_redraw()


func _draw_card(c: Control) -> void:
	var held := Session.run.held.size() if Session.run != null else 0
	ScreenBase.rr(c, Rect2(Vector2(188, 14) * K, Vector2(584, 474) * K), 22 * K, Color(gc("#12152c"), 0.97), gc("#4d477a"), 2 * K)
	if not lost:
		for i in range(10):
			var an := i * 0.63 + shown * 0.4
			var d := 250.0 + 20.0 * sin(shown * 2.0 + i)
			ScreenBase.star(c, Vector2(480 + cos(an) * d, 250 + sin(an) * d * 0.5) * K, (7 + (i % 3) * 3) * K, Color(gc("#ffd23f"), 0.5))
	ScreenBase.rr(c, Rect2(Vector2(230, 92) * K, Vector2(500, 250) * K), 18 * K, gc("#171b3a"), gc("#ff7b6b") if lost else gc("#ffd23f"), 3 * K)
	var shed := t.is_shedding(move)
	var tag_words := say("shedding" if shed else "shielding")
	var tw := ScreenBase.text_width(move, 30 * K, 800)
	var pw := maxf(96.0 * K, ScreenBase.text_width(tag_words, 15 * K, 800) + 24 * K)
	var x0 := 480 * K - (tw + 14 * K + pw) * 0.5
	ScreenBase.txt(c, move, Vector2(x0, 368 * K), 30 * K, gc("#fbeccb"), HORIZONTAL_ALIGNMENT_LEFT, 800)
	ScreenBase.rr(c, Rect2(x0 + tw + 14 * K, 353 * K, pw, 30 * K), 15 * K, gc("#ff8f6b") if shed else gc("#7fd0ff"))
	ScreenBase.txt(c, tag_words, Vector2(x0 + tw + 14 * K + pw * 0.5, 369 * K), 15 * K, gc("#10131f"), HORIZONTAL_ALIGNMENT_CENTER, 800)
	ScreenBase.txt(c, String(t.moves[move]["line"]), Vector2(480, 402) * K, 17 * K, gc("#d7dcf5"))
	var key := "card_taken_video" if lost else "card_added_video"
	ScreenBase.txt(c, say(key, {"moves": held}), Vector2(480, 426) * K, 14 * K, gc("#ff9c8f") if lost else gc("#b9a2ff"), HORIZONTAL_ALIGNMENT_CENTER, 700)


## The sample's button(), in the video's colours: cream with a thick gold edge when
## highlighted, dark blue with a thin edge when not.
static func paint_button(b: ScreenBase.Tile) -> void:
	var lit := b.lit()
	var k := 1.0 + 0.04 * b.press if lit else 1.0
	var bs := b.size * k
	var r := Rect2((b.size - bs) * 0.5, bs)
	var lw := (5.0 if lit else 2.0) * ScreenBase.K * minf(1.0, b.size.y / (44.0 * ScreenBase.K))
	ScreenBase.rr(b, r, b.radius, MoveCard.gc("#f3e3c0") if lit else MoveCard.gc("#2a2f55"), MoveCard.gc("#ffd23f") if lit else MoveCard.gc("#4d477a"), lw)
	ScreenBase.txt(b, b.caption, b.size * 0.5 + Vector2(0, 1), b.font_px, MoveCard.gc("#3a2408") if lit else MoveCard.gc("#d7dcf5"), HORIZONTAL_ALIGNMENT_CENTER, 700)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "ok"})


## The flat picture of a move: the child's cube on the left, a plain karma cube on
## the right, on a floor line (the sample's scene()). Also used by the pre-fight
## pop-up's preview. `cycle` > 0 plays it again and again.
class Scene extends Control:
	var move := ""
	var lost := false
	var colour := Color("#6fb8ff")
	var karma_colour := Color(0, 0, 0, 0)   # the fight's karma (pre-fight pop-up); none: the plain blue one
	var size_k := 1.0
	var cube_size := 84.0
	var cycle := 0.0
	var time := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true

	func restart(m: String) -> void:
		move = m
		time = 0.0
		queue_redraw()

	func _process(delta: float) -> void:
		time += delta
		queue_redraw()

	func _draw() -> void:
		if move == "":
			return
		var p := 0.0
		if cycle > 0.0:
			p = fmod(time, cycle) / cycle
		elif not lost:
			p = clampf((time - 0.35) / 2.5, 0.0, 1.0)
		var sz := cube_size * size_k
		if lost:
			var q := clampf((time - 0.5) / 1.4, 0.0, 1.0)
			_scene(sz, 0.0, 1.0 - 0.72 * q)
			# The move fades and is crossed out (sample moveCard()).
			var cx := size.x * 0.5
			var y0 := 40.0 * size_k
			var red := MoveCard.gc("#ff7b6b")
			var a1 := clampf(q * 2.0, 0.0, 1.0)
			var a2 := clampf(q * 2.0 - 1.0, 0.0, 1.0)
			if q > 0.0:
				var s1 := Vector2(cx - 70 * size_k, y0)
				draw_line(s1, s1 + Vector2(140, 130) * size_k * a1, red, 12 * size_k)
				draw_circle(s1, 6 * size_k, red)
				draw_circle(s1 + Vector2(140, 130) * size_k * a1, 6 * size_k, red)
			if a2 > 0.0:
				var s2 := Vector2(cx + 70 * size_k, y0)
				draw_line(s2, s2 + Vector2(-140, 130) * size_k * a2, red, 12 * size_k)
				draw_circle(s2, 6 * size_k, red)
				draw_circle(s2 + Vector2(-140, 130) * size_k * a2, 6 * size_k, red)
		else:
			_scene(sz, p, 1.0)

	static func hit(p: float, a: float, b: float) -> float:
		return clampf((p - a) / (b - a), 0.0, 1.0)

	## The child's cube, drawn flat (sample cube()): body, eyes, smile, cheeks, sprout.
	func cube(c: Vector2, s: float, col: Color, calm: bool = false, sx: float = 1.0, sy: float = 1.0, alpha: float = 1.0) -> void:
		var picture := Portrait.of(Color(col, 1.0), "", "calm" if calm else "open")
		if picture != null:
			Portrait.draw(self, picture, c, s, Vector2(sx, sy), alpha)
			return
		var foot := c.y + s * 0.42
		var m := func(px: float, py: float) -> Vector2: return Vector2(c.x + px * sx, foot + (py - 0.42 * s) * sy)
		var body := Rect2(m.call(-s * 0.5, -s * 0.42), Vector2(s * sx, s * 0.84 * sy))
		ScreenBase.rr(self, body, s * 0.22 * minf(sx, sy), Color(MoveCard.grade(col), alpha), Color(0.24, 0.12, 0, 0.45 * alpha), 3.0 * size_k)
		var ink := Color(MoveCard.gc("#3b2507"), alpha)
		for dx in [-0.2, 0.2]:
			if calm:
				draw_arc(m.call(dx * s, -0.02 * s), 0.07 * s, PI, TAU, 10, ink, 3.0 * size_k, true)
			else:
				ScreenBase.ellipse(self, m.call(dx * s, -0.04 * s), 0.07 * s * sx, 0.09 * s * sy, 0.0, ink)
		draw_arc(m.call(0.0, 0.12 * s), 0.07 * s, 0.1 * PI, 0.9 * PI, 10, ink, maxf(2.0, s / 40.0), true)
		for dx in [-0.33, 0.33]:
			ScreenBase.ellipse(self, m.call(dx * s, 0.1 * s), 0.07 * s * sx, 0.045 * s * sy, 0.0, Color(1, 0.37, 0.31, 0.5 * alpha))
		var leaf := Color(MoveCard.gc("#58c15a"), alpha)
		draw_line(m.call(0.0, -0.42 * s), m.call(0.0, -0.56 * s), leaf, maxf(2.0, s / 30.0), true)
		for kk in [-1.0, 1.0]:
			ScreenBase.ellipse(self, m.call(kk * 0.1 * s, -0.6 * s), 0.11 * s, 0.045 * s, kk * -0.5, leaf)

	func karma(c: Vector2, s: float, squash: float = 1.0, alpha: float = 1.0) -> void:
		var base := karma_colour if karma_colour.a > 0.0 else MoveCard.gc("#3f6fd8")
		ScreenBase.karma_cube(self, c, s, Color(base, alpha), squash)

	## Dark bits of the karma's own colour falling off it like dust (sample dustFall()).
	func dust(at: Vector2, q: float) -> void:
		if q <= 0.0 or q >= 1.0:
			return
		# In this karma's colour, a little lighter so a black one's dust still shows.
		var own := karma_colour if karma_colour.a > 0.0 else MoveCard.gc("#27468f")
		var col := Color(own.lerp(Color("#b9b4e6"), 0.42 if own.get_luminance() < 0.2 else 0.15), 0.9 * (1.0 - q))
		for i in range(8):
			var dx := (((i * 37) % 23) - 11) * 1.7 * size_k
			var s := (3 + (i % 3)) * size_k
			var x := at.x + dx + (5.0 if i % 2 == 1 else -5.0) * q * size_k
			var y := at.y + (-6 + q * q * 44 + (i % 4) * 6 * q) * size_k
			draw_circle(Vector2(x, y) + Vector2(s, s) * 0.5, s * 0.62 * (1.0 - 0.4 * q), col, true, -1.0, true)

	func _scene(sz: float, p: float, alpha: float) -> void:
		var w := size.x
		var h := size.y
		var fy := h - 6 * size_k
		var cx := sz * 0.9
		# Room at the right for the karma's knock-back (14 * k below), so a pushed karma
		# is not cut by the edge of the pre-fight preview (final play, 9 Dec).
		var kx := w - sz * 0.75 - 14.0 * sz / 42.0
		var gap := kx - cx - sz - 2
		var ky := fy - sz * 0.5
		var k := sz / 42.0
		draw_line(Vector2(0, fy + 2), Vector2(w, fy + 2), Color(MoveCard.gc("#4d477a"), alpha), 3 * size_k)
		var ux := cx
		var uy := fy - sz * 0.42
		var kxx := kx
		var khop := 0.0
		var ksy := 1.0
		var calm := false
		var usx := 1.0
		var usy := 1.0
		var col := colour
		var knock := func(a: float, b: float) -> float: return sin(PI * Scene.hit(p, a, b)) * 14 * k
		match move:
			"Push":
				ux += sin(PI * hit(p, 0.12, 0.8)) * gap
				kxx += knock.call(0.42, 0.85)
				karma(Vector2(kxx, ky), sz, 1.0, alpha)
				cube(Vector2(ux, uy), sz, col, false, 1, 1, alpha)
				dust(Vector2(kxx, ky), hit(p, 0.45, 0.9))
			"Dash":
				var f := hit(p, 0.3, 0.4)
				var b := hit(p, 0.5, 0.9)
				ux += (f - b) * gap
				kxx += knock.call(0.4, 0.8)
				if f > 0.0 and f < 1.0:
					for q in range(3):
						var yy := uy - 10 * k + q * 10 * k
						draw_line(Vector2(ux - 30 * k, yy), Vector2(ux - 58 * k, yy), Color(1, 0.91, 0.66, 0.8), 3 * size_k)
				karma(Vector2(kxx, ky), sz, 1.0, alpha)
				cube(Vector2(ux, uy), sz, col, false, 1, 1, alpha)
				dust(Vector2(kxx, ky), hit(p, 0.42, 0.85))
			"Stomp":
				var t1 := hit(p, 0.12, 0.55)
				var b := hit(p, 0.72, 0.98)
				ux += (t1 - b) * (kx - cx)
				uy += -sin(PI * t1) * sz * 1.05 - (t1 - b) * (sz * 0.72)
				ksy = 1.0 - 0.38 * sin(PI * hit(p, 0.53, 0.8))
				if t1 >= 1.0 and b <= 0.0:
					uy += (1.0 - ksy) * sz * 0.7
				karma(Vector2(kxx, ky + sz * 0.5 * (1.0 - ksy)), sz, ksy, alpha)
				cube(Vector2(ux, uy), sz, col, false, 1, 1, alpha)
				dust(Vector2(kxx, ky), hit(p, 0.55, 0.92))
			"Jelly":
				var a := hit(p, 0.22, 0.45)
				var c2 := hit(p, 0.45, 0.53)
				var r := hit(p, 0.53, 0.82)
				var touch := ux + sz + 2
				var hop := 0.0
				if p < 0.45:
					kxx = kx - a * a * (kx - touch)
				elif p < 0.53:
					kxx = touch - sin(PI * c2) * 0.3 * sz
				else:
					var e := 1.0 - (1.0 - r) * (1.0 - r)
					kxx = touch + e * (kx - touch)
					hop = -sin(PI * r) * 30 * k
				var t2 := maxf(0.0, (p - 0.45) * 2.8)
				var on := 1.0 if p > 0.45 else 0.0
				var sq := on * 0.22 * exp(-2.3 * t2) * sin(14 * t2) + 0.05 * sin(time * 5.5) * hit(p, 0.03, 0.18)
				var dent := sin(PI * c2) * 0.3 if p < 0.53 else 0.0
				var j := hit(p, 0.03, 0.18) - hit(p, 0.9, 0.99)
				cube(Vector2(ux - dent * sz * 0.2, uy), sz, col, false, 1.0 + sq - dent * 0.4, 1.0 - sq + dent * 0.2, alpha * (1.0 - 0.3 * j))
				karma(Vector2(kxx, ky + hop), sz, 1.0 - 0.15 * sin(PI * c2), alpha)
			"Hop Away":
				kxx -= sin(PI * hit(p, 0.12, 0.7)) * gap
				var t1 := hit(p, 0.2, 0.78)
				uy -= sin(PI * t1) * sz * 1.4
				ux -= sin(PI * t1) * sz * 0.5
				karma(Vector2(kxx, ky), sz, 1.0, alpha)
				cube(Vector2(ux, uy), sz, col, false, 1, 1, alpha)
			"Heal":
				karma(Vector2(kxx, ky), sz, 1.0, alpha)
				cube(Vector2(ux, uy), sz, col, true, 1, 1, alpha)
				var green := MoveCard.gc("#5fd6a0")
				for q in range(3):
					var e := fmod(p * 2.0 + q / 3.0, 1.0)
					var px := ux - 22 * k + q * 22 * k
					var py := uy - 22 * k - e * 40 * k
					var cc := Color(green, (1.0 - e) * alpha)
					draw_rect(Rect2(px - 2 * k, py - 7 * k, 4 * k, 14 * k), cc)
					draw_rect(Rect2(px - 7 * k, py - 2 * k, 14 * k, 4 * k), cc)
				var n := 2 + mini(3, int(floor(p * 4.5)))
				for q in range(6):
					ScreenBase.rr(self, Rect2(w * 0.5 - 63 * k + q * 21 * k, 2 * size_k, 17 * k, 9 * k), 3 * size_k, green if q < n else MoveCard.gc("#2a2f55"))
			"Anchor", "Rock":
				var r := hit(p, 0.05, 0.2) - hit(p, 0.9, 0.99)
				var a := hit(p, 0.22, 0.4)
				var e := hit(p, 0.74, 0.92)
				var touch := cx + sz + 2
				var pushing := p > 0.4 and p < 0.74
				if p < 0.74:
					kxx = kx - a * a * (kx - touch)
				else:
					kxx = touch + (1.0 - (1.0 - e) * (1.0 - e)) * (kx - touch)
				if pushing:
					kxx += sin(time * 34.0) * 1.5 * k
				var hop := 0.0
				if move == "Rock" and p > 0.45:
					hop = -sin(PI * hit(p, 0.45, 0.7)) * sz * 0.5
				karma(Vector2(kxx, ky + hop), sz, 1.0, alpha)
				cube(Vector2(ux, uy), sz, col, false, 1, 1, alpha)
				if r > 0.0:
					var stone := MoveCard.gc("#7c4a36") if move == "Anchor" else MoveCard.gc("#9b9dab")
					cube(Vector2(ux, uy), sz, stone, true, 1, 1, r * alpha)
					var spots := [[-0.3, -0.24, "#c8742e"], [0.26, -0.27, "#5a2f1c"], [0.32, 0.2, "#c8742e"], [-0.33, 0.24, "#5a2f1c"], [0.02, 0.32, "#d98a3a"]]
					for sp in spots:
						var spot := MoveCard.gc(String(sp[2])) if move == "Anchor" else Color(0.24, 0.24, 0.3)
						ScreenBase.ellipse(self, Vector2(ux + float(sp[0]) * sz, uy + float(sp[1]) * sz), 0.1 * sz, 0.07 * sz, float(sp[0]) * 2.0, Color(spot, 0.7 * r * alpha))
				if pushing:
					for q in range(3):
						var o := fmod(time * 50.0 + q * 9.0, 16.0) * k
						var yy := ky - sz * 0.25 + q * sz * 0.22
						draw_line(Vector2(kxx + sz * 0.62 + o, yy), Vector2(kxx + sz * 0.8 + o, yy), Color(0.84, 0.86, 0.96, 0.8), 2.5 * k)
			"Fog":
				var m := hit(p, 0.06, 0.24) - hit(p, 0.86, 0.99)
				var a := hit(p, 0.32, 0.5)
				var b := hit(p, 0.62, 0.84)
				kxx = kx - (a - b) * (kx - cx - sz * 0.25)
				cube(Vector2(ux, uy), sz, col, false, 1, 1, (1.0 - 0.85 * m) * alpha)
				karma(Vector2(kxx, ky), sz, 1.0, alpha)
				for q in range(8):
					var an := q * 0.785 + time * 0.5
					var rx := sz * (0.62 + 0.12 * sin(time * 1.3 + q))
					draw_circle(Vector2(cx + cos(an) * rx * 0.9, uy + sin(an) * rx * 0.55), sz * (0.34 + 0.05 * (q % 3)), Color(0.87, 0.89, 0.96, 0.5 * m * alpha))
				if a >= 1.0 and b < 0.5:
					ScreenBase.txt(self, "?", Vector2(kxx + sz * 0.1, ky - sz * 0.85), sz * 0.55, MoveCard.gc("#fbeccb"), HORIZONTAL_ALIGNMENT_CENTER, 800)
			"Cover":
				var t1 := hit(p, 0.14, 0.42)
				var on := hit(p, 0.42, 0.5) - hit(p, 0.86, 0.98)
				var st := hit(p, 0.5, 0.86) if on > 0.9 else 0.0
				var wob := sin(st * 9.5) * sz * 0.2 * (1.0 - st * 0.4) if st > 0.0 else 0.0
				kxx += wob
				karma(Vector2(kxx, ky), sz, 1.0, alpha)
				cube(Vector2(ux, uy), sz, col, false, 1, 1, alpha)
				if t1 > 0.0 and t1 < 1.0:
					_cloth(Vector2(lerpf(cx + sz * 0.3, kx, t1), lerpf(uy - sz * 0.5, ky - sz * 0.6, t1) - sin(PI * t1) * sz * 0.9), sz * (0.5 + 0.6 * t1), sz * (0.3 + 0.4 * t1), alpha)
				if on > 0.0:
					_cloth(Vector2(kxx, ky - sz * 0.12), sz * 1.16, sz * 0.86, on * alpha)
				dust(Vector2(kxx, ky + sz * 0.2), hit(p, 0.52, 0.9))
			"Hot and Cold":
				var a := hit(p, 0.1, 0.28)
				var b := hit(p, 0.82, 0.96)
				var hot := hit(p, 0.28, 0.34) - hit(p, 0.5, 0.56)
				var cold := hit(p, 0.52, 0.58) - hit(p, 0.82, 0.9)
				ux += (a * a * (3.0 - 2.0 * a) - b) * gap
				karma(Vector2(kxx, ky), sz, 1.0, alpha)
				cube(Vector2(ux, uy), sz, col, false, 1, 1, alpha)
				var box := Rect2(kxx - sz * 0.5, ky - sz * 0.5, sz, sz)
				if hot > 0.0:
					ScreenBase.rr(self, box, sz * 0.18, Color(MoveCard.gc("#ff5a1e"), 0.5 * hot * alpha))
					for q in range(5):
						var e := fmod(time * 1.6 + q * 0.21, 1.0)
						var fx := kxx - sz * 0.4 + q * sz * 0.2
						var fyy := ky - sz * 0.5 - e * sz * 0.5
						draw_circle(Vector2(fx, fyy), sz * 0.08 * (1.0 - e * 0.6), Color(MoveCard.gc("#ffd23f") if q % 2 == 1 else MoveCard.gc("#ff7a2a"), hot * alpha))
				if cold > 0.0:
					ScreenBase.rr(self, box.grow(2), sz * 0.18, Color(MoveCard.gc("#9fdcff"), 0.6 * cold * alpha), Color(0.91, 0.97, 1, cold * alpha), 3 * size_k)
				dust(Vector2(kxx, ky), hit(p, 0.36, 0.56))
				dust(Vector2(kxx, ky), hit(p, 0.7, 0.92))
			"Big Press":
				var t1 := hit(p, 0.1, 0.38)
				var b := hit(p, 0.82, 0.97)
				var grow := t1 * t1 * (3.0 - 2.0 * t1) - b
				var press := sin(PI * hit(p, 0.42, 0.8))
				var s2 := sz * (1.0 + 0.75 * grow)
				ksy = 1.0 - 0.4 * press
				karma(Vector2(kxx, ky + sz * 0.5 * (1.0 - ksy)), sz, ksy, alpha)
				draw_set_transform(Vector2(cx + grow * gap * 0.45, fy), 0.42 * press, Vector2.ONE)
				cube(Vector2(0, -s2 * 0.42), s2, col, false, 1, 1, alpha)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				dust(Vector2(kxx, ky), hit(p, 0.5, 0.9))
			"Shape-Shift":
				var t1 := hit(p, 0.18, 0.5)
				var b := hit(p, 0.64, 0.9)
				var f := hit(p, 0.22, 0.4) - hit(p, 0.8, 0.95)
				kxx = kx - (t1 - b) * (kx - cx)
				khop = -(sin(PI * t1) + sin(PI * b)) * sz * 1.1
				ux = cx + f * gap * 0.74
				usx = 1.0 + 0.8 * f
				usy = 1.0 - 0.7 * f
				karma(Vector2(kxx, ky + khop), sz, 1.0, alpha)
				cube(Vector2(ux, uy), sz, col, calm, usx, usy, alpha)
			"Sticky":
				var glued := kx - sz - 2
				var a := hit(p, 0.12, 0.35)
				var off := hit(p, 0.88, 0.99)
				var shake := 0.0
				if p > 0.4 and p < 0.86:
					shake = sin(time * 16.0) * sz * 0.22 * sin(PI * hit(p, 0.4, 0.86))
				ux = cx + (glued - cx) * (a * a * (3.0 - 2.0 * a)) * (1.0 - off) + shake * (1.0 - off)
				kxx = kx + shake
				karma(Vector2(kxx, ky), sz, 1.0, alpha)
				cube(Vector2(ux, uy), sz, col, false, 1, 1, alpha)
				if a >= 1.0 and off <= 0.0:
					for q in range(3):
						ScreenBase.ellipse(self, Vector2(ux + sz * 0.5 + 1, fy - sz * (0.68 - q * 0.24)), sz * 0.08, sz * 0.07, 0.0, Color(MoveCard.gc("#c8e85a"), alpha))
				dust(Vector2(kxx, ky), hit(p, 0.45, 0.85))
			_:
				karma(Vector2(kxx, ky + khop), sz, ksy, alpha)
				cube(Vector2(ux, uy), sz, col, calm, usx, usy, alpha)

	## A dim blanket (sample Cover's cloth()).
	func _cloth(c: Vector2, w: float, h: float, alpha: float) -> void:
		var pts := PackedVector2Array([c + Vector2(-w * 0.5, h * 0.5), c + Vector2(-w * 0.5, -h * 0.25), c + Vector2(-w * 0.25, -h * 0.5),
			c + Vector2(w * 0.25, -h * 0.5), c + Vector2(w * 0.5, -h * 0.25), c + Vector2(w * 0.5, h * 0.5)])
		for q in range(4):
			pts.append(c + Vector2(w * 0.5 - (q + 1) * w * 0.25, h * 0.5 + (h * 0.1 if q % 2 == 0 else 0.0)))
		draw_colored_polygon(pts, Color(MoveCard.gc("#39405e"), alpha))
		pts.append(pts[0])
		draw_polyline(pts, Color(0.06, 0.07, 0.14, 0.7 * alpha), 2.0, true)
