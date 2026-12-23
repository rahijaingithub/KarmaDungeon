class_name PlayLog
extends Node
## The log book for test play (owner, 2026-12-18: "create a log book which log all the
## button which are preseed at different locations of the page ... You also save
## creeshot and record the timestamps of each action."). Off for children: it is on only
## with "?log" at the end of the web link, or "--log" after the exe's name.
##
## For every key, controller button, stick push and mouse click it writes the time,
## what was pressed (with the controller's own button number and name), what the game
## takes it as, where the player was (the page, the box on top, the room), what was
## highlighted, and, a moment later, what changed; and it keeps a small screenshot.
## F9 saves it all as one page (book.html): on the web it is downloaded, on the exe it
## opens. The last three plays are kept, in user://play_log/.
##
## Speed (owner, 2026-12-22: "I feel bit lag not serious"; DEC-117): every 5 seconds a
## "speed" line gives the pictures a second, the average and the longest picture, how
## many pictures took over 33 and over 50 ms, the look level, where the player was,
## and how long the log book itself spent on its lines and screenshots. A single
## picture over 100 ms gets a "long picture" line at once (at most one a second, so a
## slow computer does not fill the book; the speed line counts them all). Times are the real clock,
## because the engine caps the frame time it reports (W-01).

const ROOT := "user://play_log"
const KEEP_PLAYS := 3
const SHOT_GAP := 0.5           # seconds between two screenshots at most
const SHOT_WIDTH := 640
const AFTER := 0.4              # seconds until "what changed" is looked at
const MOST_SHOTS := 1500        # a long play stops taking pictures here (about 30 MB)
const STICK_PUSH := 0.5
const SPEED_EVERY := 5.0        # seconds between two speed lines
const LONG_MS := 100.0          # a picture this long gets its own line
const PAUSE_MS := 2000.0        # a gap this long is the game hidden or stopped, not slow

var dir := ""
var started_ms := 0
var count := 0
var shots := 0
var last_shot := -100.0
var last_place := ""
var place_clock := 0.0
var _stick: Dictionary = {}     # "device:axis" -> -1, 0 or 1
var _note: Label
var _note_clock := 0.0
var _last_us := 0
var _shot_at_us := 0            # when the last screenshot was taken (real clock)
var speed := {}                 # this window's counts, see note_picture()
var since_long := 99.0          # seconds since the last "long picture" line


## True when the log book was asked for: "?log" on the web link, "--log" for the exe.
static func wanted() -> bool:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval(
				"new URLSearchParams(location.search).has('log') ? 'yes' : 'no'", true)) == "yes"
	return OS.get_cmdline_user_args().has("--log") or OS.get_cmdline_args().has("--log")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	started_ms = Time.get_ticks_msec()
	dir = "%s/%s" % [ROOT, Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")]
	DirAccess.make_dir_recursive_absolute(dir)
	_drop_old_plays()
	var layer := CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	_note = Label.new()
	# Bottom left, clear of the room's name and the small map at the top left.
	_note.anchor_top = 1.0
	_note.anchor_bottom = 1.0
	_note.offset_left = 8.0
	_note.offset_top = -24.0
	_note.add_theme_font_size_override("font_size", 14)
	_note.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
	_note.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_note.add_theme_constant_override("outline_size", 4)
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note.text = Game.tables().say("log_on_claude")
	layer.add_child(_note)
	speed = new_speed()
	write({"what": "start", "game": "Karma Dungeon", "system": OS.get_name(),
			"web": OS.has_feature("web"), "window": str(get_viewport().get_visible_rect().size),
			"browser": _browser(), "screen_refresh": DisplayServer.screen_get_refresh_rate(),
			"vsync": DisplayServer.window_get_vsync_mode(),
			"physics_per_second": Engine.physics_ticks_per_second, "look": Look.level})
	for dev in Input.get_connected_joypads():
		_pad_line(dev, true)
	Input.joy_connection_changed.connect(_pad_line)


func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	if _last_us > 0:
		var shot_near := _shot_at_us > 0 and now - _shot_at_us < 200000
		for line: Dictionary in note_picture((now - _last_us) / 1000.0, shot_near):
			line["look"] = Look.level
			line["place"] = place(false)
			line["focused"] = get_window().has_focus()
			write(line)
	_last_us = Time.get_ticks_usec()
	place_clock += delta
	if place_clock >= 0.25:
		place_clock = 0.0
		var p := place(false)
		if p != last_place:
			var was := last_place
			last_place = p
			if was != "":
				write({"what": "page", "from": was, "to": p}, true)
	if _note_clock > 0.0:
		_note_clock -= delta
		if _note_clock <= 0.0:
			_note.text = Game.tables().say("log_on_claude")


func _input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).keycode == KEY_F9:
		if event.is_pressed() and not event.is_echo():
			save_book()
		return
	var said := describe(event)
	if said == "":
		return
	var line := {"what": "press", "press": said, "takes_as": actions_of(event),
			"place": place(), "highlight": highlight()}
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		line["pad"] = Input.get_joy_name(event.device)
		line["device"] = event.device
		line["pad_kind"] = Controls.pad_kind_of.get(event.device, "")
	var n := write(line, true)
	get_tree().create_timer(AFTER, true, false, true).timeout.connect(func() -> void:
		var after := {"what": "after", "of": n, "place": place(), "highlight": highlight()}
		after["changed"] = after["place"] != line["place"] or after["highlight"] != line["highlight"]
		write(after))


static func new_speed() -> Dictionary:
	return {"seconds": 0.0, "pictures": 0, "worst": 0.0, "over_33": 0, "over_50": 0, "long": 0,
			"log_ms": 0.0, "shot_worst": 0.0}


## Counts one picture that took `ms` (real clock). Returns the lines to write: a
## "long picture" line for one over LONG_MS, and a "speed" line every SPEED_EVERY
## seconds. `shot_near`: the log book took a screenshot just before. Kept apart from
## the engine so it can be tested.
func note_picture(ms: float, shot_near := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if ms >= PAUSE_MS:
		speed = new_speed()
		return out
	speed["seconds"] = float(speed["seconds"]) + ms / 1000.0
	since_long += ms / 1000.0
	speed["pictures"] = int(speed["pictures"]) + 1
	speed["worst"] = maxf(float(speed["worst"]), ms)
	if ms > 33.4:
		speed["over_33"] = int(speed["over_33"]) + 1
	if ms > 50.0:
		speed["over_50"] = int(speed["over_50"]) + 1
	if ms >= LONG_MS:
		speed["long"] = int(speed["long"]) + 1
	if ms >= LONG_MS and since_long >= 1.0:
		since_long = 0.0
		out.append({"what": "long picture", "ms": snappedf(ms, 0.1), "log_book_screenshot_just_before": shot_near})
	if float(speed["seconds"]) >= SPEED_EVERY:
		var secs := float(speed["seconds"])
		out.append({"what": "speed",
				"pictures_per_second": snappedf(int(speed["pictures"]) / secs, 0.1),
				"average_ms": snappedf(secs * 1000.0 / int(speed["pictures"]), 0.1),
				"longest_ms": snappedf(float(speed["worst"]), 0.1),
				"over_33_ms": speed["over_33"], "over_50_ms": speed["over_50"],
				"over_100_ms": speed["long"],
				"log_book_ms": snappedf(float(speed["log_ms"]), 0.1),
				"longest_screenshot_ms": snappedf(float(speed["shot_worst"]), 0.1)})
		speed = new_speed()
	return out


## Words for one press, or "" for anything that is not a press (mouse moves, letting
## go, a stick resting, a held key repeating).
func describe(event: InputEvent) -> String:
	if event is InputEventKey:
		var k := event as InputEventKey
		if not k.pressed or k.echo:
			return ""
		return "key " + OS.get_keycode_string(k.physical_keycode if k.keycode == KEY_NONE else k.keycode)
	if event is InputEventMouseButton:
		var m := event as InputEventMouseButton
		if not m.pressed:
			return ""
		return "mouse button %d at (%d, %d)" % [m.button_index, roundi(m.position.x), roundi(m.position.y)]
	if event is InputEventScreenTouch:
		var s := event as InputEventScreenTouch
		if not s.pressed:
			return ""
		return "touch at (%d, %d)" % [roundi(s.position.x), roundi(s.position.y)]
	if event is InputEventJoypadButton:
		var b := event as InputEventJoypadButton
		if not b.pressed:
			return ""
		return "controller button %d (%s)" % [b.button_index, b.as_text()]
	if event is InputEventJoypadMotion:
		var a := event as InputEventJoypadMotion
		var key := "%d:%d" % [a.device, a.axis]
		var way := 0
		if a.axis_value >= STICK_PUSH:
			way = 1
		elif a.axis_value <= -STICK_PUSH:
			way = -1
		var was := int(_stick.get(key, 0))
		_stick[key] = way
		if way == 0 or way == was:
			return ""
		return "controller stick or trigger %d pushed %s (%s)" % [a.axis, "+" if way > 0 else "-", a.as_text()]
	return ""


## The game's own actions this press is, such as "choose" or "move_up".
static func actions_of(event: InputEvent) -> Array:
	var out: Array = []
	for a in InputMap.get_actions():
		var n := String(a)
		if n.begins_with("ui_text") or n.begins_with("ui_graph") or n.begins_with("ui_filedialog") or n.begins_with("ui_colorpicker") or n.begins_with("ui_swap") or n.begins_with("ui_unicode") or n.begins_with("ui_close_dialog"):
			continue
		if InputMap.event_is_action(event, a):
			out.append(n)
	return out


## Where the player is: the page, any boxes over it, the mode (fight, bridge,
## puzzle), and in the dungeon the room and the cube's place.
func place(with_spot := true) -> String:
	var m := Main.instance
	if m == null:
		return _name(get_tree().current_scene)
	var bits: Array = []
	if m.screen != null and is_instance_valid(m.screen):
		bits.append(_name(m.screen))
	if m.mode_node != null and is_instance_valid(m.mode_node):
		bits.append(_name(m.mode_node))
	if m.world != null and is_instance_valid(m.world) and m.world.visible:
		var p := m.world.pos2()
		var info := m.world.map.region_info(p)
		var at := "dungeon " + String(info.get("kind", "?"))
		for k in ["karma", "room", "name", "id"]:
			if info.has(k):
				at += " " + str(info[k])
		if with_spot:
			at += " (%.1f, %.1f)" % [p.x, p.y]
		bits.append(at)
	if m.overlay != null and is_instance_valid(m.overlay):
		bits.append("box " + _name(m.overlay))
	for layer in [m.ui, m.top]:
		if layer == null:
			continue
		for c in (layer as Node).get_children():
			if c == m.screen or c == m.overlay or c == m.fade_rect or c == m.hud:
				continue
			if c is CanvasItem and (c as CanvasItem).visible:
				bits.append("over " + _name(c))
	return " | ".join(bits) if not bits.is_empty() else "starting"


## The highlighted button or box and its words.
func highlight() -> String:
	var f := get_viewport().gui_get_focus_owner()
	if f == null:
		return "nothing"
	var words := ""
	if f is ScreenBase.Tile:
		words = (f as ScreenBase.Tile).caption
	elif f is Button:
		words = (f as Button).text
	elif f is LineEdit:
		words = (f as LineEdit).text
	return ("%s \"%s\"" % [_name(f), words]) if words != "" else _name(f)


static func _name(n: Node) -> String:
	if n == null:
		return "nothing"
	var s := n.get_script() as Script
	if s != null and s.get_global_name() != "":
		return String(s.get_global_name())
	var own := String(n.name)
	return n.get_class() if own.begins_with("@") else n.get_class() + " " + own


## Writes one line to this play's log and returns its number; with `shoot`, a small
## screenshot goes with it (at most one each SHOT_GAP seconds).
func write(line: Dictionary, shoot := false) -> int:
	var t0 := Time.get_ticks_usec()
	count += 1
	line["n"] = count
	line["seconds"] = snappedf((Time.get_ticks_msec() - started_ms) / 1000.0, 0.01)
	line["clock"] = Time.get_time_string_from_system()
	if shoot and _shot_due():
		line["shot"] = "%04d.jpg" % count
		_capture(String(line["shot"]))
	var f := FileAccess.open(dir + "/log.jsonl", FileAccess.READ_WRITE if FileAccess.file_exists(dir + "/log.jsonl") else FileAccess.WRITE)
	if f != null:
		f.seek_end()
		f.store_line(JSON.stringify(line))
		f.close()
	if not speed.is_empty():
		speed["log_ms"] = float(speed["log_ms"]) + (Time.get_ticks_usec() - t0) / 1000.0
	return count


func _pad_line(dev: int, connected: bool) -> void:
	var line := {"what": "controller " + ("plugged in" if connected else "unplugged"), "device": dev}
	if connected:
		line["pad"] = Input.get_joy_name(dev)
		line["guid"] = Input.get_joy_guid(dev)
		line["info"] = str(Input.get_joy_info(dev))
		line["pad_kind"] = Controls.pad_kind_of.get(dev, "")
		if OS.has_feature("web"):
			line["browser_pads"] = str(JavaScriptBridge.eval(
					"JSON.stringify(Array.from(navigator.getGamepads ? navigator.getGamepads() : []).filter(Boolean).map(g => ({id: g.id, mapping: g.mapping, buttons: g.buttons.length, axes: g.axes.length})))", true))
	write(line)


func _browser() -> String:
	if not OS.has_feature("web"):
		return ""
	return str(JavaScriptBridge.eval("navigator.userAgent", true))


func _shot_due() -> bool:
	if DisplayServer.get_name() == "headless" or shots >= MOST_SHOTS:
		return false
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_shot < SHOT_GAP:
		return false
	last_shot = now
	shots += 1
	return true


## Keeps the picture on screen once this frame is drawn.
func _capture(file: String) -> void:
	await RenderingServer.frame_post_draw
	var t0 := Time.get_ticks_usec()
	_shot_at_us = t0
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		return
	var h := roundi(img.get_height() * float(SHOT_WIDTH) / img.get_width())
	img.resize(SHOT_WIDTH, h, Image.INTERPOLATE_BILINEAR)
	var f := FileAccess.open(dir + "/" + file, FileAccess.WRITE)
	if f != null:
		f.store_buffer(img.save_jpg_to_buffer(0.7))
		f.close()
	# How long the screenshot held the game up: reading the picture back from the
	# graphics card stops it on some computers, which would show as lag in the test.
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	if not speed.is_empty():
		speed["log_ms"] = float(speed["log_ms"]) + ms
		speed["shot_worst"] = maxf(float(speed["shot_worst"]), ms)


func _drop_old_plays() -> void:
	var plays := Array(DirAccess.get_directories_at(ROOT))
	plays.sort()
	while plays.size() > KEEP_PLAYS:
		var old := "%s/%s" % [ROOT, plays.pop_front()]
		for f in DirAccess.get_files_at(old):
			DirAccess.remove_absolute(old + "/" + f)
		DirAccess.remove_absolute(old)


## On the exe, closing the window keeps the book too, without opening it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not OS.has_feature("web"):
		save_book(false)


## Makes the book: every kept play, newest first, each line with its screenshot. On
## the web it is downloaded; on the exe it is kept in user://play_log/ and opened.
func save_book(show := true) -> void:
	var html := book_html()
	var file := "karma_dungeon_log_%s.html" % dir.get_file()
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(html.to_utf8_buffer(), file, "text/html")
	else:
		var path := dir + "/" + file
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f != null:
			f.store_string(html)
			f.close()
		if show:
			OS.shell_open(ProjectSettings.globalize_path(path))
	_note.text = Game.tables().say("log_saved_claude")
	_note_clock = 4.0


func book_html() -> String:
	var parts: PackedStringArray = ["<!doctype html><meta charset=utf-8><title>Karma Dungeon log book</title><style>body{font:14px sans-serif;margin:16px}table{border-collapse:collapse}td,th{border:1px solid #ccc;padding:4px;vertical-align:top}img{width:320px}tr.page td{background:#eef}tr.same td.after{color:#b00}tr.speed td{background:#f4f4f4;color:#555}tr.slow td{background:#fee}</style><h1>Karma Dungeon log book</h1>"]
	var plays := Array(DirAccess.get_directories_at(ROOT))
	plays.sort()
	plays.reverse()
	for play in plays:
		parts.append(_play_html("%s/%s" % [ROOT, play], String(play)))
	return "".join(parts)


## One line over a play's table: its lowest and average pictures a second and how
## many single pictures took over LONG_MS, all from the speed lines.
static func speed_summary(lines: Array) -> String:
	var rates: Array[float] = []
	var long := 0
	for d: Dictionary in lines:
		if String(d.get("what", "")) == "speed":
			rates.append(float(d.get("pictures_per_second", 0.0)))
			long += int(d.get("over_100_ms", 0))
	if rates.is_empty():
		return "<p>Speed: not recorded in this play.</p>"
	var total := 0.0
	for r in rates:
		total += r
	return "<p>Speed: lowest <b>%.0f</b>, average <b>%.0f</b> pictures a second (each over 5 seconds); single pictures over %d ms: <b>%d</b>.</p>" % [
			rates.min(), total / rates.size(), int(LONG_MS), long]


func _play_html(at: String, title: String) -> String:
	var lines: Array = []
	var f := FileAccess.open(at + "/log.jsonl", FileAccess.READ)
	if f == null:
		return ""
	while not f.eof_reached():
		var s := f.get_line()
		if s.strip_edges() == "":
			continue
		var d = JSON.parse_string(s)
		if d is Dictionary:
			lines.append(d)
	f.close()
	var after: Dictionary = {}
	for d: Dictionary in lines:
		if String(d.get("what", "")) == "after":
			after[int(d["of"])] = d
	var out: PackedStringArray = ["<h2>Play %s</h2>%s<table><tr><th>#</th><th>time</th><th>what</th><th>where</th><th>a moment later</th><th>picture</th></tr>" % [title.xml_escape(), speed_summary(lines)]]
	for d: Dictionary in lines:
		var what := String(d.get("what", ""))
		if what == "after":
			continue
		var n := int(d.get("n", 0))
		var said := ""
		var cls := ""
		if what == "press":
			said = "%s<br>game takes it as: %s" % [String(d["press"]).xml_escape(), ", ".join(PackedStringArray(d.get("takes_as", []))).xml_escape() if not (d.get("takes_as", []) as Array).is_empty() else "<b>nothing</b>"]
			if d.has("pad"):
				said += "<br>controller: %s (%s)" % [String(d["pad"]).xml_escape(), String(d.get("pad_kind", "")) if String(d.get("pad_kind", "")) != "" else "usual buttons"]
		elif what == "page":
			cls = "page"
			said = "page changed"
		elif what == "speed":
			cls = "speed"
			said = "speed: <b>%s pictures a second</b>, longest picture %s ms, over 33 ms: %d, over 50 ms: %d, over 100 ms: %d, look level %d<br><small>log book's own time: %s ms (longest screenshot %s ms)</small>" % [
					str(d.get("pictures_per_second", "?")), str(d.get("longest_ms", "?")), int(d.get("over_33_ms", 0)),
					int(d.get("over_50_ms", 0)), int(d.get("over_100_ms", 0)), int(d.get("look", 0)), str(d.get("log_book_ms", "?")), str(d.get("longest_screenshot_ms", "?"))]
		elif what == "long picture":
			cls = "slow"
			said = "<b>long picture: %s ms</b>%s" % [str(d.get("ms", "?")), " (the log book took a screenshot just before)" if bool(d.get("log_book_screenshot_just_before", false)) else ""]
		else:
			var rest := d.duplicate()
			for k in ["n", "seconds", "clock", "what"]:
				rest.erase(k)
			said = "%s<br><small>%s</small>" % [what.xml_escape(), JSON.stringify(rest).xml_escape()]
		var where := String(d.get("place", d.get("to", ""))).xml_escape()
		if d.has("highlight"):
			where += "<br>highlight: " + String(d["highlight"]).xml_escape()
		var later := ""
		if after.has(n):
			var a: Dictionary = after[n]
			if bool(a.get("changed", false)):
				later = String(a["place"]).xml_escape() + "<br>highlight: " + String(a["highlight"]).xml_escape()
			else:
				later = "nothing changed"
				cls = "same"
		var pic := ""
		if d.has("shot") and FileAccess.file_exists(at + "/" + String(d["shot"])):
			pic = "<img src=\"data:image/jpeg;base64,%s\">" % Marshalls.raw_to_base64(FileAccess.get_file_as_bytes(at + "/" + String(d["shot"])))
		out.append("<tr class=\"%s\"><td>%d</td><td>%s<br>%.2f s</td><td>%s</td><td>%s</td><td class=after>%s</td><td>%s</td></tr>" % [cls, n, String(d.get("clock", "")), float(d.get("seconds", 0.0)), said, where, later, pic])
	out.append("</table>")
	return "".join(out)
