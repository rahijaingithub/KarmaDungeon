class_name SpeedWatch
extends Node
## The game watches its own speed (REQ-PERF-03; TECHNICAL_DESIGN.md 8.5). Under 45
## pictures a second for 3 seconds, it steps the look down one level, and never back
## up in the same sitting. The level reached is kept for the computer. Paused during
## fades and loading and while the tab is hidden. Only looks change.
## A single long stop (over a quarter of a second) is the browser preparing a new
## kind of picture the first time, not a slow computer: it is not counted, and the
## watch waits 2 seconds more. Real clock time is used, because the engine caps the
## frame time it reports. Without this, a fresh browser stepped the look down
## during its first start (W-01, 2026-12-05).

const CUT := 45.0
const HOLD := 3.0
var slow := 0.0
var paused := false
var warmup := 4.0
var last_us := 0


func pause(on: bool) -> void:
	paused = on
	slow = 0.0


func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	var gap := float(now - last_us) / 1000000.0 if last_us > 0 else 0.0
	last_us = now
	if paused or Look.level >= 2:
		return
	if gap > 0.25:
		slow = 0.0
		warmup = maxf(warmup, 2.0)
		return
	if warmup > 0.0:
		warmup -= delta
		return
	if not get_window().has_focus():
		slow = 0.0
		return
	if Engine.get_frames_per_second() < CUT:
		slow += delta
	else:
		slow = 0.0
	if slow >= HOLD:
		slow = 0.0
		step_down()


static func step_down() -> void:
	Look.level = mini(2, Look.level + 1)
	StartWatch.mark("look stepped down to %d" % Look.level)
	Main.change_setting("look_level", Look.level)
	apply_to(Engine.get_main_loop().root)


## Applies the level to everything showing now.
static func apply_to(node: Node) -> void:
	Look.apply(node)
