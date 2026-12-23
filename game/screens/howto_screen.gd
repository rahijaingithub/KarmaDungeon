class_name HowToScreen
extends ScreenBase
## How to play (REQ-TEXT-01, part 1.3 as approved). Drawn like the "How to play"
## page of the start screens sample (prototypes/start_screens/index.html): a dark
## panel, each part's name on a gold tag at the left, its words beside it, and one
## Back button. The words are the approved ones.



func _ready() -> void:
	night_backdrop()
	make_stage()
	heading(say("howto_title"))
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", UI.box(ScreenBase.C_PANEL, ScreenBase.C_EDGE, int(2 * ScreenBase.K), int(16 * ScreenBase.K)))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(panel, 110, 84, 740, 336)
	var rows := UI.vbox(int(4 * ScreenBase.K))
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The approved parts, with the moves-left line (owner, 2026-12-22, "words OK")
	# under "Moves", untagged, as its own new words.
	# It joins the "Moves" words, and the rows sit a little closer, so the page still
	# fits its panel.
	var parts: Array = (t.text["howto"] as Array).duplicate(true)
	parts[1] = [parts[1][0], String(parts[1][1]) + "\n" + say("howto_left_claude")]
	for part in parts:
		var row := UI.hbox(int(18 * ScreenBase.K))
		var tag_text := String(part[0])
		var tag := TagLabel.new()
		tag.caption = tag_text
		tag.custom_minimum_size = Vector2(178, 30) * ScreenBase.K
		row.add_child(tag)
		var l := UI.label(String(part[1]), int(14 * ScreenBase.K), ScreenBase.C_CREAM, HORIZONTAL_ALIGNMENT_LEFT, 500 * ScreenBase.K)
		l.add_theme_font_override("font", ScreenBase.weight_font(600))
		l.add_theme_constant_override("line_spacing", -3)
		row.add_child(l)
		rows.add_child(row)
	place(rows, 132, 96)
	var b := vbutton(say("back"), func() -> void: finish({"go": "back"}), 19.0, 14.0)
	place(b, 390, 436, 180, 46)
	b.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "back"})


## A gold tag with dark words (the sample's row names); empty words make no tag.
class TagLabel extends Control:
	var caption := ""

	func _draw() -> void:
		if caption == "":
			return
		var k := ScreenBase.K
		var w := maxf(110 * k, ScreenBase.text_width(caption, 16 * k, 800) + 24 * k)
		ScreenBase.rr(self, Rect2(0, 0, minf(w, size.x), 34 * k * 0.88), 9 * k, Color("#ffd23f"))
		ScreenBase.txt(self, caption, Vector2(minf(w, size.x) * 0.5, 34 * k * 0.44 + 1), 16 * k, Color("#3a2408"), HORIZONTAL_ALIGNMENT_CENTER, 800)
