class_name LineupRules
extends RefCounted
## The child's four moves for a fight (REQ-FIGHT-04, -15 to -19).


static func count_shedding(t: Tables, moves: Array) -> int:
	var n := 0
	for m in moves:
		if t.is_shedding(String(m)):
			n += 1
	return n


## A child with no Shedding move cannot enter a combat room (REQ-FIGHT-15).
static func can_enter_combat(t: Tables, held: Array) -> bool:
	return count_shedding(t, held) > 0


## The pop-up shows only when more than 4 moves are held (REQ-FIGHT-16).
static func needs_popup(t: Tables, held: Array) -> bool:
	return held.size() > int(t.fight.get("moves_per_side", 4))


## A legal line-up: up to 4 different held moves, at least 1 Shedding, at most 3
## Shielding (REQ-FIGHT-04, -17). A line-up of fewer than 4 is legal only when the
## child holds 4 or fewer moves and brings them all.
static func is_legal(t: Tables, four: Array, held: Array) -> bool:
	var per := int(t.fight.get("moves_per_side", 4))
	if four.size() > per or four.is_empty():
		return false
	var seen: Dictionary = {}
	for m in four:
		if not held.has(m) or seen.has(m):
			return false
		seen[m] = true
	var shed := count_shedding(t, four)
	if shed < int(t.fight.get("min_shedding", 1)):
		return false
	if four.size() - shed > int(t.fight.get("max_shielding", 3)):
		return false
	if four.size() < per and four.size() < held.size():
		return false
	return true


## The line-up with no pop-up: all held moves (4 or fewer).
static func all_held(held: Array) -> Array[String]:
	var out: Array[String] = []
	for m in held:
		out.append(String(m))
	return out


## The pop-up's first tray: the last fight's moves that are still held (REQ-FIGHT-17).
static func first_tray(last_four: Array, held: Array) -> Array[String]:
	var out: Array[String] = []
	for m in last_four:
		if held.has(m) and not out.has(m):
			out.append(String(m))
	return out


## When the 20 seconds run out (REQ-FIGHT-18, -19; DEC-045): the last fight's 4 moves
## are used, whatever the child did in the tray. Pass last_four (the last fight's
## moves); moves no longer held drop out, and empty places are filled with the first
## moves the child holds, keeping at least one Shedding move and at most three
## Shielding moves.
static func timeout_lineup(t: Tables, last_four: Array, held: Array) -> Array[String]:
	var per := int(t.fight.get("moves_per_side", 4))
	var max_shield := int(t.fight.get("max_shielding", 3))
	var out: Array[String] = []
	for m in last_four:
		if held.has(m) and not out.has(m) and out.size() < per:
			out.append(String(m))
	# A Shedding move first, if the tray has none.
	if count_shedding(t, out) == 0:
		for m in held:
			if t.is_shedding(String(m)) and not out.has(m):
				if out.size() >= per:
					out.remove_at(out.size() - 1)
				out.append(String(m))
				break
	for m in held:
		if out.size() >= per:
			break
		var name := String(m)
		if out.has(name):
			continue
		if t.is_shielding(name) and out.size() - count_shedding(t, out) >= max_shield:
			continue
		out.append(name)
	return out
