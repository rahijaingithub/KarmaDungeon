class_name RunState
extends RefCounted
## A run in progress as plain facts (TECHNICAL_DESIGN.md 4.2; REQ-SAVE-02), and the
## only ways it may change. Every change that gives points goes through award(), so
## each item scores once and points are never taken away (REQ-SCORE-08, -12).

var mode: String = "kid"                 # "kid" or "standard"
var starting: Array[String] = []
var held: Array[String] = []             # in the order won
var defeated: Array[String] = []         # in the order defeated (REQ-KEV-01)
var kevalgyan: bool = false
var bridges: Dictionary = {}             # bridge id -> {"tried": bool, "crossed": bool, "falls": int}
var room_won: Dictionary = {}            # see MapState
var scored: Dictionary = {}              # item -> points given
var combat_seconds: float = 0.0
var last_four: Array[String] = []
var hall_message_shown: bool = false
var position: Dictionary = {}            # where the cube was at the last save
var fight_mark: Dictionary = {}          # {"karma": name} while a fight is open (DEC-080)
var finished: bool = false
var keval_seen: bool = false            # the Kevalgyan message was shown and closed


static func begin(t: Tables, run_mode: String, start_moves: Array) -> RunState:
	var r := RunState.new()
	r.mode = run_mode if run_mode == "standard" else "kid"
	for m in start_moves:
		if t.is_move(String(m)) and not r.held.has(String(m)):
			r.starting.append(String(m))
			r.held.append(String(m))
	return r


func score() -> int:
	var s := 0
	for k in scored:
		s += int(scored[k])
	return s


## Gives points for an item once. Returns the points given now (0 if already given).
func award(item: String, points: int) -> int:
	if scored.has(item) or points <= 0:
		return 0
	scored[item] = points
	return points


func boosted(t: Tables) -> Array[String]:
	return Boosts.boosted_moves(t, defeated)


func is_defeated(karma: String) -> bool:
	return defeated.has(karma)


## Adds a move won in its room. Returns true when it is new.
func gain_move(t: Tables, move: String) -> bool:
	var room := t.room_of_move(move)
	if room > 0:
		MapState.mark(room_won, room, move)
	if held.has(move) or not t.is_move(move):
		return false
	held.append(move)
	return true


func lose_move(move: String) -> void:
	held.erase(move)


func enter_room(t: Tables, room: int) -> void:
	MapState.on_enter(t, room_won, room, held)


## A quiz answer (REQ-QUIZ-02 to -06; REQ-SCORE-02, -12). choice: one of
## Rewards.quiz_choices(). Returns {kind, karma, move, new, points, lost}.
func answer_quiz(t: Tables, choice: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var out := {"kind": String(choice.get("result", "none")), "karma": String(choice.get("karma", "")),
		"move": "", "new": false, "points": 0, "lost": ""}
	match out["kind"]:
		"right":
			var move := String(choice.get("move", ""))
			out["move"] = move
			out["new"] = gain_move(t, move)
			if out["new"]:
				out["points"] = award("quiz:" + move, int(t.scoring.get("quiz_right", 25)))
		"wrong":
			var lost := MoveLoss.quiz_strip(held, rng)
			if lost != "":
				lose_move(lost)
			out["lost"] = lost
	return out


## A puzzle solved one way (REQ-PUZ-05 to -07; REQ-SCORE-03, -12).
## Returns {move, new, points}.
func solve_puzzle(t: Tables, room: int, way: String) -> Dictionary:
	var move := Rewards.puzzle_move(t, room, way)
	var out := {"move": move, "new": false, "points": 0}
	if move == "":
		return out
	out["new"] = gain_move(t, move)
	if out["new"]:
		out["points"] = award("puzzle:" + move, int(t.scoring.get("puzzle_move", 50)))
	return out


## A bridge crossing ended, crossed or fallen (REQ-BRIDGE-10; REQ-SCORE-04, -05).
## The bonus comes only when the very first try at that bridge succeeds.
func bridge_done(t: Tables, bridge_id: String, crossed: bool) -> int:
	var b: Dictionary = bridges.get(bridge_id, {"tried": false, "crossed": false})
	var first := not bool(b["tried"])
	b["tried"] = true
	b["falls"] = int(b.get("falls", 0)) + (0 if crossed else 1)
	var points := 0
	if crossed:
		b["crossed"] = true
		if first:
			var table_key := "bridge_first_try_after_kevalgyan" if kevalgyan else "bridge_first_try"
			points = award("bridge:" + bridge_id, int(t.scoring.get(table_key, {}).get(mode, 0)))
	bridges[bridge_id] = b
	return points


## Falls on this bridge in this run, for the "Falls" line under the lean bar.
func bridge_falls(bridge_id: String) -> int:
	return int(bridges.get(bridge_id, {}).get("falls", 0))


func fight_started(karma: String) -> void:
	fight_mark = {"karma": karma}


## Adds finished-round time to the combat clock (REQ-SCORE-09; DEC-101).
func add_combat_time(seconds: float) -> void:
	if seconds > 0.0:
		combat_seconds += seconds


## A fight ended. result: "won", "lost" or "tie". child_energy and karma_energy are
## the energies at the end (-1: not known). Returns {points, bonus, bonus_kind, guna,
## lost, kevalgyan, keval_points, moksha}.
func fight_ended(t: Tables, karma: String, result: String, four: Array, rng: RandomNumberGenerator, child_energy: int = -1, karma_energy: int = -1) -> Dictionary:
	fight_mark = {}
	last_four.clear()
	for m in four:
		last_four.append(String(m))
	var out := {"points": 0, "bonus": 0, "bonus_kind": "", "guna": "", "lost": "", "kevalgyan": false, "keval_points": 0, "moksha": false}
	match result:
		"won":
			if not defeated.has(karma):
				defeated.append(karma)
				out["points"] = award("karma:" + karma, int(t.scoring.get("karma_defeated", 100)))
				out["bonus_kind"] = fight_bonus_kind(t, child_energy, karma_energy)
				if out["bonus_kind"] != "":
					out["bonus"] = award("bonus:" + karma, int(t.scoring.get("fight_bonus", {}).get(out["bonus_kind"], 0)))
				out["guna"] = String(t.karma_by_name[karma]["guna"])
				if Kevalgyan.reached_now(t, defeated):
					kevalgyan = true
					out["kevalgyan"] = true
					out["keval_points"] = award("kevalgyan", int(t.scoring.get("kevalgyan", 200)))
				out["moksha"] = defeated.size() >= t.karmas.size()
		"lost":
			out["lost"] = MoveLoss.after_lost_fight(t, mode, held, rng)
			if out["lost"] != "":
				lose_move(out["lost"])
	return out


## The bonus for a won fight (owner, 2026-12-22): "knockout" when the karma's energy
## reached 0 while the child's was still full (100 in all, not 50 + 100: owner, "100
## in all"); "drained" when the karma's energy reached 0 otherwise (50); "" for a win
## on more energy after the last round.
static func fight_bonus_kind(t: Tables, child_energy: int, karma_energy: int) -> String:
	if karma_energy != 0 or child_energy < 0:
		return ""
	if child_energy >= int(t.fight.get("starting_energy", 6)):
		return "knockout"
	return "drained"


## Opening a run that still carries a fight mark: the game was closed during that
## fight (DEC-080, DEC-087, DEC-105). Standard mode: counted as lost. Kid mode:
## nothing. Returns the move lost, or "".
func settle_left_fight(t: Tables, rng: RandomNumberGenerator) -> String:
	if fight_mark.is_empty():
		return ""
	var karma := String(fight_mark.get("karma", ""))
	fight_mark = {}
	if mode != "standard" or karma == "":
		return ""
	var lost := MoveLoss.after_lost_fight(t, mode, held, rng)
	if lost != "":
		lose_move(lost)
	return lost


## All eight karmas are defeated but the run is not finished: Moksha and the ending
## are still to come (the game was closed between the last win and the ending).
func needs_moksha(t: Tables) -> bool:
	return not finished and defeated.size() >= t.karmas.size()


## Kevalgyan was reached but its message was never closed (the game was closed while
## the cube glowed or the message showed).
func keval_unseen() -> bool:
	return kevalgyan and not keval_seen


## Moksha and the time bonus, given once when all eight karmas are defeated
## (REQ-SCORE-06, -07). Returns {moksha, time_bonus}.
func finish(t: Tables) -> Dictionary:
	finished = true
	var m := award("moksha", int(t.scoring.get("moksha", 300)))
	var bonus := maxi(0, int(t.scoring.get("time_bonus_start", 600)) - int(floor(combat_seconds)))
	var tb := award("time_bonus", bonus)
	return {"moksha": m, "time_bonus": tb}


func to_dict() -> Dictionary:
	return {
		"mode": mode, "starting": starting.duplicate(), "held": held.duplicate(),
		"defeated": defeated.duplicate(), "kevalgyan": kevalgyan, "bridges": bridges.duplicate(true),
		"room_won": room_won.duplicate(true), "scored": scored.duplicate(),
		"combat_seconds": combat_seconds, "last_four": last_four.duplicate(),
		"hall_message_shown": hall_message_shown, "position": position.duplicate(),
		"fight_mark": fight_mark.duplicate(), "finished": finished, "keval_seen": keval_seen,
	}


## A saved place in the dungeon: x, z and the facing, each a number, or nothing at
## all when x or z is missing or not a number (code read, 9 Dec).
static func clean_position(pos: Dictionary) -> Dictionary:
	if not (SaveRead.is_number(pos.get("x", null)) and SaveRead.is_number(pos.get("z", null))):
		return {}
	return {"x": SaveRead.num(pos["x"]), "z": SaveRead.num(pos["z"]), "yaw": SaveRead.num(pos.get("yaw", PI), PI)}


## Builds a run from saved facts. Unknown moves and karmas are dropped, so a changed
## data file cannot break an old save (TECHNICAL_DESIGN.md 4.5).
static func from_dict(t: Tables, d: Dictionary) -> RunState:
	var r := RunState.new()
	r.mode = "standard" if SaveRead.text(d.get("mode", "kid")) == "standard" else "kid"
	for m in SaveRead.list(d.get("starting", [])):
		if t.is_move(str(m)):
			r.starting.append(str(m))
	for m in SaveRead.list(d.get("held", [])):
		if t.is_move(str(m)) and not r.held.has(str(m)):
			r.held.append(str(m))
	for k in SaveRead.list(d.get("defeated", [])):
		if t.karma_by_name.has(str(k)) and not r.defeated.has(str(k)):
			r.defeated.append(str(k))
	r.kevalgyan = SaveRead.flag(d.get("kevalgyan", false)) and Kevalgyan.reached(t, r.defeated)
	var br = d.get("bridges", {})
	if br is Dictionary:
		for k in br:
			var v = br[k]
			if v is Dictionary:
				r.bridges[str(k)] = {"tried": SaveRead.flag(v.get("tried", false)), "crossed": SaveRead.flag(v.get("crossed", false)),
					"falls": maxi(0, SaveRead.int_of(v.get("falls", 0)))}
	var rw = d.get("room_won", {})
	if rw is Dictionary:
		for k in rw:
			if rw[k] is Array and str(k).is_valid_int():
				for m in rw[k]:
					if t.is_move(str(m)):
						MapState.mark(r.room_won, int(str(k)), str(m))
	var sc = d.get("scored", {})
	if sc is Dictionary:
		for k in sc:
			r.scored[str(k)] = maxi(0, SaveRead.int_of(sc[k]))
	r.combat_seconds = maxf(0.0, SaveRead.num(d.get("combat_seconds", 0.0)))
	for m in SaveRead.list(d.get("last_four", [])):
		if t.is_move(str(m)):
			r.last_four.append(str(m))
	r.hall_message_shown = SaveRead.flag(d.get("hall_message_shown", false))
	var pos = d.get("position", {})
	if pos is Dictionary:
		r.position = clean_position(pos)
	var fm = d.get("fight_mark", {})
	if fm is Dictionary and t.karma_by_name.has(str(fm.get("karma", ""))):
		r.fight_mark = {"karma": str(fm["karma"])}
	r.finished = SaveRead.flag(d.get("finished", false))
	# Saves made before this field: a run with Kevalgyan had its message shown then.
	r.keval_seen = r.kevalgyan and SaveRead.flag(d.get("keval_seen", true), true)
	return r
