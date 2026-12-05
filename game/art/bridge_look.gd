class_name BridgeLook
extends Node3D
## A rope bridge drawn in code: planks and ropes along the local x axis, sagging in
## the middle (prototypes/dungeon_walkthrough/index.html lines 129-158). The whole
## deck leans about its length by the lean angle (TECHNICAL_DESIGN.md 3.2).

const SAG := 0.55
var length := 8.0
var planks: Array[Node3D] = []
var ropes: Array[MeshInstance3D] = []
var rope_mesh: ImmediateMesh
var lean := 0.0


static func make(len_value: float) -> BridgeLook:
	var b := BridgeLook.new()
	b.length = len_value
	b.build()
	return b


## A bridge that does not move, drawn in three batches (the walking view).
static func make_still(len_value: float) -> Node3D:
	var g := Node3D.new()
	var n := maxi(6, int(round(len_value * 2.0)))
	var plank_m := BoxMesh.new()
	plank_m.size = Vector3(len_value / n * 0.84, 0.09, 1.6)
	var post_m := CylinderMesh.new()
	post_m.top_radius = 0.035
	post_m.bottom_radius = 0.035
	post_m.height = 0.95
	post_m.radial_segments = 6
	var plank_tf: Array = []
	var posts: Array = []
	for i in range(n):
		var s := (i + 0.5) / n
		var p := Vector3(len_value * s, -SAG * sin(PI * s), 0)
		plank_tf.append(Transform3D(Basis(), p))
		for z in [-0.76, 0.76]:
			posts.append(Transform3D(Basis(), p + Vector3(0, 0.47, z)))
	g.add_child(Shapes.batch(plank_m, Shapes.textured(Color("#c08a4a"), 13, 0.4, 0.6, 0.85), plank_tf))
	g.add_child(Shapes.batch(post_m, Shapes.mat(Color("#8a5a2c"), 0.8), posts))
	var post := Shapes.mat(Color("#8a5a2c"), 0.8)
	for e in [0.0, len_value]:
		for z in [-0.76, 0.76]:
			g.add_child(Shapes.cylinder(0.09, 0.11, 1.05, post, Vector3(e, 0.52, z), 8))
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for z in [-0.76, 0.76]:
		for y in [0.95, 0.5]:
			var prev := Vector3(0, y + 0.1, z)
			for i in range(n):
				var s := (i + 0.5) / n
				var q := Vector3(len_value * s, -SAG * sin(PI * s) + y, z)
				im.surface_add_vertex(prev)
				im.surface_add_vertex(q)
				prev = q
			im.surface_add_vertex(prev)
			im.surface_add_vertex(Vector3(len_value, y + 0.1, z))
	im.surface_end()
	var rm := MeshInstance3D.new()
	rm.mesh = im
	rm.material_override = Shapes.unshaded(Color("#e2c48c"))
	g.add_child(rm)
	return g


func build() -> void:
	var n := maxi(6, int(round(length * 2.0)))
	var plank := Shapes.textured(Color("#c08a4a"), 13, 0.4, 0.6, 0.85)
	var post := Shapes.mat(Color("#8a5a2c"), 0.8)
	for i in range(n):
		var g := Node3D.new()
		g.add_child(Shapes.box(Vector3(length / n * 0.84, 0.09, 1.6), plank))
		for z in [-0.76, 0.76]:
			g.add_child(Shapes.cylinder(0.035, 0.035, 0.95, post, Vector3(0, 0.47, z), 6))
		add_child(g)
		planks.append(g)
	for e in [0.0, length]:
		for z in [-0.76, 0.76]:
			add_child(Shapes.cylinder(0.09, 0.11, 1.05, post, Vector3(e, 0.52, z), 8))
	rope_mesh = ImmediateMesh.new()
	var rm := MeshInstance3D.new()
	rm.mesh = rope_mesh
	rm.material_override = Shapes.unshaded(Color("#e2c48c"))
	add_child(rm)
	layout(0.0)


func shape(s: float) -> float:
	return pow(sin(PI * clampf(s, 0.0, 1.0)), 0.8)


## Places the planks for a lean angle (0 = level).
func layout(angle: float) -> void:
	lean = angle
	var n := planks.size()
	for i in range(n):
		var s := (i + 0.5) / n
		planks[i].position = Vector3(length * s, -SAG * sin(PI * s), 0)
		planks[i].rotation.x = angle * shape(s)
	rope_mesh.clear_surfaces()
	rope_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	for z in [-0.76, 0.76]:
		for y in [0.95, 0.5]:
			var prev := Vector3(0, y + 0.1, z)
			for i in range(n):
				var p := planks[i]
				var q := p.transform * Vector3(0, y, z)
				rope_mesh.surface_add_vertex(prev)
				rope_mesh.surface_add_vertex(q)
				prev = q
			rope_mesh.surface_add_vertex(prev)
			rope_mesh.surface_add_vertex(Vector3(length, y + 0.1, z))
	rope_mesh.surface_end()


## A gentle idle sway in the walking view.
func sway(time: float, amount: float) -> void:
	layout(amount * sin(time * 3.2 + length))


## Where a point a fraction s along the deck is, in the bridge's own space.
func deck_point(s: float) -> Vector3:
	var p := Vector3(length * s, -SAG * sin(PI * s) + 0.05, 0)
	var a := lean * shape(s)
	return Vector3(p.x, p.y * cos(a), p.y * sin(a)) if absf(a) > 0.0001 else p
