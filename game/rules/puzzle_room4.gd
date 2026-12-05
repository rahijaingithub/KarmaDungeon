class_name PuzzleRoom4
extends GridWalker
## Room 4, two ways (REQ-PUZ-12, -15 to -18; DEC-055, DEC-056, DEC-063). Numbers:
## data/puzzles.json "room4" (from the approved puzzle sample, lines 724-845). Shapes go round the room in
## a pack, once every 10 seconds. The lane along the middle row is safe for about
## 1.3 seconds of each lap (the pack's angle between 27 and 75 degrees) and is shown
## green then, in both modes, for the same time. A bump from a shape sends the cube
## back to the door; nothing is lost.
## Way "quiet_pad": stand on the centre pad and press nothing; the pad fills with
## light, and any press drains it (Jelly). Way "clear_lane": reach the far pad (Dash).

var lap := 0.0
var pack_step := 0.0
var shape_count := 0
var ring := 0.0
var cell_size := 0.0
var start := Vector2i.ZERO
var far_pad := Vector2i.ZERO
var pad_centre := Vector2.ZERO
var pad_radius := 0.0                  # in squares
var fill_rate := 0.0                   # sample: 0.2 to 1.0 in 4 s
var drain_rate := 0.0                  # sample: 0.5 to 0.2 in 1.8 s
var safe_from := 0.0
var safe_to := 0.0

var theta := 0.0                       # the pack's angle
var fill := 0.0
var solved := ""
var pressing := false                  # set by the view: any key, button, stick or click this moment


func _init(cfg: Dictionary) -> void:
	use_grid(cfg["grid"])
	cell_size = float(cfg["grid"]["cell"])
	var p: Dictionary = cfg["room4"]
	lap = float(p["lap_seconds"])
	pack_step = float(p["pack_step_degrees"]) * PI / 180.0
	shape_count = int(p["shapes"])
	ring = float(p["ring"])
	start = to_cell(p["start"])
	far_pad = to_cell(p["far_pad"])
	pad_centre = Vector2(to_cell(p["pad_centre"]))
	pad_radius = float(p["pad_radius"]) / cell_size
	fill_rate = float(p["fill_rate"])
	drain_rate = float(p["drain_rate"])
	safe_from = float(p["safe_from_degrees"])
	safe_to = float(p["safe_to_degrees"])
	theta = float(p["first_angle"])
	cols = 9
	rows = 5
	door = start
	reset()


func reset() -> void:
	fill = 0.0
	solved = ""
	place(start)


func ask(_from: Vector2i, to: Vector2i, _dir: Vector2i) -> String:
	if solved != "" or not inside(to) or to.y < 1 or to.y > 3:
		return "block"
	return "go"


func arrived(cell: Vector2i) -> void:
	if cell == far_pad and solved == "":
		solved = "clear_lane"


func on_pad() -> bool:
	return dur <= 0.0 and Vector2(c, r).distance_to(pad_centre) <= pad_radius


## The pack angle in degrees, 0 to 360.
func pack_degrees() -> float:
	return fposmod(theta, TAU) * 180.0 / PI


## The lane is safe to start across (the sample's laneSafe), and so green.
func lane_safe() -> bool:
	var d := pack_degrees()
	return d > safe_from and d < safe_to and not on_pad()


## Where each shape is, in world units around the room's centre (x, z).
func shape_points() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in range(shape_count):
		var a := -(theta + i * pack_step)
		out.append(Vector2(cos(a) * ring, sin(a) * ring))
	return out


func world_of(p: Vector2) -> Vector2:
	return Vector2(-6.0 + p.x * cell_size, -3.0 + p.y * cell_size)


func advance(dt: float, dir: Vector2i) -> void:
	theta += dt * TAU / lap
	super.advance(dt, dir)
	if solved != "":
		return
	if on_pad():
		# Any press drains the light (DEC-063); still and quiet, it fills.
		if pressing or dir != Vector2i.ZERO:
			fill = maxf(0.0, fill - drain_rate * dt)
		else:
			fill = minf(1.0, fill + fill_rate * dt)
			if fill >= 1.0:
				solved = "quiet_pad"
		return
	fill = maxf(0.0, fill - drain_rate * dt)
	var w := world_of(pos())
	for s in shape_points():
		if w.distance_to(s) < 0.9:
			send_back()
			events.append("bumped")
			return
