class_name Boosts
extends RefCounted
## Which of the child's moves a freed Guna boosts, and what a boosted move is called
## (REQ-MOVE-09, -12; REQ-KARMA-05, -07). Only the eight special moves are ever boosted.


## The child's boosted moves: the signature of every karma defeated in this run.
static func boosted_moves(t: Tables, defeated: Array) -> Array[String]:
	var out: Array[String] = []
	for k in defeated:
		if t.karma_by_name.has(k):
			out.append(String(t.karma_by_name[k]["signature"]))
	return out


static func is_boosted(t: Tables, move: String, defeated: Array) -> bool:
	return boosted_moves(t, defeated).has(move)


## The Guna name a boosted move takes ("" when the move cannot be boosted).
static func guna_name(t: Tables, move: String) -> String:
	var k := t.karma_of_signature(move)
	if k == "":
		return ""
	return String(t.karma_by_name[k]["guna"])


## The name to show: the Guna's name when boosted, otherwise the move's own name.
static func shown_name(t: Tables, move: String, defeated: Array) -> String:
	if is_boosted(t, move, defeated):
		return guna_name(t, move)
	return move


## The colour of a boosted move's glow: its Guna's light, the karma's colour (REQ-MOVE-13).
static func glow_colour(t: Tables, move: String) -> String:
	var k := t.karma_of_signature(move)
	if k == "":
		return ""
	return String(t.karma_by_name[k]["colour"])
