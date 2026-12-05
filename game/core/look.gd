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
	e.ambient_light_energy = 0.55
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


## Applies the level to a whole scene: glow, shadows, lamp lights, mist and the
## size of the 3D picture (TECHNICAL_DESIGN.md 8.5). Rules, sizes, speeds and words
## never change. Lamp lights that show a lit lamp keep their glowing bowl.
static func apply(root: Node) -> void:
	_apply(root)
	var vp := root.get_viewport()
	if vp != null:
		vp.scaling_3d_scale = 0.75 if level >= 2 else 1.0


static func _apply(node: Node) -> void:
	if node is WorldEnvironment:
		var e := (node as WorldEnvironment).environment
		if e != null:
			e.glow_enabled = level == 0
			e.fog_density = minf(e.fog_density, 0.004) * (0.5 if level >= 2 else 1.0)
	elif node is DirectionalLight3D:
		(node as DirectionalLight3D).shadow_enabled = level < 2
	elif node is OmniLight3D and level >= 2 and node.has_meta("lamp"):
		(node as OmniLight3D).light_energy = 0.0
	for c in node.get_children():
		_apply(c)
