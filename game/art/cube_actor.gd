class_name CubeActor
extends Node3D
## A cute cube made in code: the child's cube or a karma cube (TECHNICAL_DESIGN.md
## 3.2; REQ-KARMA-01, -03, -04). Sizes from the samples: a rounded box 1.7 x 1.45 x
## 1.6 scaled 0.72 (prototypes/dungeon_walkthrough/index.html line 329).

const BODY := Vector3(1.7, 1.45, 1.6)
const SCALE := 0.72
## The cubes in the dungeon (walking, on a bridge, at a fight door) are smaller:
## tuning.json cube_world_scale (owner, 2026-12-22: "about 2/3 size"). The fight
## screen, the move cards and the puzzle rooms keep their own sizes.
static var _world_size := 0.0

var colour := Color("#6fb8ff")
var karma := ""
var body: MeshInstance3D
var body_mat: StandardMaterial3D
var face: MeshInstance3D
var face_mat: StandardMaterial3D
var face_kind := "p"            # p: the child's cube; k: a karma cube; kd: a dark karma cube
var pivot := Node3D.new()      # squash and stretch happen here, the root keeps its place
var glow_light: OmniLight3D
var size := SCALE              # the pivot's scale: SCALE, or world_size() in the dungeon


static func make(cube_colour: Color, karma_name: String = "", cube_size: float = SCALE) -> CubeActor:
	var c := CubeActor.new()
	c.colour = cube_colour
	c.karma = karma_name
	c.size = cube_size
	c.build()
	return c


## The size of the dungeon's cubes, from tuning.json (SCALE if it is missing).
static func world_size() -> float:
	if _world_size <= 0.0:
		var tuning = DataLoader.read_json("res://data/tuning.json")
		_world_size = SCALE
		if tuning is Dictionary and tuning.has("cube_world_scale"):
			_world_size = float(tuning["cube_world_scale"].get("value", SCALE))
	return _world_size


func build() -> void:
	add_child(pivot)
	pivot.scale = Vector3.ONE * size
	# A little of the cube's own colour is always lit, so it keeps its colour from every
	# side and under every lamp: before, the coral cube looked dark brown from behind
	# and cream under a room lamp (owner's list, 9 Dec, "i_cubecol"). Rougher, so a
	# lamp's shine no longer turns its top white.
	body_mat = Shapes.mat(colour, Look.number("cube_rough", 0.4))
	body_mat.emission = colour * Look.number("cube_self_light", 0.0)
	body = Shapes.mesh(Shapes.rounded_box(BODY, 0.36), body_mat, Vector3(0, 0.86, 0))
	pivot.add_child(body)
	var dark := colour.get_luminance() < 0.25
	if karma != "":
		face_kind = "kd" if dark else "k"
		if dark:
			# Dark karma cubes keep a light outline and a light face (REQ-KARMA-03).
			var outline_mat := Shapes.unshaded(Color("#e6e9ff"))
			outline_mat.cull_mode = BaseMaterial3D.CULL_FRONT
			var shell := Shapes.mesh(Shapes.rounded_box(BODY * 1.04, 0.38), outline_mat, Vector3(0, 0.86, 0))
			pivot.add_child(shell)
	# The face is a drawn picture on the front, as in the video (sample lines 273-334;
	# tools/art_gen/make_textures.py draws it).
	var q := QuadMesh.new()
	q.size = Vector2(1.3, 1.3)
	face_mat = StandardMaterial3D.new()
	face_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	face_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	face_mat.albedo_texture = Shapes.picture_texture("face_%s_open" % face_kind)
	face = Shapes.mesh(q, face_mat, Vector3(0, 0.78, BODY.z * 0.5 + 0.012))
	pivot.add_child(face)
	var limb := Shapes.mat(colour.darkened(0.25), 0.5)
	for sx in [-1.0, 1.0]:
		pivot.add_child(Shapes.ball(0.25, limb, Vector3(sx * 0.44, 0.14, 0.32), Vector3(1, 0.62, 1.3)))
	if karma == "":
		var leaf := Shapes.mat(Color("#58c15a"), 0.5)
		pivot.add_child(Shapes.cylinder(0.035, 0.05, 0.36, leaf, Vector3(0, 1.76, 0), 8))
		for sx in [-1.0, 1.0]:
			var lf := Shapes.ball(0.22, leaf, Vector3(sx * 0.2, 1.98, 0), Vector3(1, 0.3, 0.6))
			lf.rotation.z = sx * 0.5
			pivot.add_child(lf)
	else:
		var hg := Headgear.make(karma, colour)
		hg.position.y = 1.56
		pivot.add_child(hg)


## "open", "calm" (eyes shut softly) or "ouch" (the child's cube only, Combat §2).
func set_face(kind: String) -> void:
	if karma != "" and kind == "ouch":
		kind = "open"
	if kind != "calm" and kind != "ouch":
		kind = "open"
	face_mat.albedo_texture = Shapes.picture_texture("face_%s_%s" % [face_kind, kind])


func squash(amount: float) -> void:
	pivot.scale = Vector3(size * (1.0 + amount * 0.5), size * (1.0 - amount), size * (1.0 + amount * 0.5))


## The soft glow of Kevalgyan (REQ-KEV-03) or of a boosted move.
func set_glow(on: bool, glow_colour: Color = Color("#ffe9a8"), strength: float = 0.6) -> void:
	# Off is the cube's own soft light, not switched off (one shared drawing program:
	# Shapes.mat).
	body_mat.emission = glow_colour if on else colour * Look.number("cube_self_light", 0.0)
	body_mat.emission_energy_multiplier = strength if on else 1.0
	if on and glow_light == null:
		glow_light = OmniLight3D.new()
		glow_light.omni_range = 3.0
		glow_light.light_energy = 0.8
		glow_light.position = Vector3(0, 1.0, 0)
		add_child(glow_light)
	if glow_light != null:
		glow_light.visible = on
		glow_light.light_color = glow_colour
