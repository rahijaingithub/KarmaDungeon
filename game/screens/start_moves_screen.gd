class_name StartMovesScreen
extends ScreenBase
## Two starting moves: one basic Shedding move and one basic Shielding move, from the
## six basic moves only, 20 seconds with a ring at the side, Push and Jelly by
## default (REQ-START-16 to -19, -27; DEC-053, DEC-059).
## Drawn like "Pick your two starting moves" in the approved video (start screens
## sample, 'moves'): two rows of move cards, the chosen one cream with a tick, the
## preview box on the right, the button under the cards and the round timer beside.
## The defaults (Push and Jelly) show as chosen from the start, as in the video.

const SHED_COL := Color("#ff8f6b")
const SHIELD_COL := Color("#7fd0ff")
## Where the first move card starts (was 118: "Shielding" ran under it).
const CARDS_X := 128.0

var picks := {"shedding": "", "shielding": ""}
var buttons := {}
var ring: Ring
var preview: MovePreview
## The two moves picked before, when the child comes back from the Goal page.
var kept: Array = []


func _ready() -> void:
	night_backdrop()
	heading(say("start_moves_title_claude"))
	subheading(say("moves_sub_video"))
	back_button(go_back)
	preview = MovePreview.new()
	var defaults := StartingMoves.finish(t, String(kept[0]) if kept.size() > 0 else "", String(kept[1]) if kept.size() > 1 else "")
	picks = {"shedding": defaults[0], "shielding": defaults[1]}
	var groups := ["shedding", "shielding"]
	for gi in range(groups.size()):
		var group := String(groups[gi])
		var y := 122.0 + gi * 108.0
		var l := UI.label(say(group), int(19 * K), SHED_COL if group == "shedding" else SHIELD_COL)
		l.add_theme_font_override("font", weight_font(800))
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		# Right-aligned up to just before the first card, so the word is never covered.
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		place(l, 4, y + 46 - 15, CARDS_X - 14, 30)
		var opts := StartingMoves.shedding_options(t) if group == "shedding" else StartingMoves.shielding_options(t)
		for i in range(opts.size()):
			var m := opts[i]
			var b := Tile.new()
			b.toggle_mode = true
			b.caption = m
			b.data = group
			b.painter = paint_move
			b.button_pressed = picks[group] == m
			b.pressed.connect(func() -> void:
				Sound.play("ui_confirm")
				pick(group, m))
			b.focus_entered.connect(func() -> void: preview.show_move(m))
			b.mouse_entered.connect(func() -> void: preview.show_move(m))
			place(b, CARDS_X + i * 186, y, 174, 92)
			buttons[m] = b
	place(preview, 690, 122, 244, 200)
	var go := vbutton(say("done_claude"), done_now)
	place(go, 290, 346, 220, 52)
	ring = Ring.new()
	place(ring, 812 - 35, 374 - 35, 70, 70)
	ring.start(float(t.timers["starting_moves_seconds"]))
	ring.finished.connect(done_now)
	(buttons[picks["shedding"]] as Button).grab_focus()
	preview.show_move(String(picks["shedding"]))


## A move card (sample 'moves'): cream with a tick when chosen, gold edge when
## highlighted, the move's colour edge when chosen and not highlighted.
func paint_move(b: Tile) -> void:
	var f := b.lit()
	var on := b.button_pressed
	var col := SHED_COL if String(b.data) == "shedding" else SHIELD_COL
	var k := b.press * 3 * K if f else 0.0
	var edge := C_FOCUS if f else (col if on else C_EDGE)
	rr(b, Rect2(-k, -k, b.size.x + 2 * k, b.size.y + 2 * k), 14 * K, C_PAPER if on else C_PANEL, edge, (5.0 if f else (4.0 if on else 2.0)) * K)
	var cx := b.size.x * 0.5
	var parts := MovePreview.sentences(String(t.moves[b.caption]["line"]))
	txt(b, b.caption, Vector2(cx, 30 * K), 21 * K, C_INK if on else C_CREAM, HORIZONTAL_ALIGNMENT_CENTER, 800)
	if parts.size() > 0:
		fit(b, parts[0], Vector2(cx, 57 * K), 12 * K, C_INK if on else C_SOFT, 600, b.size.x - 12 * K)
	if parts.size() > 1:
		fit(b, parts[1], Vector2(cx, 76 * K), 12 * K, C_INK2 if on else C_LILAC, 700, b.size.x - 12 * K)
	if on:
		var c := Vector2(156, 18) * K
		b.draw_circle(c, 11 * K, col)
		tick(b, c, 10 * K, C_DARK)


static func fit(ci: CanvasItem, s: String, at: Vector2, px: float, col: Color, weight: int, max_w: float) -> void:
	var tw := text_width(s, px, weight)
	txt(ci, s, at, px * minf(1.0, max_w / maxf(1.0, tw)), col, HORIZONTAL_ALIGNMENT_CENTER, weight)


func pick(group: String, m: String) -> void:
	picks[group] = m
	var opts := StartingMoves.shedding_options(t) if group == "shedding" else StartingMoves.shielding_options(t)
	for o in opts:
		(buttons[o] as Button).button_pressed = o == m
		(buttons[o] as Button).queue_redraw()
	preview.show_move(m)


func done_now() -> void:
	ring.stop()
	finish({"go": "moves", "moves": StartingMoves.finish(t, picks["shedding"], picks["shielding"])})


## Esc, B or the Back button goes back to the mode page (approved controls,
## 2026-11-22: "Esc or B button to go back"); the page had no way back.
func go_back() -> void:
	ring.stop()
	finish({"go": "back"})


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		go_back()
