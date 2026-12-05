class_name PuzzleSweets
extends GridWalker
## Room 2, Rolling Sweets (REQ-PUZ-09, -10). Numbers and squares: data/puzzles.json
## "sweets" (from the approved puzzle sample, lines 520-648). One room: three lanes of sweets rolling in a steady rhythm, three
## floor buttons and a sign, and the far door. A cube that touches a sweet goes back
## to the door it came in by. Way "lanes": reach the far door untouched (Hop Away).
## Way "buttons": step on the buttons in the order the sign shows, which closes the
## chute (Heal). A wrong button pops back up.

var lanes: Array = []                    # the columns sweets roll down
var phase: Array = []
var period := 0.0
var speed := 0.0
var buttons: Dictionary = {}
var order: Array = []
var start := Vector2i.ZERO
var far_door := Vector2i.ZERO
var cell_size := 0.0
var z_start := 0.0                       # sweets enter at the chute, north of row 1
var z_end := 0.0
var hint_slow := 1.0

var time := 0.0                          # the sweets' own clock (runs slower with the hint)
var pressed: Array[String] = []
var chute_closed := false
var solved := ""
var slow_sweets := 1.0                   # kid-mode picture hint: the sweets roll slower
var came_in := Vector2i.ZERO


func _init(cfg: Dictionary) -> void:
	use_grid(cfg["grid"])
	cell_size = float(cfg["grid"]["cell"])
	var p: Dictionary = cfg["sweets"]
	lanes = p["lanes"]
	phase = p["phase"]
	period = float(p["period"])
	speed = float(p["speed"])
	for k in p["buttons"]:
		buttons[k] = to_cell(p["buttons"][k])
	order = p["order"]
	start = to_cell(p["start"])
	far_door = to_cell(p["far_door"])
	z_start = float(p["z_start"])
	z_end = float(p["z_end"])
	hint_slow = float(p["hint_slow"])
	cols = 9
	rows = 5
	door = start
	reset()


func reset() -> void:
	pressed.clear()
	chute_closed = false
	solved = ""
	time = 0.0
	place(start)


func ask(_from: Vector2i, to: Vector2i, _dir: Vector2i) -> String:
	if solved != "" or not inside(to) or to.y < 1 or to.y > 3:
		return "block"
	return "go"


func arrived(cell: Vector2i) -> void:
	for bname in buttons:
		if buttons[bname] == cell and not pressed.has(bname) and not chute_closed:
			if order[pressed.size()] == bname:
				pressed.append(bname)
				events.append("button_ok:" + bname)
				if pressed.size() == order.size():
					chute_closed = true
					solved = "buttons"
			else:
				events.append("button_wrong:" + bname)
	if cell == far_door and solved == "" and not chute_closed:
		solved = "lanes"


## Where each sweet now is: [{lane: column, z: world z}], from the steady rhythm.
func sweets() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if chute_closed:
		return out
	for i in range(lanes.size()):
		var first := float(phase[i])
		var k := 0
		while first + k * period <= time:
			var z := z_start + (time - first - k * period) * speed
			if z <= z_end:
				out.append({"lane": int(lanes[i]), "z": z})
			k += 1
	return out


## The cube's own z on the floor: row r sits at -3 + r * 1.5 (the sample's cz).
func row_z(row: float) -> float:
	return -3.0 + row * cell_size


func advance(dt: float, dir: Vector2i) -> void:
	time += dt * slow_sweets
	super.advance(dt, dir)
	if solved != "":
		return
	var p := pos()
	for s in sweets():
		if absf(p.x - float(s["lane"])) < 0.6 and absf(row_z(p.y) - float(s["z"])) < 0.9:
			send_back()
			events.append("touched")
			return


## The button the kid-mode hint makes blink: the next one in the order.
func next_button() -> String:
	return "" if chute_closed else String(order[pressed.size()])
