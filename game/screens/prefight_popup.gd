class_name PrefightPopup
extends ScreenBase
## Choose 4 moves before a fight (REQ-FIGHT-16 to -20). Shown only when more than 4
## moves are held. At least 1 Shedding move; the last fight's moves start chosen at
## the bottom; tap a move to take it out or put it in; 20 seconds, then the last
## fight's 4 moves are used (DEC-045 fills any gap). The time counts on the combat
## clock (DEC-046).
## The look is the approved video's pop-up (DEC-090; sample prefight()): "Fight:" and
## the karma's name on top, the moves held as tiles (chosen ones cream with a tick),
## a box on the right playing the highlighted move, the four chosen below, the
## Fight button and the round countdown ring. Sample colours through the video's
## colour grade (MoveCard.grade()).

var karma := ""
var held: Array[String] = []
var last_four: Array[String] = []
var tray: Array[String] = []
var boosted: Array[String] = []
var defeated: Array = []
var ring: Ring
var go: ScreenBase.Tile
var seconds := 0.0
var buttons := {}
var tray_tiles: Array[ScreenBase.Tile] = []
var preview: MoveCard.Scene
var looked := ""
var board: Control
var order: Array[String] = []


static func make(karma_name: String, run: RunState) -> PrefightPopup:
	var p := PrefightPopup.new()
	p.karma = karma_name
	p.held = run.held.duplicate()
	p.last_four = run.last_four.duplicate()
	p.boosted = run.boosted(Game.tables())
	p.defeated = run.defeated.duplicate()
	return p


static func c(hex: String) -> Color:
	return MoveCard.gc(hex)


func _ready() -> void:
	tray = LineupRules.first_tray(last_four, held)
	add_child(UI.backdrop(Color(0.01, 0.02, 0.07, 0.8)))
	make_stage()
	board = Control.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_draw_board)
	place(board, 0, 0, 960, 540)
	for m in held:
		if t.is_shedding(m):
			order.append(m)
	for m in held:
		if not t.is_shedding(m):
			order.append(m)
	var n := order.size()
	var cols := 5 if n > 8 else 4
	var cw := 116.0 if cols == 5 else 140.0
	var ch := 56.0 if n > 8 else 74.0
	var px := 123.0 if cols == 5 else 152.0
	var py := 64.0 if n > 8 else 86.0
	for i in range(n):
		var m := order[i]
		var b := vbutton(m, func() -> void: toggle(m), 19.0, 12.0)
		b.data = m
		b.painter = func(x: ScreenBase.Tile) -> void: _paint_move(x, cols)
		b.focus_entered.connect(func() -> void: _look(m))
		place(b, 36 + (i % cols) * px, 100 + int(i / float(cols)) * py, cw, ch)
		buttons[m] = b
	preview = MoveCard.Scene.new()
	preview.size_k = K
	preview.cube_size = 40.0
	preview.cycle = 2.6
	preview.colour = Color(String(Session.current.get("colour", "#6fb8ff")))
	# The other cube is this fight's karma in its own colour, not a plain blue one.
	preview.karma_colour = Color(String(t.karma_by_name[karma]["colour"]))     # as in the dungeon, with its headgear
	place(preview, 682, 132, 228, 96)
	for i in range(4):
		var slot := vbutton("", func() -> void: _tray_press(i), 19.0, 12.0)
		slot.data = i
		slot.painter = func(x: ScreenBase.Tile) -> void: _paint_slot(x)
		place(slot, 36 + i * 152, 324, 140, 56)
		tray_tiles.append(slot)
	go = vbutton(say("prefight_go_claude"), func() -> void: press_go(), 26.0)
	go.painter = func(x: ScreenBase.Tile) -> void: _paint_go(x)
	go.focus_entered.connect(func() -> void: board.queue_redraw())
	place(go, 668, 302, 160, 60)
	# The ring keeps the time (and its countdown sounds); the pop-up draws its look.
	ring = Ring.new()
	ring.visible = false
	add_child(ring)
	ring.start(float(t.timers["pre_fight_seconds"]))
	ring.finished.connect(func() -> void: close(LineupRules.timeout_lineup(t, last_four, held)))
	looked = tray[0] if not tray.is_empty() else (order[0] if not order.is_empty() else "")
	preview.restart(looked)
	refresh()
	back_button(leave)
	first_focus().grab_focus()
	Sound.play("prefight_open")


## Where the highlight starts: on Fight when the four are ready (the last fight's
## moves), else on the first move, so Enter or A does something on the first fight
## too (2026-12-09: it sat on a Fight button that could not be pressed).
func first_focus() -> Control:
	if not go.disabled or order.is_empty():
		return go
	# A move not yet in the tray: on it, A takes the move away instead (final play,
	# 9 Dec).
	for m in order:
		if not tray.has(m):
			return buttons[m]
	return buttons[order[0]]


func _process(delta: float) -> void:
	seconds += delta
	board.queue_redraw()


func _look(m: String) -> void:
	if m != looked:
		looked = m
		preview.restart(m)
	board.queue_redraw()


func toggle(m: String) -> void:
	if tray.has(m):
		tray.erase(m)
	elif tray.size() < 4:
		tray.append(m)
	refresh()


func _tray_press(i: int) -> void:
	if i < tray.size():
		var m := tray[i]
		toggle(m)
		(buttons[m] as Control).grab_focus()


func refresh() -> void:
	for i in range(tray_tiles.size()):
		var slot := tray_tiles[i]
		slot.caption = Boosts.shown_name(t, tray[i], defeated) if i < tray.size() else say("prefight_empty_video")
		slot.focus_mode = Control.FOCUS_ALL if i < tray.size() else Control.FOCUS_NONE
		slot.mouse_filter = Control.MOUSE_FILTER_STOP if i < tray.size() else Control.MOUSE_FILTER_IGNORE
		slot.queue_redraw()
	for m in buttons:
		var b := buttons[m] as ScreenBase.Tile
		b.selected = tray.has(m)
		b.queue_redraw()
	go.disabled = not (tray.size() == 4 and LineupRules.is_legal(t, tray, held))
	go.queue_redraw()
	board.queue_redraw()


## Fight, unless the pop-up opened only a moment ago: a child mashing Enter after
## "Carry on" went from the lost fight's box through the door straight into the same
## fight again (wide test, 9 Dec). The wait is choose_after_resume in tuning.json.
func press_go() -> void:
	if not go_ready(seconds, guard_seconds()):
		return
	close(tray)


static func go_ready(open_for: float, guard: float) -> bool:
	return open_for >= guard


static func guard_seconds() -> float:
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	return float(tuning.get("choose_after_resume", {}).get("value", 0.6))


func close(four: Array[String]) -> void:
	ring.stop()
	finish({"go": "fight", "four": four, "seconds": seconds})


## Esc, B or the Back button: back to the dungeon with no fight and nothing lost;
## the 20-second clock stops (2026-12-09: a child who pressed Enter by mistake was
## pulled into a fight after 20 seconds).
func leave() -> void:
	if not ring.running:
		return
	ring.stop()
	finish({"go": "back"})


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		leave()


func _kind_colour(m: String) -> Color:
	return c("#ff8f6b") if t.is_shedding(m) else c("#7fd0ff")


func _kind_words(m: String) -> String:
	if t.is_shedding(m):
		return say("prefight_sheds_video", {"n": int(t.moves[m].get("sheds", 0))})
	return say("shielding")


## A move tile: cream with a coloured edge and a tick when chosen, dark otherwise;
## the gold edge shows the highlight (sample prefight()).
func _paint_move(b: ScreenBase.Tile, cols: int) -> void:
	var m := String(b.data)
	var lit := b.lit()
	var on := b.selected
	var col := _kind_colour(m)
	var grow := b.press * 3.0 * K if lit else 0.0
	var r := Rect2(Vector2.ZERO, b.size).grow(grow)
	var edge := c("#ffd23f") if lit else (col if on else c("#4d477a"))
	var lw := (5.0 if lit else (3.0 if on else 2.0)) * K
	ScreenBase.rr(b, r, 12 * K, c("#fff5d6") if on else c("#23284c"), edge, lw)
	var big := 19.0 if cols == 4 else (14.0 if m.length() > 9 else 16.0)
	var top := m
	var sub := _kind_words(m)
	if boosted.has(m):
		top = Boosts.guna_name(t, m)
		sub = m
		big = minf(big, 15.0)
	ScreenBase.txt(b, top, Vector2(b.size.x * 0.5, b.size.y * 0.4), big * K, c("#3a2408") if on else c("#fbeccb"), HORIZONTAL_ALIGNMENT_CENTER, 800)
	ScreenBase.txt(b, sub, Vector2(b.size.x * 0.5, b.size.y * 0.74), (11.0 if cols == 5 else 12.0) * K, c("#6b3d16") if on else col, HORIZONTAL_ALIGNMENT_CENTER, 700)
	if on:
		var tc := Vector2(b.size.x - 14 * K, 14 * K)
		b.draw_circle(tc, 9 * K, col, true, -1.0, true)
		ScreenBase.tick(b, tc, 9 * K, c("#10131f"))


## One of the four places below: the chosen move in its colour, or a dashed "Empty".
func _paint_slot(b: ScreenBase.Tile) -> void:
	var i := int(b.data)
	var r := Rect2(Vector2.ZERO, b.size)
	if i >= tray.size():
		var dim := c("#8f96c0")
		_dashed(b, r, 12 * K, dim)
		ScreenBase.txt(b, b.caption, b.size * 0.5, 15 * K, dim, HORIZONTAL_ALIGNMENT_CENTER, 700)
		return
	var m := tray[i]
	var lit := b.lit()
	ScreenBase.rr(b, r.grow(b.press * 3.0 * K if lit else 0.0), 12 * K, _kind_colour(m), c("#ffd23f") if lit else Color(0, 0, 0, 0), 5 * K if lit else 0.0)
	ScreenBase.txt(b, b.caption, b.size * 0.5 + Vector2(0, 1), (17.0 if b.caption.length() > 10 else 19.0) * K, c("#10131f"), HORIZONTAL_ALIGNMENT_CENTER, 800)


func _dashed(ci: CanvasItem, r: Rect2, radius: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for corner in [[r.end - Vector2(radius, radius), 0.0], [Vector2(r.position.x + radius, r.end.y - radius), PI * 0.5],
			[r.position + Vector2(radius, radius), PI], [Vector2(r.end.x - radius, r.position.y + radius), PI * 1.5]]:
		for j in range(7):
			var a := float(corner[1]) + PI * 0.5 * j / 6.0
			pts.append((corner[0] as Vector2) + Vector2(cos(a), sin(a)) * radius)
	pts.append(pts[0])
	var dash := 6.0 * K
	var gap := 5.0 * K
	var on := true
	var left := dash
	for j in range(pts.size() - 1):
		var a: Vector2 = pts[j]
		var b: Vector2 = pts[j + 1]
		var seg := a.distance_to(b)
		var at := 0.0
		while at < seg:
			var step := minf(left, seg - at)
			if on:
				ci.draw_line(a.lerp(b, at / seg), a.lerp(b, (at + step) / seg), col, 2.0 * K, true)
			at += step
			left -= step
			if left <= 0.0:
				on = not on
				left = dash if on else gap


func _paint_go(b: ScreenBase.Tile) -> void:
	if b.disabled:
		ScreenBase.rr(b, Rect2(Vector2.ZERO, b.size), b.radius, c("#1d2140"), c("#3a3560"), 2 * K)
		ScreenBase.txt(b, b.caption, b.size * 0.5 + Vector2(0, 1), b.font_px, Color(c("#d7dcf5"), 0.4), HORIZONTAL_ALIGNMENT_CENTER, 800)
		return
	var lit := b.lit()
	var k := 1.0 + 0.04 * b.press if lit else 1.0
	var bs := b.size * k
	ScreenBase.rr(b, Rect2((b.size - bs) * 0.5, bs), b.radius, c("#f3e3c0") if lit else c("#2a2f55"), c("#ffd23f") if lit else c("#4d477a"), (5.0 if lit else 2.0) * K)
	ScreenBase.txt(b, b.caption, b.size * 0.5 + Vector2(0, 1), b.font_px, c("#3a2408") if lit else c("#d7dcf5"), HORIZONTAL_ALIGNMENT_CENTER, 800)


func _draw_board() -> void:
	var ci := board
	# The panel: dark blue, lighter at the top (the sample's gradient).
	var pr := Rect2(Vector2(14, 12) * K, Vector2(932, 466) * K)
	var rad := 20 * K
	var top_c := c("#171b3a")
	var foot_c := c("#0d1020")
	ScreenBase.rr(ci, pr, rad, foot_c)
	ScreenBase.rr(ci, Rect2(pr.position, Vector2(pr.size.x, rad * 2.0)), rad, top_c)
	var a := pr.position + Vector2(0, rad)
	var b := pr.end - Vector2(0, rad)
	ci.draw_polygon(PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]),
		PackedColorArray([top_c.lerp(foot_c, rad / pr.size.y), top_c.lerp(foot_c, rad / pr.size.y), top_c.lerp(foot_c, 1.0 - rad / pr.size.y), top_c.lerp(foot_c, 1.0 - rad / pr.size.y)]))
	ScreenBase.rr(ci, pr, rad, Color(0, 0, 0, 0), c("#4d477a"), 2 * K)
	ScreenBase.txt(ci, say("prefight_title_video", {"karma": karma}), Vector2(480, 44) * K, 32 * K, c("#ffe9a8"), HORIZONTAL_ALIGNMENT_CENTER, 800)
	ScreenBase.txt(ci, say("prefight_title_claude"), Vector2(480, 78) * K, 17 * K, c("#d7dcf5"))
	# The preview of the highlighted move.
	ScreenBase.rr(ci, Rect2(Vector2(668, 100) * K, Vector2(256, 172) * K), 14 * K, c("#171b3a"), c("#4d477a"), 2 * K)
	if looked != "":
		ScreenBase.txt(ci, say("prefight_preview_video", {"move": looked}), Vector2(796, 120) * K, 16 * K, c("#ffe9a8"), HORIZONTAL_ALIGNMENT_CENTER, 800)
		var first := String(t.moves[looked]["line"]).split(". ")[0].trim_suffix(".")
		ScreenBase.txt(ci, first, Vector2(796, 238) * K, 12 * K, c("#d7dcf5"))
		ScreenBase.txt(ci, say("shedding" if t.is_shedding(looked) else "shielding"), Vector2(796, 256) * K, 12 * K, c("#8f96c0"))
	# The four chosen, with "Same as your last fight" while they still are.
	ScreenBase.txt(ci, say("prefight_four_claude"), Vector2(36, 306) * K, 17 * K, c("#ffe9a8"), HORIZONTAL_ALIGNMENT_LEFT, 800)
	if tray.size() == 4 and _same_as_last():
		var x0 := 36 * K + ScreenBase.text_width(say("prefight_four_claude"), 17 * K, 800) + 16 * K
		var words := say("prefight_same_video")
		var w := ScreenBase.text_width(words, 12 * K, 700) + 28 * K
		ScreenBase.rr(ci, Rect2(Vector2(x0, 294 * K), Vector2(w, 24 * K)), 12 * K, c("#2a2f55"))
		ScreenBase.txt(ci, words, Vector2(x0 + w * 0.5, 306 * K), 12 * K, c("#b9a2ff"), HORIZONTAL_ALIGNMENT_CENTER, 700)
	ScreenBase.txt(ci, say("fight_opens", {"karma": karma, "move": t.karma_by_name[karma]["signature"]}), Vector2(36, 404) * K, 13 * K, c("#8f96c0"), HORIZONTAL_ALIGNMENT_LEFT)
	_draw_ring(ci)


func _same_as_last() -> bool:
	if last_four.size() != tray.size():
		return false
	for m in tray:
		if not last_four.has(m):
			return false
	return true


## The round countdown: a dark disc, the gold arc of the time left (red in the last
## five seconds) and the seconds in the middle (sample prefight()).
func _draw_ring(ci: CanvasItem) -> void:
	if ring == null:
		return
	var left := maxf(0.0, ring.left)
	var low := left <= 5.0
	var cc := Vector2(884, 332) * K
	var r := 27 * K
	ci.draw_circle(cc, r + 7 * K, c("#171b3a"), true, -1.0, true)
	ci.draw_arc(cc, r + 7 * K, 0, TAU, 48, c("#4d477a"), 2 * K, true)
	ci.draw_arc(cc, r, 0, TAU, 48, c("#2a2f55"), 7 * K, true)
	var frac := left / maxf(0.01, ring.seconds)
	if frac > 0.0:
		ci.draw_arc(cc, r, -PI * 0.5, -PI * 0.5 + TAU * frac, 48, c("#ff7b6b") if low else c("#ffd23f"), 7 * K, true)
	ScreenBase.txt(ci, str(int(ceil(left))), cc + Vector2(0, 1), 24 * K, c("#ff7b6b") if low else c("#fbeccb"), HORIZONTAL_ALIGNMENT_CENTER, 800)
