extends GutTest
## Kevalgyan and the ending, after the full play of 2026-12-09 (items i_keval,
## i_soul, i_rise, i_endwords).

var t: Tables


func before_all() -> void:
	t = DataLoader.load_tables()["tables"]


## The ending shows the approved video's words as captions (DEC-090).
func test_ending_caption_words_are_the_videos() -> void:
	var want := {
		"ending_lamps_video": "All eight lamps are lit.",
		"ending_circle_video": "There is no final boss. The eight Gunas circle the cube.",
		"ending_merge_video": "The Gunas merge into the cube. They were always its own.",
		"ending_shine_video": "The cube shines bright.",
		"ending_release_video": "The outer shell breaks apart and the soul is released.",
		"ending_rise_video": "The soul rises out of the hall, to Siddhashila.",
		"ending_rest_video": "Moksha. All eight karmas are gone, and the soul rests at Siddhashila.",
	}
	for k: String in want:
		assert_eq(t.say(k), want[k], k)


## The ending's and Kevalgyan's timing numbers are in the data file, each with
## where it came from.
func test_ending_numbers_live_in_tuning() -> void:
	var tuning: Dictionary = DataLoader.read_json("res://data/tuning.json")
	for k in ["keval_glow_wait", "ending_rise_seconds", "ending_across_seconds", "ending_rest_seconds",
			"ending_follow_back", "ending_follow_up", "ending_pull_back_seconds", "ending_roof_open_seconds"]:
		assert_true(tuning.has(k), k + " is in tuning.json")
		assert_gt(float(tuning[k]["value"]), 0.0, k)
		assert_ne(String(tuning[k].get("from", "")), "", k + " says where it came from")


## The Kevalgyan card sits in the top half, so the glowing cube below stays in sight.
func test_keval_card_moves_to_top_half() -> void:
	var root := Control.new()
	root.size = Vector2(1280, 720)
	add_child_autofree(root)
	var shade := Dialogs.message(root, ["Absolute Knowledge", "+200 points."], "Carry on", func() -> void: pass, "Kevalgyan")
	Main.card_to_top_half(shade)
	var moved := false
	for c in shade.get_children():
		if c is CenterContainer:
			moved = true
			assert_eq((c as CenterContainer).anchor_top, 0.0)
			assert_lt((c as CenterContainer).anchor_bottom, 0.61, "the card's area ends above the cube")
	assert_true(moved, "the card's holder was found and moved")
