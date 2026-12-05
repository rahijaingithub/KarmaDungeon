class_name Look
extends RefCounted
## Look C lives in the lights and materials (DEC-040; TECHNICAL_DESIGN.md 3.3, 8.5).
## level: 0 High, 1 Middle, 2 Low. The game starts at High and steps down by itself
## when it runs slowly (REQ-PERF-03); only looks change between levels.

static var level := 0


static func environment(sky: Color = Color("#2a2350")) -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#b9a8f0")
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.0
	e.glow_enabled = level == 0
	e.glow_intensity = 0.45
	e.glow_bloom = 0.02
	e.glow_hdr_threshold = 1.2
	e.fog_enabled = true
	e.fog_light_color = Color("#6a58c8")
	e.fog_density = 0.004
	e.adjustment_enabled = true
	e.adjustment_brightness = 1.0
	e.adjustment_saturation = 1.18
	e.adjustment_contrast = 1.02
	return e


static func sun() -> DirectionalLight3D:
	var s := DirectionalLight3D.new()
	s.rotation_degrees = Vector3(-55, -35, 0)
	s.light_color = Color("#fff1dc")
	s.light_energy = 0.4
	s.shadow_enabled = level < 2
	return s
