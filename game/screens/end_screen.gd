class_name EndScreen
extends ScreenBase
## The end of game page (REQ-END-04): Moksha, all eight lamps lit, the score counted
## up line by line, the combat time, and "New best score!" when it is one.
## The look of the approved video (DEC-090): the sample's score screen
## (prototypes/dungeon_walkthrough/index.html lines 1343-1362), a 960 x 540 page
## drawn here at 1280 x 720 (every place and size times K = 4/3). Colours are
## measured from the video frames, which carry the video's colour grade.

const ROW_TIME := 0.575          # each score line counts up in this many seconds
const START_DELAY := 0.6
const BG_TOP := Color("#0f1b49")
const BG_BOTTOM := Color("#000c26")
const PANEL_L := Color("#0f1b49")
const PANEL_R := Color("#212c68")
const EDGE := Color("#4e5590")
const TRAY := Color("#141a40")
const TITLE := Color("#fffcb8")
const WHITE_TEXT := Color("#f6fcfc")
const VALUE := Color("#fdfcf0")
const DETAIL := Color("#a2aeea")
const LILAC_TEXT := Color("#e2d2ff")
const LEMON := Color("#fcfc5a")
const MARK := Color("#fcfc66")
const BADGE := Color("#fcfc1e")
const BADGE_TEXT := Color("#4e1e06")
const BTN_OFF := Color("#283874")
const BTN_OFF_EDGE := Color("#3b4386")
const BTN_ON := Color("#fcffe0")
const BTN_ON_EDGE := Color("#ffff26")
const BTN_ON_TEXT := Color("#361e06")

var end: Dictionary
var lines: Array = []            # [label, detail, value]
var shown := 0                   # lines started so far
var timer := 0.0
var pad: Control
var cube: CubeIcon
var go: Button
var home: Button
var colours: Array[Color] = []
var best_said := false
var left := false                # Esc or B has already left the page


static func make(result: Dictionary) -> EndScreen:
	var s := EndScreen.new()
	s.end = result
	return s


## The video's colour grade, for the lamps and the cube (measured from its frames).
static func grade(c: Color) -> Color:
	var b := Color(minf(1.0, c.r * 1.35), minf(1.0, c.g * 1.35), minf(1.0, c.b * 1.35))
	var l := b.get_luminance()
	return Color(clampf(l + (b.r - l) * 1.6, 0, 1), clampf(l + (b.g - l) * 1.6, 0, 1), clampf(l + (b.b - l) * 1.6, 0, 1))


static func thousands(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


func _ready() -> void:
	Sound.music("result")
	for k in t.karmas:
		colours.append(grade(Color(String(k["colour"]))))
	var bg := Control.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.draw.connect(func() -> void: _backdrop(bg))
	add_child(bg)
	pad = Control.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.draw.connect(_paint)
	place(pad, 0, 0, 960, 540)
	var colour := Color(String(Session.current.get("colour", "#6fb8ff")))
	cube = CubeIcon.make(grade(colour), 74 * K / 0.8)
	cube.calm = true
	make_stage().add_child(cube)
	go = _button(say("fame_title_claude"), Vector2(460, 436), func() -> void: finish({"go": "next"}))
	home = _button(say("end_title_page_video"), Vector2(702, 436), func() -> void: finish({"go": "title"}))
	go.focus_neighbor_right = home.get_path()
	home.focus_neighbor_left = go.get_path()
	_build_lines()
	go.grab_focus()


## The sample's button in the video's graded colours: cream with a lemon edge when it
## has the highlight (keyboard, controller or mouse).
func _button(text: String, at: Vector2, on_press: Callable) -> Button:
	# Like Esc and B, a button does nothing until the score has counted up, so A or
	# Enter pressed straight away never skips it (final play, 9 Dec); and only once.
	var b := UI.button(text, func() -> void:
		if counting_done() and not left:
			left = true
			on_press.call(), int(22 * K))
	var r := int(14 * K)
	var on := UI.box(BTN_ON, BTN_ON_EDGE, int(5 * K), r, 0)
	b.add_theme_stylebox_override("normal", UI.box(BTN_OFF, BTN_OFF_EDGE, int(2 * K), r, 0))
	# The mouse over a button gives it the highlight, so hovering looks highlighted too:
	# before, the white words of "hover" sat on the pale highlight and could not be read
	# (final play, 9 Dec).
	b.add_theme_stylebox_override("hover", on)
	b.add_theme_stylebox_override("pressed", on)
	b.add_theme_stylebox_override("hover_pressed", on)
	b.add_theme_stylebox_override("focus", on)
	b.add_theme_font_override("font", weight_font(700))
	b.add_theme_color_override("font_color", WHITE_TEXT)
	for c in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, BTN_ON_TEXT)
	b.mouse_entered.connect(b.grab_focus)
	place(b, at.x, at.y, 222, 48)
	return b


## "8 × 100": how many of each kind, and the points each gave (from the run's own
## scores, so nothing is made up here).
func _detail(kind: String, scored: Dictionary) -> String:
	var groups := {}
	var order: Array = []
	for k in scored:
		if String(k).split(":")[0] == kind:
			var v := int(scored[k])
			if not groups.has(v):
				groups[v] = 0
				order.append(v)
			groups[v] += 1
	order.sort()
	var parts: Array[String] = []
	for v in order:
		parts.append("%d × %d" % [int(groups[v]), int(v)])
	return ", ".join(parts)


func _build_lines() -> void:
	var scored: Dictionary = end.get("scored", {})
	var sums := {"karma": 0, "bonus": 0, "quiz": 0, "puzzle": 0, "bridge": 0}
	var counts := {"karma": 0, "bonus": 0, "quiz": 0, "puzzle": 0, "bridge": 0}
	for k in scored:
		var kind := String(k).split(":")[0]
		if sums.has(kind):
			sums[kind] += int(scored[k])
			counts[kind] += 1
	var start := int(t.scoring.get("time_bonus_start", 600))
	lines = [
		[say("end_karmas_claude", {"n": counts["karma"]}), _detail("karma", scored), sums["karma"]],
		[say("end_bonus_claude", {"n": counts["bonus"]}), _detail("bonus", scored), sums["bonus"]],
		[say("end_quiz_claude", {"n": counts["quiz"]}), _detail("quiz", scored), sums["quiz"]],
		[say("end_puzzle_claude", {"n": counts["puzzle"]}), _detail("puzzle", scored), sums["puzzle"]],
		[say("end_bridges_claude", {"n": counts["bridge"]}), _detail("bridge", scored), sums["bridge"]],
		[say("end_keval_claude"), "", int(scored.get("kevalgyan", 0))],
		[say("end_moksha_line_claude"), "", int(scored.get("moksha", 0))],
		[say("end_time_bonus_claude"), say("end_time_bonus_detail_video", {"start": start, "seconds": int(end["seconds"])}), int(scored.get("time_bonus", 0))],
	]


## How far the count has gone: 0 before the first line, lines.size() when done.
func _count() -> float:
	return clampf((timer - START_DELAY) / ROW_TIME, 0.0, float(lines.size()))


func _process(delta: float) -> void:
	timer += delta
	var c := _count()
	while shown < lines.size() and c > shown:
		shown += 1
		Sound.play("points")
	if c >= lines.size() and not best_said:
		best_said = true
		if end.get("new_best_score", false):
			Sound.play("result_best")
	cube.position = Vector2(236 * K - cube.size.x * 0.5, (262 + sin(timer * 2.0) * 5.0) * K - cube.size.y * 0.58)
	pad.queue_redraw()


## Esc or B: the page's safe way out, the Title page button, as How to play promises
## ("Go back: B"). Not while the score is still counting up, so it is never skipped
## by mistake (2026-12-09).
func _unhandled_input(event: InputEvent) -> void:
	if not (event.is_action_pressed("back") or event.is_action_pressed("menu")):
		return
	get_viewport().set_input_as_handled()
	if counting_done() and not left:
		left = true
		Sound.play("ui_back")
		finish({"go": "title"})


func counting_done() -> bool:
	return _count() >= lines.size()


# ---------- drawing ----------

## Words at sample coordinates and sample font size.
func _text(s: String, x: float, y: float, px: float, colour: Color, align: float = 0.5, weight: int = 800) -> float:
	var h := HORIZONTAL_ALIGNMENT_CENTER
	if align == 0.0:
		h = HORIZONTAL_ALIGNMENT_LEFT
	elif align == 1.0:
		h = HORIZONTAL_ALIGNMENT_RIGHT
	txt(pad, s, Vector2(x, y) * K, px * K, colour, h, weight)
	return text_width(s, px * K, weight)


func _rr(x: float, y: float, w: float, h: float, r: float, fill: Color, edge: Color = Color(0, 0, 0, 0), width: float = 0.0) -> void:
	rr(pad, Rect2(x * K, y * K, w * K, h * K), r * K, fill, edge, width * K)


func _glow_circle(at: Vector2, r: float, colour: Color, spread: float) -> void:
	for i in range(6):
		var q := float(i + 1) / 6.0
		pad.draw_circle(at, r + spread * q, Color(colour, 0.16 * (1.0 - q * 0.8)))


## The night backdrop, darker at the foot. The sample's faint swastika is left out:
## the panels hid most of it, so only stray grey blocks showed (owner's list, 9 Dec).
func _backdrop(bg: Control) -> void:
	var sz := bg.size
	bg.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(sz.x, 0), sz, Vector2(0, sz.y)]),
		PackedColorArray([BG_TOP, BG_TOP, BG_BOTTOM, BG_BOTTOM]))


func _paint() -> void:
	_text(say("end_moksha_claude"), 480, 52, 34, TITLE)
	var who := String(Session.current.get("name", ""))
	_text(say("end_freed_video", {"name": who}), 480, 90, 18, WHITE_TEXT, 0.5, 600)
	# Left: Siddhashila, the cube, the eight lamps.
	_rr(36, 104, 400, 318, 18, PANEL_L, EDGE, 2)
	var mc := Vector2(236, 150) * K
	for i in range(6):
		pad.draw_arc(mc, 30 * K, 0.15 * PI, 0.85 * PI, 32, Color(1, 0.98, 0.75, 0.05), (7 + 5 * (6 - i)) * K, true)
	pad.draw_arc(mc, 30 * K, 0.15 * PI, 0.85 * PI, 32, MARK, 7 * K, true)
	for dx in [-16.0, 0.0, 16.0]:
		var d := Vector2(236 + dx, 197) * K
		_glow_circle(d, 5 * K, MARK, 10 * K)
		pad.draw_circle(d, 5 * K, MARK)
	var cc := Vector2(236, 262 + sin(timer * 2.0) * 5.0) * K
	for i in range(8):
		var g := (8 - i) * 3.5 * K
		var body := Rect2(cc.x - 37 * K - g, cc.y - 31 * K - g, 74 * K + 2 * g, 62 * K + 2 * g)
		rr(pad, body, 16 * K + g, Color(1, 0.99, 0.88, 0.05))
	_rr(76, 322, 320, 32, 16, TRAY)
	for i in range(colours.size()):
		var lp := Vector2(236 + (i - 3.5) * 38, 338) * K
		var col := colours[i]
		_glow_circle(lp, 10 * K, Color("#e6e9ff") if col.get_luminance() < 0.25 else col, 16 * K)
		pad.draw_circle(lp, 10 * K, col)
		pad.draw_circle(lp - Vector2(2.5, 2.5) * K, 3.5 * K, Color(1, 1, 1, 0.75))
		pad.draw_arc(lp, 10 * K, 0, TAU, 32, Color("#fff3c0"), 1.5 * K, true)
	var mode_word := say("mode_standard") if String(end.get("mode", "kid")) == "standard" else say("mode_kid")
	_text(say("end_run_complete_video", {"mode": mode_word}), 236, 378, 16, WHITE_TEXT)
	if end.get("kevalgyan", false):
		_text(say("end_keval_reached_video"), 236, 402, 14, LEMON, 0.5, 700)
	# Right: the score, counted up line by line, then the total.
	_rr(460, 104, 464, 318, 18, PANEL_R, EDGE, 2)
	_text(say("end_score_head_video"), 484, 130, 18, TITLE, 0.0)
	var count := _count()
	var total := 0
	for i in range(lines.size()):
		var q := clampf(count - i, 0.0, 1.0)
		if q <= 0.0:
			continue
		var l: Array = lines[i]
		var a := minf(1.0, q * 3.0)
		# Seven lines 27 apart, as before; with the fight bonus line (owner,
		# 2026-12-22) eight lines share the same height.
		var y := 160.0 + i * (189.0 / float(lines.size()))
		var lw := _text(String(l[0]), 484, y, 16, Color(WHITE_TEXT, a), 0.0, 600)
		var det := String(l[1])
		if det != "":
			# The approved words are longer than the video's; the detail is shown
			# only where it fits beside them.
			var dw := text_width(det, 13 * K, 600)
			if 484 * K + lw + 12 * K < 760 * K - dw:
				_text(det, 760, y, 13, Color(DETAIL, a), 1.0, 600)
		var sh := int(round(int(l[2]) * q))
		total += sh
		_text(str(sh), 900, y, 17, Color(VALUE, a), 1.0)
	pad.draw_rect(Rect2(484 * K, 352 * K, 416 * K, 2 * K), EDGE)
	_text(say("end_total_video"), 484, 374, 20, TITLE, 0.0)
	_text(thousands(total), 900, 374, 26, TITLE, 1.0)
	_text("%s %s" % [say("end_combat_time_claude"), Main.clock_text(int(end["seconds"]))], 484, 402, 14, LILAC_TEXT, 0.0, 700)
	if count >= lines.size() and end.get("new_best_score", false):
		var b := 1.0 + 0.05 * sin(timer * 6.0)
		pad.draw_set_transform(Vector2(820, 132) * K, -0.06, Vector2(b, b))
		rr(pad, Rect2(-86 * K, -16 * K, 172 * K, 32 * K), 16 * K, BADGE)
		txt(pad, say("end_new_best"), Vector2(0, 1) * K, 16 * K, BADGE_TEXT, HORIZONTAL_ALIGNMENT_CENTER, 800)
		pad.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
