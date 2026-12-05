class_name DataLoader
extends RefCounted
## Reads the data files in game/data/ (TECHNICAL_DESIGN.md 2.3) and builds the tables.

const FILES := ["moves", "energy_table", "karmas", "rooms", "quiz", "hints", "scoring",
	"fight", "timers", "palette", "text", "puzzles"]


static func read_json(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	return SaveCodec.parse_json(f.get_as_text())


## Returns {tables: Tables, errors: Array[String]}.
static func load_tables(dir: String = "res://data") -> Dictionary:
	var raw := {}
	var errors: Array[String] = []
	for name in FILES:
		var d = read_json(dir.path_join(name + ".json"))
		if not (d is Dictionary):
			errors.append("%s.json is missing or not readable" % name)
			raw[name] = {}
		else:
			raw[name] = d
	var t := Tables.from_data(raw)
	errors.append_array(t.check())
	return {"tables": t, "errors": errors}
