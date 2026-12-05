class_name Hud
extends Control
## What shows over the walking view: the small map with the place name, the counts
## panel, and a caption line (look of the approved sample picture).

var map_view: MapView
var counts: Label
var caption: Label
var prompt: Label
var popups: Array[Label] = []


func _init() -> void:
	theme = UI.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(map: LayoutMap) -> void:
	map_view = MapView.new()
	map_view.map = map
	map_view.t = Game.tables()
	map_view.anchor_left = 0.0
	map_view.anchor_top = 0.0
	map_view.anchor_right = 0.16
	map_view.anchor_bottom = 0.31
	map_view.offset_left = 10
	map_view.offset_top = 10
	add_child(map_view)
	var p := UI.panel(Color(0.07, 0.08, 0.18, 0.82), Color(0.2, 0.2, 0.35, 0.8), 10)
	p.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	p.position = Vector2(-250, 10)
	p.custom_minimum_size = Vector2(236, 0)
	counts = UI.label("", 17)
	p.add_child(counts)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	prompt = UI.label("", 22, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.position = Vector2(-300, -110)
	prompt.size = Vector2(600, 30)
	prompt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	prompt.add_theme_constant_override("outline_size", 8)
	add_child(prompt)
	caption = UI.label("", 20, UI.CREAM, HORIZONTAL_ALIGNMENT_CENTER, 900)
	caption.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	caption.position = Vector2(-450, -64)
	caption.add_theme_stylebox_override("normal", UI.box(Color(0.06, 0.07, 0.15, 0.85), Color(0, 0, 0, 0), 0, 10, 8))
	caption.visible = false
	add_child(caption)


func update_counts(run: RunState) -> void:
	if run == null:
		return
	counts.text = "Moves held: %d of 14\nGunas freed: %d of 8\nCombat time: %s\nScore: %d" % [
		run.held.size(), run.defeated.size(), Main.clock_text(int(run.combat_seconds)), run.score()]


func say(text: String, seconds: float = 4.0) -> void:
	caption.text = text
	caption.visible = text != ""
	if text != "":
		var token := text
		get_tree().create_timer(seconds).timeout.connect(func() -> void:
			if caption.text == token:
				caption.visible = false)


## "+25 points" floating up (the sample's score pop-up).
func points(n: int, why: String) -> void:
	if n <= 0:
		return
	var l := UI.label("+%d %s" % [n, why], 26, Color("#2b1a00"), HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_stylebox_override("normal", UI.box(Color(1, 0.89, 0.47, 0.96), Color(0, 0, 0, 0), 0, 10, 6))
	l.set_anchors_preset(Control.PRESET_CENTER)
	l.position = Vector2(-90, -120)
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 70, 1.6)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.6).set_ease(Tween.EASE_IN)
	tw.tween_callback(l.queue_free)
	Sound.play("score_points")
