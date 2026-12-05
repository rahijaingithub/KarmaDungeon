class_name TitleScreen
extends ScreenBase
## The title page (REQ-START-01, -03, -06, -07; REQ-CRED-01 to -03). The name sits
## across the top under the Siddhashila mark, the menu on the right, the credits on
## a dark strip (title page sample v10). The dungeon animation behind it is drawn by
## Main (REQ-START-04, -05).

var full_box: CheckBox


func _ready() -> void:
	var top := UI.vbox(2)
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 18
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	var mark := SiddhaMark.new()
	mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top.add_child(mark)
	var name_l := UI.label(say("game_name"), 64, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	name_l.add_theme_color_override("font_outline_color", Color("#3a1d0a"))
	name_l.add_theme_constant_override("outline_size", 12)
	top.add_child(name_l)
	var line := UI.label(say("title_line"), 24, UI.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	line.add_theme_color_override("font_outline_color", Color("#1b1440"))
	line.add_theme_constant_override("outline_size", 8)
	top.add_child(line)
	add_child(top)

	var menu := UI.vbox(14)
	menu.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	menu.offset_left = -300
	menu.offset_right = -60
	menu.offset_top = -120
	menu.offset_bottom = 160
	var items := [["menu_play", "play"], ["menu_howto", "howto"], ["menu_settings", "settings"], ["menu_quit", "quit"]]
	for it in items:
		var what := String(it[1])
		var b := UI.button(say(String(it[0])), func() -> void: finish({"go": what}), 26)
		b.custom_minimum_size = Vector2(240, 56)
		menu.add_child(b)
	full_box = CheckBox.new()
	full_box.text = say("full_screen")
	full_box.add_theme_font_size_override("font_size", 20)
	full_box.button_pressed = Main.is_full_screen()
	full_box.toggled.connect(func(on: bool) -> void: Main.set_full_screen(on))
	menu.add_child(full_box)
	add_child(menu)
	(menu.get_child(0) as Button).grab_focus()

	var strip := ColorRect.new()
	strip.color = Color(0.05, 0.06, 0.13, 0.86)
	strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	strip.offset_top = -64
	add_child(strip)
	var credits := UI.vbox(2)
	credits.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	credits.offset_top = -60
	credits.offset_left = 24
	credits.add_child(UI.label(say("credits_developed"), 17, UI.CREAM))
	credits.add_child(UI.label(say("credits_ideation"), 17, UI.CREAM))
	add_child(credits)
