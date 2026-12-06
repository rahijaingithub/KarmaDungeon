class_name CubeActor
extends Node3D
## A cute cube made in code: the child's cube or a karma cube (TECHNICAL_DESIGN.md
## 3.2; REQ-KARMA-01, -03, -04). Sizes from the samples: a rounded box 1.7 x 1.45 x
## 1.6 scaled 0.72 (prototypes/dungeon_walkthrough/index.html line 329).

const BODY := Vector3(1.7, 1.45, 1.6)
const SCALE := 0.72

var colour := Color("#6fb8ff")
var karma := ""
var body: MeshInstance3D
var body_mat: StandardMaterial3D
var face := Node3D.new()
var eyes: Array[MeshInstance3D] = []
var mouth: MeshInstance3D
var pivot := Node3D.new()      # squash and stretch happen here, the root keeps its place
var glow_light: OmniLight3D
var ink := Color("#3b2507")


static func make(cube_colour: Color, karma_name: String = "") -> CubeActor:
	var c := CubeActor.new()
	c.colour = cube_colour
	c.karma = karma_name
	c.build()
	return c


func build() -> void:
	add_child(pivot)
	pivot.scale = Vector3.ONE * SCALE
	body_mat = Shapes.mat(colour, 0.38)
	body = Shapes.mesh(Shapes.rounded_box(BODY, 0.36), body_mat, Vector3(0, 0.86, 0))
	pivot.add_child(body)
	var dark := colour.get_luminance() < 0.25
	if karma != "":
		# Dark karma cubes keep a light outline and a light face (REQ-KARMA-03).
		var line_col := Color("#e6e9ff") if dark else colour.darkened(0.5)
		var outline_mat := Shapes.unshaded(line_col)
		outline_mat.cull_mode = BaseMaterial3D.CULL_FRONT
		var shell := Shapes.mesh(Shapes.rounded_box(BODY * 1.06, 0.4), outline_mat, Vector3(0, 0.86, 0))
		pivot.add_child(shell)
		ink = Color("#e6e9ff") if dark else Color("#0e1c44")
	pivot.add_child(face)
	face.position = Vector3(0, 0.8, BODY.z * 0.5 + 0.005)
	var eye_mat := Shapes.unshaded(ink)
	for sx in [-1.0, 1.0]:
		var e := Shapes.ball(0.11, eye_mat, Vector3(sx * 0.3, 0.08, 0), Vector3(1, 1.25, 0.35))
		face.add_child(e)
		eyes.append(e)
	mouth = Shapes.torus(0.07, 0.1, eye_mat, Vector3(0, -0.2, 0))
	mouth.rotation_degrees = Vector3(90, 0, 0)
	mouth.scale = Vector3(1.0, 0.25, 0.55)
	face.add_child(mouth)
	var cheek := Shapes.unshaded(Color(1, 0.45, 0.4, 0.55))
	for sx in [-1.0, 1.0]:
		face.add_child(Shapes.ball(0.1, cheek, Vector3(sx * 0.5, -0.12, 0), Vector3(1, 0.6, 0.2)))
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
	for e in eyes:
		match kind:
			"calm":
				e.scale = Vector3(1.2, 0.3, 0.35)
			"ouch":
				e.scale = Vector3(1.3, 0.45, 0.35)
			_:
				e.scale = Vector3(1, 1.25, 0.35)
	mouth.scale = Vector3(1.0, 0.25, 0.55) if kind != "ouch" else Vector3(0.7, 0.7, 0.55)


func squash(amount: float) -> void:
	pivot.scale = Vector3(SCALE * (1.0 + amount * 0.5), SCALE * (1.0 - amount), SCALE * (1.0 + amount * 0.5))


## The soft glow of Kevalgyan (REQ-KEV-03) or of a boosted move.
func set_glow(on: bool, glow_colour: Color = Color("#ffe9a8"), strength: float = 0.6) -> void:
	# Off is black, not switched off (one shared drawing program: Shapes.mat).
	body_mat.emission = glow_colour if on else Color.BLACK
	body_mat.emission_energy_multiplier = strength
	if on and glow_light == null:
		glow_light = OmniLight3D.new()
		glow_light.omni_range = 3.0
		glow_light.light_energy = 0.8
		glow_light.position = Vector3(0, 1.0, 0)
		add_child(glow_light)
	if glow_light != null:
		glow_light.visible = on
		glow_light.light_color = glow_colour
