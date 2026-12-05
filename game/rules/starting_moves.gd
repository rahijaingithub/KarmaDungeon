class_name StartingMoves
extends RefCounted
## The two starting moves (REQ-START-16, -17, -19, -27; DEC-053, DEC-059).


static func shedding_options(t: Tables) -> Array[String]:
	return t.basic_moves("shedding")


static func shielding_options(t: Tables) -> Array[String]:
	return t.basic_moves("shielding")


## Push and Jelly are the defaults for a place left empty.
static func finish(t: Tables, shed_pick: String, shield_pick: String) -> Array[String]:
	var shed := shed_pick if shedding_options(t).has(shed_pick) else "Push"
	var shield := shield_pick if shielding_options(t).has(shield_pick) else "Jelly"
	return [shed, shield]
