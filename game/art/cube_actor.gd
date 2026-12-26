class_name CubeActor
extends Node3D
## A cute cube made in code: the child's cube or a karma cube (TECHNICAL_DESIGN.md
## 3.2; REQ-KARMA-01, -03, -04). Sizes from the samples: a rounded box 1.7 x 1.45 x
## 1.6 scaled 0.72 (prototypes/dungeon_walkthrough/index.html line 329).

const BODY := Vector3(1.7, 1.45, 1.6)
const SCALE := 0.72
const CORNER := 11              # steps round each corner, so its outline is a smooth curve
## The cubes in the dungeon (walking, on a bridge, at a fight door) are smaller:
## tuning.json cube_world_scale (owner, 2026-12-22: "about 2/3 size"). The fight
## screen, the move cards and the puzzle rooms keep their own sizes.
static var _world_size := 0.0

var colour := Color("#6fb8ff")
var karma := ""
var body: MeshInstance3D
var body_mat: Paint
var face: MeshInstance3D
var face_mat: StandardMaterial3D
var face_kind := "p"            # p: the child's cube; k: a karma cube; kd: a dark karma cube
var pivot := Node3D.new()      # squash and stretch happen here, the root keeps its place
var inner := Node3D.new()      # the cube's own small life: breathing, stretch on a hop, lean
var leaves: Array[Node3D] = []
var feet: Array[MeshInstance3D] = []
var _step := 0.0
var _stride := 0.0
var shadow: MeshInstance3D     # the soft dark patch it stands on
## The floor is at this node's parent's zero height: the patch stays down while it hops.
var floor_at_zero := false
var glow_light: OmniLight3D
var size := SCALE              # the pivot's scale: SCALE, or world_size() in the dungeon


static func make(cube_colour: Color, karma_name: String = "", cube_size: float = SCALE) -> CubeActor:
	var c := CubeActor.new()
	c.colour = cube_colour
	c.karma = karma_name
	c.size = cube_size
	c.build()
	return c


## The size of the dungeon's cubes, from tuning.json (SCALE if it is missing).
static func world_size() -> float:
	if _world_size <= 0.0:
		var tuning = DataLoader.read_json("res://data/tuning.json")
		_world_size = SCALE
		if tuning is Dictionary and tuning.has("cube_world_scale"):
			_world_size = float(tuning["cube_world_scale"].get("value", SCALE))
	return _world_size


func build() -> void:
	add_child(pivot)
	pivot.scale = Vector3.ONE * size
	pivot.add_child(inner)
	shadow = Shapes.shadow_patch(3.7 * size, 0.7)
	shadow.position.y = 0.044
	add_child(shadow)
	# And a small deep one right under it, where it touches the floor.
	shadow.add_child(Shapes.shadow_patch(2.15 * size, 0.62))
	shadow.get_child(0).position.y = 0.003
	# A little of the cube's own colour is always lit, so it keeps its colour from every
	# side and under every lamp: before, the coral cube looked dark brown from behind
	# and cream under a room lamp (owner's list, 9 Dec, "i_cubecol"). Rougher, so a
	# lamp's shine no longer turns its top white.
	body_mat = Shapes.mat(colour, Look.number("cube_rough", 0.4))
	body_mat.emission = colour * Look.number("cube_self_light", 0.0)
	body_mat.with("rim", 0.75).with("foot", 0.42)
	body = Shapes.mesh(Shapes.rounded_box(BODY, 0.36, CORNER), body_mat, Vector3(0, 0.86, 0))
	inner.add_child(body)
	var dark := colour.get_luminance() < 0.25
	if karma != "":
		face_kind = "kd" if dark else "k"
		if dark:
			# Dark karma cubes keep a light outline and a light face (REQ-KARMA-03).
			var outline_mat := Shapes.unshaded(Color("#b7aef2"))
			outline_mat.cull_mode = BaseMaterial3D.CULL_FRONT
			var shell := Shapes.mesh(Shapes.rounded_box(BODY * 1.03, 0.36, CORNER), outline_mat, Vector3(0, 0.86, 0))
			inner.add_child(shell)
	# The face is a drawn picture on the front, as in the video (sample lines 273-334;
	# tools/art_gen/make_textures.py draws it).
	var q := QuadMesh.new()
	q.size = Vector2(1.3, 1.3)
	face_mat = StandardMaterial3D.new()
	face_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	face_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	face_mat.albedo_texture = Shapes.picture_texture("face_%s_open" % face_kind)
	face = Shapes.mesh(q, face_mat, Vector3(0, 0.78, BODY.z * 0.5 + 0.012))
	inner.add_child(face)
	var limb := Shapes.mat(colour.darkened(0.2), 0.5).with("rim", 0.5)
	for sx in [-1.0, 1.0]:
		# Long enough to be seen from behind too: a child sees the cube's back most of all.
		var paw := Shapes.ball(0.25, limb, Vector3(sx * 0.44, 0.14, 0.0), Vector3(1, 0.62, 2.6))
		inner.add_child(paw)
		feet.append(paw)
	if karma == "":
		inner.add_child(Shapes.mesh(Shapes.lathe(PackedVector2Array([Vector2(0.0, 1.98), Vector2(0.03, 1.97), Vector2(0.036, 1.86), Vector2(0.045, 1.68), Vector2(0.075, 1.575), Vector2(0.11, 1.55)]), 10), Shapes.mat(Color("#4fae52"), 0.5).with("rim", 0.6)))
		for sx: float in [-1.0, 1.0]:
			var stalk := Node3D.new()
			stalk.position = Vector3(0, 1.95, 0)
			stalk.rotation = Vector3(0, 0.0 if sx > 0.0 else PI, 0)
			var lf := Shapes.mesh(leaf_mesh(), Shapes.mat(Color("#62c95f") if sx > 0.0 else Color("#58bd58"), 0.42).with("rim", 0.7))
			lf.scale = Vector3.ONE * (1.0 if sx > 0.0 else 0.86)
			stalk.add_child(lf)
			inner.add_child(stalk)
			leaves.append(stalk)
	else:
		var hg := Headgear.make(karma, colour)
		hg.position.y = 1.56
		inner.add_child(hg)


## One leaf, growing along +x: it rises from the stalk, bends over at its tip, and is
## folded a little along its middle rib. Both sides are drawn.
static func leaf_mesh() -> ArrayMesh:
	if Shapes._cache.has("cube_leaf"):
		return Shapes._cache["cube_leaf"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var nu := 12
	var nv := 6
	for side: float in [1.0, -1.0]:
		var base := 0 if side > 0.0 else (nu + 1) * (nv + 1)
		for i in range(nu + 1):
			var u := float(i) / nu
			var wide := 0.185 * pow(sin(PI * pow(u, 0.78)), 0.85) + 0.012 * (1.0 - u)
			var x := 0.50 * u
			var y := 0.26 * sin(u * 2.15) - 0.10 * u * u
			for k in range(nv + 1):
				var v := float(k) / nv * 2.0 - 1.0
				var fold := 0.055 * absf(v) * sin(PI * u) - 0.03 * v * v
				var thick := 0.012 * (1.0 - v * v) * sin(PI * clampf(u, 0.02, 0.98))
				st.set_smooth_group(0 if side > 0.0 else 1)
				st.add_vertex(Vector3(x, y + fold + thick * side, v * wide))
		for i in range(nu):
			for k in range(nv):
				var a := base + i * (nv + 1) + k
				var b := a + nv + 1
				var quad := [a, b, a + 1, a + 1, b, b + 1] if side > 0.0 else [a, a + 1, b, a + 1, b + 1, b]
				for q: int in quad:
					st.add_index(q)
	st.generate_normals()
	var m := st.commit()
	Shapes._cache["cube_leaf"] = m
	return m


# ---------- its own small life (looks only: no rule, size or place depends on it) ----------

var _mood := "open"
var _blink := 2.0
var _clock := 0.0
var _last := Vector3.INF
var _speed := Vector3.ZERO
var _bend := Vector2.ZERO        # the leaves: how far they are bent, and how fast
var _spring := Vector2.ZERO      # the body: stretch, and how fast it changes


func _ready() -> void:
	_clock = randf() * 10.0
	_blink = randf_range(1.0, 4.0)


func _process(delta: float) -> void:
	if delta <= 0.0 or not is_visible_in_tree():
		return
	var dt := minf(delta, 0.05)
	_clock += dt
	# Blinking: a tenth of a second, now and then twice.
	_blink -= dt
	if _mood == "open" and not (karma != "" and face_kind == ""):
		if _blink < 0.0 and _blink + dt >= 0.0:
			_show_face("calm")
		elif _blink < -0.11:
			_show_face("open")
			_blink = 0.16 if randf() < 0.18 else randf_range(2.2, 5.5)
	var here := global_position
	if _last == Vector3.INF or here.distance_to(_last) > 1.5:
		_last = here
		_speed = Vector3.ZERO
	var v := (here - _last) / delta
	_last = here
	var old := _speed
	_speed = _speed.lerp(v, minf(1.0, dt * 18.0))
	# A hop stretches it a little; landing presses it, and it springs back.
	var pull := clampf((_speed.y - old.y) / dt * 0.0011, -0.10, 0.10)
	var steps := 3
	for i in range(steps):
		var h := dt / steps
		_spring.y += (-260.0 * (_spring.x - pull) - 19.0 * _spring.y) * h
		_spring.x += _spring.y * h
	var breath := 0.010 * sin(_clock * 2.1)
	var tall := 1.0 + clampf(_spring.x, -0.13, 0.13) + breath
	inner.scale = Vector3(1.0 / sqrt(tall), tall, 1.0 / sqrt(tall))
	# It leans a little into the way it goes.
	var ahead := global_transform.basis.orthonormalized().inverse() * _speed
	inner.rotation.x = lerp_angle(inner.rotation.x, clampf(ahead.z * 0.018, -0.09, 0.09), minf(1.0, dt * 9.0))
	# The feet step in turn, quicker when it walks quicker, and stand still when it stands.
	var pace := Vector2(ahead.x, ahead.z).length()
	_stride = lerpf(_stride, clampf(pace * 0.6, 0.0, 1.0), minf(1.0, dt * 10.0))
	_step += minf(15.0, pace * 4.5) * dt
	for i in range(feet.size()):
		var turn := _step + PI * i
		feet[i].position.z = 0.17 * sin(turn) * _stride
		feet[i].position.y = 0.14 + 0.10 * maxf(0.0, cos(turn)) * _stride
	# The leaves trail behind the movement and swing back.
	if not leaves.is_empty():
		var wind := 0.05 * sin(_clock * 1.7) + 0.03 * sin(_clock * 3.1 + 1.0)
		var want := clampf(-ahead.z * 0.075 - _speed.y * 0.10, -0.5, 0.5) + wind
		for i in range(steps):
			var h := dt / steps
			_bend.y += (-120.0 * (_bend.x - want) - 8.5 * _bend.y) * h
			_bend.x += _bend.y * h
		for i in range(leaves.size()):
			var sx := 1.0 if i == 0 else -1.0
			var lift := 0.05 * sin(_clock * 1.3 + i * 1.9) - clampf(_speed.y * 0.10, -0.35, 0.35)
			leaves[i].rotation = Vector3(_bend.x * sx, 0.0 if i == 0 else PI, lift)
	if floor_at_zero:
		var up := maxf(0.0, position.y)
		shadow.position.y = 0.044 - position.y
		shadow.scale = Vector3.ONE * (1.0 - minf(0.35, up * 0.9))


func _show_face(kind: String) -> void:
	face_mat.albedo_texture = Shapes.picture_texture("face_%s_%s" % [face_kind, kind])


## "open", "calm" (eyes shut softly) or "ouch" (the child's cube only, Combat §2).
func set_face(kind: String) -> void:
	if karma != "" and kind == "ouch":
		kind = "open"
	if kind != "calm" and kind != "ouch":
		kind = "open"
	_mood = kind
	_show_face(kind)


func squash(amount: float) -> void:
	pivot.scale = Vector3(size * (1.0 + amount * 0.5), size * (1.0 - amount), size * (1.0 + amount * 0.5))


## The soft glow of Kevalgyan (REQ-KEV-03) or of a boosted move.
func set_glow(on: bool, glow_colour: Color = Color("#ffe9a8"), strength: float = 0.6) -> void:
	# Off is the cube's own soft light, not switched off (one shared drawing program:
	# Shapes.mat).
	# A glowing cube keeps some of its own colour and its round shading: at full strength
	# it burnt out to a flat white block (seen in pictures, 2026-12-26).
	body_mat.emission = glow_colour.lerp(colour, 0.45) if on else colour * Look.number("cube_self_light", 0.0)
	body_mat.emission_energy_multiplier = strength * Look.number("cube_glow", 0.65) if on else 1.0
	if on and glow_light == null:
		glow_light = OmniLight3D.new()
		glow_light.omni_range = 3.0
		glow_light.light_energy = 0.8
		glow_light.position = Vector3(0, 1.0, 0)
		add_child(glow_light)
	if glow_light != null:
		glow_light.visible = on
		glow_light.light_color = glow_colour
