class_name PuzzleView
extends Node3D
## A puzzle in its own world (REQ-DUN-14, -15; REQ-PUZ-01 to -18): a round floor of
## squares, as in the approved puzzle sample (prototypes/puzzle_samples/index.html).
## Solved by walking and bumping only; moves do nothing here (REQ-PUZ-02). Failing
## costs nothing (REQ-PUZ-03). One solve, one way, one move; then it closes (REQ-PUZ-04,
## -06). Kid mode: a hint after 30 seconds and after each failed try (REQ-PUZ-13, -14).
## The rules are the models in rules/; this only draws them and passes the keys.
## The look is the sample's, as recorded in the approved video (DEC-090): the room
## (lines 146-254), the lights (88-97), the camera (298-303) and the words over the
## picture (854-891, drawn here at 4/3 of the sample's 960 x 540).

signal ended(result: Dictionary)

const CS := 1.5
const R := 8.0           # the round platform (sample line 148)
const DEEP := 7.0
const BS := 1.11         # the sample draws the bridges 1.11 times the walkthrough's size
const PH := 3.9          # pillar height
const S := 4.0 / 3.0     # the sample's overlay is 960 x 540; the game's picture 1280 x 720
const CAM_WIDE_POS := Vector3(-9.5, 17, 21)
const CAM_WIDE_LOOK := Vector3(1.2, 0, -0.6)
const CAM_POS := Vector3(-4.2, 10.9, 12.6)
const CAM_LOOK := Vector3(0.45, 0, -0.1)
const PANEL := Color(16.0 / 255.0, 20.0 / 255.0, 36.0 / 255.0, 0.86)
const WORDS := Color("#fbeccb")
const GOLD := Color("#e9c46a")
# The sample's light strengths, divided by pi for Godot (as data/palette.json "look").
# GAIN: this renderer clips light at white where three.js rolls it off, so the
# strengths are scaled down to match the video's frames (measured, Claude's tuning).
const GAIN := 0.24
const SUN_K := 1.1 / PI * GAIN
const AMBIENT_K := 0.80 / PI * GAIN
const ROOM_K := 34.0 / PI * GAIN
const KEY_K := 0.85 / PI * GAIN

var room := 0
var t: Tables
var model: GridWalker
var cube: CubeActor
var camera: Camera3D
var kid := true
var hint_shown := false
var hint_clock := 0.0
var done := false
var time := 0.0
var any_press_time := 9.0
var objs := {}              # visuals by name
var colour := Color("#6fb8ff")
var env: Environment
var sun: DirectionalLight3D
var room_light: OmniLight3D
var key_light: OmniLight3D
var beams: Array[StandardMaterial3D] = []
var light_k := 1.0
var hud: Control
var title_text := ""
var hint_lines: Array[String] = []
var banner: Array[String] = []
var banner_x := 12.0
var cam_time := 0.0
var _seed := 7
var _boxes := {}


static func make(room_no: int) -> PuzzleView:
	var p := PuzzleView.new()
	p.room = room_no
	return p


static func cell_pos(c: float, r: float) -> Vector3:
	return Vector3(-6.0 + c * CS, 0.0, -3.0 + r * CS)


## Colours mixed as the sample mixes them (three.js lerps in linear light).
static func mix(a: Color, b: Color, k: float) -> Color:
	return a.srgb_to_linear().lerp(b.srgb_to_linear(), k).linear_to_srgb()


func _rnd() -> float:
	_seed = (_seed * 16807) % 2147483647
	return float(_seed) / 2147483647.0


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
	var env_node := WorldEnvironment.new()
	env = Look.environment()
	# The sample's own light grade (sat 1.3, contrast 1.1) and the video's lighter
	# grade for puzzle rooms (stitch_full_gameplay.py PUZZLE_LOOK), not full look C.
	env.ambient_light_color = Color("#ecdcff")
	Look.filmic(env, "puzzle_exposure")
	env.fog_density = 0.003
	env_node.environment = env
	add_child(env_node)
	sun = Look.sun()
	add_child(sun)
	_build_room()
	match room:
		1:
			_grid(0, 8, 0, 4)
		_:
			_grid(0, 8, 1, 3)
	cube = CubeActor.make(colour)
	cube.scale = Vector3.ONE * (0.8 / CubeActor.SCALE)     # the sample's cube is 0.8, the dungeon's 0.72
	add_child(cube)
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
	WideView.under(camera)
	add_child(camera)
	camera.position = CAM_WIDE_POS
	camera.look_at(CAM_WIDE_LOOK)
	camera.current = true
	_build_ui()
	_set_light(0.55 if room == 1 else 1.0)
	_place_cube(0.0)
	Sound.music("puzzle")


## How bright the room is, 0 to 1 (the sample's LIGHT.k; Covered Lamps starts dim).
func _set_light(k: float) -> void:
	light_k = k
	sun.light_energy = SUN_K * k
	env.ambient_light_energy = AMBIENT_K * (0.25 + 0.75 * k)
	room_light.light_energy = ROOM_K * k
	key_light.light_energy = KEY_K * k
	for m in beams:
		m.albedo_color.a = 0.34 * (0.4 + 0.6 * k)


# ---------- the room: a round platform in the dark gap, three rope bridges ----------

func _build_room() -> void:
	var arm := String(t.room(room)["arm"])
	var tint := Color(String(t.palette["arm_tints"][arm]))
	var under := Shapes.surface(Look.colour("under"), "stone", Vector2(3.2, 3.2), 0.95).with("sinks", 1.0)
	var paving := Shapes.surface(mix(tint, Color("#cfc4ff"), 0.45), "paving", Vector2(R, R) * 1.005, 0.7, Paint.Map.QUARTER)     # one picture to the rim: past its end it began again
	add_child(Shapes.cylinder(R, R, 0.06, paving, Vector3(0, -0.022, 0), 96))
	# The tower it stands on, in stone courses, going down into the clouds.
	var tower := Shapes.surface(Look.colour("under"), "stone", Vector2(1, 1), 0.95, Paint.Map.MESH)
	tower.uv1_scale = Vector3(11.0, 1.6, 1.0)
	tower.with("sinks", 1.0)
	add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(R, -0.03), Vector2(R + 0.14, -0.12), Vector2(R + 0.14, -0.42), Vector2(R - 0.08, -0.58), Vector2(R - 0.2, -2.0), Vector2(R - 0.6, -4.0), Vector2(R - 0.8, -DEEP)]), 96), tower))
	add_child(Night.make(90, false))
	var rim := Shapes.torus(R - 0.15, R + 0.15, Shapes.mat(Props.GOLD, 0.35, 0.6), Vector3(0, 0.03, 0))
	(rim.mesh as TorusMesh).rings = 96
	add_child(rim)
	room_light = Look.omni("room_light")
	room_light.light_color = Color("#fff0d0")
	room_light.omni_range = 30.0
	room_light.omni_attenuation = 1.4
	room_light.position = Vector3(0, 6.5, 0)
	add_child(room_light)
	# A soft key light over the play floor (sample line 96). The sample's is a spot
	# light; a lamp light that does not fade with distance is used here, since a new
	# kind of light would make the browser prepare its drawing programs again (W-01).
	key_light = Look.omni("room_light")
	key_light.light_color = Color("#fff7f0")
	key_light.omni_range = 26.0
	key_light.omni_attenuation = 0.0
	key_light.position = Vector3(-3, 17, 7)
	add_child(key_light)
	# The door the cube came in by is the west bridge; the two to the fights leave east.
	var pier_top := Shapes.surface(mix(tint, Color.WHITE, 0.4), "slab", Vector2(4.2, 4.2), 0.7)
	var far_top := Shapes.surface(mix(tint, Color("#2a2f55"), 0.55), "slab", Vector2(4.2, 4.2), 0.7)
	var wall := Shapes.surface(Look.colour("wall", "#746cb4"), "stone", Vector2(2.6, 2.6), 0.85)
	var bl := 9.0
	var ez := 3.0
	var ex := sqrt(R * R - ez * ez)
	_pier(-R - 0.5, -R + 1.6, 0.0, pier_top, under)
	_bridge(Vector3(-R - 0.5, 0, 0), Vector3(-R - 0.5 - bl, 0, 0))
	_far_end(-R - 0.5 - bl, 0.0, -1.0, far_top, under, wall)
	for z in [-ez, ez]:
		_pier(ex - 1.2, ex + 0.5, z, pier_top, under)
		_bridge(Vector3(ex + 0.5, 0, z), Vector3(ex + 0.5 + bl, 0, z))
		_far_end(ex + 0.5 + bl, z, 1.0, far_top, under, wall)
	_build_pillars()
	_build_board()
	_build_mushrooms()


func _pier(x0: float, x1: float, z: float, top: Material, under: Material) -> void:
	add_child(Shapes.box(Vector3(x1 - x0, DEEP, 2.3), under, Vector3((x0 + x1) * 0.5, -DEEP * 0.5 + 0.0, z)))
	add_child(Shapes.box(Vector3(x1 - x0, 0.04, 2.3), top, Vector3((x0 + x1) * 0.5, -0.016, z)))     # just under the round paving, which covers it


func _bridge(p0: Vector3, p1: Vector3) -> void:
	var b := BridgeLook.make_still(p0.distance_to(p1) / BS)
	b.scale = Vector3.ONE * BS
	b.position = p0
	b.rotation.y = atan2(-(p1.z - p0.z), p1.x - p0.x)
	add_child(b)


## The landing and the doorway at the far end of a bridge (sample lines 196-201).
func _far_end(x: float, z: float, dir: float, top: Material, under: Material, wall: Material) -> void:
	_pier(minf(x, x + dir * 3.4), maxf(x, x + dir * 3.4), z, top, under)
	for sd in [-1.0, 1.0]:
		add_child(Shapes.box(Vector3(0.4, 3.8, 3.2), wall, Vector3(x + dir * 3.2, 1.9, z + sd * 2.6)))
	add_child(Shapes.box(Vector3(0.4, 0.9, 8.4), wall, Vector3(x + dir * 3.2, 3.35, z)))
	var l := Look.omni("room_light")
	l.light_color = Color("#ffe0b0")
	l.light_energy = 5.0 / PI
	l.omni_range = 8.0
	l.omni_attenuation = 1.6
	l.position = Vector3(x + dir * 2.2, 2.2, z)
	add_child(l)


## Three carved pillars, each with a round paper lantern on a wooden arm and a soft beam.
func _build_pillars() -> void:
	var post := Shapes.mat(Props.DARK_WOOD, 0.7)
	var lant: Array = t.palette.get("look", {}).get("lanterns", ["#ffc98a", "#ffb0cf", "#a8f0cf"])
	var angles := [0.0, 90.0, 135.0]
	for i in range(3):
		var th := deg_to_rad(float(angles[i]))
		var x := (R - 0.4) * cos(th)
		var z := -(R - 0.4) * sin(th)
		var pillar := Props.pillar(PH, 0.19)
		pillar.position = Vector3(x, 0, z)
		pillar.rotation.y = th
		add_child(pillar)
		var ix := -cos(th)
		var iz := sin(th)
		var arm := Shapes.mesh(Shapes.rounded_box(Vector3(0.95, 0.08, 0.08), 0.025, 2), post, Vector3(x + ix * 0.45, PH - 0.42, z + iz * 0.45))
		arm.rotation.y = -atan2(iz, ix)
		add_child(arm)
		var lc := Color(String(lant[i % lant.size()]))
		var at := Vector3(x + ix * 0.82, PH - 0.98, z + iz * 0.82)
		var l := Props.lantern(lc, 0.24, 0.32, 1.3)
		l.position = at
		add_child(l)
		var ray := Props.beam(at.y - 0.05, 0.2, 1.25, Color("#ffe9c4"), 0.22)
		ray.position = at + Vector3(0, -0.15, 0)
		add_child(ray)
		# Where the beam meets the floor.
		var pool := Shapes.unshaded(Color(1.0, 0.94, 0.78, 0.07))
		pool.albedo_texture = Shapes.soft_spot()
		beams.append(pool)
		var spot := PlaneMesh.new()
		spot.size = Vector2(3.4, 3.4)
		add_child(Shapes.mesh(spot, pool, Vector3(at.x, 0.034, at.z)))


## The quiz board of the room, at the back, out of the way of the puzzle (lines 227-234).
func _build_board() -> void:
	var board := Node3D.new()
	board.position = Vector3(5.0, 1.75, -5.0)
	board.rotation.y = atan2(-5.0, 5.0)
	board.add_child(Props.quiz_board(2.9, 1.9, 0.8, 0.62))
	var q := Shapes.sign_label("?", 260, Color("#1f0f04"))
	q.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	q.outline_size = 0
	q.position = Vector3(0, 0.02, 0.08)
	board.add_child(q)
	add_child(board)


## Little round mushrooms in sweet colours along the rim (lines 235-244).
func _build_mushrooms() -> void:
	var L: Dictionary = t.palette.get("look", {})
	var caps: Array = L.get("mushroom_caps", ["#ff9ec4", "#ffd76a", "#8fe3c0", "#9ccbff", "#c9a8ff"])
	var glow := Color(String(L.get("mushroom_glow", "#3a2a55")))
	var spots: Array = []
	for k in range(34):
		var a := _rnd() * TAU
		var deg := rad_to_deg(a)
		var rr := R - 0.45 - _rnd() * 0.25
		var sc := 0.9 + _rnd() * 0.8
		if absf(deg - 180.0) < 14.0 or deg < 34.0 or deg > 326.0:
			continue      # keep the bridge ends clear
		var turn := Basis(Vector3(sin(a), 0, -cos(a)), 0.12) * Basis(Vector3.UP, a * 7.0)
		spots.append([Transform3D(turn.scaled(Vector3.ONE * sc), Vector3(rr * cos(a), 0.0, rr * sin(a))), String(caps[k % caps.size()])])
	add_child(Props.mushrooms(spots, glow))


## The squares of the puzzle floor: pale tiles let into the paving, with a groove round
## each one, so a square reads as a square without drawn lines.
func _grid(c0: int, c1: int, r0: int, r1: int) -> void:
	var tiles: Array = [[], []]
	var beds: Array = []
	for c in range(c0, c1 + 1):
		for r in range(r0, r1 + 1):
			var p := cell_pos(c, r)
			(tiles[(c + r) % 2] as Array).append(Transform3D(Basis(Vector3.UP, PI * 0.5 * ((c * 7 + r * 3) % 4)), p + Vector3(0, 0.006, 0)))
			beds.append(Transform3D(Basis(), p + Vector3(0, 0.004, 0)))
	var bed := BoxMesh.new()
	bed.size = Vector3(CS - 0.06, 0.02, CS - 0.06)
	add_child(Shapes.batch(bed, Shapes.mat(Color("#5b4f86"), 0.95), beds))
	var tile := Shapes.rounded_box(Vector3(CS - 0.13, 0.046, CS - 0.13), 0.02, 3)
	for k in range(2):
		var m := Shapes.surface([Color("#fff6ea"), Color("#d3c4f7")][k], "tile", Vector2(CS - 0.13, CS - 0.13), 0.5, Paint.Map.OBJECT).with("shift", Vector2(0.5, 0.5)).with("bumps", 0.7)
		add_child(Shapes.batch(tile, m, tiles[k]))


func _ring(cell: Vector2i) -> void:
	var r := PuzzleProps.ring()
	r.position = cell_pos(cell.x, cell.y)
	add_child(r)


## The bars of the sample's gate picture, blue with gold bars: a lacquered panel (the
## first child) with rounded brass bars, two rails and a stud where they cross.
func _barred(sz: Vector3, along_z: bool, blue: Material, gold: Material, count: int) -> Node3D:
	var g := Node3D.new()
	var thin := Vector3(0.45, 1, 1) if along_z else Vector3(1, 1, 0.45)
	g.add_child(Shapes.box(sz * thin, blue))
	var across := sz.z if along_z else sz.x
	var bw := across / float(count) * 0.30
	var bar := Shapes.rounded_box(Vector3(bw, sz.y, bw), bw * 0.42, 4)
	var deep := (sz.x if along_z else sz.z) * 1.1
	var rail := Shapes.rounded_box(Vector3(deep, 0.17, across + 0.02) if along_z else Vector3(across + 0.02, 0.17, deep), 0.06, 4)
	for sy: float in [-1.0, 1.0]:
		g.add_child(Shapes.mesh(rail, gold, Vector3(0, sy * sz.y * 0.36, 0)))
	for i in range(count):
		var u := -across * 0.5 + across * (i + 0.5) / float(count)
		var at := Vector3(0, 0, u) if along_z else Vector3(u, 0, 0)
		g.add_child(Shapes.mesh(bar, gold, at))
		for sy: float in [-1.0, 1.0]:
			for side: float in [-1.0, 1.0]:
				var out := Vector3(side * deep * 0.5, sy * sz.y * 0.36, 0) if along_z else Vector3(0, sy * sz.y * 0.36, side * deep * 0.5)
				g.add_child(Shapes.ball(0.055, gold, at + out))
	return g


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	hud = Control.new()
	hud.theme = UI.theme()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(_draw_hud)
	ui.add_child(hud)
	var pair: Array = (t.room(room)["quiz"] as Dictionary).keys()
	title_text = t.say("puzzle_title_video", {"a": pair[0], "b": pair[1]})


# ---------- Room 1 ----------

func _build_lamps() -> void:
	var lantern := OmniLight3D.new()       # the child sees the squares nearby (sample line 431)
	lantern.light_color = Color("#ffe2b0")
	lantern.light_energy = 9.0 / PI
	lantern.omni_range = 8.0
	lantern.omni_attenuation = 1.4
	add_child(lantern)
	objs["lantern"] = lantern
	var gold := Shapes.mat(GOLD, 0.35, 0.6)
	var lamps: Array = []
	for i in range(3):
		var l: Vector2i = (model as PuzzleLamps).lamps[i]
		var m := Shapes.mat(Color("#8f8676"), 0.6)
		var disc := Shapes.cylinder(0.58, 0.62, 0.1, m, cell_pos(l.x, l.y) + Vector3(0, 0.05, 0), 28)
		add_child(disc)
		add_child(Shapes.torus(0.55, 0.65, gold, cell_pos(l.x, l.y) + Vector3(0, 0.1, 0)))
		# a sleepy little face on the lamp (the sample's lanternFace, line 419)
		var ink := Shapes.mat(Color("#5a3206"), 0.8)
		var face := Node3D.new()
		face.position = cell_pos(l.x, l.y) + Vector3(0, 0.1, 0)
		for ex in [-0.19, 0.19]:
			face.add_child(Shapes.ball(0.06, ink, Vector3(ex, 0, -0.05), Vector3(1, 0.3, 1)))
		for k in range(5):
			var a := PI * (0.2 + 0.15 * k)
			face.add_child(Shapes.ball(0.03, ink, Vector3(cos(a) * 0.13, 0, 0.06 + sin(a) * 0.1), Vector3(1, 0.3, 1)))
		add_child(face)
		var ll := OmniLight3D.new()
		ll.position = cell_pos(l.x, l.y) + Vector3(0, 1.6, 0)
		ll.omni_range = 7.0
		ll.omni_attenuation = 2.0
		ll.light_energy = 0.0
		ll.light_color = Color("#ffa64d")
		add_child(ll)
		lamps.append([m, ll])
	objs["lamps"] = lamps
	var crates: Array = []
	for i in range(3):
		var cr := Node3D.new()
		cr.add_child(Props.crate(1.25))
		add_child(cr)
		crates.append(cr)
	objs["crates"] = crates
	for s in (model as PuzzleLamps).stones:
		var b := PuzzleProps.block(1.34, 1.12)
		b.position += cell_pos(s.x, s.y)
		add_child(b)
	var lever := Node3D.new()
	lever.position = cell_pos((model as PuzzleLamps).lever.x, (model as PuzzleLamps).lever.y)
	lever.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(0.95, 0.16, 0.95), 0.05), PuzzleProps.violet(), Vector3(0, 0.08, 0)))
	lever.add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0.0, 0.42), Vector2(0.16, 0.40), Vector2(0.28, 0.33), Vector2(0.35, 0.22), Vector2(0.38, 0.16)]), 28), PuzzleProps.brass()))
	var arm := Node3D.new()
	arm.position.y = 0.3
	arm.rotation.z = 0.6
	arm.add_child(Shapes.cylinder(0.045, 0.06, 1.0, PuzzleProps.brass(), Vector3(0, 0.5, 0), 14))
	var knob := Shapes.mat(Color("#e8433f"), 0.12).with("rim", 0.9)
	knob.emission = Color("#ff3030")
	knob.emission_energy_multiplier = 0.16
	arm.add_child(Shapes.ball(0.2, knob, Vector3(0, 1.0, 0)))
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
		(lp[0] as Paint).albedo_color = Color("#ffc35c") if lit else Color("#8f8676")
		(lp[0] as Paint).emission = Color("#ff9a2e") if lit else Color.BLACK
		(lp[0] as Paint).emission_energy_multiplier = 0.7
		(lp[1] as OmniLight3D).light_energy = 5.0 / PI if lit else 0.0
	(objs["lever_arm"] as Node3D).rotation.z = -0.6 if m.lifted else 0.6
	var lit_n := 0
	for i in range(3):
		if m.lamp_lit(i):
			lit_n += 1
	# The room starts dim; each lamp awake makes it brighter (sample lines 428, 455).
	var want := 0.55 + 0.16 * lit_n
	if absf(want - light_k) > 0.002:
		_set_light(move_toward(light_k, want, 0.02))
	(objs["lantern"] as Node3D).position = cube.position + Vector3(0, 3.4, 0)
	# Kid-mode picture hints: the crate that can move first wobbles; the path glows.
	if kid and hint_shown:
		var f := m.free_crate()
		if f >= 0:
			(crates[f] as Node3D).rotation.z = 0.08 * sin(time * 12.0)
		(objs["path"] as Node3D).visible = true


# ---------- Room 2 ----------

const BUTTON_COL := {"pink": Color("#ee5b7f"), "yellow": Color("#f7bd34"), "teal": Color("#27b598")}


## A round sweet, bumpy with little drops like a laddu, not a plain ball.
func _sweet(tint: Color) -> Paint:
	var m := Shapes.surface(tint, "sweet", Vector2(0.5, 0.5), 0.45, Paint.Map.MESH)
	m.uv1_scale = Vector3(3.0, 1.5, 1.0)
	m.emission = tint
	m.emission_energy_multiplier = 0.12
	return m.with("rim", 0.5)


func _build_sweets() -> void:
	_ring((model as PuzzleSweets).start)
	_ring((model as PuzzleSweets).far_door)
	var wood := Shapes.surface(Color("#e0a050"), "wood", Vector2(2.2, 1.1), 0.75, Paint.Map.OBJECT).with("bumps", 0.45)
	var carved := PuzzleProps.violet()
	var blue := Shapes.surface(Color("#4f6ae0"), "wood", Vector2(1.4, 0.7), 0.35, Paint.Map.OBJECT)
	var bars := PuzzleProps.brass()
	var lane_mat := Shapes.unshaded(Color(120.0 / 255.0, 60.0 / 255.0, 110.0 / 255.0, 0.16))
	var arrow_mat := PuzzleProps.brass(0.45)
	var rl := sqrt(2.2 * 2.2 + 1.6 * 1.6)
	var arrows: Array = []
	var arrow_m: ArrayMesh = null
	for lane_c in (model as PuzzleSweets).lanes:
		var c := int(lane_c)
		var x := cell_pos(c, 0).x
		var ramp := Node3D.new()
		ramp.position = Vector3(x, 0.8, -4.7)
		ramp.rotation.x = atan2(1.6, 2.2)
		ramp.add_child(Shapes.box(Vector3(1.3, 0.25, rl), wood, Vector3(0, -0.125, 0)))
		for sx in [-1.0, 1.0]:
			ramp.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(0.18, 0.42, rl + 0.1), 0.07, 4), carved, Vector3(sx * 0.73, 0.03, 0)))
			ramp.add_child(Shapes.ball(0.11, bars, Vector3(sx * 0.73, 0.28, rl * 0.5 - 0.06)))
		add_child(ramp)
		# the lane: a faint stripe with arrows the way the sweets roll
		var z0 := -3.6
		var edge := sqrt(R * R - x * x) - 0.2
		add_child(Shapes.box(Vector3(1.3, 0.005, edge - z0), lane_mat, Vector3(x, 0.035, (z0 + edge) * 0.5)))
		var tile := (edge - z0) / 7.0
		if arrow_m == null:
			arrow_m = PuzzleProps.chevron(0.74, 0.42)
		for k in range(7):
			arrows.append(Transform3D(Basis(), Vector3(x, 0.04, z0 + tile * (k + 0.5))))
		for sx in [-1.0, 1.0]:
			add_child(Shapes.cylinder(0.075, 0.085, 4.5, carved, Vector3(x + sx * 0.85, 2.25, -5.3), 16))
			add_child(Shapes.ball(0.13, bars, Vector3(x + sx * 0.85, 4.55, -5.3)))
		var gate := _barred(Vector3(1.5, 1.5, 0.25), false, blue, bars, 4)
		gate.position = Vector3(x, 3.7, -5.3)
		add_child(gate)
		objs["gate_%d" % c] = gate
	add_child(Shapes.batch(arrow_m, arrow_mat, arrows))
	var buttons := {}
	for bname in (model as PuzzleSweets).buttons:
		var cell: Vector2i = (model as PuzzleSweets).buttons[bname]
		var col: Color = BUTTON_COL[bname]
		var foot := PuzzleProps.collar()
		foot.position = cell_pos(cell.x, cell.y)
		add_child(foot)
		var top_m := PuzzleProps.enamel(col)
		var top := PuzzleProps.cap(top_m)
		top.position = cell_pos(cell.x, cell.y) + Vector3(0, 0.14, 0)
		add_child(top)
		var lamp := OmniLight3D.new()
		lamp.light_color = col
		lamp.light_energy = 0.0
		lamp.omni_range = 4.0
		lamp.omni_attenuation = 1.6
		lamp.position = cell_pos(cell.x, cell.y) + Vector3(0, 0.8, 0)
		add_child(lamp)
		buttons[bname] = [top, top_m, lamp]
	objs["buttons"] = buttons
	# The sign: the order as three coloured circles with 1, 2, 3 and arrows (lines 586-597).
	var board := Node3D.new()
	board.position = Vector3(-5.5, 1.75, -3.9)
	board.rotation.x = -0.3
	board.add_child(Props.quiz_board(3.05, 1.2, 0.0))
	var ink := Shapes.unshaded(Color("#7a4a1e"))
	var arrow := PuzzleProps.chevron(0.22, 0.2)
	for i in range(3):
		var n: String = (model as PuzzleSweets).order[i]
		var px := -0.9 + 0.9 * i
		var dot := PuzzleProps.cap(PuzzleProps.enamel(BUTTON_COL[n], 0.3), 0.3)
		dot.scale.y = 0.4
		dot.position = Vector3(px, 0, 0.08)
		dot.rotation.x = PI * 0.5
		board.add_child(dot)
		var hoop := Shapes.torus(0.285, 0.335, PuzzleProps.brass(), Vector3(px, 0, 0.075))
		hoop.rotation.x = PI * 0.5
		board.add_child(hoop)
		var num := Shapes.sign_label(str(i + 1), 104, Color("#fff8e6"))
		num.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		num.outline_size = 22
		num.outline_modulate = Color("#3a1c08")
		num.position = Vector3(px, 0.01, 0.17)
		board.add_child(num)
		if i < 2:
			var ar := Shapes.mesh(arrow, ink, Vector3(px + 0.45, 0, 0.07))
			ar.transform.basis = Basis(Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0))
			board.add_child(ar)
	for sx in [-1.2, 1.2]:
		var leg := PuzzleProps.pole(1.5)
		leg.position = Vector3(-5.5 + sx, 0.0, -4.06)
		add_child(leg)
	add_child(board)
	objs["sign"] = board
	objs["sweet_nodes"] = []
	objs["sweet_mesh"] = SphereMesh.new()
	(objs["sweet_mesh"] as SphereMesh).radius = 0.38
	(objs["sweet_mesh"] as SphereMesh).height = 0.76
	objs["sweet_mats"] = [_sweet(Color("#f6a01a")), _sweet(Color("#ff8fb5")), _sweet(Color("#ffe066"))]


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
		var mat: Paint = buttons[bname][1]
		var on := m.pressed.has(bname)
		top.position.y = 0.06 if on else 0.14
		mat.emission_energy_multiplier = 0.95 if on else 0.12
		(buttons[bname][2] as OmniLight3D).light_energy = 4.0 / PI if on else 0.0
		if kid and hint_shown and m.next_button() == bname:
			mat.emission_energy_multiplier = 0.12 + 0.9 * absf(sin(time * 5.0))
	if m.chute_closed:
		for lane_c in (model as PuzzleSweets).lanes:
			var g: Node3D = objs["gate_%d" % int(lane_c)]
			g.position.y = move_toward(g.position.y, 2.2, 0.1)


# ---------- Room 3 ----------

func _build_gates() -> void:
	_ring((model as PuzzleGates).finish)
	var sand_mat := Shapes.surface(Color("#f0c065"), "sand", Vector2(2.6, 2.6), 1.0)
	var firm_tf: Array = []
	for c in range(9):
		for r in range(1, 4):
			if not (model as PuzzleGates).sand_cells.has(Vector2i(c, r)):
				firm_tf.append(Transform3D(Basis(), cell_pos(c, r) + Vector3(0, 0.025, 0)))
	add_child(PuzzleProps.sand_bed((model as PuzzleGates).sand_cells, CS, PuzzleView.cell_pos, sand_mat))
	var fm := BoxMesh.new()
	fm.size = Vector3(CS - 0.3, 0.02, CS - 0.3)
	var firm_mat := Shapes.glow_mat(Color("#fff3d0"), 0.0)
	var firm := Shapes.batch(fm, firm_mat, firm_tf)
	firm.visible = false
	add_child(firm)
	objs["firm"] = firm
	objs["firm_mat"] = firm_mat
	# Three gates. A slab or lintel between the camera and the cube turns see-through,
	# so nothing hides the cube (sample lines 401-414).
	var carved := PuzzleProps.violet()
	var brass := PuzzleProps.brass()
	var gates: Array = []
	for i in range(3):
		var x := cell_pos(int((model as PuzzleGates).gates[i]) + 0.5, 0).x
		for sz in [-1.0, 1.0]:
			add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0.0, 4.30), Vector2(0.07, 4.27), Vector2(0.10, 4.20), Vector2(0.07, 4.13), Vector2(0.16, 4.08), Vector2(0.16, 3.98), Vector2(0.115, 3.92), Vector2(0.115, 0.42), Vector2(0.17, 0.36), Vector2(0.17, 0.30), Vector2(0.20, 0.26), Vector2(0.20, 0.0)]), 20), carved, Vector3(x, 0, sz * 2.21)))
			for ring_y: float in [0.42, 3.90]:
				add_child(Shapes.torus(0.10, 0.17, brass, Vector3(x, ring_y, sz * 2.21)))
		# Each part has a solid look and a see-through look; the see-through one is
		# used only while it would hide the cube (see-through parts sort badly).
		var lintel_m := Shapes.see_through(PuzzleProps.VIOLET)
		lintel_m.roughness = 0.6
		var lintel := Shapes.mesh(Shapes.rounded_box(Vector3(0.4, 0.3, 4.8), 0.1), carved, Vector3(x, 4.2, 0))
		add_child(lintel)
		var blue := Shapes.surface(Color("#4f6ae0"), "wood", Vector2(1.4, 0.7), 0.35, Paint.Map.OBJECT)
		var gold := PuzzleProps.brass()
		var blue_t := Shapes.see_through(Color("#4f6ae0"))
		blue_t.emission = Color("#2a3a8a") * 0.1
		var gold_t := Shapes.see_through(PuzzleProps.BRASS)
		gold_t.emission = PuzzleProps.BRASS * 0.1
		var slab := _barred(Vector3(0.22, 1.9, 4.26), true, blue, gold, 8)
		slab.position = Vector3(x, 3.0, 0)
		add_child(slab)
		gates.append({"x": x, "slab": slab, "solid": [blue, gold], "clear": [blue_t, gold_t], "lintel": lintel,
			"lintel_m": [carved, lintel_m], "op": 1.0, "opl": 1.0})
	objs["gates"] = gates
	var timer := Node3D.new()
	timer.position = Vector3(-4.4, 2.0, -4.6)
	var glass := Shapes.see_through(Color(0.80, 0.93, 1.0, 0.30)).with("rim", 2.4)
	# Two round bulbs of blown glass with a narrow neck; bright lines where the glass
	# turns away and a white streak make it seen.
	var bulb := PackedVector2Array([Vector2(0.74, 1.18), Vector2(0.80, 1.02), Vector2(0.79, 0.86), Vector2(0.70, 0.64), Vector2(0.50, 0.40), Vector2(0.24, 0.17), Vector2(0.10, 0.04), Vector2(0.09, 0.0)])
	var upper := Shapes.mesh(Shapes.lathe(bulb, 40), glass)
	var under_bulb := PackedVector2Array()
	for i in range(bulb.size() - 1, -1, -1):
		under_bulb.append(Vector2(bulb[i].x, -bulb[i].y))
	var lower := Shapes.mesh(Shapes.lathe(under_bulb, 40), glass)
	var streak := Shapes.see_through(Color(1, 1, 1, 0.55))
	streak.emission = Color(0.5, 0.5, 0.55)
	for sy: float in [-1.0, 1.0]:
		for at: float in [0.95, 1.9]:           # two streaks, on the side toward the child
			var line := PackedVector3Array()
			var wide := PackedFloat32Array()
			for i in range(1, 6):
				line.append(Vector3(cos(at) * (bulb[i].x + 0.012), sy * bulb[i].y, sin(at) * (bulb[i].x + 0.012)))
				wide.append(0.026 * sin(PI * i / 6.0) * (1.0 if at < 1.2 else 0.5))
			timer.add_child(Shapes.mesh(Shapes.tube(line, wide, 8), streak))
	timer.add_child(lower)
	timer.add_child(upper)
	var sand_glow := Shapes.surface(Color("#ffc968"), "sand", Vector2(1.6, 1.6), 1.0, Paint.Map.OBJECT)
	sand_glow.emission = Color("#ff9a2e")
	sand_glow.emission_energy_multiplier = 0.12
	var top := Shapes.cylinder(0.68, 0.0, 1.02, sand_glow, Vector3(0, 0.6, 0), 24)
	var bot := Shapes.cylinder(0.0, 0.68, 1.02, sand_glow, Vector3(0, -0.6, 0), 24)
	var stream := Shapes.cylinder(0.035, 0.035, 1.1, sand_glow, Vector3(0, -0.55, 0), 8)
	timer.add_child(top)
	timer.add_child(bot)
	timer.add_child(stream)
	var foot_shape := Shapes.lathe(PackedVector2Array([Vector2(0.0, 0.10), Vector2(0.80, 0.10), Vector2(0.86, 0.07), Vector2(0.90, 0.02), Vector2(0.97, 0.0), Vector2(1.0, -0.05), Vector2(0.97, -0.10), Vector2(0.0, -0.10)]), 44)
	for sy: float in [-1.0, 1.0]:
		var plate := Shapes.mesh(foot_shape, brass, Vector3(0, sy * 1.28, 0))
		if sy > 0.0:
			plate.rotation.x = PI
		timer.add_child(plate)
	var post_shape := Shapes.lathe(PackedVector2Array([Vector2(0.04, 1.2), Vector2(0.075, 1.1), Vector2(0.04, 0.98), Vector2(0.055, 0.5), Vector2(0.095, 0.06), Vector2(0.095, -0.06), Vector2(0.055, -0.5), Vector2(0.04, -0.98), Vector2(0.075, -1.1), Vector2(0.04, -1.2)]), 14)
	for k in range(3):
		timer.add_child(Shapes.mesh(post_shape, brass, Vector3(cos(k * 2.1) * 0.86, 0, sin(k * 2.1) * 0.86)))
	timer.scale = Vector3.ONE * 1.25
	add_child(timer)
	objs["sand_top"] = top
	objs["sand_bot"] = bot
	objs["stream"] = stream


func _update_gates() -> void:
	var m := model as PuzzleGates
	if kid and hint_shown:
		m.slow_sand = m.hint_slow
		(objs["firm"] as Node3D).visible = true
		(objs["firm_mat"] as Paint).emission_energy_multiplier = 0.5
	var gates: Array = objs["gates"]
	var cp := camera.position
	var q := cube.position
	var k_fade := 0.2
	for i in range(3):
		if m.shut(i) and not objs.has("shut_%d" % i):
			objs["shut_%d" % i] = true
			Sound.play("puzzle_gate")
		elif not m.shut(i):
			objs.erase("shut_%d" % i)
		var k := clampf(m.sand * 3.0 - i, 0.0, 1.0)
		var y := lerpf(3.0, 2.55, k / 0.8) if k < 0.8 else lerpf(2.55, 0.95, (k - 0.8) / 0.2)
		var g: Dictionary = gates[i]
		(g["slab"] as Node3D).position.y = y
		var hide_s := false
		var hide_l := false
		var tt := (float(g["x"]) - q.x) / (cp.x - q.x)
		if tt > 0.0 and tt < 1.0:
			for py in [0.2, 0.7, 1.3]:
				var ly: float = q.y + py + (cp.y - q.y - py) * tt
				var lz := q.z + (cp.z - q.z) * tt
				if absf(lz) < 2.9 and absf(ly - y) < 1.4:
					hide_s = true
				if absf(lz) < 3.1 and absf(ly - 4.2) < 0.6:
					hide_l = true
		g["op"] = lerpf(float(g["op"]), 0.22 if hide_s else 1.0, k_fade)
		g["opl"] = lerpf(float(g["opl"]), 0.22 if hide_l else 1.0, k_fade)
		var op := float(g["op"])
		var clear: Array = g["clear"]
		for mat: Paint in clear:
			mat.albedo_color.a = op
		var use: Array = clear if op < 0.98 else g["solid"]
		for part: MeshInstance3D in (g["slab"] as Node3D).get_children():
			part.material_override = use[0] if part.get_index() == 0 else use[1]
		var lm: Array = g["lintel_m"]
		(lm[1] as Paint).albedo_color.a = float(g["opl"])
		(g["lintel"] as MeshInstance3D).material_override = lm[1] if float(g["opl"]) < 0.98 else lm[0]
	var a := maxf(0.02, 1.0 - m.sand)
	var b := maxf(0.02, m.sand)
	var top: Node3D = objs["sand_top"]
	var bot: Node3D = objs["sand_bot"]
	top.scale = Vector3(a, a, a)
	top.position.y = 0.06 + 0.51 * a
	bot.scale = Vector3(b, b, b)
	bot.position.y = -1.2 + 0.51 * b
	(objs["stream"] as Node3D).visible = m.running and m.sand < 1.0


# ---------- Room 4 ----------

## A shape of the sample (lines 748-749) with flat faces, as its flatShading.
static func flat_mesh(m: Mesh) -> ArrayMesh:
	var arr := m.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nv: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, idx.size(), 3):
		var p0 := v[idx[i]]
		var p1 := v[idx[i + 1]]
		var p2 := v[idx[i + 2]]
		var n := (p1 - p0).cross(p2 - p0).normalized()
		if n.dot(nv[idx[i]] + nv[idx[i + 1]] + nv[idx[i + 2]]) < 0.0:
			n = -n
		st.set_normal(n)
		st.add_vertex(p0)
		st.add_vertex(p1)
		st.add_vertex(p2)
	return st.commit()


func _build_room4() -> void:
	_ring((model as PuzzleRoom4).start)
	# The lane from the door to the far pad: a strip of arrows; kid mode: green while safe.
	var lane_mat := Shapes.unshaded(Color(0.79, 0.63, 0.91, 0.1))
	add_child(Shapes.box(Vector3(10.6, 0.005, 1.25), lane_mat, Vector3(-0.1, 0.035, 0)))
	var arrow_mat := Shapes.unshaded(Color(0.79, 0.63, 0.91, 0.27))
	var arrow_tf: Array = []
	for k in range(8):
		arrow_tf.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0.04, 0)))
	var arrows := Shapes.batch(PuzzleProps.chevron(0.78, 0.58), arrow_mat, arrow_tf)
	add_child(arrows)
	objs["lane_mat"] = lane_mat
	objs["arrow_mat"] = arrow_mat
	objs["arrows"] = arrows
	objs["lane_op"] = 0.28
	var carved := PuzzleProps.violet()
	var gold := PuzzleProps.brass()
	add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(1.75, 0.14), Vector2(1.80, 0.12), Vector2(1.86, 0.05), Vector2(1.95, 0.02), Vector2(1.95, 0.0)]), 64), carved))
	# Its top is a carved flower, so the light that fills it lies on something made.
	var dial := Shapes.surface(Color("#b79cf4"), "lotus", Vector2(1.75, 1.75), 0.55, Paint.Map.QUARTER)
	add_child(Shapes.cylinder(1.75, 1.75, 0.02, dial, Vector3(0, 0.131, 0), 64))
	add_child(Shapes.torus(1.67, 1.83, gold, Vector3(0, 0.15, 0)))
	# The light fills the pad like a pie, as in the sample (line 759).
	var pie := ImmediateMesh.new()
	var fill_node := MeshInstance3D.new()
	fill_node.mesh = pie
	fill_node.material_override = Shapes.unshaded(Color(1.0, 0.88, 0.44, 0.72))
	fill_node.position.y = 0.155
	add_child(fill_node)
	objs["pie"] = pie
	objs["pie_fill"] = -1.0
	var pad_light := OmniLight3D.new()
	pad_light.light_color = Color("#ffe2a0")
	pad_light.light_energy = 0.0
	pad_light.omni_range = 8.0
	pad_light.omni_attenuation = 2.0
	pad_light.position = Vector3(0, 1.0, 0)
	add_child(pad_light)
	objs["pad_light"] = pad_light
	# The far pad: green, with a star, two flags and a soft beam.
	var far := Node3D.new()
	far.position = cell_pos((model as PuzzleRoom4).far_pad.x, (model as PuzzleRoom4).far_pad.y)
	far.add_child(Shapes.cylinder(0.72, 0.8, 0.12, carved, Vector3(0, 0.06, 0), 44))
	var green := PuzzleProps.enamel(Color("#2fbf78"), 0.66)
	green.emission_energy_multiplier = 0.25
	far.add_child(Shapes.cylinder(0.66, 0.66, 0.02, green, Vector3(0, 0.125, 0), 44))
	var pearl := Shapes.mat(Color("#fff6df"), 0.3).with("rim", 0.5)
	pearl.emission = Color("#fff0c8")
	pearl.emission_energy_multiplier = 0.35
	var star := Shapes.mesh(Star.mesh(0.40, 0.18, 0.05), pearl, Vector3(0, 0.15, 0))
	star.rotation.x = -PI * 0.5
	far.add_child(star)
	var far_ring := Shapes.torus(0.65, 0.79, gold, Vector3(0, 0.16, 0))
	far.add_child(far_ring)
	objs["far_ring"] = far_ring
	# Light standing up from it, brightest at its foot and gone at the top.
	var beam := Props.beam(3.2, 0.62, 0.85, Color(0.36, 1.0, 0.63), 0.35)
	beam.rotation.x = PI
	beam.position.y = 0.14
	far.add_child(beam)
	objs["beam_mat"] = beam.material_override if beam.material_override != null else beam.mesh.surface_get_material(0)
	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 1.0, 0)
	glow.light_color = Color("#5dffa0")
	glow.light_energy = 2.0 / PI
	glow.omni_range = 5.0
	glow.omni_attenuation = 2.0
	far.add_child(glow)
	var cloth := Shapes.mat(Color("#34c47e"), 0.8).with("rim", 0.4)
	for sz in [-0.95, 0.95]:
		var pole := PuzzleProps.pole(1.5)
		pole.position = Vector3(0.15, 0, sz)
		far.add_child(pole)
		var flag := PuzzleProps.pennant(cloth)
		flag.position = Vector3(0.13, 1.28, sz)
		far.add_child(flag)
	add_child(far)
	# Six noisy shapes in sweet colours (sample lines 748-755).
	var cols := [Color("#ff5d8f"), Color("#ffd23f"), Color("#3ecfb2"), Color("#ff9f43"), Color("#b693ff"), Color("#ff6b4a")]
	var octa := SphereMesh.new()
	octa.radius = 0.5
	octa.height = 1.0
	octa.radial_segments = 4
	octa.rings = 1
	var torus := TorusMesh.new()
	torus.inner_radius = 0.19
	torus.outer_radius = 0.53
	torus.rings = 20
	torus.ring_segments = 10
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.42
	cone.height = 0.9
	cone.radial_segments = 5
	cone.rings = 0
	var ico := SphereMesh.new()
	ico.radius = 0.46
	ico.height = 0.92
	ico.radial_segments = 5
	ico.rings = 2
	var cub := Shapes.rounded_box(Vector3(0.7, 0.7, 0.7), 0.09, 3)
	var tetra := CylinderMesh.new()
	tetra.top_radius = 0.0
	tetra.bottom_radius = 0.6
	tetra.height = 0.75
	tetra.radial_segments = 3
	tetra.rings = 0
	var meshes: Array[Mesh] = [flat_mesh(octa), torus, flat_mesh(cone), flat_mesh(ico), cub, flat_mesh(tetra)]
	var shapes: Array = []
	for i in range(6):
		# Carved and polished, like toys cut from coloured stone.
		var m := Shapes.surface(cols[i], "carved", Vector2(0.9, 0.9), 0.3, Paint.Map.OBJECT)
		m.emission = cols[i]
		m.emission_energy_multiplier = 0.22
		m.with("rim", 0.9)
		var s := Shapes.mesh(meshes[i], m)
		add_child(s)
		shapes.append(s)
	objs["shapes"] = shapes


func _pie(fill: float) -> void:
	var pie: ImmediateMesh = objs["pie"]
	pie.clear_surfaces()
	if fill < 0.01:
		return
	var f := fill
	var n := maxi(3, int(48 * f))
	pie.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n):
		var a0 := PI * 0.5 + TAU * f * i / n
		var a1 := PI * 0.5 + TAU * f * (i + 1) / n
		var p0 := Vector3(cos(a0), 0, -sin(a0)) * 1.66
		var p1 := Vector3(cos(a1), 0, -sin(a1)) * 1.66
		for v: Vector3 in [Vector3.ZERO, p0, p1, Vector3.ZERO, p1, p0]:
			pie.surface_add_vertex(v)
	pie.surface_end()


func _update_room4() -> void:
	var m := model as PuzzleRoom4
	var safe := m.lane_safe()
	var op := lerpf(float(objs["lane_op"]), 0.75 if safe else 0.28, 0.15)
	objs["lane_op"] = op
	var lane_col := Color("#4dff9a") if safe else Color("#c9a0e8")
	(objs["lane_mat"] as StandardMaterial3D).albedo_color = Color(lane_col, 0.35 * op)
	(objs["arrow_mat"] as StandardMaterial3D).albedo_color = Color(lane_col, 0.95 * op)
	var mm := (objs["arrows"] as MultiMeshInstance3D).multimesh
	var tile := 10.6 / 8.0
	for k in range(8):
		var x := -0.1 - 5.3 + fposmod(k * tile + time * 0.6 * tile, 10.6)
		mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0.04, 0)))
	if safe and not objs.has("was_safe"):
		Sound.play("puzzle_lane_green")
	if safe:
		objs["was_safe"] = true
	else:
		objs.erase("was_safe")
	if absf(m.fill - float(objs["pie_fill"])) > 0.004:
		objs["pie_fill"] = m.fill
		_pie(m.fill)
	(objs["pad_light"] as OmniLight3D).light_energy = 6.0 / PI * m.fill
	if m.on_pad() and m.fill > 0.05 and not objs.has("filling"):
		objs["filling"] = true
		Sound.play("puzzle_pad_fill")
	elif not m.on_pad():
		objs.erase("filling")
	(objs["far_ring"] as Node3D).position.y = 0.16 + 0.05 * sin(time * 3.0)
	(objs["beam_mat"] as ShaderMaterial).set_shader_parameter("strength", 0.35 + 0.08 * sin(time * 2.0))
	var pts := m.shape_points()
	var shapes: Array = objs["shapes"]
	var on_pad := m.on_pad()
	var agit := (1.0 if on_pad else 0.7) * (1.0 - smoothstep(0.8, 1.0, m.fill))
	for i in range(shapes.size()):
		var s: Node3D = shapes[i]
		var p: Vector2 = pts[i]
		if on_pad:
			# They spread out all round the pad and grow quiet as it fills.
			var a := TAU * i / 6.0 + time * 0.4
			p = Vector2(cos(a), sin(a)) * (3.0 + 1.2 * m.fill)
		var ang := atan2(p.y, p.x)
		var front := maxf(0.0, -0.316 * cos(ang) + 0.949 * sin(ang))   # a shape on the camera's side stays low
		var ph := i * 1.7
		var y := 0.5 + absf(sin(time * (4.0 + fmod(ph, 2.0)) + ph)) * 1.1 * agit * (1.0 - 0.85 * front)
		s.position = s.position.lerp(Vector3(p.x, y, p.y), 0.2)
		s.rotation += Vector3(0.12, 0.08, 0) * agit
		s.scale = Vector3.ONE * (1.0 + 0.3 * sin(time * 9.0 + ph) * agit)


# ---------- every frame ----------

func _place_cube(_delta: float) -> void:
	var p := model.pos()
	var w := cell_pos(p.x, p.y)
	var hop := 0.0
	if model.moving():
		hop = 0.3 * sin(PI * clampf(model.t / model.dur, 0.0, 1.0))
	if model is PuzzleRoom4 and Vector2(w.x, w.z).length() < 1.8:
		hop += 0.14      # standing on the centre pad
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


func _process(delta: float) -> void:
	# The camera glides in from a wide view to the play view, as in the video (line 847).
	cam_time += delta
	var k := clampf((cam_time - 0.5) / 2.4, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	camera.position = CAM_WIDE_POS.lerp(CAM_POS, k)
	camera.look_at(CAM_WIDE_LOOK.lerp(CAM_LOOK, k))
	hud.queue_redraw()


func _physics_process(delta: float) -> void:
	if done:
		# The room keeps moving after the solve (crates rise, lamps glow); the rules stop.
		if room == 1:
			_update_lamps()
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
	if hint_lines.is_empty():
		Sound.play("puzzle_hint")
	hint_shown = true
	hint_lines.clear()
	var ways: Dictionary = t.room(room)["ways"]
	for w in ways:
		var h := String(t.hints.get(w, ""))
		if h != "":
			hint_lines.append(t.say("puzzle_hint_video", {"hint": h}) if hint_lines.is_empty() else h)


func _solved(way: String) -> void:
	done = true
	Sound.play("puzzle_solved")
	Fx.sparkle(cube, Color("#8dffb0"))
	var res := Session.puzzle_solved(room, way)
	# The "Move won" banner keeps clear of the cube (sample lines 362-376).
	var sx := camera.unproject_position(cube.global_position).x / S
	banner_x = 400.0 if sx < 450.0 else 12.0
	banner = [t.say("puzzle_move_won_video", {"move": res.get("move", "")}),
		t.say("puzzle_move_new_video") if res.get("new", false) else t.say("puzzle_move_held_video")]
	hint_lines.clear()
	cube.set_face("calm")
	var y0 := cube.position.y
	var tw := create_tween()
	for i in range(2):
		tw.tween_method(func(p: float) -> void: cube.position.y = y0 + 1.1 * 4.0 * p * (1.0 - p), 0.0, 1.0, 0.45)
	await get_tree().create_timer(1.6).timeout
	ended.emit({"solved": true, "way": way, "result": res})


func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event.is_action_pressed("back") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		done = true
		ended.emit({"solved": false})


# ---------- the words over the picture (sample lines 854-891) ----------

func _sb(fill: Color, radius: float) -> StyleBox:
	var key := "%s_%s" % [fill.to_html(), radius]
	if not _boxes.has(key):
		_boxes[key] = UI.box(fill, Color(0, 0, 0, 0), 0, int(round(radius * S)), 0)
	return _boxes[key]


## A rounded box, in the sample's 960 x 540 units.
func _rbox(r: Rect2, fill: Color, radius: float) -> void:
	hud.draw_style_box(_sb(fill, radius), Rect2(r.position * S, r.size * S))


## Letters at the sample's sizes: Selawik has Segoe UI's widths (core/fonts.gd).
func _px(size: float) -> int:
	return int(round(size * S))


func _width(text: String, size: float) -> float:
	var f: Font = hud.get_theme_default_font()
	return f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _px(size)).x / S


## Text whose middle sits at y (the sample's textBaseline "middle"), in 960 x 540 units.
func _text(text: String, size: float, at: Vector2, col: Color, centre: bool = false) -> void:
	var f: Font = hud.get_theme_default_font()
	var px := _px(size)
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var x := at.x * S - (w * 0.5 if centre else 0.0)
	var base := at.y * S + (f.get_ascent(px) - f.get_descent(px)) * 0.5
	hud.draw_string(f, Vector2(x, base), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)


## A dark tag with cream words (the sample's box()).
func _tag(text: String, size: float, x: float, y: float) -> void:
	var bw := _width(text, size) + 30.0
	var bh := size + 20.0
	_rbox(Rect2(x, y, bw, bh), PANEL, 10)
	_text(text, size, Vector2(x + 15.0, y + bh * 0.5 + 1.0), WORDS)


func _arrow(c: Vector2, dir: Vector2i, col: Color) -> void:
	var d := Vector2(dir) * 6.0
	var side := Vector2(-d.y, d.x)
	var pts := PackedVector2Array([(c + d) * S, (c - d * 0.8 + side) * S, (c - d * 0.8 - side) * S])
	hud.draw_colored_polygon(pts, col)


func _draw_hud() -> void:
	var w := 960.0
	var h := 540.0
	_tag(title_text, 19, 12, 10)
	_tag(t.say("puzzle_leave_claude"), 13, 12, h - 43)
	var held := Session.run.held.size() if Session.run != null else 0
	_rbox(Rect2(w - 214, 10, 202, 64), PANEL, 10)
	_text(t.say("puzzle_moves_video", {"moves": held}), 16, Vector2(w - 200, 31), WORDS)
	# How many of the room's puzzle ways still win a move (owner, 2026-12-22).
	var ways := Rewards.ways_left(t, room, Session.run.held if Session.run != null else [])
	_text(t.say("puzzle_left_claude", {"n": ways.x, "total": ways.y}), 16, Vector2(w - 200, 55), WORDS)
	# the arrow keys the child is pressing
	var kx := w - 134.0
	var ky := 88.0
	var kk := 34.0
	_rbox(Rect2(kx - 14, ky - 6, 136, 112), PANEL, 10)
	var quiet := model is PuzzleRoom4 and (model as PuzzleRoom4).on_pad() and not (model as PuzzleRoom4).pressing and not done
	if quiet:
		_text(t.say("puzzle_no_key_video"), 13, Vector2(kx + 54, ky + 8), Color("#ffe278"), true)
	else:
		_text(t.say("puzzle_keys_video"), 13, Vector2(kx + 54, ky + 8), WORDS, true)
	var on_dir := _held_dir() if not done else Vector2i.ZERO
	for k in [[Vector2i(0, -1), 1, 0], [Vector2i(-1, 0), 0, 1], [Vector2i(0, 1), 1, 1], [Vector2i(1, 0), 2, 1]]:
		var dir: Vector2i = k[0]
		var on := dir == on_dir
		var r := Rect2(kx + int(k[1]) * (kk + 3), ky + 22 + int(k[2]) * (kk + 3), kk, kk)
		_rbox(r, GOLD if on else Color("#3a4366"), 6)
		_arrow(r.get_center(), dir, Color("#2b1a00") if on else Color("#aab2d6"))
	if not banner.is_empty():
		_rbox(Rect2(banner_x, 58, 400, 92), Color(233.0 / 255.0, 196.0 / 255.0, 106.0 / 255.0, 0.96), 16)
		_text(banner[0], 34, Vector2(banner_x + 200, 92), Color("#2b1a00"), true)
		_text(banner[1], 20, Vector2(banner_x + 200, 128), Color("#2b1a00"), true)
	# a kid mode hint, in its own yellow box above the bottom edge
	var n := hint_lines.size()
	for i in range(n):
		var line := hint_lines[i]
		var tw := _width(line, 17)
		var y := h - 96.0 - 40.0 * (n - 1 - i)
		_rbox(Rect2(w * 0.5 - tw * 0.5 - 14, y, tw + 28, 34), Color(1.0, 226.0 / 255.0, 120.0 / 255.0, 0.95), 10)
		_text(line, 17, Vector2(w * 0.5, y + 18), Color("#2b1a00"), true)
