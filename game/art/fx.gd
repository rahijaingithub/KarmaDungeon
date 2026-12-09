class_name Fx
extends RefCounted
## Small effects made in code: dust, sparkles, mist, flames, ice, a cloth, goo.
## CPU particles, as the design chose for the web (TECHNICAL_DESIGN.md 3.1).
## The amount follows the look level (REQ-PERF-03): Middle and Low use half.


static func _burst(at: Node3D, colours: Array, count: int, speed: float, gravity: float, life: float, size: float, up: float = 1.0) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = maxi(2, count if Look.level == 0 else int(count / 2.0))
	p.lifetime = life
	p.direction = Vector3(0, 1, 0)
	p.spread = 70.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, gravity, 0)
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size
	var g := Gradient.new()
	g.set_color(0, Color(colours[0]))
	g.set_color(1, Color(colours[colours.size() - 1], 0.0))
	p.color_ramp = g
	var m := SphereMesh.new()
	m.radius = 0.06
	m.height = 0.12
	m.radial_segments = 6
	m.rings = 3
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material = mat
	p.mesh = m
	p.position = Vector3(0, up, 0)
	at.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


## Karma falls away like dust: dark bits of the karma's own colour (Combat §2).
static func dust(c: Node3D, colour: Color, count: int) -> CPUParticles3D:
	var p := _burst(c, [colour.lightened(0.1), colour.darkened(0.2)], count, 2.2, -3.0, 1.2, 1.4, 0.9)
	p.spread = 120.0
	return p


static func sparkle(c: Node3D, colour: Color) -> void:
	_burst(c, [colour, Color.WHITE], 14, 2.0, 0.5, 0.8, 1.0, 1.2)


static func mist(c: Node3D, life: float) -> void:
	var p := _burst(c, [Color(0.92, 0.94, 1.0, 0.45), Color(0.8, 0.82, 0.95, 0.0)], 40, 0.9, 0.2, life, 4.0, 0.7)
	p.spread = 180.0
	p.explosiveness = 0.5


static func flames(c: Node3D) -> void:
	var p := _burst(c, [Color("#ffd24a"), Color("#ff5a2a")], 36, 2.0, 1.5, 0.7, 1.6, 0.4)
	p.spread = 25.0
	p.explosiveness = 0.2


static func ice(c: Node3D) -> void:
	var shell := Shapes.mesh(Shapes.rounded_box(CubeActor.BODY * 1.08, 0.4), Shapes.see_through(Color(0.7, 0.9, 1.0, 0.55)), Vector3(0, 0.86, 0))
	(c as CubeActor).pivot.add_child(shell)
	var tw := c.create_tween()
	tw.tween_interval(0.5)
	tw.tween_callback(func() -> void: _burst(c, [Color("#e9f7ff"), Color("#9fdcff")], 24, 2.5, -4.0, 0.9, 1.2, 1.0))
	tw.tween_callback(shell.queue_free)


static func cloth(c: Node3D, seconds: float, wander: bool) -> void:
	var cl := Shapes.mesh(Shapes.rounded_box(CubeActor.BODY * Vector3(1.15, 0.6, 1.15), 0.3), Shapes.mat(Color("#7d6bb8"), 0.95), Vector3(0, 1.4, 0))
	(c as CubeActor).pivot.add_child(cl)
	var tw := c.create_tween()
	tw.tween_property(cl, "position:y", 1.05, 0.3).from(3.0)
	tw.tween_interval(seconds if wander else 0.8)
	tw.tween_property(cl, "position:y", 3.0, 0.3)
	tw.tween_callback(cl.queue_free)


static func goo(c: Node3D) -> void:
	var g := Shapes.ball(0.5, Shapes.see_through(Color(0.75, 0.92, 0.35, 0.7)), Vector3(0, 0.9, 0.55), Vector3(1.4, 1.0, 0.4))
	(c as CubeActor).pivot.add_child(g)
	var tw := c.create_tween()
	tw.tween_interval(1.0)
	tw.tween_property(g, "scale", Vector3(0.01, 0.01, 0.01), 0.3)
	tw.tween_callback(g.queue_free)
