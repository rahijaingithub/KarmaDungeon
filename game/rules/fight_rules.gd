class_name FightRules
extends RefCounted
## One round and a whole fight (REQ-FIGHT-01 to -10, -26; REQ-MOVE-07 to -11).
## Pure logic: tables, moves and energies in, plain results out.
## It matches tools/fight_sim/fight_sim.py (shed_vs, resolve), see TECHNICAL_DESIGN.md 2.8.


## Energy the shedding move takes off the other cube, against the move the other
## cube played. "Heal" and any Shedding move count as no shield (REQ-MOVE-08).
## Boosts: a boosted Shielding move blocks 2 more, then a boosted Shedding move
## adds 2 if anything is left ("block first", REQ-MOVE-10, -11).
static func shed_amount(t: Tables, shed: String, other: String, shed_boosted: bool, other_boosted: bool) -> int:
	var col := other
	if other == "" or other == "Heal" or t.is_shedding(other) or not t.columns.has(other):
		col = Tables.NO_SHIELD
	var n := int(t.table[shed][col])
	if other_boosted and col != Tables.NO_SHIELD:
		n = maxi(0, n - t.shield_blocks)
	if shed_boosted and n > 0:
		n += t.shed_extra
	return n


## Works out one round. child may be "" when the child has no move left (DEC-057).
## Returns {child_energy, karma_energy, child_loss, karma_loss, child_heal, karma_heal,
## both_boosted, blocked_child, blocked_karma}.
static func round_result(t: Tables, child: String, karma: String, child_boosted: bool, karma_boosted: bool, child_energy: int, karma_energy: int) -> Dictionary:
	var cap := int(t.fight.get("energy_cap", 6))
	var ce := child_energy
	var ke := karma_energy
	var r := {"child_heal": 0, "karma_heal": 0, "child_loss": 0, "karma_loss": 0,
		"both_boosted": false, "blocked_child": false, "blocked_karma": false}
	# Heal is applied before the round's energy loss and never above the cap (REQ-FIGHT-08).
	if child == "Heal":
		r["child_heal"] = mini(cap, ce + t.heals("Heal")) - ce
		ce += int(r["child_heal"])
	if karma == "Heal":
		r["karma_heal"] = mini(cap, ke + t.heals("Heal")) - ke
		ke += int(r["karma_heal"])
	var cs := t.is_shedding(child)
	var ks := t.is_shedding(karma)
	if cs and ks:
		# Shedding against Shedding: both lose the full "no shield" energy (REQ-FIGHT-06).
		r["karma_loss"] = shed_amount(t, child, karma, child_boosted, karma_boosted)
		r["child_loss"] = shed_amount(t, karma, child, karma_boosted, child_boosted)
	elif cs:
		r["karma_loss"] = shed_amount(t, child, karma, child_boosted, karma_boosted)
		r["blocked_karma"] = int(r["karma_loss"]) == 0
		r["both_boosted"] = child_boosted and karma_boosted and karma != "Heal"
	elif ks:
		r["child_loss"] = shed_amount(t, karma, child, karma_boosted, child_boosted)
		r["blocked_child"] = int(r["child_loss"]) == 0
		r["both_boosted"] = child_boosted and karma_boosted and child != "Heal" and child != ""
	ce = maxi(0, ce - int(r["child_loss"]))
	ke = maxi(0, ke - int(r["karma_loss"]))
	r["child_energy"] = ce
	r["karma_energy"] = ke
	return r


## "" while the fight goes on; otherwise "won", "lost" or "tie" for the child.
## A cube at 0 is defeated; both at 0 in the same round is a tie (REQ-FIGHT-09).
## After the last round more energy wins (REQ-FIGHT-10); equal energy is a tie
## (Claude's reading, not confirmed).
static func outcome(child_energy: int, karma_energy: int, rounds_played: int, rounds: int) -> String:
	if child_energy <= 0 and karma_energy <= 0:
		return "tie"
	if karma_energy <= 0:
		return "won"
	if child_energy <= 0:
		return "lost"
	if rounds_played >= rounds:
		if child_energy > karma_energy:
			return "won"
		if child_energy < karma_energy:
			return "lost"
		return "tie"
	return ""
