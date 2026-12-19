class_name GridWalker
extends RefCounted
## The cube on a puzzle floor of squares: one square per press, held keys keep
## walking (data/puzzles.json "grid", from prototypes/puzzle_samples/index.html
## lines 309-345: a step takes 0.24 s; 0.86 s on soft sand
## in the sample, doubled to 1.72 s: owner, 2026-12-19). Stepped by time, never by
## pictures (REQ-PERF-02). Every puzzle model is built on it.

var step_time := 0.0          # from data/puzzles.json (use_grid)
var pause_time := 0.0

var cols := 9
var rows := 5
var c := 0                   # the square the cube is on (or leaving)
var r := 0
var to_c := 0
var to_r := 0
var t := 0.0                 # time into the current step
var dur := 0.0               # 0 when standing
var rest := 0.0              # the short pause after a step
var facing := Vector2i(1, 0)
var events: Array[String] = []   # what happened this step, for the view: "step", "bump", ...
var door := Vector2i(0, 0)   # where the cube goes back to
var slow := {}               # soft-sand squares "c,r" -> true
var slow_step := 0.0


## Cells in data files are [column, row].
static func to_cell(a) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1]))


static func to_cells(list) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for a in list:
		out.append(to_cell(a))
	return out


func use_grid(g: Dictionary) -> void:
	step_time = float(g["step_seconds"])
	pause_time = float(g["pause_seconds"])
	slow_step = float(g["sand_step_seconds"])


func place(cell: Vector2i) -> void:
	c = cell.x
	r = cell.y
	to_c = c
	to_r = r
	dur = 0.0
	t = 0.0


func moving() -> bool:
	return dur > 0.0


## Where the cube is now, in squares (between two squares while stepping).
func pos() -> Vector2:
	if dur <= 0.0:
		return Vector2(c, r)
	var k := clampf(t / dur, 0.0, 1.0)
	return Vector2(c, r).lerp(Vector2(to_c, to_r), k)


func inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < cols and cell.y < rows


## What happens when the cube tries to step from `from` to `to`:
## "go", "block" (a bump, it stays). Puzzles override this.
func ask(_from: Vector2i, to: Vector2i, _dir: Vector2i) -> String:
	return "go" if inside(to) else "block"


## Called when a step ends on a square.
func arrived(_cell: Vector2i) -> void:
	pass


## One step of time. dir: the direction held (zero for none).
func advance(dt: float, dir: Vector2i) -> void:
	events.clear()
	if dur > 0.0:
		t += dt
		if t >= dur:
			c = to_c
			r = to_r
			dur = 0.0
			t = 0.0
			rest = pause_time
			arrived(Vector2i(c, r))
		return
	if rest > 0.0:
		rest -= dt
		return
	if dir == Vector2i.ZERO:
		return
	facing = dir
	var from := Vector2i(c, r)
	var to := from + dir
	var answer := ask(from, to, dir)
	if answer == "go":
		to_c = to.x
		to_r = to.y
		dur = slow_step if slow.has("%d,%d" % [to.x, to.y]) else step_time
		t = 0.0
		events.append("step")
	else:
		events.append("bump")
		rest = 0.24


func send_back() -> void:
	place(door)
	events.append("sent_back")
