class_name EndScreen
extends ScreenBase
## The end of game page (REQ-END-04): Moksha, all eight lamps lit, the score counted
## up line by line, the combat time, and "New best score!" when it is one.

var end: Dictionary
var lines: Array = []
var shown := 0
var timer := 0.0
var box: VBoxContainer
var go: Button


static func make(result: Dictionary) -> EndScreen:
	var s := EndScreen.new()
	s.end = result
	return s


func _ready() -> void:
	night_backdrop()
	Sound.music("result")
	var col := UI.vbox(10)
	col.custom_minimum_size = Vector2(700, 0)
	col.add_child(UI.label(say("end_moksha_claude"), 56, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	var lamps := UI.hbox(14)
	lamps.alignment = BoxContainer.ALIGNMENT_CENTER
	for k in t.karmas:
		var l := Panel.new()
		l.custom_minimum_size = Vector2(34, 34)
		var c := Color(String(k["colour"]))
		l.add_theme_stylebox_override("panel", UI.box(c.lightened(0.25), Color("#fff3c4"), 3, 17, 0))
		l.tooltip_text = String(k["name"])
		lamps.add_child(l)
	col.add_child(lamps)
	box = UI.vbox(4)
	col.add_child(box)
	go = UI.button(say("card_go_claude"), func() -> void: finish({"go": "next"}), 24)
	go.custom_minimum_size = Vector2(220, 54)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.visible = false
	col.add_child(go)
	add_child(UI.centre(col))
	var scored: Dictionary = end.get("scored", {})
	var sums := {"karma": 0, "quiz": 0, "puzzle": 0, "bridge": 0}
	var counts := {"karma": 0, "quiz": 0, "puzzle": 0, "bridge": 0}
	for k in scored:
		var kind := String(k).split(":")[0]
		if sums.has(kind):
			sums[kind] += int(scored[k])
			counts[kind] += 1
	lines = [
		[say("end_karmas_claude", {"n": counts["karma"]}), sums["karma"]],
		[say("end_quiz_claude", {"n": counts["quiz"]}), sums["quiz"]],
		[say("end_puzzle_claude", {"n": counts["puzzle"]}), sums["puzzle"]],
		[say("end_bridges_claude", {"n": counts["bridge"]}), sums["bridge"]],
		[say("end_keval_claude"), int(scored.get("kevalgyan", 0))],
		[say("end_moksha_line_claude"), int(scored.get("moksha", 0))],
		[say("end_time_bonus_claude"), int(scored.get("time_bonus", 0))],
	]


func _process(delta: float) -> void:
	timer += delta
	if shown < lines.size() and timer > 0.7 * (shown + 1):
		var l: Array = lines[shown]
		var row := UI.hbox(10)
		var a := UI.label(String(l[0]), 24, UI.CREAM)
		a.custom_minimum_size = Vector2(520, 0)
		row.add_child(a)
		row.add_child(UI.label(str(l[1]), 24, UI.GOLD, HORIZONTAL_ALIGNMENT_RIGHT))
		box.add_child(row)
		Sound.play("points")
		shown += 1
		if shown == lines.size():
			box.add_child(UI.label(say("end_score_claude", {"score": int(end["score"])}), 36, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
			box.add_child(UI.label("%s: %s" % [say("end_combat_time_claude"), Main.clock_text(int(end["seconds"]))], 24, UI.CREAM, HORIZONTAL_ALIGNMENT_CENTER))
			if end.get("new_best_score", false):
				box.add_child(UI.label(say("end_new_best"), 32, Color("#7dffb0"), HORIZONTAL_ALIGNMENT_CENTER))
				Sound.play("result_best")
			go.visible = true
			go.grab_focus()
