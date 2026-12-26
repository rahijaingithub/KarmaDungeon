class_name Dungeon
extends Node3D
## The 3D dungeon, built from layout.json (TECHNICAL_DESIGN.md 2.6, 3.2): hall, four
## arms, eight combat rooms, four quiz and puzzle rooms, twelve bridges, roofs,
## lamps and Siddhashila. Colours, surfaces and lights are the approved video's
## (data/palette.json "look"; prototypes/dungeon_walkthrough/index.html, rich look).

var map: LayoutMap
var t: Tables
var lamp_nodes: Dictionary = {}     # karma -> {bowl, light, star, mat}
var board_labels: Dictionary = {}   # quiz room number -> its board's "Answers left" line
var karma_cubes: Dictionary = {}    # karma -> CubeActor
var roofs: Array[Node3D] = []
var roofs_by_region: Dictionary = {}   # region id -> Array of roofs (the video lifts them by place)
var door_signs: Array[Label3D] = []
var arm_signs: Array[Label3D] = []
var siddhashila: Node3D
var _clear_roofs: Dictionary = {}        # a roof's surface -> its see-through copy
var solids: Array = []                   # [place, radius, shown by]: things the cube goes round
var name_labels: Array[Label3D] = []      # room and arm names (left out behind the title page)
var room_labels := {}                      # "combat:KARMA" / "dot:N" -> that room's big name
var sign_room := {}                        # a fight room's door sign -> "combat:KARMA"
var _inside: Array[String] = []            # the rooms whose own names are hidden now
var signs_off := false                    # the title page: no door signs or names at all
## Things the walking camera keeps clear of, so none fills the picture: {pos: Vector2,
## clear: metres the camera's line keeps from it, room: metres the camera itself keeps}.
## The hall's lamps come from the layout; these are the rest (play test 2, 9 Dec).
var camera_props: Array[Dictionary] = []
var bridge_nodes: Dictionary = {}   # id -> Node3D (still bridges)
var time := 0.0
## Every lantern, for the light worked out beforehand (tools/art_gen/bake_light.py, from
## dev/dump_light.gd): [place, colour, strength, reach in metres].
var lantern_spots: Array = []
## Things that stand on a floor and darken it a little: [place, radius].
var floor_things: Array = []
var wall_pieces: Array = []       # [x, z, whether it faces x, dx, dz]


static func make(tables: Tables, layout_map: LayoutMap) -> Dungeon:
	var d := Dungeon.new()
	d.t = tables
	d.map = layout_map
	d.build()
	return d


func v3(p: Vector2, y: float = 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)


func build() -> void:
	var before := Paint.in_dungeon
	Paint.in_dungeon = true
	_build()
	Paint.in_dungeon = before


func _build() -> void:
	var L := map.L
	var wh := float(L["wall_height"])
	var rh := float(L["roof_height"])
	var stone := Shapes.surface(Look.colour("wall"), "stone", Vector2(2.5, 2.5), 0.82).with("moss", 1.0)
	var under := Shapes.surface(Look.colour("under"), "stone", Vector2(wh * 1.3, wh * 1.3), 0.95)
	var roof_mat := Shapes.surface(Look.colour("roof"), "plaster", Vector2(3.4, 3.4), 0.9)
	var L2: Dictionary = t.palette.get("look", {})
	var corr_mix: Array = L2.get("corridor_floor_mix", ["#2a2f55", 0.55])
	var comb_mix: Array = L2.get("combat_floor_mix", ["#2b1f4a", 0.3])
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
		var floor_col := tint.lerp(Color(String(corr_mix[0])), float(corr_mix[1]))
		if kind == "combat":
			floor_col = tint.lerp(Color(String(comb_mix[0])), float(comb_mix[1]))
		elif kind == "landing":
			floor_col = tint.lerp(Color.WHITE, Look.number("landing_white", 0.4))
		var floor_mat := Shapes.surface(floor_col, "slab", Vector2(4.2, 4.2), 0.55)
		add_child(Shapes.box(Vector3(w, 0.2, dz), floor_mat, Vector3(cx, -0.1, cz)))
		add_child(Shapes.box(Vector3(w, 6.0, dz), under, Vector3(cx, -3.2, cz)))
		if kind == "corridor" or kind == "combat":
			var roof := Shapes.box(Vector3(w + 0.4, 0.22, dz + 0.4), roof_mat, Vector3(cx, rh, cz))
			add_child(roof)
			_keep_roof(roof, int(r["id"]))
			_build_beams(roof, w, dz, wh)
	_build_hall(rh, wh, roof_mat)
	_build_walls(stone, wh, rh)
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
	_build_lanterns()
	_build_door_lanterns()
	add_child(Night.make())


## Wooden beams across a ceiling, as the approved video's passages have, resting on
## little stone brackets. They hang from the roof, so they come and go with it.
func _build_beams(roof: Node3D, w: float, dz: float, wh: float) -> void:
	var along_x := w > dz
	var run := maxf(w, dz)
	var across := minf(w, dz)
	var wood := Shapes.surface(Look.colour("beam", "#9a6236"), "wood", Vector2(1.9, 0.95), 0.75, Paint.Map.OBJECT)
	var n := maxi(1, int(round(run / 2.6)))
	var beams: Array = []
	var feet: Array = []
	for i in range(n):
		var at := -run * 0.5 + run * (i + 0.5) / n
		var turn := Basis(Vector3.UP, PI * 0.5) if along_x else Basis()
		var place := Vector3(at, 0, 0) if along_x else Vector3(0, 0, at)
		var y := wh - 0.05 - roof.position.y
		beams.append(Transform3D(turn, place + Vector3(0, y, 0)))
		for s: float in [-1.0, 1.0]:
			var side := Vector3(0, 0, s) if along_x else Vector3(s, 0, 0)
			feet.append(Transform3D(turn, place + side * (across * 0.5 - 0.24) + Vector3(0, y - 0.2, 0)))
	roof.add_child(Shapes.batch(Shapes.rounded_box(Vector3(across, 0.24, 0.24), 0.035, 2), wood, beams))
	var foot := Shapes.surface(Look.colour("wall_cap"), "carved", Vector2(1.2, 1.2), 0.8, Paint.Map.OBJECT)
	roof.add_child(Shapes.batch(Shapes.rounded_box(Vector3(0.2, 0.18, 0.3), 0.05, 2), foot, feet))


func _build_hall(rh: float, wh: float, roof_mat: Material) -> void:
	var hh := float(map.L["hall_half"])
	# The approved rings (red, cream, teal with gold leaves, cream, red, a pale middle), laid
	# as cut marble with gold strips (make_surfaces.py hall).
	var marble := Shapes.surface(Color.WHITE, "hall", Vector2(5, 5), 0.32, Paint.Map.QUARTER)
	add_child(Shapes.box(Vector3(hh * 2, 0.2, hh * 2), marble, Vector3(0, -0.1, 0)))
	var under := Shapes.surface(Look.colour("under"), "stone", Vector2(wh * 1.3, wh * 1.3), 0.95)
	add_child(Shapes.box(Vector3(hh * 2, 6.0, hh * 2), under, Vector3(0, -3.2, 0)))
	var roof := Shapes.box(Vector3(hh * 2 + 0.4, 0.22, hh * 2 + 0.4), roof_mat, Vector3(0, rh, 0))
	add_child(roof)
	_keep_roof(roof, map.region_at(Vector2.ZERO))
	# A carved round ceiling in steps, with the big lantern in its middle.
	var carved := Shapes.surface(Look.colour("roof").lightened(0.12), "carved", Vector2(2.4, 2.4), 0.8)
	var p := PackedVector2Array()
	for q: Array in [[4.42, 0.0], [4.42, -0.10], [4.34, -0.16], [4.10, -0.17], [4.02, -0.13], [3.95, -0.05]]:
		p.append(Vector2(float(q[0]), float(q[1])))
	roof.add_child(Shapes.mesh(Shapes.lathe(p, 56), carved, Vector3(0, -0.11, 0)))
	# The flower is carved in the picture's relief: rings of petals round an open middle.
	var flower := Shapes.surface(Look.colour("roof").lightened(0.22), "lotus", Vector2(4.3, 4.3), 0.75, Paint.Map.QUARTER)
	roof.add_child(Shapes.cylinder(3.96, 3.96, 0.04, flower, Vector3(0, -0.15, 0), 48))
	_lantern(Vector3(0, 3.58, 0), Color("#ffc988"), 0.30, 0.24, 3.6, 11.0, 0.30, 1.35, false)


## Walls wherever two different regions meet, except at doors (as the sample did).
func _build_walls(stone: Material, wh: float, rh: float) -> void:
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
				segs.append([wx, wz, dd.x != 0, dd.x, dd.y])
	wall_pieces = segs
	var body: Array = []
	var cap: Array = []
	var foot: Array = []
	var ledge: Array = []
	var here := {}
	for s: Array in segs:
		here[Vector2i(roundi(float(s[0]) * 4.0), roundi(float(s[1]) * 4.0))] = true
	var posts := {}
	for s: Array in segs:
		var at := Vector2(float(s[0]), float(s[1]))
		var turn := Basis(Vector3.UP, PI * 0.5) if bool(s[2]) else Basis()
		body.append(Transform3D(turn, Vector3(at.x, wh * 0.5, at.y)))
		cap.append(Transform3D(turn, Vector3(at.x, wh + 0.07, at.y)))
		foot.append(Transform3D(turn, Vector3(at.x, 0.06, at.y)))
		ledge.append(Transform3D(turn, Vector3(at.x, wh - 0.30, at.y)))
		# A post stands at each side of a doorway: where the wall stops by a door.
		var along := Vector2(0, 1) if bool(s[2]) else Vector2(1, 0)
		for e: float in [-1.0, 1.0]:
			var next := at + along * e * cell
			if not here.has(Vector2i(roundi(next.x * 4.0), roundi(next.y * 4.0))) and map.near_door(next):
				var corner := at + along * e * cell * 0.5
				posts[Vector2i(roundi(corner.x * 4.0), roundi(corner.y * 4.0))] = [corner, along]
	var wall_mesh := BoxMesh.new()
	wall_mesh.size = Vector3(cell + 0.3, wh, 0.34)
	add_child(Shapes.batch(wall_mesh, stone, body))
	var trim := Shapes.surface(Look.colour("wall_cap"), "carved", Vector2(1.7, 1.7), 0.75)
	var cap_mesh := BoxMesh.new()
	cap_mesh.size = Vector3(cell + 0.34, 0.14, 0.46)
	add_child(Shapes.batch(cap_mesh, trim, cap))
	# A foot course, a little proud of the wall and rounded at its top, and a thin ledge
	# under the ceiling: they give the wall a beginning and an end.
	var foot_mat := Shapes.surface(Look.colour("wall_cap").darkened(0.12), "carved", Vector2(1.7, 1.7), 0.8).with("moss", 0.75)
	add_child(Shapes.batch(Props.moulding(cell + 0.44, 0.50, 0.42, 0.06), foot_mat, foot))
	add_child(Shapes.batch(Props.moulding(cell + 0.42, 0.46, 0.12, 0.05), trim, ledge))
	_build_mushrooms(segs)
	_build_plants(segs)
	_build_doorways(posts, wh, rh, trim)


## Carved posts at each side of every doorway, and a stone lintel across it, high enough
## that the walking camera (3.3 m at most) passes under.
func _build_doorways(posts: Dictionary, wh: float, rh: float, trim: Material) -> void:
	var low := 3.5
	var block := Shapes.rounded_box(Vector3(0.52, wh - 0.04, 0.52), 0.05, 3)
	var base := Shapes.rounded_box(Vector3(0.66, 0.5, 0.66), 0.06, 3)
	var head := Shapes.rounded_box(Vector3(0.62, 0.16, 0.62), 0.05, 3)
	var shafts: Array = []
	var feet: Array = []
	var heads: Array = []
	var bars: Array = []
	for key: Vector2i in posts:
		var p: Vector2 = posts[key][0]
		shafts.append(Transform3D(Basis(), v3(p, wh * 0.5 - 0.02)))
		feet.append(Transform3D(Basis(), v3(p, 0.22)))
		for y: float in [0.52, low - 0.09]:
			heads.append(Transform3D(Basis(), v3(p, y)))
		floor_things.append([v3(p), 0.36])
		# Its partner across the opening: the nearest post straight along the wall.
		var along: Vector2 = posts[key][1]
		for other: Vector2i in posts:
			var q: Vector2 = posts[other][0]
			var gap := (q - p).dot(along)
			if gap > 0.6 and gap < 3.4 and absf((q - p).dot(Vector2(-along.y, along.x))) < 0.05 and map.near_door((p + q) * 0.5):
				var turn := Basis() if along.x > 0.5 else Basis(Vector3.UP, PI * 0.5)
				bars.append(Transform3D(turn.scaled_local(Vector3(gap, 1, 1)), v3((p + q) * 0.5, (low + rh) * 0.5)))
	var stone := Shapes.surface(Look.colour("wall_cap").lightened(0.1), "carved", Vector2(1.5, 1.5), 0.7)
	add_child(Shapes.batch(block, stone, shafts))
	add_child(Shapes.batch(base, stone, feet))
	add_child(Shapes.batch(head, stone, heads))
	var bar := BoxMesh.new()
	bar.size = Vector3(1, rh - low, 0.40)
	add_child(Shapes.batch(bar, trim, bars))


## Tufts of grass and small flowers along the foot of the walls, thicker in some places
## than others (the approved video has moss and flowers there).
func _build_plants(segs: Array) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 23
	var spread := FastNoiseLite.new()
	spread.seed = 5
	spread.frequency = 0.16
	var tufts: Array = []
	var flowers: Array = [[], [], []]
	for s: Array in segs:
		var at := Vector2(float(s[0]), float(s[1]))
		for k in range(3):
			var thick := spread.get_noise_2d(at.x + k * 0.2, at.y) + 0.12
			if r.randf() > thick * 1.7:
				continue
			var along := Vector2(0, 1) if bool(s[2]) else Vector2(1, 0)
			var p := at - Vector2(float(s[3]), float(s[4])) * (0.29 + r.randf() * r.randf() * 0.16) + along * r.randf_range(-0.25, 0.25)
			if not map.walkable(p) or map.near_door(p, 0.35):
				continue
			var size := r.randf_range(0.75, 1.35)
			tufts.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * size), v3(p)))
			if r.randf() < 0.42:
				var f := p + Vector2(r.randf_range(-0.07, 0.07), r.randf_range(-0.07, 0.07))
				(flowers[r.randi() % 3] as Array).append(Transform3D(Basis.from_euler(Vector3(r.randf_range(-0.4, 0.4), r.randf() * TAU, r.randf_range(-0.4, 0.4))).scaled(Vector3.ONE * r.randf_range(0.85, 1.3)), v3(f, 0.15 * size)))
	add_child(Shapes.batch(Props.tuft_mesh(), Shapes.mat(Look.colour("grass", "#5fae58"), 0.8), tufts))
	var cols := ["#ffb3d4", "#ffe58a", "#fdf6ff"]
	for k in range(3):
		add_child(Shapes.batch(Props.flower_mesh(), Shapes.glow_mat(Color(cols[k]), 0.10), flowers[k]))


## The quiz and puzzle room as the video shows it (walkthrough lines 375-397): a light
## round floor in the arm's colour with a gold rim, five stone pillars under a round
## roof, the "?" board on the far side with the four coloured answer pads, and the
## puzzle corner's three crates and gold lever disc. The board and the puzzle corner
## stand at the spots where the child presses Enter (world/layout_map.gd).
func _build_dot(d: Dictionary) -> void:
	var c: Vector2 = d["centre"]
	var r := float(d["r"])
	var arm := _arm(String(d["arm"]))
	var tint := Color(String(t.palette["arm_tints"].get(d["arm"], "#9c94d8")))
	var dot: Dictionary = map.L["dot"]
	var du := float(dot["u"])
	var dv := float(dot["v"])
	var wh := float(map.L["wall_height"])
	var top := tint.lerp(Color.WHITE, Look.number("dot_floor_white", 0.55))
	var paving := Shapes.surface(top, "paving", Vector2(3.7, 3.7), 0.5, Paint.Map.QUARTER)
	# 8 mm over the landings that reach under it, so the two floors never flicker.
	add_child(Shapes.cylinder(r, r, 0.2, paving, v3(c, -0.092), 64))
	# The tower the room stands on, in courses, going down into the clouds.
	var tower := Shapes.surface(Look.colour("under"), "stone", Vector2(1, 1), 0.95, Paint.Map.MESH)
	tower.uv1_scale = Vector3(5.0, 1.5, 1.0)
	add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(r, -0.02), Vector2(r + 0.10, -0.10), Vector2(r + 0.10, -0.34), Vector2(r - 0.08, -0.46), Vector2(r - 0.16, -1.6), Vector2(r - 0.45, -3.4), Vector2(r - 0.6, -6.2)]), 48), tower, v3(c)))
	var rim := Shapes.torus(r - 0.13, r + 0.13, Shapes.mat(Props.GOLD, 0.3, 0.7), v3(c, 0.03))
	rim.scale = Vector3(1, 0.5, 1)
	add_child(rim)
	# The roof of the round room, on five pillars that stand clear of the three bridges: a
	# low dome outside, a carved ring inside.
	var roof := Node3D.new()
	roof.position = v3(c, wh)
	var shell := Shapes.surface(Look.colour("roof").lightened(0.06), "carved", Vector2(2.6, 2.6), 0.85)
	roof.add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0.0, 1.15), Vector2(0.6, 1.12), Vector2(1.5, 0.98), Vector2(2.4, 0.72), Vector2(3.1, 0.42), Vector2(3.5, 0.22), Vector2(3.62, 0.20), Vector2(3.95, 0.20), Vector2(4.02, 0.15), Vector2(4.02, 0.02), Vector2(3.94, -0.04),
			Vector2(3.72, -0.04), Vector2(3.66, -0.10), Vector2(3.5, -0.16), Vector2(3.2, -0.16), Vector2(3.1, -0.10), Vector2(3.05, 0.02), Vector2(1.5, 0.06), Vector2(1.45, -0.02), Vector2(1.3, -0.08), Vector2(1.05, -0.08), Vector2(0.98, 0.0), Vector2(0.0, 0.05)]), 48), shell))
	var gold := Shapes.mat(Props.GOLD, 0.3, 0.7)
	roof.add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0.0, 0.62), Vector2(0.03, 0.55), Vector2(0.05, 0.46), Vector2(0.14, 0.38), Vector2(0.17, 0.30), Vector2(0.12, 0.22), Vector2(0.08, 0.19), Vector2(0.24, 0.12), Vector2(0.28, 0.05), Vector2(0.22, -0.02)]), 18), gold, Vector3(0, 1.12, 0)))
	add_child(roof)
	_keep_roof(roof, int(d["id"]))
	for deg in [0.0, 90.0, -90.0, 135.0, -135.0]:
		var th := deg_to_rad(deg)
		var at := map.P(arm, du + 3.34 * cos(th), dv + 3.34 * sin(th))
		var pl := Props.pillar(wh, 0.15)
		pl.position = v3(at)
		pl.rotation.y = -th
		add_child(pl)
		floor_things.append([v3(at), 0.34])
		_prop(at, "pillar")
	# High and with no tassel: it hung over the names of the fight rooms across the bridges.
	_lantern(v3(c, 3.60), Color("#ffe2b0"), 0.26, 0.24, 2.7, 8.5, 0.30, 1.35, false)
	# The quiz board: a wooden frame with a big "?", its face to the room.
	var board: Vector2 = d["board"]
	var to_c := (c - board).normalized()
	var bd := Node3D.new()
	bd.look_at_from_position(v3(board, 1.5), v3(board - to_c, 1.5), Vector3.UP)
	bd.add_child(Props.quiz_board(2.6, 1.7, 0.65))
	var q := Shapes.sign_label("?", 240, Color("#2c1503"))
	q.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	q.outline_size = 0
	q.position = Vector3(0, 0.16, 0.08)
	bd.add_child(q)
	# How many right answers still win a move (owner, 2026-12-22: "since it has board,
	# display answers remaining 2"); its words are set by show_left.
	var left := Shapes.sign_label("", 62, Color("#2c1503"))
	left.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	left.outline_size = 0
	left.position = Vector3(0, -0.50, 0.08)
	bd.add_child(left)
	board_labels[int(d["room"])] = left
	add_child(bd)
	_prop(board, "board")
	for s: float in [-1.0, 1.0]:
		floor_things.append([v3(board + Vector2(-to_c.y, to_c.x) * s * 0.94), 0.16])
	var cols := ["#ee5b7f", "#f7bd34", "#27b598", "#6f8cf5"]
	for k in range(4):
		var at := map.P(arm, du + (k - 1.5) * 0.95, dv + 1.8)
		# Four enamel discs in brass, in the answers' colours.
		var disc_of := Node3D.new()
		disc_of.position = v3(at, 0.003)
		disc_of.scale = Vector3(0.62, 0.62, 0.62)
		disc_of.add_child(PuzzleProps.collar())
		var lid := PuzzleProps.cap(PuzzleProps.enamel(Color(cols[k])))
		lid.position.y = 0.07
		disc_of.add_child(lid)
		add_child(disc_of)
		floor_things.append([v3(at), 0.44])
	# The puzzle corner: three crates and the gold lever disc.
	for uv: Vector2 in [Vector2(-1.9, -1.9), Vector2(-1.0, -2.5), Vector2(-0.2, -1.9)]:
		var at := map.P(arm, du + uv.x, dv + uv.y)
		var cr := Props.crate(0.86)
		cr.position = v3(at, 0.43)
		cr.rotation.y = (uv.x + uv.y * 0.7) * 0.35
		add_child(cr)
		floor_things.append([v3(at), 0.60])
		_prop(at, "crate")
	var disc := map.P(arm, du - 1.6, dv - 1.2)
	add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0, 0.16), Vector2(0.10, 0.155), Vector2(0.14, 0.10), Vector2(0.36, 0.09), Vector2(0.40, 0.115), Vector2(0.46, 0.11), Vector2(0.5, 0.07), Vector2(0.5, 0.0)]), 32), gold, v3(disc, 0.003)))
	floor_things.append([v3(disc), 0.52])


## A paper lantern with its beam and halo, noted for the light worked out beforehand.
## `hook`: how far it hangs under the ceiling.
func _lantern(at: Vector3, colour: Color, size: float, hook: float, strength: float, reach: float, ray := 0.30, foot := 1.35, tassel := true) -> Node3D:
	var g := Props.lantern(colour, size, maxf(0.05, hook), Look.number("lantern_glow", 1.6), tassel)
	g.position = at
	near_hide(g, "lantern_near")
	add_child(g)
	lantern_spots.append([at, colour, strength, reach])
	if ray > 0.0:
		var b := Props.beam(at.y - 0.15, size * 0.8, foot, colour.lerp(Color("#fff0d8"), 0.4), ray)
		b.position = at + Vector3(0, -size * 0.6, 0)
		add_child(b)
	_halo(at, colour, Look.number("lantern_halo", 0.0), size * 3.2)
	return g


## Hides a thing (and everything under it) while the camera is right by it, so a lamp,
## its star, an arm sign or a lantern never fills the picture when the camera passes
## close (play test 2, 9 Dec: near the hall corners a lamp or star filled a third of the
## picture). The halos have their own, longer reach.
static func near_hide(n: Node, key := "prop_near") -> void:
	if n is GeometryInstance3D and not n is Sprite3D:
		(n as GeometryInstance3D).visibility_range_begin = Look.number(key, 1.3)
	for ch in n.get_children():
		near_hide(ch, key)


## Notes a thing the walking camera keeps clear of; its sizes are in palette.json
## "look" "camera_props" by kind.
func _prop(at: Vector2, kind: String, shown_by: Node3D = null) -> void:
	var sizes: Dictionary = t.palette.get("look", {}).get("camera_props", {})
	var s: Array = sizes.get(kind, [0.6, 1.0])
	camera_props.append({"pos": at, "clear": float(s[0]), "room": float(s[1]), "node": shown_by})
	var wide: Dictionary = t.palette.get("look", {}).get("solid", {})
	if wide.has(kind):
		solids.append([at, float(wide[kind]), shown_by])


func _arm(id: String) -> Dictionary:
	for a: Dictionary in map.arms:
		if String(a["id"]) == id:
			return a
	return {}


func _build_combat(c: Dictionary) -> void:
	var carpet: Vector2 = c["carpet"]
	# A round red rug with a gold ring in the middle of the room (sample line 402).
	var mid: Vector2 = c["centre"]
	var rug := Props.rug(2.3)
	rug.position = v3(mid)
	add_child(rug)
	var k := String(c["karma"])
	var cube := CubeActor.make(Color(String(t.karma_by_name[k]["colour"])), k, CubeActor.world_size())
	var spot: Vector2 = c["karma_spot"]
	cube.position = v3(spot)
	cube.rotation.y = atan2(carpet.x - spot.x, carpet.y - spot.y)
	cube.set_face("open")
	add_child(cube)
	karma_cubes[k] = cube
	# The walking camera keeps off the karma cube too: after a lost fight, a child
	# walking on with a key held had the karma filling the picture (wide test, 9 Dec).
	_prop(spot, "karma", cube)
	_lantern(v3(mid, 3.5), Color("#ffd9a4"), 0.28, 0.45, 2.6, 8.5)


func _keep_roof(roof: Node3D, region_id: int) -> void:
	roofs.append(roof)
	if not roofs_by_region.has(region_id):
		roofs_by_region[region_id] = []
	(roofs_by_region[region_id] as Array).append(roof)


## The roofs of `list` drawn see-through at `alpha`, 1 whole and 0 gone. Each roof piece
## gets a see-through copy of its own surface for as long as it is not whole.
func fade_roofs(list: Array, alpha: float) -> void:
	for r: Node3D in list:
		r.visible = alpha > 0.004
		for g: Node in [r] + r.find_children("*", "GeometryInstance3D", true, false):
			var piece := g as GeometryInstance3D
			if piece == null:
				continue
			if not piece.has_meta("whole"):
				if not piece.material_override is Paint:
					continue
				piece.set_meta("whole", piece.material_override)
			var whole := piece.get_meta("whole") as Paint
			if alpha >= 0.996:
				piece.material_override = whole
				continue
			if not _clear_roofs.has(whole):
				var m := whole.duplicate() as Paint
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				_clear_roofs[whole] = m
			var clear := _clear_roofs[whole] as Paint
			clear.albedo_color = Color(whole.albedo_color, alpha)
			piece.material_override = clear


## While a rope bridge is crossed in the side view, its still copy is hidden (the
## swinging one takes its place) and so are the roofs at both its ends, so the cube is
## seen all the way (prototypes/dungeon_walkthrough/index.html line 1440).
func set_crossing(b: Dictionary, crossing: bool) -> void:
	var g: Node3D = bridge_nodes.get(String(b.get("id", "")))
	if g != null:
		g.visible = not crossing
	var a: Vector2 = b["a"]
	var e: Vector2 = b["b"]
	var u := (e - a).normalized()
	for id in [map.region_at(a - u * 0.6), map.region_at(e + u * 0.6)]:
		for r: Node3D in roofs_by_region.get(id, []):
			r.visible = not crossing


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
	# Post, bulb and headgear as in the video (sample lines 359-366): the bulb is a
	# dull mix of the karma's colour until that karma is defeated.
	var post_mat := Shapes.mat(Look.colour("lamp_post"), 0.4).with("rim", 0.4)
	lamp.add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0.0, 1.12), Vector2(0.20, 1.16), Vector2(0.23, 1.14), Vector2(0.20, 1.09), Vector2(0.10, 1.03), Vector2(0.075, 0.97), Vector2(0.11, 0.94), Vector2(0.115, 0.90), Vector2(0.075, 0.87), Vector2(0.068, 0.62), Vector2(0.082, 0.36), Vector2(0.13, 0.32), Vector2(0.14, 0.28), Vector2(0.12, 0.24), Vector2(0.16, 0.16), Vector2(0.25, 0.10), Vector2(0.27, 0.05), Vector2(0.26, 0.0)]), 20), post_mat))
	lamp.add_child(_hoop_at(0.112, 0.92))
	lamp.add_child(_hoop_at(0.135, 0.30))
	floor_things.append([v3(l["pos"]), 0.34])
	var bowl_mat := Shapes.mat(_lamp_dull(col), 0.3).with("rim", 0.5)
	var bowl := Shapes.ball(0.36, bowl_mat, Vector3(0, 1.42, 0))
	lamp.add_child(bowl)
	var hg := Headgear.make(k, col)
	hg.scale = Vector3.ONE * 0.62
	hg.position = Vector3(0, 1.72, 0)
	var face: Vector2 = l["facing"]
	hg.rotation.y = atan2(face.x, face.y)
	lamp.add_child(hg)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.42, 0)
	light.omni_range = Look.number("lamp_light_range", 2.6)
	light.light_energy = Look.number("lamp_light", 1.4)
	light.light_color = col.lightened(0.4)
	light.visible = false
	light.set_meta("lamp", true)
	lamp.add_child(light)
	var star := Shapes.mesh(Star.mesh(0.32, 0.15, 0.06), Shapes.glow_mat(Color("#ffc22e"), 0.42).with("rim", 0.6), Vector3(0, 2.75, 0))
	star.visible = false
	lamp.add_child(star)
	# The gold floor ring that goes with the kid-mode star (sample line 369).
	# A gold ring let into the floor, with a soft glow inside it.
	var ring := Shapes.torus(0.50, 0.57, Shapes.glow_mat(Color("#ffd23f"), 0.8), Vector3(0, 0.012, 0))
	ring.scale.y = 0.4
	for step in range(3):
		ring.add_child(Shapes.cylinder(0.50 - step * 0.09, 0.50 - step * 0.09, 0.004, Shapes.unshaded(Color(1.0, 0.82, 0.25, 0.13)), Vector3(0, -0.01 + step * 0.012, 0), 32))
	ring.visible = false
	star.add_child(ring)
	ring.position = Vector3(0, 0.045 - 2.75, 0)
	# A lit lamp has a soft halo in its own colour, so a freed Guna is seen from across
	# the hall (owner's list, 9 Dec, "i_lamp": a lit lamp barely stood out).
	var halo := _halo(Vector3(0, 1.42, 0), col.lightened(0.35), Look.number("lamp_halo", 0.0), Look.number("lamp_halo_size", 0.8), lamp)
	if halo != null:
		halo.visible = false
	near_hide(lamp)
	solids.append([Vector2(l["pos"]), float(t.palette.get("look", {}).get("solid", {}).get("lamp", 0.0)), null])
	lamp_nodes[k] = {"bowl": bowl, "mat": bowl_mat, "light": light, "star": star, "colour": col, "halo": halo}


## A thin gold hoop round a lamp's post.
func _hoop_at(radius: float, y: float) -> MeshInstance3D:
	return Shapes.torus(radius - 0.012, radius + 0.014, Shapes.mat(Props.GOLD, 0.3, 0.7), Vector3(0, y, 0))


## An unlit lamp's bowl: nearly the same dark stone for every karma, so a lit lamp
## always stands out. Before, an unlit lamp kept a dull mix of its colour, and a light
## colour (lilac) unlit looked brighter than a dark one (brown, black) lit (owner,
## 2026-12-22: "not clear which of the lamps are bright").
func _lamp_dull(col: Color) -> Color:
	var dull: Array = t.palette.get("look", {}).get("lamp_dull_mix", ["#23263a", 0.55])
	return col.lerp(Color(String(dull[0])), float(dull[1]))


## A lit lamp's bowl: its karma's colour mixed with a warm lamp light.
func _lamp_lit(col: Color) -> Color:
	var lit: Array = t.palette.get("look", {}).get("lamp_lit_mix", ["#ffffff", 0.0])
	var c := col.lerp(Color(String(lit[0])), float(lit[1]))
	# As bright for a black karma as for a yellow one: only the tint differs.
	return c * (1.0 / maxf(0.2, maxf(c.r, maxf(c.g, c.b)))) * Color(1, 1, 1, 1)


## Each quiz board's "Answers left: N" for the moves now held (owner, 2026-12-22).
func show_left(held: Array) -> void:
	for room in board_labels:
		(board_labels[room] as Label3D).text = t.say("quiz_left_claude", {"n": Rewards.quiz_left(t, int(room), held)})


## Lit lamps for defeated karmas; gold stars for the Kevalgyan four in kid mode
## while that can still happen (REQ-DUN-11, REQ-KEV-06).
func show_progress(defeated: Array, kid_mode: bool, keval_possible: bool) -> void:
	for k in lamp_nodes:
		var ln: Dictionary = lamp_nodes[k]
		var lit := defeated.has(k)
		var m: Paint = ln["mat"]
		m.albedo_color = _lamp_lit(ln["colour"]) if lit else _lamp_dull(ln["colour"])
		# A lit lamp glows in a warm light tinted with its karma's colour, so a dark
		# karma (navy, black, grey) lit is still bright (owner, 2026-12-22).
		m.emission = _lamp_lit(ln["colour"]).lightened(Look.number("lamp_glow_lift", 0.0)) if lit else Color.BLACK
		m.emission_energy_multiplier = Look.number("lamp_glow", 1.0)
		(ln["light"] as OmniLight3D).visible = lit
		if ln["halo"] != null:
			(ln["halo"] as Sprite3D).visible = lit
		var keval := bool(t.karma_by_name[k].get("kevalgyan", false))
		(ln["star"] as Node3D).visible = kid_mode and keval and keval_possible
		for ch in (ln["star"] as Node3D).get_children():
			(ch as Node3D).visible = true
	for k in karma_cubes:
		(karma_cubes[k] as Node3D).visible = not defeated.has(k)


func _build_siddhashila() -> void:
	var s: Dictionary = map.L["siddhashila"]
	siddhashila = Node3D.new()
	add_child(siddhashila)
	var gold := Shapes.glow_mat(Color("#e0922a"), 0.20)
	gold.roughness = 0.25
	gold.with("rim", 1.6)
	# Three round pearls of gold, a little flat, the same from every side.
	for x in s["dots_x"]:
		siddhashila.add_child(Shapes.ball(float(s["dot_radius"]), gold, Vector3(float(x), 0.5, float(s["dots_z"])), Vector3(1, 0.62, 1)))
	var cres := Node3D.new()
	cres.position = Vector3(0, 0.5, float(s["crescent_z"]))
	siddhashila.add_child(cres)
	var rad := float(s["crescent_radius"])
	# Half a ring, its curved side toward the swastika, open side away (REQ-DUN-10): one
	# smooth horn, thick in its middle and slender at its tips.
	var pts := PackedVector3Array()
	var thick := PackedFloat32Array()
	for k in range(41):
		var a := lerpf(-0.12, PI + 0.12, k / 40.0)
		pts.append(Vector3(cos(a) * rad, 0, sin(a) * rad))
		thick.append(maxf(0.004, 1.15 * pow(sin(PI * k / 40.0), 0.8)))
	cres.add_child(Shapes.mesh(Shapes.tube(pts, thick, 16), gold))
	# No soul waits in the crescent: the one dot at Siddhashila is the child's own
	# soul, which comes there at the ending (owner, 2026-12-18: "Why the siddhshila has
	# two dots. It should have only one dot."; EndingView).


func _build_labels() -> void:
	# A room's big name hides once the camera is near it (inside the room the place
	# name shows top left; up close the big name ran under the small map).
	for c in map.combat:
		var l := Shapes.sign_label(String(c["karma"]) + " Room", 40)
		l.position = v3(c["centre"], 3.1)
		l.visibility_range_begin = Look.number("room_name_near", 6.5)
		l.visibility_range_end = Look.number("room_name_far", 13.0)
		add_child(l)
		name_labels.append(l)
		room_labels["combat:" + String(c["karma"])] = l
	for d in map.dots:
		var l := Shapes.sign_label(String(t.room(int(d["room"]))["name"]), 40)
		l.position = v3(d["centre"], 3.2)
		l.visibility_range_begin = Look.number("room_name_near", 6.5)
		l.visibility_range_end = Look.number("room_name_far", 13.0)
		add_child(l)
		name_labels.append(l)
		room_labels["dot:%d" % int(d["room"])] = l
	# Each arm's name over its door, facing the hall.
	for arm in map.arms:
		var l := Shapes.sign_label(String(arm["name"]), 36)
		l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		var at := map.P(arm, float(map.L["hall_half"]) + 0.2, 0.0)
		var face := map.P(arm, -1.0, 0.0)
		l.position = v3(at, 2.98)
		l.rotation.y = atan2(face.x, face.y)
		Props.name_board(l, 0.38)
		near_hide(l)
		arm_signs.append(l)
		add_child(l)
		name_labels.append(l)
	# A sign over each bridge door says where it leads, and one over each fight room's
	# inner door (walkthrough lines 266-271). The inner one sits lower and smaller, so
	# it does not run into the room's own name above it.
	var L := map.L
	var dot: Dictionary = L["dot"]
	var bv: Array = L["bridge_v"]
	var cv: Array = L["combat_v"]
	for arm: Dictionary in map.arms:
		var room_name := String(t.room(int(arm["room"])).get("name", ""))
		# Bigger than before, so they can be read down a corridor (owner's list, 9 Dec,
		# "i_signs": the "Bridge to ..." signs were tiny).
		var door_px := int(Look.number("door_sign_size", 36))
		_side_door_sign(t.say("door_bridge_to_video", {"room": room_name}), map.P(arm, float(L["corridor_half"]), float(dot["v"])), door_px)
		var pair := t.karmas_of_arm(String(arm["id"]))
		for k in range(pair.size()):
			var words := t.say("door_room_video", {"karma": pair[k]})
			_door_sign(words, map.P(arm, float(L["combat_near"]), float(bv[k])), 3.08, door_px, map.P(arm, -1.0, 0.0))
			sign_room[door_signs.back()] = "combat:" + pair[k]
			_door_sign(words, map.P(arm, float(L["combat_far"]), float(cv[k])), 3.08, int(Look.number("inner_door_sign_size", 30)), map.P(arm, 1.0, 0.0))
			sign_room[door_signs.back()] = "combat:" + pair[k]


## `out`: the way out of the room, which the sign faces.
func _door_sign(words: String, at: Vector2, y: float = 2.75, size: int = 36, out := Vector2.ZERO) -> void:
	var l := Shapes.sign_label(words, size)
	# Long names wrap onto two lines, so a bigger sign still fits over the door and
	# does not run into the walls.
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.width = Look.number("door_sign_width", 2.6) / l.pixel_size
	l.position = v3(_into_corridor(at, Look.number("door_sign_in", 0.0)), y)
	if out != Vector2.ZERO:
		l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		l.position = v3(at + out * 0.44, y)
		l.rotation.y = atan2(out.x, out.y)
		Props.name_board(l, 0.24)
	add_child(l)
	door_signs.append(l)


## A sign over a side door (a corridor's door to a quiz room): flat on the wall over the
## door, in two halves turned toward the two ends of the corridor, each seen from its
## own side only. A sign standing out in the corridor read like the corridor's own name,
## and was seen from inside the quiz room too (final play, 9 Dec).
func _side_door_sign(words: String, at: Vector2, size: int) -> void:
	var into := _into_dir(at)
	if into == Vector2.ZERO:
		_door_sign(words, at, 2.75, size)
		return
	var along := Vector2(-into.y, into.x)
	var turn := Look.number("side_sign_turn", 0.7)
	for s: float in [1.0, -1.0]:
		var face := (into * cos(turn) + along * s * sin(turn)).normalized()
		var l := Shapes.sign_label(words, size)
		l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		l.double_sided = false
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.width = Look.number("side_sign_width", 1.8) / l.pixel_size
		var spot := at + into * Look.number("side_sign_in", 0.25) + along * s * Look.number("side_sign_apart", 0.45)
		l.position = v3(spot, 2.75)
		l.rotation.y = atan2(face.x, face.y)
		Props.name_board(l, 0.0)
		add_child(l)
		door_signs.append(l)


## The way from a point on a corridor's side wall into the corridor, or zero.
func _into_dir(at: Vector2) -> Vector2:
	for dir: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		if _into_corridor(at, 1.2) == at + dir * 1.2:
			return dir
	return Vector2.ZERO


## A point moved off a side wall into the corridor, so a sign over a side door is not
## half hidden in the wall when seen from down the corridor (owner's list, 9 Dec).
func _into_corridor(at: Vector2, by: float) -> Vector2:
	if by <= 0.0:
		return at
	for dir: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var q := at + dir * by
		for r: Dictionary in map.rects:
			var inside_x := q.x > float(r["x0"]) + 0.3 and q.x < float(r["x1"]) - 0.3
			var inside_z := q.y > float(r["z0"]) + 0.3 and q.y < float(r["z1"]) - 0.3
			if String(r["kind"]) == "corridor" and inside_x and inside_z:
				return q
	return at


## Little round mushrooms in sweet colours along the foot of the walls, two at every
## fourth wall piece (sample lines 223-232).
var _rnd_state := 7


func _rnd() -> float:
	_rnd_state = (_rnd_state * 16807) % 2147483647
	return _rnd_state / 2147483647.0


func _build_mushrooms(segs: Array) -> void:
	var L2: Dictionary = t.palette.get("look", {})
	var cols: Array = L2.get("mushroom_caps", ["#ff9ec4"])
	# The sample's own random numbers (its rnd(): x = x * 16807 mod 2147483647), from
	# where they stood when it placed its mushrooms, so every mushroom stands where
	# it stands in the video (owner, 2026-12-06: "Fix the differences").
	_rnd_state = int(L2.get("mushroom_random_start", 7))
	var spots: Array = []
	for i in range(segs.size()):
		if i % 4 != 1:
			continue
		var sg: Array = segs[i]
		var dx := float(sg[3])
		var dzz := float(sg[4])
		for k in range(2):
			var sc := 0.55 + _rnd() * 0.25 if k == 1 else 0.85 + _rnd() * 0.45
			var al := (_rnd() - 0.5) * 1.0 + k * 0.28
			var inn := 0.4 + _rnd() * 0.12 + k * 0.1
			var px := float(sg[0]) - dx * inn + (al if dzz != 0.0 else 0.0)
			var pz := float(sg[1]) - dzz * inn + (al if dx != 0.0 else 0.0)
			if not map.walkable(Vector2(px, pz)) or map.near_door(Vector2(px, pz), 0.6):
				continue
			# Each leans a little its own way, away from the wall and toward the light.
			var tip := Basis(Vector3(-dzz, 0, dx).normalized(), 0.05 + 0.13 * fposmod(px * 7.3 + pz * 3.1, 1.0)) if dx != 0.0 or dzz != 0.0 else Basis()
			var turn := tip * Basis(Vector3.UP, fposmod(px * 5.7 + pz * 9.1, 1.0) * TAU)
			spots.append([Transform3D(turn.scaled(Vector3(sc, sc * 1.08, sc)), Vector3(px, 0.0, pz)), String(cols[(int(i / 4.0) + k * 2) % cols.size()])])
			floor_things.append([Vector3(px, 0, pz), 0.15 * sc])
	add_child(Props.mushrooms(spots, Look.colour("mushroom_glow")))


## Round paper lanterns hanging under the roof, as in the video (sample lines
## 1836-1855): four in the hall, and along every passage and room. They glow; they
## give no extra light, so they cost almost nothing.
func _build_lanterns() -> void:
	var cols: Array = t.palette.get("look", {}).get("lanterns", ["#ffc98a"])
	var spots: Array[Vector3] = []
	# The hall's four lanterns hang near its corners, clear of the signs over the arm
	# doors (one used to hang right in front of "North Arm"; owner's list, 9 Dec).
	var hc := Look.number("hall_lantern_corner", 2.6)
	for p in [Vector2(-hc, -hc), Vector2(hc, -hc), Vector2(hc, hc), Vector2(-hc, hc)]:
		spots.append(Vector3(p.x, 3.3, p.y))
	for r in map.rects:
		var kind := String(r["kind"])
		if kind != "corridor":
			continue
		var x0 := float(r["x0"])
		var x1 := float(r["x1"])
		var z0 := float(r["z0"])
		var z1 := float(r["z1"])
		var w := x1 - x0
		var d := z1 - z0
		var n := maxi(1, int(round(maxf(w, d) / 7.5)))
		for i in range(n):
			var f := (i + 0.5) / n
			var side := (1.0 if i % 2 == 1 else -1.0) * minf(1.05, minf(w, d) / 2.0 - 0.45)
			var p := Vector2(x0 + w * f, (z0 + z1) / 2.0 + side) if w > d else Vector2((x0 + x1) / 2.0 + side, z0 + d * f)
			spots.append(Vector3(p.x, 3.3, p.y))
	var hung := float(map.L["wall_height"]) + 0.09
	for i in range(spots.size()):
		_lantern(spots[i], Color(String(cols[i % cols.size()])), 0.21, hung - spots[i].y - 0.19, 1.9, 7.5, 0.30, 0.62)


## A soft glow round a light, facing the camera and fading out to its edge, like the
## sample's halo pictures. Drawn the way the sign labels are (a flat, see-through,
## unlit picture that turns to the camera), so it needs no new drawing program (W-01).
func _halo(at: Vector3, colour: Color, alpha: float, radius: float, parent: Node = null) -> Sprite3D:
	if alpha <= 0.0:
		return null
	var h := Sprite3D.new()
	h.texture = _halo_texture()
	h.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	h.double_sided = false
	h.shaded = false
	h.pixel_size = radius * 2.0 / 64.0
	h.modulate = Color(colour, alpha)
	# Hidden when the camera passes right by it: up close a halo filled a corner of the
	# picture as a big pale blob (play test 2, 9 Dec).
	h.visibility_range_begin = Look.number("halo_near", 2.4)
	h.position = at
	(parent if parent != null else self).add_child(h)
	return h


static var _halo_tex: GradientTexture2D


static func _halo_texture() -> GradientTexture2D:
	if _halo_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.35, Color(1, 1, 1, 0.45))
		_halo_tex = GradientTexture2D.new()
		_halo_tex.gradient = g
		_halo_tex.width = 64
		_halo_tex.height = 64
		_halo_tex.fill = GradientTexture2D.FILL_RADIAL
		_halo_tex.fill_from = Vector2(0.5, 0.5)
		_halo_tex.fill_to = Vector2(1.0, 0.5)
	return _halo_tex


## Two warm lanterns outside the door at the walled end of each bridge, so that end
## is not dark (walkthrough lines 1767-1771).
func _build_door_lanterns() -> void:
	for b in map.bridges:
		var walled := String(b["to"]) == "combat"
		var d0: Vector2 = b["b"] if walled else b["a"]
		var d1: Vector2 = b["a"] if walled else b["b"]
		var out := (d1 - d0).normalized()
		var side := Vector2(-out.y, out.x)
		for sg: float in [-1.0, 1.0]:
			var at := d0 + out * 0.52 + side * sg * 1.42
			var spot := v3(at, 2.35)
			_lantern(spot, Color("#ffc070"), 0.17, 0.20, 1.5, 6.5, 0.0)
			# It hangs from a wooden arm that sticks out of the wall.
			var arm := Shapes.mesh(Shapes.rounded_box(Vector3(0.07, 0.07, 0.62), 0.02, 2), Shapes.mat(Props.DARK_WOOD, 0.7), v3(d0 + out * 0.36 + side * sg * 1.42, 2.72))
			arm.rotation.y = atan2(out.x, out.y)
			add_child(arm)


func set_roofs(alpha: float) -> void:
	for r in roofs:
		r.visible = alpha > 0.01


func _process(delta: float) -> void:
	time += delta
	# A door sign right in front of the camera is hidden (walkthrough line 268), and so
	# is one too far away to read: from the hall it sat behind the arm's own sign as a
	# small second line (owner's list, 9 Dec, "i_signs").
	var cam := get_viewport().get_camera_3d()
	if cam != null and not signs_off:
		var far := Look.number("door_sign_seen", 1000.0)
		for l in door_signs:
			l.visible = sign_shown(l, l.global_position.distance_to(cam.global_position), far)
		for k: String in room_labels:
			(room_labels[k] as Label3D).visible = not _inside.has(k)
		_one_sign_at_a_time(cam)
	for k in lamp_nodes:
		var star: Node3D = lamp_nodes[k]["star"]
		if star.visible:
			# It rocks to and fro: turning right round, it was a thin line half the time.
			star.rotation.y = 0.55 * sin(time * 1.6 + star.global_position.x)


## Of signs that would run into each other in the picture, only the nearest is shown:
## through a doorway the room's name, its door sign and the sign beyond had been drawn
## one over the other, and none could be read (seen in pictures, 2026-12-26).
func _one_sign_at_a_time(cam: Camera3D) -> void:
	var seen: Array = []
	var here := cam.global_position
	var ahead := -cam.global_transform.basis.z
	for l: Label3D in arm_signs + door_signs + name_labels:
		if arm_signs.has(l) and seen.any(func(e: Array) -> bool: return e[1] == l):
			continue
		var to := l.global_position - here
		if l.visible and to.dot(ahead) > 0.0 and to.length() > l.visibility_range_begin:
			if l.billboard == BaseMaterial3D.BILLBOARD_DISABLED and l.global_transform.basis.z.dot(to) > 0.0:
				continue     # its back is turned
			seen.append([to.length(), l, to.normalized()])
	seen.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for i in range(seen.size()):
		for k in range(i):
			if not (seen[k][1] as Label3D).visible:
				continue
			if (seen[i][2] as Vector3).angle_to(seen[k][2]) < 0.8 / float(seen[k][0]) + 0.8 / float(seen[i][0]):
				(seen[i][1] as Label3D).visible = false
				break


## Whether a door sign `d` metres from the camera is shown. A fight room's own door
## signs are not shown from inside that room: seen through the doorway, "Mohaniya
## Room" floated cut off in the middle of the picture (round 5, 9 Dec).
func sign_shown(l: Label3D, d: float, far: float) -> bool:
	if sign_room.has(l) and _inside.has(String(sign_room[l])):
		return false
	return d > 3.4 and d < far


## Hides the big name of the room the cube is in (`key` as in room_labels, "" for
## none): inside a room the place name shows top left, and the big one was cut by the
## small map or a wall (final play, 9 Dec).
func hide_room_name(key: String) -> void:
	hide_room_names([key])


func hide_room_names(keys: Array[String]) -> void:
	_inside = keys
	for k in room_labels:
		(room_labels[k] as Label3D).visible = not keys.has(k)
