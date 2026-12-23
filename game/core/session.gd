class_name Session
extends RefCounted
## The chosen child and the run in progress (TECHNICAL_DESIGN.md 2.5). The only part
## that changes them, always through rules/, and it saves after every change that
## the design lists (4.3).

static var profiles: Array[Dictionary] = []
static var kept: Array = []
static var bad_files: Array[String] = []
static var current: Dictionary = {}
static var run: RunState
static var rng := RandomNumberGenerator.new()
static var loaded := false
static var last_save_sound := -10000
static var position_source: Callable    # where the cube is now, saved with the run (DEC-101)
## A save the computer did not keep (the exe and Mac version; the web has WebGuard):
## the disk full, the folder locked. Told once, and the Stop box stops saying "saved"
## (close test, 9 Dec: with the disk full every save failed and nothing said so).
static var pc_save_failed := false
static var failed_box_shown := false


static func t() -> Tables:
	return Game.tables()


static func load_all() -> void:
	var r := SaveStore.load_profiles(t())
	profiles = r["profiles"]
	bad_files = r["bad"]
	kept = SaveStore.load_kept()
	# Removing a player keeps their Hall of Fame place first, then deletes their file.
	# Closed between the two, the player is still here and kept as well: shown once
	# (close test, 9 Dec).
	var live := {}
	for p in profiles:
		live[String(p["id"])] = true
	kept = kept.filter(func(k: Dictionary) -> bool: return not live.has(String(k.get("key", ""))))
	rng.randomize()
	loaded = true


static func ensure_loaded() -> void:
	if not loaded:
		load_all()


## Names still taken on this computer: players, and removed players who keep a
## Hall of Fame place (DEC-106, DEC-114).
static func taken_names() -> Array:
	var out := []
	for p in profiles:
		out.append(p["name"])
	for k in kept:
		out.append(k["name"])
	return out


## Makes a player. Returns "" or the text key of the problem.
static func make_player(name: String, colour: String) -> String:
	var clean := Names.filter(name.strip_edges()).strip_edges()
	var problem := Names.check(clean, taken_names())
	if problem != "":
		return problem
	var n := SaveStore.next_count()
	var p := {"save_version": SaveCodec.VERSION, "id": "p%d_%d" % [n, rng.randi_range(1000, 9999)],
		"name": clean, "colour": colour, "made_order": n, "latest": null, "best": {}, "run": null}
	profiles.append(p)
	SaveStore.save_profile(p)
	SaveStore.set_last_player(String(p["id"]))
	current = p
	run = null
	return ""


static func fame_entries() -> Array:
	var out := []
	for p in profiles:
		out.append({"key": p["id"], "name": p["name"], "colour": p["colour"], "best": p.get("best", {})})
	out.append_array(kept)
	return out


## Removes a player after the 20-second hold (REQ-START-10). A Hall of Fame place
## stays (DEC-101); with no place the name is free again (DEC-114).
static func remove_player(id: String) -> void:
	for i in range(profiles.size()):
		if profiles[i]["id"] == id:
			var p: Dictionary = profiles[i]
			if HallOfFame.has_place(fame_entries(), id):
				kept.append({"key": id, "name": p["name"], "colour": p["colour"], "best": p.get("best", {})})
				SaveStore.save_kept(kept)
			profiles.remove_at(i)
			SaveStore.remove_profile(id)
			if current.get("id", "") == id:
				current = {}
				run = null
			return


## Opens a player. A run left during a fight is settled here (DEC-080, DEC-105):
## nothing is shown.
static func choose(id: String) -> void:
	for p in profiles:
		if p["id"] == id:
			current = p
			SaveStore.set_last_player(id)
			run = null
			if p.get("run") is Dictionary:
				run = RunState.from_dict(t(), p["run"])
				if not run.fight_mark.is_empty():
					run.settle_left_fight(t(), rng)
					save()
			return


static func has_run() -> bool:
	return run != null and not run.finished


static func start_run(mode: String, moves: Array) -> void:
	run = RunState.begin(t(), mode, moves)
	save()


## Restart: the unfinished run is dropped; the best stays (REQ-SAVE-05, -06).
static func drop_run() -> void:
	run = null
	save()


## quiet: no "saved" sound this time (a save made a moment before the usual one,
## which still plays it).
static func save(quiet := false) -> void:
	if current.is_empty():
		return
	if run != null:
		if position_source.is_valid():
			run.position = position_source.call()
		current["run"] = run.to_dict()
	else:
		current["run"] = null
	var kept_ok := SaveStore.save_profile(current)
	if not OS.has_feature("web"):
		# A later save that works (space freed) clears it again.
		pc_save_failed = not kept_ok
	if pc_save_failed:
		if not failed_box_shown and Main.instance != null and Main.instance.top != null:
			failed_box_shown = true
			Dialogs.message(Main.instance.top, [t().say("pc_save_failed_claude")], t().say("card_go_claude"), func() -> void: pass)
	# No "saved" sound for a save that was not kept.
	if quiet or pc_save_failed:
		return
	var now := Time.get_ticks_msec()
	if now - last_save_sound > 4000:
		last_save_sound = now
		Sound.play("save_done")


## A finished run: Moksha, the time bonus, latest and best (REQ-SCORE-06, -07, -11).
static func finish_run() -> Dictionary:
	var end := run.finish(t())
	var seconds := int(floor(run.combat_seconds))
	var res := Results.finish_run(current, run.mode, run.score(), seconds, SaveStore.next_count())
	end.merge(res)
	end["score"] = run.score()
	end["seconds"] = seconds
	end["mode"] = run.mode
	end["scored"] = run.scored.duplicate()
	end["kevalgyan"] = run.kevalgyan
	# Kept until the end page has been seen, so a game closed during the ending still
	# shows the child their score and the Hall of Fame next time (2026-12-09).
	current["pending_end"] = SaveCodec.clean_end(end)
	run = null
	save()
	return end


## A finished run whose end page was not seen yet, or {}.
static func pending_end() -> Dictionary:
	var e = current.get("pending_end", null)
	return e if e is Dictionary else {}


static func clear_pending_end() -> void:
	if current.has("pending_end"):
		current.erase("pending_end")
		save()


## A fight opens after the pop-up: the pop-up time counts (DEC-046), and the mark
## that says "a fight is open" is saved (DEC-080).
static func fight_begin(karma: String, popup_seconds: float) -> void:
	run.add_combat_time(popup_seconds)
	run.fight_started(karma)
	save()


## After each finished round the clock is saved with the mark (DEC-101).
static func fight_round(seconds: float) -> void:
	run.add_combat_time(seconds)
	save()


static func fight_end(karma: String, result: String, four: Array, child_energy: int = -1, karma_energy: int = -1) -> Dictionary:
	var out := run.fight_ended(t(), karma, result, four, rng, child_energy, karma_energy)
	save()
	return out


## Esc in a fight, confirmed: standard mode counts it as lost at once; kid mode
## loses nothing (DEC-086).
static func fight_left(karma: String, four: Array) -> Dictionary:
	if run.mode == "standard":
		return fight_end(karma, "lost", four)
	run.fight_mark = {}
	save()
	return {}


## A puzzle solved one way: the move, the points, then saved (REQ-SAVE-07).
static func puzzle_solved(room: int, way: String) -> Dictionary:
	var out := run.solve_puzzle(t(), room, way)
	save()
	return out
