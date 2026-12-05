class_name PuzzleView
extends Node3D
## A puzzle in its own world (REQ-DUN-14, -15). Built at step 9.

signal ended(result: Dictionary)

var room := 0


static func make(room_no: int) -> PuzzleView:
	var p := PuzzleView.new()
	p.room = room_no
	return p


func _ready() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	Dialogs.message(ui, ["The puzzles are built at step 9."], Game.say("back"), func() -> void: ended.emit({"solved": false}))
