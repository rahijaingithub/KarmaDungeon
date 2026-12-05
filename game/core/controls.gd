class_name Controls
extends RefCounted
## One set of named actions for keyboard, mouse and controller (TECHNICAL_DESIGN.md
## 2.5, "InputHub"), made from data/controls.json when the game starts.

static var ready_done := false


static func setup() -> void:
	if ready_done:
		return
	ready_done = true
	var d = DataLoader.read_json("res://data/controls.json")
	if not (d is Dictionary):
		return
	var actions: Dictionary = d["actions"]
	for action in actions:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, 0.3)
		for spec in actions[action]:
			var ev := event_for(String(spec))
			if ev != null:
				InputMap.action_add_event(action, ev)
	# Menus in Godot's own controls follow the same choose and back.
	for pair in [["ui_accept", "choose"], ["ui_cancel", "back"]]:
		for ev in InputMap.action_get_events(pair[1]):
			InputMap.action_add_event(pair[0], ev)


static func event_for(spec: String) -> InputEvent:
	var p := spec.split(":")
	match p[0]:
		"key":
			var k := InputEventKey.new()
			k.physical_keycode = OS.find_keycode_from_string(p[1])
			return k
		"button":
			var b := InputEventJoypadButton.new()
			b.button_index = int(p[1]) as JoyButton
			b.device = -1
			return b
		"axis":
			var a := InputEventJoypadMotion.new()
			a.axis = int(p[1]) as JoyAxis
			a.axis_value = float(p[2])
			a.device = -1
			return a
	return null


## True for any key, button, stick move or mouse click (REQ-PUZ-15, DEC-063).
static func is_any_press(event: InputEvent) -> bool:
	if event is InputEventKey:
		return (event as InputEventKey).pressed
	if event is InputEventMouseButton:
		return (event as InputEventMouseButton).pressed
	if event is InputEventJoypadButton:
		return (event as InputEventJoypadButton).pressed
	if event is InputEventJoypadMotion:
		return absf((event as InputEventJoypadMotion).axis_value) > 0.4
	return false
