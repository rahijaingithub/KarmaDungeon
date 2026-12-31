class_name AudioHub
extends Node
## Plays music and sounds by name (TECHNICAL_DESIGN.md 5.4). A name with no file in
## the build plays nothing and breaks nothing (REQ-SND-01). Sounds are never wired
## into scenes directly. Volumes follow Settings (REQ-START-02).

var music_player := AudioStreamPlayer.new()     # the track asked for
var leaving_player := AudioStreamPlayer.new()   # the track before it, melting away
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
var coming := 1.0                               # 0 to 1: how far the new track has come in
var leaving := 0.0                              # 1 to 0: how much of the old one is left
var duck_now := 1.0
var layer_on := false
var layer_now := 0.0
var unpacked: Array[AudioStream] = []           # tracks made ready before they play
var places: Dictionary = {}                     # track -> where it was left (s)
var started: Dictionary = {}                    # sound name -> when it last started (ms)
## The builder's tool turns this on to print every sound and music change.
static var trace := false

## A sound asked for again within this many milliseconds plays once.
const SAME_SOUND_MS := 40
## One track melts into the next over this many seconds: a hard cut at every doorway
## sounded like a fault (sound check, 2026-12-26).
const MELT := 0.9
const DUCK_SECONDS := 0.6
const LAYER_SECONDS := 2.0
## The walking tracks go on from where they were left: the hall's tune began again each
## time the cube came back into the hall.
const GO_ON := ["hall", "arm_north", "arm_east", "arm_south", "arm_west"]
## The owner's two songs, sung in the owner's own voice (2026-12-30), and the soft music
## of the same page. It plays if the song is not in the build, and after a song that ends:
## the winning song plays once, the title song goes round (owner: "title page could be in loop").
const SONGS := {"song_title": "title", "song_win": "result"}
## The dungeon's own tracks, which carry the Kevalgyan layer (Sound §2).
const LAYER_TRACKS := ["hall", "arm_north", "arm_east", "arm_south", "arm_west", "quiz", "puzzle", "combat"]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(music_player)
	add_child(leaving_player)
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
	var m := 0.0 if muted else music_vol * duck_now
	music_player.volume_db = linear_to_db(maxf(0.0001, m * sin(coming * PI * 0.5)))
	leaving_player.volume_db = linear_to_db(maxf(0.0001, m * sin(leaving * PI * 0.5)))
	layer_player.volume_db = linear_to_db(maxf(0.0001, m * sin(layer_now * PI * 0.5)))
	for p in sfx_players:
		var gain := float(p.get_meta("gain", 1.0))
		p.volume_db = linear_to_db(maxf(0.0001, 0.0 if muted else sound_vol * gain))


## Lower the music on a rope bridge (REQ-SND-06). Volume only: bus effects do not
## work on the web (TECHNICAL_DESIGN.md 5.1).
func duck(on: bool) -> void:
	ducked = on


## Moves every fade on, and follows a song that has ended with its soft music. Nothing
## else is touched while the music stands still.
func _process(delta: float) -> void:
	if unlocked and SONGS.has(music_name) and not music_player.playing:
		play_music(String(SONGS[music_name]))
	var low := 0.35 if ducked else 1.0
	var layer := 1.0 if layer_on else 0.0
	if coming == 1.0 and leaving == 0.0 and duck_now == low and layer_now == layer:
		return
	coming = move_toward(coming, 1.0, delta / MELT)
	leaving = move_toward(leaving, 0.0, delta / MELT)
	duck_now = move_toward(duck_now, low, 0.65 * delta / DUCK_SECONDS)
	layer_now = move_toward(layer_now, layer, delta / LAYER_SECONDS)
	if leaving == 0.0:
		leaving_player.stop()
	if layer_now == 0.0 and not layer_on:
		layer_player.stop()
	_volumes()


func _input(event: InputEvent) -> void:
	if not unlocked and Controls.is_any_press(event):
		unlocked = true
		set_process_input(false)
		if music_name != "":
			var n := music_name
			music_name = ""
			play_music(n)


## The web unpacks a whole track the first time it plays, about a tenth of a second in
## which the picture stands still (measured in Chrome, 2026-12-26). The five walking
## tracks begin while the cube walks, so they are unpacked while the dungeon is loading
## behind a dark screen. Other tracks begin behind a fade already.
func unpack_walking_tracks() -> int:
	return _unpack(GO_ON)


## The title song is over a minute long: unpacked at the first press, the title page
## would stand still. It is unpacked before the page is shown instead.
func unpack_title_song() -> int:
	return _unpack(["song_title"])


## The unpacked tracks are kept in hand: a track nobody holds is thrown away, and would be
## unpacked all over again when it plays (browser test, 2026-12-30). The walking tracks
## take the title song's place, so the browser never holds more than one set.
func _unpack(tracks: Array) -> int:
	var n := 0
	unpacked.clear()
	for track: String in tracks:
		var s := _load(file_for(track, "music"))
		if s == null:
			continue
		n += 1
		unpacked.append(s)
		if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(s):
			AudioServer.register_stream_as_sample(s)
	return n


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
	# Back from a reading page the title song goes on; back from the dungeon it begins again.
	if track == "song_title" and music_name != "title":
		places.erase(track)
	if music_player.playing and (music_name in GO_ON or music_name == "song_title"):
		places[music_name] = music_player.get_playback_position()
	music_name = track
	music_missing = false
	if trace:
		print("sound music ", track)
	if not unlocked:
		return
	var s := _load(file_for(track, "music"))
	# The track so far goes over to the other player and melts away there.
	var quiet := not music_player.playing
	if not quiet:
		var p := leaving_player
		p.stop()
		leaving_player = music_player
		music_player = p
		leaving = coming
	if s == null and SONGS.has(track):
		play_music(String(SONGS[track]))      # no song in the build: its soft music at once
		return
	if s == null:
		music_missing = true      # asked again every frame by the walking view: look once
		_layer_follow()
		return
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = track != "ending" and track != "song_win"
	music_player.stream = s
	coming = 0.6 if quiet else 0.0
	if SONGS.has(track):
		coming = 1.0              # a song is there from its first word
	var length := s.get_length()
	music_player.play(fmod(float(places.get(track, 0.0)), length) if length > 0.0 else 0.0)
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


## The layer has no beat of its own, so it plays on through a change of track.
func _layer_follow() -> void:
	layer_on = layer_wanted and music_player.playing and music_name in LAYER_TRACKS
	if not layer_on or layer_player.playing:
		return
	var s := _load(file_for("kevalgyan", "music"))
	if s == null:
		return
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	layer_player.stream = s
	layer_player.play()
	_volumes()
