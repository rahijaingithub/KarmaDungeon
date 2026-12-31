extends GutTest
## The sound list (TECHNICAL_DESIGN.md 7.3 "Sound list"; REQ-SND-01, -02, -05, -07,
## -09, -10, -11).

var d: Dictionary


func before_all() -> void:
	d = DataLoader.read_json("res://data/sounds.json")


func test_req_snd_07_every_sound_name_is_in_the_approved_list() -> void:
	var doc := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/SOUND_DRAFT.md"))
	assert_gt(doc.length(), 1000, "SOUND_DRAFT.md is readable")
	for s in d["sfx"]:
		var f := String(s["file"])
		if f == "puzzle_lane_green.ogg" or f.ends_with("_lit.ogg"):
			continue   # names that are Claude's: the Clear Lane chime (DEC-102) and the lit-lamp tunes (REQ-SND-09)
		if f.begins_with("move_") and f != "move_won.ogg" and f != "move_lost.ogg" and f != "move_new_show.ogg":
			assert_true(doc.contains(f), f)
		elif f.begins_with("karma_voice_"):
			assert_true(doc.contains("karma_voice_1.ogg"), f)
		else:
			assert_true(doc.contains(f), f)
	for m in d["music"]:
		assert_true(doc.contains(String(m)), String(m))


func test_req_snd_05_twelve_music_files_and_the_counts() -> void:
	assert_eq((d["music"] as Array).size(), 12)
	# 79 approved + 8 karma tunes + 8 lit-lamp tunes + 6 later sounds + the Clear Lane chime.
	assert_eq((d["sfx"] as Array).size(), 79 + 8 + 8 + 6 + 1)


func test_every_listed_file_is_in_the_game() -> void:
	for s in d["sfx"]:
		assert_true(ResourceLoader.exists("res://assets/audio/sfx/" + String(s["file"])), String(s["file"]))
	for m in d["music"]:
		assert_true(ResourceLoader.exists("res://assets/audio/music/" + String(m)), String(m))


func test_req_snd_02_no_meaning_carrying_sound_without_its_on_screen_twin() -> void:
	var by_file := {}
	for s in d["sfx"]:
		by_file[s["file"]] = s
	for f in d["meaning"]:
		assert_true(by_file.has(f), f)
		assert_ne(String(by_file[f]["shows"]), "", f)


func test_req_snd_01_a_missing_file_plays_nothing_and_breaks_nothing() -> void:
	var hub := AudioHub.new()
	add_child_autofree(hub)
	hub.unlocked = true
	hub.play_sfx("there_is_no_such_sound")
	hub.play_music("there_is_no_such_music")
	for p in hub.sfx_players:
		assert_false(p.playing)
	assert_false(hub.music_player.playing)


## The two songs of 2026-12-30 (DEC-121) are listed, in the sound document and in the game.
func test_the_two_songs_are_in_the_game() -> void:
	assert_eq((d["songs"] as Array).size(), AudioHub.SONGS.size())
	var doc := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/SOUND_DRAFT.md"))
	for song: String in AudioHub.SONGS:
		var file := "music_%s.ogg" % song
		assert_true((d["songs"] as Array).has(file), file)
		assert_true(doc.contains(file), file)
		assert_true(ResourceLoader.exists("res://assets/audio/music/" + file), file)
