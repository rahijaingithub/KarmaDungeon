class_name Rewards
extends RefCounted
## What a quiz answer or a puzzle way gives (REQ-QUIZ-02, -03, -06; REQ-PUZ-05 to -07;
## REQ-MOVE-04, -18). A move already held gives nothing more. A lost move can be won
## back in its room, because the room always offers it.


## The choice as shown in this mode: {text, result, karma?, move?}.
static func quiz_choices(t: Tables, room: int, mode: String) -> Array[Dictionary]:
	var q: Dictionary = t.quiz.get("rooms", {}).get(str(room), {})
	var out: Array[Dictionary] = []
	if q.is_empty():
		return out
	var raw: Array = q[mode]["choices"]
	var r := t.room(room)
	for i in q["order"]:
		var c: Dictionary = raw[int(i)].duplicate()
		if c["result"] == "right":
			c["move"] = String(r["quiz"][c["karma"]])
		out.append(c)
	return out


static func quiz_question(t: Tables, room: int, mode: String) -> String:
	return String(t.quiz.get("rooms", {}).get(str(room), {}).get(mode, {}).get("question", ""))


static func teaching_line(t: Tables, room: int) -> String:
	return String(t.quiz.get("rooms", {}).get(str(room), {}).get("teaching", ""))


## The move a puzzle way gives ("" if the way is unknown).
static func puzzle_move(t: Tables, room: int, way: String) -> String:
	return String(t.room(room).get("ways", {}).get(way, ""))


## How many of a room's right quiz answers still win a move (their move is not held):
## the "Answers left" on the quiz board (owner, 2026-12-22).
static func quiz_left(t: Tables, room: int, held: Array) -> int:
	var n := 0
	var seen: Array[String] = []
	for k in t.room(room).get("quiz", {}):
		var m := String(t.room(room)["quiz"][k])
		if not seen.has(m):
			seen.append(m)
			if not held.has(m):
				n += 1
	return n


## How many of a room's puzzle ways still win a move, and how many ways it has: the
## "Ways left" in the puzzle room (owner, 2026-12-22).
static func ways_left(t: Tables, room: int, held: Array) -> Vector2i:
	var ways: Dictionary = t.room(room).get("ways", {})
	var n := 0
	for w in ways:
		if not held.has(String(ways[w])):
			n += 1
	return Vector2i(n, ways.size())


## Whether winning this move adds it (false when already held, REQ-QUIZ-06, -PUZ-07).
static func is_new(held: Array, move: String) -> bool:
	return move != "" and not held.has(move)
