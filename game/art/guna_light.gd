class_name GunaLight
extends Node3D
## A freed Guna: a small glowing light in its karma's colour, with a pale halo for
## the four dark ones and a halo of the same colour for the others (REQ-KARMA-08,
## DEC-099). No face; it does not fight.


static func make(t: Tables, karma: String) -> GunaLight:
	var g := GunaLight.new()
	var k: Dictionary = t.karma_by_name[karma]
	var col := Color(String(k["colour"]))
	var core_col := col if not bool(k["dark"]) else col.lightened(0.15)
	g.add_child(Shapes.ball(0.13, Shapes.glow_mat(core_col, 2.2)))
	var halo_col := Color(1.0, 0.97, 0.88, 0.35) if bool(k["dark"]) else Color(col.r, col.g, col.b, 0.3)
	var halo := Shapes.ball(0.24, Shapes.unshaded(halo_col))
	g.add_child(halo)
	var light := OmniLight3D.new()
	light.omni_range = 1.6
	light.light_energy = 0.6
	light.light_color = col.lightened(0.5)
	g.add_child(light)
	return g
