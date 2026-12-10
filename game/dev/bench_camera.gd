extends SceneTree
## Builder's tool, not shipped: how long the walking camera's work takes each physics
## step at a few places (long play, 9 Dec: near bridges and in the quiz rooms the
## picture dropped to a few frames a second).
## godot --headless --path game -s res://dev/bench_camera.gd


func _init() -> void:
	var t := Game.tables()
	var m := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	var w := WorldView.make(t, m, Color("#6fb8ff"))
	root.add_child(w)
	await process_frame
	var spots := [["hall middle", Vector2(0, 0), PI], ["hall corner", Vector2(4.5, 4.5), PI * 0.75],
		["east corridor", Vector2(15.5, 5.0), PI], ["bridge end (north_link a)", Vector2(15.5, -0.2), PI],
		["quiz landing (dot 1)", Vector2(15.5, -11.9), PI], ["quiz landing facing out", Vector2(15.5, -11.9), 0.0],
		["quiz board (dot 1)", Vector2(15.5, -15.0), PI], ["fight carpet", Vector2(13.0, -27.5), PI]]
	for s in spots:
		w.place(s[1], s[2])
		for i in range(30):
			w.call("_update_camera", 1.0 / 60.0, false)
		var t0 := Time.get_ticks_usec()
		var n := 200
		for i in range(n):
			w.call("_update_camera", 1.0 / 60.0, false)
		print("bench %-28s %.3f ms per step" % [s[0], (Time.get_ticks_usec() - t0) / 1000.0 / n])
		# Walking slowly on the spot: the place changes every step.
		w.place(s[1], s[2])
		t0 = Time.get_ticks_usec()
		for i in range(n):
			w.cube.position.x = s[1].x + 0.002 * (i % 50)
			w.moved_dir = Vector2(1, 0)
			w.call("_update_camera", 1.0 / 60.0, false)
		w.moved_dir = Vector2.ZERO
		print("bench %-28s %.3f ms per step walking" % [s[0], (Time.get_ticks_usec() - t0) / 1000.0 / n])
	quit()
