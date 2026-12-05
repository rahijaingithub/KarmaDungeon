class_name EndingView
extends Node3D
## The ending (REQ-END-01 to -03): no final boss. All eight Gunas merge into the
## player cube; it shines bright, its outer shell breaks apart and the soul is
## released; the soul rises from the Central Hall, north past the three dots, and
## rests at Siddhashila in the crescent. Built from the walking view's own dungeon.

signal ended

var world: WorldView
var t: Tables
var map: LayoutMap


static func make(tables: Tables, layout_map: LayoutMap, w: WorldView) -> EndingView:
	var e := EndingView.new()
	e.t = tables
	e.map = layout_map
	e.world = w
	return e


func _ready() -> void:
	Sound.music("ending")
	world.active = false
	var cube := world.cube
	var cam := world.camera
	var hall := Vector3(0, 0, 0)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Back to the Central Hall.
	tw.tween_property(cube, "position", hall, 1.6)
	tw.parallel().tween_property(cam, "position", Vector3(0, 3.0, 6.5), 1.6)
	tw.tween_callback(func() -> void: cam.look_at(Vector3(0, 1.0, 0)))
	# The eight Gunas merge into the cube.
	tw.tween_callback(func() -> void:
		for g in world.gunas:
			create_tween().tween_property(g, "position", cube.position + Vector3(0, 0.9, 0), 1.4).set_trans(Tween.TRANS_QUAD))
	tw.tween_callback(func() -> void: Sound.play("ending_merge"))
	tw.tween_interval(1.5)
	tw.tween_callback(func() -> void:
		for g in world.gunas:
			g.visible = false
		cube.set_glow(true, Color("#fff6d8"), 3.0)
		Sound.play("ending_shine"))
	tw.tween_interval(1.4)
	# The outer shell breaks apart and the soul is released.
	var soul := Shapes.ball(0.45, Shapes.glow_mat(Color("#fffbe8"), 3.0))
	tw.tween_callback(func() -> void:
		Fx.dust(cube, cube.colour.lightened(0.4), 80)
		Fx.sparkle(cube, Color("#fff6d8"))
		cube.pivot.visible = false
		soul.position = cube.position + Vector3(0, 0.9, 0)
		add_child(soul)
		var light := OmniLight3D.new()
		light.omni_range = 6.0
		light.light_energy = 2.0
		soul.add_child(light)
		Sound.play("ending_shell"))
	tw.tween_interval(1.0)
	# The soul rises and goes north past the three dots to Siddhashila.
	var sd: Dictionary = map.L["siddhashila"]
	var rest := Vector3(0, float(sd["soul_y"]), float(sd["crescent_z"]) + 1.5)
	tw.tween_callback(func() -> void:
		world.dungeon.set_roofs(0.0)
		Sound.play("ending_rise")
		var tw2 := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw2.tween_property(soul, "position", Vector3(0, 9, -6), 2.2)
		tw2.parallel().tween_property(cam, "position", Vector3(0, 30, 24), 2.2)
		tw2.tween_property(soul, "position", Vector3(0, 6, float(sd["dots_z"])), 3.0)
		tw2.parallel().tween_property(cam, "position", Vector3(0, 26, -8), 3.0)
		tw2.tween_property(soul, "position", rest, 2.0)
		tw2.parallel().tween_property(cam, "position", Vector3(0, 14, -36), 2.0)
		tw2.tween_callback(func() -> void: Sound.play("ending_moksha"))
		tw2.tween_interval(2.5)
		tw2.tween_callback(func() -> void: ended.emit()))


func _process(_delta: float) -> void:
	if world != null and world.camera != null:
		var target := Vector3(0, 1.0, 0)
		for c in get_children():
			if c is MeshInstance3D:
				target = (c as MeshInstance3D).position
		world.camera.look_at(target)
