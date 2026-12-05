class_name Headgear
extends RefCounted
## The eight headgears, built from Godot's basic shapes (TECHNICAL_DESIGN.md 3.2;
## REQ-KARMA-04). The designs are Claude's, from the traditional comparisons, and have
## not been approved one by one (COMBAT_DRAFT.md section 5).


static func make(karma: String, karma_colour: Color) -> Node3D:
	var g := Node3D.new()
	var accent := karma_colour.lightened(0.35)
	match karma:
		"Jnanavaraniya":
			# Cloth over the eyes: a soft band round the head with a knot at the back.
			var cloth := Shapes.mat(Color("#dfe6ff"), 0.9)
			var band := Shapes.box(Vector3(1.78, 0.26, 1.68), cloth, Vector3(0, -0.62, 0))
			g.add_child(band)
			g.add_child(Shapes.ball(0.16, cloth, Vector3(0, -0.6, -0.86)))
			for sx in [-1.0, 1.0]:
				var tail := Shapes.box(Vector3(0.12, 0.38, 0.06), cloth, Vector3(sx * 0.12, -0.82, -0.9))
				tail.rotation.z = sx * 0.3
				g.add_child(tail)
		"Darshanavaraniya":
			# Gatekeeper: a guard's cap with a brim and a little key.
			var cap := Shapes.mat(Color("#3b4152"), 0.6)
			g.add_child(Shapes.cylinder(0.5, 0.56, 0.42, cap, Vector3(0, 0.2, 0)))
			var brim := Shapes.box(Vector3(0.9, 0.06, 0.4), cap, Vector3(0, 0.02, 0.55))
			g.add_child(brim)
			g.add_child(Shapes.box(Vector3(1.0, 0.1, 0.1), Shapes.mat(Color("#e9c46a"), 0.3, 0.6), Vector3(0, 0.08, 0.36)))
			var key := Shapes.torus(0.05, 0.11, Shapes.mat(Color("#e9c46a"), 0.3, 0.7), Vector3(0.62, 0.3, 0))
			key.rotation_degrees = Vector3(0, 0, 90)
			g.add_child(key)
		"Mohaniya":
			# Wine: a small goblet that tips to one side.
			var glass := Shapes.mat(Color("#c9325a"), 0.25)
			var cup := Shapes.cylinder(0.26, 0.12, 0.34, glass, Vector3(0.1, 0.42, 0))
			cup.rotation.z = -0.35
			g.add_child(cup)
			g.add_child(Shapes.cylinder(0.04, 0.04, 0.22, Shapes.mat(Color("#e9e2f5"), 0.3), Vector3(0.0, 0.15, 0)))
			g.add_child(Shapes.cylinder(0.2, 0.2, 0.05, Shapes.mat(Color("#e9e2f5"), 0.3), Vector3(0, 0.04, 0)))
		"Vedaniya":
			# Honey-coated sword: a short, blunt sword dripping honey.
			var blade := Shapes.box(Vector3(0.14, 0.8, 0.05), Shapes.mat(Color("#dfe3ea"), 0.3, 0.6), Vector3(0, 0.6, 0))
			g.add_child(blade)
			g.add_child(Shapes.box(Vector3(0.46, 0.08, 0.1), Shapes.mat(Color("#8a5a2c"), 0.6), Vector3(0, 0.2, 0)))
			g.add_child(Shapes.cylinder(0.05, 0.05, 0.2, Shapes.mat(Color("#8a5a2c"), 0.6), Vector3(0, 0.06, 0)))
			var honey := Shapes.mat(Color("#f2b632"), 0.15)
			g.add_child(Shapes.ball(0.11, honey, Vector3(0, 0.95, 0.02), Vector3(1.1, 1.3, 0.8)))
			g.add_child(Shapes.ball(0.06, honey, Vector3(0.06, 0.7, 0.04), Vector3(1, 1.6, 1)))
		"Antaraya":
			# Treasurer: a turban with a locked money box on top.
			g.add_child(Shapes.ball(0.5, Shapes.mat(accent, 0.7), Vector3(0, 0.12, 0), Vector3(1, 0.45, 1)))
			var chest := Shapes.mat(Color("#8a5a2c"), 0.6)
			g.add_child(Shapes.box(Vector3(0.5, 0.3, 0.36), chest, Vector3(0, 0.42, 0)))
			g.add_child(Shapes.box(Vector3(0.12, 0.14, 0.04), Shapes.mat(Color("#e9c46a"), 0.3, 0.7), Vector3(0, 0.42, 0.19)))
		"Ayu":
			# Shackles: two linked iron rings.
			var iron := Shapes.mat(Color("#6b6f78"), 0.45, 0.7)
			var r1 := Shapes.torus(0.12, 0.22, iron, Vector3(-0.16, 0.18, 0))
			var r2 := Shapes.torus(0.12, 0.22, iron, Vector3(0.16, 0.18, 0))
			r1.rotation_degrees = Vector3(90, 0, 0)
			g.add_child(r1)
			g.add_child(r2)
		"Nama":
			# Painter: a soft beret and a brush.
			g.add_child(Shapes.ball(0.5, Shapes.mat(Color("#d64f6e"), 0.8), Vector3(-0.08, 0.1, 0), Vector3(1.1, 0.32, 1)))
			g.add_child(Shapes.cylinder(0.03, 0.03, 0.12, Shapes.mat(Color("#d64f6e"), 0.8), Vector3(-0.08, 0.26, 0)))
			var brush := Shapes.cylinder(0.03, 0.03, 0.6, Shapes.mat(Color("#c08a4a"), 0.6), Vector3(0.42, 0.3, 0))
			brush.rotation.z = -0.7
			g.add_child(brush)
			g.add_child(Shapes.ball(0.06, Shapes.mat(Color("#4fb7ff"), 0.5), Vector3(0.62, 0.5, 0)))
		"Gotra":
			# Potter: a round clay pot.
			var clay := Shapes.mat(Color("#b8673a"), 0.8)
			g.add_child(Shapes.ball(0.34, clay, Vector3(0, 0.3, 0), Vector3(1, 0.85, 1)))
			g.add_child(Shapes.cylinder(0.16, 0.2, 0.14, clay, Vector3(0, 0.6, 0)))
			g.add_child(Shapes.torus(0.14, 0.2, Shapes.mat(Color("#e7b08a"), 0.8), Vector3(0, 0.68, 0)))
	return g
