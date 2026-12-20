class_name WideView
extends Node
## Put under a 3D camera: in a picture narrower than 16:9 (a 4:3 screen, a 5:4 school
## monitor, a browser window made narrow, a tall window) the camera keeps the 16:9
## picture's width of view and shows more above and below, instead of cutting the
## sides off. In a 4:3 window the walking cube filled the picture, and on a bridge
## or in a fight the far end or the karma was cut off (round 5, 9 Dec). In a wider
## picture it keeps its height of view and shows more at the sides, as before.

const WIDE := 16.0 / 9.0

var fov := 60.0     # the camera's angle of view, top to bottom, in a 16:9 picture


static func under(cam: Camera3D) -> WideView:
	var w := WideView.new()
	w.fov = cam.fov
	cam.add_child(w)
	return w


## [keep_aspect, fov] for a camera whose 16:9 view is `fov` high, in a picture of
## shape `aspect` (width / height).
static func fit(vfov: float, aspect: float) -> Array:
	if aspect >= WIDE - 0.001:
		return [Camera3D.KEEP_HEIGHT, vfov]
	var across := 2.0 * atan(tan(deg_to_rad(vfov) * 0.5) * WIDE)
	return [Camera3D.KEEP_WIDTH, rad_to_deg(across)]


## Changes the angle of view (the walking camera widens it when it stands close).
func set_fov(v: float) -> void:
	if absf(v - fov) < 0.05:
		return
	fov = v
	if is_inside_tree():
		_apply()


func _ready() -> void:
	get_viewport().size_changed.connect(_apply)
	_apply()


func _apply() -> void:
	var cam := get_parent() as Camera3D
	var size := get_viewport().get_visible_rect().size
	if cam == null or size.y <= 0.0:
		return
	var f := fit(fov, size.x / size.y)
	cam.keep_aspect = f[0]
	cam.fov = f[1]
