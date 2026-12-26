extends SceneTree
## Builder's tool (left out of every build): writes where the lanterns, walls, floors and
## standing things are, for tools/art_gen/bake_light.py.
## usage: godot --headless --path game --script dev/dump_light.gd -- OUT.json

func _initialize() -> void:
	var t := Game.tables()
	var map := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	var d := Dungeon.make(t, map)
	var out := {"lanterns": [], "things": [], "walls": [], "rects": map.rects, "dots": [], "moon": [Night.MOON.x, Night.MOON.y, Night.MOON.z],
		"wall_height": map.L["wall_height"], "tints": t.palette["arm_tints"]}
	for l: Array in d.lantern_spots:
		var p: Vector3 = l[0]
		var c := (l[1] as Color).srgb_to_linear()
		(out["lanterns"] as Array).append([p.x, p.y, p.z, c.r, c.g, c.b, l[2], l[3]])
	for f: Array in d.floor_things:
		var p: Vector3 = f[0]
		(out["things"] as Array).append([p.x, p.z, f[1]])
	for w: Array in d.wall_pieces:
		(out["walls"] as Array).append([w[0], w[1], 1 if bool(w[2]) else 0])
	for r: Dictionary in map.dots:
		var c: Vector2 = r["centre"]
		(out["dots"] as Array).append([c.x, c.y, r["r"], r["arm"]])
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("lanterns ", d.lantern_spots.size(), " things ", d.floor_things.size(), " walls ", d.wall_pieces.size())
	d.free()
	quit()
