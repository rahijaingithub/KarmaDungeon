class_name Paint
extends ShaderMaterial
## The one surface every lit thing in the game is made of: stone, wood, cloth, the
## cubes. It has the names of Godot's own material (albedo_color, emission, ...) so the
## game code reads the same, and it adds what that one lacks on the web:
##  - relief and dark joints from a "<picture>_n" picture (tools/art_gen/make_surfaces.py);
##  - the dungeon's lantern light, worked out beforehand and kept as pictures
##    (tools/art_gen/bake_light.py), so sixty lanterns cost the computer no more than one;
##  - walls that sink softly into the sea of clouds.
## Why one surface: the browser builds a drawing program for each kind, about 2 seconds
## each the first time (W-01), so there is one kind, and one more for see-through.

enum Map { NONE, WORLD, MESH, OBJECT, QUARTER }

## Set while things are made that stand in the dungeon, so they take its lantern light.
static var in_dungeon := false
static var _solid: Shader
static var _clear: Shader

const CODE := """
shader_type spatial;
render_mode specular_disabled%s;

uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief : filter_linear_mipmap_anisotropic, repeat_enable, hint_normal;
uniform sampler2D lamp_light : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D lamp_way : filter_linear, repeat_disable, hint_default_black;
uniform int mapping = 0;
uniform vec2 repeat = vec2(1.0);
uniform vec2 shift = vec2(0.0);
uniform float bumps = 1.0;
uniform vec3 glow : source_color = vec3(0.0);
uniform float glow_energy = 1.0;
uniform float glow_by_picture = 0.0;
uniform float rough = 0.6;
uniform float metal = 0.0;
uniform float baked = 0.0;
uniform float moss = 0.0;
uniform float rim = 0.0;
uniform float foot = 0.0;
uniform float soft = 0.25;
uniform float sinks = 0.0;
uniform vec3 mist : source_color = vec3(0.36, 0.33, 0.66);

varying vec3 wp;
varying vec3 wn;
varying vec3 op;
varying vec3 on;

void vertex() {
	op = VERTEX;
	on = NORMAL;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

// The light of the lanterns at a place: four layers from floor to ceiling, side by side
// in one picture (tools/art_gen/bake_light.py).
vec4 layer(sampler2D s, vec2 q, float i) {
	vec2 c = vec2(mod(i, 2.0), floor(i * 0.5));
	return textureLod(s, (clamp(q, 0.002, 0.998) + c) * 0.5, 0.0);
}

void lantern(vec3 p, vec3 n, out vec3 lit, out vec3 way) {
	vec2 q = p.xz / 68.0 + 0.5;
	float y = clamp(p.y, 0.0, 4.09);
	float i = y < 0.7 ? 0.0 : (y < 2.2 ? 1.0 : 2.0);
	float f = y < 0.7 ? y / 0.7 : (y < 2.2 ? (y - 0.7) / 1.5 : (y - 2.2) / 1.9);
	vec3 a = mix(layer(lamp_light, q, i).rgb, layer(lamp_light, q, i + 1.0).rgb, f);
	vec3 d = mix(layer(lamp_way, q, i).rgb, layer(lamp_way, q, i + 1.0).rgb, f);
	lit = a * a * 4.0;
	way = d * 2.0 - 1.0;
	// Tops of roofs and walls lie in the moonlight, not in the light under them.
	float top = smoothstep(4.02, 4.2, p.y) * step(p.y > 4.24 ? 0.3 : 0.92, n.y);     // not the sloping edge of a pillar's cap indoors
	lit = mix(lit, vec3(0.46, 0.43, 0.60), top);
	way = mix(way, vec3(-0.5, 0.65, -0.5), top);
}

void fragment() {
	vec3 n = normalize(wn);
	vec3 g = n;
	vec4 pic = vec4(1.0);
	float open = 1.0;
	if (mapping > 0) {
		vec2 uv;
		vec3 tx;
		vec3 ty;
		if (mapping == 2) {
			uv = UV * repeat + shift;
			vec3 dx = dFdx(wp);
			vec3 dy = dFdy(wp);
			vec2 ux = dFdx(UV);
			vec2 uy = dFdy(UV);
			tx = normalize(dx * uy.y - dy * ux.y + vec3(1e-6)) * sign(ux.x * uy.y - uy.x * ux.y + 1e-9);
			ty = normalize(cross(n, tx));
			ty *= sign(dot(ty, -(dy * ux.x - dx * uy.x)) * sign(ux.x * uy.y - uy.x * ux.y + 1e-9) + 1e-9);
		} else {
			vec3 p = mapping == 1 ? wp : op;
			vec3 f = abs(mapping == 1 ? n : on);
			mat3 turn = mapping == 1 ? mat3(1.0) : mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
			if (mapping == 4) {
				// Kept half a dot (as big as a dot is here) off the edge, where the picture
				// would run over into its far side and draw a thin cross on the floor.
				uv = max(abs(p.xz) * repeat, fwidth(p.xz) * repeat + 0.0005);
				tx = turn[0] * sign(p.x);
				ty = -turn[2] * sign(p.z);
			} else if (f.y > max(f.x, f.z)) {
				uv = p.xz * repeat + shift;
				tx = turn[0];
				ty = -turn[2];
			} else if (f.x > f.z) {
				uv = vec2(p.z, -p.y) * repeat + shift;
				tx = turn[2];
				ty = turn[1];
			} else {
				uv = vec2(p.x, -p.y) * repeat + shift;
				tx = turn[0];
				ty = turn[1];
			}
		}
		pic = texture(picture, uv);
		vec3 r = texture(relief, uv).rgb;
		open = mix(1.0, r.b, 0.7 * min(1.0, bumps));
		vec2 s = (r.rg * 2.0 - 1.0) * bumps;
		n = normalize(n + tx * s.x + ty * s.y);
	}
	// A see-through spot in a picture is not tinted (the white dots of a mushroom).
	vec3 col = mix(pic.rgb, tint.rgb * pic.rgb, pic.a);
	if (moss > 0.0) {
		float up = wp.y + (pic.g - 0.6) * 0.5 + (open - 0.7) * 0.35;
		float m = moss * smoothstep(0.62, 0.05, up) * smoothstep(-0.7, 0.0, wp.y);
		col = mix(col, vec3(0.16, 0.30, 0.13) * (0.55 + pic.g * 0.7), m * 0.85);
	}
	col *= mix(1.0, smoothstep(-1.15, 0.45, op.y), foot);
	vec3 seen = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 shine = vec3(0.0);
	vec3 light = vec3(0.0);
	if (baked > 0.5) {
		vec3 way;
		lantern(wp + g * 0.14, g, light, way);
		float k = 0.5 + 0.5 * dot(n, way);
		light *= 0.34 + k * k * 1.25;
		vec3 h = normalize(way + seen * 0.999);
		float e = mix(70.0, 6.0, rough);
		shine = light * pow(max(dot(n, h), 0.0), e) * (1.0 - rough) * 0.9;
		light *= open;
		float edge = pow(1.0 - clamp(dot(n, seen), 0.0, 1.0), 3.0);
		light += light * edge * rim;
	}
	ALBEDO = col * (1.0 - metal * 0.35);
	AO = open;
	ROUGHNESS = rough;
	METALLIC = 0.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec3 own = glow * glow_energy * mix(vec3(1.0), pic.rgb, glow_by_picture);
	vec3 e = col * light + shine * mix(vec3(1.0), col * 2.0, metal) + own;
	if (baked + sinks > 0.5) {
		// Below the floors, everything fades into the clouds.
		float k = 1.0 - smoothstep(-3.7, -0.9, wp.y);
		e = mix(e, mist, k);
		ALBEDO *= 1.0 - k;
	}
	EMISSION = e;
%s
}

void light() {
	float d = dot(NORMAL, LIGHT);
	float w = clamp((d + soft) / (1.0 + soft), 0.0, 1.0);
	DIFFUSE_LIGHT += w * w * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float s = pow(max(dot(NORMAL, h), 0.0), mix(90.0, 7.0, ROUGHNESS)) * (1.0 - ROUGHNESS);
	SPECULAR_LIGHT += s * step(0.0, d) * ATTENUATION * LIGHT_COLOR / PI * 0.55;
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	DIFFUSE_LIGHT += edge * rim * 0.35 * ATTENUATION * LIGHT_COLOR / PI;
}
"""

var albedo_color := Color.WHITE:
	set(v):
		albedo_color = v
		set_shader_parameter("tint", v)
var albedo_texture: Texture2D:
	set(v):
		albedo_texture = v
		set_shader_parameter("picture", v)
		if v != null and mapping == Map.NONE:
			mapping = Map.OBJECT
var roughness := 0.6:
	set(v):
		roughness = v
		set_shader_parameter("rough", v)
var metallic := 0.0:
	set(v):
		metallic = v
		set_shader_parameter("metal", v)
var emission := Color.BLACK:
	set(v):
		emission = v
		set_shader_parameter("glow", v)
var emission_energy_multiplier := 1.0:
	set(v):
		emission_energy_multiplier = v
		set_shader_parameter("glow_energy", v)
var emission_enabled := true
var uv1_scale := Vector3.ONE:
	set(v):
		uv1_scale = v
		set_shader_parameter("repeat", Vector2(v.x, v.y))
var mapping := Map.NONE:
	set(v):
		mapping = v
		set_shader_parameter("mapping", v)
var transparency := BaseMaterial3D.TRANSPARENCY_DISABLED:
	set(v):
		transparency = v
		shader = _solid if v == BaseMaterial3D.TRANSPARENCY_DISABLED else _clear


func _init() -> void:
	if _solid == null:
		_solid = Shader.new()
		_solid.code = CODE % ["", ""]
		_clear = Shader.new()
		_clear.code = CODE % ["", "	ALPHA = tint.a;"]
	shader = _solid
	set_shader_parameter("mist", Look.colour("cloud_foot", "#6f68b8"))
	if in_dungeon:
		take_lantern_light()


## Lit by the dungeon's lanterns wherever it stands in it.
func take_lantern_light() -> void:
	set_shader_parameter("baked", 1.0)
	set_shader_parameter("lamp_light", Shapes.picture_texture("light"))
	set_shader_parameter("lamp_way", Shapes.picture_texture("light_way"))


func with(name: String, value: Variant) -> Paint:
	set_shader_parameter(name, value)
	return self
