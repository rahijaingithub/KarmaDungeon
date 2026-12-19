class_name Controls
extends RefCounted
## One set of named actions for keyboard, mouse and controller (TECHNICAL_DESIGN.md
## 2.5, "InputHub"), made from data/controls.json when the game starts.

static var ready_done := false
## Each action's controller buttons and sticks for most controllers (data/controls.json).
static var pad_specs: Dictionary = {}
## Controllers with their own buttons, found by name (data/controls.json "pads").
static var pad_kinds: Array = []
## The controller kind each connected controller uses: device -> its "name" in "pads",
## or "" for the usual buttons. Shown in the log book.
static var pad_kind_of: Dictionary = {}


static func setup() -> void:
	if ready_done:
		return
	ready_done = true
	var d = DataLoader.read_json("res://data/controls.json")
	if not (d is Dictionary):
		return
	var actions: Dictionary = d["actions"]
	pad_kinds = d.get("pads", [])
	for action in actions:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, 0.3)
		pad_specs[action] = []
		for spec in actions[action]:
			if String(spec).begins_with("key:"):
				InputMap.action_add_event(action, event_for(String(spec)))
			else:
				pad_specs[action].append(String(spec))
	apply_pads()


## Puts the controller buttons on the actions. Most controllers share one set; a
## controller named in "pads" (the owner's Retro-bit, as in Path to Moksha; owner,
## 2026-12-18) gets its own buttons for the actions it lists, and only that controller
## does. Run again when a controller is plugged in or out. `connected` maps device to
## name; left empty, the connected controllers are read.
static func apply_pads(connected: Dictionary = {}) -> void:
	if connected.is_empty():
		for dev in Input.get_connected_joypads():
			connected[dev] = Input.get_joy_name(dev)
	pad_kind_of.clear()
	for dev in connected:
		pad_kind_of[dev] = kind_for(String(connected[dev]))
	var own := false
	for dev in pad_kind_of:
		if pad_kind_of[dev] != "":
			own = true
	for action in pad_specs:
		for ev in InputMap.action_get_events(action):
			if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
				InputMap.action_erase_event(action, ev)
		if not own:
			_add_pad(action, pad_specs[action], -1)
			continue
		for dev in pad_kind_of:
			var specs: Array = pad_specs[action]
			var kind := _kind(String(pad_kind_of[dev]))
			if kind.has("actions") and (kind["actions"] as Dictionary).has(action):
				specs = kind["actions"][action]
			_add_pad(action, specs, int(dev))
	# Menus in Godot's own controls follow the same choose and back.
	for pair in [["ui_accept", "choose"], ["ui_cancel", "back"]]:
		for ev in InputMap.action_get_events(pair[0]):
			if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
				InputMap.action_erase_event(pair[0], ev)
		for ev in InputMap.action_get_events(pair[1]):
			InputMap.action_add_event(pair[0], ev)


## The "pads" kind whose name words are all in this controller's name, or "".
static func kind_for(pad_name: String) -> String:
	var low := pad_name.to_lower()
	for k in pad_kinds:
		for words in k.get("names", []):
			var all_in := true
			for w in String(words).to_lower().split(" ", false):
				if not low.contains(w):
					all_in = false
			if all_in:
				return String(k["name"])
	return ""


static func _kind(kind_name: String) -> Dictionary:
	for k in pad_kinds:
		if String(k["name"]) == kind_name:
			return k
	return {}


static func _add_pad(action: String, specs: Array, dev: int) -> void:
	for spec in specs:
		var ev := event_for(String(spec))
		if ev != null:
			ev.device = dev
			InputMap.action_add_event(action, ev)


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
