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
var music_missing := false                      # the track asked for has no file
var layer_wanted := false                       # Kevalgyan reached in this run
var started: Dictionary = {}                    # sound name -> when it last started (ms)
## The builder's tool turns this on to print every sound and music change.
static var trace := false

## A sound asked for again within this many milliseconds plays once.
const SAME_SOUND_MS := 40
## The dungeon's own tracks, which carry the Kevalgyan layer (Sound §2).
const LAYER_TRACKS := ["hall", "arm_north", "arm_east", "arm_south", "arm_west", "quiz", "puzzle", "combat"]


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
		var gain := float(p.get_meta("gain", 1.0))
		p.volume_db = linear_to_db(maxf(0.0001, 0.0 if muted else sound_vol * gain))


## Lower the music on a rope bridge (REQ-SND-06). Volume only: bus effects do not
## work on the web (TECHNICAL_DESIGN.md 5.1).
func duck(on: bool) -> void:
	ducked = on
	_volumes()


func _input(event: InputEvent) -> void:
	if not unlocked and Controls.is_any_press(event):
		unlocked = true
		set_process_input(false)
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


## Plays a sound. `gain` (0 to 1) makes it quieter than the Sounds slider, for a sound
## that grows (the bridge creak, louder as the bridge leans further: Sound §3).
## The same sound asked for twice at once plays once, never at double loudness. With
## all eight players busy, the one nearest its end is cut, so a new sound is never
## lost behind a pile of old ones (sound test, 9 Dec: see test_sound_rules.gd).
func play_sfx(moment: String, pitch: float = 1.0, gain: float = 1.0) -> void:
	if not unlocked or muted:
		return
	var s := _load(file_for(moment, "sfx"))
	if trace:
		print("sound sfx ", moment, "" if s != null else " (no file)")
	if s == null:
		return
	var now := Time.get_ticks_msec()
	if now - int(started.get(moment, -1000)) < SAME_SOUND_MS:
		return
	started[moment] = now
	var p := _free_player()
	p.stop()
	p.stream = s
	p.pitch_scale = pitch
	p.set_meta("gain", clampf(gain, 0.0, 1.0))
	p.set_meta("moment", moment)
	_volumes()
	p.play()


func _free_player() -> AudioStreamPlayer:
	var best: AudioStreamPlayer = sfx_players[0]
	var most := -1.0
	for p in sfx_players:
		if not p.playing:
			return p
		var length := p.stream.get_length() if p.stream != null else 0.0
		var done := p.get_playback_position() / length if length > 0.0 else 1.0
		if done > most:
			most = done
			best = p
	return best


## Stops a sound that is still playing: the long "hold to remove" tone stops when the
## button is let go (Sound §5: "a soft rising tone that stops if the button is let go").
func stop_sfx(moment: String) -> void:
	for p in sfx_players:
		if p.playing and String(p.get_meta("moment", "")) == moment:
			p.stop()


func play_music(track: String) -> void:
	if track == music_name and (music_player.playing or music_missing):
		return
	music_name = track
	music_missing = false
	if trace:
		print("sound music ", track)
	if not unlocked:
		return
	var s := _load(file_for(track, "music"))
	music_player.stop()
	layer_player.stop()
	if s == null:
		music_missing = true      # asked again every frame by the walking view: look once
		return
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = track != "ending"
	music_player.stream = s
	music_player.play()
	_volumes()
	_layer_follow()


## The Kevalgyan layer (REQ-SND-06): once on, it stays on top of every dungeon track
## for the rest of the run, the fight, quiz and puzzle music too, and comes back when
## the run is opened again (sound test, 9 Dec: the first change of music had ended it
## for good). The title, the ending and the result page are not in the dungeon and
## have none (Claude's reading, not confirmed).
func set_layer(on: bool) -> void:
	layer_wanted = on
	_layer_follow()


func _layer_follow() -> void:
	if not (layer_wanted and music_player.playing and music_name in LAYER_TRACKS):
		layer_player.stop()
		return
	if layer_player.playing:
		return
	var s := _load(file_for("kevalgyan", "music"))
	if s == null:
		return
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	layer_player.stream = s
	# Some tracks are longer than the layer: start inside it, not past its end.
	var length := s.get_length()
	var at := music_player.get_playback_position()
	layer_player.play(fmod(at, length) if length > 0.0 else 0.0)
	_volumes()
