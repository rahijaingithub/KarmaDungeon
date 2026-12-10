class_name SafeFile
extends RefCounted
## Writes and reads plain JSON files safely (docs/TECHNICAL_DESIGN.md section 4.4).
##
## Writing: the new text goes to "[file].new", is read back and checked, the old
## file is kept as "[file].old", then ".new" takes the real name.
## Reading: the file is tried first, then ".old". A bad file never crashes the game.
## Save files are only ever read as plain JSON, never as a Godot resource or script.


## Saves `data` as JSON at `path`. Returns true when the file is safely in place.
static func write_json(path: String, data: Variant) -> bool:
	# A second tab of the web game writes nothing: its copy of the files is old and
	# would wipe the other tab's players (WebGuard).
	if not WebGuard.may_save():
		return false
	var dir := path.get_base_dir()
	if DirAccess.make_dir_recursive_absolute(dir) != OK and not DirAccess.dir_exists_absolute(dir):
		return false
	var new_path := path + ".new"
	var f := FileAccess.open(new_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	if not _parses(new_path):
		return false
	var old_path := path + ".old"
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(old_path):
			DirAccess.remove_absolute(old_path)
		if DirAccess.rename_absolute(path, old_path) != OK:
			return false
	return DirAccess.rename_absolute(new_path, path) == OK


## Returns the saved data, or null when neither the file nor its ".old" can be read.
static func read_json(path: String) -> Variant:
	for p: String in [path, path + ".old"]:
		var j := _parse_file(p)
		if j != null:
			return j.data
	return null


static func _parses(path: String) -> bool:
	return _parse_file(path) != null


static func _parse_file(path: String) -> JSON:
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var text := f.get_as_text()
	f.close()
	var j := JSON.new()
	if j.parse(text) != OK:
		return null
	return j
