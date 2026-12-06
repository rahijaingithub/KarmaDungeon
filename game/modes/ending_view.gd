class_name EndingView
extends Node3D
## The ending (REQ-END-01 to -03): no final boss. All eight Gunas merge into the
## player cube; it shines bright, its outer shell breaks apart and the soul is
## released; the soul rises from the Central Hall, north past the three dots, and
## rests at Siddhashila in the crescent. Built from the walking view's own dungeon.
## The steps and their timing follow the approved video (DEC-090), drawn by
## prototypes/dungeon_walkthrough/index.html lines 1693-1723: the cube turns once,
## the Gunas circle it, merge, the cube shines, its shell falls away in soft pieces,
## and the soul rises while the camera lifts to the full view of the dungeon.

signal ended

const WHITE := Color("#fff7dc")         # the cube shines bright (sample line 1702)
const SOUL := Color("#fffbe6")
const HALO := Color("#fff1c0")
const SID_GLOW := Color("#ffe9a8")
const OVER_POS := Vector3(0, 152, 72)   # the full view of the dungeon (sample line 465)
const OVER_LOOK := Vector3(0, 0, -16)
const CLOSE_POS := Vector3(0, 3.15, 4.55)
const CLOSE_LOOK := Vector3(0, 1.25, 0)

var world: WorldView
var t: Tables
var map: LayoutMap
var look := Vector3(0, 1.0, 0)          # where the camera looks
var orb_on := true
var orb_r := 0.9
var orb_y := 1.75
var orb_spin := 1.4
var orb_turn := 0.0
var clock := 0.0
var base_colour := Color.WHITE
var soul: Node3D
var soul_halo: Node3D
var sid_halo: Node3D
var cube_halo: Node3D
var bits: Array[Dictionary] = []
var ambient_from := 0.18


static func make(tables: Tables, layout_map: LayoutMap, w: WorldView) -> EndingView:
	var e := EndingView.new()
	e.t = tables
	e.map = layout_map
	e.world = w
	return e


## A soft glow made of nested see-through balls (no new kind of surface).
static func halo(colour: Color, radius: float, layers: int, alpha: float) -> Node3D:
	var h := Node3D.new()
	for i in range(layers):
		var k := float(i + 1) / float(layers)
		h.add_child(Shapes.ball(radius * k, Shapes.unshaded(Color(colour.r, colour.g, colour.b, alpha))))
	return h


func _ready() -> void:
	Sound.music("ending")
	world.active = false
	var cube := world.cube
	var cam := world.camera
	cam.far = 400.0
	base_colour = cube.colour
	look = cam.global_position - cam.global_basis.z * 5.0
	if world.env != null and world.env.environment != null:
		ambient_from = world.env.environment.ambient_light_energy
	# The Gunas keep their own colours in the close view: a softer glow, a fainter
	# halo, a little bigger (as in the video).
	for g in world.gunas:
		g.scale = Vector3.ONE * 1.3
		for c in g.get_children():
			if c is MeshInstance3D:
				var m := (c as MeshInstance3D).material_override as StandardMaterial3D
				if m == null:
					continue
				if m.emission_enabled:
					m.emission_energy_multiplier = minf(m.emission_energy_multiplier, 0.7)
				else:
					m.albedo_color.a = minf(m.albedo_color.a, 0.15)
	var hall := Vector3(0, 0, 0)
	var ease_tw := func() -> Tween: return create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var tw: Tween = ease_tw.call()
	# Back to the Central Hall; all eight lamps are lit.
	tw.tween_property(cube, "position", hall, 1.6)
	tw.parallel().tween_property(cube, "rotation:y", PI, 1.6)
	tw.parallel().tween_property(cam, "position", Vector3(0, 2.95, 5.6), 1.6)
	tw.parallel().tween_property(self, "look", Vector3(0, 1.1, -3.2), 1.6)
	# The cube turns once round, the Gunas circling over it.
	tw.tween_property(cube, "rotation:y", PI - TAU, 4.6)
	# Close in; the cube faces the camera with a calm face.
	tw.tween_callback(func() -> void: cube.set_face("calm"))
	tw.tween_property(cube, "rotation:y", 0.0, 1.4).from(-PI)
	tw.parallel().tween_property(cam, "position", CLOSE_POS, 1.4)
	tw.parallel().tween_property(self, "look", CLOSE_LOOK, 1.4)
	# There is no final boss. The eight Gunas circle the cube, faster and wider.
	tw.tween_method(func(p: float) -> void:
		orb_spin = lerpf(1.4, 5.0, _ease(p))
		orb_r = lerpf(0.9, 1.8, sin(PI * p)), 0.0, 1.0, 3.2)
	# They merge into the cube. They were always its own.
	tw.tween_callback(func() -> void: Sound.play("ending_merge"))
	tw.tween_method(func(p: float) -> void:
		orb_r = lerpf(0.9, 0.0, _ease(p))
		orb_y = lerpf(1.75, 0.8, _ease(p))
		for g in world.gunas:
			g.scale = Vector3.ONE * lerpf(1.3, 0.4, p), 0.0, 1.0, 2.4)
	tw.tween_callback(func() -> void:
		orb_on = false
		for g in world.gunas:
			g.visible = false
		cube_halo = halo(HALO, 1.0, 4, 0.0)
		cube_halo.position = Vector3(0, 0.75, 0)
		add_child(cube_halo)
		Sound.play("ending_shine"))
	# The cube shines bright.
	tw.tween_method(func(p: float) -> void:
		cube.body_mat.albedo_color = base_colour.lerp(WHITE, p)
		cube.set_glow(true, Color("#fff6d8"), 0.3 + 2.7 * p)
		if cube.glow_light != null:
			cube.glow_light.light_energy = 0.8 + 2.2 * p
		cube.squash(0.05 * sin(p * 40.0))
		_halo_fade(cube_halo, 0.07 * p)
		cube_halo.scale = Vector3.ONE * (1.2 + 1.3 * p), 0.0, 1.0, 2.2)
	# The outer shell breaks apart and the soul is released.
	tw.tween_callback(_release)
	tw.tween_interval(2.6)
	# The soul rises out of the hall, to Siddhashila.
	tw.tween_callback(_rise)


func _ease(p: float) -> float:
	return 0.5 - 0.5 * cos(PI * clampf(p, 0.0, 1.0))


func _halo_fade(h: Node3D, alpha: float) -> void:
	if h == null:
		return
	for c in h.get_children():
		var m := (c as MeshInstance3D).material_override as StandardMaterial3D
		m.albedo_color.a = alpha


func _release() -> void:
	var cube := world.cube
	Sound.play("ending_shell")
	cube.set_glow(false)
	cube.pivot.visible = false
	if cube_halo != null:
		cube_halo.queue_free()
		cube_halo = null
	soul = Node3D.new()
	soul.position = Vector3(0, 0.8, 0)
	add_child(soul)
	soul.add_child(Shapes.ball(0.5, Shapes.glow_mat(SOUL, 3.0)))
	soul_halo = halo(HALO, 1.3, 4, 0.08)
	soul.add_child(soul_halo)
	var light := OmniLight3D.new()
	light.omni_range = 7.0
	light.light_energy = 2.5
	light.light_color = HALO
	soul.add_child(light)
	Fx.sparkle(soul, HALO)
	# Soft pieces of the shell, in the cube's own colour, fall away to the floor.
	var piece := Shapes.mat(base_colour, 0.5)
	var r := RandomNumberGenerator.new()
	r.seed = 8
	for i in range(34):
		var s := 0.18 + r.randf() * 0.3
		var m := Shapes.box(Vector3(s, s, 0.08), piece)
		var dir := Vector3(r.randf() - 0.5, r.randf() * 0.9, r.randf() - 0.5).normalized()
		m.position = Vector3(0, 0.8, 0) + dir * 0.6
		m.rotation = Vector3(r.randf() * TAU, r.randf() * TAU, 0)
		add_child(m)
		bits.append({"m": m, "v": dir * (3.0 + r.randf() * 2.5), "rest": false})


func _rise() -> void:
	var cam := world.camera
	var sd: Dictionary = map.L["siddhashila"]
	var rest := Vector3(0, float(sd["soul_y"]), float(sd["crescent_z"]) + 1.0)
	world.dungeon.set_roofs(0.0)
	Sound.play("ending_rise")
	# The full view is lit a little more, with a soft glow over Siddhashila.
	sid_halo = halo(SID_GLOW, 23.0, 16, 0.0)
	sid_halo.position = Vector3(0, 3, float(sd["crescent_z"]) + 2.0)
	add_child(sid_halo)
	add_child(_mist())
	var sky_from := Color("#0d1020")
	if world.env != null and world.env.environment != null:
		sky_from = world.env.environment.background_color
	var lit := create_tween()
	lit.tween_interval(0.3)
	lit.tween_method(func(q: float) -> void:
		_halo_fade(sid_halo, 0.07 * q)
		if world.env != null and world.env.environment != null:
			var e := world.env.environment
			e.ambient_light_energy = lerpf(ambient_from, ambient_from * 3.0, q)
			e.background_color = sky_from.lerp(Color("#0c0838"), q), 0.0, 1.0, 3.0)
	# The camera lifts to the full view of the dungeon.
	var view := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	view.tween_interval(0.75)
	view.tween_property(cam, "position", OVER_POS, 5.0)
	view.parallel().tween_property(self, "look", OVER_LOOK, 5.0)
	view.parallel().tween_property(cam, "fov", 38.0, 3.0)
	# The soul goes up, then north past the three dots to rest in the crescent.
	var tw := create_tween()
	tw.tween_method(func(p: float) -> void:
		soul.position.y = lerpf(0.8, 16.0, _ease(p))
		soul_halo.scale = Vector3.ONE * (1.0 + 0.4 * p), 0.0, 1.0, 3.2)
	var from := Vector3(0, 16, 0)
	tw.tween_method(func(p: float) -> void:
		soul.position = from.lerp(rest, _ease(p)) + Vector3(0, 6.0 * sin(PI * p), 0), 0.0, 1.0, 3.4)
	tw.tween_callback(func() -> void: Sound.play("ending_moksha"))
	tw.tween_method(func(p: float) -> void:
		soul_halo.scale = Vector3.ONE * (1.4 + 2.6 * p)
		_halo_fade(soul_halo, 0.08 + 0.06 * p), 0.0, 1.0, 1.5)
	tw.tween_interval(3.1)
	tw.tween_callback(func() -> void: ended.emit())


## The night under the dungeon (just over its deep ground), seen in the full view: soft indigo clouds and
## small stars (sample lines 1760-1768; colours measured from the video).
func _mist() -> Node3D:
	var root := Node3D.new()
	var base := Shapes.mat(Color.BLACK, 1.0)
	base.emission = Color("#0a0630")
	var p := PlaneMesh.new()
	p.size = Vector2(700, 700)
	root.add_child(Shapes.mesh(p, base, Vector3(0, -6.85, -20)))
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var puff := CylinderMesh.new()
	puff.top_radius = 1.0
	puff.bottom_radius = 1.0
	puff.height = 0.02
	puff.radial_segments = 24
	puff.rings = 1
	# Each cloud is three faint discs, one inside the other, so its edge is soft.
	var tones := [Color(0.21, 0.1, 0.62), Color(0.12, 0.05, 0.38)]
	for tone in tones:
		var spots: Array = []
		for i in range(55):
			spots.append([r.randf_range(9.0, 26.0), Vector3(r.randf_range(-170, 170), r.randf_range(-6.6, -5.6), r.randf_range(-170, 120)), r.randf_range(0.6, 1.0), r.randf() * TAU])
		for k in [1.0, 0.72, 0.45]:
			var xs: Array = []
			for sp in spots:
				var rad: float = sp[0] * k
				xs.append(Transform3D(Basis.from_scale(Vector3(rad, 1.0, rad * float(sp[2]))).rotated(Vector3.UP, float(sp[3])), sp[1] + Vector3(0, 0.05 * (1.0 - k), 0)))
			root.add_child(Shapes.batch(puff, Shapes.unshaded(Color(tone, 0.2)), xs))
	var star := SphereMesh.new()
	star.radial_segments = 6
	star.rings = 3
	var dots: Array = []
	for i in range(160):
		var at := Vector3(r.randf_range(-170, 170), -5.3, r.randf_range(-170, 120))
		dots.append(Transform3D(Basis.from_scale(Vector3.ONE * r.randf_range(0.35, 0.6)), at))
	root.add_child(Shapes.batch(star, Shapes.unshaded(Color(1.0, 0.86, 0.96, 0.9)), dots))
	return root


func _process(delta: float) -> void:
	clock += delta
	if world == null or world.camera == null:
		return
	var cube := world.cube
	if orb_on:
		orb_turn += orb_spin * delta
		var n := maxf(1.0, world.gunas.size())
		for i in range(world.gunas.size()):
			var a := orb_turn + i * TAU / n
			var want := cube.position + Vector3(cos(a) * orb_r, orb_y + 0.15 * sin(clock * 3.0 + i), sin(a) * orb_r)
			var g := world.gunas[i]
			g.position = g.position.lerp(want, minf(1.0, delta * 8.0))
	for b in bits:
		if b["rest"]:
			continue
		var m: MeshInstance3D = b["m"]
		var v: Vector3 = b["v"]
		v.y -= 9.0 * delta
		b["v"] = v
		m.position += v * delta
		m.rotation += Vector3(5.0, 4.0, 0) * delta
		if m.position.y < 0.08:
			m.position.y = 0.08
			m.rotation = Vector3(PI * 0.5, m.rotation.y, 0)
			b["rest"] = true
	world.camera.look_at(look, Vector3.UP)
