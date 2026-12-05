class_name ProfilesScreen
extends ScreenBase
## Pick your character, or make a new one (REQ-START-08, -09, -10). A scrolling row
## of cards with a search bar; works with 20 to 30 players. Removing a player needs
## the button held for 20 seconds.

var search: LineEdit
var row: HBoxContainer
var scroll: ScrollContainer
var holding: Dictionary = {}   # {id, ring, button}


func _ready() -> void:
	night_backdrop()
	heading(say("profiles_title_claude"))
	back_button(func() -> void: finish({"go": "back"}))
	search = LineEdit.new()
	search.placeholder_text = say("search_claude")
	search.custom_minimum_size = Vector2(420, 48)
	search.set_anchors_preset(Control.PRESET_CENTER_TOP)
	search.position = Vector2(-210, 100)
	search.text_changed.connect(func(_s: String) -> void: fill())
	add_child(search)
	scroll = ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_top = 180
	scroll.offset_bottom = -60
	scroll.offset_left = 40
	scroll.offset_right = -40
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	row = UI.hbox(18)
	scroll.add_child(row)
	if not Session.bad_files.is_empty():
		var l := UI.label(say("cannot_open_profile_claude"), 18, Color("#ffb3b3"), HORIZONTAL_ALIGNMENT_CENTER)
		l.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		l.position = Vector2(-200, -50)
		add_child(l)
	fill()
	(row.get_child(0) as Control).grab_focus()


func fill() -> void:
	for c in row.get_children():
		c.queue_free()
	var newp := UI.button("+\n" + say("new_player_claude"), func() -> void: finish({"go": "new"}), 24)
	newp.custom_minimum_size = Vector2(220, 330)
	row.add_child(newp)
	var names := []
	for p in Session.profiles:
		names.append(p["name"])
	var shown := Names.search(names, search.text)
	for p in Session.profiles:
		if shown.has(p["name"]):
			row.add_child(card(p))


func card(p: Dictionary) -> Control:
	var box := UI.vbox(6)
	var b := Button.new()
	b.custom_minimum_size = Vector2(230, 280)
	var id := String(p["id"])
	b.pressed.connect(func() -> void: finish({"go": "chosen", "id": id}))
	var inner := UI.vbox(4)
	inner.set_anchors_preset(Control.PRESET_FULL_RECT)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.offset_top = 10
	var icon := CubeIcon.make(Color(String(p["colour"])), 90)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	inner.add_child(icon)
	inner.add_child(UI.label(String(p["name"]), 26, UI.INK, HORIZONTAL_ALIGNMENT_CENTER))
	var run = p.get("run")
	var run_text := say("card_no_run_claude")
	if run is Dictionary and not bool(run.get("finished", false)):
		var r := RunState.from_dict(t, run)
		run_text = say("card_run_claude", {"n": r.defeated.size(), "score": r.score()})
	inner.add_child(UI.label(run_text, 15, UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 210))
	var best: Dictionary = p.get("best", {})
	for mode in ["kid", "standard"]:
		var m: Dictionary = best.get(mode, {})
		var txt := say("card_best_claude", {"mode": say("card_kid_claude") if mode == "kid" else say("card_standard_claude"),
			"best": ("%d, %s" % [int(m["score"]), Main.clock_text(int(m.get("seconds", 0)))]) if m.has("score") else "-"})
		inner.add_child(UI.label(txt, 15, UI.INK, HORIZONTAL_ALIGNMENT_CENTER))
	for c in inner.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(inner)
	box.add_child(b)
	var hold := UI.hbox(6)
	var rm := UI.button(say("remove_hold_claude"), func() -> void: pass, 15)
	rm.button_down.connect(func() -> void: start_hold(id, rm))
	rm.button_up.connect(stop_hold)
	rm.focus_exited.connect(stop_hold)
	hold.add_child(rm)
	box.add_child(hold)
	return box


func start_hold(id: String, b: Button) -> void:
	stop_hold()
	var ring := Ring.new()
	ring.custom_minimum_size = Vector2(44, 44)
	ring.colour = Color("#ff9c9c")
	b.get_parent().add_child(ring)
	ring.start(float(t.timers["remove_hold_seconds"]))
	ring.finished.connect(func() -> void:
		Session.remove_player(id)
		holding = {}
		fill()
		(row.get_child(0) as Control).grab_focus())
	holding = {"id": id, "ring": ring}
	Sound.play("ui_hold")


func stop_hold() -> void:
	if holding.has("ring") and is_instance_valid(holding["ring"]):
		(holding["ring"] as Ring).stop()
		(holding["ring"] as Node).queue_free()
	holding = {}


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back") and not search.has_focus():
		get_viewport().set_input_as_handled()
		finish({"go": "back"})
	# A controller holds A on the remove button.
	var f := get_viewport().gui_get_focus_owner()
	if f is Button and (f as Button).text == say("remove_hold_claude"):
		if event.is_action_pressed("choose"):
			(f as Button).button_down.emit()
		elif event.is_action_released("choose"):
			stop_hold()
