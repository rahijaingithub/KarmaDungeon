extends Node3D
## Build step 0: the set-up check page (docs/TECHNICAL_DESIGN.md section 9, row 0).
##
## It is not part of the game and its words are not game words. It proves, on the
## web link, that: a 3D picture is drawn; the machine's facts can be read (8.7);
## a typed name is still there after the browser is closed; a click makes a sound;
## a controller button is seen and named. It is replaced at build step 2.

const SAVE_PATH := "user://karma_dungeon/step0_name.json"
## Placeholder colours for this page only. The game's colours come at step 4.
const SKY_CUBE := Color(0.45, 0.75, 0.95)
const FLOOR := Color(0.85, 0.80, 0.70)
const BACKDROP := Color(0.16, 0.18, 0.26)
const TURN_PER_SECOND := 0.6

var _cube: MeshInstance3D
var _facts: Label
var _name_edit: LineEdit
var _name_status: Label
var _pad: Label
var _beep: AudioStreamPlayer
var _load_seconds := 0.0
var _browser := ""
var _graphics := ""
var _since_facts := 0.0


func _ready() -> void:
	_load_seconds = _read_load_seconds()
	_browser = _read_browser()
	_graphics = _read_graphics()
	_build_world()
	_build_page()
	_show_saved_name()
	_update_facts()


func _process(delta: float) -> void:
	# Movement goes by time, not by frames (CLAUDE.md building rules).
	_cube.rotate_y(TURN_PER_SECOND * delta)
	_since_facts += delta
	if _since_facts >= 0.5:
		_since_facts = 0.0
		_update_facts()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _name_edit.has_focus():
		go_back()
		return
	if event is InputEventJoypadButton and event.pressed:
		_pad.text = "Controller: %s\nButton: %s" % [
			Input.get_joy_name(event.device), event.as_text()]


func _build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = BACKDROP
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.5
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 35.0, 0.0)
	add_child(sun)

	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(10.0, 10.0)
	add_child(_mesh_node(floor_mesh, FLOOR, Vector3.ZERO))

	_cube = _mesh_node(BoxMesh.new(), SKY_CUBE, Vector3(0.0, 0.5, 0.0))
	add_child(_cube)

	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(2.5, 2.6, 4.5)
	cam.look_at(Vector3(-0.8, 0.4, 0.0))


func _mesh_node(mesh: Mesh, colour: Color, at: Vector3) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = at
	return node


func _build_page() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_TOP_LEFT)
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	layer.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)

	# A way back to the build-step pages, as on the other steps (web test, 9 Dec).
	box.add_child(_button("Back", go_back))
	var title := _label("Karma Dungeon: set-up check (build step 0)", 24)
	box.add_child(title)
	_facts = _label("", 18)
	box.add_child(_facts)

	box.add_child(_label("1. Type a name and press Save. Close the browser, open the link again.", 18))
	var row := HBoxContainer.new()
	_name_edit = LineEdit.new()
	_name_edit.max_length = 12
	_name_edit.custom_minimum_size = Vector2(220.0, 0.0)
	_name_edit.add_theme_font_size_override("font_size", 18)
	row.add_child(_name_edit)
	row.add_child(_button("Save", _on_save))
	box.add_child(row)
	_name_status = _label("", 18)
	box.add_child(_name_status)

	box.add_child(_label("2. Press this. You should hear a short sound.", 18))
	var sound_row := HBoxContainer.new()
	sound_row.add_child(_button("Make a sound", _on_sound))
	box.add_child(sound_row)

	box.add_child(_label("3. Press any button on a game controller.", 18))
	_pad = _label("Controller: none seen yet", 18)
	box.add_child(_pad)

	_beep = AudioStreamPlayer.new()
	_beep.stream = _make_beep()
	add_child(_beep)


func _label(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	return l


func _button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(on_press)
	return b


func _on_save() -> void:
	var typed := _name_edit.text.strip_edges()
	if typed.is_empty():
		_name_status.text = "Type a name first."
		return
	if SafeFile.write_json(SAVE_PATH, {"name": typed}):
		_name_status.text = "Saved: " + typed
	else:
		_name_status.text = "Could not save on this computer."


func _on_sound() -> void:
	_beep.play()


func _show_saved_name() -> void:
	var saved: Variant = SafeFile.read_json(SAVE_PATH)
	if saved is Dictionary and saved.get("name") is String:
		_name_edit.text = saved["name"]
		_name_status.text = "Found from last time: " + saved["name"]
	else:
		_name_status.text = "No name saved yet."


func _update_facts() -> void:
	var screen := _read_screen()
	var window := get_window().size
	_facts.text = "\n".join([
		"Browser: " + _browser,
		"Graphics: " + _graphics,
		"Screen: %d x %d    Game area: %d x %d" % [screen.x, screen.y, window.x, window.y],
		"Pictures a second: %d" % Engine.get_frames_per_second(),
		"Load time: %.1f seconds" % _load_seconds,
		"Godot " + Engine.get_version_info()["string"],
	])


func _read_screen() -> Vector2i:
	if OS.has_feature("web"):
		return Vector2i(
			int(JavaScriptBridge.eval("screen.width", true)),
			int(JavaScriptBridge.eval("screen.height", true)))
	return DisplayServer.screen_get_size()


## The graphics chip. A browser gives Godot only a general name, so on the web the
## browser is asked directly; it may still refuse and give the general name.
func _read_graphics() -> String:
	var plain := "%s (%s)" % [
		RenderingServer.get_video_adapter_name(),
		RenderingServer.get_video_adapter_vendor()]
	if not OS.has_feature("web"):
		return plain
	var js := "(function(){try{var g=document.createElement('canvas').getContext('webgl2');" 		+ "var e=g.getExtension('WEBGL_debug_renderer_info');" 		+ "return e?g.getParameter(e.UNMASKED_RENDERER_WEBGL):'';}catch(x){return '';}})()"
	var asked := str(JavaScriptBridge.eval(js, true))
	return asked if not asked.is_empty() and asked != "<null>" else plain


func _read_browser() -> String:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("navigator.userAgent", true))
	return "not a browser (%s)" % OS.get_name()


## Seconds from opening the page (web) or starting the program to this page showing.
func _read_load_seconds() -> float:
	if OS.has_feature("web"):
		return float(JavaScriptBridge.eval("performance.now()", true)) / 1000.0
	return Time.get_ticks_msec() / 1000.0


## A short soft tone made in code, so step 0 needs no sound file.
func _make_beep() -> AudioStreamWAV:
	var rate := 22050
	var seconds := 0.25
	var count := int(rate * seconds)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / rate
		var fade := 1.0 - float(i) / count
		var v := sin(TAU * 660.0 * t) * 0.4 * fade
		data.encode_s16(i * 2, int(v * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav


## Back to the list of build-step pages (Esc or the Back button).
func go_back() -> void:
	get_tree().change_scene_to_file("res://screens/hub.tscn")
