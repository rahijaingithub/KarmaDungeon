extends Control
## Build step 1: a plain "fight tester" page (TECHNICAL_DESIGN.md section 9, step 1).
## Pick two line-ups, read each round as words. Uses only game/rules/ and the data.

var t: Tables
var karma_pick: OptionButton
var child_picks: Array[OptionButton] = []
var karma_picks: Array[OptionButton] = []
var guna_boxes: Dictionary = {}
var mode_pick: OptionButton
var out: RichTextLabel
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	t = Game.tables()
	theme = UI.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(UI.backdrop(UI.NIGHT))
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 24
	scroll.offset_top = 16
	scroll.offset_right = -24
	scroll.offset_bottom = -16
	add_child(scroll)
	var col := UI.vbox(12)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(col)
	var top := UI.hbox(16)
	top.add_child(UI.label("Fight tester (build step 1)", 30, UI.GOLD))
	top.add_child(UI.button("Back", func() -> void: get_tree().change_scene_to_file("res://screens/hub.tscn")))
	col.add_child(top)
	col.add_child(UI.label("Pick the karma and both sides' moves in the order they are played, then press Play. Red is a Shedding move, green a Shielding move. Words are the approved fight captions.", 18, UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT, 1100))

	var row := UI.hbox(14)
	row.add_child(UI.label("Karma:", 20))
	karma_pick = OptionButton.new()
	for k in t.karmas:
		karma_pick.add_item(String(k["name"]))
	karma_pick.item_selected.connect(func(_i: int) -> void: random_karma_four())
	row.add_child(karma_pick)
	row.add_child(UI.label("Mode:", 20))
	mode_pick = OptionButton.new()
	mode_pick.add_item("Kid mode")
	mode_pick.add_item("Standard mode")
	row.add_child(mode_pick)
	col.add_child(row)

	col.add_child(UI.label("Your moves, round 1 to 4 (\"none\" = you have no move left):", 20, UI.GOLD))
	var crow := UI.hbox(10)
	for i in range(4):
		var o := move_menu(true)
		child_picks.append(o)
		crow.add_child(o)
	col.add_child(crow)
	col.add_child(UI.label("Gunas already freed (each boosts your copy of that karma's signature move):", 20, UI.GOLD))
	var grid := GridContainer.new()
	grid.columns = 4
	for k in t.karmas:
		var cb := CheckBox.new()
		cb.text = "%s (%s)" % [k["guna"], k["signature"]]
		guna_boxes[k["name"]] = cb
		grid.add_child(cb)
	col.add_child(grid)
	col.add_child(UI.label("The karma's moves, round 1 to 4 (its signature is always one of them):", 20, UI.GOLD))
	var krow := UI.hbox(10)
	for i in range(4):
		var o := move_menu(false)
		karma_picks.append(o)
		krow.add_child(o)
	krow.add_child(UI.button("Random line-up", random_karma_four, 18))
	col.add_child(krow)
	var buttons := UI.hbox(12)
	buttons.add_child(UI.button("Play", play))
	col.add_child(buttons)
	out = RichTextLabel.new()
	out.fit_content = true
	out.bbcode_enabled = true
	out.add_theme_font_size_override("normal_font_size", 20)
	out.add_theme_font_size_override("bold_font_size", 20)
	out.custom_minimum_size = Vector2(600, 200)
	col.add_child(out)
	set_child(child_picks[0], "Push")
	set_child(child_picks[1], "Jelly")
	set_child(child_picks[2], "Stomp")
	set_child(child_picks[3], "Heal")
	rng.randomize()
	random_karma_four()


func move_menu(with_none: bool) -> OptionButton:
	var o := OptionButton.new()
	if with_none:
		o.add_item("none")
	for m in t.move_order:
		o.add_item(m)
	o.custom_minimum_size = Vector2(170, 0)
	return o


func set_child(o: OptionButton, move: String) -> void:
	for i in range(o.item_count):
		if o.get_item_text(i) == move:
			o.select(i)


func random_karma_four() -> void:
	var k := karma_pick.get_item_text(karma_pick.selected)
	var four := KarmaLineup.pick(t, k, rng)
	four.shuffle()
	for i in range(4):
		set_child(karma_picks[i], four[i])


func play() -> void:
	var karma := karma_pick.get_item_text(karma_pick.selected)
	var mode := "kid" if mode_pick.selected == 0 else "standard"
	var child: Array[String] = []
	for o in child_picks:
		var m := o.get_item_text(o.selected)
		if m != "none":
			child.append(m)
	var kfour: Array[String] = []
	for o in karma_picks:
		kfour.append(o.get_item_text(o.selected))
	var defeated: Array[String] = []
	for k in guna_boxes:
		if (guna_boxes[k] as CheckBox).button_pressed:
			defeated.append(String(k))
	var problems := check(karma, child, kfour)
	if problems != "":
		out.text = "[color=#ffb3b3]%s[/color]" % problems
		return
	var f := FightState.start(t, karma, child, kfour, Boosts.boosted_moves(t, defeated))
	var lines: Array[String] = [FightWords.opening(t, karma), t.say("fight_before")]
	var i := 0
	var last := {}
	while not f.is_over():
		var cm := child[i] if i < child.size() else ""
		last = f.play_round_with(t, cm, kfour[i])
		lines.append("[b]" + t.say("fight_round", {"n": i + 1}) + "[/b]")
		lines.append_array(FightWords.round_lines(t, last, karma, defeated))
		lines.append("[color=#b9a2ff]Energy: you %d, karma %d[/color]" % [f.child_energy, f.karma_energy])
		i += 1
	lines.append_array(FightWords.end_lines(t, last, karma, mode, ""))
	out.text = "\n".join(lines)


func check(karma: String, child: Array[String], kfour: Array[String]) -> String:
	if child.is_empty():
		return "Pick at least one move for yourself."
	var seen := {}
	for m in child:
		if seen.has(m):
			return "Each of your moves can be used once in a fight. %s is picked twice." % m
		seen[m] = true
	if not LineupRules.is_legal(t, child, child):
		return "Your line-up needs at least 1 Shedding move and at most 3 Shielding moves (REQ-FIGHT-04)."
	var kseen := {}
	for m in kfour:
		if kseen.has(m):
			return "The karma uses each move once. %s is picked twice." % m
		kseen[m] = true
	var sig := String(t.karma_by_name[karma]["signature"])
	if not kfour.has(sig):
		return "%s always takes its signature move, %s (REQ-FIGHT-12)." % [karma, sig]
	var pool := KarmaLineup.pool(t, karma)
	for m in kfour:
		if m != sig and not pool.has(m):
			return "%s picks only from its signature, its borrowed move and the six basic moves. %s is not one of them." % [karma, m]
	if not LineupRules.is_legal(t, kfour, kfour):
		return "The karma's line-up needs at least 1 Shedding move (REQ-FIGHT-04)."
	return ""
