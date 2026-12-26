class_name Look
extends RefCounted
## Look C lives in the lights and materials (DEC-040; TECHNICAL_DESIGN.md 3.3, 8.5).
## level: 0 High, 1 Middle, 2 Low. The game starts at High and steps down by itself
## when it runs slowly (REQ-PERF-03); only looks change between levels.

static var level := 0


## The look of the approved video (data/palette.json "look"; DEC-090). sky: a
## background colour for a special view; the dungeon itself uses the video's.
static func environment(sky: Color = Color(0, 0, 0, 0)) -> Environment:
	var L: Dictionary = Game.tables().palette.get("look", {})
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = sky if sky.a > 0.0 else Color(String(L.get("background", "#0d1020")))
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(String(L.get("ambient_colour", "#c9b8e6")))
	e.ambient_light_energy = float(L.get("ambient_energy", 0.2))
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = float(L.get("exposure", 0.88))
	e.glow_enabled = level == 0
	e.glow_intensity = float(L.get("glow_intensity", 0.5))
	e.glow_bloom = 0.0
	e.glow_hdr_threshold = float(L.get("glow_threshold", 1.0))
	e.fog_enabled = true
	e.fog_light_color = Color(String(L.get("fog_colour", "#2a1f5a")))
	e.fog_density = float(L.get("fog_density", 0.004))
	# Look C: the colour grade the owner chose, applied after the light (2026-11-25).
	e.adjustment_enabled = true
	e.adjustment_brightness = float(L.get("grade_brightness", 1.22))
	e.adjustment_contrast = float(L.get("grade_contrast", 1.12))
	e.adjustment_saturation = float(L.get("grade_saturation", 1.4))
	return e


## The dungeon's own: its soft light and moonlight are in the light worked out
## beforehand (tools/art_gen/bake_light.py), so nothing is added here.
static func dungeon_environment() -> Environment:
	var e := environment()
	e.ambient_light_color = Color.BLACK
	e.ambient_light_energy = 0.0
	filmic(e)
	return e


## The film-like curve used everywhere: lanterns stay warm and reds stay red, where the
## sample's curve turned both into flat white and orange (Claude's choice, 2026-12-26,
## compared side by side in pictures).
static func filmic(e: Environment, exposure_key: String = "dungeon_exposure") -> void:
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = number(exposure_key, 1.3)
	e.adjustment_brightness = 1.0
	e.adjustment_contrast = number("dungeon_contrast", 1.02)
	e.adjustment_saturation = number("dungeon_saturation", 1.08)


static func sun() -> DirectionalLight3D:
	var L: Dictionary = Game.tables().palette.get("look", {})
	var s := DirectionalLight3D.new()
	s.rotation_degrees = Vector3(float(L.get("sun_pitch", -55.6)), float(L.get("sun_yaw", 43.0)), 0)
	s.light_color = Color(String(L.get("sun_colour", "#ffe6bf")))
	s.light_energy = float(L.get("sun_energy", 0.35))
	s.shadow_enabled = level < 2
	return s


## A lamp light from the look data: "hall_light", "room_light" or "follow_light".
static func omni(kind: String) -> OmniLight3D:
	var d: Dictionary = Game.tables().palette.get("look", {}).get(kind, {})
	var l := OmniLight3D.new()
	l.light_color = Color(String(d.get("colour", "#fff0d0")))
	l.light_energy = float(d.get("energy", 3.0))
	l.omni_range = float(d.get("range", 12.0))
	l.omni_attenuation = float(d.get("falloff", 1.4))
	return l


static func colour(key: String, fallback: String = "#ffffff") -> Color:
	return Color(String(Game.tables().palette.get("look", {}).get(key, fallback)))


static func number(key: String, fallback: float) -> float:
	return float(Game.tables().palette.get("look", {}).get(key, fallback))


## Applies the level to a whole scene: glow, shadows, lamp lights, mist and the
## size of the 3D picture (TECHNICAL_DESIGN.md 8.5). Rules, sizes, speeds and words
## never change. Lamp lights that show a lit lamp keep their glowing bowl.
static func apply(root: Node) -> void:
	_apply(root)
	var vp := root.get_viewport()
	if vp != null:
		vp.scaling_3d_scale = 0.75 if level >= 2 else 1.0
		# Smooth edges at High only (TECHNICAL_DESIGN.md 8.5).
		vp.msaa_3d = Viewport.MSAA_4X if level == 0 else Viewport.MSAA_DISABLED


static func _apply(node: Node) -> void:
	# The first values are kept on the node, so a level can be raised again later
	# (the speed watch steps back up; wide test, 9 Dec).
	if node is WorldEnvironment:
		var e := (node as WorldEnvironment).environment
		if e != null:
			if not node.has_meta("fog0"):
				node.set_meta("fog0", e.fog_density)
			e.glow_enabled = level == 0
			e.fog_density = minf(float(node.get_meta("fog0")), 0.004) * (0.5 if level >= 2 else 1.0)
	elif node is MultiMeshInstance3D and node.has_meta("motes"):
		var many := int(node.get_meta("motes"))
		(node as MultiMeshInstance3D).multimesh.visible_instance_count = many if level == 0 else int(many / 3.0)
	elif node is DirectionalLight3D:
		(node as DirectionalLight3D).shadow_enabled = level < 2
	elif node is OmniLight3D and node.has_meta("lamp"):
		var o := node as OmniLight3D
		if not o.has_meta("energy0"):
			o.set_meta("energy0", o.light_energy)
		o.light_energy = 0.0 if level >= 2 else float(o.get_meta("energy0"))
	for c in node.get_children():
		_apply(c)
