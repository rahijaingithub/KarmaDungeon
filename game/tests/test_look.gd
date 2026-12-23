extends GutTest
## The look fixes from the owner's list of 9 December (look items): a lit lamp shows,
## the cube keeps its own colour, the title walks inside the dungeon, and the door
## signs over side doors sit in the corridor.

var t: Tables
var map: LayoutMap


func before_all() -> void:
	t = Game.tables()
	map = LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)


func test_lit_lamp_glows_with_a_halo() -> void:
	var d := Dungeon.make(t, map)
	add_child_autofree(d)
	d.show_progress(["Jnanavaraniya"], false, false)
	var lit: Dictionary = d.lamp_nodes["Jnanavaraniya"]
	var dark: Dictionary = d.lamp_nodes["Darshanavaraniya"]
	assert_ne((lit["mat"] as StandardMaterial3D).emission, Color.BLACK, "a lit lamp glows")
	assert_true((lit["light"] as OmniLight3D).visible, "a lit lamp lights the floor")
	assert_not_null(lit["halo"], "a lamp has a halo")
	assert_true((lit["halo"] as Sprite3D).visible, "a lit lamp shows its halo")
	assert_false((dark["halo"] as Sprite3D).visible, "an unlit lamp has no halo")
	# A dark karma's lamp (navy, black) still glows brighter than its own colour.
	var col: Color = lit["colour"]
	assert_gt((lit["mat"] as StandardMaterial3D).emission.get_luminance(), col.get_luminance())


## Owner, 2026-12-22: "not clear which of the lamps are bright". Every lit lamp is
## brighter than every unlit one, whatever the karma's colour (a light colour unlit
## had looked brighter than a dark one lit).
func test_every_lit_lamp_is_brighter_than_every_unlit_lamp() -> void:
	var d := Dungeon.make(t, map)
	add_child_autofree(d)
	var half := ["Jnanavaraniya", "Mohaniya", "Antaraya", "Nama"]
	for pass_no in range(2):
		d.show_progress(half, false, false)
		var dimmest_lit := 99.0
		var brightest_dark := -1.0
		for k in d.lamp_nodes:
			var m: StandardMaterial3D = d.lamp_nodes[k]["mat"]
			var seen := m.albedo_color.get_luminance() + (m.emission.get_luminance() * m.emission_energy_multiplier)
			if half.has(k):
				dimmest_lit = minf(dimmest_lit, seen)
			else:
				brightest_dark = maxf(brightest_dark, seen)
		assert_gt(dimmest_lit, brightest_dark * 3.0, "lit lamps stand out clearly (pass %d)" % pass_no)
		# Then the other half lit, so each karma's colour is checked both ways.
		half = ["Darshanavaraniya", "Vedaniya", "Ayu", "Gotra"]


func test_cube_keeps_its_own_colour_after_a_glow() -> void:
	var coral := Color("#ff8f6b")
	var c := CubeActor.make(coral)
	add_child_autofree(c)
	var own := c.body_mat.emission
	assert_gt(own.get_luminance(), 0.0, "the cube has a soft light of its own colour")
	assert_almost_eq(own.r / maxf(own.g, 0.001), coral.r / coral.g, 0.01, "in its own colour")
	c.set_glow(true, Color("#ffe9a8"), 0.6)
	c.set_glow(false)
	assert_eq(c.body_mat.emission, own, "back to its own soft light after a glow")
	assert_eq(c.body_mat.emission_energy_multiplier, 1.0)


func test_title_walk_goes_inside_under_the_roofs() -> void:
	var b := TitleBackdrop.make(t, map)
	add_child_autofree(b)
	var roof := float(map.L["roof_height"])
	var s := 0.0
	while s <= b.path_len:
		var view: Array[Vector3] = b.walk_view(s)
		var at: Vector3 = view[0]
		assert_lt(at.y, roof, "the walk is under the roofs")
		assert_true(map.walkable(Vector2(at.x, at.z)), "the walk stays on the floor at %s" % at)
		s += 0.5
	assert_gt(b.loop_seconds(), TitleBackdrop.TOP_SECONDS + TitleBackdrop.TILT_SECONDS + 10.0, "the walk takes a while")


func test_title_top_view_fits_between_sign_and_credits() -> void:
	# The view from above is higher than before (118 m), so the dungeon is smaller.
	assert_gt(TitleBackdrop.TOP_POS.y, 118.0)


func test_side_door_signs_sit_in_the_corridor() -> void:
	var d := Dungeon.make(t, map)
	add_child_autofree(d)
	var inside := 0
	for l: Label3D in d.door_signs:
		var p := Vector2(l.position.x, l.position.z)
		for r: Dictionary in map.rects:
			if String(r["kind"]) == "corridor" and p.x > float(r["x0"]) + 0.25 and p.x < float(r["x1"]) - 0.25 \
					and p.y > float(r["z0"]) + 0.25 and p.y < float(r["z1"]) - 0.25:
				inside += 1
				break
		assert_ne(l.autowrap_mode, TextServer.AUTOWRAP_OFF, "long door names wrap")
	assert_gt(inside, 0, "signs over side doors are moved off the wall")
