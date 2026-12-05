class_name MapCloser
extends Node
## Closes the big map on M, Back, Esc or B.

signal closed


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map") or event.is_action_pressed("back") or event.is_action_pressed("choose"):
		get_viewport().set_input_as_handled()
		closed.emit()
