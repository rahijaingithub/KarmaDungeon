extends Node3D
## Build step 3: the look check and the speed walk (TECHNICAL_DESIGN.md 3.3, 8.3).
## Fixed camera spots that match still frames of the approved video, to set side by
## side; the High, Middle and Low levels can be forced here (a test page, not the
## game); and a fixed walk that records the lowest and average pictures a second.

const SPOTS := [
	["Central Hall, looking north (video: hall with the lamps)", Vector3(0, 2.95, 4.2), Vector3(0, 0.9, -6)],
	["North Arm, looking out along the arm", Vector3(0, 2.95, -8), Vector3(0, 0.9, -30)],
	["Jnanavaraniya Room", Vector3(14.0, 2.8, -25.2), Vector3(9.6, 0.9, -27.3)],
	["North-East Quiz Room", Vector3(15.5, 2.9, -9.6), Vector3(15.5, 0.6, -15.5)],
	["Kevalgyan glow in the hall", Vector3(0, 2.4, 3.6), Vector3(0, 1.0, 0)],
]

var t: Tables
var map: LayoutMap
var dungeon: Dungeon
var camera: Camera3D
var env: WorldEnvironment
var info: Label
var fps_label: Label
var cube: CubeActor
var spot := 0
var walking := false
var walk_time := 0.0
var samples: Array[float] = []
const WALK_PATH := [Vector3(0, 2.95, 4), Vector3(0, 2.95, -20), Vector3(0, 2.95, -31.5), Vector3(11.5, 2.95, -31.5), Vector3(11.5, 2.95, -27), Vector3(0, 2.95, -31.5), Vector3(0, 2.95, 0), Vector3(20, 2.95, 0), Vector3(31.5, 2.95, 0)]
const WALK_SECONDS := 24.0


func _ready() -> void:
	t = Game.tables()
	Controls.setup()
	map = LayoutMap.build(DataLoader.read_json("res://data/layout.json"), t)
	env = WorldEnvironment.new()
	env.environment = Look.environment()
	add_child(env)
	add_child(Look.sun())
	dungeon = Dungeon.make(t, map)
	add_child(dungeon)
	var all: Array = []
	for k in t.karmas:
		all.append(k["name"])
	dungeon.show_progress(all.slice(0, 4), true, true)
	cube = CubeActor.make(Color("#6fb8ff"))
	add_child(cube)
	camera = Camera3D.new()
	camera.fov = 62
	add_child(camera)
	camera.current = true
	var ui := CanvasLayer.new()
	add_child(ui)
	var root := Control.new()
	root.theme = UI.theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	var col := UI.vbox(6)
	col.position = Vector2(14, 14)
	info = UI.label("", 18, UI.GOLD)
	col.add_child(info)
	fps_label = UI.label("", 18, UI.CREAM)
	col.add_child(fps_label)
	var row := UI.hbox(6)
	row.add_child(UI.button("Next spot", func() -> void: show_spot(spot + 1), 16))
	for i in range(3):
		var lv := i
		row.add_child(UI.button(["High", "Middle", "Low"][i], func() -> void: set_level(lv), 16))
	row.add_child(UI.button("Speed walk", start_walk, 16))
	row.add_child(UI.button("Back", func() -> void: get_tree().change_scene_to_file("res://screens/hub.tscn"), 16))
	col.add_child(row)
	root.add_child(col)
	set_level(0)
	show_spot(0)


func set_level(lv: int) -> void:
	Look.level = lv
	env.environment.glow_enabled = lv == 0
	Look.apply(self)
	show_spot(spot)


func show_spot(i: int) -> void:
	spot = i % SPOTS.size()
	var s: Array = SPOTS[spot]
	camera.position = s[1]
	camera.look_at(s[2])
	var keval := spot == 4
	cube.visible = spot == 0 or keval
	cube.position = Vector3(0, 0, 0.6) if keval else Vector3(0, 0, 1.6)
	cube.rotation.y = PI
	cube.set_glow(keval, Color("#ffe9a8"), 0.6)
	info.text = "%s   [look: %s]" % [s[0], ["High", "Middle", "Low"][Look.level]]


func start_walk() -> void:
	walking = true
	walk_time = 0.0
	samples.clear()
	cube.visible = false


func _process(delta: float) -> void:
	if walking:
		walk_time += delta
		var f := walk_time / WALK_SECONDS * (WALK_PATH.size() - 1)
		var i := mini(int(f), WALK_PATH.size() - 2)
		var p: Vector3 = (WALK_PATH[i] as Vector3).lerp(WALK_PATH[i + 1], f - i)
		var q: Vector3 = WALK_PATH[mini(i + 2, WALK_PATH.size() - 1)]
		camera.position = p
		if p.distance_to(q) > 0.1:
			camera.look_at(Vector3(q.x, 0.9, q.z))
		if walk_time > 1.0:
			samples.append(1.0 / maxf(delta, 0.0001))
		if walk_time >= WALK_SECONDS:
			walking = false
			var lo := 9999.0
			var sum := 0.0
			for v in samples:
				lo = minf(lo, v)
				sum += v
			var avg := sum / maxf(1.0, samples.size())
			fps_label.text = "Speed walk done (%s look): lowest %d, average %d pictures a second. Aim 60, floor 30." % [["High", "Middle", "Low"][Look.level], int(lo), int(avg)]
			print(fps_label.text)
			show_spot(spot)
	else:
		fps_label.text = fps_label.text if fps_label.text.begins_with("Speed walk done") else "Pictures a second: %d" % Engine.get_frames_per_second()
