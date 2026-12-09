class_name ModeScreen
extends ScreenBase
## Kid mode or standard mode, chosen at the start of every run. The screen does not
## say what differs (REQ-START-14, -15). Drawn like the mode screen of the approved
## video (start screens sample, 'mode'): two big cards, each with its name on a
## coloured band and the child's own cube.

const BANDS := {"kid": Color("#3ecfb2"), "standard": Color("#ff8f6b")}

var tint := Color("#6fb8ff")
## The mode chosen before, when the child comes back from the starting moves.
var kept_mode := ""


func _ready() -> void:
	night_backdrop()
	heading(say("mode_title_claude"))
	subheading(say("mode_sub_video"))
	back_button(func() -> void: finish({"go": "back"}))
	tint = Color(String(Session.current.get("colour", "#6fb8ff")))
	var pairs := [["mode_kid", "kid"], ["mode_standard", "standard"]]
	var first: Tile = null
	for i in range(pairs.size()):
		var m := String(pairs[i][1])
		var b := vbutton(say(String(pairs[i][0])), func() -> void: finish({"go": "mode", "mode": m}))
		b.data = m
		b.painter = paint_mode
		place(b, 150 + i * 340, 150, 320, 230)
		# Coming back from the starting moves, the mode chosen before is highlighted.
		if first == null or m == kept_mode:
			first = b
	hints()
	first.grab_focus()


func paint_mode(b: Tile) -> void:
	var f := b.lit()
	var k := b.press * 4 * K if f else 0.0
	rr(b, Rect2(-k, -k, b.size.x + 2 * k, b.size.y + 2 * k), 18 * K, C_PAPER if f else C_PANEL, C_FOCUS if f else C_EDGE, (5.0 if f else 2.0) * K)
	rr(b, Rect2(20 * K, 20 * K, 280 * K, 52 * K), 12 * K, BANDS[String(b.data)])
	txt(b, b.caption, Vector2(160 * K, 47 * K), 28 * K, C_DARK, HORIZONTAL_ALIGNMENT_CENTER, 800)
	CubeIcon.draw_cube(b, Vector2(160 * K, 150 * K), 92 * K, tint)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
