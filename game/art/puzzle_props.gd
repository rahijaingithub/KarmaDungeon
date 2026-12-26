class_name PuzzleProps
## The pieces the four puzzles are played with: carved blocks, enamel buttons in brass
## collars, beds of sand, chevrons let into the floor, pennants. They keep the colours and
## places of the approved samples; before, they were plain flat shapes (2026-12-26).

const BRASS := Color("#f6c65c")
const VIOLET := Color("#7f68d2")


static func brass(rough: float = 0.34) -> Paint:
	var m := Shapes.surface(BRASS, "carved", Vector2(0.8, 0.8), rough, Paint.Map.OBJECT)
	m.emission = BRASS
	m.emission_energy_multiplier = 0.07
	return m.with("bumps", 0.45).with("metal", 0.3).with("rim", 0.9)


## The violet lacquered stone of posts, rails and collars.
static func violet() -> Paint:
	return Shapes.surface(VIOLET, "carved", Vector2(1.1, 1.1), 0.5, Paint.Map.OBJECT).with("bumps", 0.8).with("rim", 0.45)


## A stone block with a flower cut into each face, `w` wide and `h` high, on the floor.
static func block(w: float, h: float) -> MeshInstance3D:
	var m := Shapes.surface(Color("#c9b6ff"), "block", Vector2(w, w), 0.6, Paint.Map.OBJECT)
	m.with("shift", Vector2(0.5, 0.5)).with("rim", 0.45)
	# The cube is squashed, not cut, so its flower stays whole on the sides.
	return Shapes.mesh(Shapes.rounded_box(Vector3(w, w, w), 0.13), m, Vector3(0, h * 0.5, 0), Vector3(1, h / w, 1))


## A brass ring round a pale flower: where a puzzle starts or ends.
static func ring() -> Node3D:
	var g := Node3D.new()
	g.add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0.55, 0.045), Vector2(0.57, 0.085), Vector2(0.61, 0.105), Vector2(0.65, 0.10), Vector2(0.685, 0.07), Vector2(0.70, 0.03), Vector2(0.70, 0.0)]), 44), brass()))
	var face := Shapes.surface(Color("#fff0cf"), "lotus", Vector2(0.60, 0.60), 0.5, Paint.Map.QUARTER)
	g.add_child(Shapes.cylinder(0.56, 0.56, 0.02, face, Vector3(0, 0.045, 0), 40))
	return g


## The still part of a button: a stone foot and a brass collar.
static func collar() -> Node3D:
	var g := Node3D.new()
	g.add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0.58, 0.09), Vector2(0.65, 0.085), Vector2(0.69, 0.05), Vector2(0.70, 0.0)]), 44), violet()))
	g.add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0.525, 0.07), Vector2(0.54, 0.115), Vector2(0.57, 0.128), Vector2(0.60, 0.115), Vector2(0.615, 0.08)]), 44), brass()))
	return g


## Its coloured cap: a low dome of enamel with petals under the glaze. Its middle is at
## height 0, like the plain disc it replaces.
static func cap(m: Material, r: float = 0.52) -> MeshInstance3D:
	var p := PackedVector2Array()
	for i in range(11):
		var a := i / 10.0 * PI * 0.5
		p.append(Vector2(r * sin(a), 0.02 + 0.115 * pow(cos(a), 0.8)))
	p.append(Vector2(r, -0.08))
	return Shapes.mesh(Shapes.lathe(p, 44), m)


static func enamel(col: Color, r: float = 0.52) -> Paint:
	var m := Shapes.surface(col, "lotus", Vector2(r * 1.06, r * 1.06), 0.16, Paint.Map.QUARTER)
	m.emission = col
	m.emission_energy_multiplier = 0.12
	return m.with("bumps", 0.55).with("rim", 0.8)


## A chevron lying on the floor, its point toward +z: `w` across, `h` long.
static func chevron(w: float, h: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arm := h * 0.46
	for s: float in [-1.0, 1.0]:
		var tip := Vector3(0, 0, h * 0.5)
		var tail := Vector3(0, 0, h * 0.5 - arm)
		var end := Vector3(s * w * 0.5, 0, -h * 0.5 + arm)
		var back := Vector3(s * w * 0.5, 0, -h * 0.5)
		var four := [tip, end, tail, tail, end, back] if s < 0.0 else [tip, tail, end, tail, back, end]
		for v: Vector3 in four:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()


## A bed of wind-rippled sand over some of the floor's squares: it spills a little over
## their edges, unevenly, as poured sand does. `cells` are squares `cs` wide; `place`
## gives a square's middle.
static func sand_bed(cells: Array, cs: float, place: Callable, m: Material) -> MeshInstance3D:
	var has := {}
	var lo := Vector2(1e9, 1e9)
	var hi := -lo
	var solid: Array[Rect2] = []
	var first: Vector2i = cells[0]
	var last: Vector2i = cells[0]
	for c: Vector2i in cells:
		has[c] = true
	for c: Vector2i in cells:
		var at: Vector3 = place.call(c.x, c.y)
		lo = lo.min(Vector2(at.x, at.z) - Vector2.ONE * cs * 0.56)
		hi = hi.max(Vector2(at.x, at.z) + Vector2.ONE * cs * 0.56)
		first = first.min(c)
		last = last.max(c)
	for x in range(first.x - 1, last.x + 2):
		for z in range(first.y - 1, last.y + 2):
			if not has.has(Vector2i(x, z)):
				var o: Vector3 = place.call(x, z)
				solid.append(Rect2(o.x - cs * 0.5, o.z - cs * 0.5, cs, cs))
	var noise := FastNoiseLite.new()
	noise.seed = 77
	noise.frequency = 1.1
	var step := 0.09
	var nx := int(ceil((hi.x - lo.x) / step))
	var nz := int(ceil((hi.y - lo.y) / step))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inside := PackedFloat32Array()
	for j in range(nz + 1):
		for i in range(nx + 1):
			var p := lo + Vector2(i, j) * step
			var d := 1.0
			for r in solid:
				var out := Vector2(maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0), maxf(maxf(r.position.y - p.y, p.y - r.end.y), 0.0))
				var gap := out.length()
				if gap <= 0.0:
					gap = -minf(minf(p.x - r.position.x, r.end.x - p.x), minf(p.y - r.position.y, r.end.y - p.y))
				d = minf(d, gap)
			d += 0.05 + 0.10 * noise.get_noise_2dv(p)
			var y := -0.03 + 0.115 * smoothstep(0.0, 0.42, d) + 0.02 * noise.get_noise_2dv(p * 2.3 + Vector2(9, 4))
			inside.append(d)
			st.add_vertex(Vector3(p.x, y + 0.028, p.y))
	for j in range(nz):
		for i in range(nx):
			var a := j * (nx + 1) + i
			var b := a + nx + 1
			if maxf(maxf(inside[a], inside[a + 1]), maxf(inside[b], inside[b + 1])) < 0.0:
				continue
			for k: int in [a, a + 1, b, a + 1, b + 1, b]:
				st.add_index(k)
	st.generate_normals()
	return Shapes.mesh(st.commit(), m)


## A small three-cornered flag with a soft wave in it, flying toward -x from the pole.
static func pennant(m: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 8
	for side: float in [1.0, -1.0]:
		for i in range(n):
			var pts: Array[Vector3] = []
			for q: Vector2 in [Vector2(i, 1), Vector2(i, -1), Vector2(i + 1, 1), Vector2(i + 1, -1)]:
				var f := q.x / n
				pts.append(Vector3(-f * 0.62, q.y * 0.19 * (1.0 - f) - 0.05 * f, 0.055 * sin(f * 6.5) * f))
			var turn := [0, 1, 2, 2, 1, 3] if side > 0.0 else [0, 2, 1, 2, 3, 1]
			for k: int in turn:
				st.set_normal(Vector3(0.35 * cos((i + 0.5) / n * 6.5), 0, 1).normalized() * side)
				st.add_vertex(pts[k])
	return Shapes.mesh(st.commit(), m)


## A pole with a brass ball on top.
static func pole(h: float) -> Node3D:
	var g := Node3D.new()
	var wood := Shapes.surface(Color("#8a5426"), "wood", Vector2(1.0, 0.5), 0.7, Paint.Map.OBJECT)
	g.add_child(Shapes.cylinder(0.032, 0.040, h, wood, Vector3(0, h * 0.5, 0), 12))
	g.add_child(Shapes.ball(0.062, brass(), Vector3(0, h + 0.03, 0)))
	return g
