class_name SaveStore
extends RefCounted
## Reads and writes the save files (TECHNICAL_DESIGN.md 4.2 to 4.4). One file per
## child under user://karma_dungeon/profiles/, plus settings.json, meta.json and
## fame_kept.json. Every write goes through SafeFile (write .new, check, keep .old).

static var root: String = "user://karma_dungeon"


static func profiles_dir() -> String:
	return root.path_join("profiles")


static func profile_path(id: String) -> String:
	return profiles_dir().path_join(id + ".json")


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
	for id in ids:
		var path := profile_path(String(id))
		var got := {}
		for p in [path, path + ".old"]:
			var r := SaveCodec.decode_profile(t, _read_text(p))
			if r["ok"]:
				got = r["profile"]
				break
			if r["error"] == "newer":
				got = {"newer": true}
				break
		if got.is_empty():
			bad.append(String(id))
			if FileAccess.file_exists(path):
				DirAccess.rename_absolute(path, path + ".bad")
		elif not got.has("newer"):
			out.append(got)
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x["made_order"]) < int(y["made_order"]))
	return {"profiles": out, "bad": bad}


static func save_profile(p: Dictionary) -> bool:
	var data = SaveCodec.parse_json(SaveCodec.encode_profile(p))
	return SafeFile.write_json(profile_path(String(p["id"])), data)


static func remove_profile(id: String) -> void:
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
	var n := int(m.get("counter", 0)) + 1
	m["counter"] = n
	m["save_version"] = SaveCodec.VERSION
	SafeFile.write_json(root.path_join("meta.json"), m)
	return n


## The child who played last on this computer, so "Who is playing?" starts on their
## card (kept in meta.json beside the counter).
static func last_player() -> String:
	return String(load_meta().get("last_player", ""))


static func set_last_player(id: String) -> void:
	var m := load_meta()
	if String(m.get("last_player", "")) == id:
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
	for p in [path, path + ".old"]:
		var text := _read_text(p)
		if text != "":
			var parsed = SaveCodec.parse_json(text)
			if parsed is Dictionary:
				return SaveCodec.decode_kept(text)
	return []


static func save_kept(kept: Array) -> void:
	SafeFile.write_json(root.path_join("fame_kept.json"), SaveCodec.parse_json(SaveCodec.encode_kept(kept)))
