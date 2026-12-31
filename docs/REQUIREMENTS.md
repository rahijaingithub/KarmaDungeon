# Karma Dungeon — Build List (Requirements)

- **Status: Approved by the owner on 2026-11-28** (DEC-081, "Approved"; then DEC-112,
  checklist item fin_final, "Approved, start building").
  - DEC-112 approves this list as it stood at GitHub version af3980a (242 items),
    with the owner's answers of the section "Last points before building"
    (DEC-105 to DEC-110) written in. Those answers changed seven items and added
    none. **242 items.**
  - Lines marked "Claude's reading, not confirmed" stay readings. Three gaps in
    Part 4 stay open.
- **Date:** 2026-11-27; approved 2026-11-28; last answers written in 2026-11-28
- **Written by:** Claude, from the project documents. Nothing here is a new decision.
- **Serves:** `docs/TASKS.md` items R1, R2 and R6.

**Brought up to date on 2026-11-27** with the owner's decisions DEC-055 to DEC-071
(Room 4, twelve gaps, the Mac line in the Definition of Done; the room-to-move table
of 2026-11-22 stays, after DEC-070 was withdrawn by DEC-071).

**Brought up to date on 2026-11-28** with the owner's answers DEC-072 to DEC-081.
The owner ticked "Approved" on the list as it stood on 2026-11-27 (216 items). The
eleven items added on 2026-11-28 carry that day's decisions and were written after
the tick: REQ-PLAT-09 to -12, REQ-PERF-01 to -05, REQ-FIGHT-28 and REQ-TEST-01. The
list then had 227 items. Three older items were marked, not removed: REQ-QUIZ-11,
REQ-SND-08 and one row of REQ-MODE-02 (speech, DEC-075).

**The eleven new items were approved by the owner on 2026-11-28** (DEC-092; checklist
item n2_newitems: "Approved").

**Brought up to date again on 2026-11-28** with the owner's answers DEC-082 to
DEC-092. Only those decisions were carried in. Two items are new and are later
than both approvals: REQ-FIGHT-29 (DEC-086) and REQ-PERF-06 (DEC-088). REQ-PERF-03
lost its setting (DEC-089). The list then had 229 items.

**REQ-FIGHT-29 and REQ-PERF-06 were approved by the owner on 2026-11-28** (DEC-096;
checklist item r5_twopoints: "Approved").

**Brought up to date a third time on 2026-11-28** with the round-5 answers DEC-093
to DEC-104. Thirteen items are new and are later than every approval: REQ-TEXT-01
to -05, REQ-KARMA-08, REQ-END-09, REQ-SAVE-08 and -09, REQ-SND-10 to -12 and
REQ-PLAT-13. Each one only carries an owner answer of that day. **The list now has
242 items.** Gaps G-09, G-10, G-11, G-13, G-17 and G-23 are closed.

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
    (DEC-045 to DEC-071 are written out in `docs/DECISION_LOG.md`, Phase 2).
  - "Checklist" = the owner's tick on `docs/approval_checklist.html`.
- **Check** names the item in `docs/PLAYTEST_CHECKLIST.md` that tests it.
  "None yet" means no test is written. Tests are a later job.
- Lines marked **"Claude's reading, not confirmed"** are not decisions.
- This file does not say how the game is built inside Godot. That is
  `docs/TECHNICAL_DESIGN.md` (a draft, not approved).

If this file and `IDEATION.md` ever differ, `IDEATION.md` is right.

---

# Part 1. The build list

## A. Profiles and start screens

**REQ-START-01.** The title page has four options: Play, How to play, Settings, Quit.
Source: Summary §7, 2026-11-21.
Check: Playtest 4; Playtest 66 (build step 2); Playtest 110 (step 9.9 of the design).

**REQ-START-02.** Settings holds music and the other sound choices: one slider for
music, one slider for sounds, and a mute button.
Source: Summary §7, 2026-11-21; Sound §1, approved 2026-11-22.
Check: Playtest 6; Playtest 66 (build step 2); Playtest 96 (build step 12); Playtest
110 (step 9.9 of the design).

**REQ-START-03.** Full screen is a check box on the title page itself, not in
Settings.
Source: Summary §7, 2026-11-22.
Check: Playtest 4; Playtest 66 (build step 2); Playtest 110 (step 9.9 of the design).

**REQ-START-04.** The title page background is an animation of the swastika dungeon.
First the full view with Siddhashila, seen straight from above, not tilted, with no
roofs. Then a walk through the whole swastika with its proper roofs. Then it loops.
Source: Summary §7, 2026-11-21.
Check: Playtest 3; Playtest 66 (build step 2); Playtest 110 (step 9.9 of the design).

**REQ-START-05.** The roofs appear while the camera tilts down. There is no pause.
Source: Summary §7, 2026-11-22 ("You should not hold. It should appear naturally
while tilting.").
Check: Playtest 3; Playtest 66 (build step 2); Playtest 110 (step 9.9 of the design).

**REQ-START-06.** The name "Karma Dungeon" sits across the top (choice A), under the
Siddhashila mark. The name and the line under it must not overlap. The page follows
title page sample v10.
Source: Summary §7, 2026-11-22, 2026-11-23; v10 approved 2026-11-25.
Check: Playtest 4; Playtest 66 (build step 2); Playtest 110 (step 9.9 of the design).

**REQ-START-07.** The line under the name reads: "Defeat the karmas · Free the Gunas ·
Attain Moksha". The menu is on the right. The credits sit on a dark strip.
Source: `DRAFTS_ROUND3.md` part 1; Checklist item title9 (v10), approved 2026-11-25.
Check: Playtest 4; Playtest 66 (build step 2); Playtest 110 (step 9.9 of the design).

**REQ-START-08.** There is no login and no code. On Play, the child selects their
existing character or makes a new one.
Source: DEC-043; owner, 2026-11-27: "Game has no login or any such concept. When they
start game, they will select their existing character."
Check: Playtest 67 (build step 2).

**REQ-START-09.** The profile screen is a scrolling row of cards with a search bar at
the top to find a player by name. It must work with 20 to 30 players.
Source: Summary §8, 2026-11-21; start screens v5 approved 2026-11-22.
Check: Playtest 11; automated (build step 1), `test_names_fame_saves.gd` (the search);
Playtest 67 (build step 2); Playtest 108 (step 9.9 of the design).

**REQ-START-10.** Removing a player needs the button held for 20 seconds.
Source: Summary §8, 2026-11-22.
Check: Playtest 12; Playtest 67 (build step 2); Playtest 108 (step 9.9 of the design).

**REQ-START-11.** A new player picks a cube colour and gives a name.
Source: start screens v5 ("cube, name"), approved 2026-11-22.
Check: Playtest 67 (build step 2).

**REQ-START-12.** The cube colours a child can pick are five: coral, mint, sky, lilac,
rose. Amber cannot be picked.
Source: Summary §18, approved 2026-11-26; owner, 2026-11-25: "Child cannot pick
amber".
Check: Playtest 13; automated (build step 1), `test_data_files.gd`; Playtest 67 (build
step 2).

**REQ-START-13.** Children share cube colours. A colour used by another child is not
marked as taken.
Source: Summary §3, Checklist 2026-11-22.
Check: Playtest 13; Playtest 67 (build step 2).

**REQ-START-14.** The child chooses kid mode or standard mode. The screen does not say
what differs between the two.
Source: Summary §8, 2026-11-21.
Check: Playtest 68 (build step 2).

**REQ-START-15.** The mode is chosen at the start of every run.
Source: Combat §10; start screens v5 approved 2026-11-22. The owner has not said this
in their own words.
Check: Playtest 68 (build step 2).

**REQ-START-16.** The starting moves screen offers only the six basic moves: Push,
Dash, Stomp (Shedding) and Jelly, Hop Away, Heal (Shielding). Each has a short preview.
Source: DEC-053, 2026-11-27: "Yes, only the six basic moves"; Combat §1.
Check: automated (build step 1), `test_lineups.gd`; Playtest 68 (build step 2).

**REQ-START-17.** The child picks two starting moves: one basic Shedding move and one
basic Shielding move.
Source: Summary §10, 2026-11-15 ("Start with one basic attack and 1 basic defense
move.").
Check: Playtest 16; automated (build step 1), `test_lineups.gd`; Playtest 68 (build
step 2).

**REQ-START-18.** The time to choose is 20 seconds in both modes. The screen shows a
countdown ring at the side. It does not show the words "You have 20 seconds to
choose".
Source: Summary §8, 2026-11-21.
Check: Playtest 16; Playtest 68 (build step 2).

**REQ-START-19.** If nothing is selected or time runs out, the starting moves are Push
and Jelly.
Source: Summary §8, 2026-11-15.
Check: Playtest 16; automated (build step 1), `test_lineups.gd`; Playtest 68 (build
step 2).

**REQ-START-20.** The game goal is shown before the game starts, with these words:
"Defeat the eight karmas that hold your soul. Each one you defeat frees a Guna. Free
all eight to attain Moksha, then rise to Siddhashila."
Source: Summary §9, 2026-11-22.
Check: automated (build step 1), `test_data_files.gd`; Playtest 68 (build step 2).

**REQ-START-21.** The goal screen shows four goals: defeat the 8 karmas, free the 8
Gunas, attain Moksha, rise to Siddhashila. Goals 3 and 4 follow the gameplay ending,
as in `game_screens_sample_v3.mp4`.
Source: Summary §9, 2026-11-22.
Check: Playtest 68 (build step 2).

**REQ-START-22.** A "Ready" screen comes before play. A child with a saved run gets
"Continue".
Source: start screens v5 ("Ready, Continue"), approved 2026-11-22.
Check: Playtest 14; Playtest 68 (build step 2).

**REQ-START-23.** A child may restart before finishing a run.
Source: Summary §8, 2026-11-17 ("Yes. Allow it").
Check: Playtest 15; Playtest 68 (build step 2).

**REQ-START-24.** The start screens are flat screens. They are not set inside the 3D
Central Hall.
Source: Summary §8, 2026-11-21.
Check: Playtest 68 (build step 2).

**REQ-START-25.** Quit: in the web version it goes back to the title page. In the
exe it closes the game.
Source: DEC-066, 2026-11-27 ("Use your suggestion").
Check: Playtest 77 (build step 2); Playtest 99 (build step 14).

**REQ-START-26.** A name has up to 12 letters. A name may hold A to Z, 0 to 9 and
space. Small letters are allowed and shown as typed. Two children may not have the
same name on one computer; two names count as the same if they differ only in
capitals. The name of a removed child who has a Hall of Fame place stays taken;
the name of a removed child with no Hall of Fame place is free again. With a
controller the name is picked from a letter board on screen.
Source: DEC-064, 2026-11-27 ("Use your suggestion"); DEC-101, 2026-11-28: "A to Z, 0
to 9 and space"; DEC-110, 2026-11-28 ("Approved"); DEC-106, 2026-11-28: "No, it
stays taken" (a removed player whose Hall of Fame place stays); DEC-114,
2026-12-05: "A removed child's name, when that child has no Hall of Fame place:
yes, the name is free again".
Check: automated (build step 1), `test_names_fame_saves.gd`.

**REQ-START-27.** If time runs out with only one starting move picked, the picked
move is kept. The missing one gets its default: Push for Shedding, Jelly for
Shielding.
Source: DEC-059, 2026-11-27 ("Use your suggestion").
Check: automated (build step 1), `test_lineups.gd`.

## B. The hall, rooms and map

**REQ-DUN-01.** The dungeon has 12 rooms: 8 combat rooms and 4 quiz and puzzle rooms.
Source: Summary §4, 2026-11-15.
Check: Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-02.** The dungeon has the shape of a swastika with four equal arms. The
shape is symmetrical. The Central Hall is at the centre.
Source: Summary §4, 2026-11-17, 2026-11-18; Central Hall named in the approved goal
screen (`DRAFTS_ROUND3.md` part 2, approved 2026-11-22).
Check: Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-03.** The four arms are North, East, South and West Arm. They are named for
karma pairs only, not for the gatis.
Source: Summary §4, 2026-11-17, 2026-11-19.
Check: Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-04.** Each arm holds two karmas: North Arm Jnanavaraniya and
Darshanavaraniya; East Arm Mohaniya and Vedaniya; South Arm Antaraya and Ayu; West
Arm Nama and Gotra.
Source: Sound §2 (list approved 2026-11-22); Puzzle §6.
Check: automated (build step 1), `test_data_files.gd`; Playtest 69 (build step 2);
Playtest 103 (step 9.9 of the design).

**REQ-DUN-05.** The four quiz and puzzle rooms stand at the four dots of the
swastika. They are named by corner: North-East, South-East, South-West and
North-West Quiz Room.
Source: Summary §4, 2026-11-19.
Check: automated (build step 1), `test_data_files.gd`; Playtest 69 (build step 2);
Playtest 103 (step 9.9 of the design).

**REQ-DUN-06.** Room 1 is the North-East room, Room 2 the South-East, Room 3 the
South-West, Room 4 the North-West.
Source: Puzzle §6 ("In the samples"). Claude's reading, not confirmed: the game keeps
this order.
Check: automated (build step 1), `test_data_files.gd`; Playtest 69 (build step 2);
Playtest 103 (step 9.9 of the design).

**REQ-DUN-07.** Each combat room is named after its karma. A combat room can be
entered both from the arm's bent end and across a bridge.
Source: Summary §4, 2026-11-19.
Check: Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-08.** The rooms sit inside the swastika shape, not outside it.
Source: Summary §4, 2026-11-18. Claude's reading, not confirmed: inside the bend of
each arm.
Check: Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-09.** The arms and the rooms have roofs.
Source: Summary §4, 2026-11-19.
Check: Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-10.** Siddhashila is to the north. Its crescent faces away from the
swastika.
Source: Summary §4, 2026-11-18, 2026-11-19.
Check: Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-11.** Each karma has a lamp on its arm. The lamp has the karma's colour and
its top has the karma's headgear. The lamp lights when that karma is defeated.
Source: Summary §4, 2026-11-18, 2026-11-19. Where exactly each lamp stands is Claude's
reading, not confirmed.
Check: Playtest 28; Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-12.** The dungeon is large enough that every bridge is as long as the one
in the bridge sample.
Source: Summary §4, 2026-11-19. The sizes are Claude's.
Check: Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-13.** In the walking view the camera is close behind the cube.
Source: Summary §6, 2026-11-19.
Check: Playtest 69 (build step 2).

**REQ-DUN-14.** A fight, a puzzle, a quiz and a bridge crossing each switch to their
own view.
Source: Summary §6, 2026-11-19.
Check: Playtest 70, 71, 73 (build step 2).

**REQ-DUN-15.** A puzzle and a fight each fade from the dungeon into their own world,
and fade back with the cube on the same spot.
Source: Summary §6, 2026-11-19, 2026-11-20.
Check: Playtest 73 (build step 2).

**REQ-DUN-16.** A quiz, a puzzle and a fight each start when the child presses Enter
at a marked spot. The quiz is a panel over the room.
Source: Summary §6, 2026-11-20 ("I approve handoff and quiz"). **Claude's reading,
not confirmed.**
Check: Playtest 70, 73 (build step 2).

**REQ-DUN-17.** A small map is shown at the side with the cube's position. It shows
which way is north. Rooms and doors have names.
Source: Summary §6, 2026-11-19.
Check: Playtest 27; Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-18.** The small map is about 16% of the screen width and 31% of its
height. It has no legend.
Source: Summary §6, Checklist 2026-11-22.
Check: Playtest 69 (build step 2); Playtest 103 (step 9.9 of the design).

**REQ-DUN-19.** On the map a combat room has a bright red dot while its karma is
active, and a faded red dot once it is defeated. Quiz and puzzle rooms are green.
Source: Summary §6, 2026-11-19.
Check: Playtest 27; automated (build step 1), `test_run_and_scoring.gd`; Playtest 103
(step 9.9 of the design).

**REQ-DUN-20.** On the map a quiz room's light dims one stage for each move won
there. Rooms 2 and 4 dim in 4 stages. Rooms 1 and 3 dim in 3 stages.
Source: Summary §6 and §18; owner, 2026-11-25: "4 moves in a dot room should dim
light in 4 stages and 3 moves dot room will dim the light in 3 stages."
Check: Playtest 27; automated (build step 1), `test_run_and_scoring.gd`.

**REQ-DUN-21.** For the dimming, a move already held when the child enters counts as
won for that room.
Source: DEC-052, 2026-11-27: "Counts as won".
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-DUN-22.** A button opens a full-size map with the legend: M on the keyboard,
Back on a controller.
Source: Summary §2, Checklist 2026-11-22.
Check: Playtest 8, 10; Playtest 75 (build step 2).

**REQ-DUN-23.** The map is hidden during a fight, a quiz and a puzzle.
Source: Combat §12; Puzzle §6; in the hand-off sample approved 2026-11-20.
Claude's reading, not confirmed.
Check: Playtest 75 (build step 2).

**REQ-DUN-24.** The puzzle floor may be bigger than the quiz room it belongs to.
Source: Summary §12, 2026-11-25: "I am fine with it."
Check: Playtest 90 (build step 9).

**REQ-DUN-25.** If a move won in a room is later lost, that room's light on the map
stays dimmed. It does not go back a stage.
Source: DEC-060, 2026-11-27: "Light stays dimmed".
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-DUN-26.** Speeds and sizes (walking and running speed, bridge swing, room
sizes, sweets rhythm, sand timer, pad fill time) start from the numbers in the
approved video. They are tuned after the owner's own test.
Source: DEC-068, 2026-11-27 ("Use your suggestion").
Check: Playtest 82 (build step 4).

## C. Rope bridges

**REQ-BRIDGE-01.** There are 12 rope bridges. Each quiz and puzzle room has three.
Source: Summary §5, 2026-11-19 ("It should be 12 bridges.").
Check: Playtest 104 (step 9.9 of the design).

**REQ-BRIDGE-02.** A room's three bridges go to the two combat rooms of its own arm,
and to the other arm that borders the same corner. Example: the Nama and Gotra room
bridges to the North Arm.
Source: Summary §5, 2026-11-19 ("Yes, correct arm").
Check: Playtest 104 (step 9.9 of the design).

**REQ-BRIDGE-03.** A bridge swings. The lean grows with the cube's speed and settles
when the cube stands still. Past a limit the bridge flips and the cube falls.
Source: Summary §5, 2026-11-19 ("Yes. Swing looks good."). The exact numbers are
Claude's and can change.
Check: Playtest 26; automated (build step 9), `test_bridge.gd`; Playtest 104 (step 9.9
of the design).

**REQ-BRIDGE-04.** A fall puts the cube back at the end of the bridge it started
from.
Source: Summary §5, 2026-11-19.
Check: Playtest 26; Playtest 104 (step 9.9 of the design).

**REQ-BRIDGE-05.** A flip is quick and soft. The cube drops out of sight and pops
back.
Source: Summary §5, 2026-11-19 (the owner repeated Claude's suggestion back; Claude
reads this as agreement).
Check: Playtest 104 (step 9.9 of the design).

**REQ-BRIDGE-06.** Each bridge is short: about three to four seconds to cross
carefully.
Source: Summary §5, 2026-11-19 (same note as REQ-BRIDGE-05).
Check: automated (build step 9), `test_bridge.gd`; Playtest 104 (step 9.9 of the
design).

**REQ-BRIDGE-07.** Kid mode: the swing is easy and very rarely makes the cube fall.
Source: Summary §5, 2026-11-19.
Check: Playtest 26; automated (build step 9), `test_bridge.gd`; Playtest 104 (step 9.9
of the design).

**REQ-BRIDGE-08.** Standard mode: the swing is tough, with gusts of wind. Gusts are in
standard mode only.
Source: Summary §5, 2026-11-19: "It is okay, for standard model to be hard."
Check: automated (build step 9), `test_bridge.gd`; Playtest 104 (step 9.9 of the
design).

**REQ-BRIDGE-09.** The view changes by itself to the side view when the cube steps on
a bridge. The camera angle and distance, the bridge length and the lean bar match the
original bridge sample.
Source: Summary §5, 2026-11-19; side view approved 2026-11-25.
Check: Playtest 26; Playtest 104 (step 9.9 of the design).

**REQ-BRIDGE-10.** A bridge gives bonus points once, and only if the child's first
attempt at that bridge succeeds. (Points: REQ-SCORE-04, REQ-SCORE-05.)
Source: Summary §5, 2026-11-19: "bridge bonus if it clears in first attempt
successfully else no bonus".
Check: automated, `test_run_and_scoring.gd`; Playtest 104 (step 9.9 of the design).

## D. Quiz rooms

**REQ-QUIZ-01.** Each of the four rooms has one quiz with one question and four
choices.
Source: Summary §12, 2026-11-15, 2026-11-16 ("One question per quiz.").
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-QUIZ-02.** Two choices are right and each gives a move. One choice has no
effect. One choice is wrong and strips the child of one random move.
Source: Summary §12, 2026-11-15.
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-QUIZ-03.** Which right choice gives which move:

| Room | Right choice about | Gives |
|---|---|---|
| 1 | Jnanavaraniya | Anchor |
| 1 | Darshanavaraniya | Big Press |
| 2 | Mohaniya | Fog |
| 2 | Vedaniya | Rock |
| 3 | Antaraya | Hot and Cold |
| 3 | Ayu | Cover |
| 4 | Nama | Shape-Shift |
| 4 | Gotra | Sticky |

Source: Summary §12, Checklist 2026-11-25; stands again by DEC-071, 2026-11-27.
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-QUIZ-04.** The quiz closes after every answer. A right choice: the quiz closes
and shows the move gained. The wrong choice: the quiz shows it is wrong, closes, and
shows the move lost. To answer again the child opens the quiz again.
Source: Summary §12 and §18; owner, 2026-11-25: "Quiz should close after every
response of child."
Check: Playtest 22; Playtest 70 (build step 2).

**REQ-QUIZ-05.** The wrong choice can strip any move, including a starting move and a
Guna-boosted move.
Source: Summary §12, 2026-11-16.
Check: automated (build step 1), `test_lineups.gd`.

**REQ-QUIZ-06.** A move the child already holds gives nothing more.
Source: Summary §12, 2026-11-16.
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-QUIZ-07.** The child can return to a quiz as many times as they want.
Source: Summary §12, 2026-11-16.
Check: Playtest 107 (step 9.9 of the design).

**REQ-QUIZ-08.** Kid mode: no choice names a karma. After a right choice the game
shows the name, for example "This is Jnanavaraniya karma."
Source: Summary §12, 2026-11-18; Puzzle §4.
Check: Playtest 25; automated (build step 1), `test_run_and_scoring.gd`.

**REQ-QUIZ-09.** Standard mode: all four choices name a karma, with four different
names. The wrong choice uses a fourth karma's name.
Source: Summary §12, 2026-11-18.
Check: Playtest 25; automated (build step 1), `test_run_and_scoring.gd`.

**REQ-QUIZ-10.** The questions and choices, in both modes, are the ones written in
Puzzle §4. The Room 3 question is the owner's own: "A cube is on a train ride. It
wants to run and play, but it has to stay in its seat."
Source: Summary §12, 2026-11-18, 2026-11-19 ("Teacher check passed."); DEC-103,
2026-11-28: "Approve as written" (the Room 1 and Room 2 questions and all answer
choices in both modes).
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-QUIZ-11.** Kid mode uses easier quiz language. The kid-mode quiz read aloud is
**not in the first version (DEC-075)**. The spoken lines can be added later as
recorded files.
Source: Summary §12, 2026-11-16; Summary §17, 2026-11-22 ("Both"); DEC-075,
2026-11-28: "No speech in the first version". See Part 3. Check: Playtest 43.

**REQ-QUIZ-12.** The kid-mode quiz gets no extra hint.
Source: DEC-050, 2026-11-27: "No extra hint".
Check: Playtest 107 (step 9.9 of the design).

## E. Puzzle rooms

**REQ-PUZ-01.** Each of the four rooms has one puzzle: Room 1 Covered Lamps, Room 2
Rolling Sweets, Room 3 Closing Gates, Room 4 Quiet Pad. Room 4 has two ways: Quiet
Pad and Clear Lane.
Source: Summary §12, Checklist 2026-11-22; DEC-055, DEC-056, 2026-11-27.
Check: Playtest 83, 84, 85, 86, 87, 88, 89 (build step 9).

**REQ-PUZ-02.** Every puzzle is solved by walking and bumping only. Moves do nothing
inside a puzzle room. A cube with no moves can solve it.
Source: Summary §12, 2026-11-18: "I accept no moves inside puzzle room".
Check: automated (build step 9), `test_puzzles.gd`; Playtest 83 (build step 9).

**REQ-PUZ-03.** Failing a puzzle has no penalty. The room resets and the child tries
again.
Source: Summary §12, 2026-11-16 ("no penalty"); Puzzle §3.
Check: automated (build step 9), `test_puzzles.gd`; Playtest 85, 87 (build step 9).

**REQ-PUZ-04.** One visit solves the puzzle one way. Then the puzzle closes and the
cube is back in the quiz room. The cube may enter again to solve it the same way or
the other way.
Source: Summary §12 and §18; owner, 2026-11-25: "After solving one puzzle, close
puzzle room and come back to dot room."
Check: Playtest 23; Playtest 90 (build step 9).

**REQ-PUZ-05.** The moves the puzzles give:

| Puzzle | Gives |
|---|---|
| Covered Lamps | Push, by either way |
| Rolling Sweets | Lanes way: Hop Away. Buttons way: Heal |
| Closing Gates | Stomp |
| Room 4 | Quiet Pad way: Jelly. Clear Lane way: Dash |

Source: Summary §12, Checklist Round 3, 2026-11-22; Room 4's two ways by DEC-055 and
DEC-056, 2026-11-27; the table stands again by DEC-071.
Check: automated (build step 1), `test_run_and_scoring.gd`; Playtest 83, 84, 85, 86,
87, 88, 89 (build step 9).

**REQ-PUZ-06.** No single solve of a puzzle gives two moves. Every way through a
puzzle gives one move.
Source: DEC-049, 2026-11-27: "No single solve can give two moves."; DEC-055.
Check: automated (build step 1), `test_run_and_scoring.gd`; Playtest 90 (build step
9).

**REQ-PUZ-07.** A move the child already holds gives nothing more. The child can
return to a puzzle as many times as they want.
Source: Summary §12, 2026-11-16.
Check: Playtest 90 (build step 9).

**REQ-PUZ-08.** Covered Lamps. The room is dim. Three lamps are hidden under crates
on a floor of squares. Walking into a crate slides it one square; it cannot slide
into a wall or another crate. Way 1: slide all three crates off their lamps. Way 2:
find the path to the lever at the back, which lifts every crate.
Source: Puzzle §3; sample approved 2026-11-22.
Check: automated (build step 9), `test_puzzles.gd`; Playtest 83, 84 (build step 9).

**REQ-PUZ-09.** Rolling Sweets. Sweets roll across the room in lanes in a steady
rhythm. A cube that touches a sweet goes back to the door it came in by. Lanes way:
reach the far door without touching a sweet. Buttons way: step on three floor buttons
in the order shown by pictures on the wall, which closes the chute.
Source: Puzzle §3; sample approved 2026-11-22.
Check: automated (build step 9), `test_puzzles.gd`; Playtest 85, 86 (build step 9).

**REQ-PUZ-10.** Rolling Sweets has one room design. The three buttons, the wall sign
and the far door are always present.
Source: Summary §12, 2026-11-18.
Check: Playtest 85, 86 (build step 9).

**REQ-PUZ-11.** Closing Gates. Three gates in a row and a sand timer. Each gate shuts
when its share of sand is gone. Soft sand slows the cube; firm squares are faster. On
a miss the gate shuts, the timer turns over, the gates open, and the child tries
again.
Source: Puzzle §3; sample approved 2026-11-22.
Check: automated (build step 9), `test_puzzles.gd`; Playtest 87 (build step 9).

**REQ-PUZ-12.** Room 4, way 1, Quiet Pad (gives Jelly only). A glowing pad in the
middle; shapes go round it in a pack until the cube stands on the pad. The pad fills
with light only while the cube stands on it and the child presses nothing. Any press
drains the light. The far pad and the lane of way 2 are visible in the room.
Source: Puzzle §3, sample approved 2026-11-22; DEC-056, 2026-11-27 (way 1:
Approved).
Check: automated (build step 9), `test_puzzles.gd`; Playtest 88 (build step 9).

**REQ-PUZ-15.** On the Quiet Pad any key, button, stick move or mouse click counts
as a press.
Source: DEC-063, 2026-11-27 ("Use your suggestion").
Check: automated (build step 9), `test_puzzles.gd`; Playtest 88 (build step 9).

**REQ-PUZ-16.** Room 4, way 2, Clear Lane (gives Dash). A second pad stands on the
far wall. The shapes go round in a pack. When they are away the lane is safe, and the
child walks straight across to the far pad.
Source: DEC-055 ("I accept your suggestion and create sample video for approval");
DEC-056, 2026-11-27 (way 2: Approved). Sample:
`prototypes/room4_two_ways_sample.mp4`.
Check: automated (build step 9), `test_puzzles.gd`; Playtest 89 (build step 9).

**REQ-PUZ-17.** In Clear Lane a bump from a shape sends the cube back to the door.
Nothing is lost.
Source: DEC-056, 2026-11-27 (Checklist item r4_way2, Approved).
Check: automated (build step 9), `test_puzzles.gd`; Playtest 89 (build step 9).

**REQ-PUZ-18.** The lane turns green when it is safe, in both modes. The time the
lane stays open is the same in both modes.
Source: DEC-056, 2026-11-27: "Green lane in both modes"; "Same in both modes".
Check: automated (build step 9), `test_puzzles.gd`; Playtest 89 (build step 9).

**REQ-PUZ-13.** Kid mode has puzzle hints. A hint shows in a small panel after the
child has been in the room 30 seconds without solving it, and again after each failed
try. Standard mode has no hints.
Source: Summary §12, 2026-11-16; Puzzle §5, wording approved 2026-11-22.
Check: Playtest 25; Playtest 91 (build step 9).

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
both modes", since no change was asked).
Check: Playtest 91 (build step 9).

## F. Moves and energy

**REQ-MOVE-01.** There are 14 moves in two groups, called "Shedding moves" and
"Shielding moves".
Source: Summary §10, 2026-11-23 ("I like the change in name. Shedding and Shielding
moves.").
Check: automated (build step 1), `test_data_files.gd`.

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

Source: Combat §3; combat design approved 2026-11-22.
Check: automated (build step 1), `test_data_files.gd`.

**REQ-MOVE-03.** The child can hold all 14 moves. There is no cap.
Source: Summary §10, 2026-11-18: "Remove old cap of 8 permanently."
Check: Playtest 109 (step 9.9 of the design).

**REQ-MOVE-04.** All 14 moves are won in the four quiz and puzzle rooms, each once:

| Room | Quiz gives | Puzzle gives |
|---|---|---|
| 1 | Anchor, Big Press | Push |
| 2 | Fog, Rock | Hop Away, Heal |
| 3 | Hot and Cold, Cover | Stomp |
| 4 | Shape-Shift, Sticky | Jelly, Dash |

Source: Summary §12, 2026-11-22 ("Each puzzle and quiz rooms give those moves which
are relevant to defeat the karma rooms connected to it."); DEC-071, 2026-11-27: "Move
back to old table. I am fine with skewed winning chances". History: a different
table was approved as DEC-070 on 2026-11-27 and withdrawn the same day by DEC-071.
The uneven win chances the owner accepted are in `DECISION_LOG.md` (risk R-11) and
`tools/fight_sim/`; they come from a model and are not rules.
Check: automated (build step 1), `test_data_files.gd`.

**REQ-MOVE-05.** When the child wins a move they do not hold, a "New move" card shows
the cube doing the move once, the move's name, whether it is Shedding or Shielding,
and one line on what it does, then a button to carry on.
Source: Summary §12, 2026-11-21; card approved 2026-11-25.
Check: Playtest 24; Playtest 70 (build step 2).

**REQ-MOVE-06.** A move already held, won again, shows no card.
Source: Summary §12, 2026-11-21.
Check: Playtest 24; Playtest 70 (build step 2).

**REQ-MOVE-07.** Heal restores 3 energy and gives no protection.
Source: Combat §3; combat design approved 2026-11-22.
Check: automated (build step 1), `test_data_files.gd`, `test_fight_rules.gd`.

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
Check: automated (build step 1), `test_data_files.gd` (cell by cell),
`test_sim_fights.gd`.

**REQ-MOVE-09.** Only the eight special moves can be boosted. The six basic moves,
Heal included, never are.
Source: Summary §10, 2026-11-18: "No heal boost as no karma offers it. Only those can
be boosted which you get after karma defeat".
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-MOVE-10.** A boosted Shedding move sheds 2 more energy whenever it sheds any. A
boosted Shielding move blocks 2 more energy than the table shows.
Source: Combat §4; combat design approved 2026-11-22.
Check: automated (build step 1), `test_fight_rules.gd` (cell by cell).

**REQ-MOVE-11.** Boosted Shedding move against boosted Shielding move: block first.
Take 2 off the table number. If nothing is left the move sheds 0. If something is
left, add 2. So a table 2 becomes 0 and a table 3 becomes 3.
Source: Summary §10, 2026-11-18: "Block first"; Combat §4.
Check: automated (build step 1), `test_fight_rules.gd` (every cell).

**REQ-MOVE-12.** A boosted move takes the Guna's name, with the old name small
underneath. Boosted Cover is "Anant Gyan" with "Cover" small underneath.
Source: Summary §10, Checklist 2026-11-22.
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-MOVE-13.** A boosted move takes the Guna's glow: the same colour as that
Guna's light (REQ-KARMA-08).
Source: Summary §10, 2026-11-19; DEC-099, 2026-11-28.
Check: automated (build step 1), `test_fight_rules.gd`.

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
good now") are approved.
Check: Playtest 105 (step 9.9 of the design).

**REQ-MOVE-15.** Rock and Anchor must be easy to tell apart by colour. The Rock colour
stays as it is.
Source: Summary §11, 2026-11-23 ("Rock colour is fine"); Combat §3.
Check: Playtest 105 (step 9.9 of the design).

**REQ-MOVE-16.** Standard mode only: after a lost fight the child loses one random
move, but only if they still hold at least 4 moves afterwards (so only when they hold
5 or more). The move lost is never the last Shedding move.
Source: Summary §10, 2026-11-18.
Check: Playtest 21; automated (build step 1), `test_lineups.gd`,
`test_run_and_scoring.gd`.

**REQ-MOVE-17.** Kid mode: a lost fight costs nothing. In both modes a tie costs
nothing.
Source: Summary §10, 2026-11-18 ("Tie costs nothing").
Check: Playtest 21; automated (build step 1), `test_lineups.gd`,
`test_run_and_scoring.gd`.

**REQ-MOVE-18.** A lost move can be won back in its room.
Source: DEC-048, 2026-11-27: "Yes, in its room".
Check: automated, `test_run_and_scoring.gd` (step 9.9 of the design).

## G. Fights

**REQ-FIGHT-01.** Fights are turn based. A fight is 4 rounds. Each cube brings 4
moves. A move is used once in a fight.
Source: Summary §10, 2026-11-15.
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-FIGHT-02.** Each cube starts a fight with 6 energy.
Source: Summary §10, 2026-11-15 ("6 energy is fine").
Check: automated (build step 1), `test_sim_fights.gd` (every worked fight starts at
6).

**REQ-FIGHT-03.** Moves are chosen blind: both cubes pick at the same time, then both
are shown. Both sides can see all the moves remaining on both sides.
Source: Summary §10, 2026-11-15 ("We go with blind guess.").
Check: Playtest 62 (no automated test: the blind pick is seen on screen).

**REQ-FIGHT-04.** A line-up has at least 1 Shedding move and up to 3 Shielding moves.
This holds for the child and for the karma.
Source: Summary §10, 2026-11-15.
Check: automated (build step 1), `test_lineups.gd`.

**REQ-FIGHT-05.** Shedding move against Shielding move: the Shedding move sheds the
energy in the table (REQ-MOVE-08).
Source: Combat §2, approved 2026-11-22.
Check: automated (build step 1), `test_fight_rules.gd`, `test_sim_fights.gd`.

**REQ-FIGHT-06.** Shedding move against Shedding move: both cubes lose the full "no
shield" energy.
Source: Combat §2, approved 2026-11-22.
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-FIGHT-07.** Shielding move against Shielding move: nothing happens. Heal still
heals.
Source: Combat §2, approved 2026-11-22.
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-FIGHT-08.** Heal is applied before that round's energy loss. It cannot raise
energy above 6.
Source: Combat §2. It came with the combat design approved 2026-11-22; the owner has
never stated it separately.
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-FIGHT-09.** A cube at 0 energy is defeated. Both cubes reaching 0 in the same
round is a tie.
Source: Combat §2 (the tie part: same note as REQ-FIGHT-08).
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-FIGHT-10.** If all moves are used and nobody is at 0, the cube with more energy
wins.
Source: Summary §10, 2026-11-15: "More energy wins".
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-FIGHT-11.** On a tie the child chooses: restart the match or exit the room.
Source: Summary §10, 2026-11-15: "either restart the match or exit room."
Check: Playtest 106 (step 9.9 of the design).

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

Source: Summary §10, 2026-11-15; Combat §5, approved 2026-11-22.
Check: automated (build step 1), `test_data_files.gd`, `test_lineups.gd`.

**REQ-FIGHT-13.** A karma's own signature move is boosted when the karma uses it.
Source: Summary §10, 2026-11-18.
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-FIGHT-14.** Karmas do not get stronger as the child collects Gunas.
Source: Summary §10, 2026-11-15 ("No.").
Check: automated (build step 1), `test_lineups.gd`.

**REQ-FIGHT-15.** A child with no Shedding move cannot enter a combat room. The game
says why.
Source: Summary §10, 2026-11-16.
Check: Playtest 17; automated (build step 1), `test_lineups.gd`.

**REQ-FIGHT-16.** Before a fight, if the child holds more than 4 moves, a pop-up lets
them choose 4. With 4 moves or fewer there is no pop-up and the cube fights with all
it has.
Source: Summary §10, 2026-11-21.
Check: Playtest 18; automated (build step 1), `test_lineups.gd`.

**REQ-FIGHT-17.** In the pop-up at least 1 Shedding move must be chosen. The last
fight's moves are shown already chosen at the bottom. The child can tap a move to
take it out or put it in.
Source: Summary §10, 2026-11-21; Combat §1; sample approved 2026-11-22.
Check: Playtest 18; automated (build step 1), `test_lineups.gd`,
`test_run_and_scoring.gd`.

**REQ-FIGHT-18.** The pop-up has a 20-second countdown ring. When time runs out the
last fight's 4 moves are used.
Source: Summary §10, 2026-11-21, Checklist 2026-11-22.
Check: Playtest 18; automated (build step 1), `test_lineups.gd`.

**REQ-FIGHT-19.** If time runs out and there is no full last line-up, the empty
places are filled with the first moves the child holds, keeping at least one Shedding
move.
Source: DEC-045, 2026-11-27: "Use your suggestion".
Check: automated (build step 1), `test_lineups.gd`.

**REQ-FIGHT-20.** Time spent in the pop-up counts on the combat clock.
Source: DEC-046, 2026-11-27: "Pop-up time counts".
Check: Playtest 106 (step 9.9 of the design).

**REQ-FIGHT-21.** A fight is shown in a side view, with the two cubes facing each
other. The side view is where the camera rests. It may move a little during a move.
Source: Summary §18, approved 2026-11-26; owner, 2026-11-25: "cube should look each
other. Camera should not be corner but proper side view."; DEC-067, 2026-11-27
("Use your suggestion").
Check: Playtest 19; Playtest 73 (build step 2).

**REQ-FIGHT-22.** The fight screen shows both sides' four moves as buttons (red for
Shedding, green for Shielding), the round number, the combat clock, energy dots, and
a caption each round.
Source: Checklist item final_fights; owner, 2026-11-25: "Fight is fine but not the
camera and cube position"; fights approved 2026-11-26. Claude's reading, not
confirmed: "Fight is fine" covers these parts.
Check: Playtest 73 (build step 2).

**REQ-FIGHT-23.** When a karma cube loses energy it does not wince. Its karma falls
away like dust. It keeps its size and its calm face.
Source: Summary §10, 2026-11-23: "I recommend do not make it smaller"; Combat §2.
Check: Playtest 20; Playtest 106 (step 9.9 of the design).

**REQ-FIGHT-24.** A defeated karma cube becomes dust and its Guna is freed.
Source: Summary §3, 2026-11-23: "I accept for defeated karma to become dust."
Check: Playtest 20; Playtest 106 (step 9.9 of the design).

**REQ-FIGHT-25.** A defeated karma stays defeated for that run. It cannot be fought
again.
Source: DEC-047, 2026-11-27: "No, it stays defeated".
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-FIGHT-26.** In a round after the child's moves have run out, the child's cube
does nothing and the karma still plays its move.
Source: DEC-057, 2026-11-27 ("Use your suggestion").
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-FIGHT-27.** After a lost or tied fight the karma picks three new random moves
for the next try. It always keeps its signature move.
Source: DEC-061, 2026-11-27: "New random moves each try"; Summary §10, 2026-11-15.
Check: automated (build step 1), `test_lineups.gd`.

**REQ-FIGHT-28.** A fight left in the middle (the game is closed during the fight):
in standard mode it counts as lost. In kid mode it costs nothing. A power cut or a
browser crash during a fight counts the same in standard mode. The time of a fight
that was left counts on the combat clock up to the last finished round. Closing the
game during the choose-4 pop-up is not leaving a fight: nothing is lost.
Source: DEC-080, 2026-11-28 ("Use your suggestion"); DEC-087, 2026-11-28
("Accepted"); DEC-101, 2026-11-28: "Yes, up to the last finished round"; "No,
nothing is lost". Claude's reading, not confirmed: "counts as lost" brings the cost
of a lost fight in REQ-MOVE-16, and the karma takes new random moves for the next
try (REQ-FIGHT-27). On coming back the child sees nothing, in either mode: DEC-105,
2026-11-28, "Nothing in either mode". The pop-up time of a visit closed during the
choose-4 pop-up is not counted: DEC-110, 2026-11-28.
Check: Playtest 39; automated (build step 1), `test_run_and_scoring.gd`.

**REQ-FIGHT-29.** Esc inside a fight: in standard mode the "Stop for now?" box warns
"This fight will count as lost." before the child confirms. In kid mode there is no
warning and nothing is lost. The combat clock stops while the box is open.
Source: DEC-086, 2026-11-28 ("Use your suggestion"); approved DEC-096; DEC-095,
2026-11-28: "Clock stops while the box is open". Check: Playtest 44, 46.

## H. Karma and Guna

**REQ-KARMA-01.** The player and the karmas are cute cubes, not humans. A Guna is a
small light (REQ-KARMA-08).
Source: Summary §3, 2026-11-15 (the owner then spoke of cubes for all three);
DEC-099, 2026-11-28: "A small light". The newer answer wins for the Gunas.
Check: Playtest 106 (step 9.9 of the design).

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
colour codes are from the samples and can be tuned (Combat §5).
Check: automated (build step 1), `test_data_files.gd`.

**REQ-KARMA-03.** The dark karma cubes have a light outline and a light face so they
stay visible.
Source: `DRAFTS_ROUND3.md` part 2, approved 2026-11-22; Combat §5.
Check: Playtest 106 (step 9.9 of the design).

**REQ-KARMA-04.** Each karma has its own headgear: Jnanavaraniya cloth over the eyes,
Darshanavaraniya gatekeeper, Mohaniya wine, Vedaniya honey-coated sword, Antaraya
treasurer, Ayu shackles, Nama painter, Gotra potter.
Source: Summary §3, 2026-11-19 (each karma has its own headgear). The eight designs
are Claude's and have not been approved one by one (Combat §5).
Check: Playtest 106 (step 9.9 of the design).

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

Source: Combat §5; owner, 2026-11-17: "Guna names approved."
Check: automated (build step 1), `test_data_files.gd`.

**REQ-KARMA-06.** A freed Guna becomes the child's companion and follows the cube.
Gunas do not fight.
Source: Summary §10, 2026-11-15; Sound §3 (`guna_freed`, list approved 2026-11-22).
Check: Playtest 106 (step 9.9 of the design).

**REQ-KARMA-07.** A Guna boosts the child's copy of its karma's signature move. A
child can hold several boosted moves.
Source: Summary §10, 2026-11-15.
Check: automated (build step 1), `test_fight_rules.gd`.

**REQ-KARMA-08.** A Guna is a small glowing light in its karma's colour. The four
dark ones (Anant Gyan, Anant Darshan, Samyaktva, Anant Virya) have a pale halo so
they can be seen; the other four have a halo of the same colour.
Source: DEC-099, 2026-11-28: "Approved"; "A small light"; "Its karma's colour"
(`DRAFTS_ROUND5.md` part 2). Check: Playtest 52.

## I. Kevalgyan

**REQ-KEV-01.** Kevalgyan happens only if the first four karmas defeated in a run are
Jnanavaraniya, Darshanavaraniya, Mohaniya and Antaraya, in any order.
Source: Summary §13, 2026-11-19: "You get kevalgyan bonus only if first four defeated
karmas are those which lead to kevalgyan."
Check: Playtest 29; automated (build step 1), `test_run_and_scoring.gd`,
`test_whole_run.gd`.

**REQ-KEV-02.** Otherwise that run has no Kevalgyan message, no bonus and no glow.
Source: Summary §13, 2026-11-19.
Check: Playtest 29; automated (build step 1), `test_run_and_scoring.gd`,
`test_whole_run.gd`.

**REQ-KEV-03.** At Kevalgyan a message is shown and the cube glows.
Source: Summary §13, 2026-11-17, 2026-11-19.
Check: Playtest 29; Playtest 109 (step 9.9 of the design).

**REQ-KEV-04.** After Kevalgyan the cube moves 20 percent faster everywhere, rope
bridges included.
Source: Summary §13, 2026-11-19 ("I think apply everywhere.").
Check: automated (build step 9), `test_bridge.gd`; Playtest 109 (step 9.9 of the
design).

**REQ-KEV-05.** After Kevalgyan only the bridge bonus is 50 percent larger.
Source: Summary §13, 2026-11-19: "I meant bridge bonuses only."
Check: automated, `test_run_and_scoring.gd`; Playtest 104 (step 9.9 of the design).

**REQ-KEV-06.** Kid mode shows a gold star on the lamps of those four karmas.
Standard mode shows no hint.
Source: Summary §13, 2026-11-19, Checklist 2026-11-22.
Check: Playtest 29; Playtest 69 (build step 2).

**REQ-KEV-07.** Kid mode, on entering the hall the first time, shows: "See the four
lamps with a star? Free those Gunas first to reach Kevalgyan."
Source: Combat §9; `DRAFTS_ROUND2.md` part 5, wording approved 2026-11-22.
Check: Playtest 69 (build step 2).

## J. Scoring

**REQ-SCORE-01.** Each karma defeated: 100 points.
Source: Summary §15, 2026-11-19 ("I accept your score proposal").
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-SCORE-02.** Each right quiz answer: 25 points.
Source: Summary §15, 2026-11-19.
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-SCORE-03.** Puzzles: 50 points for each move a puzzle gives.
Source: DEC-051, 2026-11-27: "50 for each move".
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-SCORE-12.** Each move scores once in a run. A puzzle way or a right quiz
answer whose move the child already holds gives no points again. Covered Lamps
solved the second way gives no more points. A starting move gives no points in its
room while the child holds it; a starting move that was lost and is then won in its
room scores 50, once.
Source: DEC-058, 2026-11-27: "Each move scores once"; DEC-101, 2026-11-28: "Yes,
once".
Check: automated (build step 1), `test_run_and_scoring.gd`, `test_whole_run.gd`.

**REQ-SCORE-04.** Each rope bridge crossed on the first attempt: 10 points in kid
mode, 20 in standard mode.
Source: Summary §15, 2026-11-19 ("In standard model, the score for bridge is 2
times.").
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-SCORE-05.** The same bridge bonus after Kevalgyan: 15 in kid mode, 30 in
standard mode.
Source: Summary §13, 2026-11-19; Combat §11.
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-SCORE-06.** Kevalgyan: 200 points. Moksha: 300 points.
Source: Summary §15, 2026-11-19.
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-SCORE-07.** Time bonus: 600 minus the combat seconds, never below 0.
Source: Summary §15, 2026-11-19.
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-SCORE-08.** Points are never taken away. Each item scores once per run.
Source: Summary §15, 2026-11-19.
Check: automated (build step 1), `test_run_and_scoring.gd`.

**REQ-SCORE-09.** The clock counts combat time: the time taken to defeat all 8
karmas. Time in lost and tied fights counts. Time in the pre-fight pop-up counts.
Source: Summary §15, 2026-11-17: "It counts combat time."; DEC-046, 2026-11-27.
Check: Playtest 109 (step 9.9 of the design).

**REQ-SCORE-10.** Time in the hall, arms, bridges, quizzes and puzzles is not
counted.
Source: Combat §11. **Claude's reading, not confirmed.**
Check: Playtest 109 (step 9.9 of the design).

**REQ-SCORE-11.** The profile stores the latest result and the best result. Best
score and best time are kept separately for kid mode and standard mode.
Source: Summary §15, 2026-11-17, 2026-11-19.
Check: automated (build step 1), `test_names_fame_saves.gd`.

## K. Ending, end page and Hall of Fame

**REQ-END-01.** There is no final boss.
Source: Summary §14, 2026-11-17.
Check: Playtest 30; Playtest 109 (step 9.9 of the design).

**REQ-END-02.** At the end all eight Gunas merge into the player cube. It shines
bright, its outer shell breaks apart and the soul is released.
Source: Summary §14, 2026-11-17.
Check: Playtest 30; Playtest 109 (step 9.9 of the design).

**REQ-END-03.** The soul then rises from the Central Hall, north past the three dots,
and rests at Siddhashila in the crescent.
Source: Summary §14, Checklist Round 3, 2026-11-22; `DRAFTS_ROUND3.md` part 2.
Check: Playtest 30; Playtest 109 (step 9.9 of the design).

**REQ-END-04.** An end of game page follows. It shows Moksha, all eight lamps lit,
the score counted up line by line, the combat time, and "New best score!" when it is
one.
Source: Summary §14, Checklist 2026-11-22.
Check: Playtest 31; Playtest 109 (step 9.9 of the design).

**REQ-END-05.** A Hall of Fame page follows. It shows the top ten for kid mode and
the top ten for standard mode. The new score is marked.
Source: Summary §14, Checklist 2026-11-22.
Check: Playtest 31; automated (build step 1), `test_names_fame_saves.gd`.

**REQ-END-06.** In the Hall of Fame each child appears once in the kid-mode list and
once in the standard-mode list, with their best run.
Source: Summary §14, Checklist 2026-11-22: "Once, best run"; DEC-062, 2026-11-27.
Check: Playtest 31; automated (build step 1), `test_names_fame_saves.gd`.

**REQ-END-08.** The Hall of Fame is ranked by score, highest first. On equal scores
the earlier one stays higher. Each row shows the place, the child's cube, the name
and the score.
Source: DEC-062, 2026-11-27 ("Use your suggestion").
Check: automated (build step 1), `test_names_fame_saves.gd`.

**REQ-END-07.** The Hall of Fame is kept on each computer. Nothing is kept online.
There is no shared list updated by hand.
Source: DEC-043, 2026-11-27: "No online account."; DEC-078, 2026-11-28: "Each
computer keeps its own". Check: Playtest 41.

**REQ-END-09.** When a player is removed, their place in the Hall of Fame stays.
There is no way to take a kept place off the Hall of Fame in the first version.
Source: DEC-101, 2026-11-28: "No, it stays"; DEC-107, 2026-11-28: "No way in the
first version". Check: Playtest 47.

## L. Kid mode and standard mode

**REQ-MODE-01.** There is a kid mode and a standard mode.
Source: Summary §16, 2026-11-15.
Check: Playtest 111 (step 9.9 of the design).

**REQ-MODE-02.** The differences between the modes are these, and no others:

| | Kid mode | Standard mode |
|---|---|---|
| Quiz language | Easier | Standard |
| Karma names in quiz choices | None; shown after a right choice | All four, four different names |
| Quiz read aloud | Yes, but not in the first version (DEC-075) | No |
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
Source: Combat §10; Summary §8, 2026-11-21; DEC-056, 2026-11-27.
Check: Playtest 111 (step 9.9 of the design).

## M. Controls

**REQ-CTRL-01.** The game is played with keyboard, mouse and game controller.
Source: DEC-007, 2026-11-19 ("Similar to path to Moksha").
Check: Playtest 7, 8, 9. First proof at build step 0: Playtest 59 (a controller
button is seen and named in the browser). No automated test.

**REQ-CTRL-02.** Move: arrows or WASD, or the left stick, or the D-pad.
Source: Summary §2, Checklist 2026-11-22; the D-pad added by the owner, 2026-12-06
("Yes, add D-pad", as in Path to Moksha).
Check: Playtest 7, 8; Playtest 76 (build step 2); `test_req_ctrl_02_dpad_and_stick_walk`.

**REQ-CTRL-03.** The cube walks by default and runs while a button is held: Shift, or
the right trigger.
Source: Summary §2, 2026-11-19, Checklist 2026-11-22.
Check: Playtest 7, 8; Playtest 76 (build step 2).

**REQ-CTRL-04.** Choose: Enter, Space, the A button, or a click.
Source: Summary §2, Checklist 2026-11-22.
Check: Playtest 7, 8, 9; Playtest 76 (build step 2).

**REQ-CTRL-05.** Go back: Esc, or the B button.
Source: Summary §2, Checklist 2026-11-22.
Check: Playtest 7, 8; Playtest 76 (build step 2).

**REQ-CTRL-06.** Full-size map: M, or Back on a controller.
Source: Summary §2, Checklist 2026-11-22.
Check: Playtest 8, 10; Playtest 75 (build step 2).

**REQ-CTRL-07.** During a run, Esc or the controller's menu button opens a small
"Stop for now?" box. The run is kept and the child continues next time.
Source: DEC-065, 2026-11-27 ("Use your suggestion").
Check: Playtest 74 (build step 2).

## N. Saving

**REQ-SAVE-01.** Each child has a profile. Its progress and results are saved.
Source: DEC-011; Summary §2, 2026-11-16, 2026-11-17.
Check: Playtest 14. First proof at build step 0: automated,
`game/tests/test_safe_file.gd`, six tests (save then load; the first save kept as
".old"; a nonsense file falls back to ".old"; a cut-off file, an empty file and a
missing file give nothing and no crash); and Playtest 57. The full saving checks
come at build step 2.

**REQ-SAVE-02.** The game keeps everything the cube has completed so far in the run:
karmas defeated, moves held, bridges crossed, score, Kevalgyan. The child can stop
and carry on later.
Source: Summary §2, 2026-11-19 (the owner's own list).
Check: Playtest 14; automated (build step 1), `test_names_fame_saves.gd` (fresh, mid
and finished run).

**REQ-SAVE-03.** Characters, progress and the Hall of Fame are kept on each computer.
Nothing is kept online.
Source: DEC-043, 2026-11-27: "No online account."
Check: automated, `tools/checks/security_check.py`; Playtest 112 (step 9.9 of the
design).

**REQ-SAVE-04.** A child's character on one computer is not there on another. A
character on the Paathshala PC is not there at home. On one computer the web link
and the exe each keep their own characters; the game shows nothing about it.
Source: DEC-043 (`DECISION_LOG.md`, conflict C-01, closed 2026-11-27); DEC-104,
2026-11-28: "Accept, show nothing".
Check: automated, `tools/checks/security_check.py`; Playtest 112 (step 9.9 of the
design).

**REQ-SAVE-05.** A restart begins from zero, with no moves and no Gunas. The profile
keeps its results.
Source: Summary §15, 2026-11-17.
Check: Playtest 15; Playtest 108 (step 9.9 of the design).

**REQ-SAVE-06.** An unfinished run that is restarted is dropped. The best stays.
"Latest" updates only when a run is completed.
Source: Summary §15, 2026-11-17.
Check: Playtest 15; Playtest 108 (step 9.9 of the design).

**REQ-SAVE-07.** The game saves by itself after every room, fight and bridge.
Source: DEC-065, 2026-11-27 ("Use your suggestion").
Check: Playtest 74 (build step 2).

**REQ-SAVE-08.** "Continue" puts the cube where it last saved.
Source: DEC-101, 2026-11-28: "Where it last saved".
Check: Playtest 48; Playtest 74 (build step 2).

**REQ-SAVE-09.** The sound settings and full screen are kept for the computer, not
for each child.
Source: DEC-101, 2026-11-28: "For the computer". Check: Playtest 49.

## O. Sound

**REQ-SND-01.** The game works with any sound file missing. A missing sound is simply
silent.
Source: Sound §1, approved 2026-11-22; DEC-026.
Check: Playtest 32; automated (build step 12), `test_sounds.gd`; Playtest 94 (build
step 12).

**REQ-SND-02.** No sound carries meaning on its own. Everything a sound tells the
child is also shown on screen. Every spoken word is also written on screen.
Source: Sound §1, approved 2026-11-22.
Check: Playtest 33; automated (build step 12), `test_sounds.gd`; Playtest 93 (build
step 12).

**REQ-SND-03.** For now the sound is computer-made.
Source: DEC-037, 2026-11-27: "Computer-made sound for now".
Check: Playtest 92 (build step 12).

**REQ-SND-04.** All sound is gentle for young children: nothing scary or harsh. Karma
cubes sound cheeky, not frightening. A fall, a lost fight and a wrong answer sound
soft and a little funny.
Source: Sound §1, approved 2026-11-22.
Check: Playtest 92 (build step 12).

**REQ-SND-05.** There are 12 music tracks: title (also profile and mode screens);
Central Hall; North, East, South and West Arm; quiz; puzzle; fight; a Kevalgyan
layer; the ending; the result (end page and Hall of Fame).
Source: Sound §2, list approved 2026-11-22.
Check: automated (build step 12), `test_sounds.gd`; Playtest 92 (build step 12).
Added 2026-12-30 (DEC-121, owner: "Yes, add both", "I think title page could be in loop."):
two songs sung by the owner. One goes round on the title page; one plays once on the end
page, then the result track.
Check: automated, `test_sounds.gd`, `test_sound_rules.gd`.

**REQ-SND-06.** On a rope bridge the arm music drops low. After Kevalgyan the same
music carries on with the bright Kevalgyan layer on top. In a run without Kevalgyan
that layer never plays.
Source: Sound §2 notes, approved 2026-11-22.
Check: Playtest 97 (build step 12).

**REQ-SND-07.** There are 79 sounds, each for the moment listed in Sound §3: menus,
walking, rope bridges, quiz, puzzles, one sound for each of the 14 moves, fights, a
short cheeky sound for each karma, score, Kevalgyan and the ending.
Source: Sound §3, list approved 2026-11-22.
Check: automated (build step 12), `test_sounds.gd`; Playtest 92 (build step 12).

**REQ-SND-08.** The karma names are spoken. In kid mode the quiz is read aloud.
**Not in the first version (DEC-075).** The 28 spoken lines can be added later as
recorded files, under the file names in Sound §4.
Source: Summary §17, Checklist 2026-11-22: "Both"; DEC-075, 2026-11-28: "No speech
in the first version". No language was given. Gap G-11. Check: Playtest 43.

**REQ-SND-09.** Each karma has its own short tune. It plays when the cube enters
that karma's combat room, every time, and once more, slower and brighter, when its
lamp lights.
Source: Summary §17, Checklist 2026-11-22: "Yes"; DEC-102, 2026-11-28 ("Use your
suggestion"); DEC-110, 2026-11-28 ("A karma tune plays every time the cube enters
its room.").
Check: Playtest 97 (build step 12).

**REQ-SND-10.** Six more sounds, for screens decided after the sound list: the
new-move screen, the pre-fight pop-up, holding to remove a player, the big map,
each goal on the goal screen, the Hall of Fame entry (Sound §5).
Source: DEC-102, 2026-11-28: "Approve all six".
Check: automated (build step 12), `test_sounds.gd`; Playtest 92 (build step 12).

**REQ-SND-11.** Clear Lane: one new soft chime when the lane turns green; the far
pad uses the "puzzle solved" sound; a bump uses the "room resets" sound.
Source: DEC-102, 2026-11-28 ("Use your suggestion").
Check: Playtest 92 (build step 12).

**REQ-SND-12.** In a browser the title page is silent until the first click or key
press. There is no "Click to start" screen.
Source: DEC-104, 2026-11-28: "Accept the silence".
Check: Playtest 95 (build step 12).

## P. Look

**REQ-LOOK-01.** The game is soft, cute and adventurous. It is never gloomy, scary,
dark or violent.
Source: DEC-009; Summary §3, 2026-11-15.
Check: Playtest 78 (build step 3).

**REQ-LOOK-02.** All artwork and images are made from code.
Source: DEC-008; Summary §3, 2026-11-17.
Check: Playtest 78 (build step 3).

**REQ-LOOK-03.** The look is look C: brighter and more colourful.
Source: Summary §18; owner, 2026-11-25: "C, sky cube"; approved 2026-11-26.
Check: Playtest 78 (build step 3).

**REQ-LOOK-04.** Look C is built into the game's lights and materials, and checked
side by side with the approved video.
Source: DEC-040, 2026-11-27 ("Use your suggestion").
Check: Playtest 78 (build step 3).

**REQ-LOOK-05.** The richer look stays the base: stone and wood surfaces, light
beams, soft sparkles, with more softness and cuteness.
Source: Summary §3, 2026-11-23.
Check: Playtest 78 (build step 3).

**REQ-LOOK-06.** The approved reference for the whole game is
`prototypes/karma_dungeon_full_gameplay_v2.mp4`.
Source: DEC-015, 2026-11-26. Where newer rules differ from the video, the newer
rules win; the video stays the reference for the look and feel only: DEC-090,
2026-11-28, "Newer rules win". See clash C-2 (closed).
Check: Playtest 78 (build step 3).

## Q. Platforms and hosting

**REQ-PLAT-01.** The game is built in Godot 4. One project makes every version.
Source: DEC-005, DEC-006; `CLAUDE.md` ("Rules the build must keep").
Check (written at build step 0, 2026-11-28): automated: `bash tools/run_tests.sh`
opens the one project in `game/` with Godot and runs its tests; GitHub's "Make the
web build" step makes the web version from the same project and stops if a file is
missing. The exe and the Mac version from the same project: built at build step
14 by `.github/workflows/desktop.yml` (Playtest 100).

**REQ-PLAT-02.** There is a web version. A child plays from a link with nothing to
install.
Source: DEC-006, 2026-11-25: "Yes, it is a must".
Check: Playtest 1, 55.

**REQ-PLAT-03.** The web version is hosted on GitHub Pages. The owner holds the
GitHub account and keeps the link running.
Source: DEC-030, DEC-044, 2026-11-27.
Check (written at build step 0): Playtest 55, 61. Both passed 2026-12-05 (55 by the
owner on the link; 61 checked by Claude on GitHub).

**REQ-PLAT-04.** There is a Windows exe.
Source: DEC-006, 2026-11-25.
Check: Playtest 2; Playtest 98 (build step 14).

**REQ-PLAT-05.** There is a Mac version. "The Mac version runs" is part of the
release Definition of Done. It counts as done when the Mac download builds without
errors and the web link works as the fallback, with the risk written down.
Source: DEC-031, 2026-11-27: "Both version"; DEC-069, 2026-11-27: 'Yes, add "the Mac
version runs".'; DEC-093, 2026-11-28 ("Use your suggestion").
Check: Playtest 2b, 2c; Playtest 100 (build step 14).

**REQ-PLAT-06.** The device is a PC.
Source: DEC-007; Summary §2, 2026-11-19.
Check: Playtest 98 (build step 14).

**REQ-PLAT-07.** The web version is built and tested first.
Source: DEC-025, 2026-11-26: "Build and test the web version first".
Check (written at build step 0): the first thing built is the web version; no exe or
Mac build exists (`game/export_presets.cfg` holds only the preset "Web"). Each build
step is checked on the link first: Playtest 55.

**REQ-PLAT-08.** The web link is for any child who has it. The stall volunteer gets
the game link.
Source: DEC-021, 2026-11-26; DEC-033, 2026-11-27.
Check: Playtest 113 (step 9.9 of the design).

**REQ-PLAT-09.** At the Paathshala the children play by the web link too. The
Windows exe is still made.
Source: DEC-072, 2026-11-28: "The web link on that PC too". Claude's reading, not
confirmed: the web version is the main one everywhere. Fact from the owner's note
of the same day: "Paathshala has digital board with websiye access and permission
to connect to laptop". Which laptop, its Windows version and its browser are not
known (gap G-20).
Check: Playtest 1b, 56.

**REQ-PLAT-10.** The Mac version is offered two ways: a download that shows Apple's
warning, with written steps for opening it; and the web link.
Source: DEC-073, 2026-11-28, note: "Both options should work." Claude's reading, not
confirmed, as written in `IDEATION.md`. The download ships without anyone having
opened it on a Mac: DEC-085, 2026-11-28, "Ship it untested, as a written risk". The
Mac download page says it has not been tried on a Mac: DEC-110, 2026-11-28.
Check: Playtest 2b, 2c; Playtest 100, 101 (build step 14).

**REQ-PLAT-11.** GitHub builds the web version, runs the tests and publishes it by
itself on every push. Nothing is published while a test fails. The owner switches
GitHub Pages on once.
Source: DEC-074, 2026-11-28 ("Use your suggestion"); DEC-076.
Check (written at build step 0): Playtest 61. The recipe is
`.github/workflows/web.yml`: it runs `tools/run_tests.sh` before the build and
publishes only if every step before passed. On this PC a failing test gives exit
code 1 (seen 2026-11-28). On GitHub, 2026-12-05: a failing test stopped run
47482777006 at "Run every test" and nothing was published (Playtest 61, passed).

**REQ-PLAT-12.** Godot's licence notice: a small "Licences" link in the bottom-right
corner of the web page, over the game picture, and a text file beside the exe. The
title page is not touched.
Source: DEC-079, 2026-11-28 ("Use your suggestion"); DEC-115, 2026-12-05, on where
the link sits: "It can stay there" (Claude's reading, not confirmed, as written in
`IDEATION.md`: it replaces "under the game" for the web page). Claude's reading, not
confirmed: the Mac download gets the same text file.
Check: Playtest 42, 60. The text file beside the exe: Playtest 101 (build step 14;
`licences.txt` is inside `KarmaDungeon-Windows.zip` with the exe).

**REQ-PLAT-13.** The Windows exe is given out both ways: a download on the game's
GitHub page, and a USB stick.
Source: DEC-104, 2026-11-28: "Both".
Check: Playtest 101, 102 (build step 14).

## R. Credits

**REQ-CRED-01.** The bottom of the title page shows "Developed by" and "Ideation by".
Source: DEC-010; Summary §7, 2026-11-22.
Check: Playtest 5; Playtest 110 (step 9.9 of the design).

**REQ-CRED-02.** The first line reads exactly: "Developed by Rahi Jain and Shweta
Ajmera, Digamber Paathshala, JSOT".
Source: DEC-042, 2026-11-27: "Yes, exactly this".
Check: Playtest 5; automated (build step 1), `test_data_files.gd`; Playtest 110 (step
9.9 of the design).

**REQ-CRED-03.** "Ideation by" names Melody Zhong, Anthony Zhong and Rahi Jain.
Source: DEC-010; owner, 2026-11-22: "Ideation names: Melody Zhong, Anthony Zhong and
Rahi Jain".
Check: Playtest 5; automated (build step 1), `test_data_files.gd`; Playtest 110 (step
9.9 of the design).

**REQ-CRED-04.** The game says nothing about Bheel se Mahavir.
Source: DEC-054, 2026-11-27: "No mention needed".
Check: automated (build step 1), `test_data_files.gd`; Playtest 110 (step 9.9 of the
design).

## S. Speed

Source for the whole group: DEC-077, 2026-11-28, the owner's note: "Check and read
Path to Moksha notes to make sure we do not have fps issue. It seems different pcs
may show fps issue and I do not want game to look slow or lagging. You define fps
accordingly". **The five items below are Claude's definition under the owner's
delegation (DEC-077). The numbers are Claude's and are tuned by measurement.** The
owner's own rule is the middle sentence: the game must not look slow or lagging.
What the Path to Moksha notes say is in `docs/TECHNICAL_DESIGN.md` section 8.

**REQ-PERF-01.** The game aims for 60 pictures a second. It is never under 30 on the
fixed test walk.
Check: Playtest 35, 36; Playtest 79 (build step 3).

**REQ-PERF-02.** All movement and all timers go by time, not by pictures drawn. The
game rules give the same result at 60 and at 30 steps a second.
Check: automated (build step 9), `test_puzzles.gd` and `test_bridge.gd`: the same
yes-or-no results at 60 and at 30 steps a second.

**REQ-PERF-03.** The game watches its own speed. When it is under 45 pictures a
second for 3 seconds it steps costly effects down (shadows, glow and the like).
The game decides by itself; there is no line for it on the Settings page. The rules
of play are the same at every level.
Source: DEC-077; DEC-089, 2026-11-28: "No line; the game decides by itself".
Check: Playtest 37; Playtest 80 (build step 3).

**REQ-PERF-04.** The Low look is shown to the owner as a picture and approved before
it ships. Look C is approved only at full quality.
Check: Playtest 38; Playtest 81 (build step 3).

**REQ-PERF-05.** Before release the speed is measured on this PC only.
Source: DEC-094, 2026-11-28: "This PC only, risk accepted". This replaces "at least
one other PC" in Claude's definition under DEC-077; the laptop at the Paathshala
board cannot be used (DEC-083).
Check: Playtest 35; Playtest 79 (build step 3).

**REQ-PERF-06.** The game first loads within 20 seconds on the web link, and within
5 seconds after that.
Source: DEC-088, 2026-11-28 ("Use your suggestion"). Check: Playtest 45.

## T. Tests

**REQ-TEST-01.** The test minimum: every game rule has an automatic test; the energy
and boost tables are checked cell by cell; damaged and old saved games are tested;
nothing is published while a test fails; everything else has an item on the
playtest checklist.
Source: DEC-076, 2026-11-28 ("Use your suggestion"; the wording is the suggestion
shown on the checklist). Check: the trace table in `docs/TECHNICAL_DESIGN.md`
section 10.

## U. Words on screen

Source for the whole group: DEC-098, 2026-11-28. The owner ticked seven word groups
"Approved" and answered four questions. The words themselves are in
`docs/DRAFTS_ROUND5.md` part 1 and are not retyped here, so there is one copy. The
build reads them from the game's text data file (`docs/TECHNICAL_DESIGN.md`
section 2.3: `game/data/text.json`; quiz words and teaching lines in `quiz.json`).

**Note, 2026-11-28 (DEC-105):** the line "You left the fight. It counts as lost." in
part 1.7 is not shown: on coming back after leaving a fight the child sees
"Nothing in either mode".

**REQ-TEXT-01.** The words on screen for these seven groups are the ones in
`DRAFTS_ROUND5.md` part 1, with the changes of REQ-TEXT-02 and -03: the Kevalgyan
message (1.1); no Shedding move (1.2); the How to play page (1.3); one line for
each of the 14 moves (1.4); fight captions and the tie (1.5); quiz results (1.6);
"Stop for now?", names and small messages (1.7).
Check: Playtest 105, 106, 107, 109, 110 (step 9.9 of the design).

**REQ-TEXT-02.** Under the word Kevalgyan the meaning reads "Absolute Knowledge".
Source: the owner's note, 2026-11-28: "Absolute Knowledge ". Claude's reading, not
confirmed: it takes the place of "Perfect knowledge"; the rest of the Kevalgyan
message stays as approved.
Check: Playtest 50; automated (build step 1), `test_data_files.gd`.

**REQ-TEXT-03.** A Shedding move's line reads "Sheds up to 2 energy".
Source: the owner, 2026-11-28: 'Write "Sheds up to 2 energy"'. Claude's reading,
not confirmed: every Shedding move's line gets "up to", so the moves that shed 3
read "Sheds up to 3 energy"; Heal's "Restores 3 energy" is not changed. On a
boosted move the line stays the same; the fight caption shows the real number
lost: DEC-108, 2026-11-28, "Line stays the same".
Check: Playtest 51; automated (build step 1), `test_data_files.gd`.

**REQ-TEXT-04.** After a wrong quiz answer the teaching line of that room's wrong
choice is shown: the line written in Puzzle §4 for that choice, with a capital
letter and a full stop, words unchanged.
Source: the owner, 2026-11-28: "Yes, show it"; DEC-109, 2026-11-28: "Capital and
full stop".
Check: Playtest 51; automated (build step 1), `test_run_and_scoring.gd`.

**REQ-TEXT-05.** Outside the quiz there is one wording for both modes.
Source: the owner, 2026-11-28: "No, one wording for both".
Check: Playtest 111 (step 9.9 of the design).

---

# Part 2. Rules that clash

What was checked: every rule in Part 1 against every other rule in its own area and
in the areas it touches (moves with fights, quiz and puzzle with moves and scoring,
bridges with Kevalgyan and scoring, saving with platforms and Hall of Fame, sound
with modes). The four quiz questions were checked against the "four different karma
names" rule: all four pass. The energy table was checked against the two boost
tables in Combat §4a: they agree. The rules of DEC-055 to DEC-069 were checked the
same way on 2026-11-27: no new clash. The room table (2026-11-22, kept by DEC-071)
was checked against "all 14 moves, each once": it holds.

The answers of 2026-11-28 (DEC-072 to DEC-081) were checked against the rules above
on 2026-11-28. No new clash between two rules that both stand. Four places where a
new answer meets an older owner statement are set side by side in Part 3, under
"Decisions of 2026-11-28": speech (DEC-075), the Paathshala computer (DEC-072,
DEC-073), the Path to Moksha notes (DEC-077) and "Stop for now?" against a fight
left in the middle (DEC-080).

The answers DEC-082 to DEC-092 were checked the same way on 2026-11-28. One point
between two owner decisions is open, not for this file to settle: "Ship it
untested, as a written risk" (DEC-085) beside "The Mac version runs" in the release
Definition of Done (DEC-069, REQ-PLAT-05).

Three clashes were found in the first draft. All three are closed.

**C-2. The approved video and the rules decided after it. Closed 2026-11-28 by
DEC-090: "Newer rules win". The video stays the reference for the look and feel
only.** (The text below is kept as it was written.)
- Older: DEC-015, 2026-11-26: the video
  `prototypes/karma_dungeon_full_gameplay_v2.mp4` is approved. The release Definition
  of Done item 3 says one full run plays "as in the approved video".
- Newer: the owner's decisions of 2026-11-27, DEC-045 to DEC-069.
- Parts of the video that no longer match, from the documents:
  - **Room 4.** The video shows one Quiet Pad solve giving both Dash and Jelly
    (`DECISION_LOG.md`, DEC-049: "The approved video shows one solve giving both,
    which no longer holds"). Now Quiet Pad gives Jelly only, and Dash comes from
    Clear Lane, which is not in the video (DEC-055, DEC-056). The approved sample for
    Room 4 is `prototypes/room4_two_ways_sample.mp4`.
  - **Room 4 on the map.** Its light can no longer dim two stages from one solve.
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

**DEC-070 and DEC-071. The room table.** DEC-070 (a new room-to-move table) was
approved on 2026-11-27 and replaced the same day by DEC-071: "Move back to old table.
I am fine with skewed winning chances". The table of 2026-11-22 is current, so no
older passage reads differently because of it. One thing is new: `COMBAT_DRAFT.md`
§6 (the 2026-11-18 simulation) is superseded by `tools/fight_sim/`.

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

**Decisions of 2026-11-28 (DEC-072 to DEC-081).**

- **DEC-075, no speech in the first version.** Side by side:
  - Older, owner, 2026-11-22 (checklist): spoken words "Both" (karma names spoken,
    and the quiz read aloud in kid mode).
  - Newer, owner, 2026-11-28 (checklist tq_speech): "No speech in the first
    version".
  - The newer one wins (DEC-023). "Both" is not withdrawn: it waits for a later
    version (Claude's reading, not confirmed).
  - Also on record: owner, 2026-11-16: "All kids can read." No owner statement
    found in `IDEATION.md` asks for reading aloud because the youngest cannot read;
    the only request for it is the "Both" of 2026-11-22.
  - "Nothing is told by sound alone" (REQ-SND-02) still holds: with no speech,
    every word is on screen only.
  - What changes for a 5 year old: one of the kid-mode helps is missing in the
    first version. This adds to risk R-02 ("Accept the risk, check at the
    playtest", DEC-025).
  - Older text that now reads differently: REQ-QUIZ-11, REQ-SND-08, REQ-MODE-02;
    `DECISIONS_SUMMARY.md` §17; `SOUND_DRAFT.md` §1, §4, §6; `COMBAT_DRAFT.md` §10
    (the mode table, if it lists reading aloud).
- **DEC-072 and DEC-073, the Paathshala computer.** Side by side:
  - Older, owner, 2026-11-25 (DEC-004): the game is played on "a Paathshala PC".
  - Newer, owner, 2026-11-28: "Paathshala has digital board with websiye access
    and permission to connect to laptop".
  - Not a clash; a new fact. What follows: characters are kept in the browser of
    whichever machine opens the link (REQ-SAVE-03, REQ-SAVE-04). If the board and
    a laptop, or two laptops, are used on different days, each has its own
    characters and its own Hall of Fame. Claude's note, not a decision.
  - `PLAYTEST_CHECKLIST.md` opening rule ("at least once on the Paathshala PC").
- **DEC-073, the Mac version.** `DECISIONS_SUMMARY.md` §2 and its "still open"
  list ("How the Mac version is made and tested"); `CLAUDE.md` "Not decided";
  `TASKS.md` Q38, row D7; `PLAYTEST_CHECKLIST.md` item 2b. How it is made is
  settled. Who tests it on a Mac is not (gap G-19).
- **DEC-074, publishing.** Nothing older differs. `CLAUDE.md` "Never track build
  output" is kept by it.
- **DEC-076, the test minimum.** `CLAUDE.md` Definition of Done items 2 and 3 are
  unchanged; the minimum is new.
- **DEC-077, speed.** Side by side:
  - Owner, 2026-11-28: "It seems different pcs may show fps issue".
  - The Path to Moksha notes, read on 2026-11-28 (its `CLAUDE.md`,
    `docs/DECISION_LOG.md`, `docs/PLAYTEST_CHECKLIST.md`, `version 2/docs/
    ARCHITECTURE.md`): no frame-rate fault across PCs is recorded there.
  - Not a clash of rules. The owner may have seen something that was never written
    down. The target is built for it either way (REQ-PERF-01 to -05).
  - `TASKS.md` row D12; `DECISION_LOG.md` A-03; gap G-20.
- **DEC-078, Hall of Fame on each computer.** `TASKS.md` Q36; `CLAUDE.md` "Not
  decided: a Hall of Fame file the owner updates by hand"; `CANONICAL_JOURNAL.md`
  §5 and DEC-043 ("Still open").
- **DEC-079, licence notice.** Nothing older differs. REQ-START-06 and -07 (the
  title page) are untouched by it.
- **DEC-080, a fight left in the middle.** Side by side:
  - Older, owner, 2026-11-27 (DEC-065, "Use your suggestion"): Esc or the menu
    button opens "Stop for now?"; "the run is kept and the child continues next
    time".
  - Newer, owner, 2026-11-28 (DEC-080, "Use your suggestion"): in standard mode a
    fight left in the middle counts as lost.
  - Both can stand: the run is kept, the fight is lost. But neither says whether
    "Stop for now?" can be opened during a fight, or whether stopping that way
    counts as leaving the fight. Gap G-24.
- **DEC-081, the build list approved.** `TASKS.md` rows R1, R2; `CLAUDE.md` "a
  draft, not approved"; `DECISIONS_SUMMARY.md` line 8 ("draft").
- **Not answered in the first round of 2026-11-28:** the Godot version (checklist
  tq_godot). Answered in the second round: DEC-082.

**Second round of 2026-11-28 (DEC-082 to DEC-092).**

- DEC-082 (Godot version): `CLAUDE.md` "Build & run" and DEC-036, "the newest
  stable Godot 4 on the day the build starts", now read "that the test add-on
  supports".
- DEC-083 (no test on the laptop): REQ-PERF-05; `PLAYTEST_CHECKLIST.md` item 36.
- DEC-084 (browser-saving risk accepted): gap G-18.
- DEC-085 (Mac download untested): REQ-PLAT-10; `PLAYTEST_CHECKLIST.md` item 2b;
  `CANONICAL_JOURNAL.md` §6 item 2b (open point, above).
- DEC-086 (Esc in a fight): the DEC-065 and DEC-080 pair above is settled.
- DEC-087 (power cut or crash): REQ-FIGHT-28.
- DEC-088 (loading time): gap G-20; `TECHNICAL_DESIGN.md` section 8.
- DEC-089 (no quality setting): REQ-PERF-03; gap G-26; `PLAYTEST_CHECKLIST.md`
  item 37.
- DEC-090 (newer rules win): clash C-2; REQ-LOOK-06; `CANONICAL_JOURNAL.md` §6
  item 3; `DECISIONS_SUMMARY.md` §18.
- DEC-091 (checks step by step): gap G-22; `TASKS.md` row R1.
- DEC-092 (the eleven new items approved): the note at the top of this file.

**Round 5, 2026-11-28 (DEC-093 to DEC-104).** Places where an answer meets an older
statement, side by side:

- **Gunas (DEC-099).** Older, owner, 2026-11-15: "cute Cubes as characters (player,
  bad karma and good karma)". Newer, 2026-11-28: "A small light". The newer wins.
  REQ-KARMA-01 is reworded; `DECISIONS_SUMMARY.md` §3.
- **Kevalgyan meaning (DEC-098).** The sample that made the approved video shows
  "Perfect knowledge". The owner's note of 2026-11-28: "Absolute Knowledge ". The
  newer rules win over the video (DEC-090).
- **"Sheds 2 energy" (DEC-098).** The sample shows "Sheds 2 energy". The owner,
  2026-11-28: 'Write "Sheds up to 2 energy"'. Side effect, not settled here: a
  boosted move sheds 2 more (REQ-MOVE-10), so its line would understate it
  (`TECHNICAL_DESIGN.md` 11.3, N3).
- **The clock (DEC-095).** Older, 2026-11-27 (DEC-046): "Pop-up time counts".
  Newer, 2026-11-28: "Clock stops while the box is open" (the "Stop for now?" box
  in a fight). Both stand; they are about two different boxes.
- **Hall of Fame (DEC-101).** "No, it stays" for a removed player, beside "no two
  children with the same name on one computer" (DEC-064). Whether a new child may
  take a removed child's name is not decided (`TECHNICAL_DESIGN.md` 11.3, N1).
- **The speed measure (DEC-094).** "This PC only, risk accepted" replaces part (e)
  of the definition under DEC-077. REQ-PERF-05 is rewritten.
- **Other files that now read differently:** `SOUND_DRAFT.md` §4, §5, §7;
  `PUZZLE_QUIZ_DRAFT.md` §4 (status of the questions), §7; `COMBAT_DRAFT.md` §5
  (Gunas), §11 (score); `PLAYTEST_CHECKLIST.md` items 2b, 34, 36;
  `DRAFTS_ROUND5.md` (status).

**Last round, 2026-11-28 (DEC-105 to DEC-112).**

- DEC-105 ("Nothing in either mode"): REQ-FIGHT-28; `DRAFTS_ROUND5.md` 1.7, the
  line "You left the fight. It counts as lost." is approved words that are not
  shown. Side by side: DEC-098 approved the line; DEC-105, later, shows nothing.
  The later answer wins.
- DEC-106 and DEC-107: REQ-START-26, REQ-END-09. Together: a name with a Hall of
  Fame place cannot be used again on that computer in the first version (Claude's
  reading, not confirmed).
- DEC-108, DEC-109: REQ-TEXT-03, REQ-TEXT-04; `PUZZLE_QUIZ_DRAFT.md` §4.
- DEC-110: REQ-START-26, REQ-FIGHT-28, REQ-SND-09, REQ-PLAT-10; `SOUND_DRAFT.md` §4.
- DEC-111: `CLAUDE.md` rule lines.
- DEC-112: the status line of this file and of `TECHNICAL_DESIGN.md`.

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

- No game-rule gap is open. (G-23 is closed, below.)

**Platforms and tests**

- **G-21. The playtest with children.** What counts as pass or fail is written and
  approved (DEC-100, 2026-11-28; `PLAYTEST_CHECKLIST.md`). Still not set: the
  number of children, the place and the date (DEC-032).
- **G-22. Checks.** Most items above read "Check: none yet". Decided 2026-11-28
  (DEC-091, "Write checks step by step"): the check for each point is written in
  the build step that makes it, before that step is called done.
- **G-26. The Low look.** REQ-PERF-04: the Low look has not been shown or
  approved. It comes as a picture during the build.

**Closed on 2026-11-28**

- G-09 words on screen: DEC-098 (REQ-TEXT-01 to -05).
- G-10 kid-mode wording outside the quiz: DEC-098, "No, one wording for both".
- G-11 speech and tunes: DEC-075 (no speech in the first version); DEC-102 (tune
  timing, six extra sounds, Clear Lane; speech details: "Leave until speech is
  added").
- G-13 each Guna's look: DEC-099 (REQ-KARMA-08).
- G-17 quiz wording approval: DEC-103, "Approve as written".
- G-18 the same computer, two versions: DEC-084 ("I accept this risk"); DEC-104
  ("Accept, show nothing").
- G-19 the Mac version: DEC-073, DEC-085, DEC-093.
- G-20 speed target, PC and browser: DEC-077, DEC-083, DEC-088, DEC-094 ("This PC
  only, risk accepted"). The Paathshala machine is still unknown; that is the
  accepted risk.
- G-23 a starting move and its points: DEC-101, "Yes, once" (REQ-SCORE-12).
  **Correction to the old text of G-23:** it said the two starting moves a child
  picks "change the highest score they can reach". That was wrong. All six
  starting moves are puzzle moves worth 50 each, so every child gives up the same
  100 points whichever two they pick.
- G-24 a fight left in the middle: DEC-086, DEC-087, DEC-101, and DEC-105 ("Nothing
  in either mode" on coming back).
- G-25 the Godot version: DEC-082.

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

*Approved by the owner on 2026-11-28 (DEC-081) as it stood on 2026-11-27. The items
added on 2026-11-28 are listed at the top; eleven of them were approved the same day
(DEC-092), and two more by DEC-096. Thirteen items of round 5 carry owner answers
and were approved with the whole list by DEC-112 ("Approved, start building"). Three
gaps in Part 4 are still open: G-21, G-22, G-26.*
