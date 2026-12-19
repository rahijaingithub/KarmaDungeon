class_name PuzzleGates
extends GridWalker
## Room 3, Closing Gates (REQ-PUZ-11). Numbers and squares: data/puzzles.json
## "gates" (from the approved puzzle sample, lines 649-710). Three gates in a row and a sand timer of 9 seconds (4.5 in the
## sample, doubled: owner, 2026-12-18). Each gate shuts when its share of the sand is
## gone (at 3, 6 and 9 s). Soft sand slows the
## cube (1.72 s a square: 0.86 in the sample, doubled with the timer, owner 2026-12-19); firm squares are faster (0.24 s). On a miss the gate shuts,
## the timer turns over, the gates open and the child tries again from the door.
## Reaching the finish ring solves it (Stomp).

var sand_cells: Array[Vector2i] = []
var gates: Array = []             # a gate stands between column g and g + 1
var sand_seconds := 0.0
var start := Vector2i.ZERO
var finish := Vector2i.ZERO
var hint_slow := 1.0

var sand := 0.0                   # 0 to 1: how much of the sand has run
var running := false
var slow_sand := 1.0              # kid-mode picture hint: the sand runs slower
var solved := ""


func _init(cfg: Dictionary) -> void:
	use_grid(cfg["grid"])
	var p: Dictionary = cfg["gates"]
	sand_cells = to_cells(p["sand"])
	gates = p["gates"]
	sand_seconds = float(p["sand_seconds"])
	start = to_cell(p["start"])
	finish = to_cell(p["finish"])
	hint_slow = float(p["hint_slow"])
	cols = 9
	rows = 5
	door = start
	for s in sand_cells:
		slow["%d,%d" % [s.x, s.y]] = true
	reset()


func reset() -> void:
	sand = 0.0
	running = false
	solved = ""
	place(start)


## Whether gate i is shut now.
func shut(i: int) -> bool:
	return sand * 3.0 - i >= 1.0


func ask(from: Vector2i, to: Vector2i, _dir: Vector2i) -> String:
	if solved != "" or not inside(to) or to.y < 1 or to.y > 3:
		return "block"
	for i in range(gates.size()):
		var g := int(gates[i])
		var crosses := (from.x == g and to.x == g + 1) or (from.x == g + 1 and to.x == g)
		if crosses and shut(i):
			# A miss: the timer turns over, the gates open, back to the door.
			events.append("missed")
			sand = 0.0
			running = false
			send_back()
			return "block"
	running = true
	return "go"


func arrived(cell: Vector2i) -> void:
	if cell == finish:
		solved = "gates"
		running = false


func advance(dt: float, dir: Vector2i) -> void:
	if running:
		sand = minf(1.0, sand + dt * slow_sand / sand_seconds)
	super.advance(dt, dir)
