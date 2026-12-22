class_name BridgeView
extends Node3D
## Crossing a rope bridge in the side view, inside the real dungeon (REQ-BRIDGE-03 to
## -09, REQ-DUN-14). The swinging bridge and the cube stand where the world's own still
## bridge stands; that still bridge, the walking cube and the roofs at both ends are
## hidden while the cube crosses, as the approved video lifted them. Camera place, angle
## and distance as in the approved video (prototypes/dungeon_walkthrough/index.html
## lines 1430-1452) and the bridge sample (prototypes/bridge_sample/index.html lines
## 27-30, 290-317, the lean bar). The swing is BridgeModel (rules).
## ended: 1 crossed, 0 fell, -1 walked back off the start.
## flipped: the cube has just flipped, before its fall is shown (the try is saved then).

signal ended(outcome: int)
signal flipped

const S := 4.0 / 3.0     # the samples' overlay is 960 x 540; the game's picture 1280 x 720
const PANEL := Color(16.0 / 255.0, 20.0 / 255.0, 36.0 / 255.0, 0.86)
const WORDS := Color("#fbeccb")

## Falls on this bridge in this run before this crossing, for the "Falls" line under
## the lean bar. It was counted for the whole time the game was open, so the next
## child, or a new run, saw the last child's falls (long play, 9 Dec).
var falls_before := 0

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
var world: WorldView
var right_is_forward := true   # whether the cube walks to the right of the picture
## The side key held when the crossing began (-1, 0 or 1). While it stays held it
## means forward, so a child who pushed sideways into the bridge walks on across
## instead of straight back (final play, 9 Dec). Let go once, and left and right
## follow the screen again.
var carried_side := 0.0


## How far a sideways push moves the cube along the bridge (forward is positive).
func side_push(x: float) -> float:
	if carried_side != 0.0:
		if signf(x) == carried_side:
			return absf(x)
		carried_side = 0.0
	return x if right_is_forward else -x


static func make(b: Dictionary, start_a: bool, run: RunState, real_world: WorldView) -> BridgeView:
	var v := BridgeView.new()
	v.bridge = b
	v.from_a = start_a
	v.mode = run.mode
	v.falls_before = run.bridge_falls(String(b.get("id", "")))
	v.world = real_world
	v.t = Game.tables()
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	var a: Vector2 = b["a"]
	v.model = BridgeModel.make(tuning, run.mode, a.distance_to(b["b"]), run.kevalgyan)
	return v


func _ready() -> void:
	carried_side = signf(Input.get_axis("move_left", "move_right"))
	var a: Vector2 = bridge["a"]
	var e: Vector2 = bridge["b"]
	# The swinging bridge in the still bridge's place (world/dungeon.gd _build_bridge).
	look = BridgeLook.make(model.length)
	look.position = Vector3(a.x, 0, a.y)
	look.rotation.y = atan2(-(e.y - a.y), e.x - a.x)
	add_child(look)
	world.cube.visible = false
	world.dungeon.set_crossing(bridge, true)
	cube = CubeActor.make(Color(String(Session.current.get("colour", "#6fb8ff"))), "", CubeActor.world_size())
	add_child(cube)
	# The walking cube's own light, high under the roof and soft: close over the cube
	# it turned the cube's top and the floor round it white (owner's list, 9 Dec).
	var follow_light := Look.omni("follow_light")
	follow_light.position = Vector3(0, Look.number("follow_light_height", 2.3), 0)
	cube.add_child(follow_light)
	if Session.run.kevalgyan:
		cube.set_glow(true, Color("#ffe9a8"), 0.6)
	# Off to one side, looking down (walkthrough lines 1436-1444): on the open side of a
	# link bridge, away from the hall; for a fight-room bridge, on the side away from the
	# arm's other fight room. The camera stands further back when the walk starts at the
	# round room.
	var p0 := Vector3(a.x, 0, a.y) if from_a else Vector3(e.x, 0, e.y)
	var p1 := Vector3(e.x, 0, e.y) if from_a else Vector3(a.x, 0, a.y)
	var mid := (p0 + p1) * 0.5
	var dir := (p1 - p0).normalized()
	var perp := Vector3(-dir.z, 0, dir.x)
	var to := String(bridge.get("to", "dot"))
	var side := mid * 2.0
	if to == "combat":
		var m := world.map
		var arm: Dictionary = {}
		for ar: Dictionary in m.arms:
			if String(ar["id"]) == String(bridge.get("arm", "")):
				arm = ar
		var bv: Array = m.L["bridge_v"]
		var first := String(bridge.get("id", "")).ends_with("_1")
		var sp := m.P(arm, float(m.L["combat_near"]) - 4.0, float(bv[0]) - 12.0 if first else float(bv[1]) + 12.0)
		side = Vector3(sp.x, 0, sp.y)
	if perp.dot(side - mid) < 0.0:
		perp = -perp
	var starts_at_dot := (to == "dot" and not from_a) or (to == "combat" and from_a)
	var back := 8.5 if starts_at_dot else model.length * 0.5 - 0.5
	camera = Camera3D.new()
	camera.fov = 36
	WideView.under(camera)
	camera.near = 0.5
	camera.far = 200
	add_child(camera)
	camera.position = mid - dir * back + perp * 13.5 + Vector3(0, 7.2, 0)
	camera.look_at(mid + dir * 0.6 + Vector3(0, -0.6, 0))
	camera.current = true
	right_is_forward = dir.dot(camera.global_basis.x) >= 0.0
	_mist(mid, dir, perp)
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
	_follow(1.0)
	Sound.play("step_wood")


## The world as it was: the walking cube and the still bridge and roofs come back.
func _exit_tree() -> void:
	if world != null and is_instance_valid(world):
		world.cube.visible = true
		world.dungeon.set_crossing(bridge, false)


## The mist far below is stronger in the bridge view (walkthrough line 1763), on top
## of the dungeon's own mist (world/dungeon.gd). As in the video it is brightest under
## and just beyond the bridge, and darker toward the camera and far away.
func _mist(mid: Vector3, dir: Vector3, perp: Vector3) -> void:
	var across := dir.cross(Vector3.UP)
	var zs := 1.0 if perp.dot(across) >= 0.0 else -1.0
	var holder := Node3D.new()
	holder.basis = Basis(dir, Vector3.UP, across)
	holder.position = mid
	add_child(holder)
	var col := Look.colour("mist_bridge", "#6a5ae6")
	# [from, to, strength]; + is toward the camera
	for band: Array in [[-60.0, -20.0, 0.12], [-20.0, -9.0, 0.3], [-9.0, 2.0, 0.45], [2.0, 7.0, 0.25], [7.0, 60.0, 0.08]]:
		var z0 := float(band[0])
		var z1 := float(band[1])
		var c := col
		c.a = float(band[2]) * Look.number("mist_bridge_alpha", 1.0)
		var size := Vector2(320, z1 - z0)
		holder.add_child(Shapes.mesh(Dungeon.mist_plane(size), Dungeon.mist_mat(c, size), Vector3(0, -4.6, (z0 + z1) * 0.5 * zs)))


## The freed Gunas follow the cube over the bridge, as in the walking view.
func _follow(k: float) -> void:
	var lead := cube.global_position + Vector3(0, 1.6, 0)
	var n := world.gunas.size()
	for i in range(n):
		var g := world.gunas[i]
		var ang := Time.get_ticks_msec() / 1000.0 * 1.3 + i * TAU / maxf(1.0, n)
		var want := lead + Vector3(cos(ang) * 0.9, 0.25 * sin(ang * 2.0), sin(ang) * 0.9)
		g.global_position = g.global_position.lerp(want, minf(1.0, k))


func _process(delta: float) -> void:
	_follow(delta * 4.0)


func _place() -> void:
	var s := model.s if from_a else 1.0 - model.s
	look.layout(model.lean())
	var p := look.deck_point(s) + Vector3(0, 0.05 + 0.1 * absf(sin(hop)), 0)
	cube.position = look.transform * p
	var turn := Basis.from_euler(Vector3(look.lean * look.shape(s), PI * 0.5 if from_a else -PI * 0.5, 0))
	cube.quaternion = (look.basis * turn).get_rotation_quaternion()
	hud.queue_redraw()


func _physics_process(delta: float) -> void:
	if done:
		return
	var x := Input.get_axis("move_left", "move_right")
	var y := Input.get_axis("move_down", "move_up")
	# Up always goes forward; left and right follow the screen.
	var push := y
	if absf(x) > absf(y):
		push = side_push(x)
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
		# Louder as it leans further (Sound §3): as loud as the lean is far.
		Sound.play("bridge_creak", clampf(model.danger(), 0.0, 1.0))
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
	flipped.emit()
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
	var px := int(round(size * S))     # Selawik has Segoe UI's widths (core/fonts.gd)
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var x := at.x * S - w * (align + 1) * 0.5
	hud.draw_string(f, Vector2(x, at.y * S + (f.get_ascent(px) - f.get_descent(px)) * 0.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)
	return w / S


func _tag(text: String, size: float, x: float, y: float, fg: Color, bg: Color, centre: bool) -> void:
	var f: Font = hud.get_theme_default_font()
	var bw := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(size * S))).x / S + 30.0
	var bh := size + 20.0
	var x0 := x - bw * 0.5 if centre else x
	_rect(Rect2(x0, y, bw, bh), bg, 10)
	_text(text, size, Vector2(x0 + 15.0, y + bh * 0.5 + 1.0), fg)


func _draw_hud() -> void:
	# The picture's own width: in a wide window the lean bar sat in the middle of the
	# picture instead of top right (round 5, 9 Dec).
	var w := maxf(960.0, hud.size.x / S)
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
	_text(t.say("bridge_falls_video", {"n": falls_before + (1 if model.flipped else 0)}), 12, Vector2(x + 12, y + 65), Color("#d7dcf5"))
