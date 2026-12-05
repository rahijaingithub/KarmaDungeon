class_name StartMovesScreen
extends ScreenBase
## Two starting moves: one basic Shedding move and one basic Shielding move, from the
## six basic moves only, 20 seconds with a ring at the side, Push and Jelly by
## default (REQ-START-16 to -19, -27; DEC-053, DEC-059).

var picks := {"shedding": "", "shielding": ""}
var buttons := {}
var ring: Ring
var preview: MovePreview


func _ready() -> void:
	night_backdrop()
	heading(say("start_moves_title_claude"))
	var col := UI.vbox(14)
	for group in ["shedding", "shielding"]:
		col.add_child(UI.label(say(group + "_moves"), 24, UI.SHED.lightened(0.3) if group == "shedding" else UI.SHIELD.lightened(0.3)))
		var row := UI.hbox(14)
		var opts := StartingMoves.shedding_options(t) if group == "shedding" else StartingMoves.shielding_options(t)
		for m in opts:
			var b := UI.move_button(m, group == "shedding", func() -> void: pick(group, m), 24)
			b.custom_minimum_size = Vector2(220, 64)
			b.toggle_mode = true
			b.focus_entered.connect(func() -> void: preview.show_move(m))
			b.mouse_entered.connect(func() -> void: preview.show_move(m))
			buttons[m] = b
			row.add_child(b)
		col.add_child(row)
	preview = MovePreview.new()
	preview.custom_minimum_size = Vector2(700, 200)
	col.add_child(preview)
	var go := UI.button(say("done_claude"), done_now, 26)
	go.custom_minimum_size = Vector2(220, 56)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(go)
	var c := UI.centre(col)
	c.offset_top = 50
	add_child(c)
	ring = Ring.new()
	ring.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	ring.position = Vector2(-150, -50)
	ring.size = Vector2(100, 100)
	add_child(ring)
	ring.start(float(t.timers["starting_moves_seconds"]))
	ring.finished.connect(done_now)
	(buttons["Push"] as Button).grab_focus()
	preview.show_move("Push")


func pick(group: String, m: String) -> void:
	picks[group] = m
	var opts := StartingMoves.shedding_options(t) if group == "shedding" else StartingMoves.shielding_options(t)
	for o in opts:
		(buttons[o] as Button).button_pressed = o == m
	preview.show_move(m)


func done_now() -> void:
	ring.stop()
	finish({"go": "moves", "moves": StartingMoves.finish(t, picks["shedding"], picks["shielding"])})
