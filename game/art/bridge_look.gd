class_name BridgeLook
extends Node3D
## A rope bridge drawn in code: planks and ropes along the local x axis, sagging in
## the middle (prototypes/dungeon_walkthrough/index.html lines 129-158). The whole
## deck leans about its length by the lean angle (TECHNICAL_DESIGN.md 3.2).

const SAG := 0.55
const SIDES: Array[float] = [-0.76, 0.76]
const ROPE := Color("#dcbb82")
var length := 8.0
var planks: Array[Node3D] = []
var ropes: MultiMeshInstance3D
var lean := 0.0


static func make(len_value: float) -> BridgeLook:
	var b := BridgeLook.new()
	b.length = len_value
	b.build()
	return b


static func _count(len_value: float) -> int:
	return maxi(6, int(round(len_value * 2.6)))


## Each plank is its own: a little longer, shorter, turned or lifted, always the same way.
static func _own(i: int, k: float) -> float:
	return fposmod(sin(float(i) * 12.99 + k * 78.2) * 43758.5, 1.0) - 0.5


static func _plank_mesh(len_value: float) -> ArrayMesh:
	return Shapes.rounded_box(Vector3(len_value / _count(len_value) * 0.86, 0.085, 1.62), 0.025, 2)


static func _plank_mat(shade: float) -> Paint:
	var m := Shapes.surface(Color("#cf9350").lightened(maxf(0.0, shade)).darkened(maxf(0.0, -shade)), "wood", Vector2(1.5, 0.75), 0.75, Paint.Map.OBJECT)
	return m


static func _plank_place(i: int) -> Transform3D:
	var b := Basis(Vector3.UP, _own(i, 1.0) * 0.07) * Basis(Vector3.RIGHT, _own(i, 2.0) * 0.03) * Basis(Vector3.BACK, _own(i, 3.0) * 0.07)
	return Transform3D(b, Vector3(0, _own(i, 4.0) * 0.018, _own(i, 5.0) * 0.07))


## The rope as many short round pieces between points, drawn in one batch.
static func _piece(a: Vector3, b: Vector3, thick: float) -> Transform3D:
	var d := b - a
	var up := d.normalized()
	var side := up.cross(Vector3.BACK if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	return Transform3D(Basis(side * thick, d, side.cross(up) * thick), (a + b) * 0.5)


static func _rope_mesh() -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = 1.0
	m.bottom_radius = 1.0
	m.height = 1.06
	m.radial_segments = 7
	m.rings = 1
	return m


## Every rope piece of a bridge whose deck points are given: the hand rope (which hangs a
## little between the posts), the knee rope, the side rope under the planks and the
## upright cords.
static func _rope_pieces(len_value: float, at: Callable) -> Array:
	var out: Array = []
	var n := _count(len_value)
	for z in SIDES:
		for row: Array in [[0.95, 0.026, 0.05], [0.5, 0.017, 0.03], [-0.03, 0.026, 0.0]]:
			var y := float(row[0])
			var prev := Vector3(0, y + 0.06, z)
			for i in range(n + 1):
				var q: Vector3 = at.call(i, y, z) if i < n else Vector3(len_value, y + 0.06, z)
				var mid := (prev + q) * 0.5 - Vector3(0, float(row[2]) * (0.5 if i % 2 == 0 else 0.2), 0)
				out.append(_piece(prev, mid, float(row[1])))
				out.append(_piece(mid, q, float(row[1])))
				prev = q
		for i in range(n):
			out.append(_piece(at.call(i, -0.04, z), at.call(i, 0.97, z), 0.016))
	return out


## The two thick posts at each end, with rope wound round them and a round cap.
static func _end_posts(g: Node3D, len_value: float) -> void:
	var wood := Shapes.surface(Color("#9c6436"), "wood", Vector2(0.9, 0.45), 0.75, Paint.Map.MESH)
	wood.uv1_scale = Vector3(1.0, 0.4, 1.0)
	var rope := Shapes.mat(ROPE, 0.9)
	var p := PackedVector2Array([Vector2(0.0, 1.20), Vector2(0.07, 1.19), Vector2(0.11, 1.14), Vector2(0.105, 1.09), Vector2(0.085, 1.07), Vector2(0.09, 0.6), Vector2(0.105, 0.0), Vector2(0.11, -0.6)])
	for e: float in [-0.04, len_value + 0.04]:
		for z in SIDES:
			g.add_child(Shapes.mesh(Shapes.lathe(p, 14), wood, Vector3(e, 0, z)))
			for k in range(3):
				var ring := Shapes.torus(0.080, 0.122, rope, Vector3(e, 0.94 + k * 0.038, z))
				ring.rotation = Vector3(0.08, k * 1.1, 0.05)
				g.add_child(ring)


## A bridge that does not move, drawn in a few batches (the walking view).
static func make_still(len_value: float) -> Node3D:
	var g := Node3D.new()
	var n := _count(len_value)
	var by_shade: Array = [[], [], []]
	for i in range(n):
		var s := (i + 0.5) / n
		var tilt := Basis(Vector3.BACK, -atan(SAG * PI * cos(PI * s) / len_value))
		var own := _plank_place(i)
		(by_shade[int((_own(i, 6.0) + 0.5) * 2.99)] as Array).append(Transform3D(tilt * own.basis, Vector3(len_value * s, -SAG * sin(PI * s), 0) + own.origin))
	for k in range(3):
		g.add_child(Shapes.batch(_plank_mesh(len_value), _plank_mat([-0.14, 0.0, 0.10][k]), by_shade[k]))
	var at := func(i: int, y: float, z: float) -> Vector3:
		var s := (i + 0.5) / n
		return Vector3(len_value * s, -SAG * sin(PI * s) + y, z)
	g.add_child(Shapes.batch(_rope_mesh(), Shapes.mat(ROPE, 0.85), _rope_pieces(len_value, at)))
	_end_posts(g, len_value)
	return g


func build() -> void:
	var n := _count(length)
	var mats: Array[Paint] = [_plank_mat(-0.14), _plank_mat(0.0), _plank_mat(0.10)]
	for i in range(n):
		var g := Node3D.new()
		var pl := Shapes.mesh(_plank_mesh(length), mats[int((_own(i, 6.0) + 0.5) * 2.99)])
		pl.transform = _plank_place(i)
		g.add_child(pl)
		add_child(g)
		planks.append(g)
	_end_posts(self, length)
	layout(0.0)


func shape(s: float) -> float:
	return pow(sin(PI * clampf(s, 0.0, 1.0)), 0.8)


## Places the planks and the ropes for a lean angle (0 = level).
func layout(angle: float) -> void:
	lean = angle
	var n := planks.size()
	for i in range(n):
		var s := (i + 0.5) / n
		planks[i].position = Vector3(length * s, -SAG * sin(PI * s), 0)
		planks[i].rotation = Vector3(angle * shape(s), 0, -atan(SAG * PI * cos(PI * s) / length))
	var at := func(i: int, y: float, z: float) -> Vector3:
		return planks[i].transform * Vector3(0, y, z)
	var pieces := _rope_pieces(length, at)
	if ropes == null:
		ropes = Shapes.batch(_rope_mesh(), Shapes.mat(ROPE, 0.85), pieces)
		add_child(ropes)
		return
	for i in range(pieces.size()):
		ropes.multimesh.set_instance_transform(i, pieces[i])


## A gentle idle sway in the walking view.
func sway(time: float, amount: float) -> void:
	layout(amount * sin(time * 3.2 + length))


## Where a point a fraction s along the deck is, in the bridge's own space.
func deck_point(s: float) -> Vector3:
	var p := Vector3(length * s, -SAG * sin(PI * s) + 0.05, 0)
	var a := lean * shape(s)
	return Vector3(p.x, p.y * cos(a), p.y * sin(a)) if absf(a) > 0.0001 else p
