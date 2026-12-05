class_name FightState
extends RefCounted
## A whole fight as plain data. The fight screen asks it to play a round and then
## shows the events it returns, so what the child sees is what the tests check
## (TECHNICAL_DESIGN.md 2.4).

var karma: String = ""
var signature: String = ""
var child_left: Array[String] = []
var karma_left: Array[String] = []
var child_four: Array[String] = []
var karma_four: Array[String] = []
var boosted: Array[String] = []      # the child's boosted moves
var child_energy: int = 6
var karma_energy: int = 6
var round_no: int = 0                # rounds played so far
var rounds: int = 4
var result: String = ""              # "", "won", "lost", "tie"
var events: Array[Dictionary] = []


static func start(t: Tables, karma_name: String, child_moves: Array, karma_moves: Array, boosted_moves: Array) -> FightState:
	var f := FightState.new()
	f.karma = karma_name
	f.signature = String(t.karma_by_name[karma_name]["signature"])
	for m in child_moves:
		f.child_left.append(String(m))
		f.child_four.append(String(m))
	for m in karma_moves:
		f.karma_left.append(String(m))
		f.karma_four.append(String(m))
	for m in boosted_moves:
		f.boosted.append(String(m))
	f.child_energy = int(t.fight.get("starting_energy", 6))
	f.karma_energy = f.child_energy
	f.rounds = int(t.fight.get("rounds", 4))
	return f


func is_over() -> bool:
	return result != ""


## Plays one round. child_move must be one of child_left, or "" when none is left.
## The karma plays one of its remaining moves at random (its blind pick, REQ-FIGHT-03).
func play_round(t: Tables, child_move: String, rng: RandomNumberGenerator) -> Dictionary:
	var karma_move := karma_left[rng.randi_range(0, karma_left.size() - 1)]
	return play_round_with(t, child_move, karma_move)


## The same, with the karma's move given (tests, and the simulator's worked fights).
func play_round_with(t: Tables, child_move: String, karma_move: String) -> Dictionary:
	if is_over():
		return {}
	if child_move != "" and not child_left.has(child_move):
		push_error("move not available: " + child_move)
		return {}
	if child_move == "" and not child_left.is_empty():
		push_error("a move must be played while one is left")
		return {}
	if not karma_left.has(karma_move):
		push_error("karma move not available: " + karma_move)
		return {}
	var cb := boosted.has(child_move)
	var kb := karma_move == signature    # the karma's own signature is boosted (REQ-FIGHT-13)
	var r := FightRules.round_result(t, child_move, karma_move, cb, kb, child_energy, karma_energy)
	child_left.erase(child_move)
	karma_left.erase(karma_move)
	round_no += 1
	child_energy = int(r["child_energy"])
	karma_energy = int(r["karma_energy"])
	result = FightRules.outcome(child_energy, karma_energy, round_no, rounds)
	r["round"] = round_no
	r["child_move"] = child_move
	r["karma_move"] = karma_move
	r["child_boosted"] = cb
	r["karma_boosted"] = kb
	r["result"] = result
	events.append(r)
	return r
