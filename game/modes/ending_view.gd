class_name EndingView
extends Node3D
## The ending (REQ-END-01 to -03): no final boss. All eight Gunas merge into the
## player cube; it shines bright, its outer shell breaks apart and the soul is
## released; the soul rises from the Central Hall, north past the three dots, and
## rests at Siddhashila in the crescent. Built from the walking view's own dungeon.
## The steps and their timing follow the approved video (DEC-090), drawn by
## prototypes/dungeon_walkthrough/index.html lines 1693-1723: the cube turns once,
## the Gunas circle it, merge, the cube shines, its shell falls away in soft pieces,
## and the soul rises out of the opening roof while the camera follows it to
## Siddhashila. The video's words are shown as captions (playtest 2026-12-09).

signal ended

const TRAIL := 22
const SOUL_IN_SKY := 0.62       # how big the soul is as it rises, against its size in the hall
const WHITE := Color("#fff7dc")         # the cube shines bright (sample line 1702)
# The soul is a white light (owner, 2026-12-18: "This dot should appear when cube
# attains moksha and become a white light dot which rise up and sits at siddshila").
# It was warm gold, so it stood out on the white carpet centre; its glow and halo now
# do that.
const SOUL := Color("#fffdf6")
const HALO := Color("#fff3d2")
const SID_GLOW := Color("#ffe9a8")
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
var soul_ball: MeshInstance3D
var soul_heart: Node3D
var trail: Array[Node3D] = []
var trail_glow := 0.0
var soul: Node3D
var soul_halo: Node3D
var sid_halo: Node3D
var cube_halo: Node3D
var bits: Array[Dictionary] = []
var ambient_from := 0.18
var tuning: Dictionary = {}
var caption: Label
var follow_back := 8.5
var follow_up := 3.0


static func make(tables: Tables, layout_map: LayoutMap, w: WorldView) -> EndingView:
	var e := EndingView.new()
	e.t = tables
	e.map = layout_map
	e.world = w
	return e


## A soft glow of `colour` round a point, facing the camera: `strength` in its middle,
## fading smoothly to nothing at `radius`. It was made of see-through balls one inside
## the other, whose edges showed as rings on the night sky (seen in pictures, 2026-12-26).
static func halo(colour: Color, radius: float, strength: float) -> Node3D:
	var m := Shapes.unshaded(Color(colour, strength))
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = Shapes.soft_spot()
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	# Drawn over the floor and walls near it: they cut the glow with a straight line.
	m.no_depth_test = true
	m.render_priority = 1
	var q := QuadMesh.new()
	q.size = Vector2.ONE * radius * 2.0
	var h := Node3D.new()
	h.add_child(Shapes.mesh(q, m))
	return h


## A number from data/tuning.json (each has its source written beside it).
func num(key: String, fallback: float) -> float:
	return float(tuning.get(key, {}).get("value", fallback))


## The caption bar, in the walking view's own style (its HUD is hidden here).
func say(key: String) -> void:
	if caption == null:
		return
	caption.text = t.say(key) if key != "" else ""
	caption.visible = caption.text != ""
	caption.reset_size()
	var sz := get_viewport().get_visible_rect().size
	caption.position = Vector2(round((sz.x - caption.size.x) * 0.5), round(sz.y - 52 * Hud.K))


func _make_caption() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	caption = UI.label("", int(20 * Hud.K), Hud.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	caption.add_theme_stylebox_override("normal", Hud.strip_box())
	caption.visible = false
	layer.add_child(caption)


func _ready() -> void:
	Sound.music("ending")
	tuning = DataLoader.read_json("res://data/tuning.json")
	follow_back = num("ending_follow_back", 8.5)
	follow_up = num("ending_follow_up", 3.0)
	_make_caption()
	say("ending_lamps_video")
	world.active = false
	var cube := world.cube
	var cam := world.camera
	cam.far = 400.0
	base_colour = cube.colour
	look = cam.global_position - cam.global_basis.z * 5.0
	if world.env != null and world.env.environment != null:
		ambient_from = world.env.environment.ambient_light_energy
	# The Gunas keep their own colours in the close view: a softer glow, a little
	# bigger (as in the video). The halo is a rim behind each one (GunaLight).
	for g in world.gunas:
		g.scale = Vector3.ONE * 1.3
		for c in g.get_children():
			if c is MeshInstance3D:
				var m := (c as MeshInstance3D).material_override as Paint
				if m == null:
					continue
				if m.emission_enabled:
					m.emission_energy_multiplier = minf(m.emission_energy_multiplier, 0.7)
			# Eight Gunas' own lights round the cube turned it cream, and with them behind
			# it its front went dark red-brown in the close view (final play, 9 Dec): in the
			# ending they light nothing, and a soft light from the camera's side shows the
			# cube in its own colour.
			if c is OmniLight3D:
				(c as OmniLight3D).light_energy = 0.0
	var fill := Look.omni("ending_fill")
	cam.add_child(fill)
	var hall := Vector3(0, 0, 0)
	var ease_tw := func() -> Tween: return create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var tw: Tween = ease_tw.call()
	# Straight to the Central Hall, all eight lamps lit, before the first words show
	# (the last fight ends behind a fade). Gliding there from the fight room had shown
	# "All eight lamps are lit." over the fight room's corner, the camera passing
	# through walls (2026-12-09). The hall is held for the glide's 1.6 s, so the later
	# words keep their times.
	cube.position = hall
	cube.rotation.y = PI
	cam.position = Vector3(0, 2.95, 5.6)
	look = Vector3(0, 1.1, -3.2)
	cam.look_at(look, Vector3.UP)
	tw.tween_interval(1.6)
	# The cube turns once round, the Gunas circling over it.
	tw.tween_property(cube, "rotation:y", PI - TAU, 4.6)
	# Close in; the cube faces the camera with a calm face.
	tw.tween_callback(func() -> void:
		cube.set_face("calm")
		say("ending_circle_video"))
	tw.tween_property(cube, "rotation:y", 0.0, 1.4).from(-PI)
	tw.parallel().tween_property(cam, "position", CLOSE_POS, 1.4)
	tw.parallel().tween_property(self, "look", CLOSE_LOOK, 1.4)
	# There is no final boss. The eight Gunas circle the cube, faster and wider.
	tw.tween_method(func(p: float) -> void:
		orb_spin = lerpf(1.4, 5.0, _ease(p))
		orb_r = lerpf(0.9, 1.8, sin(PI * p)), 0.0, 1.0, 3.2)
	# They merge into the cube. They were always its own.
	tw.tween_callback(func() -> void:
		Sound.play("ending_merge")
		say("ending_merge_video"))
	tw.tween_method(func(p: float) -> void:
		orb_r = lerpf(0.9, 0.0, _ease(p))
		orb_y = lerpf(1.75, 0.8, _ease(p))
		for g in world.gunas:
			g.scale = Vector3.ONE * lerpf(1.3, 0.4, p), 0.0, 1.0, 2.4)
	tw.tween_callback(func() -> void:
		orb_on = false
		for g in world.gunas:
			g.visible = false
		cube_halo = halo(HALO, 1.5, 0.0)
		cube_halo.position = Vector3(0, 0.75, 0)
		add_child(cube_halo)
		Sound.play("ending_shine")
		say("ending_shine_video"))
	# The cube shines bright.
	tw.tween_method(func(p: float) -> void:
		cube.body_mat.albedo_color = base_colour.lerp(WHITE, p)
		cube.set_glow(true, Color("#ffeeb8"), 0.3 + 1.1 * p)
		if cube.glow_light != null:
			cube.glow_light.light_energy = 0.8 + 0.5 * p
		cube.squash(0.05 * sin(p * 40.0))
		_halo_fade(cube_halo, 0.42 * p)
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
	cube.shadow.visible = false
	if cube_halo != null:
		cube_halo.queue_free()
		cube_halo = null
	say("ending_release_video")
	# The soul: a white light ball, shaded like the cubes (the shared surface, a glow of
	# its own), lit from the front so it reads round, not a flat disc (playtest
	# 2026-12-09, i_soul). It floats up off the white carpet centre at once. It is the
	# only dot at Siddhashila: there is none there before (owner, 2026-12-18).
	soul = Node3D.new()
	soul.position = Vector3(0, 0.8, 0)
	add_child(soul)
	var core := Shapes.glow_mat(Color("#ffd9a0"), 0.5)
	core.roughness = 0.3
	core.with("rim", 1.2)
	soul_ball = Shapes.ball(0.5, core)
	soul.add_child(soul_ball)
	soul_halo = halo(HALO, 2.4, 0.55)
	soul.add_child(soul_halo)
	# White in its middle, melting into warm gold at its edge, with no hard rim.
	soul_heart = halo(SOUL, 0.80, 1.0)
	soul.add_child(soul_heart)
	var light := OmniLight3D.new()
	light.omni_range = 7.0
	light.light_energy = 0.9
	light.light_color = HALO
	light.position = Vector3(0, 0.7, 1.1)
	soul.add_child(light)
	Fx.sparkle(soul, HALO)
	var lift := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lift.tween_property(soul, "position:y", 1.7, 2.4)
	# Soft pieces of the shell, in the cube's own colour, fall away to the floor.
	var piece := Shapes.mat(base_colour, 0.5)
	piece.take_lantern_light()
	var r := RandomNumberGenerator.new()
	r.seed = 8
	for i in range(26):
		var s := 0.16 + r.randf() * 0.26
		# Softly rounded, a little bent pieces, like bits of a sugar shell.
		var m := Shapes.mesh(Shapes.rounded_box(Vector3(s, s * (0.7 + r.randf() * 0.5), 0.09), 0.044, 3), piece)
		var dir := Vector3(r.randf() - 0.5, r.randf() * 0.9, r.randf() - 0.5).normalized()
		m.position = Vector3(0, 0.8, 0) + dir * 0.6
		m.rotation = Vector3(r.randf() * TAU, r.randf() * TAU, 0)
		add_child(m)
		bits.append({"m": m, "v": dir * (3.0 + r.randf() * 2.5), "rest": false, "left": 0.8 + r.randf() * 0.7, "size": 1.0})


## Where the camera is, a share k of the way up from the hall. Up first, back only once it
## is over the walls: straight back, it flew through the arch over the south door, a flash
## in the film (2026-12-26).
static func rise_path(from: Vector3, to: Vector3, k: float) -> Vector3:
	var at := from.lerp(to, k)
	at.z = lerpf(from.z, to.z, smoothstep(4.9, 9.0, at.y))
	return at


## Siddhashila as it stands at the ending: the flat mark of the map turned upright round
## its own middle (`mid`, its z on the map) and set at `home`, `big` times its size.
static func stand_up(home: Vector3, mid: float, big: float) -> Transform3D:
	var turn := Basis(Vector3.RIGHT, PI * 0.5).scaled(Vector3.ONE * big)
	return Transform3D(turn, home - turn * Vector3(0, 0.5, mid))


func _rise() -> void:
	var cam := world.camera
	var sd: Dictionary = map.L["siddhashila"]
	# On the map Siddhashila lies flat, north of the dungeon. Here it stands upright high
	# among the stars, the same way round: the crescent open upward, the three dots under
	# it. The soul rises to it and the camera looks up at it, not down (DEC-119).
	var high := num("ending_siddhashila_height", 46.0)
	var big := num("ending_siddhashila_scale", 1.7)
	var mid := (float(sd["crescent_z"]) + float(sd["dots_z"])) * 0.5
	var home := Vector3(0, high, float(sd["crescent_z"]) - 6.0)
	var rest := home + Vector3(0, 3.0, 0.4) * big
	_make_trail()
	Sound.play("ending_rise")
	say("ending_rise_video")
	_open_roofs()
	# Siddhashila shows itself only as the soul sets out for it.
	var sid := world.dungeon.siddhashila
	sid.visible = false
	sid.transform = stand_up(home, mid, big)
	# The full view is lit a little more, with a soft glow over Siddhashila. Many
	# faint layers, so the glow fades smoothly with no rings (i_rise).
	sid_halo = halo(SID_GLOW, 24.0, 0.0)
	sid_halo.position = home + Vector3(0, 1.0, -3.0) * big
	add_child(sid_halo)
	var sky_from := Color("#0d1020")
	if world.env != null and world.env.environment != null:
		sky_from = world.env.environment.background_color
	var lit := create_tween()
	lit.tween_interval(0.3)
	lit.tween_method(func(q: float) -> void:
		if world.env != null and world.env.environment != null:
			var e := world.env.environment
			e.ambient_light_energy = lerpf(ambient_from, ambient_from * 3.0, q)
			e.background_color = sky_from.lerp(Color("#0c0838"), q), 0.0, 1.0, 3.0)
	# The soul goes up out of the hall, then north past the three dots to rest in
	# the crescent. The camera follows it all the way, a little behind and above,
	# then from below as it nears the crescent, so the soul stays big and clear (the
	# owner: "Show the proper rise to siddhshila"); at rest it keeps drifting back to
	# show Siddhashila over the dungeon, never holding still (playtest 2026-12-09,
	# i_rise).
	var cam_from := cam.position
	var look_from := look
	var start := soul.position
	var up_s := num("ending_rise_seconds", 3.2)
	var across_s := num("ending_across_seconds", 3.4)
	var rest_s := num("ending_rest_seconds", 4.6)
	var pull_s := maxf(rest_s, num("ending_pull_back_seconds", 5.5))
	var tw := create_tween()
	tw.tween_method(func(p: float) -> void:
		soul.position = Vector3(0, lerpf(start.y, 16.0, _ease(p)), 0)
		# Its hard ball melts into a point of light with a trail as it leaves the hall: a
		# white disc against the open sky looked like a sun (owner, 2026-12-26).
		var small := smoothstep(0.02, 0.45, p)
		soul.scale = Vector3.ONE * lerpf(1.0, SOUL_IN_SKY, small)
		soul_halo.scale = Vector3.ONE * (1.0 + 0.4 * p)
		_halo_fade(soul_halo, lerpf(0.55, 0.30, small))
		soul_ball.scale = Vector3.ONE * lerpf(1.0, 0.16, small)
		_halo_fade(soul_heart, lerpf(1.0, 0.72, small))
		trail_glow = small
		var k := _ease(clampf((p - 0.15) / 0.85, 0.0, 1.0))
		cam.position = rise_path(cam_from, soul.position + Vector3(0, follow_up, follow_back), k)
		look = look_from.lerp(soul.position, minf(1.0, p * 3.0)), 0.0, 1.0, up_s)
	var from := Vector3(0, 16, 0)
	tw.tween_callback(func() -> void:
		sid.visible = true
		var up := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		up.tween_method(func(q: float) -> void:
			_halo_fade(sid_halo, 0.20 * q)
			sid.transform = stand_up(home - Vector3(0, 8.0 * (1.0 - q), 0), mid, big * lerpf(0.7, 1.0, q)), 0.0, 1.0, across_s * 0.7))
	var near := Vector3(0, -7.0, 21.0) * big          # where the camera ends, from the soul
	tw.tween_method(func(p: float) -> void:
		var e := _ease(p)
		# Up and north in one soft bow.
		soul.position = Vector3(0, lerpf(from.y, rest.y, e), lerpf(from.z, rest.z, _ease(clampf(p * 1.05 - 0.05, 0.0, 1.0))))
		soul.scale = Vector3.ONE * lerpf(SOUL_IN_SKY, big, e)
		cam.position = soul.position + Vector3(0, follow_up, follow_back).lerp(near, e)
		look = soul.position + Vector3(0, -3.6 * big, 0) * e, 0.0, 1.0, across_s)
	tw.tween_callback(func() -> void:
		Sound.play("ending_moksha")
		say("ending_rest_video"))
	var cam_rest := rest + near
	var cam_wide := Vector3(0, 33.0, 46.0)
	var look_wide := Vector3(0, 24.0, home.z)
	tw.tween_method(func(p: float) -> void:
		var e := _ease(p)
		soul_halo.scale = Vector3.ONE * (1.4 + 0.8 * minf(1.0, p * 3.0))
		_halo_fade(soul_halo, lerpf(0.30, 0.42, minf(1.0, p * 3.0)))
		cam.position = cam_rest.lerp(cam_wide, e)
		look = (rest + Vector3(0, -3.6 * big, 0)).lerp(look_wide, e), 0.0, 1.0, pull_s)
	tw.tween_callback(func() -> void:
		say("")
		ended.emit())


## The roofs melt away as the soul rises, the Central Hall's first, and the night sky
## shows through (i_soul). Shrinking them left a small slab of ceiling hanging over the
## soul (2026-12-26).
func _open_roofs() -> void:
	var secs := num("ending_roof_open_seconds", 1.1)
	var hall: Array = world.dungeon.roofs_by_region.get(map.region_at(Vector2.ZERO), [])
	var rest: Array = world.dungeon.roofs.filter(func(r: Node3D) -> bool: return not hall.has(r))
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_method(func(a: float) -> void: world.dungeon.fade_roofs(hall, a), 0.99, 0.0, secs)
	tw.tween_method(func(a: float) -> void: world.dungeon.fade_roofs(rest, a), 0.99, 0.0, secs)


## The soul's trail: soft lights, each drawn after the one before it, so the trail is long
## while the soul flies and gathers into it as it comes to rest.
func _make_trail() -> void:
	for i in range(TRAIL):
		var h := halo(HALO.lerp(SOUL, 0.5), 0.62 * (1.0 - 0.75 * float(i) / TRAIL), 0.0)
		h.position = soul.position
		add_child(h)
		trail.append(h)


func _follow_trail(delta: float) -> void:
	if trail.is_empty():
		return
	var ahead := soul.position
	for i in range(trail.size()):
		var h := trail[i]
		# Never further apart than this, or a quick soul leaves a row of beads.
		h.position = ahead + ((h.position - ahead) * exp(-delta * 13.0)).limit_length(0.4)
		var far := clampf(h.position.distance_to(soul.position) / 0.8, 0.0, 1.0)
		_halo_fade(h, 0.34 * (1.0 - float(i) / TRAIL) * trail_glow * far)
		ahead = h.position


func _process(delta: float) -> void:
	clock += delta
	if world == null or world.camera == null:
		return
	_follow_trail(delta)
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
		var m: MeshInstance3D = b["m"]
		# A little after they land the pieces melt away, so the hall is clean as the
		# soul goes up (2026-12-26).
		b["left"] = float(b["left"]) - delta
		if float(b["left"]) < 0.0:
			b["size"] = maxf(0.0, float(b["size"]) - delta * 1.8)
			m.scale = Vector3.ONE * maxf(0.001, float(b["size"]))
			m.visible = float(b["size"]) > 0.0
		if b["rest"]:
			continue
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
