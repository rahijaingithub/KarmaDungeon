class_name Dungeon
extends Node3D
## The 3D dungeon, built from layout.json (TECHNICAL_DESIGN.md 2.6, 3.2): hall, four
## arms, eight combat rooms, four quiz and puzzle rooms, twelve bridges, roofs,
## lamps and Siddhashila. Look C colours from the approved sample picture
## (prototypes/final_gameplay/look_options_dull_fix.jpg, row C).

const WALL_COL := Color("#6c5fb4")
const CAP_COL := Color("#a49ae0")
const ROOF_COL := Color("#9d8fd6")
const UNDER_COL := Color("#2a2350")

var map: LayoutMap
var t: Tables
var lamp_nodes: Dictionary = {}     # karma -> {bowl, light, star, mat}
var karma_cubes: Dictionary = {}    # karma -> CubeActor
var roofs: Array[Node3D] = []
var bridge_nodes: Dictionary = {}   # id -> Node3D (still bridges)
var room_lights: Array[OmniLight3D] = []
var time := 0.0


static func make(tables: Tables, layout_map: LayoutMap) -> Dungeon:
	var d := Dungeon.new()
	d.t = tables
	d.map = layout_map
	d.build()
	return d


func v3(p: Vector2, y: float = 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)


func build() -> void:
	var L := map.L
	var wh := float(L["wall_height"])
	var rh := float(L["roof_height"])
	var stone := Shapes.brick_mat(WALL_COL, 0.42)
	var under := Shapes.mat(UNDER_COL, 1.0)
	# Floors and roofs of every rectangle.
	for r in map.rects:
		var w := float(r["x1"]) - float(r["x0"])
		var dz := float(r["z1"]) - float(r["z0"])
		var cx := (float(r["x0"]) + float(r["x1"])) * 0.5
		var cz := (float(r["z0"]) + float(r["z1"])) * 0.5
		var kind := String(r["kind"])
		if kind == "hall":
			continue
		var tint := Color(String(t.palette["arm_tints"].get(r["arm"], "#9c94d8")))
		var floor_col := tint.lerp(Color("#d9d2f2"), 0.55)
		if kind == "combat":
			floor_col = tint.lerp(Color("#f1e3c4"), 0.45)
		elif kind == "landing":
			floor_col = Color("#cdbf9f")
		var f := Shapes.box(Vector3(w, 0.2, dz), Shapes.textured(floor_col, 7, 0.25, 0.35, 0.75), Vector3(cx, -0.1, cz))
		add_child(f)
		add_child(Shapes.box(Vector3(w, 6.0, dz), under, Vector3(cx, -3.2, cz)))
		if kind == "corridor" or kind == "combat":
			var roof := Shapes.box(Vector3(w + 0.4, 0.22, dz + 0.4), Shapes.textured(ROOF_COL, 11, 0.2, 0.3, 0.9), Vector3(cx, rh, cz))
			add_child(roof)
			roofs.append(roof)
	_build_hall(rh)
	_build_walls(stone, wh)
	for d in map.dots:
		_build_dot(d)
	for c in map.combat:
		_build_combat(c)
	for b in map.bridges:
		_build_bridge(b)
	for l in map.lamps:
		_build_lamp(l)
	_build_siddhashila()
	_build_labels()
	_build_mushrooms()
	_build_ceiling_lamps()
	# The deep mist below the bridges.
	var mist := Shapes.box(Vector3(130, 0.2, 130), Shapes.mat(Color("#5d4fb8"), 1.0), Vector3(0, -7.0, 0))
	add_child(mist)


func _build_hall(rh: float) -> void:
	var hh := float(map.L["hall_half"])
	add_child(Shapes.box(Vector3(hh * 2, 0.2, hh * 2), Shapes.mat(Color("#f1e3c4"), 0.8), Vector3(0, -0.1, 0)))
	add_child(Shapes.box(Vector3(hh * 2, 6.0, hh * 2), Shapes.mat(UNDER_COL, 1.0), Vector3(0, -3.2, 0)))
	# Rings on the hall floor, as in the sample (red, cream, teal, red, cream).
	var rings := [[4.5, "#b3261e"], [4.0, "#f1e3c4"], [3.7, "#1f4b57"], [2.95, "#f1e3c4"], [2.75, "#b3261e"], [1.4, "#f6ecd4"]]
	var y := 0.005
	for rg in rings:
		var disc := Shapes.cylinder(float(rg[0]), float(rg[0]), 0.02, Shapes.mat(Color(String(rg[1])), 0.7), Vector3(0, y, 0), 48)
		add_child(disc)
		y += 0.004
	var gold := Shapes.mat(Color("#e9c46a"), 0.5)
	for k in range(16):
		var a := TAU * k / 16.0
		add_child(Shapes.ball(0.18, gold, Vector3(sin(a) * 3.33, 0.02, cos(a) * 3.33), Vector3(1, 0.1, 2)))
	var roof := Shapes.box(Vector3(hh * 2 + 0.4, 0.22, hh * 2 + 0.4), Shapes.textured(ROOF_COL, 11, 0.2, 0.3, 0.9), Vector3(0, rh, 0))
	add_child(roof)
	roofs.append(roof)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.1, 0)
	light.omni_range = 11.0
	light.light_energy = 1.0
	light.light_color = Color("#fff0d0")
	add_child(light)


## Walls wherever two different regions meet, except at doors (as the sample did).
func _build_walls(stone: Material, wh: float) -> void:
	var segs: Array = []
	var n := map.n
	var cell := map.cell
	for iz in range(1, n - 1):
		for ix in range(1, n - 1):
			var id := map.region[iz * n + ix]
			if id == 0 or map.regions[id]["kind"] == "dot":
				continue
			var x := -map.half + (ix + 0.5) * cell
			var z := -map.half + (iz + 0.5) * cell
			for dd: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nb := map.region[(iz + dd.y) * n + ix + dd.x]
				if nb == id or (nb != 0 and nb < id and map.regions[nb]["kind"] != "dot"):
					continue
				var wx := x + dd.x * cell * 0.5
				var wz := z + dd.y * cell * 0.5
				if map.near_door(Vector2(wx, wz)):
					continue
				segs.append([wx, wz, dd.x != 0])
	var wall_mesh := BoxMesh.new()
	wall_mesh.size = Vector3(cell + 0.3, wh, 0.34)
	var cap_mesh := BoxMesh.new()
	cap_mesh.size = Vector3(cell + 0.34, 0.14, 0.46)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = wall_mesh
	mm.instance_count = segs.size()
	var mc := MultiMesh.new()
	mc.transform_format = MultiMesh.TRANSFORM_3D
	mc.mesh = cap_mesh
	mc.instance_count = segs.size()
	for i in range(segs.size()):
		var s: Array = segs[i]
		var turn := Basis(Vector3.UP, PI * 0.5) if bool(s[2]) else Basis()
		mm.set_instance_transform(i, Transform3D(turn, Vector3(float(s[0]), wh * 0.5, float(s[1]))))
		mc.set_instance_transform(i, Transform3D(turn, Vector3(float(s[0]), wh + 0.07, float(s[1]))))
	var walls := MultiMeshInstance3D.new()
	walls.multimesh = mm
	walls.material_override = stone
	add_child(walls)
	var caps := MultiMeshInstance3D.new()
	caps.multimesh = mc
	caps.material_override = Shapes.mat(CAP_COL, 0.7)
	add_child(caps)


func _build_dot(d: Dictionary) -> void:
	var c: Vector2 = d["centre"]
	var r := float(d["r"])
	add_child(Shapes.cylinder(r, r, 0.2, Shapes.textured(Color("#e8dcc0"), 5, 0.3, 0.3, 0.8), v3(c, -0.1), 40))
	add_child(Shapes.cylinder(r * 0.72, r * 0.72, 0.02, Shapes.mat(Color("#5fbf86"), 0.7), v3(c, 0.01), 40))
	add_child(Shapes.cylinder(r, r * 0.9, 6.0, Shapes.mat(UNDER_COL, 1.0), v3(c, -3.2), 32))
	# Low stone rail round the edge, open where the three landings join.
	var rail_tf: Array = []
	var gaps: Array[Vector2] = []
	for b in map.bridges:
		if int(b["room"]) == int(d["room"]):
			var end: Vector2 = b["b"] if b["to"] == "dot" else b["a"]
			gaps.append((end - c).normalized())
	for k in range(36):
		var a := TAU * k / 36.0
		var dir := Vector2(cos(a), sin(a))
		var open := false
		for g in gaps:
			if dir.dot(g) > 0.92:
				open = true
		if not open:
			rail_tf.append(Transform3D(Basis(Vector3.UP, -a), v3(c + dir * (r - 0.05), 0.27)))
	var rail_m := BoxMesh.new()
	rail_m.size = Vector3(0.22, 0.55, 0.42)
	add_child(Shapes.batch(rail_m, Shapes.mat(Color("#b9aee6"), 0.8), rail_tf))
	# The roof of the round room, held up on four posts.
	var roof := Shapes.cylinder(r + 0.3, r + 0.3, 0.2, Shapes.textured(ROOF_COL, 11, 0.2, 0.3, 0.9), v3(c, 3.66), 40)
	add_child(roof)
	roofs.append(roof)
	for k in range(4):
		var a := TAU * (k + 0.5) / 4.0
		add_child(Shapes.cylinder(0.14, 0.18, 3.66, Shapes.mat(Color("#8f86c9"), 0.7), v3(c + Vector2(cos(a), sin(a)) * (r - 0.3), 1.83), 10))
	var light := OmniLight3D.new()
	light.position = v3(c, 3.0)
	light.omni_range = 7.0
	light.light_energy = 1.4
	light.light_color = Color("#fff1d6")
	add_child(light)
	# The quiz board and the puzzle archway.
	var board: Vector2 = d["board"]
	var to_c := (c - board).normalized()
	var bd := Node3D.new()
	bd.position = v3(board)
	bd.look_at_from_position(v3(board), v3(board - to_c), Vector3.UP)
	var wood := Shapes.mat(Color("#8a5a2c"), 0.7)
	bd.add_child(Shapes.box(Vector3(1.6, 1.1, 0.12), Shapes.mat(Color("#2f5a46"), 0.8), Vector3(0, 1.35, 0)))
	bd.add_child(Shapes.box(Vector3(1.75, 1.25, 0.08), wood, Vector3(0, 1.35, -0.05)))
	for sx in [-0.7, 0.7]:
		bd.add_child(Shapes.box(Vector3(0.1, 1.4, 0.1), wood, Vector3(sx, 0.7, 0)))
	var q := Shapes.sign_label("?", 96, Color("#fff6e4"))
	q.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	q.position = Vector3(0, 1.35, 0.08)
	q.rotation.y = PI
	bd.add_child(q)
	add_child(bd)
	var pz: Vector2 = d["puzzle"]
	var arch := Node3D.new()
	arch.look_at_from_position(v3(pz), v3(pz - (c - pz).normalized()), Vector3.UP)
	var glow := Shapes.glow_mat(Color("#9fe8ff"), 0.9)
	for sx in [-0.65, 0.65]:
		arch.add_child(Shapes.box(Vector3(0.22, 2.0, 0.22), Shapes.mat(Color("#8f86c9"), 0.7), Vector3(sx, 1.0, 0)))
	arch.add_child(Shapes.box(Vector3(1.6, 0.24, 0.24), Shapes.mat(Color("#8f86c9"), 0.7), Vector3(0, 2.0, 0)))
	arch.add_child(Shapes.box(Vector3(1.1, 1.8, 0.05), glow, Vector3(0, 0.95, 0)))
	add_child(arch)


func _build_combat(c: Dictionary) -> void:
	var carpet: Vector2 = c["carpet"]
	var u: Vector2 = c["u_dir"]
	var rug := Shapes.box(Vector3(1.6, 0.03, 3.2), Shapes.mat(Color("#c8323a"), 0.8), v3(carpet, 0.015))
	rug.rotation.y = atan2(u.x, u.y)
	add_child(rug)
	var trim := Shapes.box(Vector3(1.8, 0.02, 3.4), Shapes.mat(Color("#e9c46a"), 0.6), v3(carpet, 0.008))
	trim.rotation.y = rug.rotation.y
	add_child(trim)
	var k := String(c["karma"])
	var cube := CubeActor.make(Color(String(t.karma_by_name[k]["colour"])), k)
	var spot: Vector2 = c["karma_spot"]
	cube.position = v3(spot)
	cube.rotation.y = atan2(carpet.x - spot.x, carpet.y - spot.y)
	cube.set_face("calm")
	add_child(cube)
	karma_cubes[k] = cube
	var light := OmniLight3D.new()
	light.position = v3(c["centre"], 3.0)
	light.omni_range = 6.5
	light.light_energy = 1.2
	light.light_color = Color("#ffe6c8")
	add_child(light)


func _build_bridge(b: Dictionary) -> void:
	var a: Vector2 = b["a"]
	var e: Vector2 = b["b"]
	var g := BridgeLook.make_still(a.distance_to(e))
	g.position = v3(a, 0.0)
	g.rotation.y = atan2(-(e.y - a.y), e.x - a.x)
	add_child(g)
	bridge_nodes[b["id"]] = g


func _build_lamp(l: Dictionary) -> void:
	var k := String(l["karma"])
	var col := Color(String(t.karma_by_name[k]["colour"]))
	var lamp := Node3D.new()
	lamp.position = v3(l["pos"])
	add_child(lamp)
	lamp.add_child(Shapes.cylinder(0.3, 0.36, 0.14, Shapes.mat(Color("#1f6f6a"), 0.6), Vector3(0, 0.07, 0), 16))
	lamp.add_child(Shapes.cylinder(0.08, 0.1, 1.5, Shapes.mat(Color("#2a8a80"), 0.6), Vector3(0, 0.8, 0), 12))
	var bowl_mat := Shapes.mat(col, 0.4)
	var bowl := Shapes.ball(0.36, bowl_mat, Vector3(0, 1.72, 0), Vector3(1, 0.85, 1))
	lamp.add_child(bowl)
	var hg := Headgear.make(k, col)
	hg.scale = Vector3.ONE * 0.5
	hg.position = Vector3(0, 2.0, 0)
	lamp.add_child(hg)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.9, 0)
	light.omni_range = 2.6
	light.light_energy = 1.4
	light.light_color = col.lightened(0.4)
	light.visible = false
	light.set_meta("lamp", true)
	lamp.add_child(light)
	var star := Shapes.mesh(Star.mesh(0.32, 0.14, 0.06), Shapes.glow_mat(Color("#ffd23f"), 1.2), Vector3(0, 2.75, 0))
	star.visible = false
	lamp.add_child(star)
	lamp_nodes[k] = {"bowl": bowl, "mat": bowl_mat, "light": light, "star": star, "colour": col}


## Lit lamps for defeated karmas; gold stars for the Kevalgyan four in kid mode
## while that can still happen (REQ-DUN-11, REQ-KEV-06).
func show_progress(defeated: Array, kid_mode: bool, keval_possible: bool) -> void:
	for k in lamp_nodes:
		var ln: Dictionary = lamp_nodes[k]
		var lit := defeated.has(k)
		var m: StandardMaterial3D = ln["mat"]
		m.emission = ln["colour"].lightened(0.3) if lit else Color.BLACK
		m.emission_energy_multiplier = 2.0
		(ln["light"] as OmniLight3D).visible = lit
		var keval := bool(t.karma_by_name[k].get("kevalgyan", false))
		(ln["star"] as Node3D).visible = kid_mode and keval and keval_possible
	for k in karma_cubes:
		(karma_cubes[k] as Node3D).visible = not defeated.has(k)


func _build_siddhashila() -> void:
	var s: Dictionary = map.L["siddhashila"]
	var gold := Shapes.glow_mat(Color("#e9c46a"), 0.35)
	gold.metallic = 0.6
	gold.roughness = 0.35
	for x in s["dots_x"]:
		add_child(Shapes.cylinder(float(s["dot_radius"]), float(s["dot_radius"]), 0.4, gold, Vector3(float(x), 0.2, float(s["dots_z"])), 32))
	var cres := Node3D.new()
	cres.position = Vector3(0, 0.5, float(s["crescent_z"]))
	add_child(cres)
	var rad := float(s["crescent_radius"])
	# Half a ring, its curved side toward the swastika, open side away (REQ-DUN-10).
	for k in range(25):
		var a := PI * k / 24.0
		cres.add_child(Shapes.ball(0.9, gold, Vector3(cos(a) * rad, 0, sin(a) * rad)))
	var soul := Shapes.ball(0.7, Shapes.glow_mat(Color("#fff6d8"), 1.4), Vector3(0, float(s["soul_y"]) + 1.0, float(s["crescent_z"]) - 1.0))
	add_child(soul)


func _build_labels() -> void:
	for c in map.combat:
		var l := Shapes.sign_label(String(c["karma"]) + " Room", 40)
		l.position = v3(c["centre"], 3.1)
		add_child(l)
	for d in map.dots:
		var l := Shapes.sign_label(String(t.room(int(d["room"]))["name"]), 40)
		l.position = v3(d["centre"], 3.2)
		add_child(l)
	# Each arm's name over its door, facing the hall.
	for arm in map.arms:
		var l := Shapes.sign_label(String(arm["name"]), 36)
		l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		var at := map.P(arm, float(map.L["hall_half"]) + 0.2, 0.0)
		var face := map.P(arm, -1.0, 0.0)
		l.position = v3(at, 3.05)
		l.rotation.y = atan2(face.x, face.y)
		add_child(l)


func _build_mushrooms() -> void:
	var cols := [Color("#ff9ec4"), Color("#ffd76a"), Color("#8fe3c0"), Color("#9ccbff"), Color("#c9a8ff")]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var stems: Array = []
	var caps: Array = []
	var cap_cols: Array = []
	for r in map.rects:
		if String(r["kind"]) != "corridor":
			continue
		var count := int((float(r["x1"]) - float(r["x0"]) + float(r["z1"]) - float(r["z0"])) / 3.0)
		for i in range(count):
			var along_x := float(r["x1"]) - float(r["x0"]) > float(r["z1"]) - float(r["z0"])
			var x := rng.randf_range(float(r["x0"]) + 0.3, float(r["x1"]) - 0.3)
			var z := rng.randf_range(float(r["z0"]) + 0.3, float(r["z1"]) - 0.3)
			if along_x:
				z = float(r["z0"]) + 0.3 if rng.randf() < 0.5 else float(r["z1"]) - 0.3
			else:
				x = float(r["x0"]) + 0.3 if rng.randf() < 0.5 else float(r["x1"]) - 0.3
			if map.near_door(Vector2(x, z), 0.5):
				continue
			var sc := rng.randf_range(0.7, 1.2)
			stems.append(Transform3D(Basis().scaled(Vector3.ONE * sc), Vector3(x, 0.1 * sc, z)))
			caps.append(Transform3D(Basis().scaled(Vector3(sc, sc * 0.55, sc)), Vector3(x, 0.2 * sc, z)))
			cap_cols.append(cols[rng.randi_range(0, 4)])
	var stem_m := CylinderMesh.new()
	stem_m.top_radius = 0.05
	stem_m.bottom_radius = 0.07
	stem_m.height = 0.2
	stem_m.radial_segments = 6
	add_child(Shapes.batch(stem_m, Shapes.mat(Color("#fff3df"), 0.8), stems))
	var cap_m := SphereMesh.new()
	cap_m.radius = 0.17
	cap_m.height = 0.34
	cap_m.radial_segments = 10
	cap_m.rings = 5
	# One batch per cap colour with a plain coloured surface, not one batch with a
	# colour per mushroom: colour per copy needs its own drawing program, which cost
	# the browser about 5 seconds the first time (W-01).
	var by_colour := {}
	for i in range(caps.size()):
		var key: Color = cap_cols[i]
		if not by_colour.has(key):
			by_colour[key] = []
		(by_colour[key] as Array).append(caps[i])
	for key in by_colour:
		add_child(Shapes.batch(cap_m, Shapes.mat(key as Color, 0.45), by_colour[key]))


## Small hanging lamps along the arms, as in the sample picture: glowing bulbs, no
## extra lights, so they cost almost nothing.
func _build_ceiling_lamps() -> void:
	var bulbs: Array = []
	for r in map.rects:
		if String(r["kind"]) != "corridor":
			continue
		var x0 := float(r["x0"])
		var x1 := float(r["x1"])
		var z0 := float(r["z0"])
		var z1 := float(r["z1"])
		var along_x := x1 - x0 > z1 - z0
		var length := (x1 - x0) if along_x else (z1 - z0)
		var k := 3.0
		while k < length - 1.0:
			var p := Vector3(x0 + k, 3.25, (z0 + z1) * 0.5) if along_x else Vector3((x0 + x1) * 0.5, 3.25, z0 + k)
			bulbs.append(Transform3D(Basis().scaled(Vector3(1, 0.8, 1)), p))
			k += 6.0
	var m := SphereMesh.new()
	m.radius = 0.22
	m.height = 0.44
	m.radial_segments = 10
	m.rings = 6
	add_child(Shapes.batch(m, Shapes.glow_mat(Color("#fff0c8"), 2.5), bulbs))


func set_roofs(alpha: float) -> void:
	for r in roofs:
		r.visible = alpha > 0.01


func _process(delta: float) -> void:
	time += delta
	for k in lamp_nodes:
		var star: Node3D = lamp_nodes[k]["star"]
		if star.visible:
			star.rotation.y = time * 1.5
