class_name FameScreen
extends ScreenBase
## The Hall of Fame (REQ-END-05 to -09): the top ten for kid mode and for standard
## mode, kept on this computer. Each row: the place, the child's cube, the name and
## the score. The new score is marked.
## The look of the approved video (DEC-090): the start screens sample's Hall of Fame
## (prototypes/start_screens/index.html lines 398-408): one list at a time under two
## tabs, the run's own mode first. The video's "Combat time" and "Date" columns are
## left out: the saves keep neither for a best score.

const MEDALS := [Color("#ffd23f"), Color("#d9dce8"), Color("#d08a4a")]
const MARK_FILL := Color(1, 0.824, 0.247, 0.22)

var mode := "kid"
var key := ""
var tab := "kid"
var rows: Array[Dictionary] = []
var pad: Control
var icons: Control
var tabs := {}
var back: Button
var latest: Dictionary = {}


static func make(run_mode: String, profile_id: String) -> FameScreen:
	var s := FameScreen.new()
	s.mode = run_mode
	s.key = profile_id
	return s


func _ready() -> void:
	night_backdrop()
	Sound.play("fame_entry")
	tab = "standard" if mode == "standard" else "kid"
	latest = Session.current.get("latest", {}) if String(Session.current.get("id", "")) == key else {}
	pad = Control.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.draw.connect(_paint)
	place(pad, 0, 0, 960, 540)
	icons = Control.new()
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(icons, 0, 0, 960, 540)
	var i := 0
	for m in ["kid", "standard"]:
		var b := vbutton(say("mode_kid" if m == "kid" else "mode_standard"), func() -> void: _show(m), 18.0, 20.0)
		b.painter = func(x: ScreenBase.Tile) -> void: _paint_tab(x, m)
		b.focus_entered.connect(func() -> void: _show(m))
		place(b, 480 - 230 + i * 236, 76, 224, 40)
		tabs[m] = b
		i += 1
	back = vbutton(say("back"), func() -> void: finish({"go": "next"}), 19.0)
	place(back, 480 - 90, 440, 180, 44)
	for m in tabs:
		(tabs[m] as Button).focus_neighbor_bottom = back.get_path()
	_show(tab)
	back.grab_focus()


## Left and right on Back change the list and keep the highlight on Back, as in the
## video; Esc or B leaves.
func _input(event: InputEvent) -> void:
	if back.has_focus() and (event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")):
		get_viewport().set_input_as_handled()
		_show("standard" if tab == "kid" else "kid")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		Sound.play("ui_back")
		finish({"go": "next"})


func _show(m: String) -> void:
	if m != tab:
		Sound.play("ui_move")
	tab = m
	rows = HallOfFame.build(Session.fame_entries(), tab)
	for c in icons.get_children():
		c.queue_free()
	for r in rows:
		var y := 172.0 + (int(r["place"]) - 1) * 25.0
		var ic := CubeIcon.make(Color(String(r["colour"])), 18 * K / 0.8)
		ic.position = Vector2(232 * K - ic.custom_minimum_size.x * 0.5, (y - 1) * K - ic.custom_minimum_size.y * 0.58)
		icons.add_child(ic)
	for k in tabs:
		(tabs[k] as Button).queue_redraw()
	back.focus_neighbor_top = (tabs[tab] as Button).get_path()
	pad.queue_redraw()


## The sample's tab: cream with a gold edge when its list is shown.
func _paint_tab(b: ScreenBase.Tile, m: String) -> void:
	var on := m == tab
	var r := Rect2(Vector2.ZERO, b.size)
	ScreenBase.rr(b, r, b.radius, C_PAPER if on else C_PANEL, C_FOCUS if on else C_EDGE, (4.0 if on else 2.0) * K)
	if b.lit():
		ScreenBase.rr(b, r.grow(3 * K), b.radius + 3 * K, Color(0, 0, 0, 0), C_FOCUS, 2.0 * K)
	ScreenBase.txt(b, b.caption, b.size * 0.5 + Vector2(0, 1), b.font_px, C_INK if on else C_SOFT, HORIZONTAL_ALIGNMENT_CENTER, 800)


# ---------- drawing ----------

func _text(s: String, x: float, y: float, px: float, colour: Color, align: int = HORIZONTAL_ALIGNMENT_CENTER, weight: int = 800) -> void:
	ScreenBase.txt(pad, s, Vector2(x, y) * K, px * K, colour, align, weight)


func _paint() -> void:
	_text(say("fame_title_claude"), 480, 52, 34, C_GOLD)
	ScreenBase.rr(pad, Rect2(Vector2(130, 128) * K, Vector2(700, 300) * K), 16 * K, C_TOP, C_EDGE, 2 * K)
	_text(say("fame_rank_video"), 170, 146, 12, C_DIM)
	_text(say("fame_player_video"), 290, 146, 12, C_DIM, HORIZONTAL_ALIGNMENT_LEFT)
	_text(say("fame_score_video"), 760, 146, 12, C_DIM)
	for r in rows:
		var i := int(r["place"]) - 1
		var y := 172.0 + i * 25.0
		var mine: bool = tab == mode and r["key"] == key
		if mine:
			ScreenBase.rr(pad, Rect2(Vector2(140, y - 12) * K, Vector2(680, 24) * K), 8 * K, MARK_FILL, C_FOCUS, 2 * K)
			var real_best: bool = latest.get("new_best", false) == true
			if real_best and String(latest.get("mode", "")) == tab and int(latest.get("score", -1)) == int(r["score"]):
				_text(say("fame_new_video"), 560, y + 1, 12, C_FOCUS)
		if i < 3:
			pad.draw_circle(Vector2(170, y) * K, 10 * K, MEDALS[i])
			_text(str(i + 1), 170, y + 1, 12, C_INK)
		else:
			_text(str(i + 1), 170, y + 1, 14, C_SOFT, HORIZONTAL_ALIGNMENT_CENTER, 700)
		_text(String(r["name"]), 290, y + 1, 15, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
		_text(EndScreen.thousands(int(r["score"])), 760, y + 1, 15, C_CREAM)
