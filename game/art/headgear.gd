class_name Headgear
extends RefCounted
## The eight headgears of the approved video, built from Godot's basic shapes
## (REQ-KARMA-04; TECHNICAL_DESIGN.md 3.2). Shapes, sizes and colours are the sample's
## (prototypes/dungeon_walkthrough/index.html lines 297-327, function headgear), so
## the game matches the video (owner, 2026-12-05: "Yes, match the video"). The
## shapes follow the traditional comparisons; they are sample designs for the
## teachers to check (COMBAT_DRAFT.md section 5).


static func _m(colour: String, metal: float = 0.0, rough: float = 0.6) -> StandardMaterial3D:
	return Shapes.mat(Color(colour), rough, metal)


## A dome: the top half of a ball, flat side down.
static func _dome(r: float, m: Material, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r
	s.is_hemisphere = true
	s.radial_segments = 18
	s.rings = 6
	return Shapes.mesh(s, m, pos)


## A ring lying flat (the sample's TorusGeometry turned flat): R round, r thick.
static func _ring(big: float, thick: float, m: Material, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	return Shapes.torus(big - thick, big + thick, m, pos)


## A ring standing up, facing forward (the sample's TorusGeometry as made).
static func _hoop(big: float, thick: float, m: Material, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var r := _ring(big, thick, m, pos)
	r.rotation.x = PI * 0.5
	return r


static func _cone(r: float, h: float, m: Material, pos: Vector3 = Vector3.ZERO, sides: int = 16) -> MeshInstance3D:
	return Shapes.cylinder(0.0, r, h, m, pos, sides)


static func make(karma: String, _karma_colour: Color) -> Node3D:
	var g := Node3D.new()
	match karma:
		"Jnanavaraniya":
			# A cloth wrap, like the cloth tied over the eyes.
			var cloth := _m("#f4efe2")
			var band := _m("#b9c6ff")
			var d := _dome(0.55, cloth)
			d.scale.y = 0.7
			g.add_child(d)
			g.add_child(_ring(0.55, 0.1, band, Vector3(0, 0.07, 0)))
			g.add_child(Shapes.ball(0.13, band, Vector3(0.6, 0.1, 0)))
			var tail := Shapes.box(Vector3(0.16, 0.5, 0.06), band, Vector3(0.68, -0.14, 0))
			tail.rotation.z = 0.3
			g.add_child(tail)
		"Darshanavaraniya":
			# A gatekeeper's helmet.
			var iron := _m("#9aa3b5", 0.7, 0.3)
			g.add_child(_dome(0.56, iron))
			g.add_child(_ring(0.56, 0.06, iron, Vector3(0, 0.04, 0)))
			g.add_child(Shapes.box(Vector3(0.1, 0.34, 0.9), _m("#d23b3b"), Vector3(0, 0.6, 0)))
		"Mohaniya":
			# A crooked, dizzy cap, like wine that confuses.
			var cap := _cone(0.42, 0.95, _m("#7a2fb5"), Vector3(0.1, 0.47, 0))
			cap.rotation.z = -0.35
			g.add_child(cap)
			g.add_child(Shapes.ball(0.13, _m("#ffd23f"), Vector3(0.27, 0.93, 0)))
			g.add_child(_ring(0.44, 0.08, _m("#ffd23f"), Vector3(0, 0.05, 0)))
		"Vedaniya":
			# A sword blade with honey on it.
			var steel := _m("#dfe6f0", 0.8, 0.25)
			var honey := _m("#f0a81e", 0.0, 0.25)
			g.add_child(Shapes.cylinder(0.3, 0.36, 0.14, _m("#e9c46a", 0.5), Vector3(0, 0.07, 0)))
			g.add_child(Shapes.box(Vector3(0.2, 0.7, 0.05), steel, Vector3(0, 0.49, 0)))
			var tip := _cone(0.142, 0.24, steel, Vector3(0, 0.96, 0), 4)
			tip.rotation.y = PI / 4.0
			tip.scale.z = 0.25
			g.add_child(tip)
			g.add_child(Shapes.ball(0.1, honey, Vector3(0.09, 0.66, 0.04)))
			g.add_child(Shapes.ball(0.075, honey, Vector3(-0.08, 0.42, 0.04)))
			g.add_child(Shapes.ball(0.06, honey, Vector3(0.1, 0.3, 0.04)))
		"Antaraya":
			# A treasurer's locked box.
			var gold := _m("#e9c46a", 0.6, 0.35)
			g.add_child(Shapes.box(Vector3(0.9, 0.42, 0.62), _m("#7a4a22"), Vector3(0, 0.21, 0)))
			g.add_child(Shapes.box(Vector3(0.94, 0.16, 0.66), _m("#8f5a2c"), Vector3(0, 0.5, 0)))
			for x in [-0.28, 0.28]:
				g.add_child(Shapes.box(Vector3(0.1, 0.6, 0.68), gold, Vector3(x, 0.3, 0)))
			g.add_child(Shapes.box(Vector3(0.18, 0.22, 0.08), gold, Vector3(0, 0.36, 0.33)))
		"Ayu":
			# Iron shackle rings.
			var iron := _m("#4a4f5c", 0.7, 0.35)
			g.add_child(Shapes.cylinder(0.22, 0.28, 0.14, iron, Vector3(0, 0.07, 0), 12))
			g.add_child(_hoop(0.3, 0.085, iron, Vector3(0, 0.5, 0)))
			var r2 := _hoop(0.2, 0.07, iron, Vector3(0, 0.98, 0))
			r2.rotation.y = PI * 0.5
			g.add_child(r2)
		"Nama":
			# A painter's cap with a brush.
			var felt := _m("#22252e")
			var cap := Shapes.ball(0.6, felt, Vector3(0.06, 0.16, 0), Vector3(1, 0.36, 1))
			cap.rotation.z = -0.15
			g.add_child(cap)
			g.add_child(Shapes.cylinder(0.04, 0.04, 0.14, felt, Vector3(0.06, 0.4, 0), 8))
			var brush := Shapes.cylinder(0.035, 0.035, 0.7, _m("#c9a36a"), Vector3(-0.45, 0.5, 0), 8)
			brush.rotation.z = 0.5
			g.add_child(brush)
			g.add_child(Shapes.ball(0.09, _m("#ff4f6d"), Vector3(-0.62, 0.81, 0)))
		"Gotra":
			# A potter's clay pot.
			g.add_child(Shapes.ball(0.46, _m("#b5562b"), Vector3(0, 0.36, 0), Vector3(1, 0.85, 1)))
			g.add_child(_ring(0.3, 0.07, _m("#c96a3a"), Vector3(0, 0.74, 0)))
			g.add_child(Shapes.cylinder(0.26, 0.26, 0.02, _m("#3a1a0c"), Vector3(0, 0.75, 0)))
	return g
