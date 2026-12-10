class_name MapCloser
extends Node
## Closes the big map on M, Back, Esc or B.

signal closed

## Set once the map has been closed: two keys in the same frame (Esc and Enter)
## each sent "closed", and the second freed the map again (odd-input test, 9 Dec).
var done := false


func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event.is_action_pressed("map") or event.is_action_pressed("back") or event.is_action_pressed("choose"):
		get_viewport().set_input_as_handled()
		done = true
		closed.emit()
