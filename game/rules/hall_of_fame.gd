class_name HallOfFame
extends RefCounted
## Top ten for each mode (REQ-END-05, -06, -08; DEC-062). Each child once, with their
## best run. Highest score first; on equal scores the earlier one stays higher. The
## order is a running count, not the clock.
##
## entries: [{key, name, colour, best: {kid: {score, order}, standard: {...}}}]

const SIZE := 10


static func build(entries: Array, mode: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for e in entries:
		var b: Dictionary = e.get("best", {}).get(mode, {})
		if b.is_empty() or not b.has("score"):
			continue
		rows.append({"key": e.get("key", ""), "name": e.get("name", ""), "colour": e.get("colour", ""),
			"score": int(b["score"]), "order": int(b.get("score_order", b.get("order", 0)))})
	rows.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		if x["score"] != y["score"]:
			return x["score"] > y["score"]
		return x["order"] < y["order"])
	if rows.size() > SIZE:
		rows.resize(SIZE)
	for i in range(rows.size()):
		rows[i]["place"] = i + 1
	return rows


## Whether a child holds a place in either list now.
static func has_place(entries: Array, key: String) -> bool:
	for mode in ["kid", "standard"]:
		for r in build(entries, mode):
			if r["key"] == key:
				return true
	return false
