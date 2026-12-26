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
static var _sky_mat: ShaderMaterial
static var _pages := 0             # how many veiled pages are open

const MOON := Vector3(-0.66, 0.33, -0.69)      # the way to the moon (tools/art_gen: sky)


## Behind a page's dark veil the moon's bright disc turned into a grey button: there only
## its glow is left.
static func veil(on: bool) -> void:
	_pages = maxi(0, _pages + (1 if on else -1))
	if _sky_mat != null:
		_sky_mat.set_shader_parameter("moon_clear", 0.0 if _pages > 0 else 1.0)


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
uniform float moon_clear = 1.0;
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
	vec3 star = s * high * vec3(0.92, 0.90, 1.0);
	vec3 md = normalize(moon);
	float m = dot(d, md);
	// The moon is drawn round on the screen: a true disc in the sky is pulled into an egg
	// at the side of a wide view.
	vec3 dv = mat3(VIEW_MATRIX) * d;
	vec3 mv = mat3(VIEW_MATRIX) * md;
	vec2 off = (dv.xy / max(0.05, -dv.z) - mv.xy / max(0.05, -mv.z)) / 0.040;
	c += star * smoothstep(1.4, 5.0, length(off));
	float disc = (1.0 - smoothstep(0.93, 1.0, length(off))) * step(0.05, -mv.z) * step(0.05, -dv.z);
	float seas = smoothstep(0.55, 0.15, length(off - vec2(-0.32, 0.25))) + 0.8 * smoothstep(0.42, 0.1, length(off - vec2(0.30, 0.38)))
		+ 0.7 * smoothstep(0.36, 0.08, length(off - vec2(0.12, -0.35))) + 0.5 * smoothstep(0.25, 0.05, length(off - vec2(-0.45, -0.30)));
	// Its glow lies round the same disc, so the two never part; the moon itself is the
	// brightest thing in it.
	float ahead = step(0.05, -mv.z) * step(0.05, -dv.z);
	float g = dot(off, off);
	c += vec3(0.42, 0.34, 0.55) * pow(max(m, 0.0), 60.0) * 0.42 + vec3(0.62, 0.56, 0.72) * exp(-g * 0.16) * 0.34 * ahead;
	c = mix(c, vec3(0.97, 0.955, 1.0) * (1.0 - 0.13 * min(seas, 1.0)) * (1.0 - 0.07 * g), disc * moon_clear);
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
	m.set_shader_parameter("moon_clear", 0.0 if _pages > 0 else 1.0)
	_sky_mat = m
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
uniform vec3 foot : source_color = vec3(0.5, 0.5, 0.8);
uniform vec3 warm : source_color = vec3(1.0, 0.9, 0.92);
varying vec3 wp;
const float WIDE = 47.0;       // one piece of the pattern of heads, m
const float HIGH = 4.6;        // from the gaps to the highest heads, m
vec2 a(vec2 p) { return p / WIDE + vec2(TIME * 0.0013, TIME * 0.0007); }
vec2 b(vec2 p) { return vec2(p.y, -p.x) / 173.0 + vec2(-TIME * 0.0004, TIME * 0.0006); }
float banks(vec2 p) { return smoothstep(0.15, 0.75, textureLod(folds, b(p), 4.0).r); }
// How much stone stands near: there the clouds heap up against it and cover its foot.
float stone_near(vec2 p) {
	if (round_shore > 0.5) return 1.0 - smoothstep(round_shore - 1.0, round_shore + 2.2, length(p));
	vec2 q = p / 68.0 + 0.5;
	return texture(shore, q).r * step(abs(q.x - 0.5), 0.5) * step(abs(q.y - 0.5), 0.5);
}
float lift(vec2 p, float lod) {
	float h = textureLod(puffs, a(p), lod).b;
	return (h - 0.45) * HIGH * mix(0.55, 1.0, banks(p));
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float near = 1.0 - smoothstep(60.0, 190.0, length(wp.xz));
	float up = lift(wp.xz, 1.6) * near;
	up = mix(up, max(up * 0.5, 0.0) + 0.5, smoothstep(0.0, 0.55, stone_near(wp.xz)) * 0.85);
	VERTEX.y += up;
	wp.y += up;
}
void fragment() {
	vec3 eye = wp - CAMERA_POSITION_WORLD;
	float away = length(eye.xz);
	vec3 look = eye / length(eye);
	// From high above, only the big heads show: small ones would look like creased paper.
	float over = smoothstep(14.0, 60.0, length(eye)) * smoothstep(0.25, 0.8, -look.y);
	vec3 p1 = texture(puffs, a(wp.xz), 0.6 + 2.4 * over).rgb;
	vec3 fine = texture(puffs, a(wp.xz) * 2.7 + vec2(TIME * 0.0011, 0.3)).rgb;
	float bank = banks(wp.xz);
	// The slope of the round heads, a little of smaller ones on them.
	vec2 g = p1.rg * 2.0 - 1.0;
	g = g / sqrt(max(0.08, 1.0 - dot(g, g))) * mix(0.42, 0.78, bank);
	g += (fine.rg * 2.0 - 1.0) * 0.20 * (1.0 - over);
	vec3 n = normalize(vec3(g.x, 1.0, g.y));
	float h = clamp(p1.b * 0.86 + fine.b * 0.14, 0.0, 1.0);
	// Soft as wool: light goes round the heads, and the gaps between them are filled with
	// light from the sky, never black.
	vec3 to = normalize(vec3(moon.x, 0.62, moon.z));
	float l = smoothstep(0.10, 1.0, dot(n, to) * 0.5 + 0.5);
	float open = smoothstep(0.10, 0.72, h);
	vec3 low = shade * 0.80;
	vec3 mid = mix(shade, bright, 0.42);
	vec3 c = mix(low, mid, open);
	c = mix(c, bright, smoothstep(0.42, 0.95, l) * (0.25 + 0.75 * open));
	c = mix(c, warm, smoothstep(0.72, 1.0, l) * smoothstep(0.45, 0.95, h) * 0.55);
	// The edge of a head is thin: the light behind it comes through.
	c = mix(c, mid * 1.12, pow(1.0 - clamp(dot(n, -look), 0.0, 1.0), 3.0) * 0.45);
	c *= mix(0.86, 1.04, bank);
	if (over > 0.0) {
		vec3 m1 = texture(folds, wp.xz / 104.0 + vec2(TIME * 0.0006, TIME * 0.0003), 0.8).rgb;
		vec3 m2 = texture(folds, vec2(-wp.z, wp.x) / 61.0 + vec2(-TIME * 0.0005, TIME * 0.0008), 1.2).rgb;
		float body = m1.r * 0.60 + m2.r * 0.26 + m2.g * 0.14;
		float side = m1.b * 0.7 + m2.b * 0.3;
		vec3 f = mix(shade * 0.92, mid, smoothstep(0.16, 0.50, body));
		f = mix(f, bright, smoothstep(0.42, 0.86, body) * (0.45 + 0.55 * smoothstep(0.30, 0.70, side)));
		f = mix(f, warm, smoothstep(0.66, 0.98, body) * smoothstep(0.45, 0.80, side) * 0.6);
		c = mix(c, f, over * 0.86);
	}
	if (lamps > 0.5) {
		vec2 q = wp.xz / 68.0 + 0.5;
		vec3 w = textureLod(lamp_light, clamp(q, 0.002, 0.998) * 0.5, 2.0).rgb;
		w = w * w * 4.0;
		c += vec3(1.0, 0.62, 0.42) * max(0.0, w.r - w.b * 0.62) * 0.4 * (0.3 + p1.b) * step(abs(q.x - 0.5), 0.5) * step(abs(q.y - 0.5), 0.5);
	}
	// Round the foot of a wall or tower the clouds take the colour the stone fades into,
	// so the stone sinks into them with no cut edge.
	// (At the very edge of a wall the picture of the shore is about half white.)
	// It keeps the light and shade of its folds, or it would lie there like flat milk.
	float by = smoothstep(0.02, 0.50, stone_near(wp.xz));
	float fold = clamp(dot(c, vec3(1.0)) / dot(mid, vec3(1.0)), 0.55, 2.0);
	vec3 near_stone = mix(foot, warm, 0.30 * smoothstep(1.0, 1.9, fold)) * mix(1.0, fold, mix(0.70, 0.22, by));
	c = mix(c, near_stone, by);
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
	var n := 168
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
	m.set_shader_parameter("foot", Look.colour("cloud_foot", "#6f68b8"))
	m.set_shader_parameter("warm", Look.colour("cloud_warm", "#f4e2f0"))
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
