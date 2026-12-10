class_name ProfilesScreen
extends ScreenBase
## Pick your character, or make a new one (REQ-START-08, -09, -10). A scrolling row
## of cards with a search bar; works with 20 to 30 players. Removing a player needs
## the button held for 20 seconds.
## Drawn like "Who is playing?" in the approved video (start screens sample,
## 'profiles'): tall cards with the cube, the name, eight lamps (lit for the karmas
## defeated in the saved run), the run line and the best score and time per mode.
## The game keeps its small "hold to remove" button under each card; while it is
## held, the card turns red with the ring, as in the video.

const CW := 214.0
const CH := 282.0
const GAP := 16.0
const CARDS_Y := 136.0

var search: LineEdit
var row: HBoxContainer
var scroll: ScrollContainer
var holding: Dictionary = {}   # {id, ring, card}
var pill_info: Dictionary = {}  # remove button -> {id, card}
var lens: Control
var no_match: Label
var focus_index := 0
var follow := false
var scroll_x := 0.0


func _ready() -> void:
	night_backdrop()
	heading(say("profiles_title_claude"))
	back_button(func() -> void: finish({"go": "back"}))
	search = LineEdit.new()
	search.placeholder_text = say("search_claude")
	search.add_theme_font_override("font", weight_font(600))
	search.add_theme_font_size_override("font_size", int(17 * K))
	search.text_changed.connect(func(_s: String) -> void: fill())
	search.focus_entered.connect(func() -> void: style_search(true))
	search.focus_exited.connect(func() -> void: style_search(false))
	search.mouse_entered.connect(search.grab_focus)
	type_on_focus(search)
	place(search, 270, 78, 420, 44)
	lens = Control.new()
	lens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lens.draw.connect(draw_lens)
	place(lens, 270, 78, 44, 44)
	style_search(false)
	scroll = ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.follow_focus = false
	place(scroll, 0, CARDS_Y - 8, 960, CH + 8 + 4 + 26 + 6)
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", int(24 * K))
	pad.add_theme_constant_override("margin_right", int(24 * K))
	pad.add_theme_constant_override("margin_top", int(8 * K))
	scroll.add_child(pad)
	row = UI.hbox(int(GAP * K))
	pad.add_child(row)
	var over := Control.new()
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.draw.connect(func() -> void: draw_scroll_marks(over))
	place(over, 0, 0, 960, 540)
	for side in [-1, 1]:
		var arrow := Control.new()
		arrow.mouse_filter = Control.MOUSE_FILTER_STOP
		var dir := int(side)
		arrow.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				step_cards(dir))
		place(arrow, 2.0 if dir < 0 else 918.0, CARDS_Y + CH * 0.5 - 20, 40, 40)
	scroll.get_h_scroll_bar().changed.connect(over.queue_redraw)
	scroll.get_h_scroll_bar().value_changed.connect(func(_v: float) -> void: over.queue_redraw())
	if not Session.bad_files.is_empty():
		line_at(say("cannot_open_profile_claude"), 500.0, 15.0, Color("#ffb3b3"))
	hints(478.0)
	# Said when a search finds nobody, in the empty space beside "New player".
	no_match = UI.label("", int(18 * K), C_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	no_match.add_theme_font_override("font", weight_font(700))
	no_match.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	no_match.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(no_match, 24 + CW + GAP, CARDS_Y, 960 - 48 - CW - GAP, CH)
	search.gui_input.connect(search_key)
	fill()
	focus_start()


## The highlight starts on the child who played last, so Enter opens their own card;
## "New player" is first only when there is nobody yet.
func focus_start() -> void:
	var i := ProfilesScreen.start_index(Session.profiles, Names.search(names_list(), search.text), SaveStore.last_player())
	focus_index = i
	follow = true
	(row.get_child(i).get_child(0) as Control).grab_focus()


func names_list() -> Array:
	var out := []
	for p in Session.profiles:
		out.append(p["name"])
	return out


## Which card of the row to highlight first: 0 is "New player", then the players
## shown, in order. The last player if shown, else the first player, else New player.
static func start_index(profiles: Array, shown: Array, last_id: String) -> int:
	var n := 0
	var first := 0
	for p in profiles:
		if not shown.has(p["name"]):
			continue
		n += 1
		if first == 0:
			first = n
		if String(p["id"]) == last_id:
			return n
	return first


## Esc in the search bar clears the word; with nothing typed it goes down to the cards.
func search_key(event: InputEvent) -> void:
	# Down (arrow or D-pad, not the S key, which may be part of a name) goes to the cards.
	if event.is_action_pressed("ui_down"):
		search.accept_event()
		focus_start()
		return
	if not event.is_action_pressed("back"):
		return
	search.accept_event()
	if search.text != "":
		search.text = ""
		fill()
		style_search(true)
	else:
		focus_start()


## The search bar: dark with a thin edge; cream with a gold edge while typing.
func style_search(on: bool) -> void:
	var sb := UI.box(C_PAPER if on else C_PANEL, C_FOCUS if on else C_EDGE, int((4.0 if on else 2.0) * K), int(22 * K))
	sb.content_margin_left = 54 * K
	sb.content_margin_right = 20 * K
	search.add_theme_stylebox_override("normal", sb)
	search.add_theme_stylebox_override("read_only", sb)
	search.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	# Cream words on the dark bar once the child moves away, so the word that filters
	# the cards stays readable (it was dark on dark).
	search.add_theme_color_override("font_color", C_INK if on else C_CREAM)
	search.add_theme_color_override("caret_color", C_INK)
	search.add_theme_color_override("font_placeholder_color", Color("#8a6a3a") if on else C_DIM)
	search.add_theme_font_override("font", weight_font(800) if search.text != "" else weight_font(600))
	search.add_theme_font_size_override("font_size", int((20 if search.text != "" else 17) * K))
	if lens != null:
		lens.queue_redraw()


func draw_lens() -> void:
	var on := search.has_focus()
	var col := C_INK if on else C_DIM
	var c := Vector2(28, 20) * K
	lens.draw_arc(c, 8 * K, 0, TAU, 24, col, 3 * K, true)
	lens.draw_line(c + Vector2(6, 6) * K, c + Vector2(13, 13) * K, col, 3 * K, true)


## The arrows at the sides while more cards are hidden, and the bar under the row.
func draw_scroll_marks(over: Control) -> void:
	var bar := scroll.get_h_scroll_bar()
	var full := bar.max_value
	var view := bar.page
	var max_s := maxf(0.0, full - view)
	if max_s <= 1.0:
		return
	var v := bar.value
	var cy := (CARDS_Y + CH * 0.5) * K
	for dir in [-1, 1]:
		var want := v > 4.0 if dir < 0 else v < max_s - 4.0
		if not want:
			continue
		var c := Vector2((22.0 if dir < 0 else 938.0) * K, cy)
		over.draw_circle(c, 20 * K, Color(0.051, 0.063, 0.125, 0.85))
		over.draw_arc(c, 20 * K, 0, TAU, 32, C_FOCUS, 2 * K, true)
		var s := 6.0 * K
		var pts := PackedVector2Array([c + Vector2(-s * 0.4 * dir, -s), c + Vector2(s * 0.6 * dir, 0), c + Vector2(-s * 0.4 * dir, s)])
		over.draw_polyline(pts, C_FOCUS, 3.5 * K, true)
	var y := (CARDS_Y + CH + 4 + 26 + 10) * K
	var x0 := (480 - 200) * K
	var w := 400 * K
	rr(over, Rect2(x0, y, w, 6 * K), 3 * K, C_PANEL)
	var tw := w * view / maxf(1.0, full)
	rr(over, Rect2(x0 + (w - tw) * (v / max_s), y, tw, 6 * K), 3 * K, C_DIM)


func fill() -> void:
	stop_hold()
	pill_info.clear()
	for c in row.get_children():
		row.remove_child(c)
		c.queue_free()
	style_search(search.has_focus())
	var newp := Tile.new()
	newp.caption = say("new_player_claude")
	newp.painter = paint_new
	newp.custom_minimum_size = Vector2(CW, CH) * K
	newp.pressed.connect(func() -> void:
		Sound.play("ui_confirm")
		finish({"go": "new"}))
	var first := UI.vbox(int(4 * K))
	first.add_child(newp)
	row.add_child(first)
	var shown := Names.search(names_list(), search.text)
	for p in Session.profiles:
		if shown.has(p["name"]):
			row.add_child(card(p))
	if no_match != null:
		no_match.text = ProfilesScreen.no_match_line(t, search.text, shown.size())
	for i in range(row.get_child_count()):
		for c in row.get_child(i).get_children():
			(c as Control).focus_entered.connect(func() -> void:
				focus_index = i
				follow = true)
	scroll_x = float(scroll.scroll_horizontal)


func card(p: Dictionary) -> Control:
	var box := UI.vbox(int(4 * K))
	var b := Tile.new()
	b.custom_minimum_size = Vector2(CW, CH) * K
	var id := String(p["id"])
	b.pressed.connect(func() -> void:
		Sound.play("ui_confirm")
		finish({"go": "chosen", "id": id}))
	var info := {"name": String(p["name"]), "colour": Color(String(p["colour"])), "defeated": [], "run": say("card_no_run_claude"), "id": id}
	var run = p.get("run")
	if run is Dictionary and not bool(run.get("finished", false)):
		var r := RunState.from_dict(t, run)
		info["run"] = say("card_run_claude", {"n": r.defeated.size(), "score": r.score()})
		info["defeated"] = r.defeated
	elif p.get("latest") is Dictionary:
		# Moksha reached and no new run yet: the card says so and all eight lamps are lit
		# (the ending plan: "the child's profile is marked complete").
		info["run"] = ProfilesScreen.complete_line(t, String((p["latest"] as Dictionary).get("mode", "kid")))
		info["defeated"] = ProfilesScreen.all_karmas(t)
		info["done"] = true
	var best: Dictionary = p.get("best", {})
	for mode in ["kid", "standard"]:
		var m: Dictionary = best.get(mode, {})
		info[mode] = [thousands(int(m["score"])), Main.clock_text(int(m.get("seconds", 0)))] if m.has("score") else ["–", "–"]
	b.data = info
	b.painter = paint_card
	box.add_child(b)
	var rm := Tile.new()
	rm.caption = say("remove_hold_claude")
	rm.painter = paint_pill
	rm.custom_minimum_size = Vector2(CW, 26) * K
	rm.button_down.connect(func() -> void: start_hold(rm))
	rm.button_up.connect(stop_hold)
	rm.focus_exited.connect(stop_hold)
	pill_info[rm] = {"id": id, "card": b}
	box.add_child(rm)
	return box


## "Kid mode run complete" (the end page's own words, from the video).
static func complete_line(tables: Tables, mode: String) -> String:
	return tables.say("end_run_complete_video", {"mode": tables.say("mode_standard" if mode == "standard" else "mode_kid")})


## The words beside "New player" when a search finds nobody; "" otherwise.
static func no_match_line(tables: Tables, typed: String, found: int) -> String:
	if typed.strip_edges() == "" or found > 0:
		return ""
	return tables.say("search_none_claude", {"name": typed.strip_edges()})


## A name on a card, in one line if it fits the card's width, else two lines at the
## middle (a space nearest the middle if there is one). The letters keep their size.
static func name_lines(player_name: String, px: float, max_w: float) -> PackedStringArray:
	if text_width(player_name, px, 800) <= max_w:
		return PackedStringArray([player_name])
	var mid := player_name.length() / 2.0
	var cut := int(ceil(mid))
	var best := -1.0
	for i in range(1, player_name.length()):
		if player_name.substr(i, 1) == " " and (best < 0.0 or absf(i - mid) < absf(best - mid)):
			best = i
	if best > 0.0:
		return PackedStringArray([player_name.substr(0, int(best)).strip_edges(), player_name.substr(int(best)).strip_edges()])
	return PackedStringArray([player_name.substr(0, cut), player_name.substr(cut)])


static func all_karmas(tables: Tables) -> Array:
	var out := []
	for k in tables.karmas:
		out.append(String(k["name"]))
	return out


static func thousands(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


## The box of a card: dark with a thin edge, cream with a gold edge when highlighted.
func card_box(b: Tile) -> bool:
	var f := b.lit()
	var k := b.press * 4 * K if f else 0.0
	rr(b, Rect2(-k, -k, b.size.x + 2 * k, b.size.y + 2 * k), 16 * K, C_PAPER if f else C_PANEL, C_FOCUS if f else C_EDGE, (5.0 if f else 2.0) * K)
	return f


func paint_new(b: Tile) -> void:
	var f := card_box(b)
	var cx := b.size.x * 0.5
	var c := Vector2(cx, 110 * K)
	var col := C_INK if f else C_DIM
	b.draw_line(c - Vector2(27 * K, 0), c + Vector2(27 * K, 0), col, 2.5 * K)
	b.draw_line(c - Vector2(0, 27 * K), c + Vector2(0, 27 * K), col, 2.5 * K)
	txt(b, b.caption, Vector2(cx, 196 * K), 22 * K, C_INK if f else C_SOFT, HORIZONTAL_ALIGNMENT_CENTER, 700)


func paint_card(b: Tile) -> void:
	var f := card_box(b)
	var info: Dictionary = b.data
	var w := b.size.x
	var cx := w * 0.5
	var ink := C_INK if f else C_SOFT
	# A name too wide for the card (12 wide letters) takes two lines; the cube is
	# drawn a little smaller and higher to make room. Letters keep their size.
	var names := ProfilesScreen.name_lines(String(info["name"]), 25 * K, w - 20 * K)
	var name_col := C_INK if f else C_CREAM
	if names.size() == 1:
		CubeIcon.draw_cube(b, Vector2(cx, 62 * K), 76 * K, info["colour"])
		txt(b, names[0], Vector2(cx, 124 * K), 25 * K, name_col, HORIZONTAL_ALIGNMENT_CENTER, 800)
	else:
		CubeIcon.draw_cube(b, Vector2(cx, 50 * K), 60 * K, info["colour"])
		txt(b, names[0], Vector2(cx, 100 * K), 25 * K, name_col, HORIZONTAL_ALIGNMENT_CENTER, 800)
		txt(b, names[1], Vector2(cx, 126 * K), 25 * K, name_col, HORIZONTAL_ALIGNMENT_CENTER, 800)
	rr(b, Rect2(12 * K, 143 * K, w - 24 * K, 30 * K), 15 * K, C_WELL)
	lamp_row(b, t, cx, 158 * K, 8 * K, 22 * K, info["defeated"])
	var run_col := (C_INK2 if f else C_LILAC) if not info.get("done", false) else (Color("#8a5a00") if f else C_GOLD)
	txt(b, String(info["run"]), Vector2(cx, 190 * K), 12 * K, run_col, HORIZONTAL_ALIGNMENT_CENTER, 800 if info.get("done", false) else 700)
	b.draw_rect(Rect2(14 * K, 205 * K, w - 28 * K, 1.5 * K), Color(0.227, 0.141, 0.031, 0.25) if f else C_EDGE)
	var head := C_INK2 if f else C_DIM
	txt(b, say("best_score_video"), Vector2(w - 74 * K, 220 * K), 11 * K, head, HORIZONTAL_ALIGNMENT_RIGHT, 700)
	txt(b, say("best_time_video"), Vector2(w - 14 * K, 220 * K), 11 * K, head, HORIZONTAL_ALIGNMENT_RIGHT, 700)
	var rows := [[say("mode_kid"), info["kid"]], [say("card_standard_claude"), info["standard"]]]
	for n in range(rows.size()):
		var ly := (244 + n * 24) * K
		var v: Array = rows[n][1]
		txt(b, String(rows[n][0]), Vector2(14 * K, ly), 13 * K, ink, HORIZONTAL_ALIGNMENT_LEFT, 700)
		txt(b, String(v[0]), Vector2(w - 74 * K, ly), 14 * K, ink, HORIZONTAL_ALIGNMENT_RIGHT, 800)
		txt(b, String(v[1]), Vector2(w - 14 * K, ly), 14 * K, ink, HORIZONTAL_ALIGNMENT_RIGHT, 800)
	if holding.get("card") == b:
		# Held: the card turns red with the ring and says what will happen.
		rr(b, Rect2(Vector2.ZERO, b.size), 16 * K, Color(0.431, 0.086, 0.086, 0.94), C_FOCUS if f else Color(0, 0, 0, 0), 5.0 * K)
		txt(b, say("hold_keep_video"), Vector2(cx, 196 * K), 15 * K, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 700)
		txt(b, say("hold_remove_video", {"name": info["name"]}), Vector2(cx, 216 * K), 15 * K, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 700)
		txt(b, say("hold_cancel_video"), Vector2(cx, 246 * K), 13 * K, Color("#ffd9d2"), HORIZONTAL_ALIGNMENT_CENTER, 600)


## The small remove button under a card.
func paint_pill(b: Tile) -> void:
	var f := b.lit()
	rr(b, Rect2(Vector2.ZERO, b.size), 13 * K, C_PAPER if f else Color(0, 0, 0, 0), C_FOCUS if f else C_EDGE, (3.0 if f else 1.5) * K)
	txt(b, b.caption, b.size * 0.5 + Vector2(0, 1), 12 * K, C_INK if f else C_DIM, HORIZONTAL_ALIGNMENT_CENTER, 700)


## Keeps the highlighted card in view, gliding like the sample (a fifth of the way
## each frame at 60 frames a second), with a margin at each side.
func _process(delta: float) -> void:
	if not follow:
		scroll_x = float(scroll.scroll_horizontal)
		return
	var bar := scroll.get_h_scroll_bar()
	var max_s := maxf(0.0, bar.max_value - bar.page)
	# A margin as wide as the side arrows, so the highlighted card never sits under
	# one (save test, 9 Dec: the right arrow covered the last card's rings).
	var edge := 22.0 * K
	var view := (960.0 - 48.0) * K - edge
	var fx := focus_index * (CW + GAP) * K
	var want := minf(max_s, maxf(0.0, maxf(minf(scroll_x, fx - edge), fx + CW * K - view)))
	scroll_x += (want - scroll_x) * (1.0 - pow(0.8, delta * 60.0))
	if absf(want - scroll_x) < 0.5:
		scroll_x = want
		follow = false
	scroll.scroll_horizontal = int(round(scroll_x))


## The side arrows move the highlight one card along.
func step_cards(dir: int) -> void:
	var i := clampi(focus_index + dir, 0, row.get_child_count() - 1)
	(row.get_child(i).get_child(0) as Control).grab_focus()


func start_hold(b: Tile) -> void:
	stop_hold()
	if not pill_info.has(b):
		return
	var id := String(pill_info[b]["id"])
	var c: Tile = pill_info[b]["card"]
	var ring := Ring.new()
	ring.plain = true
	ring.colour = C_RED
	ring.custom_minimum_size = Vector2(92, 92) * K
	ring.size = ring.custom_minimum_size
	ring.position = Vector2(CW * 0.5 - 46, 120 - 46) * K
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(ring)
	ring.start(float(t.timers["remove_hold_seconds"]))
	ring.finished.connect(func() -> void:
		Session.remove_player(id)
		holding = {}
		fill()
		(row.get_child(0).get_child(0) as Control).grab_focus())
	holding = {"id": id, "ring": ring, "card": c}
	c.queue_redraw()
	Sound.play("ui_hold")


## Leaving the page while a remove button is held stops its tone too.
func _exit_tree() -> void:
	if not holding.is_empty():
		Sound.stop("ui_hold")


func stop_hold() -> void:
	# The rising tone stops when the button is let go (Sound §5); it was 20 seconds
	# long and played on to the end, one more on top for every press (sound test, 9 Dec).
	Sound.stop("ui_hold")
	if holding.has("ring") and is_instance_valid(holding["ring"]):
		(holding["ring"] as Ring).stop()
		(holding["ring"] as Node).queue_free()
	if holding.has("card") and is_instance_valid(holding["card"]):
		(holding["card"] as Control).queue_redraw()
	holding = {}


func _unhandled_input(event: InputEvent) -> void:
	# A letter typed while a card is highlighted goes into the search bar, as the
	# video shows a child typing a name to find it.
	var ch := typed_letter(event)
	if ch != "" and not search.is_editing() and holding.is_empty():
		get_viewport().set_input_as_handled()
		search.grab_focus()
		if not search.is_editing():
			search.edit()
		search.caret_column = search.text.length()
		search.insert_text_at_caret(ch)
		fill()
		return
	if event.is_action_pressed("back") and not search.has_focus():
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
	# A controller holds A on the remove button.
	var f := get_viewport().gui_get_focus_owner()
	if f is Tile and pill_info.has(f):
		if event.is_action_pressed("choose"):
			(f as Button).button_down.emit()
		elif event.is_action_released("choose"):
			stop_hold()
