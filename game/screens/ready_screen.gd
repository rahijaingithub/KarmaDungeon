class_name ReadyScreen
extends ScreenBase
## "Ready" before play; a child with a saved run gets "Continue" (REQ-START-22), and
## may start again from zero (REQ-START-23; REQ-SAVE-05, -06).
## With a saved run it is drawn like "Welcome back" in the approved video (start
## screens sample, 'continue'): the dungeon map on the left (red dots: karmas still
## active, faded: defeated, green: quiz and puzzle rooms, gold: where the run was
## saved), the run on the right with its counts and lamps, a big Continue button and
## a small start-again button.

var confirm: Control
var map: LayoutMap
var defeated: Array = []
var here := Vector2.ZERO
var tint := Color("#6fb8ff")
var art: Control
var time := 0.0


func _ready() -> void:
	night_backdrop()
	var p: Dictionary = Session.current
	tint = Color(String(p.get("colour", "#6fb8ff")))
	var first: Button = null
	if Session.has_run():
		var r := Session.run
		defeated = r.defeated
		map = LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
		# A place that is not two numbers is left out: the card then shows the Central
		# Hall (save test, 9 Dec: {"x": "a", "z": null} stopped Welcome back opening).
		if SaveRead.is_number(r.position.get("x", null)) and SaveRead.is_number(r.position.get("z", null)):
			here = Vector2(float(r.position["x"]), float(r.position["z"]))
		heading(say("welcome_back_video", {"name": String(p.get("name", ""))}))
		art = Control.new()
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.draw.connect(paint_run.bind(r))
		place(art, 0, 0, 960, 540)
		var c := vbutton(say("continue"), func() -> void: finish({"go": "continue"}), 30.0, 14.0)
		place(c, 520, 296, 396, 72)
		var again := vbutton(say("restart_claude"), ask_restart, 14.0, 10.0)
		place(again, 730, 384, 186, 36)
		var esc := UI.label(say("back_players_video"), int(13 * K), C_DIM)
		esc.add_theme_font_override("font", weight_font(600))
		esc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		place(esc, 520, 392, 200, 20)
		# Right or down from Continue reaches "Start again"; left or up goes back.
		c.focus_neighbor_right = c.get_path_to(again)
		c.focus_neighbor_bottom = c.get_path_to(again)
		again.focus_neighbor_left = again.get_path_to(c)
		again.focus_neighbor_top = again.get_path_to(c)
		first = c
	else:
		heading(say("ready_name_video", {"name": String(p.get("name", ""))}))
		var icon := CubeIcon.make(tint, 150 * K / 0.8)
		icon.calm = true
		place(icon, 480 - 150 / 1.6, 220 - 150 * 0.58 / 0.8, 150 / 0.8, 150 / 0.8)
		var b := vbutton(say("ready"), func() -> void: finish({"go": "new_run"}))
		place(b, 480 - 150, 396, 300, 54)
		first = b
	back_button(func() -> void: finish({"go": "back"}))
	first.grab_focus()


func _process(delta: float) -> void:
	time += delta
	if art != null:
		art.queue_redraw()


func paint_run(r: RunState) -> void:
	# The map panel.
	rr(art, Rect2(Vector2(44, 84) * K, Vector2(452, 366) * K), 16 * K, C_TOP, C_EDGE, 2 * K)
	dungeon_map(Vector2(270, 270) * K, 3.4 * K)
	var n := Vector2(462, 92) * K
	art.draw_colored_polygon(PackedVector2Array([n, n + Vector2(6, 14) * K, n + Vector2(-6, 14) * K]), C_CREAM)
	txt(art, say("north_video"), Vector2(462, 118) * K, 16 * K, C_CREAM, HORIZONTAL_ALIGNMENT_CENTER, 800)
	var legend := [[Color("#ff463c"), "legend_active_video"], [Color(1, 0.275, 0.235, 0.3), "legend_defeated_video"],
		[Color("#3fbf6a"), "legend_room_video"], [C_FOCUS, "legend_here_video"]]
	for i in range(legend.size()):
		var at := Vector2(96 + (i % 2) * 200, 410 + int(i / 2.0) * 20) * K
		art.draw_circle(at, 6 * K, legend[i][0])
		txt(art, say(String(legend[i][1])), at + Vector2(14 * K, 1), 12 * K, C_SOFT, HORIZONTAL_ALIGNMENT_LEFT, 600)
	# The run panel.
	rr(art, Rect2(Vector2(520, 84) * K, Vector2(396, 196) * K), 16 * K, C_PANEL, C_EDGE, 2 * K)
	CubeIcon.draw_cube(art, Vector2(566, 124) * K, 50 * K, tint)
	var place_name := map.region_name(here)
	if place_name == "":
		place_name = map.region_name(Vector2.ZERO)
	var mode := say("mode_kid" if r.mode == "kid" else "mode_standard")
	# The line wraps inside the panel (it ran past the edge with the wider letters).
	var saved := ScreenBase.wrap_words(say("run_saved_video", {"mode": mode, "place": place_name}), 15 * K, 700, (900 - 602) * K)
	for i in range(saved.size()):
		var ly := 124.0 + (i - (saved.size() - 1) * 0.5) * 19.0
		txt(art, saved[i], Vector2(602, ly) * K, 15 * K, C_LILAC, HORIZONTAL_ALIGNMENT_LEFT, 700)
	var crossed := 0
	for b in r.bridges.values():
		if bool((b as Dictionary).get("crossed", false)):
			crossed += 1
	var rows := [
		["stat_karmas_video", say("of_video", {"n": r.defeated.size(), "of": t.karmas.size()})],
		["stat_score_video", str(r.score())],
		["stat_moves_video", say("of_video", {"n": r.held.size(), "of": t.move_order.size()})],
		["stat_bridges_video", say("of_video", {"n": crossed, "of": map.bridges.size()})],
	]
	for i in range(rows.size()):
		var y := (164 + i * 24) * K
		txt(art, say(String(rows[i][0])), Vector2(544 * K, y), 16 * K, C_SOFT, HORIZONTAL_ALIGNMENT_LEFT, 600)
		txt(art, String(rows[i][1]), Vector2(892 * K, y), 17 * K, C_CREAM, HORIZONTAL_ALIGNMENT_RIGHT, 800)
	rr(art, Rect2(Vector2(540, 246) * K, Vector2(356, 26) * K), 13 * K, C_WELL)
	lamp_row(art, t, 718 * K, 259 * K, 8 * K, 40 * K, defeated)


## The dungeon seen from above, north at the top (sample dungeonMap()). Units are
## the layout's own; k is pixels per unit.
func dungeon_map(o: Vector2, k: float) -> void:
	var arms: Array = map.arms
	var gold := Color("#e9c46a")
	art.draw_arc(o + Vector2(0, -44 * k), 9 * k, 0.15 * PI, 0.85 * PI, 24, gold, 5 * K, true)
	txt(art, say("siddhashila_video"), o + Vector2(0, -44 * k - 6 * K), 11 * K, gold, HORIZONTAL_ALIGNMENT_CENTER, 700)
	for arm in arms:
		var a: Dictionary = arm
		_box(o, k, a, 5, 33, -1.5, 1.5, Color("#3a4070"))
		_box(o, k, a, 30, 33, -1.5, 33, Color("#3a4070"))
		for seg in [[1.5, 15.5, 9.9, 15.5], [16.6, 13, 24.5, 13], [16.6, 18, 24.5, 18]]:
			art.draw_line(_p(o, k, a, seg[0], seg[1]), _p(o, k, a, seg[2], seg[3]), Color("#c79a5a"), 2 * K, true)
		var pair := t.karmas_of_arm(String(a["id"]))
		for kk in range(2):
			var vc := [11.5, 19.5][kk] as float
			_box(o, k, a, 24.5, 30, vc - 3.25, vc + 3.25, C_BTN)
			var c := _p(o, k, a, 27.25, vc)
			var dn := kk < pair.size() and defeated.has(pair[kk])
			art.draw_circle(c, 6 * K, Color(1, 0.275, 0.235, 0.25) if dn else Color("#ff463c"))
			if not dn:
				art.draw_arc(c, 6 * K, 0, TAU, 24, Color.WHITE, 1.5 * K, true)
		art.draw_circle(_p(o, k, a, 13.5, 15.5), 3.6 * k, Color("#3fbf6a"))
	art.draw_rect(Rect2(o - Vector2(5, 5) * k, Vector2(10, 10) * k), Color("#f1e3c4"))
	var m := o + here * k
	var b := sin(time * 5.0) * 1.5 * K
	var tri := PackedVector2Array([m + Vector2(0, -9 * K - b), m + Vector2(7, 6) * K, m + Vector2(-7, 6) * K])
	art.draw_colored_polygon(tri, C_FOCUS)
	tri.append(tri[0])
	art.draw_polyline(tri, C_INK, 2 * K, true)


func _p(o: Vector2, k: float, a: Dictionary, u: float, v: float) -> Vector2:
	var d: Array = a["d"]
	var bb: Array = a["b"]
	return o + Vector2(float(d[0]) * u + float(bb[0]) * v, float(d[1]) * u + float(bb[1]) * v) * k


func _box(o: Vector2, k: float, a: Dictionary, u0: float, u1: float, v0: float, v1: float, fill: Color) -> void:
	var p := _p(o, k, a, u0, v0)
	var q := _p(o, k, a, u1, v1)
	art.draw_rect(Rect2(Vector2(minf(p.x, q.x), minf(p.y, q.y)), (p - q).abs()), fill)


func ask_restart() -> void:
	confirm = Dialogs.confirm(self, say("restart_ask"), say("restart_yes"), say("restart_no"),
		func() -> void:
			Session.drop_run()
			finish({"go": "new_run"}),
		func() -> void: pass)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back") and (confirm == null or not is_instance_valid(confirm)):
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
