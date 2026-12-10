class_name SaveStore
extends RefCounted
## Reads and writes the save files (TECHNICAL_DESIGN.md 4.2 to 4.4). One file per
## child under user://karma_dungeon/profiles/, plus settings.json, meta.json and
## fame_kept.json. Every write goes through SafeFile (write .new, check, keep .old).

static var root: String = "user://karma_dungeon"


## Where the desktop game kept its saves before it had its own folder: under
## "Godot\app_userdata\Karma Dungeon" in the computer's data folder (wide test, 9 Dec:
## a parent or teacher would not look under "Godot"). Now project.godot names the
## folder "Karma Dungeon".
static func old_user_dir() -> String:
	var app := String(ProjectSettings.get_setting("application/config/name", "Karma Dungeon"))
	return OS.get_data_dir().path_join("Godot").path_join("app_userdata").path_join(app)


## On the first start with the new folder, copies the saves over from the old place,
## so no child loses a player. Copies only (the old files stay as they are) and only
## when the new place has no saves yet. Not on the web, whose saves stay where they
## always were. Returns how many files were copied.
static func move_old_saves(old_dir: String = "", new_dir: String = "") -> int:
	if OS.has_feature("web"):
		return 0
	if old_dir == "":
		old_dir = old_user_dir().path_join("karma_dungeon")
	if new_dir == "":
		new_dir = ProjectSettings.globalize_path(root)
	if old_dir.simplify_path() == new_dir.simplify_path():
		return 0
	if not DirAccess.dir_exists_absolute(old_dir) or DirAccess.dir_exists_absolute(new_dir.path_join("profiles")):
		return 0
	return _copy_dir(old_dir, new_dir)


static func _copy_dir(from: String, to: String) -> int:
	var n := 0
	DirAccess.make_dir_recursive_absolute(to)
	var d := DirAccess.open(from)
	if d == null:
		return 0
	for f in d.get_files():
		if DirAccess.copy_absolute(from.path_join(f), to.path_join(f)) == OK:
			n += 1
	for sub in d.get_directories():
		n += _copy_dir(from.path_join(sub), to.path_join(sub))
	return n


static func profiles_dir() -> String:
	return root.path_join("profiles")


static func profile_path(id: String) -> String:
	return profiles_dir().path_join(safe_id(id) + ".json")


## Only letters, digits, _ and - make a file name: an id read from inside a file
## such as "../../escape" had the game write outside its folder (save test, 9 Dec).
static func safe_id(id: String) -> String:
	var out := ""
	for i in range(id.length()):
		var c := id.substr(i, 1)
		var u := c.unicode_at(0)
		if (u >= 48 and u <= 57) or (u >= 65 and u <= 90) or (u >= 97 and u <= 122) or c == "_" or c == "-":
			out += c
	return out if out != "" else "player"


static func _read_text(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()


## Every profile that can be opened, oldest first, and the names of files that
## could not be opened (set aside, never deleted; 4.4).
static func load_profiles(t: Tables) -> Dictionary:
	var out: Array[Dictionary] = []
	var bad: Array[String] = []
	var dir := DirAccess.open(profiles_dir())
	if dir == null:
		return {"profiles": out, "bad": bad}
	var ids: Dictionary = {}
	for f in dir.get_files():
		if f.ends_with(".json"):
			ids[f.trim_suffix(".json")] = true
		elif f.ends_with(".json.old"):
			ids[f.trim_suffix(".json.old")] = true
		elif f.ends_with(".json.new"):
			ids[f.trim_suffix(".json.new")] = true
	for id in ids:
		var path := profile_path(String(id))
		var got := {}
		for p in SafeFile.read_order(path):
			var r := SaveCodec.decode_profile(t, _read_text(p))
			if r["ok"]:
				got = r["profile"]
				break
			if r["error"] == "newer":
				got = {"newer": true}
				break
		if got.is_empty() and not FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".old"):
			# Only a ".new" cut short: the game was closed while a new player's first
			# save was being written. Nothing was lost that had been saved.
			continue
		if got.is_empty():
			bad.append(String(id))
			if FileAccess.file_exists(path) and WebGuard.may_save():
				DirAccess.rename_absolute(path, path + ".bad")
		elif not got.has("newer"):
			# The file's own name is the player's id: two files with the same id inside
			# had shown one player only, and an id with "../" pointed outside the folder
			# (save test, 9 Dec). Saving then writes back to this same file.
			got["id"] = String(id)
			out.append(got)
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x["made_order"]) < int(y["made_order"]))
	return {"profiles": out, "bad": bad}


static func save_profile(p: Dictionary) -> bool:
	var data = SaveCodec.parse_json(SaveCodec.encode_profile(p))
	return SafeFile.write_json(profile_path(String(p["id"])), data)


static func remove_profile(id: String) -> void:
	if not WebGuard.may_save():
		return
	var path := profile_path(id)
	for p in [path, path + ".old", path + ".new"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


static func load_meta() -> Dictionary:
	var d = SafeFile.read_json(root.path_join("meta.json"))
	if d is Dictionary:
		return d
	return {"save_version": SaveCodec.VERSION, "counter": 0}


## The running count for "earlier stays higher" and the order players were made.
static func next_count() -> int:
	var m := load_meta()
	# A counter that is missing, damaged or behind the players' own order is rebuilt
	# from the players' files, so a new player is never ranked with an old one (code
	# read, 9 Dec: a bad counter gave every new player order 0, unsaved).
	var n := maxi(SaveRead.int_of(m.get("counter", -1), -1), highest_made_order()) + 1
	m["counter"] = n
	m["save_version"] = SaveCodec.VERSION
	SafeFile.write_json(root.path_join("meta.json"), m)
	return n


## The highest order any player file on this computer has (0 when none), read
## straight from the files so a damaged one is simply skipped.
static func highest_made_order() -> int:
	var top := 0
	var dir := DirAccess.open(profiles_dir())
	if dir == null:
		return top
	for f in dir.get_files():
		if f.ends_with(".json"):
			var d = SaveCodec.parse_json(_read_text(profiles_dir().path_join(f)))
			if d is Dictionary:
				top = maxi(top, SaveRead.int_of(d.get("made_order", 0)))
	return top


## The child who played last on this computer, so "Who is playing?" starts on their
## card (kept in meta.json beside the counter).
static func last_player() -> String:
	return SaveRead.text(load_meta().get("last_player", ""))


static func set_last_player(id: String) -> void:
	var m := load_meta()
	if SaveRead.text(m.get("last_player", "")) == id:
		return
	m["last_player"] = id
	m["save_version"] = SaveCodec.VERSION
	SafeFile.write_json(root.path_join("meta.json"), m)


static func load_settings() -> Dictionary:
	var d = SafeFile.read_json(root.path_join("settings.json"))
	var s := {"music": 0.8, "sounds": 0.8, "mute": false, "full_screen": false, "look_level": 0}
	if d is Dictionary:
		for k in s:
			if d.has(k):
				s[k] = clean_setting(s[k], d[k])
	return s


## A setting read from the file, kept only when it is the right kind of value; else
## the default. A damaged settings.json ("mute": "maybe") once stopped the sound
## settings from being applied (2026-12-09).
static func clean_setting(fallback: Variant, value: Variant) -> Variant:
	var number := typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
	match typeof(fallback):
		TYPE_BOOL:
			return value if typeof(value) == TYPE_BOOL else fallback
		TYPE_FLOAT:
			return clampf(float(value), 0.0, 1.0) if number else fallback
		TYPE_INT:
			return clampi(int(value), 0, 2) if number else fallback
	return fallback


static func save_settings(s: Dictionary) -> void:
	var out := s.duplicate()
	out["save_version"] = SaveCodec.VERSION
	SafeFile.write_json(root.path_join("settings.json"), out)


static func load_kept() -> Array:
	var path := root.path_join("fame_kept.json")
	for p in SafeFile.read_order(path):
		var text := _read_text(p)
		if text != "":
			var parsed = SaveCodec.parse_json(text)
			if parsed is Dictionary:
				return SaveCodec.decode_kept(text)
	return []


static func save_kept(kept: Array) -> void:
	SafeFile.write_json(root.path_join("fame_kept.json"), SaveCodec.parse_json(SaveCodec.encode_kept(kept)))
