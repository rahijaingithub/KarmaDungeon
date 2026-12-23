class_name FightWords
extends RefCounted
## The fight captions for a round, from the approved words (DRAFTS_ROUND5.md 1.5,
## DEC-098; a boosted move's caption shows the real number lost, DEC-108).


static func opening(t: Tables, karma: String) -> String:
	return t.say("fight_opens", {"karma": karma, "move": t.karma_by_name[karma]["signature"]})


## The lines for one round event from FightState.play_round().
static func round_lines(t: Tables, ev: Dictionary, karma: String, defeated: Array) -> Array[String]:
	var lines: Array[String] = []
	var you := String(ev["child_move"])
	var km := String(ev["karma_move"])
	if you == "":
		lines.append(t.say("fight_no_move"))
	else:
		var you_name := you
		if bool(ev["child_boosted"]):
			you_name = t.say("fight_you_boosted", {"name": Boosts.shown_name(t, you, defeated)})
		var sig := km == String(t.karma_by_name[karma]["signature"])
		lines.append(t.say("fight_shown_sig" if sig else "fight_shown", {"you": you_name, "karma": km}))
	if bool(ev["both_boosted"]):
		lines.append(t.say("fight_both_boosted"))
	var shed_round := t.is_shedding(you) or t.is_shedding(km)
	if int(ev["karma_loss"]) > 0:
		lines.append(t.say("fight_karma_loses", {"n": ev["karma_loss"]}))
	if int(ev["child_loss"]) > 0:
		lines.append(t.say("fight_you_lose", {"n": ev["child_loss"]}))
	if shed_round and int(ev["karma_loss"]) == 0 and int(ev["child_loss"]) == 0:
		lines.append(t.say("fight_blocked"))
	return lines


## The closing lines once the fight is over.
## lost_move: the move taken after a lost fight in standard mode ("" if none).
## The fight bonus line on the end card, if a bonus was given (owner, 2026-12-22).
static func bonus_lines(t: Tables, out: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	if int(out.get("bonus", 0)) > 0:
		var key := "fight_bonus_knockout_claude" if String(out.get("bonus_kind", "")) == "knockout" else "fight_bonus_drained_claude"
		lines.append(t.say(key, {"points": int(out["bonus"])}))
	return lines


static func end_lines(t: Tables, ev: Dictionary, karma: String, mode: String, lost_move: String) -> Array[String]:
	var lines: Array[String] = []
	match String(ev["result"]):
		"won":
			if int(ev["karma_energy"]) > 0:
				lines.append(t.say("fight_more_energy"))
			lines.append(t.say("fight_won", {"guna": t.karma_by_name[karma]["guna"]}))
		"lost":
			if mode == "kid":
				lines.append(t.say("fight_lost_kid"))
			elif lost_move != "":
				lines.append(t.say("fight_lost_taken"))
			else:
				lines.append(t.say("fight_lost"))
		"tie":
			lines.append(t.say("tie_title"))
	return lines
