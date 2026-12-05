class_name MoveLoss
extends RefCounted
## Losing a move (REQ-MOVE-16, -17; REQ-QUIZ-02, -05).


## After a lost fight. Standard mode only, only when 5 or more moves are held, and
## never the last Shedding move. Returns the move lost, or "".
static func after_lost_fight(t: Tables, mode: String, held: Array, rng: RandomNumberGenerator) -> String:
	if mode != "standard":
		return ""
	if held.size() < int(t.fight.get("move_loss_min_held", 5)):
		return ""
	var shed := LineupRules.count_shedding(t, held)
	var can: Array[String] = []
	for m in held:
		var name := String(m)
		if t.is_shedding(name) and shed <= 1:
			continue
		can.append(name)
	if can.is_empty():
		return ""
	return can[rng.randi_range(0, can.size() - 1)]


## The wrong quiz answer strips one random move: any move, a starting move or a
## boosted move included. Returns "" when nothing is held.
static func quiz_strip(held: Array, rng: RandomNumberGenerator) -> String:
	if held.is_empty():
		return ""
	return String(held[rng.randi_range(0, held.size() - 1)])
