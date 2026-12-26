class_name TitleBackdrop
extends Node3D
## The title page background: the swastika dungeon animating behind the menu
## (REQ-START-04, -05). First the full view with Siddhashila, straight from above,
## with no roofs; then the camera tilts down and the roofs appear while it tilts, with
## no pause; then it walks inside, through the hall and along a corridor with its
## lanterns into a karma room, as the approved video does; then it loops. Before
## (owner's list, 9 Dec, "i_titlefly") it only flew over the roofs. Drawn live from
## the same dungeon, not a video file (TECHNICAL_DESIGN.md 2.6).

var dungeon: Dungeon
var camera: Camera3D
var time := 0.0
var roof_order: Array[Node3D] = []
var path_len := 0.0
var roofs_shown := -1.0
## Behind the other flat pages it rests: a quiet place to look out from, hardly moving.
var resting := false
var rest_time := 0.0
var hall_roof: Node3D            # kept away while the camera comes down through it
const TOP_SECONDS := 6.0
const TILT_SECONDS := 5.0
## The view from above: high enough, and moved a little, that the whole dungeon sits
## between the title sign and the credit lines (owner's list, 9 Dec, "i_titletop").
const TOP_POS := Vector3(0, 130, -6.6)
const EYE := 2.1                 # metres: the walk is at a child's eye height, under the roofs
const LOOK_Y := 1.5
const LOOK_AHEAD := 4.0          # metres along the path the camera looks toward
const WALK_SPEED := 2.4          # metres a second
const REST_POS := Vector3(24, 11, 30)
const REST_LOOK := Vector3(-16, 9.6, 14)
## The walk: from the hall's south side north along the North Arm, east at its end
## and into the Jnanavaraniya Room (the same way as the speed walk, look_check.gd).
## It starts near the hall's middle, so the way down from above ends in the open hall and
## not in front of the stone over the north door (2026-12-26).
const WALK := [Vector2(0, -1.6), Vector2(0, -20), Vector2(0, -31.5), Vector2(11.5, -31.5), Vector2(11.5, -26.5)]


static func make(t: Tables, map: LayoutMap) -> TitleBackdrop:
	var b := TitleBackdrop.new()
	var env := WorldEnvironment.new()
	env.environment = Look.dungeon_environment()
	env.environment.fog_density = 0.002
	b.add_child(env)
	b.dungeon = Dungeon.make(t, map)
	b.add_child(b.dungeon)
	b.dungeon.show_progress([], false, false)
	# The signs and room names are left out behind the title page: down the North Arm
	# they peeped out under the title sign (play test 2, 9 Dec).
	b.dungeon.signs_off = true
	for s in b.dungeon.door_signs:
		s.visible = false
	for s in b.dungeon.name_labels:
		s.visible = false
	b.camera = Camera3D.new()
	b.camera.fov = 50
	WideView.under(b.camera)
	b.camera.near = 0.1
	b.camera.far = 400
	b.add_child(b.camera)
	b.camera.current = true
	# Roofs appear from the near end outward as the camera tilts.
	b.roof_order = b.dungeon.roofs.duplicate()
	b.roof_order.sort_custom(func(x: Node3D, y: Node3D) -> bool: return x.position.z > y.position.z)
	var w0: Vector2 = WALK[0]
	for r in b.roof_order:
		if b.hall_roof == null or Vector2(r.position.x, r.position.z).distance_to(w0) < Vector2(b.hall_roof.position.x, b.hall_roof.position.z).distance_to(w0):
			b.hall_roof = r
	for i in range(WALK.size() - 1):
		b.path_len += (WALK[i] as Vector2).distance_to(WALK[i + 1])
	return b


## How long one loop takes, in seconds.
func loop_seconds() -> float:
	return TOP_SECONDS + TILT_SECONDS + path_len / WALK_SPEED


## The point s metres along the walk (held at its ends).
func walk_point(s: float) -> Vector2:
	var left := clampf(s, 0.0, path_len)
	for i in range(WALK.size() - 1):
		var a: Vector2 = WALK[i]
		var b: Vector2 = WALK[i + 1]
		var d := a.distance_to(b)
		if left <= d:
			return a.lerp(b, left / d)
		left -= d
	return WALK[WALK.size() - 1]


## Where the camera is and what it looks at, s metres along the walk. Near the end it
## keeps looking the way the last stretch goes.
func walk_view(s: float) -> Array[Vector3]:
	var p := walk_point(s)
	var q := walk_point(s + LOOK_AHEAD)
	if p.distance_to(q) < LOOK_AHEAD * 0.5:
		var a: Vector2 = WALK[WALK.size() - 2]
		var b: Vector2 = WALK[WALK.size() - 1]
		q = p + (b - a).normalized() * LOOK_AHEAD
	return [Vector3(p.x, EYE, p.y), Vector3(q.x, LOOK_Y, q.y)]


func _process(delta: float) -> void:
	if not visible:
		return
	if resting:
		_rest(delta)
		return
	time = fmod(time + delta, loop_seconds())
	var top_look := TOP_POS - Vector3(0, TOP_POS.y, 0.01)
	var start := walk_view(0.0)
	if time < TOP_SECONDS:
		_show_roofs(0.0)
		camera.position = TOP_POS
		camera.look_at(top_look, Vector3(0, 0, -1))
	elif time < TOP_SECONDS + TILT_SECONDS:
		var p := smoothstep(0.0, 1.0, (time - TOP_SECONDS) / TILT_SECONDS)
		_show_roofs(p)
		hall_roof.visible = false
		camera.position = TOP_POS.lerp(start[0], p)
		camera.look_at(top_look.lerp(start[1], p), Vector3(0, 0, -1).lerp(Vector3.UP, p).normalized())
	else:
		_show_roofs(1.0)
		var view := walk_view((time - TOP_SECONDS - TILT_SECONDS) * WALK_SPEED)
		camera.position = view[0]
		camera.look_at(view[1], Vector3.UP)


## The quiet view behind the players, mode, moves and goal pages: the dungeon over the
## clouds, swaying slowly as if seen from a small boat.
func _rest(delta: float) -> void:
	rest_time += delta
	_show_roofs(1.0)
	hall_roof.visible = true
	camera.position = REST_POS + Vector3(0.8 * sin(rest_time * 0.11), 0.25 * sin(rest_time * 0.17), 0)
	camera.look_at(REST_LOOK, Vector3.UP)


## The roofs come in softly, all together, while the camera comes down (owner,
## 2026-11-22: "The roofs appear naturally while the camera tilts down"). One by one they
## had looked half loaded (2026-12-26).
func _show_roofs(frac: float) -> void:
	var a := smoothstep(0.62, 0.90, frac)
	if absf(a - roofs_shown) < 0.001:
		return
	roofs_shown = a
	dungeon.fade_roofs(roof_order, a)
