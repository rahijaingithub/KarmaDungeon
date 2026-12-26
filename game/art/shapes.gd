class_name Shapes
extends RefCounted
## Meshes and materials made in code (TECHNICAL_DESIGN.md 3.2). No picture files.

static var _patch: Shader
static var _cache: Dictionary = {}


## A rounded box: a subdivided box whose points are pulled onto rounded corners.
static func rounded_box(size: Vector3, radius: float, segments: int = 6) -> ArrayMesh:
	var key := "rb_%s_%s_%d" % [size, radius, segments]
	if _cache.has(key):
		return _cache[key]
	var b := BoxMesh.new()
	b.size = size
	b.subdivide_width = segments
	b.subdivide_height = segments
	b.subdivide_depth = segments
	var arrays := b.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var h := size * 0.5
	var inner := h - Vector3(radius, radius, radius)
	for i in range(verts.size()):
		var p := verts[i]
		var q := Vector3(clampf(p.x, -inner.x, inner.x), clampf(p.y, -inner.y, inner.y), clampf(p.z, -inner.z, inner.z))
		var d := p - q
		var n := d.normalized() if d.length() > 0.0001 else norms[i]
		verts[i] = q + n * radius
		norms[i] = n
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TANGENT] = null
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_cache[key] = m
	return m


## A plain lit surface (art/paint.gd). Turn a glow off by setting it to black.
static func mat(colour: Color, rough: float = 0.6, metal: float = 0.0) -> Paint:
	var m := Paint.new()
	m.albedo_color = colour
	m.roughness = rough
	m.metallic = metal
	return m


static func white_texture() -> ImageTexture:
	if _cache.has("white"):
		return _cache["white"]
	var img := Image.create(4, 4, false, Image.FORMAT_RGB8)
	img.fill(Color.WHITE)
	var t := ImageTexture.create_from_image(img)
	_cache["white"] = t
	return t


## A surface with one of the made pictures on it and its relief (tools/art_gen/
## make_surfaces.py), tinted by colour. size: how many metres one copy of the picture
## covers, across and up. how: laid on by place in the world (walls and floors, so it
## runs on without a seam), by the mesh, by the thing's own shape, or as a mirrored
## quarter of a round floor.
static func surface(colour: Color, picture: String, size: Vector2, rough: float = 0.85, how: int = Paint.Map.WORLD) -> Paint:
	var m := mat(colour, rough)
	m.mapping = how as Paint.Map
	m.albedo_texture = picture_texture(picture)
	m.set_shader_parameter("relief", picture_texture(picture + "_n"))
	m.uv1_scale = Vector3(1.0 / size.x, 1.0 / size.y, 1.0 / size.x)
	return m


static func picture_texture(picture: String) -> Texture2D:
	var key := "pic_" + picture
	if not _cache.has(key):
		_cache[key] = load("res://assets/textures/%s.png" % picture)
	return _cache[key]


static func glow_mat(colour: Color, energy: float = 1.5) -> Paint:
	var m := mat(colour, 1.0)
	m.emission = colour
	m.emission_energy_multiplier = energy
	return m


static func unshaded(colour: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = colour
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if colour.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


static func see_through(colour: Color) -> Paint:
	var m := mat(colour, 0.3)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


static func mesh(m: Mesh, material: Material, pos: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = material
	mi.position = pos
	mi.scale = scl
	return mi


static func box(size: Vector3, material: Material, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return mesh(b, material, pos)


static func ball(radius: float, material: Material, pos: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	# A big ball needs more sides to look round.
	s.radial_segments = 16 if radius < 0.3 else 36
	s.rings = 10 if radius < 0.3 else 20
	return mesh(s, material, pos, scl)


static func cylinder(top: float, bottom: float, height: float, material: Material, pos: Vector3 = Vector3.ZERO, sides: int = 16) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = sides
	c.rings = 1
	return mesh(c, material, pos)


static func torus(inner: float, outer: float, material: Material, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	t.rings = 24
	t.ring_segments = 10
	return mesh(t, material, pos)


## A flat label floating in the world, always facing the camera.
static func sign_label(text: String, size: int = 48, colour: Color = Color("#fbeccb")) -> Label3D:
	var l := Label3D.new()
	l.font = Fonts.weight(700)
	l.text = text
	l.font_size = size
	l.modulate = colour
	l.outline_size = 10
	l.outline_modulate = Color(0.06, 0.07, 0.14, 0.9)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.0045
	l.no_depth_test = false
	l.double_sided = false
	return l


## A noise picture made at start-up, for stone, wood and plaster (3.2).
static func noise_texture(seed_value: int, frequency: float, low: Color, high: Color, size: int = 128) -> NoiseTexture2D:
	var key := "nt_%d_%s_%s_%s" % [seed_value, frequency, low, high]
	if _cache.has(key):
		return _cache[key]
	var n := FastNoiseLite.new()
	n.seed = seed_value
	n.frequency = frequency
	n.fractal_octaves = 3
	var t := NoiseTexture2D.new()
	t.width = size
	t.height = size
	t.seamless = true
	t.noise = n
	var g := Gradient.new()
	g.set_color(0, low)
	g.set_color(1, high)
	t.color_ramp = g
	_cache[key] = t
	return t


## A shape turned on a lathe: `profile` runs from top to bottom as (distance from the
## middle, height). Smooth along the profile except where two points share a place.
static func lathe(profile: PackedVector2Array, sides: int = 20) -> ArrayMesh:
	var key := "lathe_%s_%d" % [profile, sides]
	if _cache.has(key):
		return _cache[key]
	var n := profile.size()
	var length := PackedFloat32Array([0.0])
	for i in range(1, n):
		length.append(length[i - 1] + profile[i].distance_to(profile[i - 1]))
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in range(n):
		var before := profile[i] - profile[i - 1] if i > 0 else Vector2.ZERO
		var after := profile[i + 1] - profile[i] if i < n - 1 else Vector2.ZERO
		var d := before.normalized() + after.normalized()
		if d.length() < 0.001:
			d = after if after.length() > before.length() else before
		d = d.normalized()
		for k in range(sides + 1):
			var a := TAU * k / sides
			verts.append(Vector3(sin(a) * profile[i].x, profile[i].y, cos(a) * profile[i].x))
			norms.append(Vector3(sin(a) * -d.y, d.x, cos(a) * -d.y).normalized())
			uvs.append(Vector2(float(k) / sides, length[i] / maxf(0.001, length[n - 1])))
	for i in range(n - 1):
		if profile[i].distance_to(profile[i + 1]) < 0.0001:
			continue
		for k in range(sides):
			var p := i * (sides + 1) + k
			var q := p + sides + 1
			idx.append_array([p, p + 1, q, p + 1, q + 1, q])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_cache[key] = m
	return m


## A round tube along points lying in one level (x, z), with its own thickness at each.
static func tube(points: PackedVector3Array, thick: PackedFloat32Array, sides: int = 12) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := points.size()
	for i in range(n):
		var way := (points[mini(i + 1, n - 1)] - points[maxi(i - 1, 0)]).normalized()
		var out := Vector3.UP.cross(way).normalized()
		for k in range(sides + 1):
			var a := TAU * k / sides
			var d := out * cos(a) + Vector3.UP * sin(a)
			st.set_normal(d)
			st.add_vertex(points[i] + d * thick[i])
	for i in range(n - 1):
		for k in range(sides):
			var p := i * (sides + 1) + k
			var q := p + sides + 1
			for v: int in [p, p + 1, q, p + 1, q + 1, q]:
				st.add_index(v)
	return st.commit()


## A round spot, bright in its middle and fading softly to nothing at its edge.
static func soft_spot() -> Texture2D:
	if not _cache.has("soft_spot"):
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.80), Color(1, 1, 1, 0.38), Color(1, 1, 1, 0.09), Color(1, 1, 1, 0)])
		var x := GradientTexture2D.new()
		x.gradient = g
		x.fill = GradientTexture2D.FILL_RADIAL
		x.fill_from = Vector2(0.5, 0.5)
		x.fill_to = Vector2(1.0, 0.5)
		x.width = 128
		x.height = 128
		_cache["soft_spot"] = x
	return _cache["soft_spot"]


## A soft dark patch on the floor under a thing, so it stands on the floor instead of
## floating over it. It darkens what is under it and has no edge.
static func shadow_patch(wide: float, strength: float = 0.62) -> MeshInstance3D:
	if _patch == null:
		_patch = Shader.new()
		_patch.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform float strength = 0.6;
void fragment() {
	vec2 q = abs(UV * 2.0 - 1.0);
	float d = length(max(q - 0.38, 0.0)) / 0.62;
	float k = pow(clamp(1.0 - d, 0.0, 1.0), 1.5);
	ALBEDO = vec3(0.035, 0.02, 0.07);
	ALPHA = k * strength;
}
"""
	var m := ShaderMaterial.new()
	m.shader = _patch
	m.render_priority = -1
	m.set_shader_parameter("strength", strength)
	var q := PlaneMesh.new()
	q.size = Vector2(wide, wide)
	var mi := mesh(q, m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Many copies of one mesh drawn in one batch (TECHNICAL_DESIGN.md 3.2: "repeated
## slabs drawn in batches so the browser has less to do").
## One colour per batch: a colour per copy needs its own drawing program (W-01).
static func batch(m: Mesh, material: Material, transforms: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = material
	return mi
