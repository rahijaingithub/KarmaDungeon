class_name Hud
extends Control
## What shows over the walking view, in the look of the approved video (DEC-090;
## prototypes/dungeon_walkthrough/index.html, overlay() and miniMap(), drawn on a
## 960 x 540 picture, so every size here is the sample's times 4/3): the place name
## top left, the small map under it, the counts panel top right, the caption bar at
## the bottom and the yellow "Press Enter" pill above it.

const K := 4.0 / 3.0
## The sample's dark panels, rgba(16,20,36,.86), as they look in the video's frames.
const DARK := Color(6 / 255.0, 14 / 255.0, 39 / 255.0, 0.88)
const TEXT := Color("#fff8e8")
const SCORE := Color("#fff38a")
const PILL := Color("#fdfb2a")
const PILL_TEXT := Color("#0b0f22")
## Selawik has Segoe UI's letter widths, so words take the room they take in the
## video at the sample's own sizes (was 0.93 with the old bold font).
const FIT := 1.0

var map_view: MapView
var counts: Label
var count_lines: Array[Label] = []
var count_panel: Panel
var caption: Label
var prompt: Label
var title: Label
var popups: Array[Label] = []
var _shown_prompt := "-"
var _shown_place := "-"


func _init() -> void:
	theme = UI.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## A rounded dark box with the sample's padding: 15 px left and right, 10 above and
## below, at the sample's scale.
static func strip_box(fill: Color = DARK, pad_x: float = 15.0, pad_y: float = 7.0, radius: float = 10.0) -> Slab:
	var s := Slab.make(fill, Color(0, 0, 0, 0), 0.0, radius * K, 1.0, Slab.Kind.TABLET if fill.a > 0.97 else Slab.Kind.GLASS)
	s.content_margin_left = pad_x * K
	s.content_margin_right = pad_x * K
	s.content_margin_top = pad_y * K
	s.content_margin_bottom = pad_y * K
	return s


func setup(map: LayoutMap) -> void:
	# The place name, top left (sample: 600 19px, at 12, 10).
	title = UI.label("", int(19 * K * FIT), TEXT)
	title.add_theme_stylebox_override("normal", strip_box())
	title.position = Vector2(12, 10) * K
	title.visible = false
	add_child(title)
	# The small map under it (sample: at 12, 54, 232 x 250 scaled by 0.66).
	map_view = MapView.new()
	map_view.map = map
	map_view.t = Game.tables()
	map_view.position = Vector2(12, 54) * K
	map_view.size = Vector2(232, 266) * 0.66 * K
	add_child(map_view)
	# The counts, top right (sample: a 202 x 118 box at w - 214, 10; lines 26 apart).
	count_panel = Hud.counts_box(count_lines)
	add_child(count_panel)
	# Kept for other code that reads the counts as one text.
	counts = UI.label("", 16)
	counts.visible = false
	add_child(counts)
	# "Press Enter to ..." (sample: a yellow pill, 700 22px, top at h - 132).
	prompt = UI.label("", int(22 * K * FIT), PILL_TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	var pill := strip_box(PILL, 16.0, 7.0, 20.0)
	prompt.add_theme_stylebox_override("normal", pill)
	prompt.visible = false
	add_child(prompt)
	# The caption bar (sample: 600 20px, a dark box centred, top at h - 52).
	caption = UI.label("", int(20 * K * FIT), TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	caption.add_theme_stylebox_override("normal", strip_box())
	caption.visible = false
	add_child(caption)


func _process(_delta: float) -> void:
	if prompt == null:
		return
	if prompt.text != _shown_prompt:
		show_prompt(prompt.text)
	if map_view != null and map_view.place != _shown_place:
		_shown_place = map_view.place
		title.text = _shown_place
		title.visible = _shown_place != ""
		title.reset_size()


## Puts a label in the middle of the screen, its top at y. A line too long for the
## screen gets smaller letters, as in the sample.
func _centre(l: Label, y: float, base_px: int = 0) -> void:
	if base_px > 0:
		var f := l.get_theme_font("font")
		var w := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, base_px).x
		var room := _screen().x - 60 * K - 30 * K
		var px := base_px
		if w > room:
			px = maxi(14, int(base_px * room / w))
		l.add_theme_font_size_override("font_size", px)
	l.reset_size()
	l.position = Vector2(round((_screen().x - l.size.x) * 0.5), round(y))


## The screen's size, also before the first layout.
func _screen() -> Vector2:
	return size if size.x > 1.0 else get_viewport_rect().size


## The counts panel, pinned top right; its four line labels go into `lines`.
static func counts_box(lines: Array[Label]) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", strip_box())
	p.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	p.offset_left = -214 * K
	p.offset_right = -12 * K
	p.offset_top = 10 * K
	p.offset_bottom = 128 * K
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in range(4):
		var l := UI.label("", int(16 * K * FIT), SCORE if i == 3 else TEXT)
		l.position = Vector2(14, 20 + i * 26 - 12) * K
		l.size = Vector2(190, 24) * K
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(l)
		lines.append(l)
	return p


## The counts' words for a run, one line each.
static func counts_text(run: RunState) -> PackedStringArray:
	return Game.say("hud_counts_claude", {"moves": run.held.size(), "gunas": run.defeated.size(),
		"time": Main.clock_text(int(run.combat_seconds)), "score": run.score()}).split("\n")


func update_counts(run: RunState) -> void:
	if run == null:
		return
	var lines := Hud.counts_text(run)
	counts.text = "\n".join(lines)
	for i in range(count_lines.size()):
		count_lines[i].text = lines[i] if i < lines.size() else ""


func say(text: String, seconds: float = 4.0) -> void:
	caption.text = text
	caption.visible = text != ""
	if text != "":
		_centre(caption, _screen().y - 52 * K, int(20 * K * FIT))
		var token := text
		get_tree().create_timer(seconds).timeout.connect(func() -> void:
			if caption.text == token:
				caption.visible = false)


## The points tags sit on their own layer over every box, so a box's dimming never
## turns a tag into a grey ghost (play test 2, 9 Dec).
func _tag_layer() -> CanvasLayer:
	var c := get_node_or_null("Tags") as CanvasLayer
	if c == null:
		c = CanvasLayer.new()
		c.name = "Tags"
		c.layer = 4
		add_child(c)
	return c


## "+25 points" floating up (the sample's score pop-up: dark words on a yellow tag).
## Returns how long the tag stays on screen (seconds), so a box can wait for it.
func points(n: int, why: String) -> float:
	if n <= 0:
		return 0.0
	# A big bold tag, as in the video's bridge bonus: dark words on warm yellow with a
	# dark edge so it reads over a white floor, just above the cube (clear of the room
	# name at the top), held a moment before it rises and fades.
	var l := UI.label("+%d %s" % [n, why], int(30 * K), Color("#2b1a00"), HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_font_override("font", Fonts.weight(800))
	var box := strip_box(Color("#ffe278"), 16.0, 6.0, 12.0)
	box.edge = Color("#2b1a00")
	box.width = 3 * K
	l.add_theme_stylebox_override("normal", box)
	_tag_layer().add_child(l)
	l.reset_size()
	l.pivot_offset = l.size * 0.5
	l.position = Vector2((_screen().x - l.size.x) * 0.5, _screen().y * 0.36 - l.size.y * 0.5)
	l.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# It rises a little, then shrinks away quickly: a slow fade let the dark edge and
	# shadow show through as a dirty grey box (play test 2, 9 Dec).
	tw.tween_interval(1.1)
	tw.tween_property(l, "position:y", l.position.y - 40 * K, 0.5).set_trans(Tween.TRANS_SINE)
	# It shrinks to nothing, never see-through: half faded, its yellow over the night
	# sky read as a dirty olive box (wide test, 9 Dec).
	tw.tween_property(l, "scale", Vector2.ZERO, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(l.queue_free)
	Sound.play("points")
	return 0.18 + 1.1 + 0.5 + 0.22


## The yellow prompt, shown only with words in it, at once: a picture later, an empty pill
## had flashed as the words went (seen frame by frame, 2026-12-26).
func show_prompt(words: String) -> void:
	_shown_prompt = words
	prompt.text = words
	prompt.visible = words != ""
	_centre(prompt, _screen().y - 104 * K)
