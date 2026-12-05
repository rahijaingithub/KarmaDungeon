class_name QuizPanel
extends ScreenBase
## The quiz: a panel over the room, one question, four choices (REQ-QUIZ-01, -08 to
## -10; REQ-DUN-16). It closes after every answer (REQ-QUIZ-04).

var room := 0
var mode := "kid"


static func open(room_no: int, run_mode: String) -> QuizPanel:
	var q := QuizPanel.new()
	q.room = room_no
	q.mode = run_mode
	return q


func _ready() -> void:
	var shade := UI.backdrop(Color(0.03, 0.03, 0.1, 0.55))
	add_child(shade)
	var p := UI.panel(Color("#f3e3c0"), Color("#6b3d16"), 18)
	var col := UI.vbox(12)
	col.custom_minimum_size = Vector2(860, 0)
	col.add_child(UI.label(String(t.room(room)["name"]), 22, Color("#6b3d16"), HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UI.label(Rewards.quiz_question(t, room, mode), 28, UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 840))
	var first: Button = null
	for c in Rewards.quiz_choices(t, room, mode):
		var choice: Dictionary = c
		var b := UI.button(String(c["text"]), func() -> void: finish({"go": "answer", "choice": choice}), 22)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(840, 58)
		col.add_child(b)
		if first == null:
			first = b
	var close := UI.button(say("back"), func() -> void: finish({"go": "close"}), 18)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(close)
	p.add_child(col)
	add_child(UI.centre(p))
	first.grab_focus()
	Sound.play("quiz_open")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "close"})
