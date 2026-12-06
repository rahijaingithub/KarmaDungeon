class_name BridgeView
extends Node3D
## Crossing a rope bridge in its own side view (REQ-BRIDGE-03 to -09, REQ-DUN-14).
## Camera angle and distance, bridge length and the lean bar as in the approved
## bridge sample (prototypes/bridge_sample/index.html lines 27-30, 290-317) and the
## bridges of the approved video (prototypes/dungeon_walkthrough/index.html lines
## 752-761, 1430-1452: the corridor at one end, the round quiz room or a fight room
## at the other, the mist far below). The swing is BridgeModel (rules).
## ended: 1 crossed, 0 fell, -1 walked back off the start.

signal ended(outcome: int)

const S := 4.0 / 3.0     # the samples' overlay is 960 x 540; the game's picture 1280 x 720
const PANEL := Color(16.0 / 255.0, 20.0 / 255.0, 36.0 / 255.0, 0.86)
const WORDS := Color("#fbeccb")
const DOT_R := 3.6       # data/layout.json "dot"
const WALL_H := 3.4      # data/layout.json "wall_height"
const X0 := -4.0

## Falls on each bridge this session, for the "Falls" line under the lean bar.
static var falls := {}

var bridge: Dictionary
var from_a := true
var model: BridgeModel
var look: BridgeLook
var cube: CubeActor
var camera: Camera3D
var hud: Control
var note_text := ""
var done := false
var mode := "kid"
var hop := 0.0
var creak_clock := 0.0
var warned := false
var t: Tables
var _boxes := {}
var zs := 1.0           # the side the camera stands on (+z or -z)
var boards: Array[Node3D] = []


static func make(b: Dictionary, start_a: bool, run: RunState) -> BridgeView:
	var v := BridgeView.new()
	v.bridge = b
	v.from_a = start_a
	v.mode = run.mode
	v.t = Game.tables()
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	var a: Vector2 = b["a"]
	v.model = BridgeModel.make(tuning, run.mode, a.distance_to(b["b"]), run.kevalgyan)
	return v


func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Look.environment()
	add_child(env)
	add_child(Look.sun())
	look = BridgeLook.make(model.length)
	look.position = Vector3(X0, 0, 0)
	add_child(look)
	var to := String(bridge.get("to", "dot"))
	# The camera's side: a link bridge is seen with the cube walking to the right; a
	# bridge to a fight room from behind the round room, walking away to the left, with
	# the arm's other fight-room bridge beyond it (as in the video).
	zs = 1.0 if from_a else -1.0
	if to == "combat":
		zs = -zs
	# A link bridge runs from a corridor to the quiz room; the others from the quiz
	# room to a fight room (world/layout_map.gd).
	if to == "combat":
		_dot_end(X0, -1.0)
		_combat_end(X0 + model.length, 0.0)
		var other := BridgeLook.make_still(model.length)
		other.position = Vector3(X0, 0, -5.0 * zs)
		add_child(other)
		_combat_end(X0 + model.length, -5.0 * zs)
		add_child(Shapes.box(Vector3(3.4, 0.2, 2.3), Shapes.mat(Color("#e8dcc0"), 0.8), Vector3(X0 - 1.7, -0.1, -5.0 * zs)))
	else:
		_corridor_end(X0)
		_dot_end(X0 + model.length, 1.0)
	add_child(Shapes.box(Vector3(400, 0.2, 400), Shapes.mat(Look.colour("ground", "#0b0d1c"), 1.0), Vector3(0, -7.0, 0)))
	# the soft mist far below the bridge, so the gap is deep and not black (sample line 1758)
	# It is brightest under the bridge and fades into the dark far away.
	for k in range(6):
		var z0 := -60.0 if k == 0 else -12.0 + 4.0 * (k - 1)
		var z1 := -12.0 + 4.0 * k if k < 5 else 60.0
		var mist := Shapes.unshaded(Color(0.3, 0.28, 0.85, 0.05 + 0.075 * k))
		add_child(Shapes.box(Vector3(320, 0.01, z1 - z0), mist, Vector3(0, -4.6 - 0.01 * k, (z0 + z1) * 0.5 * zs)))
	cube = CubeActor.make(Color(String(Session.current.get("colour", "#6fb8ff"))))
	add_child(cube)
	if Session.run.kevalgyan:
		cube.set_glow(true, Color("#ffe9a8"), 0.6)
	camera = Camera3D.new()
	camera.fov = 36
	add_child(camera)
	# Off to one side, looking down: the walkthrough's bridge view (line 1442). The
	# camera stands back further when the walk starts at the round room for a fight, on the
	# side from which the cube walks to the right of the picture.
	var mid := X0 + model.length * 0.5
	var dir := 1.0 if from_a else -1.0
	var back := 8.5 if to == "combat" and from_a else model.length * 0.5 - 0.5
	camera.position = Vector3(mid - dir * back, 7.2, 13.5 * zs)
	camera.look_at(Vector3(mid + dir * 0.6, -0.6, 0))
	camera.current = true
	for b in boards:     # the quiz board turns its face to the camera
		b.look_at(Vector3(camera.position.x, b.position.y, camera.position.z))
		b.rotate_y(PI)
	var ui := CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	hud = Control.new()
	hud.theme = UI.theme()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(_draw_hud)
	ui.add_child(hud)
	model.s = 0.0
	_place()
	Sound.play("step_wood")


func _tint(arm: String) -> Color:
	return Color(String(t.palette["arm_tints"].get(arm, "#9c94d8")))


## The corridor the bridge leaves from: a floor of slabs between stone walls, open
## at the door (the dungeon's own look, world/dungeon.gd).
func _corridor_end(x: float) -> void:
	var from_arm := String(bridge.get("from", "")).split(" ")[0]
	var mixv: Array = t.palette.get("look", {}).get("corridor_floor_mix", ["#2a2f55", 0.55])
	var floor_col := _tint(from_arm).lerp(Color(String(mixv[0])), float(mixv[1]))
	var w := 3.0
	var cx := x - w * 0.5 - 0.17
	add_child(Shapes.box(Vector3(w + 0.34, 0.2, 60), Shapes.surface(floor_col, "slab", Vector2(3, 3), 0.7), Vector3(cx, -0.1, 0)))
	add_child(Shapes.box(Vector3(w + 0.34, 6.0, 60), Shapes.mat(Look.colour("under", "#1d1a38"), 1.0), Vector3(cx, -3.2, 0)))
	var stone := Shapes.surface(Look.colour("wall", "#746cb4"), "stone", Vector2(0.8, WALL_H), 0.9)
	var cap := Shapes.mat(Look.colour("wall_cap", "#8f86c9"), 0.7)
	# the wall on the gap side, with the door the bridge starts from
	for seg in [[-30.0, -1.1], [1.1, 30.0]]:
		var z0 := float(seg[0])
		var z1 := float(seg[1])
		add_child(Shapes.box(Vector3(0.34, WALL_H, z1 - z0), stone, Vector3(x, WALL_H * 0.5, (z0 + z1) * 0.5)))
		add_child(Shapes.box(Vector3(0.46, 0.14, z1 - z0), cap, Vector3(x, WALL_H + 0.07, (z0 + z1) * 0.5)))
	add_child(Shapes.box(Vector3(0.34, WALL_H, 60), stone, Vector3(x - w - 0.34, WALL_H * 0.5, 0)))
	add_child(Shapes.box(Vector3(0.46, 0.14, 60), cap, Vector3(x - w - 0.34, WALL_H + 0.07, 0)))
	_mushrooms(Vector3(x - w - 0.05, 0, 0), Vector3(x - 0.3, 0, 0))
	var l := Look.omni("room_light")
	l.light_energy *= 0.55
	l.position = Vector3(cx, 3.0, 0)
	add_child(l)


## Little mushrooms along both walls of the corridor.
func _mushrooms(left: Vector3, right: Vector3) -> void:
	var caps: Array = t.palette.get("look", {}).get("mushroom_caps", ["#ff9ec4", "#ffd76a", "#8fe3c0", "#9ccbff", "#c9a8ff"])
	var glow := Color(String(t.palette.get("look", {}).get("mushroom_glow", "#3a2a55")))
	var stem := Shapes.mat(Color("#fff3df"), 0.8)
	var k := 0
	for side: Vector3 in [left, right]:
		for i in range(14):
			var z := 11.0 - i * 1.7 + 0.4 * sin(i * 2.3)
			if absf(z) < 1.4:
				continue
			var sc := 0.9 + 0.5 * absf(sin(i * 1.7 + side.x))
			var m := Shapes.mat(Color(String(caps[k % caps.size()])), 0.45)
			m.emission = glow
			k += 1
			add_child(Shapes.cylinder(0.05 * sc, 0.07 * sc, 0.2 * sc, stem, Vector3(side.x, 0.1 * sc, z), 8))
			var c := Shapes.ball(0.17 * sc, m, Vector3(side.x, 0.19 * sc, z), Vector3(1, 0.7, 1))
			add_child(c)


## The round quiz and puzzle room at one end (dir: which way the room lies).
func _dot_end(x: float, dir: float) -> void:
	var c := Vector3(x + dir * (DOT_R + 0.9), 0, 0)
	add_child(Shapes.box(Vector3(1.4, 0.2, 2.3), Shapes.mat(Color("#e8dcc0"), 0.8), Vector3(x + dir * 0.6, -0.1, 0)))
	add_child(Shapes.cylinder(DOT_R, DOT_R, 0.2, Shapes.mat(Color("#d8ccb2"), 0.8), c + Vector3(0, -0.1, 0), 48))
	add_child(Shapes.cylinder(DOT_R, DOT_R * 0.92, 40.0, Shapes.mat(Color("#2a2748"), 1.0), c + Vector3(0, -20.2, 0), 40))
	add_child(Shapes.torus(DOT_R - 0.16, DOT_R + 0.16, Shapes.mat(Color("#e9c46a"), 0.5, 0.4), c + Vector3(0, 0.02, 0)))
	var pillar := Shapes.surface(Color("#b4acec"), "stone", Vector2(0.7, 3.9), 0.7)
	for a in [70.0, 150.0, 230.0, 300.0]:
		var th := deg_to_rad(a)
		var p := c + Vector3(cos(th), 0, -sin(th) * zs) * (DOT_R - 0.45)
		if absf(p.z) < 1.4 and signf(p.x - c.x) == -dir:
			continue
		add_child(Shapes.cylinder(0.2, 0.25, 3.9, pillar, p + Vector3(0, 1.95, 0), 12))
	# the quiz board, the four answer pads and the puzzle's crates
	var board := Node3D.new()
	board.position = c + Vector3(dir * 1.9, 1.5, -1.4 * zs)
	board.rotation.y = -dir * PI * 0.5 + 0.5 * zs + (PI if zs < 0.0 else 0.0)
	board.add_child(Shapes.box(Vector3(2.6, 1.7, 0.16), Shapes.mat(Color("#6b3d16"), 1.0)))
	board.add_child(Shapes.box(Vector3(2.4, 1.5, 0.02), Shapes.mat(Color("#d8b878"), 1.0), Vector3(0, 0, 0.09)))
	var q := Shapes.sign_label("?", 240, Color("#3a2408"))
	q.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	q.outline_size = 0
	q.position = Vector3(0, 0.02, 0.11)
	board.add_child(q)
	boards.append(board)
	add_child(board)
	var cols := ["#ff6b8b", "#ffd23f", "#3ecfb2", "#8fa8ff"]
	for k in range(4):
		add_child(Shapes.cylinder(0.42, 0.42, 0.1, Shapes.mat(Color(cols[k]), 0.85), c + Vector3(dir * 0.4 + (k - 1.5) * 0.25, 0.06, (1.0 - k * 0.95) * zs), 20))
	var crate := Shapes.mat(Color("#e8892f"), 0.85)
	for p: Vector3 in [Vector3(-0.6, 0, -2.0), Vector3(0.45, 0, -2.4), Vector3(0.0, 0, -1.2)]:
		add_child(Shapes.mesh(Shapes.rounded_box(Vector3(0.9, 0.9, 0.9), 0.08), crate, c + Vector3(p.x * dir, 0.45, p.z * zs)))
	add_child(Shapes.cylinder(0.5, 0.5, 0.06, Shapes.mat(Color("#ffc35c"), 0.6), c + Vector3(-dir * 0.9, 0.03, -1.0 * zs), 24))
	var l := Look.omni("room_light")
	l.light_energy *= 0.55
	l.position = c + Vector3(0, 3.2, 0)
	add_child(l)


## A fight room at the far end: a walled stone room with a doorway, seen from
## outside, as in the video (dungeon_walkthrough line 1442; world/dungeon.gd).
func _combat_end(x: float, zc: float) -> void:
	var arm := String(bridge.get("arm", ""))
	var mixv: Array = t.palette.get("look", {}).get("combat_floor_mix", ["#2b1f4a", 0.3])
	var floor_col := _tint(arm).lerp(Color(String(mixv[0])), float(mixv[1]))
	var deep := 6.5
	var hz := 3.25
	var cx := x + 0.4 + deep * 0.5
	add_child(Shapes.box(Vector3(1.0, 0.2, 2.3), Shapes.mat(floor_col, 0.8), Vector3(x + 0.3, -0.1, zc)))
	add_child(Shapes.box(Vector3(deep, 0.2, hz * 2), Shapes.surface(floor_col, "slab", Vector2(3, 3), 0.7), Vector3(cx, -0.1, zc)))
	add_child(Shapes.box(Vector3(deep, 6.0, hz * 2), Shapes.mat(Look.colour("under", "#1d1a38"), 1.0), Vector3(cx, -3.2, zc)))
	add_child(Shapes.cylinder(2.3, 2.3, 0.02, Shapes.mat(Look.colour("rug", "#8e1d2a"), 0.9), Vector3(cx, 0.012, zc), 40))
	add_child(Shapes.cylinder(2.02, 2.02, 0.02, Shapes.mat(Look.colour("rug_ring", "#e9c46a"), 0.6), Vector3(cx, 0.016, zc), 40))
	var stone := Shapes.surface(Look.colour("wall", "#746cb4"), "stone", Vector2(0.8, WALL_H), 0.9)
	var cap := Shapes.mat(Look.colour("wall_cap", "#8f86c9"), 0.7)
	var walls: Array = []
	for seg in [[-hz, -1.1], [1.1, hz]]:
		var z0 := float(seg[0])
		var z1 := float(seg[1])
		walls.append([Vector3(0.34, WALL_H, z1 - z0), Vector3(x + 0.4, 0, zc + (z0 + z1) * 0.5)])
	walls.append([Vector3(0.34, WALL_H, hz * 2), Vector3(x + 0.4 + deep, 0, zc)])
	for sd in [-1.0, 1.0]:
		walls.append([Vector3(deep + 0.34, WALL_H, 0.34), Vector3(cx, 0, zc + sd * hz)])
	for wl: Array in walls:
		var sz: Vector3 = wl[0]
		var at: Vector3 = wl[1]
		add_child(Shapes.box(sz, stone, at + Vector3(0, WALL_H * 0.5, 0)))
		add_child(Shapes.box(Vector3(sz.x + 0.12, 0.14, sz.z + 0.12), cap, at + Vector3(0, WALL_H + 0.07, 0)))
	add_child(Shapes.box(Vector3(0.34, 0.9, 2.2), stone, Vector3(x + 0.4, WALL_H - 0.45, zc)))
	var l := Look.omni("room_light")
	l.light_energy *= 0.55
	l.position = Vector3(cx, 3.1, zc)
	add_child(l)
	var lamp := Shapes.ball(0.15, Shapes.glow_mat(Color("#ffe2b0"), 0.5), Vector3(x + 0.1, WALL_H - 0.3, zc - 1.6))
	add_child(lamp)


func _place() -> void:
	var s := model.s if from_a else 1.0 - model.s
	look.layout(model.lean())
	var p := look.deck_point(s)
	cube.position = look.position + p + Vector3(0, 0.05 + 0.1 * absf(sin(hop)), 0)
	cube.rotation = Vector3(look.lean * look.shape(s), PI * 0.5 if from_a else -PI * 0.5, 0)
	hud.queue_redraw()


func _physics_process(delta: float) -> void:
	if done:
		return
	var x := Input.get_axis("move_left", "move_right")
	var y := Input.get_axis("move_down", "move_up")
	# Up always goes forward; left and right follow the screen.
	var push := y
	if absf(x) > absf(y):
		push = x if from_a else -x
	var v := model.step(delta, push, Input.is_action_pressed("run"))
	if v > 0.0:
		hop += delta * 13.0
	note_text = t.say("bridge_wind_claude") if model.warn > 0.0 or model.gust_left > 0.0 else ""
	if model.warn > 0.0 and not warned:
		warned = true
		Sound.play("bridge_wind_warn")
	elif model.warn <= 0.0 and warned and model.gust_left > 0.0:
		warned = false
		Sound.play("bridge_wind")
	creak_clock -= delta
	if model.danger() > 0.4 and creak_clock <= 0.0:
		creak_clock = 0.8
		Sound.play("bridge_creak")
	if v > 0.0 and fmod(hop, PI) < delta * 13.0:
		Sound.play("step_wood")
	_place()
	if model.flipped:
		_fall()
	elif model.at_far_end():
		done = true
		ended.emit(1)
	elif model.at_start() and push < -0.2:
		done = true
		ended.emit(-1)


## A flip is quick and soft: the cube drops out of sight and pops back (REQ-BRIDGE-05).
func _fall() -> void:
	done = true
	var id := String(bridge.get("id", ""))
	falls[id] = int(falls.get(id, 0)) + 1
	note_text = t.say("bridge_flips_claude")
	hud.queue_redraw()
	Sound.play("bridge_flip")
	var tw := create_tween()
	tw.tween_method(func(a: float) -> void: look.layout(a), look.lean, PI * signf(look.lean + 0.001), 0.45)
	tw.parallel().tween_property(cube, "position:y", cube.position.y - 9.0, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func() -> void: Sound.play("bridge_fall"))
	tw.tween_interval(0.4)
	tw.tween_callback(func() -> void: ended.emit(0))


# ---------- the words over the picture (bridge sample lines 300-317) ----------

func _rect(r: Rect2, fill: Color, radius: float) -> void:
	var key := "%s_%s" % [fill.to_html(), radius]
	if not _boxes.has(key):
		_boxes[key] = UI.box(fill, Color(0, 0, 0, 0), 0, int(round(radius * S)), 0)
	hud.draw_style_box(_boxes[key], Rect2(r.position * S, r.size * S))


## Text whose middle sits at y, in the sample's 960 x 540 units. align: -1 left, 0 centre, 1 right.
func _text(text: String, size: float, at: Vector2, col: Color, align: int = -1) -> float:
	var f: Font = hud.get_theme_default_font()
	var px := int(round(size * S * 0.94))     # the game's bold font is a little wider
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var x := at.x * S - w * (align + 1) * 0.5
	hud.draw_string(f, Vector2(x, at.y * S + (f.get_ascent(px) - f.get_descent(px)) * 0.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)
	return w / S


func _tag(text: String, size: float, x: float, y: float, fg: Color, bg: Color, centre: bool) -> void:
	var f: Font = hud.get_theme_default_font()
	var bw := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(size * S * 0.94))).x / S + 30.0
	var bh := size + 20.0
	var x0 := x - bw * 0.5 if centre else x
	_rect(Rect2(x0, y, bw, bh), bg, 10)
	_text(text, size, Vector2(x0 + 15.0, y + bh * 0.5 + 1.0), fg)


func _draw_hud() -> void:
	var w := 960.0
	_tag(t.say("bridge_title_claude"), 19, 12, 10, WORDS, PANEL, false)
	if note_text != "":
		_tag(note_text, 22, w * 0.5, 96, Color("#10131f"), Color(1.0, 210.0 / 255.0, 63.0 / 255.0, 0.95), true)
	# the lean meter
	var k := clampf(model.danger(), 0.0, 1.0)
	var x := w - 362.0
	var y := 10.0
	var bw := 350.0
	_rect(Rect2(x, y, bw, 74), PANEL, 10)
	var mode_name := t.say("mode_kid") if mode == "kid" else t.say("mode_standard")
	_text(t.say("bridge_lean_video", {"mode": mode_name}), 16, Vector2(x + 12, y + 20), WORDS)
	hud.draw_rect(Rect2(Vector2(x + 12, y + 38) * S, Vector2(bw - 24, 16) * S), Color("#2b3154"))
	var fill := Color("#3ecfb2") if k < 0.5 else (Color("#ffd23f") if k < 0.8 else Color("#ff5d5d"))
	hud.draw_rect(Rect2(Vector2(x + 12, y + 38) * S, Vector2((bw - 24) * k, 16) * S), fill)
	hud.draw_rect(Rect2(Vector2(x + bw - 14, y + 34) * S, Vector2(3, 24) * S), Color("#ff5d5d"))
	_text(t.say("bridge_flips_here_video"), 12, Vector2(x + bw - 12, y + 65), Color("#d7dcf5"), 1)
	_text(t.say("bridge_falls_video", {"n": int(falls.get(String(bridge.get("id", "")), 0))}), 12, Vector2(x + 12, y + 65), Color("#d7dcf5"))
