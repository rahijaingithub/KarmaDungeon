class_name Night
extends Node3D
## What lies outside the dungeon: a night sky with stars and a moon, far mountains, and
## a sea of clouds the dungeon stands in. Before, the gap under the bridges was a flat
## dark sheet that read as water, with black blocks under the rooms.
## Three plain drawing programs without lamps, so each is quick to prepare (W-01).

const FAR := 380.0
static var _sky: Shader
static var _sea: Shader
static var _dust: Shader

const MOON := Vector3(-0.66, 0.33, -0.69)      # the way to the moon (tools/art_gen: sky)


static func make(motes := 170, lamps := true) -> Night:
	var n := Night.new()
	n.add_child(n._make_sky())
	n.add_child(n._make_sea(lamps))
	if motes > 0:
		n.add_child(n.make_motes(motes))
	return n


func _make_sky() -> MeshInstance3D:
	if _sky == null:
		_sky = Shader.new()
		_sky.code = """
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
uniform sampler2D picture : source_color, filter_linear, repeat_enable;
uniform vec3 moon = vec3(0.0, 1.0, 0.0);
uniform float dim = 0.7;
uniform float far = 380.0;
varying vec3 way;
void vertex() {
	way = VERTEX;
	POSITION = PROJECTION_MATRIX * vec4(mat3(VIEW_MATRIX) * VERTEX * far, 1.0);
}
float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float stars(vec3 d, float cells, float chance) {
	vec2 q = vec2(atan(d.z, d.x) * 0.15915 * cells * 2.0, asin(clamp(d.y, -1.0, 1.0)) * 0.31831 * cells);
	q.x *= 1.0;
	vec2 id = floor(q);
	vec2 f = fract(q) - 0.5;
	id.x = mod(id.x, cells * 2.0);
	float r = hash(id);
	if (r > chance) return 0.0;
	vec2 at = (vec2(hash(id + 7.1), hash(id + 3.7)) - 0.5) * 0.6;
	vec2 o = f - at;
	o.x *= sqrt(max(0.05, 1.0 - d.y * d.y));
	float size = 0.030 + 0.045 * pow(hash(id + 1.3), 5.0);
	float px = fwidth(q.y);
	float s = smoothstep(size + px, size * 0.2, length(o));
	float blink = 0.72 + 0.28 * sin(TIME * (0.6 + 1.7 * hash(id + 9.0)) + r * 400.0);
	return s * blink * (0.35 + 0.9 * hash(id + 5.5)) * min(1.0, size / px);
}
void fragment() {
	vec3 d = normalize(way);
	float up = degrees(asin(clamp(d.y, -1.0, 1.0)));
	float a = atan(d.z, d.x) * 0.15915494;
	vec2 uv = vec2(a, clamp((90.0 - up) / 98.0, 0.001, 0.999));
	vec3 c = textureLod(picture, uv, 0.0).rgb * dim;
	float high = smoothstep(9.0, 26.0, up);
	float s = stars(d, 34.0, 0.33) + 0.75 * stars(d.zyx * vec3(1.0, 1.0, -1.0), 62.0, 0.30);
	c += s * high * vec3(0.92, 0.90, 1.0);
	vec3 md = normalize(moon);
	float m = dot(d, md);
	// The moon is drawn round on the screen: a true disc in the sky is pulled into an egg
	// at the side of a wide view.
	vec3 dv = mat3(VIEW_MATRIX) * d;
	vec3 mv = mat3(VIEW_MATRIX) * md;
	vec2 off = (dv.xy / max(0.05, -dv.z) - mv.xy / max(0.05, -mv.z)) / 0.040;
	float disc = (1.0 - smoothstep(0.93, 1.0, length(off))) * step(0.05, -mv.z) * step(0.05, -dv.z);
	float seas = smoothstep(0.55, 0.15, length(off - vec2(-0.32, 0.25))) + 0.8 * smoothstep(0.42, 0.1, length(off - vec2(0.30, 0.38)))
		+ 0.7 * smoothstep(0.36, 0.08, length(off - vec2(0.12, -0.35))) + 0.5 * smoothstep(0.25, 0.05, length(off - vec2(-0.45, -0.30)));
	c += vec3(0.42, 0.34, 0.55) * pow(max(m, 0.0), 60.0) * 0.55 + vec3(0.8, 0.72, 0.85) * pow(max(m, 0.0), 900.0) * 0.5;
	c = mix(c, vec3(0.86, 0.80, 0.74) * (1.0 - 0.16 * min(seas, 1.0)) * (1.0 - 0.18 * dot(off, off)), disc);
	ALBEDO = c;
}
"""
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 48
	s.rings = 24
	var m := ShaderMaterial.new()
	m.shader = _sky
	m.set_shader_parameter("picture", Shapes.picture_texture("sky"))
	m.set_shader_parameter("moon", MOON)
	m.set_shader_parameter("dim", Look.number("sky_dim", 0.72))
	m.set_shader_parameter("far", FAR)
	var mi := Shapes.mesh(s, m)
	mi.custom_aabb = AABB(Vector3.ONE * -1000.0, Vector3.ONE * 2000.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _make_sea(lamps: bool) -> MeshInstance3D:
	if _sea == null:
		_sea = Shader.new()
		_sea.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D sky : source_color, filter_linear_mipmap, repeat_enable;
uniform float dim = 0.7;
uniform sampler2D folds : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D puffs : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lamp_light : filter_linear, repeat_disable, hint_default_black;
uniform float lamps = 0.0;
uniform sampler2D shore : filter_linear, repeat_disable, hint_default_black;
uniform float round_shore = 0.0;
uniform float gain = 1.0;
uniform vec3 moon = vec3(0.0, 1.0, 0.0);
uniform vec3 shade : source_color = vec3(0.3, 0.3, 0.6);
uniform vec3 bright : source_color = vec3(0.8, 0.8, 1.0);
uniform vec3 haze : source_color = vec3(0.44, 0.40, 0.72);
varying vec3 wp;
varying float tall;
vec2 a(vec2 p) { return p / 41.0 + vec2(TIME * 0.0016, TIME * 0.0009); }
vec2 b(vec2 p) { return vec2(p.y, -p.x) / 97.0 + vec2(-TIME * 0.0007, TIME * 0.0011); }
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float near = 1.0 - smoothstep(60.0, 150.0, length(wp.xz));
	tall = textureLod(puffs, a(wp.xz), 1.5).b * 0.62 + textureLod(puffs, b(wp.xz), 1.0).b * 0.55;
	VERTEX.y += (tall - 0.5) * 3.0 * near;
	wp.y += (tall - 0.5) * 3.0 * near;
}
void fragment() {
	vec3 eye = wp - CAMERA_POSITION_WORLD;
	float away = length(eye.xz);
	float steep = clamp(-eye.y / length(eye), 0.0, 1.0);
	// Big soft heads give the light and shade; small ones only fray the edges.
	float blur = mix(1.0, 2.4, smoothstep(0.30, 0.95, steep));
	vec3 p1 = texture(puffs, a(wp.xz), blur).rgb;
	vec3 p2 = texture(puffs, b(wp.xz), blur * 0.6).rgb;
	vec3 fine = texture(puffs, a(wp.xz) * 3.1 + vec2(TIME * 0.0012, 0.0)).rgb;
	vec2 g1 = p1.rg * 2.0 - 1.0;
	vec2 g2 = p2.rg * 2.0 - 1.0;
	vec2 g = g1 * 0.75 + vec2(-g2.y, g2.x) * 0.55 + (fine.rg * 2.0 - 1.0) * 0.16;
	g *= mix(1.0, 0.35, smoothstep(20.0, 110.0, away));
	vec3 n = normalize(vec3(g.x, 1.0, g.y));
	float h = p1.b * 0.58 + p2.b * 0.50 + (fine.b - 0.5) * 0.12;
	vec3 to = normalize(moon + vec3(0.0, 0.15, 0.0));
	float l = dot(n, to) * 0.5 + 0.5;
	float head = smoothstep(0.22, 0.82, h);
	// Deep gaps between the heads, a soft body, and a silver side toward the moon.
	vec3 c = mix(shade * 0.42, shade, head);
	c = mix(c, bright, smoothstep(0.52, 0.98, l) * (0.18 + 0.72 * head));
	// From far above, single heads would look like crumpled cloth: there it is folded mist.
	float up_high = smoothstep(13.0, 38.0, length(eye)) * smoothstep(0.10, 0.34, steep);
	vec3 m1 = texture(folds, wp.xz / 118.0 + vec2(TIME * 0.0006, TIME * 0.0003)).rgb;
	vec3 m2 = texture(folds, vec2(-wp.z, wp.x) / 67.0 + vec2(-TIME * 0.0005, TIME * 0.0008)).rgb;
	float body = m1.r * 0.62 + m2.r * 0.24 + m2.g * 0.14;
	float side = m1.b * 0.7 + m2.b * 0.3;
	vec3 f = mix(shade * 0.30, shade * 1.02, smoothstep(0.18, 0.72, body));
	f = mix(f, bright * 0.92, smoothstep(0.50, 0.95, body) * smoothstep(0.30, 0.72, side) * 0.62);
	c = mix(c, f, up_high);
	if (lamps > 0.5) {
		vec2 q = wp.xz / 68.0 + 0.5;
		vec3 w = textureLod(lamp_light, clamp(q, 0.002, 0.998) * 0.5, 2.0).rgb;
		w = w * w * 4.0;
		c += vec3(1.0, 0.62, 0.42) * max(0.0, w.r - w.b * 0.62) * 0.4 * (0.3 + h) * step(abs(q.x - 0.5), 0.5) * step(abs(q.y - 0.5), 0.5);
	}
	// Round the foot of a wall or tower the clouds take the colour the stone fades into,
	// so the stone sinks into them with no cut edge.
	vec2 sq = wp.xz / 68.0 + 0.5;
	float by = round_shore > 0.5 ? 1.0 - smoothstep(round_shore - 1.0, round_shore + 2.2, length(wp.xz))
		: texture(shore, sq).r * step(abs(sq.x - 0.5), 0.5) * step(abs(sq.y - 0.5), 0.5);
	c = mix(c, mix(shade, c, 0.30) * (0.78 + 0.44 * p2.b), smoothstep(0.10, 0.95, by + (p2.b - 0.5) * 0.7 + (fine.b - 0.5) * 0.5) * smoothstep(0.0, 0.12, by));
	// Far away it takes the colour of the sky behind it, so there is no line where it ends.
	vec3 d = normalize(eye);
	float up = degrees(asin(clamp(d.y, -1.0, 1.0)));
	vec3 air = textureLod(sky, vec2(atan(d.z, d.x) * 0.15915494, clamp((90.0 - max(up, -7.6)) / 98.0, 0.001, 0.999)), 2.0).rgb * dim;
	c = mix(c, haze, smoothstep(24.0, 150.0, away) * 0.55);
	c = mix(c, air, smoothstep(70.0, 290.0, away));
	ALBEDO = c * gain;
}
"""
	# A grid that is fine near the dungeon and wide far away.
	var n := 128
	var verts := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in range(n + 1):
		for k in range(n + 1):
			var u := (float(k) / n * 2.0 - 1.0)
			var v := (float(i) / n * 2.0 - 1.0)
			verts.append(Vector3(signf(u) * (absf(u) * 50.0 + pow(absf(u), 5.0) * 320.0), 0, signf(v) * (absf(v) * 50.0 + pow(absf(v), 5.0) * 320.0)))
	for i in range(n):
		for k in range(n):
			var p := i * (n + 1) + k
			idx.append_array([p, p + 1, p + n + 1, p + 1, p + n + 2, p + n + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var m := ShaderMaterial.new()
	m.shader = _sea
	m.set_shader_parameter("sky", Shapes.picture_texture("sky"))
	m.set_shader_parameter("dim", Look.number("sky_dim", 0.72))
	m.set_shader_parameter("shore", Shapes.picture_texture("shore"))
	# Round a puzzle's own platform there is one tower, in the middle.
	m.set_shader_parameter("round_shore", 0.0 if lamps else 8.0)
	m.set_shader_parameter("folds", Shapes.picture_texture("mist"))
	m.set_shader_parameter("puffs", Shapes.picture_texture("clouds"))
	m.set_shader_parameter("lamp_light", Shapes.picture_texture("light"))
	m.set_shader_parameter("lamps", 1.0 if lamps else 0.0)
	# Round a puzzle the clouds are dimmer, so the eye stays on the puzzle.
	m.set_shader_parameter("gain", 1.0 if lamps else 0.62)
	m.set_shader_parameter("moon", MOON)
	m.set_shader_parameter("shade", Look.colour("cloud_shade", "#5b54a8"))
	m.set_shader_parameter("bright", Look.colour("cloud_bright", "#bdb8f0"))
	m.set_shader_parameter("haze", Look.colour("cloud_haze", "#7066b8"))
	var mi := Shapes.mesh(am, m, Vector3(0, -4.7, 0))
	mi.custom_aabb = AABB(Vector3(-400, -8, -400), Vector3(800, 16, 800))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Specks of dust that drift in the lantern light, always round the camera: one batch,
## moved by the drawing program itself.
func make_motes(count: int) -> MultiMeshInstance3D:
	if _dust == null:
		_dust = Shader.new()
		_dust.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
varying float bright;
varying vec3 hue;
float r(float n) { return fract(sin(n * 91.345) * 47453.545); }
void vertex() {
	float i = float(INSTANCE_ID);
	vec3 box = vec3(15.0, 3.7, 15.0);
	vec3 at = vec3(r(i), r(i + 0.31), r(i + 0.73));
	vec3 cam = CAMERA_POSITION_WORLD;
	at.xz += vec2(sin(TIME * 0.11 + i), cos(TIME * 0.09 + i * 1.7)) * 0.035;
	at.y += TIME * (0.006 + 0.010 * r(i + 0.5));
	vec3 p;
	p.xz = (fract(at.xz - cam.xz / box.xz) - 0.5) * box.xz + cam.xz;
	p.y = fract(at.y) * box.y + 0.15;
	float away = length(p - cam);
	float edge = smoothstep(7.5, 5.0, length(p.xz - cam.xz)) * smoothstep(0.7, 1.8, away);
	bright = edge * smoothstep(0.0, 0.12, fract(at.y)) * smoothstep(1.0, 0.85, fract(at.y)) * (0.35 + 0.65 * pow(0.5 + 0.5 * sin(TIME * (0.5 + r(i + 0.2)) + i * 3.0), 2.0));
	hue = mix(vec3(1.0, 0.86, 0.62), vec3(0.86, 0.80, 1.0), step(0.6, r(i + 0.9)));
	float size = 0.008 + 0.016 * pow(r(i + 0.11), 3.0);
	vec3 v = (VIEW_MATRIX * vec4(p, 1.0)).xyz + vec3(VERTEX.xy * size * 2.4, 0.0);
	POSITION = PROJECTION_MATRIX * vec4(v, 1.0);
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	ALBEDO = hue;
	ALPHA = bright * (smoothstep(1.0, 0.0, d) * 0.35 + smoothstep(0.42, 0.0, d)) * 0.8;
}
"""
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	var m := ShaderMaterial.new()
	m.shader = _dust
	var tfs: Array = []
	for i in range(count):
		tfs.append(Transform3D())
	var b := Shapes.batch(q, m, tfs)
	b.custom_aabb = AABB(Vector3.ONE * -1000.0, Vector3.ONE * 2000.0)
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.set_meta("motes", count)
	return b
