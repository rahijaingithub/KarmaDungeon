class_name PrefightPopup
extends ScreenBase
## Choose 4 moves before a fight (REQ-FIGHT-16 to -20). Shown only when more than 4
## moves are held. At least 1 Shedding move; the last fight's moves start chosen at
## the bottom; tap a move to take it out or put it in; 20 seconds, then the last
## fight's 4 moves are used (DEC-045 fills any gap). The time counts on the combat
## clock (DEC-046).

var karma := ""
var held: Array[String] = []
var last_four: Array[String] = []
var tray: Array[String] = []
var boosted: Array[String] = []
var defeated: Array = []
var ring: Ring
var tray_box: HBoxContainer
var go: Button
var seconds := 0.0
var buttons := {}


static func make(karma_name: String, run: RunState) -> PrefightPopup:
	var p := PrefightPopup.new()
	p.karma = karma_name
	p.held = run.held.duplicate()
	p.last_four = run.last_four.duplicate()
	p.boosted = run.boosted(Game.tables())
	p.defeated = run.defeated.duplicate()
	return p


func _ready() -> void:
	tray = LineupRules.first_tray(last_four, held)
	add_child(UI.backdrop(Color(0.03, 0.03, 0.1, 0.65)))
	var p := UI.panel()
	var col := UI.vbox(12)
	col.custom_minimum_size = Vector2(900, 0)
	col.add_child(UI.label(say("prefight_title_claude"), 30, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UI.label(say("fight_opens", {"karma": karma, "move": t.karma_by_name[karma]["signature"]}), 20, UI.CREAM, HORIZONTAL_ALIGNMENT_CENTER))
	var grid := GridContainer.new()
	grid.columns = 5
	var order: Array[String] = []
	for m in held:
		if t.is_shedding(m):
			order.append(m)
	for m in held:
		if not t.is_shedding(m):
			order.append(m)
	for m in order:
		var b := UI.move_button(Boosts.shown_name(t, m, defeated), t.is_shedding(m), func() -> void: toggle(m), 18)
		b.custom_minimum_size = Vector2(168, 56)
		if boosted.has(m):
			b.tooltip_text = m
			b.text = "%s\n(%s)" % [Boosts.guna_name(t, m), m]
		grid.add_child(b)
		buttons[m] = b
	col.add_child(grid)
	col.add_child(UI.label(say("prefight_four_claude"), 20, UI.GOLD))
	tray_box = UI.hbox(10)
	tray_box.custom_minimum_size = Vector2(0, 60)
	col.add_child(tray_box)
	var row := UI.hbox(20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	go = UI.button(say("prefight_go_claude"), func() -> void: close(tray), 26)
	go.custom_minimum_size = Vector2(220, 56)
	row.add_child(go)
	ring = Ring.new()
	ring.custom_minimum_size = Vector2(80, 80)
	row.add_child(ring)
	col.add_child(row)
	p.add_child(col)
	add_child(UI.centre(p))
	ring.start(float(t.timers["pre_fight_seconds"]))
	ring.finished.connect(func() -> void: close(LineupRules.timeout_lineup(t, last_four, held)))
	refresh()
	go.grab_focus()
	Sound.play("prefight_open")


func _process(delta: float) -> void:
	seconds += delta


func toggle(m: String) -> void:
	if tray.has(m):
		tray.erase(m)
	elif tray.size() < 4:
		tray.append(m)
	refresh()


func refresh() -> void:
	for c in tray_box.get_children():
		c.queue_free()
	for m in tray:
		var b := UI.move_button(Boosts.shown_name(t, m, defeated), t.is_shedding(m), func() -> void: toggle(m), 18)
		b.custom_minimum_size = Vector2(160, 52)
		tray_box.add_child(b)
	for m in buttons:
		(buttons[m] as Button).modulate = Color(1, 1, 1, 0.45) if tray.has(m) else Color.WHITE
	go.disabled = not (tray.size() == 4 and LineupRules.is_legal(t, tray, held))


func close(four: Array[String]) -> void:
	ring.stop()
	finish({"go": "fight", "four": four, "seconds": seconds})
