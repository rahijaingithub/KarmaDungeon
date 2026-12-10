class_name SettingsScreen
extends ScreenBase
## Settings: one slider for music, one for sounds, and mute (REQ-START-02). Kept for
## the computer, not for each child (REQ-SAVE-09). Full screen is on the title page.
## As in the approved video (prototypes/dungeon_walkthrough/index.html, startHud(),
## 'settings'): a dark panel over the dimmed dungeon, lilac sliders with cream knobs
## that turn gold with the highlight. The mute tick box is the game's own (not in the
## video), on a row under the sliders.


var labels: Array[Label] = []
var mute: ScreenBase.Tile


func _ready() -> void:
	var dim := UI.backdrop(Color(0.031, 0.039, 0.078, 0.45))
	add_child(dim)
	make_stage()
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", UI.box(Color(0.09, 0.106, 0.227, 0.95), Color("#5a5490"), int(2 * ScreenBase.K), int(18 * ScreenBase.K)))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(panel, 230, 112, 500, 316)
	var title := UI.label(say("settings_title"), int(30 * ScreenBase.K), ScreenBase.C_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_font_override("font", ScreenBase.weight_font(800))
	place(title, 230, 150 - 21, 500, 42)
	var s := Main.settings
	var first: HSlider = null
	var pairs := [["settings_music", "music"], ["settings_sounds", "sounds"]]
	for i in range(pairs.size()):
		var key := String(pairs[i][1])
		var y := 212.0 + i * 64.0
		var l := UI.label(say(String(pairs[i][0])), int(20 * ScreenBase.K), ScreenBase.C_CREAM)
		l.add_theme_font_override("font", ScreenBase.weight_font(800))
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		place(l, 264, y - 18, 130, 36)
		labels.append(l)
		var sl := HSlider.new()
		sl.min_value = 0
		sl.max_value = 1
		sl.step = 0.05
		sl.value = float(s[key])
		style_slider(sl, false)
		sl.value_changed.connect(func(v: float) -> void: Main.change_setting(key, v))
		sl.focus_entered.connect(func() -> void: lit(sl, l, true))
		sl.focus_exited.connect(func() -> void: lit(sl, l, false))
		sl.mouse_entered.connect(sl.grab_focus)
		place(sl, 400 - 14, y - 14, 290 + 28, 28)
		if first == null:
			first = sl
	mute = ScreenBase.Tile.new()
	mute.toggle_mode = true
	mute.caption = say("settings_mute")
	mute.button_pressed = bool(s["mute"])
	mute.painter = paint_tick
	mute.toggled.connect(func(on: bool) -> void: Main.change_setting("mute", on))
	place(mute, 264, 318, 200, 40)
	var b := vbutton(say("back"), func() -> void: finish({"go": "back"}), 19.0, 14.0)
	place(b, 400, 368, 160, 44)
	first.grab_focus()


func lit(sl: HSlider, l: Label, on: bool) -> void:
	style_slider(sl, on)
	l.add_theme_color_override("font_color", ScreenBase.C_FOCUS if on else ScreenBase.C_CREAM)


## The sample's slider: a track 12 high (with a visible edge), the filled part lilac (gold with the
## highlight) and a round cream knob.
func style_slider(sl: HSlider, on: bool) -> void:
	# The empty part of the track has a lighter fill and edge, so a child sees where
	# "full" is (wide test, 9 Dec: it was the panel's own colour, 1.03 to 1).
	var track := UI.box(ScreenBase.C_BTN, ScreenBase.C_EDGE, maxi(1, int(2 * ScreenBase.K)), int(6 * ScreenBase.K), 0)
	track.content_margin_top = 6 * ScreenBase.K
	track.content_margin_bottom = 6 * ScreenBase.K
	var fill := UI.box(ScreenBase.C_FOCUS if on else ScreenBase.C_LILAC, ScreenBase.C_WELL, 0, int(6 * ScreenBase.K), 0)
	fill.content_margin_top = 6 * ScreenBase.K
	fill.content_margin_bottom = 6 * ScreenBase.K
	sl.add_theme_stylebox_override("slider", track)
	sl.add_theme_stylebox_override("grabber_area", fill)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill)
	sl.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var knob := knob_texture(on)
	sl.add_theme_icon_override("grabber", knob)
	sl.add_theme_icon_override("grabber_highlight", knob)


## The round knob, drawn into a small picture in code.
static func knob_texture(on: bool) -> ImageTexture:
	var r := 13.0 * ScreenBase.K
	var lw := (4.0 if on else 2.0) * ScreenBase.K
	var outer := r + lw * 0.5
	var n := int(ceil(outer * 2.0)) + 2
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c := Vector2(n, n) * 0.5
	var edge := ScreenBase.C_FOCUS if on else ScreenBase.C_EDGE
	for yy in range(n):
		for xx in range(n):
			var d := Vector2(xx + 0.5, yy + 0.5).distance_to(c)
			var a := clampf(outer - d + 0.5, 0.0, 1.0)
			var inner := clampf(r - lw * 0.5 - d + 0.5, 0.0, 1.0)
			var col := edge.lerp(ScreenBase.C_PAPER, inner)
			img.set_pixel(xx, yy, Color(col, a))
	return ImageTexture.create_from_image(img)


func paint_tick(b: ScreenBase.Tile) -> void:
	var f := b.lit()
	var by := (b.size.y - 22 * ScreenBase.K) * 0.5
	var on := b.button_pressed
	ScreenBase.rr(b, Rect2(0, by, 22 * ScreenBase.K, 22 * ScreenBase.K), 5 * ScreenBase.K, ScreenBase.C_FOCUS if on else ScreenBase.C_WELL, ScreenBase.C_FOCUS if f else ScreenBase.C_DIM, 2.0 * ScreenBase.K)
	if on:
		b.draw_polyline(PackedVector2Array([Vector2(5 * ScreenBase.K, by + 11 * ScreenBase.K), Vector2(9.5 * ScreenBase.K, by + 16 * ScreenBase.K), Vector2(17 * ScreenBase.K, by + 6 * ScreenBase.K)]), ScreenBase.C_INK, 3.5 * ScreenBase.K, true)
	ScreenBase.txt(b, b.caption, Vector2(34 * ScreenBase.K, by + 12 * ScreenBase.K), 20 * ScreenBase.K, ScreenBase.C_FOCUS if f else ScreenBase.C_CREAM, HORIZONTAL_ALIGNMENT_LEFT, 800)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
