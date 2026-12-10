class_name SpeedWatch
extends Node
## The game watches its own speed (REQ-PERF-03; TECHNICAL_DESIGN.md 8.5). Under 45
## pictures a second for 3 seconds, it steps the look down one level. The game decides
## by itself; there is no line for it on Settings (DEC-089). Only looks change.
## Paused during fades and loading and while the window is not in front, and for a
## few seconds after each screen change, when new kinds of picture are prepared.
## A single long stop (over a quarter of a second) is the browser preparing a new
## kind of picture the first time, not a slow computer: it is not counted. Real
## clock time is used, because the engine caps the frame time it reports (W-01,
## 2026-12-05).
## Wide test, 9 Dec: one busy moment (a virus scan, other programs) lowered the look
## for good, on that computer, with no way back. Now, after a steady stretch at full
## speed at a lowered level, the game tries one level up again. If that level is slow
## again soon after, it stays down for the rest of the sitting (no flicker). The
## level is still kept for the computer, so a slow computer starts low, but each
## start tries again the same way.

var slow := 0.0
var steady := 0.0
var paused := false
var warmup := 4.0
var last_us := 0
var since_up := -1.0        # seconds since the last step up; -1 when none this sitting
var up_failed := false      # a step up was slow again soon after: no more this sitting
var n: Dictionary = {}


func _init() -> void:
	n = numbers()


## The watch's numbers, from data/tuning.json (with the old values if missing).
static func numbers() -> Dictionary:
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	var out := {"speed_cut": 45.0, "speed_hold": 3.0, "speed_warmup": 2.5,
			"speed_up_fps": 57.0, "speed_up_after": 30.0, "speed_up_trial": 20.0}
	for k: String in out.keys():
		if tuning.has(k):
			out[k] = float(tuning[k].get("value", out[k]))
	return out


func pause(on: bool) -> void:
	paused = on
	slow = 0.0
	steady = 0.0
	if not on:
		warmup = maxf(warmup, float(n["speed_warmup"]))


func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	var gap := float(now - last_us) / 1000000.0 if last_us > 0 else 0.0
	last_us = now
	if paused:
		return
	var change := tick(delta, Engine.get_frames_per_second(), gap, get_window().has_focus(), Look.level)
	if change > 0:
		step_down()
	elif change < 0:
		step_up()


## One frame of watching. Returns 1 to step the look down, -1 to step it up, 0 to keep
## it. Kept apart from the engine so it can be tested.
func tick(delta: float, fps: float, gap: float, focused: bool, level: int) -> int:
	if since_up >= 0.0:
		since_up += delta
	if gap > 0.25:
		slow = 0.0
		steady = 0.0
		warmup = maxf(warmup, 2.0)
		return 0
	if warmup > 0.0:
		warmup -= delta
		return 0
	if not focused:
		slow = 0.0
		steady = 0.0
		return 0
	if fps < float(n["speed_cut"]):
		slow += delta
		steady = 0.0
	else:
		slow = 0.0
		steady = steady + delta if fps >= float(n["speed_up_fps"]) else 0.0
	if slow >= float(n["speed_hold"]) and level < 2:
		slow = 0.0
		if since_up >= 0.0 and since_up < float(n["speed_up_trial"]):
			up_failed = true
		since_up = -1.0
		return 1
	if steady >= float(n["speed_up_after"]) and level > 0 and not up_failed:
		steady = 0.0
		since_up = 0.0
		return -1
	return 0


static func step_down() -> void:
	Look.level = mini(2, Look.level + 1)
	StartWatch.mark("look stepped down to %d" % Look.level)
	Main.change_setting("look_level", Look.level)
	apply_to(Engine.get_main_loop().root)


static func step_up() -> void:
	Look.level = maxi(0, Look.level - 1)
	StartWatch.mark("look stepped up to %d" % Look.level)
	Main.change_setting("look_level", Look.level)
	apply_to(Engine.get_main_loop().root)


## Applies the level to everything showing now.
static func apply_to(node: Node) -> void:
	Look.apply(node)
