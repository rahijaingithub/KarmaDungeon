class_name FameScreen
extends ScreenBase
## The Hall of Fame (REQ-END-05 to -09): the top ten for kid mode and for standard
## mode, kept on this computer. Each row: the place, the child's cube, the name and
## the score. The new score is marked.

var mode := "kid"
var key := ""


static func make(run_mode: String, profile_id: String) -> FameScreen:
	var s := FameScreen.new()
	s.mode = run_mode
	s.key = profile_id
	return s


func _ready() -> void:
	night_backdrop()
	heading(say("fame_title_claude"))
	Sound.play("fame_entry")
	var row := UI.hbox(40)
	var entries := Session.fame_entries()
	for m in ["kid", "standard"]:
		var col := UI.vbox(6)
		col.custom_minimum_size = Vector2(460, 0)
		col.add_child(UI.label(say("mode_kid" if m == "kid" else "mode_standard"), 28, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		for r in HallOfFame.build(entries, m):
			var line := UI.hbox(10)
			var mark: bool = m == mode and r["key"] == key
			line.add_child(UI.label("%d." % int(r["place"]), 22, UI.GOLD))
			line.add_child(CubeIcon.make(Color(String(r["colour"])), 36))
			var n := UI.label(String(r["name"]), 22, Color("#7dffb0") if mark else UI.CREAM)
			n.custom_minimum_size = Vector2(240, 0)
			line.add_child(n)
			line.add_child(UI.label(str(r["score"]) + ("  ★" if mark else ""), 22, Color("#7dffb0") if mark else UI.CREAM))
			col.add_child(line)
		row.add_child(col)
	var c := UI.centre(row)
	c.offset_top = 40
	add_child(c)
	var b := UI.button(say("card_go_claude"), func() -> void: finish({"go": "next"}), 24)
	b.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	b.position = Vector2(-90, -80)
	add_child(b)
	b.grab_focus()
