class_name PuzzleView
extends Node3D
## A puzzle in its own world (REQ-DUN-14, -15; REQ-PUZ-01 to -18): a round floor of
## squares, as in the approved puzzle sample (prototypes/puzzle_samples/index.html).
## Solved by walking and bumping only; moves do nothing here (REQ-PUZ-02). Failing
## costs nothing (REQ-PUZ-03). One solve, one way, one move; then it closes (REQ-PUZ-04,
## -06). Kid mode: a hint after 30 seconds and after each failed try (REQ-PUZ-13, -14).
## The rules are the models in rules/; this only draws them and passes the keys.

signal ended(result: Dictionary)

const CS := 1.5
const ISLAND := 8.0

var room := 0
var t: Tables
var model: GridWalker
var cube: CubeActor
var camera: Camera3D
var kid := true
var hint_panel: Label
var hint_shown := false
var hint_clock := 0.0
var done := false
var time := 0.0
var key_note: Label
var any_press_time := 9.0
var objs := {}              # visuals by name
var colour := Color("#6fb8ff")


static func make(room_no: int) -> PuzzleView:
	var p := PuzzleView.new()
	p.room = room_no
	return p


static func cell_pos(c: float, r: float) -> Vector3:
	return Vector3(-6.0 + c * CS, 0.0, -3.0 + r * CS)


func _ready() -> void:
	t = Game.tables()
	kid = Session.run == null or Session.run.mode == "kid"
	colour = Color(String(Session.current.get("colour", "#6fb8ff")))
	match room:
		1:
			model = PuzzleLamps.new(t.puzzles)
		2:
			model = PuzzleSweets.new(t.puzzles)
		3:
			model = PuzzleGates.new(t.puzzles)
		_:
			model = PuzzleRoom4.new(t.puzzles)
	var env := WorldEnvironment.new()
	env.environment = Look.environment(Color("#2a2350"))
	add_child(env)
	add_child(Look.sun())
	var arm := String(t.room(room)["arm"])
	var tint := Color(String(t.palette["arm_tints"][arm]))
	add_child(Shapes.cylinder(ISLAND, ISLAND, 0.4, Shapes.textured(tint.lerp(Color.WHITE, 0.46), 9, 0.2, 0.3, 0.85), Vector3(0, -0.2, 0), 64))
	add_child(Shapes.cylinder(ISLAND, ISLAND * 0.85, 7.0, Shapes.mat(Color("#2a2350"), 1.0), Vector3(0, -3.9, 0), 48))
	var rim := Shapes.torus(ISLAND - 0.12, ISLAND + 0.12, Shapes.mat(Color("#e9c46a"), 0.4, 0.5), Vector3(0, 0.02, 0))
	add_child(rim)
	add_child(Shapes.box(Vector3(200, 0.2, 200), Shapes.mat(Color("#14122c"), 1.0), Vector3(0, -8, 0)))
	var light := OmniLight3D.new()
	light.position = Vector3(0, 6.5, 0)
	light.omni_range = 18
	light.light_energy = 1.4
	light.light_color = Color("#fff0d0")
	add_child(light)
	objs["room_light"] = light
	_grid(model.cols, 1 if room != 1 else 0, 3 if room != 1 else 4)
	cube = CubeActor.make(colour)
	add_child(cube)
	var lantern := OmniLight3D.new()
	lantern.position = Vector3(0, 3.0, 0)
	lantern.omni_range = 7.0
	lantern.light_energy = 0.0
	cube.add_child(lantern)
	objs["lantern"] = lantern
	match room:
		1:
			_build_lamps()
		2:
			_build_sweets()
		3:
			_build_gates()
		_:
			_build_room4()
	camera = Camera3D.new()
	camera.fov = 36
	add_child(camera)
	camera.position = Vector3(-4.2, 10.9, 12.6)
	camera.look_at(Vector3(0.45, 0, -0.1))
	camera.current = true
	_build_ui()
	_place_cube(0.0)
	Sound.music("puzzle")


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	var root := Control.new()
	root.theme = UI.theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	var title := UI.label("%s: %s" % [t.room(room)["name"], t.room(room)["puzzle"]], 24, UI.GOLD)
	title.position = Vector2(20, 16)
	root.add_child(title)
	key_note = UI.label(t.say("puzzle_leave_claude"), 16, UI.CREAM)
	key_note.position = Vector2(20, 50)
	root.add_child(key_note)
	hint_panel = UI.label("", 22, UI.INK, HORIZONTAL_ALIGNMENT_CENTER, 760)
	hint_panel.add_theme_stylebox_override("normal", UI.box(Color("#fff1cf"), Color("#c99b5a"), 3, 12, 10))
	hint_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint_panel.position = Vector2(-380, -110)
	hint_panel.visible = false
	root.add_child(hint_panel)


func _grid(cols: int, r0: int, r1: int) -> void:
	var tf: Array = []
	for c in range(cols):
		for r in range(r0, r1 + 1):
			tf.append(Transform3D(Basis(), cell_pos(c, r) + Vector3(0, 0.012, 0)))
	var m := BoxMesh.new()
	m.size = Vector3(CS - 0.12, 0.02, CS - 0.12)
	var mat := Shapes.mat(Color(1, 1, 1, 0.16), 0.9)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	add_child(Shapes.batch(m, mat, tf))


func _ring(cell: Vector2i, col: Color = Color("#e9c46a")) -> void:
	var r := Shapes.torus(0.55, 0.69, Shapes.mat(col, 0.4, 0.5), cell_pos(cell.x, cell.y) + Vector3(0, 0.07, 0))
	add_child(r)
	add_child(Shapes.cylinder(0.58, 0.58, 0.02, Shapes.unshaded(Color(1, 0.91, 0.63, 0.35)), cell_pos(cell.x, cell.y) + Vector3(0, 0.05, 0), 24))


# ---------- Room 1 ----------

func _build_lamps() -> void:
	(objs["room_light"] as OmniLight3D).light_energy = 0.35     # the room is dim
	var env_node: WorldEnvironment = get_child(0)
	env_node.environment.ambient_light_energy = 0.12
	env_node.environment.adjustment_brightness = 0.8
	(objs["lantern"] as OmniLight3D).light_energy = 1.4        # the child sees the squares nearby
	var lamps: Array = []
	for i in range(3):
		var l: Vector2i = (model as PuzzleLamps).lamps[i]
		var m := Shapes.mat(Color("#8f8676"), 0.6)
		var disc := Shapes.cylinder(0.58, 0.62, 0.1, m, cell_pos(l.x, l.y) + Vector3(0, 0.05, 0), 28)
		add_child(disc)
		var ll := OmniLight3D.new()
		ll.position = cell_pos(l.x, l.y) + Vector3(0, 1.6, 0)
		ll.omni_range = 7.0
		ll.light_energy = 0.0
		ll.light_color = Color("#ffa64d")
		add_child(ll)
		lamps.append([m, ll])
	objs["lamps"] = lamps
	var crate_mat := Shapes.textured(Color("#c9803a"), 17, 0.3, 0.8, 0.85)
	var crates: Array = []
	for i in range(3):
		var cr := Shapes.mesh(Shapes.rounded_box(Vector3(1.25, 1.25, 1.25), 0.08), crate_mat)
		add_child(cr)
		crates.append(cr)
	objs["crates"] = crates
	var stone := Shapes.textured(Color("#a487f2"), 4, 0.15, 0.5, 0.8)
	for s in (model as PuzzleLamps).stones:
		add_child(Shapes.mesh(Shapes.rounded_box(Vector3(1.36, 1.05, 1.36), 0.16), stone, cell_pos(s.x, s.y) + Vector3(0, 0.525, 0)))
	var lever := Node3D.new()
	lever.position = cell_pos((model as PuzzleLamps).lever.x, (model as PuzzleLamps).lever.y)
	lever.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(0.8, 0.3, 0.8), 0.08), Shapes.mat(Color("#e9c46a"), 0.35, 0.6), Vector3(0, 0.15, 0)))
	var arm := Node3D.new()
	arm.position.y = 0.3
	arm.rotation.z = 0.6
	arm.add_child(Shapes.cylinder(0.06, 0.06, 1.0, Shapes.mat(Color("#8468e6"), 0.6), Vector3(0, 0.5, 0), 10))
	arm.add_child(Shapes.ball(0.2, Shapes.glow_mat(Color("#ff5d5d"), 0.6), Vector3(0, 1.0, 0)))
	lever.add_child(arm)
	add_child(lever)
	objs["lever_arm"] = arm
	var path_tf: Array = []
	for p in (model as PuzzleLamps).path:
		path_tf.append(Transform3D(Basis(), cell_pos(p.x, p.y) + Vector3(0, 0.03, 0)))
	var pm := BoxMesh.new()
	pm.size = Vector3(CS - 0.3, 0.02, CS - 0.3)
	var path := Shapes.batch(pm, Shapes.glow_mat(Color("#9fe8ff"), 0.5), path_tf)
	path.visible = false
	add_child(path)
	objs["path"] = path


func _update_lamps() -> void:
	var m := model as PuzzleLamps
	var crates: Array = objs["crates"]
	for i in range(3):
		var cr: Node3D = crates[i]
		var target := cell_pos(m.crates[i].x, m.crates[i].y) + Vector3(0, 0.625, 0)
		if m.lifted:
			target.y += 2.6
		cr.position = cr.position.lerp(target, 0.25) if cr.position != Vector3.ZERO else target
		cr.visible = cr.position.y < 2.8
		var lp: Array = objs["lamps"][i]
		var lit := m.lamp_lit(i)
		(lp[0] as StandardMaterial3D).albedo_color = Color("#ffc35c") if lit else Color("#8f8676")
		(lp[0] as StandardMaterial3D).emission_enabled = lit
		(lp[0] as StandardMaterial3D).emission = Color("#ff9a2e")
		(lp[1] as OmniLight3D).light_energy = 1.6 if lit else 0.0
	(objs["lever_arm"] as Node3D).rotation.z = -0.6 if m.lifted else 0.6
	var lit_n := 0
	for i in range(3):
		if m.lamp_lit(i):
			lit_n += 1
	(objs["room_light"] as OmniLight3D).light_energy = 0.35 + 0.35 * lit_n
	# Kid-mode picture hints: the crate that can move first wobbles; the path glows.
	if kid and hint_shown:
		var f := m.free_crate()
		if f >= 0:
			(crates[f] as Node3D).rotation.z = 0.08 * sin(time * 12.0)
		(objs["path"] as Node3D).visible = true


# ---------- Room 2 ----------

const BUTTON_COL := {"pink": Color("#ff6b8b"), "yellow": Color("#ffd23f"), "teal": Color("#3ecfb2")}


func _build_sweets() -> void:
	_ring((model as PuzzleSweets).start)
	_ring((model as PuzzleSweets).far_door)
	var wood := Shapes.mat(Color("#e0a050"), 0.8)
	for lane_c in (model as PuzzleSweets).lanes:
		var c := int(lane_c)
		var ramp := Shapes.box(Vector3(1.3, 0.25, 2.7), wood, Vector3(cell_pos(c, 0).x, 0.8, -4.7))
		ramp.rotation.x = atan2(1.6, 2.2)
		add_child(ramp)
		var lane := Shapes.box(Vector3(1.3, 0.02, 9.0), Shapes.unshaded(Color(0.47, 0.24, 0.43, 0.22)), Vector3(cell_pos(c, 0).x, 0.02, 1.0))
		add_child(lane)
		var gate := Shapes.box(Vector3(1.5, 1.5, 0.25), Shapes.mat(Color("#8a8fa0"), 0.5, 0.4), Vector3(cell_pos(c, 0).x, 3.7, -5.3))
		add_child(gate)
		objs["gate_%d" % c] = gate
	var buttons := {}
	for bname in (model as PuzzleSweets).buttons:
		var cell: Vector2i = (model as PuzzleSweets).buttons[bname]
		var col: Color = BUTTON_COL[bname]
		add_child(Shapes.cylinder(0.62, 0.68, 0.1, Shapes.mat(Color("#8468e6"), 0.6), cell_pos(cell.x, cell.y) + Vector3(0, 0.05, 0), 28))
		var top_m := Shapes.glow_mat(col, 0.4)
		var top := Shapes.cylinder(0.52, 0.52, 0.12, top_m, cell_pos(cell.x, cell.y) + Vector3(0, 0.14, 0), 28)
		add_child(top)
		buttons[bname] = [top, top_m]
	objs["buttons"] = buttons
	# The sign: the order as three coloured circles with 1, 2, 3 (yellow, teal, pink).
	var board := Node3D.new()
	board.position = Vector3(-5.5, 1.75, -3.9)
	board.rotation.x = -0.3
	board.add_child(Shapes.box(Vector3(3.2, 1.3, 0.1), Shapes.mat(Color("#6b3d16"), 0.8)))
	board.add_child(Shapes.box(Vector3(3.0, 1.1, 0.02), Shapes.mat(Color("#e4d3ae"), 0.8), Vector3(0, 0, 0.06)))
	for i in range(3):
		var n: String = (model as PuzzleSweets).order[i]
		var dot := Shapes.cylinder(0.34, 0.34, 0.04, Shapes.unshaded(BUTTON_COL[n]), Vector3(-1.0 + i, 0, 0.09))
		dot.rotation.x = PI * 0.5
		board.add_child(dot)
		var num := Shapes.sign_label(str(i + 1), 64, Color("#3a2408"))
		num.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		num.outline_size = 0
		num.position = Vector3(-1.0 + i, 0, 0.13)
		board.add_child(num)
	for sx in [-1.25, 1.25]:
		var leg := Shapes.cylinder(0.07, 0.07, 1.4, Shapes.mat(Color("#8a5a2c"), 0.8), Vector3(-5.5 + sx, 0.7, -4.02), 8)
		add_child(leg)
	add_child(board)
	objs["sign"] = board
	objs["sweet_nodes"] = []
	objs["sweet_mesh"] = SphereMesh.new()
	(objs["sweet_mesh"] as SphereMesh).radius = 0.38
	(objs["sweet_mesh"] as SphereMesh).height = 0.76
	objs["sweet_mats"] = [Shapes.glow_mat(Color("#f6a01a"), 0.2), Shapes.glow_mat(Color("#ff8fb5"), 0.2), Shapes.glow_mat(Color("#ffe066"), 0.2)]


func _update_sweets() -> void:
	var m := model as PuzzleSweets
	if kid and hint_shown:
		m.slow_sweets = m.hint_slow
	var list := m.sweets()
	if list.size() > int(objs.get("sweet_count", 0)):
		Sound.play("puzzle_sweet_roll")
	objs["sweet_count"] = list.size()
	var nodes: Array = objs["sweet_nodes"]
	while nodes.size() < list.size():
		var mi := MeshInstance3D.new()
		mi.mesh = objs["sweet_mesh"]
		add_child(mi)
		nodes.append(mi)
	for i in range(nodes.size()):
		var mi: MeshInstance3D = nodes[i]
		mi.visible = i < list.size()
		if i < list.size():
			var s: Dictionary = list[i]
			var z := float(s["z"])
			var y := 0.38
			if z < -3.6:
				y += 1.6 * clampf((-3.6 - z) / 2.2, 0.0, 1.0)
			mi.position = Vector3(cell_pos(int(s["lane"]), 0).x, y, z)
			mi.rotation.x = z * 2.6
			mi.material_override = objs["sweet_mats"][(model as PuzzleSweets).lanes.find(int(s["lane"])) % 3]
	var buttons: Dictionary = objs["buttons"]
	for bname in buttons:
		var top: Node3D = buttons[bname][0]
		var mat: StandardMaterial3D = buttons[bname][1]
		var on := m.pressed.has(bname)
		top.position.y = 0.08 if on else 0.14
		mat.emission_energy_multiplier = 1.3 if on else 0.4
		if kid and hint_shown and m.next_button() == bname:
			mat.emission_energy_multiplier = 0.4 + 0.9 * absf(sin(time * 5.0))
	if m.chute_closed:
		for lane_c in (model as PuzzleSweets).lanes:
			var g: Node3D = objs["gate_%d" % int(lane_c)]
			g.position.y = move_toward(g.position.y, 2.2, 0.1)


# ---------- Room 3 ----------

func _build_gates() -> void:
	_ring((model as PuzzleGates).finish)
	var sand_mat := Shapes.textured(Color("#f0b848"), 23, 0.5, 0.8, 1.0)
	var firm_tf: Array = []
	for c in range(9):
		for r in range(1, 4):
			if not (model as PuzzleGates).sand_cells.has(Vector2i(c, r)):
				firm_tf.append(Transform3D(Basis(), cell_pos(c, r) + Vector3(0, 0.025, 0)))
	for s in (model as PuzzleGates).sand_cells:
		var q := Shapes.box(Vector3(CS - 0.06, 0.03, CS - 0.06), sand_mat, cell_pos(s.x, s.y) + Vector3(0, 0.03, 0))
		add_child(q)
	var fm := BoxMesh.new()
	fm.size = Vector3(CS - 0.3, 0.02, CS - 0.3)
	var firm_mat := Shapes.glow_mat(Color("#fff3d0"), 0.0)
	var firm := Shapes.batch(fm, firm_mat, firm_tf)
	add_child(firm)
	objs["firm_mat"] = firm_mat
	var slabs: Array = []
	for i in range(3):
		var x := cell_pos(int((model as PuzzleGates).gates[i]) + 0.5, 0).x
		for sz in [-1.0, 1.0]:
			add_child(Shapes.cylinder(0.12, 0.14, 4.1, Shapes.mat(Color("#8468e6"), 0.6), Vector3(x, 2.05, sz * 2.21), 12))
		add_child(Shapes.box(Vector3(0.4, 0.3, 4.8), Shapes.mat(Color("#8468e6"), 0.6), Vector3(x, 4.2, 0)))
		var slab := Shapes.box(Vector3(0.22, 1.9, 4.26), Shapes.mat(Color("#d8dde8"), 0.5, 0.3), Vector3(x, 3.0, 0))
		add_child(slab)
		slabs.append(slab)
	objs["slabs"] = slabs
	var timer := Node3D.new()
	timer.position = Vector3(-4.4, 2.0, -4.6)
	var glass := Shapes.see_through(Color(0.81, 0.94, 0.94, 0.28))
	var lower := Shapes.cylinder(0.0, 0.8, 1.2, glass, Vector3(0, -0.6, 0), 24)
	var upper := Shapes.cylinder(0.8, 0.0, 1.2, glass, Vector3(0, 0.6, 0), 24)
	timer.add_child(lower)
	timer.add_child(upper)
	var sand_glow := Shapes.glow_mat(Color("#ffcf5c"), 0.35)
	var top := Shapes.cylinder(0.68, 0.0, 1.0, sand_glow, Vector3(0, 0.6, 0), 20)
	var bot := Shapes.cylinder(0.0, 0.68, 1.0, sand_glow, Vector3(0, -0.6, 0), 20)
	timer.add_child(top)
	timer.add_child(bot)
	for sy in [-1.0, 1.0]:
		timer.add_child(Shapes.cylinder(0.95, 0.95, 0.16, Shapes.mat(Color("#e9c46a"), 0.35, 0.6), Vector3(0, sy * 1.28, 0), 24))
	timer.scale = Vector3.ONE * 1.25
	add_child(timer)
	objs["sand_top"] = top
	objs["sand_bot"] = bot


func _update_gates() -> void:
	var m := model as PuzzleGates
	if kid and hint_shown:
		m.slow_sand = m.hint_slow
		(objs["firm_mat"] as StandardMaterial3D).emission_energy_multiplier = 0.5
	var slabs: Array = objs["slabs"]
	for i in range(3):
		if m.shut(i) and not objs.has("shut_%d" % i):
			objs["shut_%d" % i] = true
			Sound.play("puzzle_gate")
		elif not m.shut(i):
			objs.erase("shut_%d" % i)
		var k := clampf(m.sand * 3.0 - i, 0.0, 1.0)
		var y := lerpf(3.0, 2.55, k / 0.8) if k < 0.8 else lerpf(2.55, 0.95, (k - 0.8) / 0.2)
		(slabs[i] as Node3D).position.y = y
	var a := maxf(0.02, 1.0 - m.sand)
	var b := maxf(0.02, m.sand)
	(objs["sand_top"] as Node3D).scale = Vector3(a, a, a)
	(objs["sand_bot"] as Node3D).scale = Vector3(b, b, b)


# ---------- Room 4 ----------

func _build_room4() -> void:
	_ring((model as PuzzleRoom4).start)
	var lane_mat := Shapes.unshaded(Color(0.79, 0.63, 0.91, 0.3))
	add_child(Shapes.box(Vector3(12.6, 0.02, 1.25), lane_mat, Vector3(0, 0.035, 0)))
	objs["lane_mat"] = lane_mat
	add_child(Shapes.cylinder(1.75, 1.9, 0.14, Shapes.mat(Color("#8468e6"), 0.6), Vector3(0, 0.07, 0), 48))
	add_child(Shapes.torus(1.68, 1.84, Shapes.mat(Color("#e9c46a"), 0.35, 0.6), Vector3(0, 0.15, 0)))
	var fill := Shapes.cylinder(1.6, 1.6, 0.02, Shapes.glow_mat(Color("#ffe39a"), 1.2), Vector3(0, 0.16, 0), 40)
	fill.scale = Vector3(0.01, 1, 0.01)
	add_child(fill)
	objs["fill"] = fill
	var far := Node3D.new()
	far.position = cell_pos((model as PuzzleRoom4).far_pad.x, (model as PuzzleRoom4).far_pad.y)
	far.add_child(Shapes.cylinder(0.72, 0.8, 0.12, Shapes.mat(Color("#8468e6"), 0.6), Vector3(0, 0.06, 0), 32))
	far.add_child(Shapes.cylinder(0.66, 0.66, 0.02, Shapes.unshaded(Color("#35d07f")), Vector3(0, 0.13, 0), 32))
	var star := Shapes.mesh(Star.mesh(0.4, 0.17, 0.02), Shapes.unshaded(Color.WHITE), Vector3(0, 0.15, 0))
	star.rotation.x = -PI * 0.5
	far.add_child(star)
	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 1.0, 0)
	glow.light_color = Color("#5dffa0")
	glow.light_energy = 1.5
	glow.omni_range = 4.0
	far.add_child(glow)
	for sz in [-0.95, 0.95]:
		far.add_child(Shapes.cylinder(0.035, 0.035, 1.5, Shapes.mat(Color("#8a5a2c"), 0.8), Vector3(0.15, 0.75, sz), 8))
		far.add_child(Shapes.box(Vector3(0.5, 0.34, 0.02), Shapes.unshaded(Color("#35d07f")), Vector3(-0.1, 1.3, sz)))
	add_child(far)
	var cols := [Color("#ff5d8f"), Color("#ffd23f"), Color("#3ecfb2"), Color("#ff9f43"), Color("#b693ff"), Color("#ff6b4a")]
	var shapes: Array = []
	for i in range(6):
		var m := Shapes.glow_mat(cols[i], 0.5)
		var s: MeshInstance3D
		match i % 3:
			0:
				s = Shapes.ball(0.45, m)
			1:
				s = Shapes.torus(0.2, 0.5, m)
			_:
				s = Shapes.box(Vector3(0.7, 0.7, 0.7), m)
		add_child(s)
		shapes.append(s)
	objs["shapes"] = shapes


func _update_room4() -> void:
	var m := model as PuzzleRoom4
	var safe := m.lane_safe()
	(objs["lane_mat"] as StandardMaterial3D).albedo_color = Color(0.3, 1.0, 0.6, 0.75) if safe else Color(0.79, 0.63, 0.91, 0.3)
	if safe and not objs.has("was_safe"):
		Sound.play("puzzle_lane_green")
	if safe:
		objs["was_safe"] = true
	else:
		objs.erase("was_safe")
	(objs["fill"] as Node3D).scale = Vector3(maxf(0.01, m.fill), 1, maxf(0.01, m.fill))
	if m.on_pad() and m.fill > 0.05 and not objs.has("filling"):
		objs["filling"] = true
		Sound.play("puzzle_pad_fill")
	elif not m.on_pad():
		objs.erase("filling")
	var pts := m.shape_points()
	var shapes: Array = objs["shapes"]
	var on_pad := m.on_pad()
	for i in range(shapes.size()):
		var s: Node3D = shapes[i]
		var p: Vector2 = pts[i]
		if on_pad:
			# They spread out all round the pad and grow quiet as it fills.
			var a := TAU * i / 6.0 + time * 0.4
			p = Vector2(cos(a), sin(a)) * (3.0 + 1.2 * m.fill)
		s.position = s.position.lerp(Vector3(p.x, 0.6 + 0.5 * absf(sin(time * 4.0 + i)) * (1.0 - m.fill), p.y), 0.2)
		s.rotation += Vector3(0.07, 0.05, 0) * (1.0 - m.fill)


# ---------- every frame ----------

func _place_cube(_delta: float) -> void:
	var p := model.pos()
	var w := cell_pos(p.x, p.y)
	var hop := 0.0
	if model.moving():
		hop = 0.3 * sin(PI * clampf(model.t / model.dur, 0.0, 1.0))
	cube.position = w + Vector3(0, hop, 0)
	cube.rotation.y = atan2(float(model.facing.x), float(model.facing.y))


func _held_dir() -> Vector2i:
	if Input.is_action_pressed("move_right"):
		return Vector2i(1, 0)
	if Input.is_action_pressed("move_left"):
		return Vector2i(-1, 0)
	if Input.is_action_pressed("move_up"):
		return Vector2i(0, -1)
	if Input.is_action_pressed("move_down"):
		return Vector2i(0, 1)
	return Vector2i.ZERO


func _input(event: InputEvent) -> void:
	if Controls.is_any_press(event):
		any_press_time = 0.0


func _physics_process(delta: float) -> void:
	if done:
		return
	time += delta
	any_press_time += delta
	if model is PuzzleRoom4:
		(model as PuzzleRoom4).pressing = any_press_time < 0.25 or _held_dir() != Vector2i.ZERO
	model.advance(delta, _held_dir())
	for e in model.events:
		_on_event(e)
	match room:
		1:
			_update_lamps()
		2:
			_update_sweets()
		3:
			_update_gates()
		_:
			_update_room4()
	_place_cube(delta)
	hint_clock += delta
	if kid and not hint_shown and hint_clock >= float(t.timers["hint_wait_seconds"]):
		_show_hint()
	var way := String(model.get("solved"))
	if way != "":
		_solved(way)


func _on_event(e: String) -> void:
	if e == "step":
		Sound.play("step_stone")
	elif e == "bump" or e.begins_with("crate_stuck"):
		Sound.play("puzzle_block")
	elif e.begins_with("crate_moved"):
		Sound.play("puzzle_bump")
	elif e.begins_with("button_ok"):
		Sound.play("puzzle_button")
	elif e == "lever":
		Sound.play("puzzle_lever")
	elif e in ["sent_back", "missed", "bumped", "touched"] or e.begins_with("button_wrong"):
		# A failed try: nothing is lost; the room resets for that try (REQ-PUZ-03).
		Sound.play("puzzle_reset")
		cube.set_face("ouch")
		get_tree().create_timer(0.5).timeout.connect(func() -> void: cube.set_face("open"))
		if kid:
			_show_hint()


## The kid-mode hint words for this room's ways (REQ-PUZ-14).
func _show_hint() -> void:
	if not kid:
		return
	if not hint_panel.visible:
		Sound.play("puzzle_hint")
	hint_shown = true
	var ways: Dictionary = t.room(room)["ways"]
	var lines: Array[String] = []
	for w in ways:
		lines.append(String(t.hints.get(w, "")))
	hint_panel.text = "\n".join(lines)
	hint_panel.visible = true


func _solved(way: String) -> void:
	done = true
	Sound.play("puzzle_solved")
	Fx.sparkle(cube, Color("#8dffb0"))
	var res := Session.puzzle_solved(room, way)
	await get_tree().create_timer(1.6).timeout
	ended.emit({"solved": true, "way": way, "result": res})


func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event.is_action_pressed("back") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		done = true
		ended.emit({"solved": false})
