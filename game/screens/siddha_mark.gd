class_name SiddhaMark
extends Control
## The Siddhashila mark drawn in code: a crescent with the soul above it and three
## dots below (the shape of the dungeon plan's Siddhashila).


func _ready() -> void:
	custom_minimum_size = Vector2(120, 86)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var c := Vector2(size.x * 0.5, 22)
	var gold := Color("#e9c46a")
	draw_arc(c + Vector2(0, 4), 30, 0.15, PI - 0.15, 32, gold, 7.0, true)
	draw_circle(c + Vector2(0, -6), 7, Color("#fff3c4"))
	for dx in [-22.0, 0.0, 22.0]:
		draw_circle(c + Vector2(dx, 56), 7.5, gold)
