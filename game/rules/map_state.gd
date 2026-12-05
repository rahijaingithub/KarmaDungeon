class_name MapState
extends RefCounted
## The map's dots (REQ-DUN-19, -20, -21, -25; DEC-052, DEC-060).
## room_won: {"1": [moves counted as won there], ...}. It only grows, so a light that
## dimmed stays dimmed when the move is lost later.


static func stages(t: Tables, room: int) -> int:
	return t.room_moves(room).size()


static func dimmed(room_won: Dictionary, room: int) -> int:
	return (room_won.get(str(room), []) as Array).size()


## On entering a quiz and puzzle room, the room's moves already held count as won.
static func on_enter(t: Tables, room_won: Dictionary, room: int, held: Array) -> void:
	for m in t.room_moves(room):
		if held.has(m):
			mark(room_won, room, m)


static func mark(room_won: Dictionary, room: int, move: String) -> void:
	var key := str(room)
	if not room_won.has(key):
		room_won[key] = []
	var list: Array = room_won[key]
	if not list.has(move):
		list.append(move)


## "bright" while the karma is undefeated, "faded" once it is defeated.
static func karma_dot(defeated: Array, karma: String) -> String:
	return "faded" if defeated.has(karma) else "bright"
