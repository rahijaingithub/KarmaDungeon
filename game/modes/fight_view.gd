class_name FightView
extends Node3D
## The fight in its own view (REQ-DUN-14, -15; REQ-FIGHT-01 to -29). A side view with
## the two cubes facing each other; the camera rests there and may move a little
## during a move (REQ-FIGHT-21; DEC-067). Buttons for both sides' four moves, red for
## Shedding and green for Shielding, the round, the combat clock, energy dots and a
## caption each round (REQ-FIGHT-22). Moves are chosen blind: both sides pick, then
## both are shown (REQ-FIGHT-03). Every result comes from FightState (rules).

signal ended(result: Dictionary)

# Matched by eye to the video's fight frames: cubes about a fifth of the picture
# high, a third and two thirds across (Claude's tuning).
const CHILD_X := -1.8
const KARMA_X := 1.8

var t: Tables
var karma := ""
var four: Array[String] = []
var fs: FightState
var child: CubeActor
var foe: CubeActor
var child_colour: Color
var camera: Camera3D
var ui: CanvasLayer
var round_label: Label          # the round and the combat clock, top right (as in the video)
var round_text := ""
var boost_tags: Array[Label] = []  # "Guna boost" and "Signature boost" during a round
var used: Dictionary = {}       # move -> true, for both sides (shown dim, "USED")
var caption: Label
var child_dots: Array[Panel] = []
var karma_dots: Array[Panel] = []
var child_buttons: Dictionary = {}
var karma_buttons: Dictionary = {}
var busy := true                # no move can be chosen until round 1 starts (the opening words)
var round_started := 0          # the round on screen: set when a round starts, kept while its result shows
var paused := false
var away := false               # the game window or browser tab is not in front
var max_clock_step := 0.25      # data/tuning.json fight_clock_max_step
var round_time := 0.0
var shown_clock := 0.0
var rng := RandomNumberGenerator.new()
var defeated: Array = []
var boosted: Array[String] = []
var mode := "kid"
var cam_home := Vector3(0, 1.7, 8.0)
var finished := false
var stop_box: Control           # "Stop for now?" while it is open


static func make(karma_name: String, child_four: Array[String], cube_colour: Color) -> FightView:
	var f := FightView.new()
	f.t = Game.tables()
	f.karma = karma_name
	f.four = child_four
	f.child_colour = cube_colour
	return f


func _ready() -> void:
	rng.randomize()
	var run := Session.run
	mode = run.mode
	defeated = run.defeated.duplicate()
	boosted = run.boosted(t)
	shown_clock = run.combat_seconds
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	max_clock_step = float(tuning.get("fight_clock_max_step", {}).get("value", 0.25))
	var kfour := KarmaLineup.pick(t, karma, rng)
	fs = FightState.start(t, karma, four, kfour, boosted)
	_build_arena()
	_build_ui()
	_say(FightWords.opening(t, karma))
	MoveFx.on_touch = _on_touch
	Sound.music("combat")
	Sound.play("fight_start")
	Sound.karma("karma_voice", karma)
	await MoveFx.wait(self, 1.6)
	if not is_inside_tree():
		return
	_say(before_words())
	await MoveFx.wait(self, 1.3)
	_next_round()


func _exit_tree() -> void:
	if MoveFx.on_touch == _on_touch:
		MoveFx.on_touch = Callable()


## The words before round 1. The approved line says each side takes four moves; a
## child with fewer than four is told how many they take (DEC-057: the cube then
## rests while the karma plays).
func before_words() -> String:
	if four.size() < int(t.fight["moves_per_side"]):
		return t.say("fight_before_few_claude", {"n": four.size()})
	return t.say("fight_before")


func show_number(key: String, fallback: float) -> float:
	var s: Dictionary = t.fight.get("show", {})
	return float((s.get(key, {}) as Dictionary).get("value", fallback))


## The fight room of the approved video: the dungeon's own stone walls, a slab floor
## in the colour of the karma's arm, a plaster roof, the round rug, mushrooms and
## lanterns, a warm light over the rug and a soft light on the two cubes (prototypes/
## move_samples/index.html buildFightRoom, lines 1925-2030; side view). The sample's
## cubes are 1.67 times this game's, so its distances are multiplied by K here.
const K := 0.6


func _build_arena() -> void:
	var env := WorldEnvironment.new()
	env.environment = Look.environment()
	Look.filmic(env.environment, "fight_exposure")
	add_child(env)
	var sun := Look.sun()
	sun.light_energy = 0.16
	sun.rotation_degrees = Vector3(-55, -30, 0)
	add_child(sun)
	var kd: Dictionary = t.karma_by_name[karma]
	var kcol := Color(String(kd["colour"]))
	var x0 := -8.5 * K
	var x1 := 8.5 * K
	var z0 := -5.0 * K
	var z1 := 11.0
	var wh := 4.3
	var w := x1 - x0
	var dz := z1 - z0
	var tint := Color(String(t.palette["arm_tints"].get(kd.get("arm", "north"), "#6f7fd8")))
	var mixv: Array = t.palette.get("look", {}).get("combat_floor_mix", ["#2b1f4a", 0.3])
	var floor_col := tint.lerp(Color(String(mixv[0])), float(mixv[1]))
	add_child(Shapes.box(Vector3(w + 1, 0.2, dz + 1), Shapes.surface(floor_col, "slab", Vector2(4.2, 4.2), 0.55), Vector3(0, -0.1, (z0 + z1) / 2.0)))
	var stone := Shapes.surface(Look.colour("wall"), "stone", Vector2(2.6, 2.6), 0.82).with("moss", 1.0)
	add_child(Shapes.box(Vector3(w + 0.7, wh, 0.34), stone, Vector3(0, wh / 2.0, z0 - 0.17)))
	var trim := Shapes.surface(Look.colour("wall_cap"), "carved", Vector2(1.7, 1.7), 0.75)
	var foot := Shapes.surface(Look.colour("wall_cap").darkened(0.12), "carved", Vector2(1.7, 1.7), 0.8).with("moss", 0.75)
	for along: Array in [[0.0, Vector3(0, 0, z0 - 0.17), w + 0.4], [PI * 0.5, Vector3(x0 - 0.17, 0, (z0 + z1) / 2.0), dz], [PI * 0.5, Vector3(x1 + 0.17, 0, (z0 + z1) / 2.0), dz]]:
		var at: Vector3 = along[1]
		if float(along[0]) > 0.0:
			add_child(Shapes.box(Vector3(0.34, wh, dz), stone, at + Vector3(0, wh / 2.0, 0)))
		for bar: Array in [[0.50, 0.42, 0.06, 0.06, foot], [0.46, 0.12, 0.05, wh - 0.30, trim], [0.56, 0.20, 0.06, wh - 0.02, trim]]:
			var m := Shapes.mesh(Props.moulding(float(along[2]), float(bar[0]), float(bar[1]), float(bar[2])), bar[4], at + Vector3(0, float(bar[3]), 0))
			m.rotation.y = float(along[0])
			add_child(m)
	add_child(Shapes.box(Vector3(w + 1.2, 0.2, dz + 1.2), Shapes.surface(Look.colour("roof"), "plaster", Vector2(3.4, 3.4), 0.9), Vector3(0, wh + 0.24, (z0 + z1) / 2.0)))
	var wood := Shapes.surface(Look.colour("beam", "#8f5f3c"), "wood", Vector2(1.9, 0.95), 0.75, Paint.Map.OBJECT)
	for k in range(4):
		add_child(Shapes.mesh(Shapes.rounded_box(Vector3(w + 0.2, 0.24, 0.26), 0.035, 2), wood, Vector3(0, wh - 0.02, z0 + 0.7 + k * 2.2)))
	# The room's name high on the back wall (sample: side view).
	var room_sign := Shapes.sign_label(karma + " Room", 40)
	room_sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	room_sign.position = Vector3(-0.1, wh - 1.0, z0 + 0.12)
	room_sign.pixel_size = 0.0066
	Props.name_board(room_sign, 0.0)
	add_child(room_sign)
	add_child(Props.rug(2.3))
	# The pillar by the back wall that a covered cube wanders into (Combat §3).
	var pillar := Props.pillar(wh - 0.1, 0.24)
	pillar.position = Vector3(KARMA_X - 0.3, 0, z0 + 0.42)
	add_child(pillar)
	_build_mushrooms(x0, x1, z0, z1)
	# Two paper lanterns under the roof (sample: side view).
	var lant: Array = t.palette.get("look", {}).get("lanterns", ["#ffc98a", "#ffb0cf"])
	for i in range(2):
		var lp := Vector3((-4.9 if i == 0 else 4.9) * K, wh - 0.85 * K - 0.2, -3.2 * K)
		var l := Props.lantern(Color(String(lant[i])), 0.23, 0.75, 1.3)
		l.position = lp - Vector3(0, 0.12, 0)
		add_child(l)
		var ray := Props.beam(lp.y - 0.1, 0.18, 1.2, Color("#ffe9c4"), 0.30)
		ray.position = lp - Vector3(0, 0.3, 0)
		add_child(ray)
	# A warm light over the rug, and a soft light from the camera's side on the cubes.
	var key := OmniLight3D.new()
	key.light_color = Color("#ffe2b0")
	key.light_energy = Look.number("fight_key_light", 6.0)
	key.omni_range = 16.8
	key.omni_attenuation = 1.5
	key.position = Vector3(-0.3 * K, wh - 0.7 * K, 1.2 * K)
	add_child(key)
	var spot := SpotLight3D.new()
	spot.light_color = Color("#fff0dc")
	spot.light_energy = Look.number("fight_spot_light", 10.0)
	spot.spot_range = 13.2
	spot.spot_angle = 24.0
	spot.spot_angle_attenuation = 0.6
	spot.spot_attenuation = 1.4
	spot.position = Vector3(0, 5.6 * K, 10.5 * K)
	add_child(spot)
	spot.look_at(Vector3(0, 1.0 * K, 0), Vector3.UP)
	child = CubeActor.make(child_colour)
	child.position = Vector3(CHILD_X, 0, 0)
	# Turned from the camera toward the other cube so the two look at each other
	# (owner, final_fights: "cube should look each other"); the face still shows.
	var turn := show_number("cube_turn", 0.85)
	child.rotation.y = turn
	child.set_meta("home", child.position)
	add_child(child)
	foe = CubeActor.make(kcol, karma)
	foe.position = Vector3(KARMA_X, 0, 0)
	foe.rotation.y = -turn
	foe.set_meta("home", foe.position)
	foe.set_face("open")
	add_child(foe)
	if Session.run.kevalgyan:
		child.set_glow(true, Color("#ffe9a8"), 0.6)
	camera = Camera3D.new()
	camera.fov = 42
	WideView.under(camera)
	add_child(camera)
	camera.position = cam_home
	camera.look_at(Vector3(0, 2.75 * K, 0))
	camera.current = true


## Mushrooms in pairs along the foot of the walls, with a gap where a covered cube
## bumps into the wall (sample lines 1980-1985).
func _build_mushrooms(x0: float, x1: float, z0: float, z1: float) -> void:
	var cols: Array = t.palette.get("look", {}).get("mushroom_caps", ["#ff9ec4"])
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var made: Array = []
	var tufts: Array = []
	var spots: Array = []
	var x := x0 + 0.9 * K
	while x < x1 - 0.3 * K:
		if absf(absf(x) - 2.6 * K) >= 1.55 * K:
			spots.append([x, z0 + 0.6 * K + r.randf() * 0.2 * K, false])
		x += 1.6 * K
	var z := z0 + 1.3 * K
	while z < z1 - 0.3 * K:
		spots.append([x0 + 0.6 * K + r.randf() * 0.2 * K, z, true])
		spots.append([x1 - 0.6 * K - r.randf() * 0.2 * K, z, true])
		z += 1.6 * K
	var n := 0
	for sp in spots:
		for k in range(2):
			var sc := 0.55 + r.randf() * 0.25 if k == 1 else 0.85 + r.randf() * 0.45
			var al := ((r.randf() - 0.5) * 0.9 + k * 0.5) * K
			var along := bool(sp[2])
			var px := float(sp[0]) + (0.0 if along else al)
			var pz := float(sp[1]) + (al if along else k * 0.15 * K)
			var turn := Basis.from_euler(Vector3(0.08 * sin(px * 9.0), px * 5.0 + pz, 0.08 * cos(pz * 9.0)))
			made.append([Transform3D(turn.scaled(Vector3.ONE * sc), Vector3(px, 0.0, pz)), String(cols[(n + k * 2) % cols.size()])])
			for g in range(2):
				var gx := px + (0.0 if along else r.randf_range(-0.45, 0.45))
				var gz := pz + (r.randf_range(-0.45, 0.45) if along else -0.12)
				tufts.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.8, 1.4)), Vector3(gx, 0, gz)))
		n += 1
	add_child(Props.mushrooms(made, Look.colour("mushroom_glow")))
	add_child(Shapes.batch(Props.tuft_mesh(), Shapes.mat(Look.colour("grass", "#5fae58"), 0.8), tufts))


## The fight screen of the approved video (prototypes/move_samples/index.html
## fightOverlay, lines 2241-2299), drawn 4/3 bigger for this game's 1280 x 720
## screen: the karma and its signature move top left, the round and the clock top
## right, both sides' energy dots, each side's moves in a column (red Shedding, green
## Shielding, a star when boosted, dim and "USED" once played), the caption below.
## The colours are as they appear in the video, which carries look C's colour grade
## over its whole picture (measured from the video's frames).
const SX := 1280.0 / 960.0
const DARK := Color(6 / 255.0, 14 / 255.0, 39 / 255.0, 0.88)
const SHED_FILL := Color("#ff3a0d")
const SHIELD_FILL := Color("#01ae59")
const GOLD_TEXT := Color("#ffd23f")
const DOT_EMPTY := Color("#121a40")   # an empty energy dot
const DOT_CONTRAST := 4.5             # full against empty, as for small text (WCAG AA); Claude's choice


## Pins a control to the top right corner, x and y in from the edges; it grows left.
func _top_right(c: Control, x: float, y: float) -> void:
	c.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	c.offset_right = -x
	c.offset_left = -x
	c.offset_top = y


func _strip(text: String, px: int, colour: Color = UI.CREAM) -> Label:
	var l := UI.label(text, px, colour)
	l.add_theme_stylebox_override("normal", UI.box(DARK, Color(0, 0, 0, 0), 0, int(10 * SX), int(10 * SX)))
	return l


func _build_ui() -> void:
	ui = CanvasLayer.new()
	ui.layer = 2
	ui.process_mode = Node.PROCESS_MODE_ALWAYS     # the boxes answer while the round is stopped
	add_child(ui)
	var root := Control.new()
	root.theme = UI.theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	var title := _strip(t.say("fight_title_video", {"karma": karma, "move": fs.signature}), int(18 * SX))
	title.position = Vector2(12, 10) * SX
	root.add_child(title)
	round_label = _strip("", int(18 * SX))
	_top_right(round_label, 12 * SX, 10 * SX)
	root.add_child(round_label)
	# Energy dots: "You" left, "Karma" right.
	var kpip := pip_colour(Color(String(t.karma_by_name[karma]["colour"])))
	for side in [0, 1]:
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UI.box(DARK, Color(0, 0, 0, 0), 0, int(10 * SX), int(8 * SX)))
		row.custom_minimum_size = Vector2(236, 36) * SX
		var hb := UI.hbox(int(8 * SX))
		var lab := UI.label(t.say("fight_you_video" if side == 0 else "fight_karma_video"), int(15 * SX))
		lab.custom_minimum_size.x = 66 * SX
		hb.add_child(lab)
		for i in range(int(t.fight["energy_cap"])):
			var d := Panel.new()
			d.custom_minimum_size = Vector2(18, 18) * SX
			d.set_meta("on", pip_colour(child_colour) if side == 0 else kpip)
			hb.add_child(d)
			(child_dots if side == 0 else karma_dots).append(d)
		row.add_child(hb)
		if side == 0:
			row.position = Vector2(12, 56) * SX
		else:
			_top_right(row, 12 * SX, 56 * SX)
		root.add_child(row)
	for side in [0, 1]:
		var tag := UI.label(t.say("guna_boost_video" if side == 0 else "signature_boost_video"), int(14 * SX), Color("#2b1a00"))
		tag.add_theme_stylebox_override("normal", UI.box(Color("#ffd84a"), Color(0, 0, 0, 0), 0, int(8 * SX), int(14 * SX)))
		tag.visible = false
		if side == 0:
			tag.position = Vector2(256, 60) * SX
		else:
			_top_right(tag, 256 * SX, 60 * SX)
		root.add_child(tag)
		boost_tags.append(tag)
	# The two columns of moves.
	for side in [0, 1]:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", int(5 * SX))
		var head := UI.label(t.say("your_moves_video" if side == 0 else "karma_moves_video"), int(13 * SX))
		head.add_theme_stylebox_override("normal", UI.box(DARK, Color(0, 0, 0, 0), 0, int(6 * SX), int(8 * SX)))
		head.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if side == 0 else Control.SIZE_SHRINK_END
		col.add_child(head)
		var moves: Array[String] = four if side == 0 else fs.karma_four
		var any_star := false
		for m in moves:
			var star := boosted.has(m) if side == 0 else m == fs.signature
			any_star = any_star or star
			var b := _chip(m, side, star)
			b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if side == 0 else Control.SIZE_SHRINK_END
			col.add_child(b)
			if side == 1:
				b.focus_mode = Control.FOCUS_NONE
				b.mouse_filter = Control.MOUSE_FILTER_IGNORE
				karma_buttons[m] = b
			else:
				b.pressed.connect(func() -> void: _choose(m))
				child_buttons[m] = b
		if any_star:
			var legend := UI.label(t.say("star_guna_video" if side == 0 else "star_signature_video"), int(13 * SX))
			legend.add_theme_stylebox_override("normal", UI.box(DARK, Color(0, 0, 0, 0), 0, int(6 * SX), int(8 * SX)))
			legend.size_flags_horizontal = head.size_flags_horizontal
			col.add_child(legend)
		col.custom_minimum_size.x = 140 * SX
		if side == 0:
			col.position = Vector2(12, 100) * SX
		else:
			_top_right(col, 12 * SX, 100 * SX)
		root.add_child(col)
	caption = _strip("", int(21 * SX))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	caption.grow_horizontal = Control.GROW_DIRECTION_BOTH
	caption.grow_vertical = Control.GROW_DIRECTION_BEGIN
	caption.position = Vector2(0, -22 * SX)
	root.add_child(caption)
	_update_dots()
	_update_clock()


## One move button in the video's style: the move's name, and under it what kind of
## move it is; a boosted move shows its Guna's name on top.
func _chip(m: String, side: int, star: bool) -> Button:
	var shed := t.is_shedding(m)
	var b := Button.new()
	b.custom_minimum_size = Vector2(118, 52) * SX
	b.set_meta("move", m)
	b.set_meta("side", side)
	b.set_meta("star", star)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 0)
	var boosted_card := side == 0 and boosted.has(m)
	if boosted_card:
		# Three lines: the Guna's name, the move, its kind. Late in a run a long Guna
		# name ("Avagahanatva") ran over the card's top edge and under the corner mark
		# (long play, 9 Dec), so the lines are a little smaller, and the name shrinks to
		# fit between the marks.
		var gname := Boosts.guna_name(t, m)
		box.add_child(UI.label(gname, chip_text_size(gname, 13.0), Color("#fff0b0"), HORIZONTAL_ALIGNMENT_CENTER))
		box.add_child(UI.label(m, int(11 * SX), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		# A long name ("Shape-Shift", "Hot and Cold") shrinks a little to keep clear of
		# the corner mark.
		var nl := UI.label(m, chip_text_size(m, 15.0), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		box.add_child(nl)
	# The kind label is bigger and bolder, and every word on the card has a dark edge,
	# so it reads on the red and green; a shape mark in the corner (a point for
	# Shedding, a shield for Shielding) tells the two kinds apart without colour, for
	# a child who cannot tell red from green (wide test, 9 Dec).
	var kind := UI.label(t.say("shedding_move_video" if shed else "shielding_move_video"),
			int((11 if boosted_card else 13) * SX), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	kind.add_theme_font_override("font", Fonts.weight(700))
	kind.name = "Kind"
	box.add_child(kind)
	for l in box.get_children():
		(l as Label).mouse_filter = Control.MOUSE_FILTER_IGNORE
		(l as Label).add_theme_color_override("font_outline_color", Color("#3a0a00") if shed else Color("#00301a"))
		(l as Label).add_theme_constant_override("outline_size", int(4 * SX))
	b.add_child(box)
	var mark := KindMark.new()
	mark.shed = shed
	mark.size = Vector2(12, 12) * SX
	mark.position = Vector2(6, 6) * SX
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(mark)
	if star:
		var st := StarIcon.make(int(20 * SX))
		st.position = Vector2(b.custom_minimum_size.x - 12 * SX, -6 * SX)
		b.add_child(st)
	_style_chip(b, false)
	return b


## The font size (in pixels) for a line on a move card: `want` (in the sample's units)
## or smaller, so the words fit between the corner mark and the star.
static func chip_text_size(text: String, want: float) -> int:
	var room := (118.0 - 2.0 * 18.0) * SX
	var px := int(want * SX)
	var font: Font = UI.theme().default_font
	while px > int(9 * SX) and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + 2.0 * SX > room:
		px -= 1
	return px


## The shape mark on a move card: a point for a Shedding move, a shield for a
## Shielding move, in white with a dark edge. Drawn in code.
class KindMark:
	extends Control
	var shed := true

	func _draw() -> void:
		var w := size.x
		var pts: PackedVector2Array
		if shed:
			pts = PackedVector2Array([Vector2(w * 0.5, 0), Vector2(w, w), Vector2(0, w)])
		else:
			pts = PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, w * 0.55),
					Vector2(w * 0.5, w), Vector2(0, w * 0.55)])
		draw_colored_polygon(pts, Color.WHITE)
		var edge := pts.duplicate()
		edge.append(pts[0])
		draw_polyline(edge, Color(0.1, 0.05, 0.05, 0.9), maxf(1.0, w * 0.12), true)


func _style_chip(b: Button, picked: bool) -> void:
	var shed := t.is_shedding(String(b.get_meta("move")))
	var fill := SHED_FILL if shed else SHIELD_FILL
	var edge := Color("#fff6c2") if picked else (Color("#fff5cf") if shed else Color("#d4ffff"))
	var r := int(10 * SX)
	var normal := UI.box(fill, edge, 4 if picked else 2, r, 0)
	normal.shadow_color = Color(8 / 255.0, 10 / 255.0, 20 / 255.0, 0.55)
	normal.shadow_offset = Vector2(0, 4 * SX)
	var focus := UI.box(fill.lightened(0.08), Color("#fff6c2"), 4, r, 0)
	for st in ["normal", "disabled", "pressed"]:
		b.add_theme_stylebox_override(st, normal)
	b.add_theme_stylebox_override("hover", focus if int(b.get_meta("side")) == 0 else normal)
	b.add_theme_stylebox_override("focus", focus)


## Marks a move as played: dim, and "USED" in place of its kind.
func _mark_used(b: Button) -> void:
	b.modulate = Color(1, 1, 1, 0.36)
	var kind := b.find_child("Kind", true, false) as Label
	if kind != null:
		kind.text = t.say("used_video")


func _say(text: String) -> void:
	caption.text = text


## The moment a Shedding move lands (MoveFx calls this): that side's energy dots
## change now, with the words, and the big "-N" of the video floats up over the cube
## ("0" when it was blocked; sample floatText(), damage(), blocked()).
func _on_touch(other: CubeActor, loss: int) -> void:
	if not is_inside_tree() or (other != child and other != foe):
		return
	for i in range(child_dots.size()):
		if other == child:
			_dot(child_dots[i], i < fs.child_energy, child_colour)
		else:
			_dot(karma_dots[i], i < fs.karma_energy, Color("#ffd23f"))
	float_number(other, loss)


func float_number(over: Node3D, loss: int) -> Label3D:
	var l := Label3D.new()
	l.text = "-%d" % loss if loss > 0 else "0"
	l.font = Fonts.weight(900)
	l.font_size = 96
	l.pixel_size = 0.006
	l.outline_size = 18
	l.outline_modulate = Color("#1c1430")
	# The karma's karma falls away softly (pale), the child's cube takes a red number;
	# a blocked move shows a white 0 (sample lines 865-866, blocked()).
	l.modulate = Color.WHITE if loss <= 0 else (Color("#e6dcff") if over == foe else Color("#ff7a7a"))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 10
	var y0 := 2.9 * K
	l.position = over.position + Vector3(0, y0, 1.2 * K)
	add_child(l)
	var life := show_number("number_seconds", 1.6)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", y0 + 0.9 * K, life * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_interval(life * 0.2)
	tw.tween_property(l, "modulate:a", 0.0, life * 0.3)
	# Its outline goes with it: left behind, it was a dark number on the dark wall.
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, life * 0.3)
	tw.tween_callback(l.queue_free)
	return l


func _update_dots() -> void:
	for i in range(child_dots.size()):
		_dot(child_dots[i], i < fs.child_energy, child_colour)
		_dot(karma_dots[i], i < fs.karma_energy, Color("#ffd23f"))


func _dot(p: Panel, on: bool, _c: Color) -> void:
	var c: Color = p.get_meta("on", _c)
	p.add_theme_stylebox_override("panel", UI.box(c if on else DOT_EMPTY, Color(1, 1, 1, 0.9) if on else Color(150 / 255.0, 160 / 255.0, 200 / 255.0, 0.35), 2, 12, 0))


## The colour of a full energy dot: the side's own colour, made lighter until it
## stands well clear of an empty dot (contrast at least DOT_CONTRAST). Mohaniya's
## near-black dots had read as dark grey beside navy empty ones (2026-12-09).
static func pip_colour(c: Color) -> Color:
	var out := c
	var mix := 0.22
	while contrast(out, DOT_EMPTY) < DOT_CONTRAST and mix < 1.0:
		out = c.lerp(Color.WHITE, mix)
		mix += 0.04
	return out


## The contrast ratio of two colours (WCAG relative luminance; 1 to 21).
static func contrast(a: Color, b: Color) -> float:
	var la := a.get_luminance()
	var lb := b.get_luminance()
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


func _update_clock() -> void:
	var time := Main.clock_text(int(shown_clock + round_time))
	round_label.text = t.say("fight_round_clock_video", {"n": round_shown(), "of": fs.rounds, "time": time})
	round_label.add_theme_color_override("font_color", GOLD_TEXT if not paused and not finished and not busy else Color.WHITE)


## The round shown top right: the one being played, kept while its result is on
## screen, never above the last round (a fight showed "Round 5 of 4", 2026-12-09).
func round_shown() -> int:
	return clampi(round_started, 1, fs.rounds)


func _process(delta: float) -> void:
	if not paused and not finished:
		away = window_away(get_window())
		round_time += clock_step(delta, away, max_clock_step)
		_update_clock()
		_keep_focus()


## How much a frame adds to the combat clock. Nothing while the game is not in front
## (another window, a hidden browser tab), and never more than max_step at once, so
## the time a hidden tab was away is not counted when it comes back (2026-12-09).
static func clock_step(delta: float, is_away: bool, max_step: float) -> float:
	if is_away:
		return 0.0
	return clampf(delta, 0.0, max_step)


## Whether the game is not in front: minimised, or another window or tab has the
## focus. Read every frame from the window itself, not from focus messages: going
## full screen sent a focus-out with no focus-in after it, and the clock stayed
## stopped (wide test, 9 Dec); a fight that began in the background also started
## as "in front".
static func window_away(w: Window) -> bool:
	if w == null:
		return false
	if w.mode == Window.MODE_MINIMIZED:
		return true
	return not w.has_focus()


## Controller A and Enter press the highlighted move. A mouse click on a used move
## (or on nothing) must never leave the highlight where A can't pick a move.
func _keep_focus() -> void:
	if busy or child_buttons.is_empty() or box_elsewhere():
		return
	var f := get_viewport().gui_get_focus_owner()
	if f is Button and child_buttons.values().has(f) and not (f as Button).disabled:
		return
	focus_first_move()


## Whether something outside this fight holds the highlight or a box is open above
## it (a web save warning). The fight then leaves the highlight and the number keys
## alone: it had pulled the highlight back to a move every frame, so Enter played a
## move under the box (code read, 9 Dec).
func box_elsewhere() -> bool:
	if Main.top_box_open():
		return true
	var f := get_viewport().gui_get_focus_owner()
	return f != null and f.is_visible_in_tree() and ui != null and not ui.is_ancestor_of(f)


func focus_first_move() -> void:
	for m in four:
		if fs.child_left.has(m):
			(child_buttons[m] as Button).grab_focus()
			return


func _next_round() -> void:
	if fs.is_over():
		return
	for tag in boost_tags:
		tag.visible = false
	round_started = fs.round_no + 1
	_update_clock()
	_say(t.say("fight_round", {"n": round_started}))
	busy = false
	for m in child_buttons:
		var b: Button = child_buttons[m]
		b.disabled = not fs.child_left.has(m)
		b.focus_mode = Control.FOCUS_NONE if b.disabled else Control.FOCUS_ALL
	if fs.child_left.is_empty():
		# No move left: the child's cube does nothing, the karma still plays (DEC-057).
		busy = true
		await MoveFx.wait(self, 1.0)
		_play("")
		return
	focus_first_move()


func _choose(m: String) -> void:
	if busy or paused or finished or not fs.child_left.has(m):
		return
	busy = true
	Sound.play("fight_pick")
	_play(m)


func _play(m: String) -> void:
	var ev := fs.play_round(t, m, rng)
	var km := String(ev["karma_move"])
	if m != "":
		_style_chip(child_buttons[m], true)
	_style_chip(karma_buttons[km], true)
	boost_tags[0].visible = bool(ev["child_boosted"])
	boost_tags[1].visible = bool(ev["karma_boosted"])
	var lines := FightWords.round_lines(t, ev, karma, defeated)
	_say(lines[0])
	Sound.play("fight_reveal")
	await MoveFx.wait(self, 1.0)
	if bool(ev["child_boosted"]) or bool(ev["karma_boosted"]):
		Sound.play("fight_guna_glow")
	var glow_child := Color(Boosts.glow_colour(t, m)) if bool(ev["child_boosted"]) else Color.TRANSPARENT
	var glow_karma := Color(String(t.karma_by_name[karma]["colour"])).lightened(0.3) if bool(ev["karma_boosted"]) else Color.TRANSPARENT
	# Shields first, then the Shedding moves act.
	var poses: Array = []
	if t.is_shielding(m):
		poses.append([child, m, bool(ev["child_boosted"]), glow_child])
	if t.is_shielding(km):
		poses.append([foe, km, bool(ev["karma_boosted"]), glow_karma])
	for p in poses:
		Sound.play("move_" + String(p[1]).to_lower().replace(" ", "_").replace("-", "_"))
		await MoveFx.shield_on(p[0], p[1], p[2], p[3])
	if int(ev["child_heal"]) > 0 or m == "Heal":
		MoveFx.heal(child)
	if int(ev["karma_heal"]) > 0 or km == "Heal":
		MoveFx.heal(foe)
	camera.create_tween().tween_property(camera, "position", cam_home + Vector3(0, -0.1, -0.6), 0.4)
	if t.is_shedding(m):
		Sound.play("move_" + m.to_lower().replace(" ", "_").replace("-", "_"))
		await MoveFx.shed(child, foe, m, bool(ev["child_boosted"]), glow_child, int(ev["karma_loss"]))
	if t.is_shedding(km):
		Sound.play("move_" + km.to_lower().replace(" ", "_").replace("-", "_"))
		await MoveFx.shed(foe, child, km, bool(ev["karma_boosted"]), glow_karma, int(ev["child_loss"]))
	camera.create_tween().tween_property(camera, "position", cam_home, 0.5)
	if int(ev["child_loss"]) > 0 or int(ev["karma_loss"]) > 0:
		Sound.play("fight_hit")
	elif t.is_shedding(m) or t.is_shedding(km):
		Sound.play("fight_blocked")
	_update_dots()                  # at the latest here; a hit already showed its side's dots
	for i in range(1, lines.size()):
		_say(lines[i])
		await MoveFx.wait(self, 1.1)
	if (fs.child_energy == 1 or fs.karma_energy == 1) and not fs.is_over():
		Sound.play("fight_energy_low")
	for p in poses:
		await MoveFx.shield_off(p[0], p[1], child_colour if p[0] == child else foe.colour)
	if m != "":
		_style_chip(child_buttons[m], false)
		_mark_used(child_buttons[m])
	_style_chip(karma_buttons[km], false)
	_mark_used(karma_buttons[km])
	# The round is finished: its time is saved with the mark (DEC-101).
	Session.fight_round(round_time)
	shown_clock += round_time
	round_time = 0.0
	if fs.is_over():
		_finish(ev)
	else:
		_next_round()


func _finish(ev: Dictionary) -> void:
	finished = true
	var result := fs.result
	var out := Session.fight_end(karma, result, four, fs.child_energy, fs.karma_energy)
	var lines := FightWords.end_lines(t, ev, karma, mode, String(out.get("lost", "")))
	lines.append_array(FightWords.bonus_lines(t, out))
	_say("\n".join(lines))
	match result:
		"won":
			await MoveFx.wait(self, 1.0)
			await defeat_karma()
		"lost":
			Sound.play("fight_lose")
			await MoveFx.wait(self, 2.2)
		"tie":
			Sound.play("fight_tie")
			await MoveFx.wait(self, 2.2)
	if not is_inside_tree():
		return
	if result == "tie":
		var box := Dialogs.confirm(ui, t.say("tie_title"), t.say("tie_again"), t.say("tie_leave"),
			func() -> void: ended.emit({"result": "tie", "again": true, "out": out}),
			func() -> void: ended.emit({"result": "tie", "again": false, "out": out}))
		# "Try again" is highlighted first: a child who presses A tries again rather
		# than leaving by mistake (2026-12-09).
		focus_first_tile(box)
		return
	Dialogs.message(ui, lines, t.say("card_go_claude"), func() -> void: ended.emit({"result": result, "out": out}))


static func focus_first_tile(box: Control) -> ScreenBase.Tile:
	for n in box.find_children("*", "", true, false):
		if n is ScreenBase.Tile:
			(n as ScreenBase.Tile).grab_focus()
			return n
	return null


## The won fight's end, as the approved sample shows it (crumbleKarma(),
## freeNewGuna()): the karma cube shakes a little, then falls away from the top down
## into soft dust of its own colour (it does not wince; north star), and its Guna
## rises out of the dust, grows, floats over to the child's cube, which hops for joy.
func defeat_karma() -> void:
	Sound.play("karma_pop")
	var x0 := foe.position.x
	var shake := show_number("defeat_shake", 0.4)
	var tw := create_tween()
	tw.tween_method(func(p: float) -> void: foe.position.x = x0 + 0.04 * sin(p * 44.0), 0.0, 1.0, shake)
	await tw.finished
	foe.position.x = x0
	var crumble := show_number("defeat_crumble", 1.8)
	var steps := 12
	var tw2 := create_tween().set_parallel(true)
	tw2.tween_property(foe.pivot, "scale", Vector3(CubeActor.SCALE * 0.9, 0.01, CubeActor.SCALE * 0.9), crumble).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	for i in range(steps):
		tw2.tween_callback(func() -> void:
			var p := Fx.dust(foe, foe.colour, 14)
			p.position.y = 1.3 * (1.0 - float(i) / steps)).set_delay(crumble * i / steps)
	await tw2.finished
	foe.pivot.visible = false       # the dust stays: it hangs on the cube's root
	var puff := Fx.dust(foe, foe.colour.lerp(Color.WHITE, 0.45), 30)
	puff.position.y = 0.2
	# The freed Guna.
	var g := GunaLight.make(t, karma)
	g.position = Vector3(x0, 0.4, 0)
	g.scale = Vector3.ONE * 0.01
	add_child(g)
	Sound.play("guna_freed")
	var big := show_number("guna_size_rise", 2.6)
	var tw3 := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var rise := show_number("guna_rise", 1.1)
	tw3.tween_property(g, "position:y", 1.6, rise)
	tw3.tween_property(g, "scale", Vector3.ONE * big, rise)
	await tw3.finished
	Fx.sparkle(g, Color(String(t.karma_by_name[karma]["colour"])).lightened(0.4))
	await MoveFx.wait(self, show_number("guna_hover", 0.8))
	var near := show_number("guna_size_near", 1.8)
	var to_child := show_number("guna_to_child", 1.5)
	var from := g.position
	var to := child.position + Vector3(0.95, 1.8, 0.3)   # beside and above the child, clear of its leaf
	var tw4 := create_tween()
	tw4.tween_method(func(p: float) -> void:
		var e := ease(p, -2.0)
		g.position = from.lerp(to, e) + Vector3(0, 0.55 * sin(PI * e), 0)
		g.scale = Vector3.ONE * lerpf(big, near, e), 0.0, 1.0, to_child)
	await tw4.finished
	# A happy little hop, twice.
	var tw5 := create_tween()
	for i in range(2):
		tw5.tween_property(child, "position:y", 0.45, 0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw5.tween_property(child, "position:y", 0.0, 0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw5.finished
	await MoveFx.wait(self, 0.6)


## Esc or the menu button: the "Stop for now?" box; the clock stops while it is open
## (REQ-FIGHT-29; DEC-086, DEC-095).
func _unhandled_input(event: InputEvent) -> void:
	if finished or paused or box_elsewhere():
		return
	if event.is_action_pressed("menu") or event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		open_stop()
	elif event is InputEventKey and (event as InputEventKey).pressed and not busy:
		var k := (event as InputEventKey).keycode
		if k >= KEY_1 and k <= KEY_4:
			var i := k - KEY_1
			if i < four.size():
				_choose(four[i])


## Opens "Stop for now?" and stops the whole round while it is open: the clock, the
## moves, the words and the waits between them (the full play of 2026-12-09 found
## the round playing on under the box, a second box stacked on it, and the next
## round taking the box's highlight). Once a round has decided the fight, Stop is
## not offered: the result is on its way, and leaving then had counted a won fight
## as left and taken a move. Returns the box, or null when not offered.
func open_stop() -> Control:
	if finished or paused or fs.is_over():
		return null
	paused = true
	process_mode = Node.PROCESS_MODE_DISABLED     # every tween and wait of the round stops
	var warn := t.say("stop_fight_warning") if mode == "standard" else ""
	stop_box = Dialogs.confirm(ui, WebGuard.stop_words(t), t.say("stop_yes"), t.say("stop_no"),
		func() -> void:
			stop_box = null
			if fs.is_over():           # cannot happen while paused; never count a decided fight as left
				_resume()
				return
			finished = true
			var out := Session.fight_left(karma, four)
			ended.emit({"result": "left", "out": out}),
		func() -> void:
			stop_box = null
			_resume(), warn, t.say("stop_title"))
	return stop_box


func _resume() -> void:
	paused = false
	process_mode = Node.PROCESS_MODE_INHERIT
	if not busy:
		focus_first_move()
