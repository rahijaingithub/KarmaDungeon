extends GutTest
## Saving and the big moments, after the scenario tests of 2026-12-09: a game closed
## between the last win and the ending, or during the Kevalgyan message or the
## ending; a damaged settings file; "New!" on a tie; the fight clock while away.

const GHATI := ["Jnanavaraniya", "Darshanavaraniya", "Mohaniya", "Antaraya"]
const OTHERS := ["Vedaniya", "Ayu", "Nama", "Gotra"]

var t: Tables
var rng := RandomNumberGenerator.new()


func before_all() -> void:
	t = DataLoader.load_tables()["tables"]


func _won(r: RunState, karmas: Array) -> void:
	for k in karmas:
		r.fight_ended(t, String(k), "won", ["Push"], rng)


## The critical one: all eight beaten, the game closed before the ending. The saved
## run must say Moksha is still to come, so Continue goes straight on to it.
func test_saved_run_with_all_eight_defeated_goes_to_moksha() -> void:
	var r := RunState.begin(t, "kid", ["Push", "Jelly"])
	_won(r, GHATI + OTHERS)
	assert_true(r.needs_moksha(t), "all eight defeated, not finished")
	var back := RunState.from_dict(t, JSON.parse_string(JSON.stringify(r.to_dict())))
	assert_true(back.needs_moksha(t), "still true after saving and loading")
	back.finish(t)
	assert_false(back.needs_moksha(t), "not after Moksha")
	var seven := RunState.begin(t, "kid", ["Push"])
	_won(seven, GHATI + OTHERS.slice(0, 3))
	assert_false(seven.needs_moksha(t), "seven defeated: no Moksha yet")


## Closed during the Kevalgyan glow or message: the message is shown again later.
func test_kevalgyan_message_not_seen_is_kept_in_the_save() -> void:
	var r := RunState.begin(t, "kid", ["Push"])
	_won(r, GHATI)
	assert_true(r.kevalgyan)
	assert_true(r.keval_unseen(), "message not closed yet")
	var d: Dictionary = JSON.parse_string(JSON.stringify(r.to_dict()))
	assert_true(RunState.from_dict(t, d).keval_unseen(), "kept unseen after a reload")
	r.keval_seen = true
	d = JSON.parse_string(JSON.stringify(r.to_dict()))
	assert_false(RunState.from_dict(t, d).keval_unseen(), "seen stays seen")
	# A save from before this field: its message was shown then.
	d.erase("keval_seen")
	assert_false(RunState.from_dict(t, d).keval_unseen(), "old saves are not asked again")


## Closed during the ending: the end page facts are kept on the profile until seen.
func test_unseen_end_page_survives_the_save_file() -> void:
	var end := {"mode": "standard", "score": 1900, "seconds": 75, "kevalgyan": true,
		"scored": {"karma:Ayu": 100, "moksha": 300}, "new_best_score": true, "new_best_time": false,
		"moksha": 300, "time_bonus": 525}
	var p := {"id": "p1", "name": "MIRA", "colour": "#ff8f6b", "made_order": 1, "latest": null,
		"best": {}, "run": null, "pending_end": SaveCodec.clean_end(end)}
	var r := SaveCodec.decode_profile(t, SaveCodec.encode_profile(p))
	assert_true(r["ok"])
	var got: Dictionary = r["profile"].get("pending_end", {})
	assert_eq(got.get("mode"), "standard")
	assert_eq(int(got.get("score", 0)), 1900)
	assert_eq(int(got.get("seconds", 0)), 75)
	assert_eq(int(got["scored"].get("moksha", 0)), 300)
	assert_true(got.get("new_best_score", false))
	p.erase("pending_end")
	var none := SaveCodec.decode_profile(t, SaveCodec.encode_profile(p))
	assert_false(none["profile"].has("pending_end"), "no page waiting when none was")
	assert_true(SaveCodec.clean_end("junk").is_empty())


## A damaged settings.json: each value is kept only when it is the right kind.
func test_damaged_settings_fall_back_to_defaults() -> void:
	assert_eq(SaveStore.clean_setting(false, "maybe"), false, "mute: text is not a yes/no")
	assert_eq(SaveStore.clean_setting(false, true), true)
	assert_eq(SaveStore.clean_setting(0.8, "loud"), 0.8, "music: text is not a number")
	assert_eq(SaveStore.clean_setting(0.8, 3), 1.0, "music: kept between 0 and 1")
	assert_eq(SaveStore.clean_setting(0.8, 0.55), 0.55)
	assert_eq(SaveStore.clean_setting(0, "x"), 0, "look level: text is not a number")
	assert_eq(SaveStore.clean_setting(0, 9), 2, "look level: 0 to 2")


## "New!" in the Hall of Fame only for a real new best; a tie keeps the old best.
func test_new_mark_only_on_a_real_new_best() -> void:
	var p := {}
	Results.finish_run(p, "kid", 1900, 100, 1)
	assert_true(p["latest"]["new_best"], "first run is a best")
	Results.finish_run(p, "kid", 1900, 90, 2)
	assert_false(p["latest"]["new_best"], "same score: a tie, not new")
	Results.finish_run(p, "kid", 2000, 90, 3)
	assert_true(p["latest"]["new_best"], "higher score is new")
	var r: Dictionary = SaveCodec.clean_result(p["latest"])
	assert_true(r["new_best"], "the mark survives the save file")


## The fight clock does not run while the game is not in front, and a long frame
## after a hidden tab adds no more than one small step.
func test_fight_clock_while_away() -> void:
	assert_eq(FightView.clock_step(0.016, true, 0.25), 0.0, "away: nothing counted")
	assert_almost_eq(FightView.clock_step(0.016, false, 0.25), 0.016, 0.0001)
	assert_eq(FightView.clock_step(30.0, false, 0.25), 0.25, "back from a hidden tab")
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	assert_true(tuning.has("fight_clock_max_step"))
	assert_ne(String(tuning["fight_clock_max_step"].get("from", "")), "")
