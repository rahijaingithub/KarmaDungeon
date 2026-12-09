class_name Results
extends RefCounted
## Latest and best results on a profile (REQ-SCORE-11; REQ-SAVE-05, -06).
## Best score and best time are kept apart for kid mode and standard mode. "Latest"
## changes only when a run is finished.


## Updates the profile for a finished run. counter: the running count for
## "earlier stays higher". Returns {new_best_score, new_best_time}.
static func finish_run(profile: Dictionary, mode: String, score: int, seconds: int, counter: int) -> Dictionary:
	profile["latest"] = {"mode": mode, "score": score, "seconds": seconds}
	if not profile.has("best") or typeof(profile["best"]) != TYPE_DICTIONARY:
		profile["best"] = {}
	var best: Dictionary = profile["best"]
	var b: Dictionary = best.get(mode, {})
	var out := {"new_best_score": false, "new_best_time": false}
	if not b.has("score") or score > int(b["score"]):
		b["score"] = score
		b["score_order"] = counter
		out["new_best_score"] = true
	if not b.has("seconds") or seconds < int(b["seconds"]):
		b["seconds"] = seconds
		b["seconds_order"] = counter
		out["new_best_time"] = true
	best[mode] = b
	# The Hall of Fame marks "New!" only on a real new best, not on a tie (2026-12-09).
	profile["latest"]["new_best"] = out["new_best_score"]
	return out
