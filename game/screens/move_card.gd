class_name MoveCard
extends ScreenBase
## The "New move" card: the cube doing the move once, the move's name, Shedding or
## Shielding, one line on what it does, and a button to carry on (REQ-MOVE-05).
## The same card shows "Move lost" with the move's name (REQ-QUIZ-04).

var move := ""
var lost := false
var stage: MoveStage


static func make(move_name: String, is_lost: bool) -> MoveCard:
	var c := MoveCard.new()
	c.move = move_name
	c.lost = is_lost
	return c


func _ready() -> void:
	add_child(UI.backdrop(Color(0.03, 0.03, 0.1, 0.55)))
	var p := UI.panel(Color("#f3e3c0"), Color("#6b3d16"), 18)
	var col := UI.vbox(10)
	col.custom_minimum_size = Vector2(620, 0)
	col.add_child(UI.label(say("card_lost" if lost else "card_new"), 38, Color("#b3261e") if lost else Color("#2f7a3a"), HORIZONTAL_ALIGNMENT_CENTER))
	stage = MoveStage.make(move, Session.run.defeated if Session.run != null else [])
	stage.custom_minimum_size = Vector2(600, 260)
	col.add_child(stage)
	var shed := t.is_shedding(move)
	col.add_child(UI.label(move, 34, UI.INK, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UI.label(say("shedding" if shed else "shielding"), 22, UI.SHED if shed else UI.SHIELD, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UI.label(String(t.moves[move]["line"]), 22, UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 600))
	var b := UI.button(say("card_go_claude"), func() -> void: finish({"go": "ok"}), 24)
	b.custom_minimum_size = Vector2(220, 54)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(b)
	p.add_child(col)
	add_child(UI.centre(p))
	b.grab_focus()
	if lost:
		Sound.play("move_lost")
	else:
		Sound.play("move_won")
		Sound.play("move_new_show")
