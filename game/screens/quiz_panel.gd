class_name QuizPanel
extends ScreenBase
## The quiz: a panel over the room, one question, four choices (REQ-QUIZ-01, -08 to
## -10; REQ-DUN-16). It closes after every answer (REQ-QUIZ-04).
## The look is the approved video's quiz panel (DEC-090; sample quizPanel()): a
## cream card with a brown edge, the question on top, the four choices as big
## coloured tiles two by two, and the keys underneath. Colours measured from the
## video's frames (its picture is colour graded).

const PAPER := Color("#fcfce0")
const EDGE := Color("#904200")
const INK := Color("#2f1b00")
const CHOICE_INK := Color("#0b0f22")
const CHOICE_INK_BLUE := Color("#0a1458")
const HINT := Color("#6c3e00")
const CHOICE := [Color("#fc78ae"), Color("#fcfc18"), Color("#1efcea"), Color("#a8defc")]
## The panel, in the sample's 960 x 540 picture.
const BOX := Rect2(80, 40, 800, 428)

var room := 0
var mode := "kid"


static func open(room_no: int, run_mode: String) -> QuizPanel:
	var q := QuizPanel.new()
	q.room = room_no
	q.mode = run_mode
	return q


func _ready() -> void:
	add_child(UI.backdrop(Color(0.04, 0.05, 0.1, 0.62)))
	make_stage()
	_behind()
	var card := Control.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.draw.connect(func() -> void: _draw_card(card))
	place(card, 0, 0, 960, 540)
	var first: Button = null
	var i := 0
	for c in Rewards.quiz_choices(t, room, mode):
		var choice: Dictionary = c
		var b := vbutton(String(c["text"]), func() -> void: finish({"go": "answer", "choice": choice}))
		b.data = CHOICE[i % 4]
		b.painter = func(x: ScreenBase.Tile) -> void: _paint_choice(x)
		place(b, BOX.position.x + 24 + (i % 2) * 382, BOX.position.y + 134 + int(i / 2.0) * 100, 370, 88)
		if first == null:
			first = b
		i += 1
	# Esc leaves; the small Back button under the card is there for the mouse.
	var close := vbutton(say("back"), func() -> void: finish({"go": "close"}), 15.0, 10.0, false)
	close.painter = func(x: ScreenBase.Tile) -> void: MoveCard.paint_button(x)
	place(close, 480 - 46, BOX.end.y + 14, 92, 34)
	if first != null:
		first.grab_focus()
	Sound.play("quiz_open")


## The room's name and the counts stay faintly in view behind the shade, as in the
## video (the walking HUD is hidden while the quiz is open).
func _behind() -> void:
	var tag := UI.label(String(t.room(room)["name"]), int(19 * K), Hud.TEXT)
	tag.add_theme_stylebox_override("normal", Hud.strip_box())
	tag.position = Vector2(12, 10) * K
	tag.modulate = Color(1, 1, 1, 0.45)
	stage.add_child(tag)
	stage.move_child(tag, 0)
	if Session.run != null:
		var lines: Array[Label] = []
		var box := Hud.counts_box(lines)
		box.modulate = Color(1, 1, 1, 0.45)
		stage.add_child(box)
		stage.move_child(box, 1)
		var words := Hud.counts_text(Session.run)
		for i in range(mini(lines.size(), words.size())):
			lines[i].text = words[i]


func _draw_card(c: Control) -> void:
	var r := Rect2(BOX.position * K, BOX.size * K)
	ScreenBase.rr(c, r, 18 * K, PAPER, EDGE, 6 * K)
	var lines := QuizPanel.wrap(Rewards.quiz_question(t, room, mode), 23 * K, 700, (BOX.size.x - 80) * K)
	for n in range(lines.size()):
		var y := BOX.position.y + 70 + (n - (lines.size() - 1) * 0.5) * 30
		ScreenBase.txt(c, lines[n], Vector2(480, y) * K, 23 * K, INK, HORIZONTAL_ALIGNMENT_CENTER, 700)
	ScreenBase.txt(c, say("quiz_keys_video"), Vector2(480, BOX.end.y - 48) * K, 18 * K, HINT, HORIZONTAL_ALIGNMENT_CENTER, 700)
	# How many right answers still win a move (owner, 2026-12-22).
	var held: Array = Session.run.held if Session.run != null else []
	ScreenBase.txt(c, say("quiz_left_claude", {"n": Rewards.quiz_left(t, room, held)}), Vector2(BOX.end.x - 24, BOX.position.y + 24) * K, 17 * K, HINT, HORIZONTAL_ALIGNMENT_RIGHT, 700)


## A choice tile: its own bright colour; the highlighted one gets a thick dark edge
## and grows a little when pressed (sample quizPanel()).
func _paint_choice(b: ScreenBase.Tile) -> void:
	var lit := b.lit()
	var grow := (b.press * 3.0 * K) if lit else 0.0
	var r := Rect2(Vector2.ZERO, b.size).grow(grow)
	ScreenBase.rr(b, r, 12 * K, b.data as Color)
	if lit:
		ScreenBase.rr(b, r, 12 * K, Color(0, 0, 0, 0), Color("#10131f"), 6 * K)
	var lines := QuizPanel.wrap(b.caption, 17 * K, 700, b.size.x - 70 * K)
	for n in range(lines.size()):
		var y := b.size.y * 0.5 + 1 + (n - (lines.size() - 1) * 0.5) * 21 * K
		ScreenBase.txt(b, lines[n], Vector2(b.size.x * 0.5, y), 17 * K, CHOICE_INK_BLUE if b.data == CHOICE[3] else CHOICE_INK, HORIZONTAL_ALIGNMENT_CENTER, 700)


## Words broken into lines no wider than max_w (the sample's wrap()).
static func wrap(s: String, px: float, weight: int, max_w: float) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for wd in s.split(" ", false):
		var trial := wd if line == "" else line + " " + wd
		if line != "" and ScreenBase.text_width(trial, px, weight) > max_w:
			out.append(line)
			line = wd
		else:
			line = trial
	if line != "":
		out.append(line)
	return out


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		finish({"go": "close"})
