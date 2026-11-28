extends GutTest
## First proof for saving (docs/TECHNICAL_DESIGN.md sections 4.4 and 7.3, "Saving").
## Build step 0. The full save tests come with the real save files at step 2.

const DIR := "user://karma_dungeon_test"
const PATH := DIR + "/safe_file_test.json"


func before_each() -> void:
	_clean()


func after_all() -> void:
	_clean()
	DirAccess.remove_absolute(DIR)


func _clean() -> void:
	for p: String in [PATH, PATH + ".old", PATH + ".new"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func _write_raw(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func test_save_then_load_gives_the_same_data() -> void:
	assert_true(SafeFile.write_json(PATH, {"name": "Asha"}))
	assert_eq(SafeFile.read_json(PATH), {"name": "Asha"})


func test_second_save_keeps_the_first_as_old() -> void:
	SafeFile.write_json(PATH, {"name": "Asha"})
	SafeFile.write_json(PATH, {"name": "Veer"})
	assert_eq(SafeFile.read_json(PATH), {"name": "Veer"})
	assert_eq(SafeFile.read_json(PATH + ".old"), {"name": "Asha"})
	assert_false(FileAccess.file_exists(PATH + ".new"), "no .new file is left behind")


func test_nonsense_file_falls_back_to_old() -> void:
	SafeFile.write_json(PATH, {"name": "Asha"})
	SafeFile.write_json(PATH, {"name": "Veer"})
	_write_raw(PATH, "{{{ not json")
	assert_eq(SafeFile.read_json(PATH), {"name": "Asha"})


func test_cut_off_file_with_no_old_gives_null_and_no_crash() -> void:
	_write_raw(PATH, "{\"name\": \"As")
	assert_null(SafeFile.read_json(PATH))


func test_empty_file_gives_null() -> void:
	_write_raw(PATH, "")
	assert_null(SafeFile.read_json(PATH))


func test_missing_file_gives_null() -> void:
	assert_null(SafeFile.read_json(PATH))
