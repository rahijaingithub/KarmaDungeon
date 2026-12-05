class_name MapView
extends Control
## The map, drawn flat from the layout and the run (TECHNICAL_DESIGN.md 3.2; not a
## second camera). Small: at the side, about 16% of the width and 31% of the height,
## no legend (REQ-DUN-17, -18). Big: full size with a legend (REQ-DUN-22).
## Combat rooms: bright red dot while the karma is active, faded once defeated; quiz
## rooms green, dimming one stage per move won (REQ-DUN-19 to -21, -25).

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
	var f := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.08, 0.18, 0.88))
	var top := 22.0 if not big else 50.0
	var area := Rect2(Vector2(8, top), size - Vector2(16, top + 8))
	if big:
		area.size.x *= 0.68
	# The map covers x -36..36 and z -58..36 (Siddhashila to the south arm).
	var world := Rect2(Vector2(-36, -58), Vector2(72, 94))
	var s := minf(area.size.x / world.size.x, area.size.y / world.size.y)
	var origin := area.position + (area.size - world.size * s) * 0.5 - world.position * s
	var P := func(v: Vector2) -> Vector2: return origin + v * s
	for r in map.rects:
		var a: Vector2 = P.call(Vector2(float(r["x0"]), float(r["z0"])))
		var b: Vector2 = P.call(Vector2(float(r["x1"]), float(r["z1"])))
		var col := Color("#8f86c9")
		match String(r["kind"]):
			"hall":
				col = Color("#f1e3c4")
			"combat":
				col = Color("#c9b8ef")
			"landing":
				col = Color("#cdbf9f")
		draw_rect(Rect2(a, b - a), col)
	for b in map.bridges:
		draw_line(P.call(b["a"]), P.call(b["b"]), Color("#d9a35a"), maxf(2.0, s * 0.9))
	for d in map.dots:
		var room := int(d["room"])
		var stages := MapState.stages(t, room)
		var dim := MapState.dimmed(room_won, room)
		var light := 1.0 - 0.75 * float(dim) / float(stages)
		draw_circle(P.call(d["centre"]), float(d["r"]) * s, Color(0.2, 0.62, 0.36).lerp(Color("#7dffb0"), light))
	for c in map.combat:
		var faded := MapState.karma_dot(defeated, String(c["karma"])) == "faded"
		draw_circle(P.call(c["centre"]), maxf(3.0, 1.3 * s), Color(1, 0.15, 0.15, 0.3 if faded else 1.0))
	# Siddhashila: three dots and the crescent.
	var sd: Dictionary = map.L["siddhashila"]
	for x in sd["dots_x"]:
		draw_circle(P.call(Vector2(float(x), float(sd["dots_z"]))), float(sd["dot_radius"]) * s, Color("#e9c46a"))
	draw_arc(P.call(Vector2(0, float(sd["crescent_z"]))), float(sd["crescent_radius"]) * s, 0, PI, 24, Color("#e9c46a"), maxf(2.0, s * 1.2))
	# The cube: a small arrow pointing the way it faces.
	var cp: Vector2 = P.call(cube_pos)
	var fwd := Vector2(sin(cube_yaw), cos(cube_yaw))
	var side := Vector2(-fwd.y, fwd.x)
	draw_colored_polygon(PackedVector2Array([cp + fwd * 9, cp - fwd * 5 + side * 6, cp - fwd * 5 - side * 6]), Color("#ffd23f"))
	# North.
	var n := Vector2(size.x - 18, top + 14)
	draw_line(n + Vector2(0, 10), n + Vector2(0, -8), UI.CREAM, 2)
	draw_colored_polygon(PackedVector2Array([n + Vector2(0, -12), n + Vector2(-5, -4), n + Vector2(5, -4)]), UI.CREAM)
	draw_string(f, n + Vector2(-5, 24), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UI.CREAM)
	draw_string(f, Vector2(8, 16), place, HORIZONTAL_ALIGNMENT_LEFT, size.x - 30, 14, UI.GOLD)
	if big:
		_draw_names(P, s)
		_draw_legend(f)


func _draw_names(P: Callable, s: float) -> void:
	var f := ThemeDB.fallback_font
	for c in map.combat:
		draw_string(f, P.call(c["centre"]) + Vector2(-40, -10), String(c["karma"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UI.CREAM)
	for d in map.dots:
		draw_string(f, P.call(d["centre"]) + Vector2(-50, float(d["r"]) * s + 14), String(t.room(int(d["room"]))["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UI.CREAM)
	for arm in map.arms:
		draw_string(f, P.call(map.P(arm, 18.0, -3.0)) + Vector2(-30, 0), String(arm["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UI.GOLD)
	draw_string(f, P.call(Vector2(-4, 0)), "Central Hall", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UI.INK)
	draw_string(f, P.call(Vector2(-6, -50)), "Siddhashila", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UI.GOLD)


func _draw_legend(f: Font) -> void:
	var x := size.x * 0.72
	var y := 80.0
	draw_string(f, Vector2(x, 40), Game.say("map_title_claude"), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UI.GOLD)
	var rows := [
		[Color(1, 0.15, 0.15), "Karma still to defeat"],
		[Color(1, 0.15, 0.15, 0.3), "Karma defeated"],
		[Color("#7dffb0"), "Quiz and puzzle room"],
		[Color(0.2, 0.62, 0.36), "Its moves all won"],
		[Color("#d9a35a"), "Rope bridge"],
		[Color("#ffd23f"), "You"],
	]
	for r in rows:
		draw_circle(Vector2(x + 10, y - 6), 9, r[0])
		draw_string(f, Vector2(x + 28, y), String(r[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UI.CREAM)
		y += 34
