extends GutTest
## Web test, 9 December: two tabs wiped each other's players, and a save the browser
## did not keep was silent. WebGuard decides which tab may save and what the Stop box
## says. The page side runs only in a browser (checked there by hand and in headless
## Brave); these tests cover the decisions and that a blocked tab writes nothing.

const DIR := "user://karma_dungeon_test_webguard"


func after_each() -> void:
	WebGuard.blocked_for_test = false
	var d := DirAccess.open(DIR)
	if d != null:
		for f in d.get_files():
			d.remove(f)
		DirAccess.remove_absolute(DIR)


func test_reading_the_page_state() -> void:
	var s := WebGuard.read_state('{"second": true, "lost": false, "failed": 0}')
	assert_true(s["second"])
	assert_false(WebGuard.allowed(s), "a second tab may not save")
	s = WebGuard.read_state('{"second": false, "lost": true, "failed": 0}')
	assert_false(WebGuard.allowed(s), "a tab that lost its place may not save")
	s = WebGuard.read_state('{"second": false, "lost": false, "failed": 1733700000000}')
	assert_true(WebGuard.allowed(s), "a failed save does not stop saving")
	assert_gt(float(s["failed"]), 0.0)


func test_unreadable_state_counts_as_the_only_tab() -> void:
	assert_true(WebGuard.allowed(WebGuard.read_state("")))
	assert_true(WebGuard.allowed(WebGuard.read_state("not json")))


func test_the_exe_always_saves() -> void:
	assert_false(OS.has_feature("web"))
	assert_true(WebGuard.may_save())


func test_a_blocked_tab_writes_nothing() -> void:
	WebGuard.blocked_for_test = true
	var path := DIR.path_join("x.json")
	assert_false(SafeFile.write_json(path, {"a": 1}))
	assert_false(FileAccess.file_exists(path), "no file written")
	assert_false(FileAccess.file_exists(path + ".new"))
	WebGuard.blocked_for_test = false
	assert_true(SafeFile.write_json(path, {"a": 1}))


func test_stop_box_says_saved_only_when_nothing_says_otherwise() -> void:
	var t := Game.tables()
	assert_eq(WebGuard.stop_words(t), t.say("stop_text"))
	assert_ne(t.say("stop_text_unsaved_claude"), "stop_text_unsaved_claude", "the words are in text.json")
	assert_ne(t.say("web_other_tab_claude"), "web_other_tab_claude")
	assert_ne(t.say("web_save_failed_claude"), "web_save_failed_claude")
