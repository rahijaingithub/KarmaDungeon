class_name Props
extends RefCounted
## The dungeon's furniture, all made in code: carved pillars, paper lanterns and their
## soft beams, mushrooms, tufts and flowers, crates, the quiz board, rugs. Shared by the
## walking view, the fights, the bridges and the puzzle rooms, so a thing looks the same
## wherever the child meets it.

const POST_WOOD := Color("#a8713f")
const DARK_WOOD := Color("#8a5a34")
const GOLD := Color("#eebd57")

static var _beam: Shader


## A carved stone pillar: square foot, ringed shaft, bell and square head, after the
## marble pillars of old temple halls.
static func pillar(height: float, thick: float = 0.2, colour: Color = Color("#b4acec"), sides: int = 24) -> Node3D:
	var g := Node3D.new()
	var t := thick
	var stone := Shapes.surface(colour, "carved", Vector2(1.7, 1.7), 0.7, Paint.Map.MESH)
	stone.uv1_scale = Vector3(2.0, 3.0, 1.0)
	stone.with("bumps", 0.7)
	var plain := Shapes.surface(colour.lightened(0.08), "carved", Vector2(1.3, 1.3), 0.65, Paint.Map.OBJECT)
	var h := height
	var p := PackedVector2Array()
	for q: Array in [[1.55, h - 0.16], [1.62, h - 0.21], [1.55, h - 0.27], [1.28, h - 0.33], [1.05, h - 0.42], [0.98, h - 0.45], [1.18, h - 0.47], [1.22, h - 0.50], [1.18, h - 0.53], [0.92, h - 0.55],
			[0.90, h * 0.63], [1.10, h * 0.63 - 0.02], [1.15, h * 0.63 - 0.05], [1.10, h * 0.63 - 0.08], [0.92, h * 0.63 - 0.10],
			[1.0, h * 0.30 + 0.10], [1.18, h * 0.30 + 0.08], [1.24, h * 0.30 + 0.045], [1.18, h * 0.30 + 0.01], [1.02, h * 0.30 - 0.01],
			[1.06, 0.52], [1.3, 0.49], [1.36, 0.45], [1.3, 0.41], [1.22, 0.38], [1.55, 0.30], [1.68, 0.24], [1.62, 0.18]]:
		p.append(Vector2(float(q[0]) * t, float(q[1])))
	g.add_child(Shapes.mesh(Shapes.lathe(p, sides), stone))
	g.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(t * 4.0, 0.2, t * 4.0), 0.035, 3), plain, Vector3(0, 0.1, 0)))
	g.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(t * 3.7, 0.17, t * 3.7), 0.035, 3), plain, Vector3(0, h - 0.085, 0)))
	return g


## A round paper lantern: ribbed paper that glows from inside, wooden caps, a tassel.
## `cord`: how far it hangs under its hook.
static func lantern(colour: Color, size: float = 0.2, cord: float = 0.8, energy: float = 1.0, tassel_on := true) -> Node3D:
	var g := Node3D.new()
	var p := PackedVector2Array()
	var ribs := 7
	for i in range(ribs * 4 + 1):
		var f := float(i) / (ribs * 4)
		var a := lerpf(0.42, PI - 0.42, f)
		var bulge := 1.0 + 0.035 * absf(sin(f * ribs * PI))
		p.append(Vector2(sin(a) * size * bulge, cos(a) * size * 0.95 * bulge))
	var paper := Shapes.mat(colour * 0.5, 0.9)
	paper.mapping = Paint.Map.MESH
	paper.albedo_texture = Shapes.picture_texture("paper")
	paper.emission = colour
	paper.emission_energy_multiplier = energy
	paper.with("glow_by_picture", 1.0)
	g.add_child(Shapes.mesh(Shapes.lathe(p, 20), paper))
	var wood := Shapes.mat(DARK_WOOD, 0.5)
	var top := size * 0.90
	var cap := PackedVector2Array([Vector2(0.0, 0.045), Vector2(0.02, 0.045), Vector2(0.03, 0.03), Vector2(size * 0.44, 0.02), Vector2(size * 0.47, 0.0), Vector2(size * 0.44, -0.02), Vector2(0.0, -0.02)])
	g.add_child(Shapes.mesh(Shapes.lathe(cap, 14), wood, Vector3(0, top, 0)))
	var low := Shapes.mesh(Shapes.lathe(cap, 14), wood, Vector3(0, -top, 0))
	low.rotation.x = PI
	g.add_child(low)
	var tassel := Shapes.mat(Color("#d8503c"), 0.8)
	# The Central Hall's lantern has none: from the start it hung over the arm's sign.
	if tassel_on:
		g.add_child(Shapes.cylinder(0.012, 0.03, size * 0.75, tassel, Vector3(0, -top - 0.05 - size * 0.37, 0), 8))
	g.add_child(Shapes.ball(0.026, Shapes.mat(GOLD, 0.35, 0.6), Vector3(0, -top - 0.055, 0)))
	if cord > 0.0:
		g.add_child(Shapes.cylinder(0.009, 0.009, cord, Shapes.mat(Color("#6d4a2c"), 0.9), Vector3(0, top + cord * 0.5, 0), 5))
	return g


## The soft cone of light under a lantern: strongest at the top, gone before the floor,
## and thinner toward its sides, so it has no edge.
static func beam(height: float, top: float, foot: float, colour: Color, strength: float) -> MeshInstance3D:
	if _beam == null:
		_beam = Shader.new()
		_beam.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform vec3 colour : source_color = vec3(1.0);
uniform float strength = 0.1;
void fragment() {
	float side = abs(dot(NORMAL, VIEW));
	float near = smoothstep(0.6, 2.6, -VERTEX.z);
	float down = 1.0 - UV.y;
	ALBEDO = colour;
	ALPHA = strength * pow(side, 2.0) * pow(down, 1.6) * smoothstep(0.0, 0.05, UV.y) * near;
}
"""
	var p := PackedVector2Array()
	for i in range(9):
		var f := i / 8.0
		p.append(Vector2(lerpf(top, foot, f), -height * f))
	var m := ShaderMaterial.new()
	m.shader = _beam
	m.set_shader_parameter("colour", colour)
	m.set_shader_parameter("strength", strength)
	var mi := Shapes.mesh(Shapes.lathe(p, 28), m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Mushrooms in batches: `spots` holds [Transform3D, colour key].
static func mushrooms(spots: Array, glow: Color) -> Node3D:
	var g := Node3D.new()
	var stem := PackedVector2Array([Vector2(0.035, 0.17), Vector2(0.036, 0.13), Vector2(0.040, 0.105), Vector2(0.062, 0.095), Vector2(0.060, 0.088), Vector2(0.040, 0.085), Vector2(0.043, 0.05), Vector2(0.060, 0.015), Vector2(0.066, -0.01)])
	var cap := PackedVector2Array()
	for i in range(9):
		var a := i / 8.0 * PI * 0.5
		cap.append(Vector2(sin(a) * 0.17, 0.145 + cos(a) * 0.135))
	cap.append_array([Vector2(0.172, 0.135), Vector2(0.160, 0.124), Vector2(0.10, 0.142), Vector2(0.03, 0.150)])
	var stems: Array = []
	var by_colour := {}
	for s: Array in spots:
		stems.append(s[0])
		if not by_colour.has(s[1]):
			by_colour[s[1]] = []
		(by_colour[s[1]] as Array).append(s[0])
	g.add_child(Shapes.batch(Shapes.lathe(stem, 9), Shapes.mat(Color("#fbeedb"), 0.8), stems))
	for key: String in by_colour:
		var m := Shapes.mat(Color(key), 0.42)
		m.mapping = Paint.Map.MESH
		m.albedo_texture = Shapes.picture_texture("mushroom")
		m.emission = Color(key).lerp(glow, 0.15)
		m.emission_energy_multiplier = 0.30
		m.with("glow_by_picture", 1.0)
		m.with("rim", 0.5)
		g.add_child(Shapes.batch(Shapes.lathe(cap, 18), m, by_colour[key]))
	return g


## Tufts of grass: a handful of bent blades, both sides drawn.
static func tuft_mesh() -> ArrayMesh:
	if Shapes._cache.has("tuft"):
		return Shapes._cache["tuft"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for b in range(9):
		var a := TAU * b / 9.0 + r.randf() * 0.5
		var out := Vector3(sin(a), 0, cos(a))
		var side := Vector3(cos(a), 0, -sin(a))
		var tall := r.randf_range(0.10, 0.21)
		var lean := r.randf_range(0.04, 0.13)
		var wide := r.randf_range(0.011, 0.016)
		var from := out * r.randf_range(0.0, 0.035)
		var n := (Vector3.UP * 0.8 + out * 0.5).normalized()
		var row: Array[Vector3] = []
		for k in range(4):
			var f := k / 3.0
			var c := from + out * lean * f * f + Vector3.UP * tall * f * (1.0 - 0.15 * f)
			var w := wide * (1.0 - f)
			row.append(c - side * w)
			row.append(c + side * w)
		for k in range(3):
			for tri: Array in [[0, 1, 2], [1, 3, 2], [0, 2, 1], [1, 2, 3]]:
				for q: int in tri:
					st.set_normal(n)
					st.add_vertex(row[k * 2 + q])
	var m := st.commit()
	Shapes._cache["tuft"] = m
	return m


## A small five-petal flower on a stalk.
static func flower_mesh() -> ArrayMesh:
	if Shapes._cache.has("flower"):
		return Shapes._cache["flower"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c := Vector3(0, 0.0, 0)
	for k in range(5):
		var a := TAU * k / 5.0
		var out := Vector3(sin(a), 0.32, cos(a))
		var side := Vector3(cos(a), 0, -sin(a))
		var pts: Array[Vector3] = [c, c + out * 0.026 + side * 0.017, c + out * 0.046 + side * 0.010, c + out * 0.050, c + out * 0.046 - side * 0.010, c + out * 0.026 - side * 0.017]
		for i in range(1, 5):
			for tri: Array in [[0, i, i + 1], [0, i + 1, i]]:
				for q: int in tri:
					st.set_normal(Vector3(sin(a) * 0.3, 1, cos(a) * 0.3).normalized())
					st.add_vertex(pts[q])
	var m := st.commit()
	Shapes._cache["flower"] = m
	return m


## A wooden crate with a frame and a cross brace.
static func crate(size: float, colour: Color = Color("#f0a052")) -> MeshInstance3D:
	var m := Shapes.surface(colour, "crate", Vector2(size, size), 0.75, Paint.Map.OBJECT)
	m.with("shift", Vector2(0.5, 0.5)).with("rim", 0.25)
	return Shapes.mesh(Shapes.rounded_box(Vector3.ONE * size, size * 0.05, 4), m)


## A round rug with a woven pattern; its edge has a little thickness.
static func rug(radius: float) -> MeshInstance3D:
	var p := PackedVector2Array([Vector2(0, 0.026), Vector2(radius - 0.03, 0.026), Vector2(radius - 0.03, 0.026), Vector2(radius - 0.008, 0.018), Vector2(radius, 0.0)])
	var m := Shapes.surface(Color.WHITE, "rug", Vector2(2.4, 2.4) * radius / 2.3, 0.95, Paint.Map.QUARTER)
	return Shapes.mesh(Shapes.lathe(p, 64), m)


## The quiz board on its two legs: planks for a frame, a sheet of old paper, gold pins.
## Its face looks along -z... the paper is on the +z side. w, h: the whole frame.
static func quiz_board(w: float, h: float, drop: float, glow: float = 0.20) -> Node3D:
	var g := Node3D.new()
	var wood := Shapes.surface(Color("#a5692f"), "wood", Vector2(1.6, 0.8), 0.7, Paint.Map.OBJECT)
	var dark := Shapes.surface(Color("#7d4c22"), "wood", Vector2(1.6, 0.8), 0.7, Paint.Map.OBJECT)
	g.add_child(Shapes.box(Vector3(w - 0.1, h - 0.1, 0.09), dark))
	var f := 0.13
	for s: float in [-1.0, 1.0]:
		g.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(w + 0.10, f, 0.16), 0.03, 3), wood, Vector3(0, s * (h - f) * 0.5, 0.01)))
		g.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(f, h - 0.02, 0.15), 0.03, 3), wood, Vector3(s * (w - f) * 0.5, 0, 0.01)))
		g.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(0.12, h + drop, 0.10), 0.03, 3), dark, Vector3(s * w * 0.36, -drop * 0.5, -0.09)))
		for v: float in [-1.0, 1.0]:
			g.add_child(Shapes.ball(0.035, Shapes.mat(GOLD, 0.3, 0.6), Vector3(s * (w - f) * 0.5, v * (h - f) * 0.5, 0.095), Vector3(1, 1, 0.5)))
	var paper := Shapes.mat(Color("#f3d9a0"), 0.95)
	paper.mapping = Paint.Map.MESH
	paper.albedo_texture = Shapes.picture_texture("parchment")
	# As easy to read in a shaded room as in a bright one.
	paper.emission = Color("#f3d9a0")
	paper.emission_energy_multiplier = glow
	paper.with("glow_by_picture", 1.0)
	var q := QuadMesh.new()
	q.size = Vector2(w - f * 1.7, h - f * 1.7)
	g.add_child(Shapes.mesh(q, paper, Vector3(0, 0, 0.055)))
	return g


## A wooden name board for words drawn by the label `l`, hung by two short ropes from
## the beam above. It is the label's child, a little behind the words, and as big as
## they are, so every sign in the dungeon is a real thing and not words in the air.
static func name_board(l: Label3D, ropes: float = 0.22) -> Node3D:
	var g := Node3D.new()
	var wraps := l.width if l.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0
	var size := l.font.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_CENTER, wraps, l.font_size) * l.pixel_size
	var w := size.x + 0.26
	var h := size.y + 0.15
	var wood := Shapes.surface(Color("#8a5426"), "wood", Vector2(1.5, 0.75), 0.7, Paint.Map.OBJECT)
	var edge := Shapes.surface(Color("#5f3818"), "wood", Vector2(1.5, 0.75), 0.7, Paint.Map.OBJECT)
	g.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(w + 0.09, h + 0.09, 0.05), 0.024, 3), edge, Vector3(0, 0, -0.055)))
	g.add_child(Shapes.mesh(Shapes.rounded_box(Vector3(w, h, 0.06), 0.02, 3), wood, Vector3(0, 0, -0.045)))
	var gold := Shapes.mat(GOLD, 0.3, 0.6)
	for s: float in [-1.0, 1.0]:
		for v: float in [-1.0, 1.0]:
			g.add_child(Shapes.ball(0.022, gold, Vector3(s * (w * 0.5 - 0.05), v * (h * 0.5 - 0.05), -0.012), Vector3(1, 1, 0.5)))
		if ropes > 0.0:
			g.add_child(Shapes.cylinder(0.014, 0.014, ropes, Shapes.mat(Color("#c99a58"), 0.9), Vector3(s * w * 0.36, h * 0.5 + ropes * 0.5, -0.05), 6))
	l.add_child(g)
	l.outline_size = 5
	l.outline_modulate = Color(0.16, 0.07, 0.02, 0.85)
	l.modulate = Color("#ffe9bd")
	return g


## A long rounded bar along x: the wall's foot course and ledge.
static func moulding(length: float, deep: float, high: float, round_by: float) -> ArrayMesh:
	var half := deep * 0.5
	var pts := PackedVector2Array()
	for k in range(5):
		var a := PI * 0.5 * k / 4.0
		pts.append(Vector2(-half + round_by - cos(a) * round_by, high * 0.5 - round_by + sin(a) * round_by))
	for k in range(5):
		var a := PI * 0.5 * (1.0 - k / 4.0)
		pts.append(Vector2(half - round_by + cos(a) * round_by, high * 0.5 - round_by + sin(a) * round_by))
	for k in range(5):
		var a := PI * 0.5 * k / 4.0
		pts.append(Vector2(half - round_by + cos(a) * round_by, -high * 0.5 + round_by - sin(a) * round_by))
	for k in range(5):
		var a := PI * 0.5 * (1.0 - k / 4.0)
		pts.append(Vector2(-half + round_by - cos(a) * round_by, -high * 0.5 + round_by - sin(a) * round_by))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	for i in range(n):
		var p := pts[i]
		var q := pts[(i + 1) % n]
		var c := Vector2(clampf(p.x, -half + round_by, half - round_by), clampf(p.y, -high * 0.5 + round_by, high * 0.5 - round_by))
		var d := Vector2(clampf(q.x, -half + round_by, half - round_by), clampf(q.y, -high * 0.5 + round_by, high * 0.5 - round_by))
		var np := (p - c).normalized()
		var nq := (q - d).normalized()
		var x := length * 0.5
		for v: Array in [[-x, p, np], [x, p, np], [-x, q, nq], [x, p, np], [x, q, nq], [-x, q, nq]]:
			var at: Vector2 = v[1]
			var nn: Vector2 = v[2]
			st.set_normal(Vector3(0, nn.y, nn.x))
			st.add_vertex(Vector3(float(v[0]), at.y, at.x))
	return st.commit()
