# Karma Dungeon — Build List (Requirements)

- **Status: Draft, not approved.**
- **Date:** 2026-11-27
- **Written by:** Claude, from the project documents. Nothing here is a new decision.
- **Serves:** `docs/TASKS.md` items R1, R2 and R6.

**Brought up to date on 2026-11-27** with the owner's decisions DEC-055 to DEC-070
(Room 4, twelve gaps, the Mac line in the Definition of Done, and the new
room-to-move table). Still a draft.

## How to read this file

- Part 1 is the build list: everything the first version must do.
- Part 2 lists rules that clash, and the clashes now closed.
- Part 3 lists today's decisions that change older text.
- Part 4 lists gaps: things needed to build the game that nobody has decided,
  and the gaps now closed.

Every item has an ID, the rule, a **Source** and a **Check**.

- **Source** names the decision. Short names used:
  - "Summary" = `docs/DECISIONS_SUMMARY.md` (the design of record).
  - "Combat" = `docs/COMBAT_DRAFT.md`. "Puzzle" = `docs/PUZZLE_QUIZ_DRAFT.md`.
  - "Sound" = `docs/SOUND_DRAFT.md`. "Ideation" = `docs/IDEATION.md`.
  - "DEC-nnn" = a locked decision in `docs/CANONICAL_JOURNAL.md` section 7
    (DEC-045 to DEC-070 are written out in `docs/DECISION_LOG.md`, Phase 2).
  - "Checklist" = the owner's tick on `docs/approval_checklist.html`.
- **Check** names the item in `docs/PLAYTEST_CHECKLIST.md` that tests it.
  "None yet" means no test is written. Tests are a later job.
- Lines marked **"Claude's reading, not confirmed"** are not decisions.
- This file does not say how the game is built inside Godot. That is a later
  document (Design Gate).

If this file and `IDEATION.md` ever differ, `IDEATION.md` is right.

---

# Part 1. The build list

## A. Profiles and start screens

**REQ-START-01.** The title page has four options: Play, How to play, Settings, Quit.
Source: Summary §7, 2026-11-21. Check: Playtest 4.

**REQ-START-02.** Settings holds music and the other sound choices: one slider for
music, one slider for sounds, and a mute button.
Source: Summary §7, 2026-11-21; Sound §1, approved 2026-11-22. Check: Playtest 6.

**REQ-START-03.** Full screen is a check box on the title page itself, not in
Settings.
Source: Summary §7, 2026-11-22. Check: Playtest 4.

**REQ-START-04.** The title page background is an animation of the swastika dungeon.
First the full view with Siddhashila, seen straight from above, not tilted, with no
roofs. Then a walk through the whole swastika with its proper roofs. Then it loops.
Source: Summary §7, 2026-11-21. Check: Playtest 3.

**REQ-START-05.** The roofs appear while the camera tilts down. There is no pause.
Source: Summary §7, 2026-11-22 ("You should not hold. It should appear naturally
while tilting."). Check: Playtest 3.

**REQ-START-06.** The name "Karma Dungeon" sits across the top (choice A), under the
Siddhashila mark. The name and the line under it must not overlap. The page follows
title page sample v10.
Source: Summary §7, 2026-11-22, 2026-11-23; v10 approved 2026-11-25. Check: Playtest 4.

**REQ-START-07.** The line under the name reads: "Defeat the karmas · Free the Gunas ·
Attain Moksha". The menu is on the right. The credits sit on a dark strip.
Source: `DRAFTS_ROUND3.md` part 1; Checklist item title9 (v10), approved 2026-11-25.
Check: Playtest 4.

**REQ-START-08.** There is no login and no code. On Play, the child selects their
existing character or makes a new one.
Source: DEC-043; owner, 2026-11-27: "Game has no login or any such concept. When they
start game, they will select their existing character." Check: none yet.

**REQ-START-09.** The profile screen is a scrolling row of cards with a search bar at
the top to find a player by name. It must work with 20 to 30 players.
Source: Summary §8, 2026-11-21; start screens v5 approved 2026-11-22.
Check: Playtest 11.

**REQ-START-10.** Removing a player needs the button held for 20 seconds.
Source: Summary §8, 2026-11-22. Check: Playtest 12.

**REQ-START-11.** A new player picks a cube colour and gives a name.
Source: start screens v5 ("cube, name"), approved 2026-11-22. Check: none yet.

**REQ-START-12.** The cube colours a child can pick are five: coral, mint, sky, lilac,
rose. Amber cannot be picked.
Source: Summary §18, approved 2026-11-26; owner, 2026-11-25: "Child cannot pick
amber". Check: Playtest 13.

**REQ-START-13.** Children share cube colours. A colour used by another child is not
marked as taken.
Source: Summary §3, Checklist 2026-11-22. Check: Playtest 13.

**REQ-START-14.** The child chooses kid mode or standard mode. The screen does not say
what differs between the two.
Source: Summary §8, 2026-11-21. Check: none yet.

**REQ-START-15.** The mode is chosen at the start of every run.
Source: Combat §10; start screens v5 approved 2026-11-22. The owner has not said this
in their own words. Check: none yet.

**REQ-START-16.** The starting moves screen offers only the six basic moves: Push,
Dash, Stomp (Shedding) and Jelly, Hop Away, Heal (Shielding). Each has a short preview.
Source: DEC-053, 2026-11-27: "Yes, only the six basic moves"; Combat §1.
Check: none yet.

**REQ-START-17.** The child picks two starting moves: one basic Shedding move and one
basic Shielding move.
Source: Summary §10, 2026-11-15 ("Start with one basic attack and 1 basic defense
move."). Check: Playtest 16.

**REQ-START-18.** The time to choose is 20 seconds in both modes. The screen shows a
countdown ring at the side. It does not show the words "You have 20 seconds to
choose".
Source: Summary §8, 2026-11-21. Check: Playtest 16.

**REQ-START-19.** If nothing is selected or time runs out, the starting moves are Push
and Jelly.
Source: Summary §8, 2026-11-15. Check: Playtest 16.

**REQ-START-20.** The game goal is shown before the game starts, with these words:
"Defeat the eight karmas that hold your soul. Each one you defeat frees a Guna. Free
all eight to attain Moksha, then rise to Siddhashila."
Source: Summary §9, 2026-11-22. Check: none yet.

**REQ-START-21.** The goal screen shows four goals: defeat the 8 karmas, free the 8
Gunas, attain Moksha, rise to Siddhashila. Goals 3 and 4 follow the gameplay ending,
as in `game_screens_sample_v3.mp4`.
Source: Summary §9, 2026-11-22. Check: none yet.

**REQ-START-22.** A "Ready" screen comes before play. A child with a saved run gets
"Continue".
Source: start screens v5 ("Ready, Continue"), approved 2026-11-22. Check: Playtest 14.

**REQ-START-23.** A child may restart before finishing a run.
Source: Summary §8, 2026-11-17 ("Yes. Allow it"). Check: Playtest 15.

**REQ-START-24.** The start screens are flat screens. They are not set inside the 3D
Central Hall.
Source: Summary §8, 2026-11-21. Check: none yet.

**REQ-START-25.** Quit: in the web version it goes back to the title page. In the
exe it closes the game.
Source: DEC-066, 2026-11-27 ("Use your suggestion"). Check: none yet.

**REQ-START-26.** A name has up to 12 letters. Two children may not have the same
name on one computer. With a controller the name is picked from a letter board on
screen.
Source: DEC-064, 2026-11-27 ("Use your suggestion"). Check: none yet.

**REQ-START-27.** If time runs out with only one starting move picked, the picked
move is kept. The missing one gets its default: Push for Shedding, Jelly for
Shielding.
Source: DEC-059, 2026-11-27 ("Use your suggestion"). Check: none yet.

## B. The hall, rooms and map

**REQ-DUN-01.** The dungeon has 12 rooms: 8 combat rooms and 4 quiz and puzzle rooms.
Source: Summary §4, 2026-11-15. Check: none yet.

**REQ-DUN-02.** The dungeon has the shape of a swastika with four equal arms. The
shape is symmetrical. The Central Hall is at the centre.
Source: Summary §4, 2026-11-17, 2026-11-18; Central Hall named in the approved goal
screen (`DRAFTS_ROUND3.md` part 2, approved 2026-11-22). Check: none yet.

**REQ-DUN-03.** The four arms are North, East, South and West Arm. They are named for
karma pairs only, not for the gatis.
Source: Summary §4, 2026-11-17, 2026-11-19. Check: none yet.

**REQ-DUN-04.** Each arm holds two karmas: North Arm Jnanavaraniya and
Darshanavaraniya; East Arm Mohaniya and Vedaniya; South Arm Antaraya and Ayu; West
Arm Nama and Gotra.
Source: Sound §2 (list approved 2026-11-22); Puzzle §6. Check: none yet.

**REQ-DUN-05.** The four quiz and puzzle rooms stand at the four dots of the
swastika. They are named by corner: North-East, South-East, South-West and
North-West Quiz Room.
Source: Summary §4, 2026-11-19. Check: none yet.

**REQ-DUN-06.** Room 1 is the North-East room, Room 2 the South-East, Room 3 the
South-West, Room 4 the North-West.
Source: Puzzle §6 ("In the samples"). Claude's reading, not confirmed: the game keeps
this order. Check: none yet.

**REQ-DUN-07.** Each combat room is named after its karma. A combat room can be
entered both from the arm's bent end and across a bridge.
Source: Summary §4, 2026-11-19. Check: none yet.

**REQ-DUN-08.** The rooms sit inside the swastika shape, not outside it.
Source: Summary §4, 2026-11-18. Claude's reading, not confirmed: inside the bend of
each arm. Check: none yet.

**REQ-DUN-09.** The arms and the rooms have roofs.
Source: Summary §4, 2026-11-19. Check: none yet.

**REQ-DUN-10.** Siddhashila is to the north. Its crescent faces away from the
swastika.
Source: Summary §4, 2026-11-18, 2026-11-19. Check: none yet.

**REQ-DUN-11.** Each karma has a lamp on its arm. The lamp has the karma's colour and
its top has the karma's headgear. The lamp lights when that karma is defeated.
Source: Summary §4, 2026-11-18, 2026-11-19. Where exactly each lamp stands is Claude's
reading, not confirmed. Check: Playtest 28.

**REQ-DUN-12.** The dungeon is large enough that every bridge is as long as the one
in the bridge sample.
Source: Summary §4, 2026-11-19. The sizes are Claude's. Check: none yet.

**REQ-DUN-13.** In the walking view the camera is close behind the cube.
Source: Summary §6, 2026-11-19. Check: none yet.

**REQ-DUN-14.** A fight, a puzzle, a quiz and a bridge crossing each switch to their
own view.
Source: Summary §6, 2026-11-19. Check: none yet.

**REQ-DUN-15.** A puzzle and a fight each fade from the dungeon into their own world,
and fade back with the cube on the same spot.
Source: Summary §6, 2026-11-19, 2026-11-20. Check: none yet.

**REQ-DUN-16.** A quiz, a puzzle and a fight each start when the child presses Enter
at a marked spot. The quiz is a panel over the room.
Source: Summary §6, 2026-11-20 ("I approve handoff and quiz"). **Claude's reading,
not confirmed.** Check: none yet.

**REQ-DUN-17.** A small map is shown at the side with the cube's position. It shows
which way is north. Rooms and doors have names.
Source: Summary §6, 2026-11-19. Check: Playtest 27.

**REQ-DUN-18.** The small map is about 16% of the screen width and 31% of its
height. It has no legend.
Source: Summary §6, Checklist 2026-11-22. Check: none yet.

**REQ-DUN-19.** On the map a combat room has a bright red dot while its karma is
active, and a faded red dot once it is defeated. Quiz and puzzle rooms are green.
Source: Summary §6, 2026-11-19. Check: Playtest 27.

**REQ-DUN-20.** On the map a quiz room's light dims one stage for each move won
there. Rooms 2 and 4 dim in 4 stages. Rooms 1 and 3 dim in 3 stages.
Source: Summary §6 and §18; owner, 2026-11-25: "4 moves in a dot room should dim
light in 4 stages and 3 moves dot room will dim the light in 3 stages."
Check: Playtest 27.

**REQ-DUN-21.** For the dimming, a move already held when the child enters counts as
won for that room.
Source: DEC-052, 2026-11-27: "Counts as won". Check: none yet.

**REQ-DUN-22.** A button opens a full-size map with the legend: M on the keyboard,
Back on a controller.
Source: Summary §2, Checklist 2026-11-22. Check: Playtest 8, 10.

**REQ-DUN-23.** The map is hidden during a fight, a quiz and a puzzle.
Source: Combat §12; Puzzle §6; in the hand-off sample approved 2026-11-20.
Claude's reading, not confirmed. Check: none yet.

**REQ-DUN-24.** The puzzle floor may be bigger than the quiz room it belongs to.
Source: Summary §12, 2026-11-25: "I am fine with it." Check: none yet.

**REQ-DUN-25.** If a move won in a room is later lost, that room's light on the map
stays dimmed. It does not go back a stage.
Source: DEC-060, 2026-11-27: "Light stays dimmed". Check: none yet.

**REQ-DUN-26.** Speeds and sizes (walking and running speed, bridge swing, room
sizes, sweets rhythm, sand timer, pad fill time) start from the numbers in the
approved video. They are tuned after the owner's own test.
Source: DEC-068, 2026-11-27 ("Use your suggestion"). Check: none yet.

## C. Rope bridges

**REQ-BRIDGE-01.** There are 12 rope bridges. Each quiz and puzzle room has three.
Source: Summary §5, 2026-11-19 ("It should be 12 bridges."). Check: none yet.

**REQ-BRIDGE-02.** A room's three bridges go to the two combat rooms of its own arm,
and to the other arm that borders the same corner. Example: the Nama and Gotra room
bridges to the North Arm.
Source: Summary §5, 2026-11-19 ("Yes, correct arm"). Check: none yet.

**REQ-BRIDGE-03.** A bridge swings. The lean grows with the cube's speed and settles
when the cube stands still. Past a limit the bridge flips and the cube falls.
Source: Summary §5, 2026-11-19 ("Yes. Swing looks good."). The exact numbers are
Claude's and can change. Check: Playtest 26.

**REQ-BRIDGE-04.** A fall puts the cube back at the end of the bridge it started
from.
Source: Summary §5, 2026-11-19. Check: Playtest 26.

**REQ-BRIDGE-05.** A flip is quick and soft. The cube drops out of sight and pops
back.
Source: Summary §5, 2026-11-19 (the owner repeated Claude's suggestion back; Claude
reads this as agreement). Check: none yet.

**REQ-BRIDGE-06.** Each bridge is short: about three to four seconds to cross
carefully.
Source: Summary §5, 2026-11-19 (same note as REQ-BRIDGE-05). Check: none yet.

**REQ-BRIDGE-07.** Kid mode: the swing is easy and very rarely makes the cube fall.
Source: Summary §5, 2026-11-19. Check: Playtest 26.

**REQ-BRIDGE-08.** Standard mode: the swing is tough, with gusts of wind. Gusts are in
standard mode only.
Source: Summary §5, 2026-11-19: "It is okay, for standard model to be hard."
Check: none yet.

**REQ-BRIDGE-09.** The view changes by itself to the side view when the cube steps on
a bridge. The camera angle and distance, the bridge length and the lean bar match the
original bridge sample.
Source: Summary §5, 2026-11-19; side view approved 2026-11-25. Check: Playtest 26.

**REQ-BRIDGE-10.** A bridge gives bonus points once, and only if the child's first
attempt at that bridge succeeds. (Points: REQ-SCORE-04, REQ-SCORE-05.)
Source: Summary §5, 2026-11-19: "bridge bonus if it clears in first attempt
successfully else no bonus". Check: none yet.

## D. Quiz rooms

**REQ-QUIZ-01.** Each of the four rooms has one quiz with one question and four
choices.
Source: Summary §12, 2026-11-15, 2026-11-16 ("One question per quiz."). Check: none yet.

**REQ-QUIZ-02.** Two choices are right and each gives a move. One choice has no
effect. One choice is wrong and strips the child of one random move.
Source: Summary §12, 2026-11-15. Check: none yet.

**REQ-QUIZ-03.** Which right choice gives which move:

| Room | Right choice about | Gives |
|---|---|---|
| 1 | Jnanavaraniya | Shape-Shift |
| 1 | Darshanavaraniya | Big Press |
| 2 | Mohaniya | Fog |
| 2 | Vedaniya | Hot and Cold |
| 3 | Antaraya | Rock |
| 3 | Ayu | Cover |
| 4 | Nama | Anchor |
| 4 | Gotra | Sticky |

Source: DEC-070, 2026-11-27: "Approve new table" (Room 1 quiz Big Press,
Shape-Shift; Room 2 Hot and Cold, Fog; Room 3 Cover, Rock; Room 4 Sticky, Anchor).
This replaces the list approved on the Checklist, 2026-11-25. **Which of a room's two
right choices gives which of its two moves is Claude's reading, not confirmed:** the
move that stays keeps its right answer, and the incoming move takes the right answer
of the move that left (gap G-24). The questions and choices do not change.
Check: none yet.

**REQ-QUIZ-04.** The quiz closes after every answer. A right choice: the quiz closes
and shows the move gained. The wrong choice: the quiz shows it is wrong, closes, and
shows the move lost. To answer again the child opens the quiz again.
Source: Summary §12 and §18; owner, 2026-11-25: "Quiz should close after every
response of child." Check: Playtest 22.

**REQ-QUIZ-05.** The wrong choice can strip any move, including a starting move and a
Guna-boosted move.
Source: Summary §12, 2026-11-16. Check: none yet.

**REQ-QUIZ-06.** A move the child already holds gives nothing more.
Source: Summary §12, 2026-11-16. Check: none yet.

**REQ-QUIZ-07.** The child can return to a quiz as many times as they want.
Source: Summary §12, 2026-11-16. Check: none yet.

**REQ-QUIZ-08.** Kid mode: no choice names a karma. After a right choice the game
shows the name, for example "This is Jnanavaraniya karma."
Source: Summary §12, 2026-11-18; Puzzle §4. Check: Playtest 25.

**REQ-QUIZ-09.** Standard mode: all four choices name a karma, with four different
names. The wrong choice uses a fourth karma's name.
Source: Summary §12, 2026-11-18. Check: Playtest 25.

**REQ-QUIZ-10.** The questions and choices, in both modes, are the ones written in
Puzzle §4. The Room 3 question is the owner's own: "A cube is on a train ride. It
wants to run and play, but it has to stay in its seat."
Source: Summary §12, 2026-11-18, 2026-11-19 ("Teacher check passed."). See gap G-17.
Check: none yet.

**REQ-QUIZ-11.** Kid mode uses easier quiz language, and the quiz is read aloud.
Source: Summary §12, 2026-11-16; Summary §17, 2026-11-22 ("Both"). Check: none yet.

**REQ-QUIZ-12.** The kid-mode quiz gets no extra hint.
Source: DEC-050, 2026-11-27: "No extra hint". Check: none yet.

## E. Puzzle rooms

**REQ-PUZ-01.** Each of the four rooms has one puzzle: Room 1 Covered Lamps, Room 2
Rolling Sweets, Room 3 Closing Gates, Room 4 Quiet Pad. Room 4 has two ways: Quiet
Pad and Clear Lane.
Source: Summary §12, Checklist 2026-11-22; DEC-055, DEC-056, 2026-11-27.
Check: none yet.

**REQ-PUZ-02.** Every puzzle is solved by walking and bumping only. Moves do nothing
inside a puzzle room. A cube with no moves can solve it.
Source: Summary §12, 2026-11-18: "I accept no moves inside puzzle room".
Check: none yet.

**REQ-PUZ-03.** Failing a puzzle has no penalty. The room resets and the child tries
again.
Source: Summary §12, 2026-11-16 ("no penalty"); Puzzle §3. Check: none yet.

**REQ-PUZ-04.** One visit solves the puzzle one way. Then the puzzle closes and the
cube is back in the quiz room. The cube may enter again to solve it the same way or
the other way.
Source: Summary §12 and §18; owner, 2026-11-25: "After solving one puzzle, close
puzzle room and come back to dot room." Check: Playtest 23.

**REQ-PUZ-05.** The moves the puzzles give:

| Puzzle | Gives |
|---|---|
| Covered Lamps | Heal, by either way |
| Rolling Sweets | Lanes way: Hop Away. Buttons way: Stomp |
| Closing Gates | Push |
| Room 4 | Quiet Pad way: Jelly. Clear Lane way: Dash |

Source: DEC-070, 2026-11-27: "Approve new table"; Room 4 by DEC-055 and DEC-056.
This replaces the rewards approved on the Checklist Round 3, 2026-11-22. The puzzles
themselves do not change. See gap G-25: some puzzle stories were written for the old
rewards. Check: none yet.

**REQ-PUZ-06.** No single solve of a puzzle gives two moves. Every way through a
puzzle gives one move.
Source: DEC-049, 2026-11-27: "No single solve can give two moves."; DEC-055.
Check: none yet.

**REQ-PUZ-07.** A move the child already holds gives nothing more. The child can
return to a puzzle as many times as they want.
Source: Summary §12, 2026-11-16. Check: none yet.

**REQ-PUZ-08.** Covered Lamps. The room is dim. Three lamps are hidden under crates
on a floor of squares. Walking into a crate slides it one square; it cannot slide
into a wall or another crate. Way 1: slide all three crates off their lamps. Way 2:
find the path to the lever at the back, which lifts every crate.
Source: Puzzle §3; sample approved 2026-11-22. Check: none yet.

**REQ-PUZ-09.** Rolling Sweets. Sweets roll across the room in lanes in a steady
rhythm. A cube that touches a sweet goes back to the door it came in by. Lanes way:
reach the far door without touching a sweet. Buttons way: step on three floor buttons
in the order shown by pictures on the wall, which closes the chute.
Source: Puzzle §3; sample approved 2026-11-22. Check: none yet.

**REQ-PUZ-10.** Rolling Sweets has one room design. The three buttons, the wall sign
and the far door are always present.
Source: Summary §12, 2026-11-18. Check: none yet.

**REQ-PUZ-11.** Closing Gates. Three gates in a row and a sand timer. Each gate shuts
when its share of sand is gone. Soft sand slows the cube; firm squares are faster. On
a miss the gate shuts, the timer turns over, the gates open, and the child tries
again.
Source: Puzzle §3; sample approved 2026-11-22. Check: none yet.

**REQ-PUZ-12.** Room 4, way 1, Quiet Pad (gives Jelly only). A glowing pad in the
middle; shapes go round it in a pack until the cube stands on the pad. The pad fills
with light only while the cube stands on it and the child presses nothing. Any press
drains the light. The far pad and the lane of way 2 are visible in the room.
Source: Puzzle §3, sample approved 2026-11-22; DEC-056, 2026-11-27 (way 1:
Approved). Check: none yet.

**REQ-PUZ-15.** On the Quiet Pad any key, button, stick move or mouse click counts
as a press.
Source: DEC-063, 2026-11-27 ("Use your suggestion"). Check: none yet.

**REQ-PUZ-16.** Room 4, way 2, Clear Lane (gives Dash). A second pad stands on the
far wall. The shapes go round in a pack. When they are away the lane is safe, and the
child walks straight across to the far pad.
Source: DEC-055 ("I accept your suggestion and create sample video for approval");
DEC-056, 2026-11-27 (way 2: Approved). Sample:
`prototypes/room4_two_ways_sample.mp4`. Check: none yet.

**REQ-PUZ-17.** In Clear Lane a bump from a shape sends the cube back to the door.
Nothing is lost.
Source: DEC-056, 2026-11-27 (Checklist item r4_way2, Approved). Check: none yet.

**REQ-PUZ-18.** The lane turns green when it is safe, in both modes. The time the
lane stays open is the same in both modes.
Source: DEC-056, 2026-11-27: "Green lane in both modes"; "Same in both modes".
Check: none yet.

**REQ-PUZ-13.** Kid mode has puzzle hints. A hint shows in a small panel after the
child has been in the room 30 seconds without solving it, and again after each failed
try. Standard mode has no hints.
Source: Summary §12, 2026-11-16; Puzzle §5, wording approved 2026-11-22.
Check: Playtest 25.

**REQ-PUZ-14.** The hint words and picture hints are:

| Puzzle and way | Hint words | Picture hint |
|---|---|---|
| Covered Lamps, crates | "Wobbly crates can slide. Try the wobbly one first." | The crate that can move first wobbles |
| Covered Lamps, lever | "Glowing squares make a path. Follow them to the lever." | The path squares glow faintly |
| Rolling Sweets, buttons | "Press the blinking button. The pictures on the wall show the order." | The next button blinks |
| Rolling Sweets, lanes | "Wait for a gap, then walk." | The sweets roll slower |
| Closing Gates | "Bright squares are firm and fast. Sand is slow." | Firm squares are brighter; the sand runs slower |
| Quiet Pad | "Try letting go of the keys." | None |
| Clear Lane | "Try going when the lane turns green." | The lane turns green (both modes) |

Source: Puzzle §5, approved 2026-11-22. Clear Lane row: DEC-056, 2026-11-27
(Claude's reading, not confirmed: the hint words were approved with "Green lane in
both modes", since no change was asked). Check: none yet.

## F. Moves and energy

**REQ-MOVE-01.** There are 14 moves in two groups, called "Shedding moves" and
"Shielding moves".
Source: Summary §10, 2026-11-23 ("I like the change in name. Shedding and Shielding
moves."). Check: none yet.

**REQ-MOVE-02.** The 14 moves:

| Move | Group | Kind | Energy it sheds |
|---|---|---|---|
| Push | Shedding | Basic | 2 |
| Dash | Shedding | Basic | 2 |
| Stomp | Shedding | Basic | 3 |
| Cover | Shedding | Special | 2 |
| Sticky | Shedding | Special | 2 |
| Hot and Cold | Shedding | Special | 3 |
| Big Press | Shedding | Special | 3 |
| Jelly | Shielding | Basic | — |
| Hop Away | Shielding | Basic | — |
| Heal | Shielding | Basic | — |
| Rock | Shielding | Special | — |
| Anchor | Shielding | Special | — |
| Fog | Shielding | Special | — |
| Shape-Shift | Shielding | Special | — |

Source: Combat §3; combat design approved 2026-11-22. Check: none yet.

**REQ-MOVE-03.** The child can hold all 14 moves. There is no cap.
Source: Summary §10, 2026-11-18: "Remove old cap of 8 permanently." Check: none yet.

**REQ-MOVE-04.** All 14 moves are won in the four quiz and puzzle rooms, each once:

| Room | Quiz gives | Puzzle gives |
|---|---|---|
| 1 | Big Press, Shape-Shift | Heal |
| 2 | Hot and Cold, Fog | Stomp, Hop Away |
| 3 | Cover, Rock | Push |
| 4 | Sticky, Anchor | Jelly, Dash |

Source: DEC-070, 2026-11-27: "Approve new table". It replaces the table of
2026-11-22. The owner's rule behind it stands (Summary §12, 2026-11-22: "Each puzzle
and quiz rooms give those moves which are relevant to defeat the karma rooms
connected to it."). Why this table: `DECISION_LOG.md`, Phase 2, entries "Q26 done",
"swap search" and DEC-070; the numbers are in `tools/fight_sim/`. They come from a
model, not from children playing, and are not rules. Check: none yet.

**REQ-MOVE-05.** When the child wins a move they do not hold, a "New move" card shows
the cube doing the move once, the move's name, whether it is Shedding or Shielding,
and one line on what it does, then a button to carry on.
Source: Summary §12, 2026-11-21; card approved 2026-11-25. Check: Playtest 24.

**REQ-MOVE-06.** A move already held, won again, shows no card.
Source: Summary §12, 2026-11-21. Check: Playtest 24.

**REQ-MOVE-07.** Heal restores 3 energy and gives no protection.
Source: Combat §3; combat design approved 2026-11-22. Check: none yet.

**REQ-MOVE-08.** Energy each Shedding move sheds against each Shielding move. "No
shield" is used when the other cube also used a Shedding move, or chose Heal.

| Shedding / Shielding | Jelly | Hop Away | Rock | Anchor | Fog | Shape-Shift | No shield |
|---|---|---|---|---|---|---|---|
| Push | 1 | 0 | 0 | 0 | 1 | 2 | 2 |
| Dash | 1 | 2 | 0 | 1 | 0 | 2 | 2 |
| Stomp | 0 | 3 | 1 | 2 | 0 | 0 | 3 |
| Cover | 2 | 2 | 2 | 0 | 1 | 0 | 2 |
| Sticky | 2 | 0 | 1 | 2 | 0 | 1 | 2 |
| Hot and Cold | 3 | 0 | 3 | 2 | 2 | 1 | 3 |
| Big Press | 0 | 3 | 2 | 0 | 3 | 0 | 3 |

Source: Combat §4, approved 2026-11-22, with the owner's two changes of 2026-11-18
(Cover against Anchor 0; Hot and Cold against Hop Away 0; "Rest is fine").
Check: none yet.

**REQ-MOVE-09.** Only the eight special moves can be boosted. The six basic moves,
Heal included, never are.
Source: Summary §10, 2026-11-18: "No heal boost as no karma offers it. Only those can
be boosted which you get after karma defeat". Check: none yet.

**REQ-MOVE-10.** A boosted Shedding move sheds 2 more energy whenever it sheds any. A
boosted Shielding move blocks 2 more energy than the table shows.
Source: Combat §4; combat design approved 2026-11-22. Check: none yet.

**REQ-MOVE-11.** Boosted Shedding move against boosted Shielding move: block first.
Take 2 off the table number. If nothing is left the move sheds 0. If something is
left, add 2. So a table 2 becomes 0 and a table 3 becomes 3.
Source: Summary §10, 2026-11-18: "Block first"; Combat §4. Check: none yet.

**REQ-MOVE-12.** A boosted move takes the Guna's name, with the old name small
underneath. Boosted Cover is "Anant Gyan" with "Cover" small underneath.
Source: Summary §10, Checklist 2026-11-22. Check: none yet.

**REQ-MOVE-13.** A boosted move takes the Guna's glow.
Source: Summary §10, 2026-11-19. Check: none yet.

**REQ-MOVE-14.** How the moves look:
- Push slides in and shoves. Dash is a quick zoom and bonk. Stomp hops high and lands.
- Cover: a cloth is thrown, the covered cube moves about haphazardly and bumps into a
  nearby wall.
- Sticky glues itself on. Big Press grows huge and leans down.
- Hot and Cold works by touch: flames rise, then the cube freezes and the ice cracks.
  No ball is thrown.
- Jelly turns soft and see-through; the bump dents it, it wobbles and settles, and
  the other cube bounces off.
- Hop Away jumps clear. Heal rests and glows. Rock turns to solid stone.
- Anchor turns the cube rusty iron, with rust spots and patches, in the colour and
  patch style of the owner's two photos. No physical anchor is shown.
- Fog hides in a puff of mist. Shape-Shift flattens or stretches out of the way.

Source: Summary §11, 2026-11-18, 2026-11-22, 2026-11-23; Combat §3. Claude's reading,
not confirmed: the redrawn Jelly ("It's better") and the rusty Anchor ("Alright all
good now") are approved. Check: none yet.

**REQ-MOVE-15.** Rock and Anchor must be easy to tell apart by colour. The Rock colour
stays as it is.
Source: Summary §11, 2026-11-23 ("Rock colour is fine"); Combat §3. Check: none yet.

**REQ-MOVE-16.** Standard mode only: after a lost fight the child loses one random
move, but only if they still hold at least 4 moves afterwards (so only when they hold
5 or more). The move lost is never the last Shedding move.
Source: Summary §10, 2026-11-18. Check: Playtest 21.

**REQ-MOVE-17.** Kid mode: a lost fight costs nothing. In both modes a tie costs
nothing.
Source: Summary §10, 2026-11-18 ("Tie costs nothing"). Check: Playtest 21.

**REQ-MOVE-18.** A lost move can be won back in its room.
Source: DEC-048, 2026-11-27: "Yes, in its room". Check: none yet.

## G. Fights

**REQ-FIGHT-01.** Fights are turn based. A fight is 4 rounds. Each cube brings 4
moves. A move is used once in a fight.
Source: Summary §10, 2026-11-15. Check: none yet.

**REQ-FIGHT-02.** Each cube starts a fight with 6 energy.
Source: Summary §10, 2026-11-15 ("6 energy is fine"). Check: none yet.

**REQ-FIGHT-03.** Moves are chosen blind: both cubes pick at the same time, then both
are shown. Both sides can see all the moves remaining on both sides.
Source: Summary §10, 2026-11-15 ("We go with blind guess."). Check: none yet.

**REQ-FIGHT-04.** A line-up has at least 1 Shedding move and up to 3 Shielding moves.
This holds for the child and for the karma.
Source: Summary §10, 2026-11-15. Check: none yet.

**REQ-FIGHT-05.** Shedding move against Shielding move: the Shedding move sheds the
energy in the table (REQ-MOVE-08).
Source: Combat §2, approved 2026-11-22. Check: none yet.

**REQ-FIGHT-06.** Shedding move against Shedding move: both cubes lose the full "no
shield" energy.
Source: Combat §2, approved 2026-11-22. Check: none yet.

**REQ-FIGHT-07.** Shielding move against Shielding move: nothing happens. Heal still
heals.
Source: Combat §2, approved 2026-11-22. Check: none yet.

**REQ-FIGHT-08.** Heal is applied before that round's energy loss. It cannot raise
energy above 6.
Source: Combat §2. It came with the combat design approved 2026-11-22; the owner has
never stated it separately. Check: none yet.

**REQ-FIGHT-09.** A cube at 0 energy is defeated. Both cubes reaching 0 in the same
round is a tie.
Source: Combat §2 (the tie part: same note as REQ-FIGHT-08). Check: none yet.

**REQ-FIGHT-10.** If all moves are used and nobody is at 0, the cube with more energy
wins.
Source: Summary §10, 2026-11-15: "More energy wins". Check: none yet.

**REQ-FIGHT-11.** On a tie the child chooses: restart the match or exit the room.
Source: Summary §10, 2026-11-15: "either restart the match or exit room."
Check: none yet.

**REQ-FIGHT-12.** A karma always takes its signature move. It picks its other three
at random from its other seven moves: the six basic moves and one borrowed move.

| Karma | Signature | Group | Borrowed move |
|---|---|---|---|
| Jnanavaraniya | Cover | Shedding | Fog |
| Darshanavaraniya | Fog | Shielding | Cover |
| Mohaniya | Sticky | Shedding | Hot and Cold |
| Antaraya | Rock | Shielding | Anchor |
| Vedaniya | Hot and Cold | Shedding | Sticky |
| Ayu | Anchor | Shielding | Rock |
| Nama | Shape-Shift | Shielding | Big Press |
| Gotra | Big Press | Shedding | Shape-Shift |

Source: Summary §10, 2026-11-15; Combat §5, approved 2026-11-22. Check: none yet.

**REQ-FIGHT-13.** A karma's own signature move is boosted when the karma uses it.
Source: Summary §10, 2026-11-18. Check: none yet.

**REQ-FIGHT-14.** Karmas do not get stronger as the child collects Gunas.
Source: Summary §10, 2026-11-15 ("No."). Check: none yet.

**REQ-FIGHT-15.** A child with no Shedding move cannot enter a combat room. The game
says why.
Source: Summary §10, 2026-11-16. Check: Playtest 17.

**REQ-FIGHT-16.** Before a fight, if the child holds more than 4 moves, a pop-up lets
them choose 4. With 4 moves or fewer there is no pop-up and the cube fights with all
it has.
Source: Summary §10, 2026-11-21. Check: Playtest 18.

**REQ-FIGHT-17.** In the pop-up at least 1 Shedding move must be chosen. The last
fight's moves are shown already chosen at the bottom. The child can tap a move to
take it out or put it in.
Source: Summary §10, 2026-11-21; Combat §1; sample approved 2026-11-22.
Check: Playtest 18.

**REQ-FIGHT-18.** The pop-up has a 20-second countdown ring. When time runs out the
last fight's 4 moves are used.
Source: Summary §10, 2026-11-21, Checklist 2026-11-22. Check: Playtest 18.

**REQ-FIGHT-19.** If time runs out and there is no full last line-up, the empty
places are filled with the first moves the child holds, keeping at least one Shedding
move.
Source: DEC-045, 2026-11-27: "Use your suggestion". Check: none yet.

**REQ-FIGHT-20.** Time spent in the pop-up counts on the combat clock.
Source: DEC-046, 2026-11-27: "Pop-up time counts". Check: none yet.

**REQ-FIGHT-21.** A fight is shown in a side view, with the two cubes facing each
other. The side view is where the camera rests. It may move a little during a move.
Source: Summary §18, approved 2026-11-26; owner, 2026-11-25: "cube should look each
other. Camera should not be corner but proper side view."; DEC-067, 2026-11-27
("Use your suggestion"). Check: Playtest 19.

**REQ-FIGHT-22.** The fight screen shows both sides' four moves as buttons (red for
Shedding, green for Shielding), the round number, the combat clock, energy dots, and
a caption each round.
Source: Checklist item final_fights; owner, 2026-11-25: "Fight is fine but not the
camera and cube position"; fights approved 2026-11-26. Claude's reading, not
confirmed: "Fight is fine" covers these parts. Check: none yet.

**REQ-FIGHT-23.** When a karma cube loses energy it does not wince. Its karma falls
away like dust. It keeps its size and its calm face.
Source: Summary §10, 2026-11-23: "I recommend do not make it smaller"; Combat §2.
Check: Playtest 20.

**REQ-FIGHT-24.** A defeated karma cube becomes dust and its Guna is freed.
Source: Summary §3, 2026-11-23: "I accept for defeated karma to become dust."
Check: Playtest 20.

**REQ-FIGHT-25.** A defeated karma stays defeated for that run. It cannot be fought
again.
Source: DEC-047, 2026-11-27: "No, it stays defeated". Check: none yet.

**REQ-FIGHT-26.** In a round after the child's moves have run out, the child's cube
does nothing and the karma still plays its move.
Source: DEC-057, 2026-11-27 ("Use your suggestion"). Check: none yet.

**REQ-FIGHT-27.** After a lost or tied fight the karma picks three new random moves
for the next try. It always keeps its signature move.
Source: DEC-061, 2026-11-27: "New random moves each try"; Summary §10, 2026-11-15.
Check: none yet.

## H. Karma and Guna

**REQ-KARMA-01.** The player, the karmas and the Gunas are cute cubes, not humans.
Source: Summary §3, 2026-11-15. Check: none yet.

**REQ-KARMA-02.** The eight karma colours:

| Karma | Colour | Sample colour code |
|---|---|---|
| Mohaniya | Black | `#17171c` |
| Jnanavaraniya | Dark blue | `#1f3f9a` |
| Darshanavaraniya | Grey | `#6d717e` |
| Antaraya | Deep violet | `#4b2a7a` |
| Vedaniya | Honey amber | `#e0a526` |
| Ayu | Iron rust | `#9c4a24` |
| Nama | Bright green | `#2fbf4f` |
| Gotra | Clay ochre | `#c27a3a` |

Source: Summary §3, Checklist 2026-11-22; no teacher check needed (DEC-038). The
colour codes are from the samples and can be tuned (Combat §5). Check: none yet.

**REQ-KARMA-03.** The dark karma cubes have a light outline and a light face so they
stay visible.
Source: `DRAFTS_ROUND3.md` part 2, approved 2026-11-22; Combat §5. Check: none yet.

**REQ-KARMA-04.** Each karma has its own headgear: Jnanavaraniya cloth over the eyes,
Darshanavaraniya gatekeeper, Mohaniya wine, Vedaniya honey-coated sword, Antaraya
treasurer, Ayu shackles, Nama painter, Gotra potter.
Source: Summary §3, 2026-11-19 (each karma has its own headgear). The eight designs
are Claude's and have not been approved one by one (Combat §5). Check: none yet.

**REQ-KARMA-05.** Each karma defeated frees one Guna:

| Karma | Guna freed |
|---|---|
| Jnanavaraniya | Anant Gyan |
| Darshanavaraniya | Anant Darshan |
| Mohaniya | Samyaktva |
| Antaraya | Anant Virya |
| Vedaniya | Avyabadhatva |
| Ayu | Avagahanatva |
| Nama | Sukshmatva |
| Gotra | Agurulaghutva |

Source: Combat §5; owner, 2026-11-17: "Guna names approved." Check: none yet.

**REQ-KARMA-06.** A freed Guna becomes the child's companion and follows the cube.
Gunas do not fight.
Source: Summary §10, 2026-11-15; Sound §3 (`guna_freed`, list approved 2026-11-22).
Check: none yet.

**REQ-KARMA-07.** A Guna boosts the child's copy of its karma's signature move. A
child can hold several boosted moves.
Source: Summary §10, 2026-11-15. Check: none yet.

## I. Kevalgyan

**REQ-KEV-01.** Kevalgyan happens only if the first four karmas defeated in a run are
Jnanavaraniya, Darshanavaraniya, Mohaniya and Antaraya, in any order.
Source: Summary §13, 2026-11-19: "You get kevalgyan bonus only if first four defeated
karmas are those which lead to kevalgyan." Check: Playtest 29.

**REQ-KEV-02.** Otherwise that run has no Kevalgyan message, no bonus and no glow.
Source: Summary §13, 2026-11-19. Check: Playtest 29.

**REQ-KEV-03.** At Kevalgyan a message is shown and the cube glows.
Source: Summary §13, 2026-11-17, 2026-11-19. Check: Playtest 29.

**REQ-KEV-04.** After Kevalgyan the cube moves 20 percent faster everywhere, rope
bridges included.
Source: Summary §13, 2026-11-19 ("I think apply everywhere."). Check: none yet.

**REQ-KEV-05.** After Kevalgyan only the bridge bonus is 50 percent larger.
Source: Summary §13, 2026-11-19: "I meant bridge bonuses only." Check: none yet.

**REQ-KEV-06.** Kid mode shows a gold star on the lamps of those four karmas.
Standard mode shows no hint.
Source: Summary §13, 2026-11-19, Checklist 2026-11-22. Check: Playtest 29.

**REQ-KEV-07.** Kid mode, on entering the hall the first time, shows: "See the four
lamps with a star? Free those Gunas first to reach Kevalgyan."
Source: Combat §9; `DRAFTS_ROUND2.md` part 5, wording approved 2026-11-22.
Check: none yet.

## J. Scoring

**REQ-SCORE-01.** Each karma defeated: 100 points.
Source: Summary §15, 2026-11-19 ("I accept your score proposal"). Check: none yet.

**REQ-SCORE-02.** Each right quiz answer: 25 points.
Source: Summary §15, 2026-11-19. Check: none yet.

**REQ-SCORE-03.** Puzzles: 50 points for each move a puzzle gives.
Source: DEC-051, 2026-11-27: "50 for each move". Check: none yet.

**REQ-SCORE-12.** Each move scores once in a run. A puzzle way or a right quiz
answer whose move the child already holds gives no points again. Covered Lamps
solved the second way gives no more points.
Source: DEC-058, 2026-11-27: "Each move scores once". See gap G-23 for a starting
move. Check: none yet.

**REQ-SCORE-04.** Each rope bridge crossed on the first attempt: 10 points in kid
mode, 20 in standard mode.
Source: Summary §15, 2026-11-19 ("In standard model, the score for bridge is 2
times."). Check: none yet.

**REQ-SCORE-05.** The same bridge bonus after Kevalgyan: 15 in kid mode, 30 in
standard mode.
Source: Summary §13, 2026-11-19; Combat §11. Check: none yet.

**REQ-SCORE-06.** Kevalgyan: 200 points. Moksha: 300 points.
Source: Summary §15, 2026-11-19. Check: none yet.

**REQ-SCORE-07.** Time bonus: 600 minus the combat seconds, never below 0.
Source: Summary §15, 2026-11-19. Check: none yet.

**REQ-SCORE-08.** Points are never taken away. Each item scores once per run.
Source: Summary §15, 2026-11-19. Check: none yet.

**REQ-SCORE-09.** The clock counts combat time: the time taken to defeat all 8
karmas. Time in lost and tied fights counts. Time in the pre-fight pop-up counts.
Source: Summary §15, 2026-11-17: "It counts combat time."; DEC-046, 2026-11-27.
Check: none yet.

**REQ-SCORE-10.** Time in the hall, arms, bridges, quizzes and puzzles is not
counted.
Source: Combat §11. **Claude's reading, not confirmed.** Check: none yet.

**REQ-SCORE-11.** The profile stores the latest result and the best result. Best
score and best time are kept separately for kid mode and standard mode.
Source: Summary §15, 2026-11-17, 2026-11-19. Check: none yet.

## K. Ending, end page and Hall of Fame

**REQ-END-01.** There is no final boss.
Source: Summary §14, 2026-11-17. Check: Playtest 30.

**REQ-END-02.** At the end all eight Gunas merge into the player cube. It shines
bright, its outer shell breaks apart and the soul is released.
Source: Summary §14, 2026-11-17. Check: Playtest 30.

**REQ-END-03.** The soul then rises from the Central Hall, north past the three dots,
and rests at Siddhashila in the crescent.
Source: Summary §14, Checklist Round 3, 2026-11-22; `DRAFTS_ROUND3.md` part 2.
Check: Playtest 30.

**REQ-END-04.** An end of game page follows. It shows Moksha, all eight lamps lit,
the score counted up line by line, the combat time, and "New best score!" when it is
one.
Source: Summary §14, Checklist 2026-11-22. Check: Playtest 31.

**REQ-END-05.** A Hall of Fame page follows. It shows the top ten for kid mode and
the top ten for standard mode. The new score is marked.
Source: Summary §14, Checklist 2026-11-22. Check: Playtest 31.

**REQ-END-06.** In the Hall of Fame each child appears once in the kid-mode list and
once in the standard-mode list, with their best run.
Source: Summary §14, Checklist 2026-11-22: "Once, best run"; DEC-062, 2026-11-27.
Check: Playtest 31.

**REQ-END-08.** The Hall of Fame is ranked by score, highest first. On equal scores
the earlier one stays higher. Each row shows the place, the child's cube, the name
and the score.
Source: DEC-062, 2026-11-27 ("Use your suggestion"). Check: none yet.

**REQ-END-07.** The Hall of Fame is kept on each computer. Nothing is kept online.
Source: DEC-043, 2026-11-27: "No online account." Check: none yet.

## L. Kid mode and standard mode

**REQ-MODE-01.** There is a kid mode and a standard mode.
Source: Summary §16, 2026-11-15. Check: none yet.

**REQ-MODE-02.** The differences between the modes are these, and no others:

| | Kid mode | Standard mode |
|---|---|---|
| Quiz language | Easier | Standard |
| Karma names in quiz choices | None; shown after a right choice | All four, four different names |
| Quiz read aloud | Yes | No |
| Puzzle hints | Yes | No |
| Losing a fight | Costs nothing | One random move lost if 5 or more are held |
| Rope bridge | Easy swing | Tough swing, gusts of wind |
| Bridge bonus | 10 (15 after Kevalgyan) | 20 (30 after Kevalgyan) |
| Kevalgyan hint | Gold star on four lamps | None |

Source: Combat §10 (each line has its own dated decision there). "And no others" is
Claude's reading, not confirmed. Check: Playtest 21, 25, 26.

**REQ-MODE-03.** The same in both modes: 20 seconds to choose starting moves; the
fight rules, the moves and the energy table; a tie costs nothing; the green lane and
its open time in Clear Lane.
Source: Combat §10; Summary §8, 2026-11-21; DEC-056, 2026-11-27. Check: none yet.

## M. Controls

**REQ-CTRL-01.** The game is played with keyboard, mouse and game controller.
Source: DEC-007, 2026-11-19 ("Similar to path to Moksha"). Check: Playtest 7, 8, 9.

**REQ-CTRL-02.** Move: arrows or WASD, or the left stick.
Source: Summary §2, Checklist 2026-11-22. Check: Playtest 7, 8.

**REQ-CTRL-03.** The cube walks by default and runs while a button is held: Shift, or
the right trigger.
Source: Summary §2, 2026-11-19, Checklist 2026-11-22. Check: Playtest 7, 8.

**REQ-CTRL-04.** Choose: Enter, Space, the A button, or a click.
Source: Summary §2, Checklist 2026-11-22. Check: Playtest 7, 8, 9.

**REQ-CTRL-05.** Go back: Esc, or the B button.
Source: Summary §2, Checklist 2026-11-22. Check: Playtest 7, 8.

**REQ-CTRL-06.** Full-size map: M, or Back on a controller.
Source: Summary §2, Checklist 2026-11-22. Check: Playtest 8, 10.

**REQ-CTRL-07.** During a run, Esc or the controller's menu button opens a small
"Stop for now?" box. The run is kept and the child continues next time.
Source: DEC-065, 2026-11-27 ("Use your suggestion"). Check: none yet.

## N. Saving

**REQ-SAVE-01.** Each child has a profile. Its progress and results are saved.
Source: DEC-011; Summary §2, 2026-11-16, 2026-11-17. Check: Playtest 14.

**REQ-SAVE-02.** The game keeps everything the cube has completed so far in the run:
karmas defeated, moves held, bridges crossed, score, Kevalgyan. The child can stop
and carry on later.
Source: Summary §2, 2026-11-19 (the owner's own list). Check: Playtest 14.

**REQ-SAVE-03.** Characters, progress and the Hall of Fame are kept on each computer.
Nothing is kept online.
Source: DEC-043, 2026-11-27: "No online account." Check: none yet.

**REQ-SAVE-04.** A child's character on one computer is not there on another. A
character on the Paathshala PC is not there at home.
Source: DEC-043 (`DECISION_LOG.md`, conflict C-01, closed 2026-11-27).
Check: none yet.

**REQ-SAVE-05.** A restart begins from zero, with no moves and no Gunas. The profile
keeps its results.
Source: Summary §15, 2026-11-17. Check: Playtest 15.

**REQ-SAVE-06.** An unfinished run that is restarted is dropped. The best stays.
"Latest" updates only when a run is completed.
Source: Summary §15, 2026-11-17. Check: Playtest 15.

**REQ-SAVE-07.** The game saves by itself after every room, fight and bridge.
Source: DEC-065, 2026-11-27 ("Use your suggestion"). Check: none yet.

## O. Sound

**REQ-SND-01.** The game works with any sound file missing. A missing sound is simply
silent.
Source: Sound §1, approved 2026-11-22; DEC-026. Check: Playtest 32.

**REQ-SND-02.** No sound carries meaning on its own. Everything a sound tells the
child is also shown on screen. Every spoken word is also written on screen.
Source: Sound §1, approved 2026-11-22. Check: Playtest 33.

**REQ-SND-03.** For now the sound is computer-made.
Source: DEC-037, 2026-11-27: "Computer-made sound for now". Check: none yet.

**REQ-SND-04.** All sound is gentle for young children: nothing scary or harsh. Karma
cubes sound cheeky, not frightening. A fall, a lost fight and a wrong answer sound
soft and a little funny.
Source: Sound §1, approved 2026-11-22. Check: none yet.

**REQ-SND-05.** There are 12 music tracks: title (also profile and mode screens);
Central Hall; North, East, South and West Arm; quiz; puzzle; fight; a Kevalgyan
layer; the ending; the result (end page and Hall of Fame).
Source: Sound §2, list approved 2026-11-22. Check: none yet.

**REQ-SND-06.** On a rope bridge the arm music drops low. After Kevalgyan the same
music carries on with the bright Kevalgyan layer on top. In a run without Kevalgyan
that layer never plays.
Source: Sound §2 notes, approved 2026-11-22. Check: none yet.

**REQ-SND-07.** There are 79 sounds, each for the moment listed in Sound §3: menus,
walking, rope bridges, quiz, puzzles, one sound for each of the 14 moves, fights, a
short cheeky sound for each karma, score, Kevalgyan and the ending.
Source: Sound §3, list approved 2026-11-22. Check: none yet.

**REQ-SND-08.** The karma names are spoken. In kid mode the quiz is read aloud.
Source: Summary §17, Checklist 2026-11-22: "Both". When and by what voice: gap G-11.
Check: none yet.

**REQ-SND-09.** Each karma has its own short tune.
Source: Summary §17, Checklist 2026-11-22: "Yes". When it plays: gap G-11.
Check: none yet.

## P. Look

**REQ-LOOK-01.** The game is soft, cute and adventurous. It is never gloomy, scary,
dark or violent.
Source: DEC-009; Summary §3, 2026-11-15. Check: none yet.

**REQ-LOOK-02.** All artwork and images are made from code.
Source: DEC-008; Summary §3, 2026-11-17. Check: none yet.

**REQ-LOOK-03.** The look is look C: brighter and more colourful.
Source: Summary §18; owner, 2026-11-25: "C, sky cube"; approved 2026-11-26.
Check: none yet.

**REQ-LOOK-04.** Look C is built into the game's lights and materials, and checked
side by side with the approved video.
Source: DEC-040, 2026-11-27 ("Use your suggestion"). Check: none yet.

**REQ-LOOK-05.** The richer look stays the base: stone and wood surfaces, light
beams, soft sparkles, with more softness and cuteness.
Source: Summary §3, 2026-11-23. Check: none yet.

**REQ-LOOK-06.** The approved reference for the whole game is
`prototypes/karma_dungeon_full_gameplay_v2.mp4`.
Source: DEC-015, 2026-11-26. See clash C-2 for where newer rules differ from it.
Check: none yet.

## Q. Platforms and hosting

**REQ-PLAT-01.** The game is built in Godot 4. One project makes every version.
Source: DEC-005, DEC-006; `CLAUDE.md` ("Rules the build must keep"). Check: none yet.

**REQ-PLAT-02.** There is a web version. A child plays from a link with nothing to
install.
Source: DEC-006, 2026-11-25: "Yes, it is a must". Check: Playtest 1.

**REQ-PLAT-03.** The web version is hosted on GitHub Pages. The owner holds the
GitHub account and keeps the link running.
Source: DEC-030, DEC-044, 2026-11-27. Check: none yet.

**REQ-PLAT-04.** There is a Windows exe.
Source: DEC-006, 2026-11-25. Check: Playtest 2.

**REQ-PLAT-05.** There is a Mac version. "The Mac version runs" is part of the
release Definition of Done.
Source: DEC-031, 2026-11-27: "Both version"; DEC-069, 2026-11-27: 'Yes, add "the Mac
version runs".' Check: none yet.

**REQ-PLAT-06.** The device is a PC.
Source: DEC-007; Summary §2, 2026-11-19. Check: none yet.

**REQ-PLAT-07.** The web version is built and tested first.
Source: DEC-025, 2026-11-26: "Build and test the web version first". Check: none yet.

**REQ-PLAT-08.** The web link is for any child who has it. The stall volunteer gets
the game link.
Source: DEC-021, 2026-11-26; DEC-033, 2026-11-27. Check: none yet.

## R. Credits

**REQ-CRED-01.** The bottom of the title page shows "Developed by" and "Ideation by".
Source: DEC-010; Summary §7, 2026-11-22. Check: Playtest 5.

**REQ-CRED-02.** The first line reads exactly: "Developed by Rahi Jain and Shweta
Ajmera, Digamber Paathshala, JSOT".
Source: DEC-042, 2026-11-27: "Yes, exactly this". Check: Playtest 5.

**REQ-CRED-03.** "Ideation by" names Melody Zhong, Anthony Zhong and Rahi Jain.
Source: DEC-010; owner, 2026-11-22: "Ideation names: Melody Zhong, Anthony Zhong and
Rahi Jain". Check: Playtest 5.

**REQ-CRED-04.** The game says nothing about Bheel se Mahavir.
Source: DEC-054, 2026-11-27: "No mention needed". Check: none yet.

---

# Part 2. Rules that clash

What was checked: every rule in Part 1 against every other rule in its own area and
in the areas it touches (moves with fights, quiz and puzzle with moves and scoring,
bridges with Kevalgyan and scoring, saving with platforms and Hall of Fame, sound
with modes). The four quiz questions were checked against the "four different karma
names" rule: all four pass. The energy table was checked against the two boost
tables in Combat §4a: they agree. The rules of DEC-055 to DEC-070 were checked the
same way on 2026-11-27: no new clash. The new room table (DEC-070) was checked
against "all 14 moves, each once": it holds.

Three clashes were found in the first draft. Two are closed. One is left.

**C-2. The approved video and the rules decided after it. Open.**
- Older: DEC-015, 2026-11-26: the video
  `prototypes/karma_dungeon_full_gameplay_v2.mp4` is approved. The release Definition
  of Done item 3 says one full run plays "as in the approved video".
- Newer: the owner's decisions of 2026-11-27, DEC-045 to DEC-070.
- Parts of the video that no longer match, from the documents:
  - **Room 4.** The video shows one Quiet Pad solve giving both Dash and Jelly
    (`DECISION_LOG.md`, DEC-049: "The approved video shows one solve giving both,
    which no longer holds"). Now Quiet Pad gives Jelly only, and Dash comes from
    Clear Lane, which is not in the video (DEC-055, DEC-056). The approved sample for
    Room 4 is `prototypes/room4_two_ways_sample.mp4`.
  - **Room 4 on the map.** Its light can no longer dim two stages from one solve.
  - **Every room's rewards.** The video shows the table of 2026-11-22
    (`DECISION_LOG.md`, DEC-070: "the approved video shows the old rewards"). By
    DEC-070 these differ now: the quiz moves of all four rooms (Room 1 Shape-Shift in
    place of Anchor; Room 2 Hot and Cold in place of Rock; Room 3 Rock in place of
    Hot and Cold; Room 4 Anchor in place of Shape-Shift), Covered Lamps (Heal, was
    Push), the Rolling Sweets buttons way (Stomp, was Heal) and Closing Gates (Push,
    was Stomp). So the "New move" cards, the moves the sample child holds, and the
    line-ups in the video's fights follow the old table.
- Parts made before these rules, which may not match. **Not verified: Claude did not
  watch the video.**
  - The combat clock during the pre-fight pop-up (DEC-046).
  - Puzzle points: 50 for each move, each move once (DEC-051, DEC-058).
  - A fight round with no move left (DEC-057).
  - The Hall of Fame row: place, cube, name, score (DEC-062).
  - The "Stop for now?" box, the letter board for names, and Quit (DEC-064 to
    DEC-066).
- Claude's reading, not confirmed: the rules of 2026-11-27 win, and "as in the
  approved video" means the video except where a later decision changed a rule. The
  owner has not said this in their own words.

**Closed on 2026-11-27**

- **C-1. Quiet Pad and the two-move rule.** Closed by DEC-055 and DEC-056: Room 4 has
  two ways, one move each, so "the other way through" (owner, 2026-11-16) holds
  again.
- **C-3. The fight camera** ("Camera can move around room", 2026-11-18, against
  "proper side view", 2026-11-25). Closed by DEC-067: the camera rests in the side
  view and may move a little during a move.

Checked and found not to clash (the newer statement plainly replaces the older, see
Part 3): saving online against "No online account"; "Real instruments" against
"Computer-made sound for now"; "Each puzzle 50" against "50 for each move".

---

# Part 3. Latest decisions that change older text

Decisions of 2026-11-27 override older text. Each line below names an older passage
that now reads differently.

`DECISIONS_SUMMARY.md` was brought up to date on 2026-11-27, after this list was
first written: its passages named below are now marked there as settled or
replaced. The other files are being updated separately; check each before relying
on a line here.

**DEC-043. Saving and Hall of Fame are per computer. Nothing online. No login, no
code.**
- `DECISIONS_SUMMARY.md`, "Raised by the owner and not yet decided": the bullet "The
  web version (Claude's note, not decided)". Now decided.
- `CANONICAL_JOURNAL.md` §6 item 5: the `[CONFIRM: on the same device only, or also
  between the Paathshala PC and home?]`. Answer: the same computer only.
- `CANONICAL_JOURNAL.md` §5: "how saving works in a browser" under "Not decided".
- `CANONICAL_JOURNAL.md` §7: DEC-034 (one shared online list) and DEC-035 (one shared
  online Hall of Fame). Both replaced. Only "no login and no code" stands.
- `DECISION_LOG.md`, Phase 2: the entries "Not locked, saving and Hall of Fame",
  "No login and no code" and "DEC-034 and DEC-035 locked"; assumption A-04; risk
  R-09 (closed).
- `TASKS.md`: Q13, Q33, row D3, and the "Answers of 2026-11-27" paragraph that ends
  with "Yes, one shared list".
- `CLAUDE.md`, "Where we are": "browser saving" under "Not decided".
- `approval_checklist.html`, section "Technical design, second questions": "Locked so
  far: ... one shared character list with no login, one shared Hall of Fame". History
  only.

**DEC-030 and DEC-044. Web hosting on GitHub Pages; the owner keeps it running.**
- `DECISIONS_SUMMARY.md`, same "The web version" bullet: "where it is hosted".
- `CANONICAL_JOURNAL.md` §5: "hosting for the web version" under "Not decided".
- `CLAUDE.md`, "Where we are": "web hosting" under "Not decided".
- `TASKS.md`: Q12, row D2.
- `DECISION_LOG.md`, DEC-030 entry: "Not answered: who keeps it running" (answered by
  DEC-044).

**DEC-031. Web, Windows exe and Mac.**
- `CLAUDE.md`: "What this is" ("a web version and a Windows exe"); "Rules the build
  must keep", first bullet; Definition of Done item 5 ("the web version as well as
  the exe").
- `CANONICAL_JOURNAL.md` §1 (goal), §5 (in scope), §6 item 2.
- `DECISIONS_SUMMARY.md` §2: "both a web version and a Windows program".
- `COMBAT_DRAFT.md`, `PUZZLE_QUIZ_DRAFT.md`, `SOUND_DRAFT.md`: the status block at
  the top of each.
- `README.md`: "a web version ... and a Windows exe".
- `PLAYTEST_CHECKLIST.md`: the opening rule ("both the web version and the Windows
  exe") and item 2. There is no Mac item.
- `TASKS.md`: Q17, row D7.

**DEC-037. Computer-made sound for now.**
- `SOUND_DRAFT.md` §1: "Real instruments for the music, not computer instruments";
  and "these are to be real recorded instruments".
- `SOUND_DRAFT.md` §4: "a tune is a few seconds long, on real instruments".
- `SOUND_DRAFT.md` §7, "Not yet decided" points 1 and 2.
- `DECISIONS_SUMMARY.md` §17: 'Music: "Real instruments"'.
- `CANONICAL_JOURNAL.md` §7, DEC-016: 'Music: "Real instruments"'.
- `TASKS.md`: Q14, row D4. `DECISION_LOG.md`: dependency D-04.
- Claude's reading, not confirmed: "for now" sets real instruments aside, not for
  good; and it covers the voices too, because the question asked was "Who makes the
  music and voices?".

**DEC-040. Look C is built into lights and materials.**
- `DECISIONS_SUMMARY.md` §18, "Look": "How the real game reaches this look is not
  decided."
- `DECISIONS_SUMMARY.md`, "not yet decided" list: "The overall look is being
  reworked".
- `DECISIONS_SUMMARY.md` §3: "The richer look is made less bright" (2026-11-23). Look
  C (2026-11-25) is brighter and is the later word.
- `COMBAT_DRAFT.md` §12, last bullet ("Not approved, being reworked: the overall
  look").
- `PUZZLE_QUIZ_DRAFT.md` §6, last bullet; §7 point 6.
- `TASKS.md`: Q16, row D6. `DECISION_LOG.md`: assumption A-05.

**DEC-046. Pop-up time counts on the combat clock.**
- `COMBAT_DRAFT.md` §7 point 2 ("Whether the time spent in the pre-fight pop-up
  counts").
- `COMBAT_DRAFT.md` §11: "Claude's reading, not confirmed: the clock runs only inside
  fights". The pop-up now counts too.
- `DECISIONS_SUMMARY.md` §15: "The clock counts combat time". Still true; "combat
  time" now includes the pop-up.
- `TASKS.md`: Q23.

**DEC-049. No single puzzle solve gives two moves.**
- `PUZZLE_QUIZ_DRAFT.md` §3, Room 4, "Open": "solving it once gives both Dash and
  Jelly". Wrong now.
- `PUZZLE_QUIZ_DRAFT.md` §3, "Open points on the puzzles", point 1; §7 point 1.
- `DECISIONS_SUMMARY.md`, "not yet decided" list: "How the single Quiet Pad puzzle
  hands out its two moves".
- `DECISIONS_SUMMARY.md` §12 and `COMBAT_DRAFT.md` §8: "Quiet Pad gives Dash and
  Jelly". Replaced by DEC-055 (below).
- `IDEATION.md`, 2026-11-23: Claude's reading of "Yes". Corrected by the owner.
- `TASKS.md`: Q27.

**DEC-055 and DEC-056. Room 4 has two ways: Quiet Pad gives Jelly, Clear Lane gives
Dash.**
- `PUZZLE_QUIZ_DRAFT.md` §3: the table row "Quiet Pad | Dash and Jelly"; the heading
  "Room 4 — Quiet Pad (Dash, Jelly)"; the "Open" paragraph; open point 3 ("Quiet Pad
  has very little to work out").
- `PUZZLE_QUIZ_DRAFT.md` §5: the hint table has no Clear Lane row.
- `PUZZLE_QUIZ_DRAFT.md` §1: "Some puzzles hold two moves and some hold one". Still
  true; Room 4 now holds two by two ways.
- `COMBAT_DRAFT.md` §8, last bullet but one: "Quiet Pad gives Dash and Jelly".
- `SOUND_DRAFT.md` §3, Puzzles: no sound is listed for Clear Lane.
- The approved video: see clash C-2.

**DEC-070. The new room-to-move table (replaces the table of 2026-11-22).**
- `DRAFTS_ROUND3.md` part 3: the table and "Why each move helps there". History; the
  reasons were written for the old table.
- `COMBAT_DRAFT.md` §8 and `PUZZLE_QUIZ_DRAFT.md` §2, §3, §4: brought up to date on
  2026-11-27; the old values are kept there, marked replaced.
- `COMBAT_DRAFT.md` §6: the simulation there is superseded by `tools/fight_sim/`.
- `DECISIONS_SUMMARY.md` §12: brought up to date; old lines marked replaced.
- `approval_checklist.html`: items on which room and which right answer gives which
  move show the old table. History only.
- The approved video: see clash C-2.

**DEC-069. "The Mac version runs" is in the release Definition of Done.**
- `CANONICAL_JOURNAL.md` §6 (item 2b added). `PLAYTEST_CHECKLIST.md`: check for a Mac
  item.

**DEC-057 to DEC-068. The gaps answered on 2026-11-27.**
- DEC-057 (no move left): `COMBAT_DRAFT.md` §1 and §2 say nothing on it; §6b
  (superseded) "a free hit for the karma" is history.
- DEC-058 (each move scores once): `COMBAT_DRAFT.md` §11 "Each item scores once per
  run"; now read move by move.
- DEC-059 (one starting move picked): `COMBAT_DRAFT.md` §1 "Starting moves".
- DEC-060 (light stays dimmed): `PUZZLE_QUIZ_DRAFT.md` §6, the dimming bullet.
- DEC-061 (new random moves each try): `COMBAT_DRAFT.md` §1 and §5.
- DEC-062 (Hall of Fame): nothing older differs; the detail is new.
- DEC-063 (Quiet Pad presses): `PUZZLE_QUIZ_DRAFT.md` §3 Room 4, "presses no key";
  §5 hint "Try letting go of the keys." (kept as approved).
- DEC-064, DEC-065, DEC-066 (names, saving, Quit): nothing older differs.
- DEC-067 (fight camera): `COMBAT_DRAFT.md` §3 "Camera" and §12.
- DEC-068 (speeds and sizes): `DECISIONS_SUMMARY.md` §5 "The exact numbers are
  Claude's and can change"; still true, with the starting point now fixed.

**DEC-051. 50 points for each move.**
- `COMBAT_DRAFT.md` §11: table row "Each puzzle solved: 50"; and "Claude's reading,
  not confirmed: once per puzzle". Wrong now.
- `PUZZLE_QUIZ_DRAFT.md` §1, "Score": "each puzzle 50 points"; §7 point 3.
- `DECISIONS_SUMMARY.md` §15: "puzzle 50".
- `TASKS.md`: Q29.

**DEC-053. Only the six basic moves on the starting moves screen.**
- `DECISIONS_SUMMARY.md`, "not yet decided" list: "Whether the starting moves screen
  should offer only the six basic moves".
- `COMBAT_DRAFT.md` §1, "Starting moves": "has not answered Claude's explanation
  separately".
- `TASKS.md`: Q31.

**The other decisions of 2026-11-27.**
- DEC-045 (pop-up fallback): `COMBAT_DRAFT.md` §1 "Not decided: what is used when
  time runs out..."; §7 point 1. `TASKS.md` Q22.
- DEC-047 (a defeated karma stays defeated): `COMBAT_DRAFT.md` §7 point 4.
  `TASKS.md` Q24.
- DEC-048 (a lost move can be won back): `COMBAT_DRAFT.md` §7 point 5. `TASKS.md`
  Q25.
- DEC-050 (no extra quiz hint): `PUZZLE_QUIZ_DRAFT.md` §5, last paragraph; §7
  point 2. `TASKS.md` Q28.
- DEC-052 (a move already held counts as won): `DECISIONS_SUMMARY.md` §6 and
  `PUZZLE_QUIZ_DRAFT.md` §6, both "Claude's reading, not confirmed"; §7 point 4.
  `TASKS.md` Q30.
- DEC-054 (no mention of Bheel se Mahavir): `DECISIONS_SUMMARY.md`, "Points that are
  unclear in IDEATION.md"; `DRAFTS_ROUND2.md` part 6, last line. `TASKS.md` Q32.
- DEC-042 (credits line): `DECISIONS_SUMMARY.md`, "not yet decided" list, first
  bullet; `CANONICAL_JOURNAL.md` DEC-010 `[CONFIRM: use this exact line?]`;
  `PLAYTEST_CHECKLIST.md` item 5 points to DEC-010.
- DEC-038 and DEC-039 (no teacher check of colours or fights):
  `DECISIONS_SUMMARY.md`, "not yet decided" list, last bullet; `DECISION_LOG.md`
  assumptions A-06 and A-07, dependency D-03; `TASKS.md` Q15, Q20, row D5; `CLAUDE.md`
  "Not decided: ... teacher check of the karma colours".
- DEC-032 and DEC-033 (playtest; volunteer gets the link): `CANONICAL_JOURNAL.md` §6
  items 9 and 10 `[CONFIRM]`; `PLAYTEST_CHECKLIST.md` item 34 `[CONFIRM]`.
- DEC-036 (Godot set-up): `CLAUDE.md` Definition of Done item 2 ("Test tool: not
  decided") and "Build & run"; `TASKS.md` Q11, row D1.

**Older passages already overridden by Summary §18 (2026-11-26).** These are logged
as issue I-01 in `DECISION_LOG.md`: `COMBAT_DRAFT.md` §3 "Camera" and §12 (fight
camera "not approved"); `COMBAT_DRAFT.md` §5 ("Not decided: which colour replaces"
amber); `PUZZLE_QUIZ_DRAFT.md` §7 points 5 and 6; `DECISIONS_SUMMARY.md` "not yet
decided" list (look, fight camera, cube colours); `DECISIONS_SUMMARY.md` §3 ("6
colours" is now five).

---

# Part 4. Gaps: not decided

Each gap is something needed to build the game that no document decides. Nothing has
been filled in. "Looked in" says where Claude searched. Gap numbers are kept from the
first draft, so closed numbers are missing here and listed at the end.

**Game rules**

- **G-23. A starting move and its points.** "Each move scores once" (DEC-058). The
  question the owner ticked said that a move already held, "a starting move"
  included, gives "no points again". Claude's reading, not confirmed: a starting
  move never scores in its room, so the two starting moves a child picks change the
  highest score they can reach. Since DEC-070 the two default starting moves sit in
  Room 3 (Push, Closing Gates) and Room 4 (Jelly, Quiet Pad): a child who starts with
  the defaults gains no new move from either, and by this reading no points. Looked
  in: Ideation 2026-11-27; Checklist item gp_heldpoints; `DECISION_LOG.md` DEC-058,
  DEC-070.
- **G-24. Which right quiz answer gives which move, under the new table.** DEC-070
  names the two moves of each quiz, not which right choice gives which. The owner
  approved the old pairing on 2026-11-25. Claude's reading, not confirmed, is used in
  REQ-QUIZ-03: Room 1 Jnanavaraniya Shape-Shift; Room 2 Vedaniya Hot and Cold; Room 3
  Antaraya Rock; Room 4 Nama Anchor; the other four unchanged. Looked in: Ideation,
  last entry of 2026-11-27; `DECISION_LOG.md` DEC-070.
- **G-25. Puzzle stories written for the old rewards.** DEC-070 changed three puzzle
  rewards; `DECISION_LOG.md` says "the puzzle stories were not checked against the
  new rewards". For the owner to look at, nothing changed here:
  - Covered Lamps now gives Heal. Its crates way is sliding crates, and its "choice"
    line is "move what is in the way, or find a way around it". Both were written
    for Push.
  - Closing Gates now gives Push. Its story is racing a sand timer over firm and
    soft ground. Nothing in it is a push.
  - Rolling Sweets, buttons way, now gives Stomp. Stepping on floor buttons suits
    Stomp, and it gave Stomp before 2026-11-22. Likely fine.
  - Room 4 quiz: the Nama choice ("gives each body its shape, like a painter") gave
    Shape-Shift; by G-24 it now gives Anchor.
  Looked in: Puzzle §3, §4; `DECISION_LOG.md` "swap search" and DEC-070.

**Words on screen**

- **G-09. Words not written anywhere in the documents:** the Kevalgyan message; the
  message when a child has no Shedding move; the "How to play" page; the one-line
  description of each of the 14 moves on the "New move" card; the caption shown each
  round of a fight; the words for the tie choice; the "wrong" message in the quiz;
  the buttons in the "Stop for now?" box; the message when a name is already taken.
  Some may be visible in the approved video; Claude did not check the video.
  Looked in: Summary; Combat; Puzzle; `DRAFTS_ROUND2.md`; `DRAFTS_ROUND3.md`.
- **G-10. Kid-mode language outside the quiz.** The owner said the modes "differ in
  the language used". Only the quiz has two wordings. Whether any other text has an
  easier kid-mode version is not said. Looked in: Summary §16; Combat §10; Puzzle §1.

**Sound**

- **G-11. Speech and tunes.** Not decided: when each karma tune and each spoken name
  plays; the language and accent of the voice; whether "computer-made" covers the
  voices (Claude's reading, not confirmed: yes). The six extra sounds in Sound §5
  are Claude's proposal, not approved. No sound is listed for Clear Lane.
  Looked in: Sound §3, §4, §5, §7; DEC-037.

**Look**

- **G-13. Each Guna's look.** A boosted move "takes the Guna's glow", and Gunas are
  cubes, but no document lists a colour or glow for each of the eight Gunas.
  Looked in: Summary §3, §10; Combat §5.

**Approval and saving**

- **G-17. Quiz wording approval.** The Room 3 question is the owner's own, and the
  Room 4 story was "liked". The Room 1 and Room 2 questions and all the answer
  choices have no separate owner approval; they rest on "Teacher check passed"
  (Claude's reading, not confirmed, that it covers the quiz wording) and on the
  approved video. Looked in: Puzzle §4; Ideation 2026-11-18, 2026-11-19.
- **G-18. The same computer, two versions.** "Kept on each computer" (DEC-043) does
  not say whether the web version and the exe on one computer share characters.
  Claude's note, not a decision: they normally do not, and a browser can lose its
  saved data if someone clears it. Looked in: DEC-043; `DECISION_LOG.md` C-01.

**Platforms and tests**

- **G-19. The Mac version.** How it is made and tested from a Windows PC is not
  decided (`TASKS.md` D7; `DECISION_LOG.md` DEC-031). "The Mac version runs" is now
  in the release Definition of Done (DEC-069), so this has to be settled before
  release.
- **G-20. Speed target, PC and browser.** No target is set, and the Paathshala PC and
  its browser are "not established" (`TASKS.md` D12; `DECISION_LOG.md` A-03).
- **G-21. The playtest with children.** No number, place or date (DEC-032). What
  counts as pass or fail is not written (`TASKS.md` R4).
- **G-22. Checks.** `TASKS.md` R1 asks that every item says how it is checked. Most
  items above read "Check: none yet". Writing the checks is still to do.

**Closed on 2026-11-27**

- G-01 Quiet Pad, which move first: DEC-055, DEC-056 (two ways, one move each).
- G-02 a round with no move left: DEC-057.
- G-03 points when the move is already held: DEC-058 (one point left: G-23).
- G-04 one starting move picked when time runs out: DEC-059.
- G-05 map light when a move is lost: DEC-060.
- G-06 the karma's moves after a lost or tied fight: DEC-061.
- G-07 Hall of Fame details: DEC-062.
- G-08 Quiet Pad on a controller or mouse: DEC-063.
- G-12 sizes, speeds and timings: DEC-068.
- G-14 names: DEC-064.
- G-15 saving and leaving mid-run: DEC-065.
- G-16 Quit on the web version: DEC-066.

---

*End of draft. Nothing in this file is approved until the owner ticks it.*
