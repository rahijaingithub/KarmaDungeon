class_name MoveStage
extends SubViewportContainer
## A small 3D stage that shows the child's cube doing a move, for the "New move"
## card (REQ-MOVE-05: "the cube doing the move once").

var move := ""
var defeated: Array = []
var vp: SubViewport
var cube: CubeActor
var dummy: CubeActor
var t: Tables
var loop := false


static func make(move_name: String, defeated_now: Array) -> MoveStage:
	var s := MoveStage.new()
	s.move = move_name
	s.defeated = defeated_now
	return s


func _ready() -> void:
	t = Game.tables()
	stretch = true
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.size = Vector2i(600, 260)
	add_child(vp)
	var env := WorldEnvironment.new()
	var e := Look.environment(Color(0, 0, 0, 0))
	e.background_mode = Environment.BG_CLEAR_COLOR
	env.environment = e
	vp.add_child(env)
	vp.add_child(Look.sun())
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2.0, 6.0)
	cam.fov = 45
	vp.add_child(cam)
	cam.look_at(Vector3(0, 0.9, 0))
	cam.current = true
	vp.add_child(Shapes.box(Vector3(8, 0.1, 3), Shapes.mat(Color("#d8c9e8"), 0.8), Vector3(0, -0.05, 0)))
	var colour := Color(String(Session.current.get("colour", "#6fb8ff")))
	cube = CubeActor.make(colour)
	cube.position = Vector3(-1.3 if t.is_shedding(move) else 0.0, 0, 0)
	cube.rotation.y = PI * 0.5 if t.is_shedding(move) else 0.0
	cube.set_meta("home", cube.position)
	vp.add_child(cube)
	if t.is_shedding(move):
		dummy = CubeActor.make(Color("#c9c3e8"), "")
		dummy.position = Vector3(1.4, 0, 0)
		dummy.rotation.y = -PI * 0.5
		dummy.set_meta("home", dummy.position)
		vp.add_child(dummy)
	play()


func play() -> void:
	await MoveFx.wait(self, 0.4)
	if not is_inside_tree():
		return
	var boosted := Boosts.is_boosted(t, move, defeated)
	var glow := Color(Boosts.glow_colour(t, move)) if boosted else Color.TRANSPARENT
	if t.is_shedding(move):
		await MoveFx.shed(cube, dummy, move, boosted, glow, 2)
		if loop and is_inside_tree():
			await MoveFx.wait(self, 1.0)
			if is_inside_tree():
				play()
	else:
		if move == "Heal":
			MoveFx.heal(cube)
		await MoveFx.shield_on(cube, move, boosted, glow)
		await MoveFx.wait(self, 0.8)
		if not is_inside_tree():
			return
		await MoveFx.shield_off(cube, move, cube.colour)
	if loop and is_inside_tree():
		await MoveFx.wait(self, 0.8)
		if is_inside_tree():
			play()
