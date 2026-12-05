class_name Kevalgyan
extends RefCounted
## The first-four rule (REQ-KEV-01, -02). Kevalgyan comes only when the first four
## karmas defeated are the four that lead to it, in any order.


static func keval_karmas(t: Tables) -> Array[String]:
	var out: Array[String] = []
	for k in t.karmas:
		if bool(k.get("kevalgyan", false)):
			out.append(String(k["name"]))
	return out


## True when the run has reached Kevalgyan (or will never be able to: false).
static func reached(t: Tables, defeated_order: Array) -> bool:
	if defeated_order.size() < 4:
		return false
	var need := keval_karmas(t)
	for i in range(4):
		if not need.has(defeated_order[i]):
			return false
	return true


## True only at the moment the fourth karma falls and the rule is met.
static func reached_now(t: Tables, defeated_order: Array) -> bool:
	return defeated_order.size() == 4 and reached(t, defeated_order)


## False as soon as one of the first four defeated is not one of the four.
static func still_possible(t: Tables, defeated_order: Array) -> bool:
	var need := keval_karmas(t)
	for i in range(mini(4, defeated_order.size())):
		if not need.has(defeated_order[i]):
			return false
	return true
