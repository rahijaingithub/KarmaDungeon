class_name SaveCodec
extends RefCounted
## Profiles and the small shared files, to text and back (TECHNICAL_DESIGN.md 4.2,
## 4.4, 4.5). Save files are only ever read as plain JSON; nothing in them can run.
##
## Profile: {save_version, id, name, colour, made_order, latest, best, run}

const VERSION := 1


## Parses JSON quietly: null for anything that is not JSON (no engine error printed).
static func parse_json(text: String) -> Variant:
	var j := JSON.new()
	if j.parse(text) != OK:
		return null
	return j.data


## Returns {ok: bool, profile: Dictionary, error: String}.
## error: "unreadable" (not JSON or wrong shape), "newer" (made by a newer game).
static func decode_profile(t: Tables, text: String) -> Dictionary:
	var parsed = parse_json(text)
	if not (parsed is Dictionary):
		return {"ok": false, "profile": {}, "error": "unreadable"}
	var d: Dictionary = parsed
	var version := SaveRead.int_of(d.get("save_version", 0), 0)
	if version > VERSION:
		return {"ok": false, "profile": {}, "error": "newer"}
	d = upgrade(d)
	var name := name_of(d.get("name", null))
	var id := SaveRead.text(d.get("id", ""))
	if name == "" or id == "":
		return {"ok": false, "profile": {}, "error": "unreadable"}
	var p := {
		"save_version": VERSION, "id": id, "name": name.substr(0, Names.MAX_LETTERS),
		"colour": SaveRead.text(d.get("colour", ""), "#6fb8ff"), "made_order": SaveRead.int_of(d.get("made_order", 0)),
		"latest": clean_result(d.get("latest", null)), "best": clean_best(d.get("best", {})),
		"run": null,
	}
	var pend := clean_end(d.get("pending_end", null))
	if not pend.is_empty():
		p["pending_end"] = pend
	var run = d.get("run", null)
	if run is Dictionary:
		p["run"] = RunState.from_dict(t, run).to_dict()
	return {"ok": true, "profile": p, "error": ""}


## A player's name from a file: text as it is, a whole number as its digits (a name
## may be digits only), anything else "" so the file counts as unreadable. It had
## shown "<null>" or "123.0" (save test, 9 Dec).
static func name_of(v: Variant) -> String:
	if v is String:
		return (v as String).strip_edges()
	if v is int or (v is float and is_finite(v) and float(v) == floorf(v) and absf(v) < 1.0e12):
		return str(int(v))
	return ""


static func encode_profile(p: Dictionary) -> String:
	var out := p.duplicate(true)
	out["save_version"] = VERSION
	return JSON.stringify(out, "  ")


## Brings an older file up to date, one version step at a time. Version 0 is a file
## with no version written (the step 0 test file had none); it needs no change.
static func upgrade(d: Dictionary) -> Dictionary:
	var out := d.duplicate(true)
	var v := SaveRead.int_of(out.get("save_version", 0), 0)
	if v < 1:
		out["save_version"] = 1
	return out


static func clean_result(r) -> Variant:
	if not (r is Dictionary):
		return null
	return {"mode": "standard" if SaveRead.text(r.get("mode", "kid")) == "standard" else "kid",
		"score": maxi(0, SaveRead.int_of(r.get("score", 0))), "seconds": maxi(0, SaveRead.int_of(r.get("seconds", 0))),
		"new_best": SaveRead.flag(r.get("new_best", false))}


## A finished run's end page facts (Session.finish_run), kept until the page is seen.
static func clean_end(e) -> Dictionary:
	if not (e is Dictionary):
		return {}
	var scored := {}
	var sc = e.get("scored", {})
	if sc is Dictionary:
		for k in sc:
			scored[str(k)] = maxi(0, SaveRead.int_of(sc[k]))
	return {"mode": "standard" if SaveRead.text(e.get("mode", "kid")) == "standard" else "kid",
		"score": maxi(0, SaveRead.int_of(e.get("score", 0))), "seconds": maxi(0, SaveRead.int_of(e.get("seconds", 0))),
		"scored": scored, "kevalgyan": SaveRead.flag(e.get("kevalgyan", false)),
		"new_best_score": SaveRead.flag(e.get("new_best_score", false)),
		"new_best_time": SaveRead.flag(e.get("new_best_time", false)),
		"moksha": maxi(0, SaveRead.int_of(e.get("moksha", 0))), "time_bonus": maxi(0, SaveRead.int_of(e.get("time_bonus", 0)))}


static func clean_best(b) -> Dictionary:
	var out := {}
	if not (b is Dictionary):
		return out
	for mode in ["kid", "standard"]:
		var m = b.get(mode, null)
		if m is Dictionary and SaveRead.is_number(m.get("score", null)):
			out[mode] = {"score": maxi(0, SaveRead.int_of(m["score"])), "score_order": SaveRead.int_of(m.get("score_order", 0)),
				"seconds": maxi(0, SaveRead.int_of(m.get("seconds", 0))), "seconds_order": SaveRead.int_of(m.get("seconds_order", 0))}
	return out


## The kept Hall of Fame places of removed players (DEC-101, DEC-106, DEC-114).
static func decode_kept(text: String) -> Array:
	var parsed = parse_json(text)
	if not (parsed is Dictionary) or not (parsed.get("kept", null) is Array):
		return []
	var out: Array = []
	for e in parsed["kept"]:
		if e is Dictionary and SaveRead.text(e.get("name", "")) != "":
			out.append({"key": SaveRead.text(e.get("key", "")), "name": SaveRead.text(e["name"]), "colour": SaveRead.text(e.get("colour", "")),
				"best": clean_best(e.get("best", {}))})
	return out


static func encode_kept(kept: Array) -> String:
	return JSON.stringify({"save_version": VERSION, "kept": kept}, "  ")
