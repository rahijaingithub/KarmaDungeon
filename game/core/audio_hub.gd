class_name AudioHub
extends Node
## Plays music and sounds by name (TECHNICAL_DESIGN.md 5.4). A name with no file in
## the build plays nothing and breaks nothing (REQ-SND-01). Sounds are never wired
## into scenes directly. Volumes follow Settings (REQ-START-02).

var music_player := AudioStreamPlayer.new()
var layer_player := AudioStreamPlayer.new()     # the Kevalgyan layer (REQ-SND-06)
var sfx_players: Array[AudioStreamPlayer] = []
var map: Dictionary = {}                        # game moment -> file name, from sounds.json
var music_name := ""
var music_vol := 0.8
var sound_vol := 0.8
var muted := false
var unlocked := false                           # the web needs a first press (REQ-SND-12)
var ducked := false
## The Kevalgyan layer is wanted: every track that starts while this is true gets
## it on top (SOUND_DRAFT.md: "Layer added to every track after Kevalgyan").
var layer_on := false


func _ready() -> void:
	add_child(music_player)
	add_child(layer_player)
	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	var d = DataLoader.read_json("res://data/sounds.json")
	if d is Dictionary:
		map = d.get("moments", {})
	unlocked = not OS.has_feature("web")
	Sound.hub = self


func apply(settings: Dictionary) -> void:
	music_vol = float(settings.get("music", 0.8))
	sound_vol = float(settings.get("sounds", 0.8))
	muted = bool(settings.get("mute", false))
	_volumes()


func _volumes() -> void:
	var m := 0.0 if muted else music_vol * (0.35 if ducked else 1.0)
	music_player.volume_db = linear_to_db(maxf(0.0001, m))
	layer_player.volume_db = music_player.volume_db
	for p in sfx_players:
		p.volume_db = linear_to_db(maxf(0.0001, 0.0 if muted else sound_vol))


## Lower the music on a rope bridge (REQ-SND-06). Volume only: bus effects do not
## work on the web (TECHNICAL_DESIGN.md 5.1).
func duck(on: bool) -> void:
	ducked = on
	_volumes()


func _input(event: InputEvent) -> void:
	if not unlocked and Controls.is_any_press(event):
		unlocked = true
		if music_name != "":
			var n := music_name
			music_name = ""
			play_music(n)


func _load(path: String) -> AudioStream:
	if path == "" or not ResourceLoader.exists(path):
		return null
	return load(path) as AudioStream


## Each game moment is named after its approved file (SOUND_DRAFT.md); sounds.json
## lists them with what on screen tells the same thing (REQ-SND-02).
func file_for(moment: String, folder: String) -> String:
	if folder == "music":
		return "res://assets/audio/music/music_%s.ogg" % moment
	return "res://assets/audio/sfx/%s.ogg" % moment


func play_sfx(moment: String, pitch: float = 1.0) -> void:
	if not unlocked or muted:
		return
	var s := _load(file_for(moment, "sfx"))
	if s == null:
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = s
			p.pitch_scale = pitch
			p.play()
			return


func play_music(track: String) -> void:
	if track == music_name and music_player.playing:
		return
	music_name = track
	if not unlocked:
		return
	var s := _load(file_for(track, "music"))
	music_player.stop()
	layer_player.stop()
	if s == null:
		return
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = track != "ending"
	music_player.stream = s
	music_player.play()
	_volumes()
	if layer_on:
		_start_layer()


## The layer stays on through every change of track until it is turned off (long
## play, 9 Dec: it had stopped at the first new track, a fight or an arm, and was
## gone for the rest of the run and after the game was opened again).
func set_layer(on: bool) -> void:
	if on == layer_on and (not on or layer_player.playing):
		return
	layer_on = on
	if not on:
		layer_player.stop()
		return
	_start_layer()


func _start_layer() -> void:
	if not unlocked:
		return
	var s := _load(file_for("kevalgyan", "music"))
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	if s != null and music_player.playing:
		layer_player.stream = s
		var at := music_player.get_playback_position()
		if s.get_length() > 0.0:
			at = fmod(at, s.get_length())
		layer_player.play(at)
