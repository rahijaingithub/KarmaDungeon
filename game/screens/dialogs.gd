class_name Dialogs
extends RefCounted
## Small boxes over the screen: "Stop for now?", start again, the tie, messages.
## The look is the approved video's in-dungeon card and banner (DEC-090; sample
## overlay(): hud.card, a dark rounded card with a gold title and cream lines, and
## hud.banner, the gold "Kevalgyan" banner), with the video's buttons. Sample
## colours through the video's colour grade (MoveCard.grade()).

const K := 4.0 / 3.0


static func _card() -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(MoveCard.gc("#101424"), 0.94)
	s.border_color = MoveCard.gc("#4d477a")
	s.set_border_width_all(2)
	s.set_corner_radius_all(int(16 * K))
	s.content_margin_left = 28 * K
	s.content_margin_right = 28 * K
	s.content_margin_top = 20 * K
	s.content_margin_bottom = 22 * K
	s.anti_aliasing = true
	p.add_theme_stylebox_override("panel", s)
	return p


static func _shade(alpha: float) -> ColorRect:
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.02, 0.07, alpha)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.theme = UI.theme()
	return shade


static func _line(text: String, px: float, colour: Color, weight: int = 600) -> Label:
	var l := UI.label(text, int(px * K), colour, HORIZONTAL_ALIGNMENT_CENTER, 520 * K)
	l.add_theme_font_override("font", ScreenBase.weight_font(weight))
	return l


## A button in the video's look (cream with a gold edge when highlighted).
static func _button(text: String, on_press: Callable) -> ScreenBase.Tile:
	var b := ScreenBase.Tile.new()
	b.caption = text
	b.font_px = 22 * K
	b.radius = 14 * K
	b.painter = func(x: ScreenBase.Tile) -> void: MoveCard.paint_button(x)
	b.pressed.connect(func() -> void: Sound.play("ui_confirm"))
	b.pressed.connect(on_press)
	b.custom_minimum_size = Vector2(maxf(200.0, ScreenBase.text_width(text, 22 * K, 700) / K + 60.0), 44) * K
	return b


## A box with lines of text and two buttons. Returns the box (removed on answer).
static func confirm(parent: Node, text: String, yes_text: String, no_text: String, on_yes: Callable, on_no: Callable, extra: String = "", title: String = "") -> Control:
	var shade := _shade(0.6)
	var p := _card()
	var col := UI.vbox(int(12 * K))
	if title != "":
		col.add_child(_line(title, 30, MoveCard.gc("#e9c46a"), 700))
	col.add_child(_line(text, 22, MoveCard.gc("#fbeccb")))
	if extra != "":
		col.add_child(_line(extra, 22, MoveCard.gc("#ff9c8f")))
	var row := UI.hbox(int(16 * K))
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var yes := _button(yes_text, func() -> void:
		shade.queue_free()
		on_yes.call())
	var no := _button(no_text, func() -> void:
		shade.queue_free()
		on_no.call())
	row.add_child(yes)
	row.add_child(no)
	col.add_child(UI.vbox(int(2 * K)))
	col.add_child(row)
	p.add_child(col)
	shade.add_child(UI.centre(p))
	parent.add_child(shade)
	no.grab_focus()
	_close_on_back(shade, no)
	return shade


## A message box with one button. With a title it opens as the video's gold banner
## at the top (the Kevalgyan message), the first line under the title, and the rest
## in a card lower down so the glowing cube stays in view.
static func message(parent: Node, lines: Array, button_text: String, on_ok: Callable, title: String = "") -> Control:
	var shade := _shade(0.5 if title == "" else 0.22)
	var p := _card()
	var col := UI.vbox(int(10 * K))
	var rest := lines.duplicate()
	if title != "":
		var sub := String(rest.pop_front()) if not rest.is_empty() else ""
		var banner := Control.new()
		banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		banner.set_anchors_preset(Control.PRESET_FULL_RECT)
		banner.draw.connect(func() -> void:
			var cx := banner.size.x * 0.5
			ScreenBase.rr(banner, Rect2(cx - 190 * K, 58 * K, 380 * K, 92 * K), 16 * K, Color("#fcf35e"))
			ScreenBase.txt(banner, title, Vector2(cx, 92 * K), 38 * K, Color("#2b1a00"), HORIZONTAL_ALIGNMENT_CENTER, 700)
			if sub != "":
				ScreenBase.txt(banner, sub, Vector2(cx, 128 * K), 18 * K, Color("#2b1a00"), HORIZONTAL_ALIGNMENT_CENTER, 600))
		shade.add_child(banner)
	for l in rest:
		col.add_child(_line(String(l), 22, MoveCard.gc("#fbeccb")))
	var ok := _button(button_text, func() -> void:
		shade.queue_free()
		on_ok.call())
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(ok)
	p.add_child(col)
	if title != "":
		# Below the middle of the screen, like the sample's card (top at h / 2 - 20).
		var holder := CenterContainer.new()
		holder.set_anchors_preset(Control.PRESET_FULL_RECT)
		holder.anchor_top = 0.5
		holder.offset_top = 40 * K
		holder.offset_bottom = -20 * K
		holder.add_child(p)
		shade.add_child(holder)
	else:
		shade.add_child(UI.centre(p))
	parent.add_child(shade)
	ok.grab_focus()
	_close_on_back(shade, ok)
	return shade


## Esc, B or the controller's Start button answers a box with its safe button: "Keep
## playing" on "Stop for now?", the second button on any two-button box, the one
## button on a message (How to play: "Go back: B"; checklist item 7).
static func _close_on_back(shade: Control, safe: Button) -> void:
	var k := BackKey.new()
	k.safe = safe
	shade.add_child(k)


class BackKey extends Node:
	var safe: Button
	var used := false

	func _unhandled_input(event: InputEvent) -> void:
		if used or safe == null or not is_instance_valid(safe):
			return
		if event.is_action_pressed("back") or event.is_action_pressed("menu"):
			get_viewport().set_input_as_handled()
			used = true
			safe.pressed.emit()
