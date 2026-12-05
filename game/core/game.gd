class_name Game
extends RefCounted
## The game's shared tables, loaded and checked once (TECHNICAL_DESIGN.md 2.5,
## "GameData"). Static, so every script can reach it without a scene.

static var _tables: Tables
static var errors: Array[String] = []


static func tables() -> Tables:
	if _tables == null:
		var r := DataLoader.load_tables()
		_tables = r["tables"]
		errors = r["errors"]
		for e in errors:
			push_error("Data file check: " + e)
	return _tables


static func say(key: String, values: Dictionary = {}) -> String:
	return tables().say(key, values)
