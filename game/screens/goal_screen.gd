class_name GoalScreen
extends ScreenBase
## The game goal, shown before the game starts (REQ-START-20, -21): the approved
## words and four goals, each appearing in turn with its own sound (REQ-SND-10).

var goals_box: VBoxContainer
var shown := 0
var timer := 0.0
var go: Button


func _ready() -> void:
	night_backdrop()
	heading(say("goal_title"))
	var col := UI.vbox(18)
	col.custom_minimum_size = Vector2(860, 0)
	col.add_child(UI.label(say("goal_text"), 26, UI.CREAM, HORIZONTAL_ALIGNMENT_CENTER, 860))
	goals_box = UI.vbox(10)
	col.add_child(goals_box)
	go = UI.button(say("ready"), func() -> void: finish({"go": "next"}), 26)
	go.custom_minimum_size = Vector2(220, 56)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(go)
	add_child(UI.centre(col))
	go.grab_focus()


func _process(delta: float) -> void:
	timer += delta
	var goals: Array = t.text["goals"]
	if shown < goals.size() and timer > 0.6 + shown * 0.8:
		var l := UI.label("%d.  %s" % [shown + 1, goals[shown]], 28, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		goals_box.add_child(l)
		Sound.play("goal_step")
		shown += 1


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "next"})
