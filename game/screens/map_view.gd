class_name MapView
extends Control
## The map, drawn flat from the layout and the run (TECHNICAL_DESIGN.md 3.2; not a
## second camera). Small: at the side, about 16% of the width and 31% of the height,
## no legend (REQ-DUN-17, -18). Big: full size with a legend (REQ-DUN-22).
## Combat rooms: bright red dot while the karma is active, faded once defeated; quiz
## rooms green, dimming one stage per move won (REQ-DUN-19 to -21, -25).
## The look is the approved video's corner map (DEC-090; sample miniMap() and
## dotLight()): a dark rounded panel, each arm's passage in its own colour,
## Siddhashila's crescent and three dots at the top, north marked top right, and
## the cube as a small blue arrow. Colours measured from the video's frames.

## The sample's map panel is 232 wide; its sizes are drawn in that unit.
const BASE_W := 232.0
const PANEL := Color(11 / 255.0, 19 / 255.0, 44 / 255.0, 0.93)
const HALL := Color("#fffbd9")
const COMBAT := Color("#2a1430")
const BRIDGE := Color("#e6ad5c")
const RED := Color("#ff221b")
const GREEN := Color("#23ff89")
const GREEN_DARK := Color("#06281a")
const GOLD := Color("#ffef6a")
const INK := Color("#fff8e6")
const ARROW := Color("#4f9dff")
const ARROW_EDGE := Color("#081028")
## Each arm's passage colour on the map, in the video (north, east, south, west).
const ARM_COLOUR := {"north": Color("#a6b7fb"), "east": Color("#f0abcc"), "south": Color("#99d8d8"), "west": Color("#f9c5ab")}

var map: LayoutMap
var t: Tables
var big := false
var cube_pos := Vector2.ZERO
var cube_yaw := 0.0
var defeated: Array = []
var room_won: Dictionary = {}
var place := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func refresh(p: Vector2, yaw: float, run: RunState, place_name: String) -> void:
	cube_pos = p
	cube_yaw = yaw
	if run != null:
		defeated = run.defeated
		room_won = run.room_won
	place = place_name
	queue_redraw()


func _draw() -> void:
	if map == null:
		return
	if big:
		_draw_big()
		return
	var k := size.x / BASE_W
	_panel(Rect2(Vector2.ZERO, size), 12.0 * k)
	_draw_map(Rect2(Vector2.ZERO, size), k, false)


## The sample's map, drawn into `box` at k times the sample's size. The world's
## middle sits at the middle of the box, 152 units down (sample: cy = Y + 152).
func _draw_map(box: Rect2, k: float, names: bool) -> void:
	var f := UI.theme().default_font
	var s := 3.1 * k
	var origin := box.position + Vector2(box.size.x * 0.5, 152.0 * k)
	var P := func(v: Vector2) -> Vector2: return origin + v * s
	var clip := box.grow(-2.0 * k)
	for r in map.rects:
		var kind := String(r["kind"])
		if kind == "landing":
			continue
		var a: Vector2 = P.call(Vector2(float(r["x0"]), float(r["z0"])))
		var b: Vector2 = P.call(Vector2(float(r["x1"]), float(r["z1"])))
		var col: Color = ARM_COLOUR.get(String(r["arm"]), HALL)
		if kind == "hall":
			col = HALL
		elif kind == "combat":
			col = COMBAT
		var rect := Rect2(a, b - a).intersection(clip)
		if rect.has_area():
			draw_rect(rect, col)
	for b in map.bridges:
		draw_line(P.call(b["a"]), P.call(b["b"]), BRIDGE, maxf(1.5, 3.0 * k), true)
	for d in map.dots:
		_dot_light(P.call(d["centre"]), float(d["r"]) * s * 1.3, int(d["room"]), k)
	for c in map.combat:
		var at: Vector2 = P.call(c["centre"])
		if MapState.karma_dot(defeated, String(c["karma"])) == "faded":
			draw_circle(at, 5.0 * k, Color(1, 0.43, 0.43, 0.28), true, -1.0, true)
		else:
			draw_circle(at, 8.5 * k, Color(1, 0.24, 0.24, 0.35), true, -1.0, true)
			draw_circle(at, 5.0 * k, RED, true, -1.0, true)
	# Siddhashila, to the north: the crescent and three dots (sample, fixed places).
	var cx := box.position.x + box.size.x * 0.5
	var top := box.position.y
	draw_arc(Vector2(cx, top + 10.0 * k), 13.0 * k, 0.15 * PI, 0.85 * PI, 20, GOLD, 4.0 * k, true)
	for dx in [-9.0, 0.0, 9.0]:
		draw_circle(Vector2(cx + dx * k, top + 36.0 * k), 3.0 * k, GOLD, true, -1.0, true)
	# North, top right.
	var nx := box.end.x - 22.0 * k
	draw_colored_polygon(PackedVector2Array([Vector2(nx, top + 8.0 * k), Vector2(nx + 7.0 * k, top + 22.0 * k), Vector2(nx - 7.0 * k, top + 22.0 * k)]), INK)
	var n_px := int(15.0 * k)
	var nw := f.get_string_size("N", HORIZONTAL_ALIGNMENT_LEFT, -1, n_px).x
	draw_string(f, Vector2(nx - nw * 0.5, top + 33.0 * k + n_px * 0.36), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, n_px, INK)
	if names:
		_draw_names(P, s, k)
	# The cube: a small arrow pointing the way it faces, smaller inside a dot room.
	var fwd := Vector2(sin(cube_yaw), cos(cube_yaw))
	var turn := atan2(fwd.x, -fwd.y)
	var in_dot := String(map.region_info(cube_pos).get("kind", "")) == "dot"
	var sc := k * (0.6 if in_dot else 1.0)
	var pts := PackedVector2Array()
	for q in [Vector2(0, -9), Vector2(6.5, 7), Vector2(0, 3.5), Vector2(-6.5, 7)]:
		pts.append(P.call(cube_pos) + (q as Vector2).rotated(turn) * sc)
	draw_colored_polygon(pts, ARROW)
	pts.append(pts[0])
	draw_polyline(pts, ARROW_EDGE, 2.0 * sc, true)


## A quiz and puzzle room's light: one slice for each move the room gives; a slice
## goes dark for each move won there (REQ-DUN-20, sample dotLight()).
func _dot_light(at: Vector2, radius: float, room: int, k: float) -> void:
	var n := maxi(1, MapState.stages(t, room))
	var won := mini(n, MapState.dimmed(room_won, room))
	if won < n:
		draw_circle(at, radius + 5.0 * k, Color(0.24, 0.81, 0.43, 0.3 * (1.0 - float(won) / n)), true, -1.0, true)
	draw_circle(at, radius, GREEN_DARK, true, -1.0, true)
	for i in range(n):
		var a0 := -PI * 0.5 + i * TAU / n
		var pts := PackedVector2Array([at])
		for j in range(13):
			var a := a0 + TAU / n * j / 12.0
			pts.append(at + Vector2(cos(a), sin(a)) * radius)
		draw_colored_polygon(pts, Color(0.24, 0.81, 0.43, 0.2) if i < won else GREEN)
	for i in range(n):
		var a0 := -PI * 0.5 + i * TAU / n
		draw_line(at, at + Vector2(cos(a0), sin(a0)) * radius, GREEN_DARK, 2.4 * k, true)


func _panel(r: Rect2, radius: float) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.set_corner_radius_all(int(radius))
	sb.anti_aliasing = true
	draw_style_box(sb, r)


## The full-size map: the same map, larger, in a dark panel, with the names and the
## legend underneath (sample: miniMap() without "small", REQ-DUN-22).
func _draw_big() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.09, 0.55))
	var f := UI.theme().default_font
	var title_px := 34
	var legend_h := 16.0
	var avail := Vector2(size.x, size.y - 70.0 - legend_h)
	var k := minf(avail.x / BASE_W, avail.y / 272.0)
	var box := Rect2(Vector2((size.x - BASE_W * k) * 0.5, 60.0), Vector2(BASE_W, 272.0) * k)
	var tw := f.get_string_size(Game.say("map_title_claude"), HORIZONTAL_ALIGNMENT_LEFT, -1, title_px).x
	draw_string(f, Vector2((size.x - tw) * 0.5, 44.0), Game.say("map_title_claude"), HORIZONTAL_ALIGNMENT_LEFT, -1, title_px, Color("#ffe9a8"))
	_panel(box, 12.0 * k)
	_draw_map(box, k, true)
	# The legend, beside the map (sample: Karma, Defeated, Quiz + puzzle).
	var rows := [[RED, "map_karma_video"], [Color(1, 0.43, 0.43, 0.4), "map_defeated_video"], [GREEN, "map_quiz_video"]]
	var px := 20
	var x := box.end.x + 28.0
	var y := box.position.y + box.size.y * 0.5
	for r in rows:
		draw_circle(Vector2(x + 9, y), 9, r[0], true, -1.0, true)
		draw_string(f, Vector2(x + 28, y + 7), Game.say(String(r[1])), HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("#e4e8ff"))
		y += 36.0


## Names on the big map: each karma by its room, each quiz room under its light, each
## arm by its passage, and the place the cube is in.
func _draw_names(P: Callable, _s: float, k: float) -> void:
	var f := UI.theme().default_font
	var px := clampi(int(7.5 * k), 13, 18)
	# The two karma rooms of an arm sit side by side: their names go out to each side.
	for i in range(map.combat.size()):
		var c: Dictionary = map.combat[i]
		var b := Vector2.ZERO
		for arm in map.arms:
			if String(arm["id"]) == String(c["arm"]):
				b = Vector2(float(arm["b"][0]), float(arm["b"][1]))
		var out := b * (-1.0 if i % 2 == 0 else 1.0)
		var at: Vector2 = P.call(c["centre"])
		if absf(out.x) > 0.5:
			var w := f.get_string_size(String(c["karma"]), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			_tag(f, at + Vector2(out.x * (w * 0.5 + 12.0 * k), 0), String(c["karma"]), px, INK)
		else:
			_tag(f, at + Vector2(0, out.y * 11.0 * k), String(c["karma"]), px, INK)
	for d in map.dots:
		_tag(f, P.call(d["centre"]), String(t.room(int(d["room"]))["name"]), px, INK)
	for arm in map.arms:
		_tag(f, P.call(map.P(arm, 22.0, 0.0)), String(arm["name"]), px + 1, Color("#ffe9a8"))
	_tag(f, P.call(Vector2.ZERO), String(map.regions[map.region_at(Vector2.ZERO)].get("name", "")), px, Color("#2b1a00"), Color(0, 0, 0, 0))


## A short name centred on a point, on a small dark tag so it reads over the map.
func _tag(f: Font, at: Vector2, words: String, px: int, colour: Color, back: Color = Color(0.03, 0.06, 0.15, 0.8)) -> void:
	var w := f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var r := Rect2(at + Vector2(-w * 0.5 - 5, -px * 0.75), Vector2(w + 10, px * 1.4))
	if back.a > 0.0:
		var sb := StyleBoxFlat.new()
		sb.bg_color = back
		sb.set_corner_radius_all(6)
		draw_style_box(sb, r)
	draw_string(f, Vector2(at.x - w * 0.5, at.y + px * 0.38), words, HORIZONTAL_ALIGNMENT_LEFT, -1, px, colour)
