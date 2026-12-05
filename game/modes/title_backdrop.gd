class_name TitleBackdrop
extends Node3D
## The title page background: the swastika dungeon animating behind the menu
## (REQ-START-04, -05). First the full view with Siddhashila, straight from above,
## with no roofs; then the camera tilts down and the roofs appear while it tilts, with
## no pause; then a walk over the whole swastika with its roofs; then it loops. Drawn
## live from the same dungeon, not a video file (TECHNICAL_DESIGN.md 2.6).

var dungeon: Dungeon
var camera: Camera3D
var time := 0.0
var roof_order: Array[Node3D] = []
const TOP_SECONDS := 6.0
const TILT_SECONDS := 5.0
const WALK_SECONDS := 22.0


static func make(t: Tables, map: LayoutMap) -> TitleBackdrop:
	var b := TitleBackdrop.new()
	var env := WorldEnvironment.new()
	env.environment = Look.environment(Color("#1b1f45"))
	env.environment.fog_density = 0.002
	b.add_child(env)
	b.add_child(Look.sun())
	b.dungeon = Dungeon.make(t, map)
	b.add_child(b.dungeon)
	b.dungeon.show_progress([], false, false)
	b.camera = Camera3D.new()
	b.camera.fov = 50
	b.camera.far = 400
	b.add_child(b.camera)
	b.camera.current = true
	# Roofs appear from the near end outward as the camera tilts.
	b.roof_order = b.dungeon.roofs.duplicate()
	b.roof_order.sort_custom(func(x: Node3D, y: Node3D) -> bool: return x.position.z > y.position.z)
	return b


func _process(delta: float) -> void:
	if not visible:
		return
	time = fmod(time + delta, TOP_SECONDS + TILT_SECONDS + WALK_SECONDS)
	var top_pos := Vector3(0, 118, -10)
	var top_look := Vector3(0, 0, -10.01)
	var low_pos := Vector3(0, 26, 46)
	var low_look := Vector3(0, 0, 0)
	if time < TOP_SECONDS:
		_show_roofs(0.0)
		camera.position = top_pos
		camera.look_at(top_look, Vector3(0, 0, -1))
	elif time < TOP_SECONDS + TILT_SECONDS:
		var p := smoothstep(0.0, 1.0, (time - TOP_SECONDS) / TILT_SECONDS)
		_show_roofs(p)
		camera.position = top_pos.lerp(low_pos, p)
		camera.look_at(top_look.lerp(low_look, p), Vector3(0, 0, -1).lerp(Vector3.UP, p).normalized())
	else:
		_show_roofs(1.0)
		var w := (time - TOP_SECONDS - TILT_SECONDS) / WALK_SECONDS
		var a := w * TAU
		var r := 46.0 - 14.0 * sin(w * TAU * 2.0)
		var pos := Vector3(sin(a) * r, 22.0 + 4.0 * cos(a * 2.0), cos(a) * r)
		if w < 0.08:
			pos = low_pos.lerp(pos, w / 0.08)
		camera.position = pos
		camera.look_at(Vector3(0, 0, -6), Vector3.UP)


func _show_roofs(frac: float) -> void:
	var n := int(round(frac * roof_order.size()))
	for i in range(roof_order.size()):
		roof_order[i].visible = i < n
