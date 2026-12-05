class_name PuzzleLamps
extends GridWalker
## Room 1, Covered Lamps (REQ-PUZ-08). Numbers and squares: data/puzzles.json "lamps"
## (from the approved puzzle sample). Three lamps under crates on a floor of 9 x 5
## squares. Walking into a crate slides it one square; it cannot slide into a wall, a
## stone block, the lever or another crate. Way "crates": all three lamps uncovered.
## Way "lever": bump the lever at the back, which lifts every crate. Both give Push.

var lamps: Array[Vector2i] = []
var stones: Array[Vector2i] = []
var lever := Vector2i.ZERO
var start := Vector2i.ZERO
var path: Array[Vector2i] = []
var crates: Array[Vector2i] = []
var solved := ""             # "", "crates" or "lever"
var lifted := false


func _init(cfg: Dictionary) -> void:
	use_grid(cfg["grid"])
	var p: Dictionary = cfg["lamps"]
	lamps = to_cells(p["lamps"])
	stones = to_cells(p["stones"])
	lever = to_cell(p["lever"])
	start = to_cell(p["start"])
	path = to_cells(p["lever_path"])
	cols = 9
	rows = 5
	door = start
	reset()


func reset() -> void:
	crates = lamps.duplicate()
	lifted = false
	solved = ""
	place(start)


func lamp_lit(i: int) -> bool:
	return lifted or not crates.has(lamps[i])


func solid(cell: Vector2i) -> bool:
	return not inside(cell) or stones.has(cell) or cell == lever or (not lifted and crates.has(cell))


func ask(_from: Vector2i, to: Vector2i, dir: Vector2i) -> String:
	if solved != "":
		return "block"
	if to == lever:
		lifted = true
		solved = "lever"
		events.append("lever")
		return "block"
	var k := crates.find(to)
	if k >= 0 and not lifted:
		var beyond := to + dir
		if solid(beyond):
			events.append("crate_stuck:%d" % k)
			return "block"
		crates[k] = beyond
		events.append("crate_moved:%d" % k)
		if all_lit():
			solved = "crates"
		return "go"
	return "block" if solid(to) else "go"


func all_lit() -> bool:
	for i in range(lamps.size()):
		if not lamp_lit(i):
			return false
	return true


## The crate that can move first, for the kid-mode picture hint: one not boxed in
## (the sample's "wobbly" crate).
func free_crate() -> int:
	for i in range(crates.size()):
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var from: Vector2i = crates[i] - d
			if inside(from) and not solid(from) and not solid(crates[i] + d):
				return i
	return -1
