class_name KarmaLineup
extends RefCounted
## The karma's four moves: its signature plus three at random from its other seven
## (the six basic moves and its borrowed move), at least one Shedding, new each try
## (REQ-FIGHT-12, -13, -14, -27). Karmas never get stronger with the child's Gunas.


static func pool(t: Tables, karma: String) -> Array[String]:
	var k: Dictionary = t.karma_by_name[karma]
	var out: Array[String] = [String(k["borrowed"])]
	out.append_array(t.basic_moves("shedding"))
	out.append_array(t.basic_moves("shielding"))
	return out


static func pick(t: Tables, karma: String, rng: RandomNumberGenerator) -> Array[String]:
	var sig := String(t.karma_by_name[karma]["signature"])
	var choices := pool(t, karma)
	for attempt in range(200):
		var bag: Array[String] = choices.duplicate()
		var four: Array[String] = [sig]
		for i in range(3):
			var j := rng.randi_range(0, bag.size() - 1)
			four.append(bag[j])
			bag.remove_at(j)
		if LineupRules.count_shedding(t, four) >= 1 and four.size() - LineupRules.count_shedding(t, four) <= 3:
			return four
	# Never reached with the approved tables: every karma has Shedding moves to pick.
	return [sig, "Push", "Jelly", "Hop Away"]
