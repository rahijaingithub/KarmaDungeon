class_name StartWatch
extends Node
## Test builds only: prints how long the start takes and every long frame in the first
## minute, so the load time on the web can be measured (W-01, owner 2026-12-05:
## "Yes, speed it up"). The published build never adds this node.

static var begun_ms := 0


static func mark(what: String) -> void:
	if OS.is_debug_build():
		print("KD_T %d %s" % [Time.get_ticks_msec(), what])


func _process(delta: float) -> void:
	var now := Time.get_ticks_msec()
	if now > 60000:
		queue_free()
		return
	if delta > 0.1:
		print("KD_HITCH %d %d" % [now, int(delta * 1000.0)])


## Test builds only, for measuring: "?exp=noshadow,nolights,noglow" turns parts off.
static func try_out(root: Node) -> void:
	if not OS.is_debug_build() or not OS.has_feature("web"):
		return
	var opts := str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('exp') || ''", true))
	if opts == "":
		return
	print("KD_EXP " + opts)
	for n in root.find_children("*", "Light3D", true, false):
		if n is OmniLight3D and opts.contains("nolights"):
			(n as OmniLight3D).visible = false
		if n is DirectionalLight3D and opts.contains("noshadow"):
			(n as DirectionalLight3D).shadow_enabled = false
	for n in root.find_children("*", "WorldEnvironment", true, false):
		if opts.contains("noglow"):
			(n as WorldEnvironment).environment.glow_enabled = false
		if opts.contains("nofog"):
			(n as WorldEnvironment).environment.fog_enabled = false

