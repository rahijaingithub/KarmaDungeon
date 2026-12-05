class_name BridgeModel
extends RefCounted
## The rope bridge swing (REQ-BRIDGE-03, -07, -08; KEV-04), as the approved bridge
## sample worked it out (prototypes/bridge_sample/index.html lines 130-200):
##   every moment the lean A grows by g x speed x speed and shrinks by d x A;
##   standard mode only, a gust of wind adds a push after a short warning;
##   past the limit the bridge flips.
## Stepped by time (REQ-PERF-02); it never reads a clock.

var g := 0.014
var d := 1.0
var limit := 0.8
var gust := 0.0
var gust_every := 3.6
var gust_push_time := 0.35
var gust_warning := 0.5
var walk := 2.2
var run := 4.6
var factor := 1.0          # 1.2 after Kevalgyan
var length := 8.0
var a := 0.0               # how far the bridge leans
var phi := 0.0             # the swing's phase
var s := 0.0               # where the cube is, 0 to 1 along the bridge
var gust_clock := 1.6
var gust_left := 0.0
var warn := 0.0
var flipped := false
var swing_rate := 3.4


static func make(tuning: Dictionary, mode: String, bridge_length: float, keval: bool) -> BridgeModel:
	var m := BridgeModel.new()
	var p: Dictionary = tuning["bridge_standard" if mode == "standard" else "bridge_kid"]
	m.g = float(p["g"])
	m.d = float(p["d"])
	m.limit = float(p["limit"])
	m.gust = float(p["gust"])
	m.gust_every = float(tuning["gust_every"]["value"])
	m.gust_clock = float(tuning["gust_first"]["value"])
	m.gust_push_time = float(tuning["gust_push_seconds"]["value"])
	m.gust_warning = float(tuning["gust_warning"]["value"])
	m.walk = float(tuning["bridge_walk"]["value"])
	m.run = float(tuning["bridge_run"]["value"])
	m.swing_rate = float(tuning["bridge_swing_rate"]["value"])
	m.factor = 1.2 if keval else 1.0
	m.length = bridge_length
	return m


## One step. push: -1 to 1 along the bridge (toward the far end is +1); running:
## the run button is held. Returns the speed used.
func step(dt: float, push: float, running: bool) -> float:
	if flipped:
		return 0.0
	var v := absf(push) * (run if running else walk) * factor
	s = clampf(s + signf(push) * v * dt / length, 0.0, 1.0)
	phi += swing_rate * dt
	a += (g * v * v - d * a) * dt
	if gust > 0.0:
		gust_clock -= dt
		if gust_clock < gust_warning and gust_clock > 0.0:
			warn = gust_clock
		else:
			warn = 0.0
		if gust_clock <= 0.0:
			gust_left = gust_push_time
			gust_clock = gust_every
		if gust_left > 0.0:
			a += gust * dt / gust_push_time
			gust_left -= dt
	a = maxf(0.0, a)
	if a > limit:
		flipped = true
	return v


func lean() -> float:
	return a * sin(phi)


func at_far_end() -> bool:
	return s >= 1.0


func at_start() -> bool:
	return s <= 0.0


## How close to flipping, 0 to 1, for the lean bar.
func danger() -> float:
	return clampf(a / limit, 0.0, 1.0)
