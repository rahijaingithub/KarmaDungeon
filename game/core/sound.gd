class_name Sound
extends RefCounted
## Plays a sound by its game name (TECHNICAL_DESIGN.md 5.4). If the file is not in
## the build nothing plays and nothing breaks (REQ-SND-01). The players live in the
## AudioHub node that Main adds.

static var hub: Node


static func play(moment: String) -> void:
	if hub != null and is_instance_valid(hub):
		hub.call("play_sfx", moment)


static func music(track: String) -> void:
	if hub != null and is_instance_valid(hub):
		hub.call("play_music", track)
