class_name BridgeView
extends Node3D
## Crossing a rope bridge in its own side view (REQ-BRIDGE-03 to -09, REQ-DUN-14).
## Camera angle and distance, bridge length and the lean bar as in the approved
## bridge sample (prototypes/bridge_sample/index.html lines 27-30, 98). The swing is
## BridgeModel (rules). ended: 1 crossed, 0 fell, -1 walked back off the start.

signal ended(outcome: int)

var bridge: Dictionary
var from_a := true
var model: BridgeModel
var look: BridgeLook
var cube: CubeActor
var camera: Camera3D
var bar: ProgressBar
var note: Label
var done := false
var mode := "kid"
var hop := 0.0
var creak_clock := 0.0
var warned := false
var t: Tables
const X0 := -4.0


static func make(b: Dictionary, start_a: bool, run: RunState) -> BridgeView:
	var v := BridgeView.new()
	v.bridge = b
	v.from_a = start_a
	v.mode = run.mode
	v.t = Game.tables()
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	var a: Vector2 = b["a"]
	v.model = BridgeModel.make(tuning, run.mode, a.distance_to(b["b"]), run.kevalgyan)
	return v


func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Look.environment(Color("#7a6ad8"))
	env.environment.fog_density = 0.02
	add_child(env)
	add_child(Look.sun())
	look = BridgeLook.make(model.length)
	look.position = Vector3(X0, 0, 0)
	add_child(look)
	var cliff := Shapes.textured(Color("#7c72c0"), 3, 0.09, 0.5, 0.85)
	add_child(Shapes.box(Vector3(4, 8, 4), cliff, Vector3(X0 - 2.0, -4.0, 0)))
	add_child(Shapes.box(Vector3(4, 8, 4), cliff, Vector3(X0 + model.length + 2.0, -4.0, 0)))
	add_child(Shapes.box(Vector3(80, 0.2, 60), Shapes.mat(Color("#5d4fb8"), 1.0), Vector3(0, -9.0, 0)))
	var mist_at := Node3D.new()
	mist_at.position = Vector3(0, -6.0, 0)
	add_child(mist_at)
	Fx.mist(mist_at, 6.0)
	cube = CubeActor.make(Color(String(Session.current.get("colour", "#6fb8ff"))))
	add_child(cube)
	if Session.run.kevalgyan:
		cube.set_glow(true, Color("#ffe9a8"), 0.6)
	camera = Camera3D.new()
	camera.fov = 36
	add_child(camera)
	camera.position = Vector3(-8.5, 7.2, 13.5)
	camera.look_at(Vector3(0.6, -0.6, 0))
	camera.current = true
	var ui := CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	var root := Control.new()
	root.theme = UI.theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	var box := UI.vbox(6)
	box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	box.position = Vector2(-200, 20)
	box.custom_minimum_size = Vector2(400, 0)
	box.add_child(UI.label(t.say("bridge_title_claude"), 24, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	bar = ProgressBar.new()
	bar.max_value = 1.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(400, 22)
	box.add_child(bar)
	note = UI.label("", 22, UI.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(note)
	root.add_child(box)
	model.s = 0.0
	_place()
	Sound.play("step_wood")


func _place() -> void:
	var s := model.s if from_a else 1.0 - model.s
	look.layout(model.lean())
	var p := look.deck_point(s)
	cube.position = look.position + p + Vector3(0, 0.05 + 0.1 * absf(sin(hop)), 0)
	cube.rotation = Vector3(look.lean * look.shape(s), PI * 0.5 if from_a else -PI * 0.5, 0)
	var d := model.danger()
	bar.value = d
	var sb := UI.box(Color("#5fd6a0").lerp(Color("#ff6b6b"), d), Color(0, 0, 0, 0), 0, 8, 0)
	bar.add_theme_stylebox_override("fill", sb)


func _physics_process(delta: float) -> void:
	if done:
		return
	var x := Input.get_axis("move_left", "move_right")
	var y := Input.get_axis("move_down", "move_up")
	# Up always goes forward; left and right follow the screen.
	var push := y
	if absf(x) > absf(y):
		push = x if from_a else -x
	var v := model.step(delta, push, Input.is_action_pressed("run"))
	if v > 0.0:
		hop += delta * 13.0
	note.text = t.say("bridge_wind_claude") if model.warn > 0.0 or model.gust_left > 0.0 else ""
	if model.warn > 0.0 and not warned:
		warned = true
		Sound.play("bridge_wind_warn")
	elif model.warn <= 0.0 and warned and model.gust_left > 0.0:
		warned = false
		Sound.play("bridge_wind")
	creak_clock -= delta
	if model.danger() > 0.4 and creak_clock <= 0.0:
		creak_clock = 0.8
		Sound.play("bridge_creak")
	if v > 0.0 and fmod(hop, PI) < delta * 13.0:
		Sound.play("step_wood")
	_place()
	if model.flipped:
		_fall()
	elif model.at_far_end():
		done = true
		ended.emit(1)
	elif model.at_start() and push < -0.2:
		done = true
		ended.emit(-1)


## A flip is quick and soft: the cube drops out of sight and pops back (REQ-BRIDGE-05).
func _fall() -> void:
	done = true
	note.text = t.say("bridge_flips_claude")
	Sound.play("bridge_flip")
	var tw := create_tween()
	tw.tween_method(func(a: float) -> void: look.layout(a), look.lean, PI * signf(look.lean + 0.001), 0.45)
	tw.parallel().tween_property(cube, "position:y", cube.position.y - 9.0, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func() -> void: Sound.play("bridge_fall"))
	tw.tween_interval(0.4)
	tw.tween_callback(func() -> void: ended.emit(0))
