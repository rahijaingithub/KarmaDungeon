extends Control
## The link's front page while the game is being built (Phase 3). Each build step
## adds what can be opened and checked (TECHNICAL_DESIGN.md section 9).

const PAGES := [
	["Play the game (being built)", "res://screens/main.tscn"],
	["Build step 0: set-up check", "res://screens/step0.tscn"],
	["Build step 1: fight tester", "res://screens/fight_tester.tscn"],
	["Build step 3: look check and speed walk", "res://screens/look_check.tscn"],
	["Build step 4: numbers from the samples", "res://screens/numbers_page.tscn"],
	["Build step 7: watch every move", "res://screens/moves_page.tscn"],
]


func _ready() -> void:
	if OS.is_debug_build():
		print("KD_START_OK hub")   # GitHub's start check looks for this (web_start_check.py)
	theme = UI.theme()
	add_child(UI.backdrop(UI.NIGHT))
	var col := UI.vbox(16)
	col.custom_minimum_size = Vector2(560, 0)
	col.add_child(UI.label(Game.say("game_name"), 44, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UI.label("Being built. Each build step adds a page here to open and check.", 20, UI.CREAM, HORIZONTAL_ALIGNMENT_CENTER, 560))
	for p in PAGES:
		var path := String(p[1])
		col.add_child(UI.button(String(p[0]), func() -> void:
			Main.from_hub = true
			get_tree().change_scene_to_file(path)))
	col.add_child(UI.button("Every test and its result", open_tests))
	if not Game.errors.is_empty():
		col.add_child(UI.label("Data file problems:\n" + "\n".join(Game.errors), 18, Color("#ffb3b3")))
	add_child(UI.centre(col))
	(col.get_child(2) as Button).grab_focus()


func open_tests() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.open('tests.html', '_blank')")
	else:
		OS.shell_open(ProjectSettings.globalize_path("res://").path_join("../build/web/tests.html"))
