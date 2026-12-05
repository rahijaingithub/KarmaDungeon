class_name Tables
extends RefCounted
## Every game table as plain data (TECHNICAL_DESIGN.md 2.3, 2.4).
## Rules never read files: the loader in core/ parses the JSON and hands it here.

const NO_SHIELD := "No shield"

var moves: Dictionary = {}          # name -> {name, group, kind, sheds?, heals?, line}
var move_order: Array[String] = []  # the 14 moves in data order
var columns: Array[String] = []     # shielding columns of the energy table
var table: Dictionary = {}          # shedding move -> {column -> int}
var shed_extra: int = 2
var shield_blocks: int = 2
var karmas: Array[Dictionary] = []  # in arm order
var karma_by_name: Dictionary = {}
var rooms: Array[Dictionary] = []
var scoring: Dictionary = {}
var fight: Dictionary = {}
var timers: Dictionary = {}
var quiz: Dictionary = {}
var hints: Dictionary = {}
var palette: Dictionary = {}
var text: Dictionary = {}
var puzzles: Dictionary = {}


## Builds the tables from parsed data files, keyed by file name without ".json".
static func from_data(d: Dictionary) -> Tables:
	var t := Tables.new()
	for m in d.get("moves", {}).get("moves", []):
		t.moves[m["name"]] = m
		t.move_order.append(String(m["name"]))
	var et: Dictionary = d.get("energy_table", {})
	for c in et.get("columns", []):
		t.columns.append(String(c))
	var rows: Dictionary = et.get("rows", {})
	for shed in rows:
		var row: Dictionary = {}
		var values: Array = rows[shed]
		for i in range(mini(values.size(), t.columns.size())):
			row[t.columns[i]] = int(values[i])
		t.table[shed] = row
	t.shed_extra = int(et.get("boost", {}).get("shedding_extra", 2))
	t.shield_blocks = int(et.get("boost", {}).get("shielding_blocks", 2))
	for k in d.get("karmas", {}).get("karmas", []):
		t.karmas.append(k)
		t.karma_by_name[k["name"]] = k
	for r in d.get("rooms", {}).get("rooms", []):
		t.rooms.append(r)
	t.scoring = d.get("scoring", {})
	t.fight = d.get("fight", {})
	t.timers = d.get("timers", {})
	t.quiz = d.get("quiz", {})
	t.hints = d.get("hints", {}).get("hints", {})
	t.palette = d.get("palette", {})
	t.text = d.get("text", {})
	t.puzzles = d.get("puzzles", {})
	return t


func is_move(name: String) -> bool:
	return moves.has(name)


func is_shedding(name: String) -> bool:
	return moves.has(name) and moves[name]["group"] == "shedding"


func is_shielding(name: String) -> bool:
	return moves.has(name) and moves[name]["group"] == "shielding"


func is_special(name: String) -> bool:
	return moves.has(name) and moves[name]["kind"] == "special"


func basic_moves(group: String) -> Array[String]:
	var out: Array[String] = []
	for n in move_order:
		if moves[n]["kind"] == "basic" and moves[n]["group"] == group:
			out.append(n)
	return out


func heals(name: String) -> int:
	return int(moves.get(name, {}).get("heals", 0))


func room(number: int) -> Dictionary:
	for r in rooms:
		if int(r["number"]) == number:
			return r
	return {}


## Every move a room gives, quiz and puzzle, each once, in a fixed order.
func room_moves(number: int) -> Array[String]:
	var r := room(number)
	var out: Array[String] = []
	if r.is_empty():
		return out
	for k in r["quiz"]:
		var m := String(r["quiz"][k])
		if not out.has(m):
			out.append(m)
	for w in r["ways"]:
		var m := String(r["ways"][w])
		if not out.has(m):
			out.append(m)
	return out


func room_of_move(move: String) -> int:
	for r in rooms:
		if room_moves(int(r["number"])).has(move):
			return int(r["number"])
	return 0


func karma_of_signature(move: String) -> String:
	for k in karmas:
		if k["signature"] == move:
			return String(k["name"])
	return ""


func karmas_of_arm(arm: String) -> Array[String]:
	var out: Array[String] = []
	for k in karmas:
		if k["arm"] == arm:
			out.append(String(k["name"]))
	return out


func say(key: String, values: Dictionary = {}) -> String:
	var s := String(text.get(key, key))
	return s.format(values)


## Checks the data the way TECHNICAL_DESIGN.md 2.3 asks ("Guard").
## Returns plain messages; an empty list means the data is good.
func check() -> Array[String]:
	var bad: Array[String] = []
	if moves.size() != 14:
		bad.append("moves.json must hold 14 moves, holds %d" % moves.size())
	var shed := 0
	for n in move_order:
		if is_shedding(n):
			shed += 1
	if shed != 7:
		bad.append("there must be 7 Shedding moves, found %d" % shed)
	if columns.size() != 7 or columns[6] != NO_SHIELD:
		bad.append("the energy table must have 7 columns ending in 'No shield'")
	if table.size() != 7:
		bad.append("the energy table must have 7 rows, has %d" % table.size())
	for row in table:
		if not is_shedding(row):
			bad.append("energy table row '%s' is not a Shedding move" % row)
		elif table[row].size() != 7:
			bad.append("energy table row '%s' does not have 7 numbers" % row)
		elif int(table[row][NO_SHIELD]) != int(moves[row].get("sheds", -1)):
			bad.append("'%s' sheds %d in moves.json but %d with no shield" % [row, int(moves[row].get("sheds", -1)), int(table[row][NO_SHIELD])])
	for c in columns:
		if c != NO_SHIELD and (not is_shielding(c) or c == "Heal"):
			bad.append("energy table column '%s' is not a shielding move other than Heal" % c)
	if karmas.size() != 8:
		bad.append("karmas.json must hold 8 karmas, holds %d" % karmas.size())
	var keval := 0
	for k in karmas:
		if not is_special(String(k["signature"])):
			bad.append("karma %s: signature '%s' is not a special move" % [k["name"], k["signature"]])
		if not is_special(String(k["borrowed"])):
			bad.append("karma %s: borrowed '%s' is not a special move" % [k["name"], k["borrowed"]])
		if bool(k.get("kevalgyan", false)):
			keval += 1
	if keval != 4:
		bad.append("exactly four karmas lead to Kevalgyan, found %d" % keval)
	if rooms.size() != 4:
		bad.append("rooms.json must hold 4 rooms, holds %d" % rooms.size())
	var given: Dictionary = {}
	for r in rooms:
		for m in room_moves(int(r["number"])):
			if not is_move(m):
				bad.append("room %d gives unknown move '%s'" % [r["number"], m])
			given[m] = int(given.get(m, 0)) + 1
		for k in r["quiz"]:
			if not karma_by_name.has(k):
				bad.append("room %d quiz names unknown karma '%s'" % [r["number"], k])
	for n in move_order:
		if int(given.get(n, 0)) != 1:
			bad.append("move '%s' must be given by exactly one room, given by %d" % [n, int(given.get(n, 0))])
	return bad
