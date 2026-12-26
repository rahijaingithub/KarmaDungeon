class_name Portrait
extends RefCounted
## Pictures of the real cubes for the flat pages: the same 3D cube a child walks with,
## photographed once in a small hidden picture, so the pages and the dungeon show the
## same friend (DEC-119; before, the pages had a separate flat drawing). Where nothing
## can be drawn (the tests' game without a window) the flat drawing is used.

const PX := 384
## Metres from top to bottom of a picture; the cube's body is 1.7 m wide.
const TALL := 3.4
const EYE_Y := 1.16
const MOST := 40            # kept pictures; a colour that keeps changing is drawn flat

static var _made := {}
static var _done := {}          # the finished pictures, with small copies for small sizes
static var _names := {}


## The picture of the child's cube (karma "") or a karma cube, or null.
static func of(colour: Color, karma: String = "", face: String = "open") -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	var key := "%s_%s_%s" % [colour.to_html(false), karma, face]
	if _done.has(key):
		return _done[key]
	if _made.has(key) and is_instance_valid(_made[key]):
		return (_made[key] as SubViewport).get_texture()
	if _made.size() >= MOST:
		return null
	var vp := SubViewport.new()
	vp.size = Vector2i(PX, PX)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var env := WorldEnvironment.new()
	env.environment = Look.environment()
	Look.filmic(env.environment, "portrait_exposure")
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.glow_enabled = false
	env.environment.fog_enabled = false
	env.environment.ambient_light_color = Color("#d8ccf2")
	env.environment.ambient_light_energy = Look.number("portrait_ambient", 0.55)
	vp.add_child(env)
	var key_light := DirectionalLight3D.new()
	key_light.light_color = Color("#fff0d8")
	key_light.light_energy = Look.number("portrait_light", 1.0)
	key_light.rotation_degrees = Vector3(-48, -32, 0)
	vp.add_child(key_light)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = TALL
	cam.near = 0.1
	cam.far = 30.0
	vp.add_child(cam)
	var cube := CubeActor.make(colour, karma, 1.0)
	cube.shadow.visible = false
	cube.set_face(face)
	cube.rotation.y = -0.30 if karma != "" else 0.30
	cube.process_mode = Node.PROCESS_MODE_DISABLED
	vp.add_child(cube)
	cam.transform = Transform3D(Basis.IDENTITY, Vector3(0, EYE_Y + 2.6, 9.6)).looking_at(Vector3(0, EYE_Y, 0))
	cam.current = true
	_made[key] = vp
	# The picture is taken as soon as the game can add to its window, and kept.
	_shoot(vp, key)
	tree.root.add_child.call_deferred(vp)
	return vp.get_texture()


## Drawn for a few frames, then kept as it is: with a single frame the picture could
## stay empty when a page opened it (seen on the mode page).
static func _shoot(vp: SubViewport, key: String) -> void:
	await vp.ready
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in range(4):
		await vp.get_tree().process_frame
	if is_instance_valid(vp):
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		# Kept as a plain picture with smaller and smaller copies: drawn small from one
		# big picture, its edges were jagged (seen in pictures, 2026-12-26).
		var img := vp.get_texture().get_image()
		if img == null or img.is_empty():
			return
		img.fix_alpha_edges()
		img.generate_mipmaps()
		_done[key] = ImageTexture.create_from_image(img)
		vp.get_tree().root.propagate_call("queue_redraw")


## Draws a picture where the flat drawing would be: c is the middle of the body and s
## its width; stretch presses or pulls it from its foot.
static func draw(ci: CanvasItem, tex: Texture2D, c: Vector2, s: float, stretch: Vector2 = Vector2.ONE, alpha: float = 1.0) -> void:
	var side := s * TALL / 1.7
	var foot := Vector2(c.x, c.y + s * 0.46)
	var down := foot_down()
	var box := Vector2(side * stretch.x, side * stretch.y)
	# A soft patch of shade on the floor under it.
	for i in range(7):
		ScreenBase.ellipse(ci, foot + Vector2(0, -s * 0.02), s * (0.62 - i * 0.045) * stretch.x, s * (0.14 - i * 0.013), 0.0, Color(0.02, 0.01, 0.06, 0.055 * alpha))
	ci.draw_texture_rect(tex, Rect2(foot - Vector2(box.x * 0.5, box.y * down), box), false, Color(1, 1, 1, alpha))


## Where the foot is inside a picture, from its top (0 to 1).
static func foot_down() -> float:
	return 0.5 + (EYE_Y - 0.06) * cos(atan2(2.6, 9.6)) / TALL


## Which karma has this colour ("" when none has).
static func karma_of(colour: Color) -> String:
	if _names.is_empty():
		for k: Dictionary in Game.tables().karmas:
			_names[Color(String(k["colour"])).to_html(false)] = String(k["name"])
	return String(_names.get(colour.to_html(false), ""))
