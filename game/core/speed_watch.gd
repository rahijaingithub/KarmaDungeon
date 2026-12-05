class_name SpeedWatch
extends Node
## The game watches its own speed (REQ-PERF-03; TECHNICAL_DESIGN.md 8.5). Under 45
## pictures a second for 3 seconds, it steps the look down one level, and never back
## up in the same sitting. The level reached is kept for the computer. Paused during
## fades and loading and while the tab is hidden. Only looks change.

const CUT := 45.0
const HOLD := 3.0
var slow := 0.0
var paused := false
var warmup := 4.0


func pause(on: bool) -> void:
	paused = on
	slow = 0.0


func _process(delta: float) -> void:
	if paused or Look.level >= 2:
		return
	if warmup > 0.0:
		warmup -= delta
		return
	if not get_window().has_focus():
		slow = 0.0
		return
	if Engine.get_frames_per_second() < CUT:
		slow += delta
	else:
		slow = 0.0
	if slow >= HOLD:
		slow = 0.0
		step_down()


static func step_down() -> void:
	Look.level = mini(2, Look.level + 1)
	Main.change_setting("look_level", Look.level)
	apply_to(Engine.get_main_loop().root)


## Applies the level to everything showing now.
static func apply_to(node: Node) -> void:
	if node is WorldEnvironment:
		var e := (node as WorldEnvironment).environment
		e.glow_enabled = Look.level == 0
		e.ssao_enabled = false
	elif node is DirectionalLight3D:
		(node as DirectionalLight3D).shadow_enabled = Look.level < 2
	elif node is Viewport and Look.level >= 2:
		(node as Viewport).scaling_3d_scale = 0.75
	for c in node.get_children():
		apply_to(c)
