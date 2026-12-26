class_name GunaLight
extends Node3D
## A freed Guna: a small glowing light in its karma's colour, with a pale halo for
## the four dark ones and a halo of the same colour for the others (REQ-KARMA-08,
## DEC-099). No face; it does not fight.
## The glow is soft (data/palette.json "look" "guna_glow"), so the colour still
## shows, as in the approved video; a strong glow turned every Guna white (owner,
## 2026-12-06: "The Gunas are a little paler in the close-up of the ending").


static func make(t: Tables, karma: String) -> GunaLight:
	var g := GunaLight.new()
	var k: Dictionary = t.karma_by_name[karma]
	var col := Color(String(k["colour"]))
	var core_col := col if not bool(k["dark"]) else col.lightened(0.15)
	var core := Shapes.mat(core_col, 0.45)
	core.take_lantern_light()
	core.with("rim", 0.8)
	core.emission = core_col
	core.emission_energy_multiplier = Look.number("guna_glow", 0.55)
	g.add_child(Shapes.ball(0.13, core))
	# The halo is drawn behind the light, as a rim, so it never washes the colour out
	# (the video shows the black Samyaktva as a black ball with a pale rim).
	var dark := bool(k["dark"])
	var halo_col := Color(1.0, 0.97, 0.88, 0.6) if dark else Color(col.r, col.g, col.b, 0.3)
	var halo_mat := Shapes.unshaded(halo_col)
	halo_mat.cull_mode = BaseMaterial3D.CULL_FRONT
	var halo := Shapes.ball(0.165 if dark else 0.24, halo_mat)
	g.add_child(halo)
	var light := OmniLight3D.new()
	# Soft, so a Guna circling close to the cube does not turn the cube white.
	light.omni_range = 1.6
	light.light_energy = Look.number("guna_light", 0.6)
	light.light_color = col.lightened(0.5)
	g.add_child(light)
	return g
