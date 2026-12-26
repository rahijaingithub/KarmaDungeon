extends GutTest
## Long play, 9 December: several runs, by several children, while the game stays open.
## Nothing from one run may show in the next.

var t: Tables


func before_all() -> void:
	t = Game.tables()


func test_bridge_falls_belong_to_the_run() -> void:
	var a := RunState.begin(t, "kid", ["Push", "Jelly"])
	a.bridge_done(t, "north_link", false)
	a.bridge_done(t, "north_link", false)
	a.bridge_done(t, "north_link", true)
	assert_eq(a.bridge_falls("north_link"), 2)
	var b := RunState.begin(t, "kid", ["Push", "Jelly"])
	assert_eq(b.bridge_falls("north_link"), 0, "a new run, or another child, starts with no falls")


func test_bridge_falls_are_saved() -> void:
	var a := RunState.begin(t, "standard", ["Push", "Jelly"])
	a.bridge_done(t, "east_1", false)
	var back := RunState.from_dict(t, JSON.parse_string(JSON.stringify(a.to_dict())))
	assert_eq(back.bridge_falls("east_1"), 1)
	assert_eq(back.to_dict(), a.to_dict())


func test_old_save_without_falls_reads_none() -> void:
	var d := RunState.begin(t, "kid", ["Push", "Jelly"]).to_dict()
	d["bridges"] = {"north_link": {"tried": true, "crossed": false}, "east_1": {"tried": true, "falls": "lots"}}
	var r := RunState.from_dict(t, d)
	assert_eq(r.bridge_falls("north_link"), 0)
	assert_eq(r.bridge_falls("east_1"), 0, "a word where a number belongs counts as none")


func test_bridge_view_shows_this_runs_falls() -> void:
	var run := RunState.begin(t, "kid", ["Push", "Jelly"])
	run.bridge_done(t, "north_link", false)
	var map := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	var w := WorldView.make(t, map, Color("#6fb8ff"))
	add_child_autofree(w)
	var v := BridgeView.make(map.bridge("north_link"), true, run, w)
	assert_eq(v.falls_before, 1)
	var other := BridgeView.make(map.bridge("north_link"), true, RunState.begin(t, "kid", ["Push", "Jelly"]), w)
	assert_eq(other.falls_before, 0)
	v.free()
	other.free()


func _world() -> WorldView:
	var map := LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	var w := WorldView.make(t, map, Color("#6fb8ff"))
	add_child_autofree(w)
	return w


## The faster camera search gives the same answers as checking every lamp and prop at
## every step (long play, 9 Dec: up to 50 ms a step by bridge ends and in quiz rooms).
func test_camera_room_search_gives_the_old_answers() -> void:
	var w := _world()
	var spots := [Vector2(0, 0), Vector2(4.5, 4.5), Vector2(-4.5, 4.2), Vector2(15.5, -0.2), Vector2(15.5, -11.9),
		Vector2(15.5, -15.0), Vector2(13.0, -27.5), Vector2(-13.5, -15.5), Vector2(4.6, -4.6)]
	for p: Vector2 in spots:
		for i in range(16):
			var a := -PI + i * TAU / 16.0
			var old := _old_room_behind(w, p, a)
			assert_almost_eq(w.room_behind(p, a), old, 0.0001, "%s at %.2f" % [p, a])


func _old_room_behind(w: WorldView, p: Vector2, angle: float) -> float:
	var a := snappedf(wrapf(angle, -PI, PI), 0.001)
	var fx := sin(a)
	var fz := cos(a)
	var start := w.map.region_at(p)
	var kind := String(w.map.region_info(p).get("kind", ""))
	var big := kind in ["hall", "dot", "combat"]
	# The quiz-room rule from the camera fixes (round 5): the camera may stand out over
	# that room's own bridges. Kept here so only the faster prop search is compared.
	var room := int(w.map.region_info(p).get("room", 0)) if kind == "dot" else 0
	var home := start
	var back := 0.6
	var q := 0.6
	while q <= w.tv("camera_back_max"):
		var c := Vector2(p.x - fx * q, p.y - fz * q)
		var id := w.map.region_at(c)
		if room > 0 and not w.map.walkable(c) and w.map.over_bridge(c, room, w.tv("camera_bridge_half")):
			id = start
		elif not w.map.walkable(c) or (id != home and not w.map.near_door(c, 1.3)):
			break
		if big and id != start:
			break
		if w._prop_between(p, c):
			break
		home = id
		back = q
		q += 0.2
	return back


func test_camera_answers_forget_a_defeated_karma() -> void:
	var w := _world()
	var c := w.map.combat_room("Gotra")
	var carpet: Vector2 = c["carpet"]
	var spot: Vector2 = c["karma_spot"]
	var away := (carpet - spot).normalized()
	var facing := atan2(away.x, away.y)     # looking away from the karma: the camera is behind, at the karma's side
	w.place(carpet, facing)
	var before := w.room_behind(carpet, facing)
	w.dungeon.karma_cubes["Gotra"].visible = false
	w.place(carpet, facing)
	assert_almost_eq(w.room_behind(carpet, facing), _old_room_behind(w, carpet, facing), 0.0001,
		"after a fight the cube is placed again and the gone karma no longer counts")
	assert_true(w.room_behind(carpet, facing) >= before)


func test_kevalgyan_layer_stays_on_through_new_tracks() -> void:
	var hub := AudioHub.new()
	add_child_autofree(hub)
	hub.unlocked = true
	hub.play_music("hall")
	hub.set_layer(true)
	assert_true(hub.layer_wanted)
	hub.play_music("combat")
	assert_true(hub.layer_wanted, "a fight's music keeps the layer wanted")
	if hub.music_player.playing:
		assert_true(hub.layer_player.playing, "and it plays over the new track")
	hub.set_layer(false)
	hub.play_music("hall")
	hub._process(5.0)
	assert_false(hub.layer_player.playing, "off stays off")
