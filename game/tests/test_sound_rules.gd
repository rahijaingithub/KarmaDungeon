extends GutTest
## How the AudioHub plays (sound test of 2026-12-09, round 5): the Kevalgyan layer
## stays on for the run, a sound is never lost behind a pile of old ones, the hold
## tone stops when let go, the creak grows with the lean.

var hub: AudioHub


func before_each() -> void:
	hub = AudioHub.new()
	add_child_autofree(hub)
	hub.unlocked = true
	hub.apply({"music": 0.8, "sounds": 0.8, "mute": false})


## Lets every fade run out.
func _settle() -> void:
	hub._process(5.0)


func _playing(moment: String) -> int:
	var n := 0
	for p in hub.sfx_players:
		if p.playing and String(p.get_meta("moment", "")) == moment:
			n += 1
	return n


func test_the_kevalgyan_layer_stays_on_through_every_dungeon_track() -> void:
	hub.play_music("hall")
	hub.set_layer(true)
	assert_true(hub.layer_player.playing, "layer on in the hall")
	for track in ["combat", "puzzle", "quiz", "arm_north", "hall"]:
		hub.play_music(track)
		assert_true(hub.layer_player.playing, "layer still on with " + track)
	hub.play_music("ending")
	_settle()
	assert_false(hub.layer_player.playing, "not over the ending")
	hub.play_music("hall")
	assert_true(hub.layer_player.playing, "back in the dungeon it comes back")
	hub.set_layer(false)
	_settle()
	assert_false(hub.layer_player.playing)
	hub.play_music("combat")
	assert_false(hub.layer_player.playing, "a run without Kevalgyan never has it")


func test_one_track_melts_into_the_next() -> void:
	hub.play_music("hall")
	_settle()
	var full := hub.music_player.volume_db
	var old := hub.music_player
	hub.play_music("combat")
	assert_ne(hub.music_player, old)
	assert_true(old.playing, "the hall is still heard as the fight begins")
	assert_lt(hub.music_player.volume_db, full - 20.0)
	hub._process(AudioHub.MELT * 0.5)
	assert_almost_eq(hub.music_player.volume_db, full - 3.0, 0.3, "halfway, both the same")
	assert_almost_eq(old.volume_db, full - 3.0, 0.3)
	_settle()
	assert_false(old.playing)
	assert_almost_eq(hub.music_player.volume_db, full, 0.01)


func test_the_halls_tune_goes_on_where_it_was_left() -> void:
	hub.play_music("hall")
	hub.places["hall"] = 9.0
	hub.music_player.stop()
	hub.play_music("quiz")
	hub.play_music("hall")
	assert_gt(hub.music_player.get_playback_position(), 8.5)
	hub.play_music("combat")
	hub.play_music("quiz")
	hub.play_music("combat")
	assert_lt(hub.music_player.get_playback_position(), 1.0, "a fight starts at its start")


## Every loop is long enough not to nag a child, and the ending outlasts its film.
func test_the_music_is_long_enough() -> void:
	for m in ["title", "hall", "arm_north", "arm_east", "arm_south", "arm_west", "quiz", "puzzle", "combat", "kevalgyan", "ending", "result"]:
		var s := load("res://assets/audio/music/music_%s.ogg" % m) as AudioStream
		assert_gt(s.get_length(), 34.0 if m == "ending" else 20.0, m)


func test_a_new_sound_is_heard_when_every_player_is_busy() -> void:
	var names := ["karma_tune_1_lit", "karma_tune_2_lit", "karma_tune_3_lit", "karma_tune_4_lit",
		"karma_tune_5_lit", "karma_tune_6_lit", "karma_tune_7_lit", "karma_tune_8_lit"]
	for n in names:
		hub.play_sfx(n)
	for p in hub.sfx_players:
		assert_true(p.playing, "all eight busy")
	hub.play_sfx("fight_win")
	assert_eq(_playing("fight_win"), 1, "the new sound got a player")


func test_the_same_sound_twice_at_once_plays_once() -> void:
	hub.play_sfx("points")
	hub.play_sfx("points")
	assert_eq(_playing("points"), 1)


func test_the_hold_tone_stops_when_let_go() -> void:
	Sound.hub = hub
	Sound.play("ui_hold")
	assert_eq(_playing("ui_hold"), 1)
	Sound.stop("ui_hold")
	assert_eq(_playing("ui_hold"), 0)


func test_the_creak_is_quieter_when_the_bridge_leans_less() -> void:
	hub.play_sfx("bridge_creak", 1.0, 0.45)
	var soft := 0.0
	for p in hub.sfx_players:
		if String(p.get_meta("moment", "")) == "bridge_creak":
			soft = p.volume_db
	hub.started.clear()
	hub.stop_sfx("bridge_creak")
	hub.play_sfx("bridge_creak", 1.0, 1.0)
	var loud := -100.0
	for p in hub.sfx_players:
		if p.playing and String(p.get_meta("moment", "")) == "bridge_creak":
			loud = p.volume_db
	assert_gt(loud, soft + 3.0, "a full lean is clearly louder")


func test_a_missing_track_is_looked_for_once() -> void:
	hub.play_music("there_is_no_such_music")
	assert_true(hub.music_missing)
	hub.play_music("there_is_no_such_music")
	assert_true(hub.music_missing)
	hub.play_music("hall")
	assert_false(hub.music_missing)
	assert_true(hub.music_player.playing)


func test_lowered_bridge_music_comes_back_up() -> void:
	hub.play_music("arm_north")
	_settle()
	var full := hub.music_player.volume_db
	hub.duck(true)
	_settle()
	assert_lt(hub.music_player.volume_db, full)
	hub.duck(false)
	_settle()
	assert_almost_eq(hub.music_player.volume_db, full, 0.01)


func test_the_countdown_tick_is_not_on_the_hold_to_remove_ring() -> void:
	Sound.hub = hub
	for plain in [true, false]:
		hub.started.clear()
		for p in hub.sfx_players:
			p.stop()
		var r := Ring.new()
		r.plain = plain
		add_child_autofree(r)
		r.start(6.0)
		for i in range(70):
			r._process(0.1)
		assert_eq(_playing("ui_countdown") > 0, not plain, "plain ring %s" % plain)


func test_the_walking_tracks_are_ready_before_the_cube_walks() -> void:
	assert_eq(hub.unpack_walking_tracks(), AudioHub.GO_ON.size(), "every walking track has its file")
	assert_eq(hub.unpacked.size(), AudioHub.GO_ON.size(), "kept in hand, or they are unpacked twice")
	assert_eq(hub.unpack_title_song(), 1)
	assert_eq(hub.unpacked.size(), 1, "one set at a time")


## The owner's two songs (2026-12-30): both from the first word.
func test_a_song_starts_at_full_loudness() -> void:
	for song: String in AudioHub.SONGS:
		hub.play_music("hall")
		_settle()
		var full := hub.music_player.volume_db
		hub.play_music(song)
		assert_true(hub.music_player.playing, song)
		assert_almost_eq(hub.music_player.volume_db, full, 0.01, "the first word is not faded")
		hub._process(1.0)
		assert_eq(hub.music_name, song, "it goes on while it is being sung")


func test_the_winning_song_plays_once_then_the_soft_music() -> void:
	hub.play_music("song_win")
	assert_false((hub.music_player.stream as AudioStreamOggVorbis).loop, "never sung again by itself")
	hub.music_player.stop()                  # the last note has ended
	hub._process(0.01)
	assert_eq(hub.music_name, "result")
	assert_true(hub.music_player.playing)
	assert_true((hub.music_player.stream as AudioStreamOggVorbis).loop, "the soft music goes round")


## Owner, 2026-12-30: "I think title page could be in loop."
func test_the_title_song_goes_round() -> void:
	hub.play_music("song_title")
	assert_true((hub.music_player.stream as AudioStreamOggVorbis).loop)


func test_the_title_song_goes_on_after_a_reading_page() -> void:
	hub.play_music("song_title")
	hub.music_player.seek(30.0)
	hub.places["song_title"] = 30.0
	hub.music_player.stop()                  # headless, a seek is not heard at once: keep the place by hand
	hub.music_name = "title"
	hub.play_music("song_title")
	assert_gt(hub.music_player.get_playback_position(), 29.0, "back from How to Play")
	hub.play_music("hall")
	hub.play_music("song_title")
	assert_lt(hub.music_player.get_playback_position(), 1.0, "back from the dungeon: from the start")


func test_a_song_waits_for_the_first_press_on_the_web() -> void:
	hub.unlocked = false
	hub.play_music("song_title")
	hub._process(1.0)
	assert_eq(hub.music_name, "song_title", "still waiting, not skipped")
	assert_false(hub.music_player.playing)


func test_leaving_a_song_melts_it_away() -> void:
	hub.play_music("song_win")
	var song := hub.music_player
	hub.play_music("title")
	assert_eq(hub.leaving_player, song)
	hub._process(0.45)
	assert_true(song.playing, "still melting")
	_settle()
	hub._process(0.01)
	assert_false(song.playing)
	assert_eq(hub.music_name, "title")
