class_name Sound
extends RefCounted
## Plays a sound by its game name (TECHNICAL_DESIGN.md 5.4). If the file is not in
## the build nothing plays and nothing breaks (REQ-SND-01). The players live in the
## AudioHub node that Main adds.

static var hub: Node


static func play(moment: String, gain: float = 1.0) -> void:
	if hub != null and is_instance_valid(hub):
		hub.call("play_sfx", moment, 1.0, gain)


## Stops a sound still playing (the "hold to remove" tone when the button is let go).
static func stop(moment: String) -> void:
	if hub != null and is_instance_valid(hub):
		hub.call("stop_sfx", moment)


## A karma's own numbered sound, karma_voice_N or karma_tune_N, N in the order of
## SOUND_DRAFT.md section 4 (the order of karmas.json).
static func karma(kind: String, karma_name: String, suffix: String = "") -> void:
	var i := 0
	for k in Game.tables().karmas:
		i += 1
		if k["name"] == karma_name:
			if hub != null and is_instance_valid(hub):
				hub.call("play_sfx", "%s_%d%s" % [kind, i, suffix])
			return


static func music(track: String) -> void:
	if hub != null and is_instance_valid(hub):
		hub.call("play_music", track)
