extends GutTest
## Wide test of 9 December (long play, idle, held keys; sound, exe, readability): the
## speed watch steps back up, the pop-up's Fight waits a moment, old desktop saves
## move to the new folder, the walking key held from before is ignored, the camera
## and Gunas keep clear.

const DT := 1.0 / 60.0


func before_all() -> void:
	Controls.setup()     # the keys must be there whichever test file runs first


func _watch() -> SpeedWatch:
	var w := SpeedWatch.new()
	w.warmup = 0.0
	return w


func _run(w: SpeedWatch, seconds: float, fps: float, level: int) -> int:
	var t := 0.0
	while t < seconds:
		var c := w.tick(DT, fps, DT, true, level)
		if c != 0:
			return c
		t += DT
	return 0


func test_slow_for_three_seconds_steps_down() -> void:
	var w := _watch()
	assert_eq(_run(w, 2.5, 30.0, 0), 0, "not yet")
	assert_eq(_run(w, 1.0, 30.0, 0), 1, "3 s under 45: down")
	w.free()


func test_a_short_busy_moment_does_not_step_down() -> void:
	var w := _watch()
	assert_eq(_run(w, 2.0, 20.0, 0), 0)
	assert_eq(_run(w, 0.5, 60.0, 0), 0, "fast again: the count starts over")
	assert_eq(_run(w, 2.0, 20.0, 0), 0)
	w.free()


func test_steady_speed_steps_back_up() -> void:
	var w := _watch()
	assert_eq(_run(w, 29.0, 60.0, 1), 0, "not before 30 s")
	assert_eq(_run(w, 2.0, 60.0, 1), -1, "30 s steady at a lowered look: up")
	w.free()


func test_never_steps_up_from_the_top_look() -> void:
	var w := _watch()
	assert_eq(_run(w, 40.0, 60.0, 0), 0)
	w.free()


func test_a_failed_step_up_stays_down_for_the_sitting() -> void:
	var w := _watch()
	assert_eq(_run(w, 31.0, 60.0, 1), -1, "tries one level up")
	assert_eq(_run(w, 3.5, 30.0, 0), 1, "slow again soon after: down")
	assert_true(w.up_failed)
	assert_eq(_run(w, 60.0, 60.0, 1), 0, "no more tries this sitting")
	w.free()


func test_after_a_screen_change_it_waits() -> void:
	var w := _watch()
	w.pause(true)
	w.pause(false)
	assert_eq(_run(w, 2.0, 10.0, 0), 0, "the first seconds after a fade are not counted")
	w.free()


func test_away_and_long_stops_do_not_count() -> void:
	var w := _watch()
	var t := 0.0
	while t < 5.0:
		assert_eq(w.tick(DT, 10.0, DT, false, 0), 0, "window not in front")
		t += DT
	assert_eq(w.tick(DT, 10.0, 0.5, true, 0), 0, "one long stop")
	w.free()


func test_speed_numbers_come_from_the_data() -> void:
	var n := SpeedWatch.numbers()
	assert_eq(float(n["speed_cut"]), 45.0, "REQ-PERF-03")
	assert_eq(float(n["speed_hold"]), 3.0, "REQ-PERF-03")
	for k in ["speed_warmup", "speed_up_fps", "speed_up_after", "speed_up_trial"]:
		assert_true(float(n[k]) > 0.0, k)


func test_look_level_can_be_raised_again() -> void:
	var root := Node3D.new()
	add_child(root)
	var lamp := OmniLight3D.new()
	lamp.light_energy = 1.4
	lamp.set_meta("lamp", true)
	root.add_child(lamp)
	var before := Look.level
	Look.level = 2
	Look.apply(root)
	assert_eq(lamp.light_energy, 0.0, "Low: lamp lights off")
	Look.level = 1
	Look.apply(root)
	assert_almost_eq(lamp.light_energy, 1.4, 0.001, "raised again: the lamp light comes back")
	Look.level = before
	root.queue_free()


func test_fight_waits_a_moment_after_the_popup_opens() -> void:
	var guard := PrefightPopup.guard_seconds()
	assert_true(guard > 0.0)
	assert_false(PrefightPopup.go_ready(0.1, guard), "a mashed Enter right away does not fight")
	assert_true(PrefightPopup.go_ready(guard, guard))


func test_old_desktop_saves_are_copied_once() -> void:
	var base := ProjectSettings.globalize_path("user://test_move_saves")
	var old := base.path_join("old_karma_dungeon")
	var new := base.path_join("new_karma_dungeon")
	DirAccess.make_dir_recursive_absolute(old.path_join("profiles"))
	var f := FileAccess.open(old.path_join("profiles").path_join("p1.json"), FileAccess.WRITE)
	f.store_string("{}")
	f.close()
	f = FileAccess.open(old.path_join("settings.json"), FileAccess.WRITE)
	f.store_string("{}")
	f.close()
	assert_eq(SaveStore.move_old_saves(old, new), 2, "both files copied")
	assert_true(FileAccess.file_exists(new.path_join("profiles").path_join("p1.json")))
	assert_true(FileAccess.file_exists(old.path_join("profiles").path_join("p1.json")), "the old files stay")
	assert_eq(SaveStore.move_old_saves(old, new), 0, "not again once the new place has saves")
	assert_eq(SaveStore.move_old_saves(base.path_join("none"), base.path_join("other")), 0, "nothing to move")
	_wipe(base)


func _wipe(path: String) -> void:
	var d := DirAccess.open(path)
	if d == null:
		return
	for x in d.get_files():
		d.remove(x)
	for sub in d.get_directories():
		_wipe(path.path_join(sub))
		d.remove(sub)
	DirAccess.remove_absolute(path)


func test_held_walking_key_is_ignored_until_let_go() -> void:
	var w := WorldView.new()
	w.walk_held = true
	assert_eq(w.held_input(Vector2(0, -1)), Vector2.ZERO, "still held from before")
	assert_eq(w.held_input(Vector2.ZERO), Vector2.ZERO, "let go")
	assert_false(w.walk_held)
	assert_eq(w.held_input(Vector2(0, -1)), Vector2(0, -1), "a new press walks")
	w.free()


func test_camera_spot_pushed_off_a_pillar() -> void:
	var p := WorldView.push_out(Vector2(0.2, 0), Vector2.ZERO, 0.9)
	assert_almost_eq(p.length(), 0.9, 0.001)
	assert_eq(WorldView.push_out(Vector2(2, 0), Vector2.ZERO, 0.9), Vector2(2, 0), "far enough: unchanged")


func test_guna_lifted_off_the_view_line() -> void:
	var eye := Vector3(0, 3, 4)
	var head := Vector3(0, 1, 0)
	var on_line := eye.lerp(head, 0.4)
	var moved := WorldView.off_view_line(on_line, eye, head, 0.8)
	assert_true(moved.y > on_line.y + 0.7, "lifted above the line")
	var aside := Vector3(3, 2, 2)
	assert_eq(WorldView.off_view_line(aside, eye, head, 0.8), aside, "a Guna to the side stays")


func test_fight_card_kind_mark_draws_both_shapes() -> void:
	for shed in [true, false]:
		var m := FightView.KindMark.new()
		m.shed = shed
		m.size = Vector2(16, 16)
		add_child(m)
		await get_tree().process_frame
		assert_true(is_instance_valid(m))
		m.queue_free()


func test_window_away_reads_the_window() -> void:
	assert_false(FightView.window_away(null))
