extends SceneTree
## Builder's tool, not shipped (dev/ is left out of every build). Walks the cube in
## the Central Hall with the engine running for real, at a few picture rates, and
## counts how often the cube and the camera move on each picture drawn. A picture
## where they did not move, or moved twice as far, is a judder the eye reads as lag
## (owner, 2026-12-22: "I feel bit lag not serious"). It also prints the script time
## per picture. Headless, so it measures the game's own timing, not the graphics.
## godot --headless --path game -s res://dev/bench_frames.gd


func _init() -> void:
	var t := Game.tables()
	Controls.setup()
	var m := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	var w := WorldView.make(t, m, Color("#6fb8ff"))
	root.add_child(w)
	await process_frame
	for rate in [60, 75, 120, 144]:
		Engine.max_fps = rate
		w.place(Vector2(-3.0, 3.0), PI * 0.5)
		for i in range(10):
			await process_frame
		Input.action_press("move_right")
		var last := w.cube.position
		var last_cam := w.camera.position
		var still := 0
		var double := 0
		var cam_still := 0
		var frames := 0
		var steps: Array[float] = []
		var script_ms := 0.0
		var t0 := Time.get_ticks_usec()
		while Time.get_ticks_usec() - t0 < 2000000:
			await process_frame
			frames += 1
			var d := (w.cube.position - last).length()
			last = w.cube.position
			if (w.camera.position - last_cam).length() < 0.0001:
				cam_still += 1
			last_cam = w.camera.position
			if frames > 5:
				steps.append(d)
			script_ms += (Performance.get_monitor(Performance.TIME_PROCESS) + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0
		Input.action_release("move_right")
		var mean := 0.0
		for s in steps:
			mean += s
		mean /= maxf(1.0, steps.size())
		for s in steps:
			if s < mean * 0.25:
				still += 1
			elif s > mean * 1.6:
				double += 1
		print("bench %3d pictures/s: %d pictures, cube still on %d (%.0f%%), cube jumps double on %d, camera still on %d, script %.2f ms a picture" % [
			rate, steps.size(), still, 100.0 * still / maxf(1.0, steps.size()), double, cam_still, script_ms / maxf(1.0, frames)])
	quit()
