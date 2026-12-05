extends Control
## Build step 7: watch each of the 14 moves (REQ-MOVE-14, -15), plain and boosted.

var t: Tables
var holder: CenterContainer
var boosted := false
var current := "Push"
var name_label: Label


func _ready() -> void:
	t = Game.tables()
	theme = UI.theme()
	add_child(UI.backdrop(UI.NIGHT))
	var col := UI.vbox(10)
	col.position = Vector2(24, 16)
	var top := UI.hbox(14)
	top.add_child(UI.label("Every move (build step 7)", 28, UI.GOLD))
	var cb := CheckBox.new()
	cb.text = "Boosted by its Guna"
	cb.toggled.connect(func(on: bool) -> void:
		boosted = on
		show_move(current))
	top.add_child(cb)
	top.add_child(UI.button("Back", func() -> void: get_tree().change_scene_to_file("res://screens/hub.tscn"), 18))
	col.add_child(top)
	var grid := GridContainer.new()
	grid.columns = 7
	for m in t.move_order:
		var b := UI.move_button(m, t.is_shedding(m), func() -> void: show_move(m), 18)
		b.custom_minimum_size = Vector2(170, 46)
		grid.add_child(b)
	col.add_child(grid)
	name_label = UI.label("", 22, UI.CREAM)
	col.add_child(name_label)
	add_child(col)
	holder = CenterContainer.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.offset_top = 200
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	show_move("Push")


func show_move(m: String) -> void:
	current = m
	for c in holder.get_children():
		c.queue_free()
	var defeated: Array = []
	if boosted and t.is_special(m):
		defeated = [t.karma_of_signature(m)]
	var stage := MoveStage.make(m, defeated)
	stage.custom_minimum_size = Vector2(900, 420)
	stage.loop = true
	holder.add_child(stage)
	var shown := Boosts.shown_name(t, m, defeated)
	name_label.text = "%s: %s%s" % [shown if shown == m else "%s (%s)" % [shown, m], t.moves[m]["line"], "" if not boosted or t.is_special(m) else "   (a basic move is never boosted)"]
	Sound.play("move_" + m.to_lower().replace(" ", "_").replace("-", "_"))
