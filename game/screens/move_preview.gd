class_name MovePreview
extends Control
## A short preview of a move: the move's name, its group and its one line, with the
## child's cube doing a small version of the move, drawn flat (REQ-START-16,
## REQ-MOVE-05). The full 3D look of each move is in the fight.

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


func _draw() -> void:
	if move == "":
		return
	var f := ThemeDB.fallback_font
	var shed := t.is_shedding(move)
	var col := UI.SHED if shed else UI.SHIELD
	var x0 := 200.0
	draw_string(f, Vector2(x0, 50), move, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UI.GOLD)
	draw_string(f, Vector2(x0, 84), t.say("shedding_moves" if shed else "shielding_moves"), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, col.lightened(0.35))
	draw_multiline_string(f, Vector2(x0, 118), String(t.moves[move]["line"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - x0 - 10, 20, -1, UI.CREAM)
	# The little cube acting the move out, looping every 1.6 seconds.
	var p := fmod(time, 1.6) / 1.6
	var base := Vector2(90, 150)
	var off := Vector2.ZERO
	var sc := Vector2.ONE
	var tint := Color(String(Session.current.get("colour", "#6fb8ff")))
	match move:
		"Push", "Dash":
			off.x = sin(p * PI) * (30.0 if move == "Push" else 50.0)
		"Stomp", "Hop Away":
			off.y = -sin(p * PI) * 50.0
		"Jelly":
			sc = Vector2(1.0 + 0.15 * sin(p * TAU * 2.0), 1.0 - 0.15 * sin(p * TAU * 2.0))
			tint.a = 0.6
		"Heal":
			tint = tint.lerp(Color("#fff3b0"), 0.5 + 0.5 * sin(p * TAU))
		"Rock":
			tint = Color("#8f8478")
		"Anchor":
			tint = Color("#8a4b2a")
		"Fog":
			tint.a = 0.35 + 0.3 * cos(p * TAU)
		"Shape-Shift":
			sc = Vector2(1.4, 0.6) if p < 0.5 else Vector2(0.65, 1.35)
		"Big Press":
			sc = Vector2.ONE * (1.0 + 0.5 * sin(p * PI))
		"Hot and Cold":
			tint = Color("#ff7a4a") if p < 0.5 else Color("#9fdcff")
		"Sticky":
			tint = Color("#c7e86b")
		"Cover":
			tint = tint.darkened(0.4 * sin(p * PI))
	var s := 70.0
	var r := Rect2(base + off - Vector2(s * sc.x / 2, s * sc.y), Vector2(s * sc.x, s * sc.y))
	var sb := StyleBoxFlat.new()
	sb.bg_color = tint
	sb.set_corner_radius_all(16)
	sb.anti_aliasing = true
	draw_style_box(sb, r)
	draw_circle(r.position + Vector2(r.size.x * 0.3, r.size.y * 0.42), 4, Color("#3b2507"))
	draw_circle(r.position + Vector2(r.size.x * 0.7, r.size.y * 0.42), 4, Color("#3b2507"))
