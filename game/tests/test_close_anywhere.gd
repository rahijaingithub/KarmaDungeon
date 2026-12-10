extends GutTest
## The close test of 9 December 2026 (owner: "Keep testing"): the game was ended at
## every kind of moment (a hard kill and a clean quit) and started again on the same
## saves. These are the faults it found.

var t: Tables
var old_root := ""
var old_current: Dictionary
var old_run: RunState
var old_profiles: Array[Dictionary]
var old_kept: Array


func before_all() -> void:
	t = Game.tables()
	old_root = SaveStore.root
	SaveStore.root = "user://karma_dungeon_test_close"
	_wipe()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SaveStore.profiles_dir()))


func after_all() -> void:
	_wipe()
	SaveStore.root = old_root


func before_each() -> void:
	old_current = Session.current
	old_run = Session.run
	old_profiles = Session.profiles
	old_kept = Session.kept
	var d := DirAccess.open(ProjectSettings.globalize_path(SaveStore.profiles_dir()))
	if d != null:
		for f in d.get_files():
			d.remove(f)


func after_each() -> void:
	Session.current = old_current
	Session.run = old_run
	Session.profiles = old_profiles
	Session.kept = old_kept
	Session.position_source = Callable()


func _wipe() -> void:
	var base := ProjectSettings.globalize_path(SaveStore.root)
	for sub in [SaveStore.profiles_dir(), SaveStore.root]:
		var d := DirAccess.open(ProjectSettings.globalize_path(sub))
		if d != null:
			for f in d.get_files():
				d.remove(f)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveStore.profiles_dir()))
	DirAccess.remove_absolute(base)


func _profile(id: String, score: int) -> Dictionary:
	return {"save_version": 1, "id": id, "name": "P" + id, "colour": "#6fb8ff", "made_order": 1,
		"latest": null, "best": {},
		"run": {"mode": "standard", "starting": ["Push", "Jelly"], "held": ["Push", "Jelly"],
			"defeated": [], "kevalgyan": false, "bridges": {}, "room_won": {}, "scored": {"quiz:Anchor": score},
			"combat_seconds": 0.0, "last_four": [], "hall_message_shown": true, "position": {},
			"fight_mark": {}, "finished": false}}


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _score_of(p: Dictionary) -> int:
	return int((p["run"] as Dictionary)["scored"].get("quiz:Anchor", 0))


## Closed after the new copy was written and checked, before it took the real name:
## the new copy is the save, not the one before it.
func test_a_whole_new_copy_wins_over_the_older_file() -> void:
	var path := SaveStore.profile_path("p1_1")
	_write(path, JSON.stringify(_profile("p1_1", 25)))
	_write(path + ".new", JSON.stringify(_profile("p1_1", 50)))
	assert_eq(SafeFile.read_json(path)["run"]["scored"]["quiz:Anchor"], 50.0)
	var got: Array = SaveStore.load_profiles(t)["profiles"]
	assert_eq(got.size(), 1)
	assert_eq(_score_of(got[0]), 50, "the newest whole save is read")


## Closed after the old file was set aside as ".old" and before ".new" took its name:
## no file by the real name, but the newest save is still there.
func test_only_old_and_new_left_reads_the_new() -> void:
	var path := SaveStore.profile_path("p1_2")
	_write(path + ".old", JSON.stringify(_profile("p1_2", 25)))
	_write(path + ".new", JSON.stringify(_profile("p1_2", 50)))
	var got: Array = SaveStore.load_profiles(t)["profiles"]
	assert_eq(got.size(), 1)
	assert_eq(_score_of(got[0]), 50)


## A brand-new player's first save, closed before ".new" took its name: the player is
## there next time (it was missing).
func test_first_save_left_as_new_still_shows_the_player() -> void:
	var path := SaveStore.profile_path("p1_3")
	_write(path + ".new", JSON.stringify(_profile("p1_3", 25)))
	var r := SaveStore.load_profiles(t)
	assert_eq((r["profiles"] as Array).size(), 1)
	assert_eq((r["bad"] as Array).size(), 0)


## A ".new" cut short (closed while it was being written) is passed over: the saved
## file is read, and nothing is reported as damaged.
func test_a_new_copy_cut_short_is_passed_over() -> void:
	var path := SaveStore.profile_path("p1_4")
	_write(path, JSON.stringify(_profile("p1_4", 25)))
	_write(path + ".new", JSON.stringify(_profile("p1_4", 50)).left(60))
	var r := SaveStore.load_profiles(t)
	assert_eq((r["profiles"] as Array).size(), 1)
	assert_eq(_score_of(r["profiles"][0]), 25)
	assert_eq((r["bad"] as Array).size(), 0)
	# The next save writes over the broken copy and leaves none behind.
	assert_true(SafeFile.write_json(path, _profile("p1_4", 75)))
	assert_false(FileAccess.file_exists(path + ".new"))
	assert_eq(SafeFile.read_json(path)["run"]["scored"]["quiz:Anchor"], 75.0)


## Only a cut-short ".new" and nothing else: no player, and no "could not be opened"
## message for a player who was never saved.
func test_only_a_cut_short_new_is_not_a_damaged_player() -> void:
	var path := SaveStore.profile_path("p1_5")
	_write(path + ".new", "{\"save_version\": 1, \"id\": \"p1_")
	var r := SaveStore.load_profiles(t)
	assert_eq((r["profiles"] as Array).size(), 0)
	assert_eq((r["bad"] as Array).size(), 0)


## The fall of a rope bridge takes about a second and a half to show. Closing the game
## in that time had handed the first try back: the try is now saved as the cube flips.
func test_a_bridge_flip_saves_the_try_at_once() -> void:
	var view := BridgeView.new()
	assert_true(view.has_signal("flipped"))
	view.free()
	var p := _profile("p1_6", 25)
	Session.current = p
	Session.run = RunState.from_dict(t, p["run"])
	var m := Main.new()
	m.t = t
	m.call("_on_bridge_flipped", {"id": "north_link"})
	m.free()
	var saved: Dictionary = SafeFile.read_json(SaveStore.profile_path("p1_6"))
	var b: Dictionary = saved["run"]["bridges"]["north_link"]
	assert_true(bool(b["tried"]), "the try is in the file")
	assert_false(bool(b["crossed"]))
	assert_eq(Session.run.bridge_falls("north_link"), 1, "the fall is counted once, at the flip")
	# Crossing it later is not a first try: no bonus.
	assert_eq(Session.run.bridge_done(t, "north_link", true), 0)


## A save the computer cannot write (here a folder stands where the new copy goes, as
## a full disk or a locked folder would stop it): the Stop box no longer says the game
## is saved; a later save that works puts the usual words back.
func test_a_save_the_computer_did_not_keep_is_not_called_saved() -> void:
	var p := _profile("p1_8", 25)
	Session.current = p
	Session.run = RunState.from_dict(t, p["run"])
	var blocker := ProjectSettings.globalize_path(SaveStore.profile_path("p1_8") + ".new")
	DirAccess.make_dir_recursive_absolute(blocker)
	Session.save(true)
	assert_true(Session.pc_save_failed, "the failed save is known")
	assert_eq(WebGuard.stop_words(t), t.say("stop_text_unsaved_pc_claude"))
	DirAccess.remove_absolute(blocker)
	Session.save(true)
	assert_false(Session.pc_save_failed, "a save that works clears it")
	assert_eq(WebGuard.stop_words(t), t.say("stop_text"))
	assert_eq(SafeFile.read_json(SaveStore.profile_path("p1_8"))["name"], "Pp1_8")


## Closed while a player was being removed, after their Hall of Fame place was kept
## and before their file was deleted: the player is shown once, not twice.
func test_a_half_removed_player_is_listed_once() -> void:
	var p := _profile("p1_7", 25)
	p["best"] = {"kid": {"score": 900, "seconds": 80, "score_order": 1, "seconds_order": 1}}
	_write(SaveStore.profile_path("p1_7"), JSON.stringify(p))
	SaveStore.save_kept([{"key": "p1_7", "name": "Pp1_7", "colour": "#6fb8ff", "best": p["best"]}])
	Session.load_all()
	var keys := []
	for e in Session.fame_entries():
		keys.append(String(e["key"]))
	assert_eq(keys.count("p1_7"), 1)
	assert_eq(Session.taken_names().count("Pp1_7"), 1)
	for f in ["fame_kept.json", "fame_kept.json.old"]:
		DirAccess.remove_absolute(SaveStore.root.path_join(f))
