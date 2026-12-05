extends Control
## Build step 4: every number read out of the approved samples, with where it came
## from (DEC-068; TECHNICAL_DESIGN.md 3.5). Read straight from the data files.


func _ready() -> void:
	theme = UI.theme()
	add_child(UI.backdrop(UI.NIGHT))
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 24
	scroll.offset_top = 70
	scroll.offset_right = -24
	scroll.offset_bottom = -16
	add_child(scroll)
	var text := RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = true
	text.custom_minimum_size = Vector2(1180, 0)
	text.add_theme_font_size_override("normal_font_size", 17)
	text.add_theme_font_size_override("bold_font_size", 19)
	scroll.add_child(text)
	var lines: Array[String] = []
	for file in ["tuning", "layout"]:
		var d: Dictionary = DataLoader.read_json("res://data/%s.json" % file)
		lines.append("[b][color=#ffe9a8]%s.json[/color][/b]  %s" % [file, d.get("_source", "")])
		for k in d:
			if String(k).begins_with("_"):
				continue
			var v = d[k]
			if v is Dictionary and v.has("from"):
				var shown := str(v.get("value", "")) if v.has("value") else JSON.stringify(v).replace(", \"from\"", "").split("\"from\"")[0]
				lines.append("  %s = [b]%s[/b]   [color=#b9a2ff]%s[/color]" % [k, shown, v["from"]])
			else:
				lines.append("  %s = [b]%s[/b]" % [k, JSON.stringify(v)])
		lines.append("")
	text.text = "\n".join(lines)
	var top := UI.hbox(16)
	top.position = Vector2(24, 16)
	top.add_child(UI.label("Numbers from the samples (build step 4)", 28, UI.GOLD))
	top.add_child(UI.button("Back", func() -> void: get_tree().change_scene_to_file("res://screens/hub.tscn"), 18))
	add_child(top)
