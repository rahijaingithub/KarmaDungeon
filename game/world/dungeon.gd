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
	var stone := Shapes.surface(Look.colour("wall"), "stone", Vector2(0.8, wh), 0.9)
	var under := Shapes.mat(Look.colour("under"), 1.0)
	var roof_mat := Shapes.surface(Look.colour("roof"), "plaster", Vector2(3.5, 3.5), 0.9)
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
		var floor_mat := Shapes.surface(floor_col, "slab", Vector2(3, 3), 0.7)
		if kind == "corridor":
			# The video's passages glow warm in their arm's colour under the lanterns' light
			# beams (walkthrough lines 1838-1846); a soft glow of the floor stands in for them.
			floor_mat.emission = tint * Look.number("corridor_floor_glow", 0.0)
		var f := Shapes.box(Vector3(w, 0.2, dz), floor_mat, Vector3(cx, -0.1, cz))
		add_child(f)
		add_child(Shapes.box(Vector3(w, 6.0, dz), under, Vector3(cx, -3.2, cz)))
		if kind == "corridor" or kind == "combat":
			var roof := Shapes.box(Vector3(w + 0.4, 0.22, dz + 0.4), roof_mat, Vector3(cx, rh, cz))
			add_child(roof)
			_keep_roof(roof, int(r["id"]))
	_build_hall(rh, roof_mat)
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
	_build_lanterns()
	_build_door_lanterns()
	# The deep ground far below the bridges.
	add_child(Shapes.box(Vector3(400, 0.2, 400), Shapes.mat(Look.colour("ground"), 1.0), Vector3(0, -7.0, 0)))
	_build_sky()


func _build_hall(rh: float, roof_mat: Material) -> void:
	var hh := float(map.L["hall_half"])
	add_child(Shapes.box(Vector3(hh * 2, 0.2, hh * 2), Shapes.mat(Color("#f1e3c4"), 0.6), Vector3(0, -0.1, 0)))
	add_child(Shapes.box(Vector3(hh * 2, 6.0, hh * 2), Shapes.mat(Look.colour("under"), 1.0), Vector3(0, -3.2, 0)))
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
	var roof := Shapes.box(Vector3(hh * 2 + 0.4, 0.22, hh * 2 + 0.4), roof_mat, Vector3(0, rh, 0))
	add_child(roof)
	_keep_roof(roof, map.region_at(Vector2.ZERO))
	var light := Look.omni("hall_light")
	light.position = Vector3(0, 3.1, 0)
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
				segs.append([wx, wz, dd.x != 0, dd.x, dd.y])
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
	caps.material_override = Shapes.mat(Look.colour("wall_cap"), 0.7)
	add_child(caps)
	_build_mushrooms(segs)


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
	var top := tint.lerp(Color.WHITE, Look.number("dot_floor_white", 0.55))
	add_child(Shapes.cylinder(r, r, 0.2, Shapes.textured(top, 5, 0.3, 0.3, 0.85), v3(c, -0.1), 48))
	add_child(Shapes.cylinder(r, r * 0.9, 6.0, Shapes.mat(Look.colour("under"), 1.0), v3(c, -3.2), 32))
	var rim := Shapes.torus(r - 0.14, r + 0.14, Shapes.mat(Color("#e9c46a"), 0.5, 0.4), v3(c, 0.03))
	rim.scale = Vector3(1, 0.5, 1)
	add_child(rim)
	# The roof of the round room, on five pillars that stand clear of the three bridges.
	var roof := Shapes.cylinder(r + 0.3, r + 0.3, 0.2, Shapes.surface(Look.colour("roof"), "plaster", Vector2(3.5, 3.5), 0.9), v3(c, 3.66), 40)
	add_child(roof)
	_keep_roof(roof, int(d["id"]))
	var pillar := Shapes.surface(Color("#b4acec"), "stone", Vector2(0.7, 3.55), 0.7)
	for deg in [0.0, 90.0, -90.0, 135.0, -135.0]:
		var th := deg_to_rad(deg)
		var at := map.P(arm, du + 3.42 * cos(th), dv + 3.42 * sin(th))
		add_child(Shapes.cylinder(0.16, 0.2, 3.55, pillar, v3(at, 1.78), 12))
		_prop(at, "pillar")
	var light := Look.omni("room_light")
	light.position = v3(c, 3.1)
	add_child(light)
	# The quiz board: a wooden frame with a big "?", its face to the room.
	var board: Vector2 = d["board"]
	var to_c := (c - board).normalized()
	var bd := Node3D.new()
	bd.look_at_from_position(v3(board, 1.5), v3(board - to_c, 1.5), Vector3.UP)
	bd.add_child(Shapes.box(Vector3(2.6, 1.7, 0.16), Shapes.mat(Color("#6b3d16"), 1.0)))
	bd.add_child(Shapes.box(Vector3(2.4, 1.5, 0.02), Shapes.mat(Color("#b8955a"), 1.0), Vector3(0, 0, 0.09)))
	var q := Shapes.sign_label("?", 240, Color("#3a2408"))
	q.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	q.outline_size = 0
	q.position = Vector3(0, 0.16, 0.11)
	bd.add_child(q)
	# How many right answers still win a move (owner, 2026-12-22: "since it has board,
	# display answers remaining 2"); its words are set by show_left.
	var left := Shapes.sign_label("", 64, Color("#3a2408"))
	left.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	left.outline_size = 0
	left.position = Vector3(0, -0.56, 0.11)
	bd.add_child(left)
	board_labels[int(d["room"])] = left
	add_child(bd)
	_prop(board, "board")
	var cols := ["#ff6b8b", "#ffd23f", "#3ecfb2", "#8fa8ff"]
	for k in range(4):
		add_child(Shapes.cylinder(0.42, 0.42, 0.1, Shapes.mat(Color(cols[k]), 0.85), v3(map.P(arm, du + (k - 1.5) * 0.95, dv + 1.8), 0.06), 20))
	# The puzzle corner: three crates and the gold lever disc.
	var crate := Shapes.mat(Color("#e8892f"), 0.85)
	for uv: Vector2 in [Vector2(-1.9, -1.9), Vector2(-1.0, -2.5), Vector2(-0.2, -1.9)]:
		add_child(Shapes.mesh(Shapes.rounded_box(Vector3(0.9, 0.9, 0.9), 0.1), crate, v3(map.P(arm, du + uv.x, dv + uv.y), 0.46)))
		_prop(map.P(arm, du + uv.x, dv + uv.y), "crate")
	add_child(Shapes.cylinder(0.5, 0.5, 0.12, Shapes.mat(Color("#e9c46a"), 0.4, 0.5), v3(map.P(arm, du - 1.6, dv - 1.2), 0.07), 20))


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


func _arm(id: String) -> Dictionary:
	for a: Dictionary in map.arms:
		if String(a["id"]) == id:
			return a
	return {}


func _build_combat(c: Dictionary) -> void:
	var carpet: Vector2 = c["carpet"]
	# A round red rug with a gold ring in the middle of the room (sample line 402).
	var mid: Vector2 = c["centre"]
	add_child(Shapes.cylinder(2.3, 2.3, 0.02, Shapes.mat(Look.colour("rug"), 0.9), v3(mid, 0.012), 40))
	add_child(Shapes.cylinder(2.02, 2.02, 0.02, Shapes.mat(Look.colour("rug_ring"), 0.6), v3(mid, 0.016), 40))
	add_child(Shapes.cylinder(1.85, 1.85, 0.02, Shapes.mat(Look.colour("rug"), 0.9), v3(mid, 0.02), 40))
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
	var light := Look.omni("room_light")
	light.position = v3(c["centre"], 3.1)
	add_child(light)


func _keep_roof(roof: Node3D, region_id: int) -> void:
	roofs.append(roof)
	if not roofs_by_region.has(region_id):
		roofs_by_region[region_id] = []
	(roofs_by_region[region_id] as Array).append(roof)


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
	lamp.add_child(Shapes.cylinder(0.1, 0.16, 1.2, Shapes.mat(Look.colour("lamp_post"), 0.6), Vector3(0, 0.6, 0), 12))
	var bowl_mat := Shapes.mat(_lamp_dull(col), 0.4)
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
	var star := Shapes.mesh(Star.mesh(0.32, 0.14, 0.06), Shapes.glow_mat(Color("#ffd23f"), 1.2), Vector3(0, 2.75, 0))
	star.visible = false
	lamp.add_child(star)
	# The gold floor ring that goes with the kid-mode star (sample line 369).
	var ring := Shapes.cylinder(0.58, 0.58, 0.01, Shapes.glow_mat(Color("#ffd23f"), 0.4), Vector3(0, 0.045, 0), 28)
	ring.visible = false
	star.add_child(ring)
	ring.position = Vector3(0, 0.045 - 2.75, 0)
	# A lit lamp has a soft halo in its own colour, so a freed Guna is seen from across
	# the hall (owner's list, 9 Dec, "i_lamp": a lit lamp barely stood out).
	var halo := _halo(Vector3(0, 1.42, 0), col.lightened(0.35), Look.number("lamp_halo", 0.0), Look.number("lamp_halo_size", 0.8), lamp)
	if halo != null:
		halo.visible = false
	near_hide(lamp)
	lamp_nodes[k] = {"bowl": bowl, "mat": bowl_mat, "light": light, "star": star, "colour": col, "halo": halo}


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
	return col.lerp(Color(String(lit[0])), float(lit[1]))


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
		var m: StandardMaterial3D = ln["mat"]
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
		add_child(l)
		name_labels.append(l)
		room_labels["combat:" + String(c["karma"])] = l
	for d in map.dots:
		var l := Shapes.sign_label(String(t.room(int(d["room"]))["name"]), 40)
		l.position = v3(d["centre"], 3.2)
		l.visibility_range_begin = Look.number("room_name_near", 6.5)
		add_child(l)
		name_labels.append(l)
		room_labels["dot:%d" % int(d["room"])] = l
	# Each arm's name over its door, facing the hall.
	for arm in map.arms:
		var l := Shapes.sign_label(String(arm["name"]), 36)
		l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		var at := map.P(arm, float(map.L["hall_half"]) + 0.2, 0.0)
		var face := map.P(arm, -1.0, 0.0)
		l.position = v3(at, 3.05)
		l.rotation.y = atan2(face.x, face.y)
		near_hide(l)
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
			_door_sign(words, map.P(arm, float(L["combat_near"]), float(bv[k])), 2.75, door_px)
			sign_room[door_signs.back()] = "combat:" + pair[k]
			_door_sign(words, map.P(arm, float(L["combat_far"]), float(cv[k])), 2.25, int(Look.number("inner_door_sign_size", 30)))
			sign_room[door_signs.back()] = "combat:" + pair[k]


func _door_sign(words: String, at: Vector2, y: float = 2.75, size: int = 36) -> void:
	var l := Shapes.sign_label(words, size)
	# Long names wrap onto two lines, so a bigger sign still fits over the door and
	# does not run into the walls.
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.width = Look.number("door_sign_width", 2.6) / l.pixel_size
	l.position = v3(_into_corridor(at, Look.number("door_sign_in", 0.0)), y)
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
	var stems: Array = []
	var by_colour := {}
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
			stems.append(Transform3D(Basis().scaled(Vector3.ONE * sc), Vector3(px, 0.1 * sc, pz)))
			var key := String(cols[(int(i / 4.0) + k * 2) % cols.size()])
			if not by_colour.has(key):
				by_colour[key] = []
			(by_colour[key] as Array).append(Transform3D(Basis().scaled(Vector3(sc, sc, sc)), Vector3(px, 0.19 * sc, pz)))
	var stem_m := CylinderMesh.new()
	stem_m.top_radius = 0.05
	stem_m.bottom_radius = 0.07
	stem_m.height = 0.2
	stem_m.radial_segments = 8
	add_child(Shapes.batch(stem_m, Shapes.mat(Color("#fff3df"), 0.8), stems))
	var cap_m := SphereMesh.new()
	cap_m.radius = 0.17
	cap_m.height = 0.17
	cap_m.is_hemisphere = true
	cap_m.radial_segments = 14
	cap_m.rings = 4
	# One batch per cap colour: a colour per copy needs its own drawing program (W-01).
	for key in by_colour:
		var m := Shapes.mat(Color(String(key)), 0.45)
		m.emission = Look.colour("mushroom_glow")
		add_child(Shapes.batch(cap_m, m, by_colour[key]))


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
		spots.append(Vector3(p.x, 3.22, p.y))
	for r in map.rects:
		var kind := String(r["kind"])
		if kind != "corridor" and kind != "combat":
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
			spots.append(Vector3(p.x, 3.22, p.y))
	var by_colour := {}
	var strings: Array = []
	for i in range(spots.size()):
		var key := String(cols[i % cols.size()])
		if not by_colour.has(key):
			by_colour[key] = []
		(by_colour[key] as Array).append(Transform3D(Basis().scaled(Vector3(1, 0.86, 1)), spots[i]))
		strings.append(Transform3D(Basis(), spots[i] + Vector3(0, 0.26, 0)))
	var ball := SphereMesh.new()
	ball.radius = 0.19
	ball.height = 0.38
	ball.radial_segments = 14
	ball.rings = 8
	# One lantern ball each (same mesh and surface, so no new drawing program), so each
	# can hide while the camera passes right by it: up close a lantern was a big pale
	# blob (play test 2, 9 Dec).
	for key in by_colour:
		var lm := _lantern_mat(Color(String(key)), Look.number("lantern_glow", 0.45))
		for tf: Transform3D in by_colour[key]:
			var mi := MeshInstance3D.new()
			mi.mesh = ball
			mi.material_override = lm
			mi.transform = tf
			near_hide(mi, "lantern_near")
			add_child(mi)
	# A soft halo round each lantern in its own colour (walkthrough line 1840).
	for i in range(spots.size()):
		_halo(spots[i], Color(String(cols[i % cols.size()])), Look.number("lantern_halo", 0.0), 0.6)
	var cord := CylinderMesh.new()
	cord.top_radius = 0.012
	cord.bottom_radius = 0.012
	cord.height = 0.3
	cord.radial_segments = 5
	add_child(Shapes.batch(cord, Shapes.mat(Color("#8a5a2c"), 0.8), strings))


## A paper lantern that glows in its own colour: a darker paper with the glow on top,
## so the light does not wash out to white.
func _lantern_mat(colour: Color, energy: float) -> StandardMaterial3D:
	var m := Shapes.glow_mat(colour, energy)
	m.albedo_color = colour * Look.number("lantern_paper", 1.0)
	return m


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
	var spots: Array = []
	for b in map.bridges:
		var walled := String(b["to"]) == "combat"
		var d0: Vector2 = b["b"] if walled else b["a"]
		var d1: Vector2 = b["a"] if walled else b["b"]
		var out := (d1 - d0).normalized()
		var side := Vector2(-out.y, out.x)
		for sg in [-1.0, 1.0]:
			spots.append(Transform3D(Basis(), v3(d0 + out * 0.32 + side * sg * 1.45, 2.35)))
	var ball := SphereMesh.new()
	ball.radius = 0.17
	ball.height = 0.34
	ball.radial_segments = 14
	ball.rings = 8
	var m := _lantern_mat(Color("#ffc070"), Look.number("door_lantern_glow", 1.1))
	add_child(Shapes.batch(ball, m, spots))
	for tf: Transform3D in spots:
		_halo(tf.origin, Color("#ffc98a"), Look.number("door_lantern_halo", 0.0), 1.0)


## The open gap under the bridges is not left black (walkthrough lines 1758-1766): a
## soft blue mist far below, faint far lights like small stars, and a dim blue glow
## at the horizon.
func _build_sky() -> void:
	var mist := Look.colour("mist", "#5a4ad8")
	mist.a = Look.number("mist_alpha", 0.3)
	add_child(Shapes.mesh(mist_plane(Vector2(320, 320)), mist_mat(mist, Vector2(320, 320)), Vector3(0, -4.66, 0)))
	# The horizon: an open ring far away, seen from inside, brightest just above the
	# mist and fading out upward (the sample's gradient in four steps).
	var sky := Look.colour("horizon", "#2c2466")
	for band: Array in [[-15.0, -5.0, 0.6], [-5.0, 5.0, 1.0], [5.0, 16.0, 0.6], [16.0, 55.0, 0.2]]:
		var ring := CylinderMesh.new()
		ring.top_radius = 170.0
		ring.bottom_radius = 170.0
		ring.height = float(band[1]) - float(band[0])
		ring.radial_segments = 48
		ring.rings = 1
		ring.cap_top = false
		ring.cap_bottom = false
		ring.flip_faces = true
		var col := sky
		col.a = float(band[2]) * Look.number("horizon_alpha", 1.0)
		add_child(Shapes.mesh(ring, Shapes.unshaded(col), Vector3(0, (float(band[0]) + float(band[1])) * 0.5, 0)))
	# Far lights below the dungeon, away from its floors, in four soft colours.
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var cols := ["#ffd9a0", "#b4d8ff", "#ffb0cf", "#a8f0cf"]
	var by_colour: Array = [[], [], [], []]
	var n := 0
	var tries := 0
	while n < 240 and tries < 5000:
		tries += 1
		var x := (rng.randf() - 0.5) * 150.0
		var z := (rng.randf() - 0.5) * 150.0
		if _near_floor(x, z):
			continue
		(by_colour[n % 4] as Array).append(Transform3D(Basis(), Vector3(x, -4.0 + rng.randf() * 3.2, z)))
		n += 1
	var dot_m := SphereMesh.new()
	dot_m.radius = Look.number("far_light_size", 0.09)
	dot_m.height = dot_m.radius * 2.0
	dot_m.radial_segments = 6
	dot_m.rings = 3
	for k in range(4):
		add_child(Shapes.batch(dot_m, Shapes.glow_mat(Color(cols[k]), Look.number("far_light_glow", 1.5)), by_colour[k]))


## A flat sheet for the mist, and its see-through, unlit look with soft patches in it
## (the sample's mist picture: soft round clouds, line 1759). The patches are in the
## picture, so the look is the same drawing program as any see-through unlit sheet.
static func mist_plane(size: Vector2) -> PlaneMesh:
	var m := PlaneMesh.new()
	m.size = size
	return m


static func mist_mat(colour: Color, size: Vector2) -> StandardMaterial3D:
	var m := Shapes.unshaded(colour)
	m.albedo_texture = Shapes.noise_texture(21, 0.025, Color(1, 1, 1, 0.2), Color(1, 1, 1, 1.0))
	m.uv1_scale = Vector3(size.x / 18.0, size.y / 18.0, 1.0)
	return m


func _near_floor(x: float, z: float) -> bool:
	if absf(x) > map.half - 3.0 or absf(z) > map.half - 3.0:
		return false
	for dx in [-1.5, 0.0, 1.5]:
		for dz in [-1.5, 0.0, 1.5]:
			if map.walkable(Vector2(x + dx, z + dz)):
				return true
	return false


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
	for k in lamp_nodes:
		var star: Node3D = lamp_nodes[k]["star"]
		if star.visible:
			star.rotation.y = time * 1.5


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
