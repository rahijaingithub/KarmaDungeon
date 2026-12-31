# Karma Dungeon — Technical Design

- **Status: Approved by the owner on 2026-11-28** (DEC-097, "Approved"; then DEC-112,
  checklist item fin_final, "Approved, start building").
  - DEC-112 approves this file as it stood at GitHub version af3980a, with the
    owner's answers of the section "Last points before building" (DEC-105 to
    DEC-111) written in. Those answers are in section 0.
  - The 23 points marked "not verified" (section 11.4) are still not verified.
    They are tried at the build steps.
  - The few lines still marked "Claude's proposal, not approved" are listed in
    one place: section 12.
- **Date:** 2026-11-27; approved 2026-11-28; last answers written in 2026-11-28
- **Written by:** Claude, from the project documents and from facts checked on the web
  today.
- **Serves:** `docs/TASKS.md` Design Gate items D3, D4, D7, D10, D11, D12, D13, D14.
- **No game code exists.** This file describes how the game would be built. It builds
  nothing.
- **Brought up to date on 2026-11-28** with the owner's answers DEC-072 to DEC-092
  (section 0). Still a draft: the owner answered questions; the owner has not
  approved this file.

## How to read this file

- Section 1 is the one-page summary in plain words. The rest is detail for the builder.
- Until 2026-11-28 everything here was Claude's proposal. The owner approved the
  file that day (DEC-097). What is still a proposal is marked and listed in
  section 12.
- This file makes **no game rule and no game number**. Where the build needs a value
  nobody decided, it is listed as a question (section 11) or points to a gap in
  `docs/REQUIREMENTS.md` Part 4.
- "Checked:" followed by a web address means Claude read that page on 2026-11-27.
  "Not verified" means Claude could not confirm it and it must be tried or looked up
  before it is relied on.
- If this file and `docs/IDEATION.md` ever differ, `IDEATION.md` is right.
- Room table used here: the table of 2026-11-22, kept by DEC-071. Room 1 quiz Anchor,
  Big Press, puzzle Push. Room 2 quiz Fog, Rock, puzzle Hop Away and Heal. Room 3 quiz
  Hot and Cold, Cover, puzzle Stomp. Room 4 quiz Shape-Shift, Sticky, puzzle Jelly
  (Quiet Pad) and Dash (Clear Lane).

Fixed by the owner and not reopened here: Godot 4, newest stable on the day the build
starts, folder `game`, GDScript, tests with GUT (DEC-036). One project makes the web
version, a Windows exe and a Mac version (DEC-031, DEC-069). Web version on GitHub
Pages from `rahijaingithub/KarmaDungeon`, kept running by the owner (DEC-030,
DEC-044). Web version built and tested first (DEC-025). All artwork from code
(DEC-008). Saving on each computer, nothing online, no login, no code, no accounts
(DEC-043); the game saves by itself after every room, fight and bridge; "Stop for
now?" (DEC-065). Computer-made sound for now (DEC-037). Look C in lights and
materials, checked side by side with the approved video (DEC-040). Speeds and sizes
start from the approved samples' numbers (DEC-068). Keyboard, mouse and controller
(DEC-007).

---

# 0. The owner's answers of 2026-11-28

Ten of the eleven questions were answered on the checklist section "Technical
design questions (27 November)". The owner's words are in `docs/IDEATION.md`, entry
2026-11-28. Where this section and an older line further down differ, this section
is right.

| Decision | Question | The owner's answer | Where it lands here |
|---|---|---|---|
| DEC-072 | T1, the Paathshala | "The web link on that PC too" | 4.6, 6, 8 |
| DEC-073 | T2, the Mac | "See note": "Both options should work. Paathshala has digital board with websiye access and permission to connect to laptop" | 6.3 |
| DEC-074 | T3, publishing | "Use your suggestion": GitHub builds, tests and publishes on every push; the owner switches Pages on once | 6.1 |
| DEC-075 | T4, speech | "No speech in the first version". No language given | 5.3 |
| DEC-076 | T6, test minimum | "Use your suggestion" | 7.4 |
| DEC-077 | T7, speed | "See note": "Check and read Path to Moksha notes to make sure we do not have fps issue. It seems different pcs may show fps issue and I do not want game to look slow or lagging. You define fps accordingly" | 8 |
| DEC-078 | T8, Hall of Fame | "Each computer keeps its own" | 4.8 |
| DEC-079 | T9, licence notice | "Use your suggestion" | 7.6 |
| DEC-080 | Small gap S3, a fight left in the middle | "Use your suggestion": standard mode, it counts as lost; kid mode, it costs nothing | 4.3 |
| DEC-081 | The build list | "Approved" | 10 |

**Second round, the same day.** Checklist section "Technical design, follow-up
questions (28 November)". All eleven were answered; no notes were typed.

| Decision | Question | The owner's answer | Where it lands here |
|---|---|---|---|
| DEC-082 | The Godot version (T5) | "Use your suggestion": the newest stable Godot 4 that the test add-on supports on the day the build starts | 2.1 |
| DEC-083 | The laptop at the Paathshala board (T11) | "You can not test on it". Whose laptop, its Windows and its browser: still not known | 8.3, 8.8 |
| DEC-084 | Saved characters at the Paathshala | "I accept this risk" | 4.6 |
| DEC-085 | Who tries the Mac download (T10) | "Ship it untested, as a written risk" | 6.3 |
| DEC-086 | Esc inside a fight, standard mode (S3c) | "Use your suggestion": the box warns "This fight will count as lost." before the child confirms; kid mode, no warning, nothing lost | 4.3 |
| DEC-087 | Power cut or browser crash in a fight | "Accepted": in standard mode both count as a lost fight | 4.3 |
| DEC-088 | Loading time (T12) | "Use your suggestion": first load within 20 seconds on the web link, within 5 seconds after that | 8.6 |
| DEC-089 | A picture-quality setting (S8) | "No line; the game decides by itself" | 8.5 |
| DEC-090 | The approved video and the newer rules | "Newer rules win"; the video stays the reference for the look and feel only | 3.4 |
| DEC-091 | How each build-list point is checked | "Write checks step by step" | 9 |
| DEC-092 | The eleven new build-list points | "Approved" | 10 |

**Third round, the same day (round 5).** 38 of 39 items answered; the drafts are in
`docs/DRAFTS_ROUND5.md`.

| Decision | About | The owner's answer | Where it lands here |
|---|---|---|---|
| DEC-093 | What "the Mac version runs" means (T15) | "Use your suggestion": done when the Mac download builds without errors and the web link works as the fallback, with the risk written down | 6.3 |
| DEC-094 | A second PC for the speed test (T14) | "This PC only, risk accepted" | 8.3, 8.8 |
| DEC-095 | The clock while "Stop for now?" is open in a fight | "Clock stops while the box is open" | 4.3 |
| DEC-096 | REQ-FIGHT-29 and REQ-PERF-06 | "Approved" | 10 |
| DEC-097 | This file | "Approved" | status line |
| DEC-098 | Words on screen: seven groups | "Approved", with: Kevalgyan meaning "Absolute Knowledge"; 'Write "Sheds up to 2 energy"'; teaching line after a wrong answer "Yes, show it"; kid-mode wording outside the quiz "No, one wording for both" | 2.3 |
| DEC-099 | The look of each Guna | "Approved"; "A small light"; "Its karma's colour" | 3.2 |
| DEC-100 | Playtest pass and fail | "Approved"; "No number, I judge by watching"; "The owner"; "I decide on the day" | 7.5 |
| DEC-101 | Small rules | lost starting move won back scores 50: "Yes, once"; left fight's clock: "Yes, up to the last finished round"; closing in the choose-4 pop-up: "No, nothing is lost"; removed player's Hall of Fame place: "No, it stays"; Continue: "Where it last saved"; names: "A to Z, 0 to 9 and space"; settings: "For the computer" | 4 |
| DEC-102 | Sound | tunes "Use your suggestion"; "Approve all six"; Clear Lane "Use your suggestion"; speech "Leave until speech is added" | 5 |
| DEC-103 | Quiz wording | "Approve as written" | 2.3 |
| DEC-104 | Versions | web and exe on one computer: "Accept, show nothing"; "Accept the silence"; exe from "Both" | 4.6, 5.4, 6.2 |

**Fourth round, the same day.** Checklist section "Last points before building (28
November)". All eight were answered; no notes were typed.

| Decision | About | The owner's answer | Where it lands here |
|---|---|---|---|
| DEC-105 | Coming back after leaving a fight | "Nothing in either mode" (Claude had suggested a line and the "Move lost" card in standard mode). The fight still counts as lost in standard mode | 4.3 |
| DEC-106 | A removed child's name | "No, it stays taken" (Claude had suggested that the name is free again) | 4.2, 4.7 |
| DEC-107 | Taking a kept place off the Hall of Fame | "No way in the first version" | 4.2 |
| DEC-108 | "Sheds up to 2 energy" on a boosted move | "Line stays the same"; the fight caption shows the real number lost | 2.3 |
| DEC-109 | Teaching lines after a wrong answer | "Capital and full stop", words unchanged | 2.3 |
| DEC-110 | Five small choices of Claude's | "Approved": "Small letters are allowed in a name and shown as typed. Two names count as the same if they differ only in capitals. A karma tune plays every time the cube enters its room. The Mac download page says it has not been tried on a Mac. If the game is closed during the choose-4 pop-up, that pop-up time is not counted." | 4.3, 4.7, 5.2, 6.3 |
| DEC-111 | The project rules file `CLAUDE.md` | "Yes, update these lines" | not in this file |
| DEC-112 | Final approval | "Approved, start building" | status line |

Claude's reading of DEC-106, not confirmed (as written in `IDEATION.md`): because a
removed child's name stays taken and there is no way to take a kept place off, a
name that has a Hall of Fame place can never be used again on that computer in
the first version. A removed child with no Hall of Fame place was not asked.

Claude's reading of DEC-085, not confirmed (as written in `IDEATION.md`): the Mac
download is made and given out without anyone opening it on a Mac first. The owner
has not said how this sits with "the Mac version runs" in the Definition of Done
(DEC-069). That point is open and is being put to the owner.

Claude's readings, not confirmed:
- DEC-072 makes the web version the main one everywhere. The exe is still made.
- DEC-073 means both Mac ways are made: the download that shows Apple's warning,
  with written steps, and the web link.
- The second sentence of the DEC-073 note describes the Paathshala: a digital board
  that opens websites, and a laptop may be connected to it. It does not say which
  laptop, which Windows or which browser.

---

# 1. In plain words

## What gets built

One Godot project in the folder `game`. From it come three things:

1. **The web version.** A link a child opens in a browser. Built and tested first.
2. **The Windows exe.** One file to double-click.
3. **The Mac version.** A zip file with the game inside. See "What could go wrong".

The game's rules (fights, scores, Kevalgyan, which room gives which move) are written
as plain logic, apart from the pictures. That lets a test program check them every
time anything changes.

All the numbers that may need tuning (the energy table, scores, speeds, timers) and
all the words on screen live in small data files, not inside the code. A number can
be changed without touching the code.

Every picture is drawn by code when the game runs: cubes, rooms, bridges, lamps,
buttons. No picture files.

Sound files are also made by code, ahead of time, by a small script kept in the
project. They are saved under the file names already approved in
`docs/SOUND_DRAFT.md`. The game stays silent, and keeps working, for any file that is
not there.

## In what order

Web first, in small steps. Each step ends with something you can open from the link
and check. The order (detail in section 9):

1. Set-up: Godot, the test tool, the web link switched on. The link shows one cube
   and a few facts about the computer it is opened on.
2. The rules, with no pictures, and their tests.
3. A thin slice of the real game: title page → pick a character → the hall → one
   room → one fight, with saving.
4. Look C on one part of the dungeon, set beside the approved video.
5. The whole dungeon, then bridges, fights, quiz rooms, the four puzzles.
6. All the start screens, the ending, the score, the Hall of Fame.
7. Sound.
8. The Windows exe and the Mac version.
9. The full test from `docs/PLAYTEST_CHECKLIST.md` on all three.

## What you will be asked to do or decide

**To do by hand (each is a few clicks, steps will be written out):**

- Install Godot on this PC (free, no account).
- On GitHub: switch on "Pages" for the repository and allow it to build the game
  (you already hold the account, DEC-044; no new account).
- Open the link on the **Paathshala's digital board, or the laptop that connects to
  it,** at the first step and send back a photo of the facts it shows.
- At each step: open the link, look, and tick.
- Listen to the sample sounds and tick. (No voices in the first version, DEC-075.)
- Nothing for the Mac download: it ships untested, as a written risk (DEC-085).

**Decided on 2026-11-28 (section 0):** the Paathshala plays by the web link; both
Mac ways; GitHub builds and publishes; no speech in the first version; the test
minimum; Claude sets the speed target; each computer keeps its own Hall of Fame;
where the licence notice goes; a fight left in the middle.

**Decided in the second round, 2026-11-28:** the Godot version; no speed test on the
Paathshala laptop; the browser-saving risk accepted; the Mac download ships
untested as a written risk; the warning when Esc is pressed in a fight; a power
cut counts as a lost fight in standard mode; the loading times; no picture-quality
setting; newer rules win over the video; checks written step by step.

**Decided in round 5, 2026-11-28:** this file approved; what "the Mac version runs"
means; this PC only for the speed test; the words on screen; the Guna look; the
playtest pass and fail lines; a set of small rules; sound details; quiz wording.

**Decided in the last round, 2026-11-28:** nothing is shown on coming back after
leaving a fight; a removed child's name stays taken; no way to take a kept place
off the Hall of Fame in the first version; the move line stays the same on a
boosted move; teaching lines with a capital and a full stop; five small choices;
and "Approved, start building".

**Still to decide (section 11):**

1. The picture of the "Low" look, once it exists, for your approval.
2. One small point: the name of a removed child who has no Hall of Fame place.

## What could go wrong

- **A browser can delete the saved characters.** The web version keeps characters
  inside the browser. If someone clears the browser's data, uses a private window, or
  the school PC wipes itself each day, the characters are gone. The game cannot stop
  this. The Paathshala plays by the web link too (DEC-072), so this risk is carried
  there as well.
- **The web version and the exe on one PC do not share characters.** A child made in
  one is not in the other.
- **The Mac version cannot be tested here.** There is no Mac. It can be made on this
  PC, but someone with a Mac has to open it. A parent opening it will see a warning
  from Apple and must follow written steps.
- **Speed on the Paathshala's board or laptop is unknown** until the link is opened
  there. This is why step 0 is so small and comes first.
- **Look C may not match the video exactly.** The web version must use Godot's
  simpler way of drawing. Some effects in the sample video have no exact twin there.
  The check is your eye, side by side.
- **Computer-made sound will sound simple.** It will not sound like real bansuri or
  tabla. A computer voice may say the karma names wrongly.
- **A game controller may behave differently in different browsers.**
- **The job is big.** 227 build-list items, 14 moves to animate, 4 puzzles, about 100
  sound files. No dates are set anywhere, and this file sets none.

---

# 2. Project layout (D10)

## 2.1 Facts checked first

- Newest stable Godot 4 today: **4.7.2**, released 18 August 2026. **4.8 is at
  "release candidate 1" as of today**, so 4.8 may become the newest stable before the
  build starts. Checked: https://godotengine.org/download/archive/
- GUT (the test add-on) version 9.x is for Godot 4.x. Its table today: GUT 9.7.1 for
  Godot 4.7.x; 9.6.1 for 4.6.x; 9.5.0 for 4.5.x. No GUT version is listed for 4.8.
  Licence: MIT. Checked: https://github.com/bitwes/Gut
- So "newest stable Godot" (DEC-036) and "tests with GUT" (DEC-036) can pull apart
  for a few weeks after a new Godot comes out. **Settled, 2026-11-28 (DEC-082, "Use
  your suggestion"): the newest stable Godot 4 that the test add-on supports on the
  day the build starts.**

## 2.2 Folders

```
(repository root)
├── game/                      the Godot project (DEC-036)
│   ├── project.godot
│   ├── export_presets.cfg     Web, Windows, macOS. Holds no passwords.
│   ├── data/                  numbers and words. Plain text files (JSON).
│   ├── rules/                 game rules. Pure GDScript. No scenes.
│   ├── core/                  the always-loaded parts (autoloads)
│   ├── screens/               flat screens: title, profiles, pop-ups, end pages
│   ├── world/                 the 3D dungeon: hall, arms, rooms, bridges, map
│   ├── modes/                 fight, quiz, four puzzles, bridge crossing
│   ├── art/                   code that draws: cubes, materials, shapes, effects
│   ├── assets/audio/music/    sound files (path approved in SOUND_DRAFT §1)
│   ├── assets/audio/sfx/
│   ├── assets/audio/speech/   new folder for spoken words
│   ├── tests/                 GUT tests. Not shipped in any build.
│   └── addons/gut/            the GUT add-on. Not shipped in any build.
├── tools/
│   ├── fight_sim/             exists: the Python fight simulator
│   ├── sound_gen/             new: script that makes the sound files
│   └── checks/                new: compares game tables with the documents
├── .github/workflows/         new: the recipe GitHub follows to build and publish (DEC-074)
├── docs/                      unchanged
└── prototypes/                unchanged, never edited (CLAUDE.md)
```

`.gitignore` already keeps out `.godot/`, build output, `*.pck`, `*.wasm`, `*.exe`
and `export_credentials.cfg`. Nothing here needs it changed.

## 2.3 The data files (`game/data/`)

Rule: **a number or a word that the owner decided, or may want tuned, lives here and
nowhere else.** Code reads it. Tests pin it.

| File | Holds | Comes from |
|---|---|---|
| `moves.json` | The 14 moves: name, group, basic or special, energy shed, what Heal restores | REQ-MOVE-02, REQ-MOVE-07 |
| `energy_table.json` | The 7 by 7 table, and the boost amounts | REQ-MOVE-08, REQ-MOVE-10, REQ-MOVE-11 |
| `karmas.json` | 8 karmas: arm, colour code, signature move, borrowed move, Guna, headgear name, sound number | REQ-KARMA-02, -04, -05; REQ-FIGHT-12; REQ-DUN-04 |
| `rooms.json` | 4 quiz and puzzle rooms: corner, which quiz answer gives which move, which puzzle way gives which move, how many map stages | REQ-QUIZ-03, REQ-PUZ-05, REQ-MOVE-04, REQ-DUN-20 |
| `quiz.json` | For each room: the question and four choices in kid wording and standard wording; which choice is right, no effect, wrong; the teaching line of the wrong choice, shown after a wrong answer (DEC-098) | REQ-QUIZ-10 (words in `PUZZLE_QUIZ_DRAFT.md` §4, "Approve as written", DEC-103); REQ-TEXT-04 |
| `hints.json` | Kid-mode hint words and which picture hint goes with each | REQ-PUZ-14 |
| `scoring.json` | Every point value, the time-bonus start, Kevalgyan's speed and bonus changes | REQ-SCORE-01 to -07, REQ-KEV-04, -05 |
| `fight.json` | Rounds, moves per side, starting energy, energy cap, line-up limits, move-loss limits | REQ-FIGHT-01, -02, -04; REQ-MOVE-16 |
| `timers.json` | The 20-second choices, the 20-second hold to remove a player, the 30-second hint wait | REQ-START-10, -18; REQ-FIGHT-18; REQ-PUZ-13 |
| `tuning.json` | Speeds and sizes: walk, run, bridge swing for each mode, gusts, room sizes, sweets rhythm, sand timer, pad fill time, lane open time, camera places | DEC-068: read out of the approved samples (section 3.5) |
| `layout.json` | Where the hall, arms, rooms, bridges, lamps and Siddhashila stand | REQ-DUN-01 to -12; sizes from the samples |
| `palette.json` | Karma colours, the five cube colours, look C colours | REQ-KARMA-02, REQ-START-12 |
| `text.json` | Every word shown on screen, by a short key. **This is the file the build reads the approved words from.** One wording for both modes outside the quiz (DEC-098) | REQ texts; the seven groups of `DRAFTS_ROUND5.md` part 1 as approved on 2026-11-28 with the owner's two changes (DEC-098; REQ-TEXT-01 to -05). A move's line stays the same when the move is boosted; the fight caption shows the real number lost (DEC-108). Teaching lines are stored with a capital letter and a full stop, words unchanged (DEC-109) |
| `sounds.json` | For each moment in the game, the approved file name | `SOUND_DRAFT.md` §2 to §5 |
| `controls.json` | Which key, button or stick does what | REQ-CTRL-01 to -07 |

Why JSON and not Godot's own resource files: the Python simulator and the check
script can read JSON, a person can read it, and a change shows clearly in git.

Guard: when the game starts, a loader checks every data file (all 14 moves present,
table 7 by 7, every room move exists, and so on). In a test build a bad file stops
the game with a plain message. The same checks run as GUT tests.

## 2.4 The rules (`game/rules/`) — the architecture rule

**Rule A1. Game rules are pure GDScript with no scene dependencies.**

A rules file:
- does not use any scene, node, autoload, input, sound, clock or file;
- gets everything it needs handed in (the data tables, the run so far, the choice
  made, and a random-number source);
- gives back a result as plain data.

This is what lets GUT test the rules without opening a window, and what lets the
game's tables be compared with the Python simulator's tables.

| Rules file | What it decides | REQ |
|---|---|---|
| `fight_rules.gd` | One round and a whole fight: shed, shield, boost, block first, Heal first, cap 6, defeat, tie, more energy wins, a round with no move left | REQ-FIGHT-01 to -10, -26; REQ-MOVE-07 to -11 |
| `lineup_rules.gd` | A legal line-up; the pop-up's fallback when time runs out | REQ-FIGHT-04, -16 to -19; REQ-FIGHT-15 |
| `karma_lineup.gd` | The karma's four moves: signature plus three at random, new each try; signature boosted | REQ-FIGHT-12, -13, -14, -27 |
| `move_loss.gd` | Standard mode loss after a lost fight; quiz strip of a random move | REQ-MOVE-16, -17; REQ-QUIZ-02, -05 |
| `rewards.gd` | What a quiz answer or a puzzle way gives; already held gives nothing; won back in its room | REQ-QUIZ-03, -06; REQ-PUZ-05 to -07; REQ-MOVE-04, -18 |
| `boosts.gd` | Which moves are boosted by which freed Guna; boosted names | REQ-MOVE-09, -12; REQ-KARMA-05, -07 |
| `scoring.gd` | Every point, once only; bridge bonus by mode and after Kevalgyan; time bonus | REQ-SCORE-01 to -12; REQ-BRIDGE-10 |
| `kevalgyan.gd` | The first-four rule and what follows from it | REQ-KEV-01, -02, -04, -05 |
| `map_state.gd` | Red dots, faded dots, dimming by stage, stays dimmed | REQ-DUN-19, -20, -21, -25 |
| `starting_moves.gd` | One Shedding, one Shielding, from the six basic; defaults | REQ-START-16, -17, -19, -27 |
| `names.gd` | Up to 12 letters, no two the same, search | REQ-START-26, REQ-START-09 |
| `hall_of_fame.gd` | Top ten for each mode, each child once, order, earlier stays higher | REQ-END-05, -06, -08 |
| `results.gd` | Latest and best, kept apart for each mode; restart drops an unfinished run | REQ-SCORE-11; REQ-SAVE-05, -06 |
| `run_state.gd` | The run as plain data, and the only ways it may change | REQ-SAVE-02; REQ-FIGHT-25 |
| `save_codec.gd` | Run and profile to text and back; old versions brought up to date | section 4 |
| `bridge_model.gd` | The lean from speed, settling, the flip limit, gusts | REQ-BRIDGE-03, -07, -08 |
| `puzzle_lamps.gd`, `puzzle_sweets.gd`, `puzzle_gates.gd`, `puzzle_room4.gd` | Each puzzle as a small model stepped forward in time: crates on squares, sweets in lanes, sand and gates, the pad and the lane | REQ-PUZ-08 to -18 |

A fight is worked out as a list of plain events ("round 2: child plays Stomp, karma
plays Rock, karma sheds 1") **before** it is shown. The fight screen only plays the
list. So what the child sees and what the tests check are the same thing.

## 2.5 The always-loaded parts (`game/core/`, Godot "autoloads")

| Part | Job | Talks to |
|---|---|---|
| `GameData` → built as `Game` | Loads and checks the data files once | read by everything |
| `Session` | Holds the chosen profile and the run in progress; the only part that changes them, always through `rules/` | `rules/`, `SaveStore` |
| `SaveStore` | Reads and writes the save files (section 4) | the disk or the browser's store |
| `AudioHub` | Plays music, sounds and speech by name; silent when a file is missing (section 5) | sound files |
| `Router` | Moves between screens and views, with the fades | scenes |
| `InputHub` | One set of named actions for keyboard, mouse and controller; knows which was used last; reports "any press" for the Quiet Pad | Godot input |
| `Settings` | Music slider, sound slider, mute, full screen | `SaveStore`, `AudioHub` |
| `Look` | Builds the lights, sky and shared materials of look C | `art/` |

**Changed at build step 1 (2026-12-05).** `GameData` is not an autoload. It is a
static class named `Game` (`game/core/game.gd`, with `core/data_loader.gd`). Why:
Godot's `--check-only`, used by the tidy check (`tools/check_code.sh`, DEC-113),
does not know autoload names, so every file that used one would fail the check.
A static class needs no scene and is still read by everything. The other parts
above come at later steps and may meet the same limit.

## 2.6 Scenes

Flat screens (`screens/`, REQ-START-24): title, how to play, settings, profiles, new
player (colour, name, letter board), mode, starting moves, goal, ready, new-move card,
pre-fight pop-up, "Stop for now?" box, tie box, end page, Hall of Fame, full-size
map.

3D world (`world/`): one dungeon scene built from `layout.json` (hall, four arms,
eight combat rooms, four quiz and puzzle rooms, twelve bridges, roofs, lamps,
Siddhashila), the player cube, Guna followers, the walking camera, the small map.

Own-view modes (`modes/`, REQ-DUN-14, -15): fight, quiz panel, four puzzle rooms,
bridge side view. Each is its own small scene. `Router` fades out, shows the mode,
and fades back with the cube on the same spot.

Title animation (REQ-START-04, -05): the same dungeon scene with a scripted camera
path. Not a video file.

## 2.7 How the parts talk

One direction only:

```
 child presses  →  scene  →  Session  →  rules  (plain logic, tested)
                                 │
                                 ├→ SaveStore   (saves after room, fight, bridge)
                                 └→ result back to the scene  →  pictures + AudioHub
```

- A scene never changes the run by itself. It asks `Session`.
- `Session` never draws or plays sound. It sends a signal; scenes listen.
- `rules/` never knows a scene exists.
- Randomness (the karma's three moves, the random move lost) comes from one
  random-number source handed to the rules. Tests hand in a fixed one.

## 2.8 Keeping the game's tables and the simulator's tables the same

Today `tools/fight_sim/fight_sim.py` reads its energy table and karma table straight
out of `docs/COMBAT_DRAFT.md`. The game would read `game/data/`. Two copies can
drift. Three guards:

1. **`tools/checks/check_tables.py`** reads the tables in `COMBAT_DRAFT.md` and in
   `game/data/*.json` and prints every difference. Exit code 0 means none.
2. **A GUT test** holds the 49 numbers of REQ-MOVE-08 written out a second time and
   compares them with `energy_table.json`. A slip of the finger in one place fails
   the test.
3. **Same fights, both sides.** The simulator writes a file of worked fights
   (line-ups, picks, energy after each round). A GUT test plays the same fights
   through `fight_rules.gd` and must get the same energies. Note: the simulator
   treats a round with no move left as a full unshielded shed
   (`DECISION_LOG.md`, Q26 entry), which matches DEC-057 as Claude reads it.

---

# 3. Art from code (D10; REQ-LOOK-01 to -06)

## 3.1 Facts checked first

- On the web Godot 4 can only use its **Compatibility** way of drawing (WebGL 2.0).
  The two richer ways (Forward+, Mobile) do not run in a browser.
  Checked: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html
- In Compatibility these work: glow, fog (by distance and height), tone mapping,
  colour adjustment, soft ambient shading (SSAO), smoothing of edges in 3D (MSAA).
  These do **not**: volumetric fog, screen reflections, decals, light "projector"
  pictures, the high-range colour buffer. Lights: 8 omni and 8 spot lights on any one
  mesh ("can be increased").
  Checked: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
- Not verified: how well GPU particles run in Compatibility on the web. The design
  uses the simpler CPU particles to be safe.

**Choice:** the whole project uses Compatibility, on the web, in the exe and on the
Mac. Why: one look to build, one look to check against the video, and what passes on
the web passes everywhere.

## 3.2 How each thing is made

| Thing | Made from |
|---|---|
| Gunas (8) | **A small glowing light, not a cube** (DEC-099, 2026-11-28: "A small light"), in its karma's colour ("Its karma's colour"), with a pale halo for the four dark ones (Jnanavaraniya, Darshanavaraniya, Mohaniya, Antaraya). A boosted move glows in the same colour. Built as a small glowing ball with a see-through shell; no face |
| Cubes (player, karma) | A rounded-box mesh built in code. Face (eyes, mouth) from small flat shapes on the front, so faces can change (calm, "ouch" for the player only). Karma cubes: light outline and light face (REQ-KARMA-03). |
| Headgear (8) | Small meshes built from Godot's basic shapes (box, cylinder, cone, ball, ring) by one script per karma. The eight designs are Claude's and not approved one by one (REQ-KARMA-04). |
| Stone, wood, plaster, cloth, clouds | Pictures with relief drawn by our own scripts in `tools/art_gen/` and kept in `game/assets/textures` (changed 2026-12-26, DEC-118; before: noise made at start-up). Nothing from outside. |
| Rust (Anchor), jelly, stone (Rock), glow | Small shaders written in Godot's shader language, or material settings. Rock and Anchor kept far apart in colour (REQ-MOVE-15). |
| Hall, arms, rooms, roofs | Built from `layout.json` by a dungeon builder: floors, walls, door gaps, roofs that can fade (title animation). Repeated slabs drawn in batches so the browser has less to do. |
| Rope bridges | Planks and ropes laid along a line. The whole bridge turns about its length by the lean angle from `bridge_model.gd`. Lean bar drawn as a flat control. |
| Lamps | Post, bowl and a headgear on top, in the karma's colour. Lit: glowing material plus a small light. Kid-mode gold star: a flat star mesh. |
| Siddhashila, the three dots, the crescent | Meshes from code, placed north (REQ-DUN-10). |
| Puzzle pieces | Crates, levers, sweets, buttons, wall pictures, gates, sand timer, pads, the pack of shapes: basic shapes plus drawn signs. |
| Move looks (14) | One small script per move that moves, stretches, tints and adds effects to a cube (REQ-MOVE-14). Each is also used once on the new-move card. |
| Dust, sparkles, mist, light beams | CPU particles and see-through cones that add light, as the samples did. |
| Small map, full map | Drawn flat from `layout.json` and the run's state. Not a second camera, which would cost speed. |
| Buttons, cards, rings, energy dots | Godot's own controls with a theme made in code (rounded boxes, colours from the palette); the countdown ring and dots drawn by code. |
| Letters | A font is a file. Since 2026-12-06 (owner: "Yes, use Selawik"): Selawik, Microsoft's free look-alike of the video's Segoe UI, SIL Open Font License 1.1, in `game/assets/fonts` with its licence; `core/fonts.gd` picks the weight; Godot's built-in font fills in letters Selawik lacks. |

**Changed 2026-12-26 (DEC-119; Claude's choices, owner to review).** Pages are drawn over
the resting 3D dungeon; their boxes are `art/slab.gd` (tablet, well, glass or plain), and
their cubes are pictures of the 3D cubes from `art/portrait.gd`. A fight room has its own
camera (`WorldView.room_camera`; numbers `room_camera_...` in `tuning.json`).

## 3.3 How look C is reached

DEC-040: look C lives in the lights and materials, not in a colour filter laid over
the screen. In the sample video look C was "a colour grade on the dungeon and fights"
(`DECISIONS_SUMMARY.md` §18), so it has to be rebuilt, not copied.

- One `Look` part owns: the sky colour and soft all-round light, one sun-like light,
  the lamp lights, fog colour and distance, glow amount, tone mapping.
- Materials take their colours from `palette.json`, already in look C colours.
- Godot's own colour adjustment (brightness, contrast, saturation) is kept only for a
  small last trim, and its values are written in `tuning.json` so they are visible.
- **The check (DEC-040):** a "look check" scene puts the camera at fixed spots that
  match chosen still frames of `prototypes/karma_dungeon_full_gameplay_v2.mp4`. A
  screenshot from the **web** build is set beside each frame. The owner ticks each
  pair. This is a named playtest item to add, not an automated test.
- Honest limit: Godot's glow and fog are not the same sums as the sample's, and the
  web way of drawing lacks some effects (3.1). An exact match is not promised. The
  aim is "the owner accepts it side by side".

**Changed 2026-12-26 (DEC-118; Claude's choices, owner to review).**

- `art/paint.gd` is the one lit surface program: picture, relief, moss, rim light, glow,
  the stored lantern light and a film-like curve. `Shapes.mat` and `Shapes.surface` make
  it. Sky, clouds and glows are separate and unlit, which the browser prepares quickly.
- The lanterns' light is worked out by `tools/art_gen/bake_light.py` from the plan that
  `game/dev/dump_light.gd` writes: `light.png` (colour, four heights), `light_way.png`
  (direction) and `shore.png` (how near the clouds are to a wall). Run both again when a
  wall, lantern or standing thing moves, then import.
- `Dungeon.fade_roofs(list, alpha)` fades roofs with see-through copies of their surfaces;
  at 1 each roof has its own surface back. Used by the title and the ending.
- `WorldView.round_things` keeps the cube out of round things (`Dungeon.solids`); sizes in
  `palette.json` "look", "solid".
- `EndingView.rise_path` is the camera's way out of the hall: up first, then back.

## 3.4 What carries over from `prototypes/` and what does not

`prototypes/` holds Three.js pages (hall and dungeon walk, bridge, moves and fights,
puzzles, start screens, look test), Python helpers and the videos. They are
references (DEC-068, `CLAUDE.md`). They are not ported line by line.

**Carries over:**
- Numbers: speeds, sizes, timings, camera places (section 3.5).
- Colours: the eight karma colour codes (REQ-KARMA-02), cube colours, surface tints.
- Layout: where rooms, arms, bridges and lamps stand.
- The order of events in each screen and each move's look.
- The fight picks used in the video (`prototypes/final_gameplay/`), as a worked
  example for tests.

**Does not carry over:**
- Any Three.js or web-page code, and the recording tools.
- The way textures were painted (browser canvas); Godot noise replaces it.
- The screen-wide colour grade and the sample's bloom settings.
- The sample screens' fonts and page styling.
- Anything the later decisions changed: one Quiet Pad solve giving two moves; older
  scoring of puzzles. Owner, 2026-11-28 (DEC-090): "Newer rules win". The video
  stays the reference for the look and feel only.

## 3.5 Reading the numbers out of the samples (DEC-068)

The numbers are in the sample pages, for example `WALK = 2.2` and `RUN = 4.6` in
`prototypes/bridge_sample/index.html` line 139. They are in the samples' own units.

Step, early in the build: go through the sample pages once and write each number
into `tuning.json` with a note of the file and line it came from. Numbers that exist
only in the video and in no file (if any) are listed for the owner, not guessed.
Not done in this document, so that there are not two copies of the numbers.

---

# 4. Saving (D3; REQ-SAVE-01 to -07)

## 4.1 Facts checked first

- Godot keeps a game's files under a place called `user://`.
  - Windows: `%APPDATA%\Godot\app_userdata\[project name]`, or with the "custom user
    dir" setting `%APPDATA%\[name]`.
  - Mac: `~/Library/Application Support/Godot/app_userdata/[project name]`, or with
    the setting `~/Library/Application Support/[name]`.
  - Web: "a virtual filesystem stored on the device via IndexedDB", that is, inside
    the browser.
  Checked: https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html
- On the web, saving needs the browser to allow site data (cookies and IndexedDB). A
  private or incognito window keeps nothing. Godot's own test for "will this be
  kept?" can wrongly say yes.
  Checked: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html
- A browser keeps a site's data "as long as the origin is below its quota, the device
  has enough storage space, and the user doesn't choose to delete the data via their
  browser's settings". When the disk is nearly full the browser may delete the data
  of the sites used least recently, all of that site's data at once. Safari also
  deletes script-made data of a site not clicked on "in the last seven days of
  browser use" when its tracking prevention is on. A site can ask for "persistent"
  storage; Chrome and Edge grant or refuse without asking the user, Firefox shows a
  pop-up.
  Checked: https://developer.mozilla.org/en-US/docs/Web/API/Storage_API/Storage_quotas_and_eviction_criteria
- Not verified: whether two Godot games on the same web address share one store. All
  sites under `rahijaingithub.github.io` count as one site to the browser. To be
  safe every file of this game goes in its own folder with its own name.
- Not verified: whether a save written a moment before the browser tab is closed
  always reaches the browser's store. To test at the thin-slice step.

## 4.2 What is saved, in which file

All files are plain JSON text inside `user://karma_dungeon/`.

| File | Holds |
|---|---|
| `profiles/[id].json` | One child: id, name, cube colour, the order they were made; latest result; best score and best time, apart for kid mode and standard mode (REQ-SCORE-11); when each best was set, as a running count; the run in progress, or none |
| `settings.json` | Music volume, sound volume, mute, full screen. One for the computer, not one per child (DEC-101, 2026-11-28: "For the computer") |
| `meta.json` | Save version; the running count used for "earlier stays higher" |

One file per child, so a damaged file harms one child, not all 20 to 30.

**The run in progress** holds facts only (REQ-SAVE-02):
- mode; starting moves picked;
- moves held; which are boosted follows from the Gunas, so it is not stored twice;
- karmas defeated, **in the order defeated** (needed for Kevalgyan, REQ-KEV-01);
- whether Kevalgyan was reached;
- for each of the 12 bridges: crossed or not, and whether the first try has been
  used (REQ-BRIDGE-10);
- for each quiz and puzzle room: how many map stages are dimmed (it must be stored,
  because it stays dimmed when a move is lost, REQ-DUN-25);
- every item that has scored, with the points given (REQ-SCORE-08, -12); the score
  is their sum;
- combat seconds so far (REQ-SCORE-09);
- the last fight's four moves (REQ-FIGHT-17);
- whether the first-time hall message was shown (REQ-KEV-07);
- where the cube was at the last save. "Continue" puts it there (DEC-101,
  2026-11-28: "Where it last saved").

**The Hall of Fame** is worked out from the best score of each child in each mode,
sorted highest first, top ten, equal scores in the order they were set (REQ-END-05,
-06, -08; DEC-062). The order is kept by a running count, not by the computer's
clock, because a PC clock can be wrong.

**A removed player's place stays** (DEC-101, 2026-11-28: "No, it stays"; Claude had
suggested that it goes). So the Hall of Fame can no longer be worked out from the
profiles alone. Added for this, Claude's detail, not approved: when a player is
removed, their name, cube colour and best score in each mode are copied to a small
file `fame_kept.json`; the Hall of Fame is worked out from the profiles and that
file together.

**The removed child's name stays taken** (DEC-106, 2026-11-28: "No, it stays
taken"), and **there is no way to take a kept place off** (DEC-107: "No way in the
first version"). So the name check for a new player looks at the profiles and at
`fame_kept.json`. **A removed child with no Hall of Fame place frees the name**
(DEC-114, 2026-12-05: "yes, the name is free again"); such a child leaves nothing
in `fame_kept.json`.

## 4.3 When it is saved (DEC-065, REQ-SAVE-07)

- When a player is made or removed.
- When a run starts (mode and starting moves chosen) and when it is restarted.
- After every quiz answer and every puzzle solve ("every room").
- After every fight: won, lost or tied, with any move lost and the clock.
- After every bridge: crossed, **and also after a fall on the first try**, so that
  closing and opening the game cannot hand back a "first try".
- When the "Stop for now?" box is answered.
- When a run is finished: latest and best are updated, the run is cleared.
- When a setting changes.

Nothing is saved in the middle of a puzzle or a bridge. Opening the game again
puts the child back before it.

**A fight left in the middle (DEC-080, REQ-FIGHT-28).** Owner, 2026-11-28, "Use
your suggestion": in standard mode a fight left in the middle counts as lost; in
kid mode it costs nothing.

How the game knows:
- When a fight starts, the game saves a small mark in the run: "fight in
  progress", with the karma's name.
- When the fight ends (won, lost or tied) the mark is removed in the same save
  that records the result.
- When a run is opened and the mark is still there, the game was closed during
  that fight.
  - Standard mode: the fight is recorded as lost. Claude's reading, not confirmed:
    that means the lost-fight cost of REQ-MOVE-16 (one random move, only if 5 or
    more are held, never the last Shedding move) and new random moves for the
    karma (REQ-FIGHT-27).
  - Kid mode: the mark is removed. Nothing else changes.
- Then the mark is removed and the run is saved, so it cannot be charged twice.

The game cannot tell a child closing the game from a power cut or a browser that
crashed. All three leave the same mark. Owner, 2026-11-28 (DEC-087), on a power cut
or browser crash counting as a lost fight in standard mode: "Accepted".

**Esc inside a fight (DEC-086, 2026-11-28, "Use your suggestion").** In standard
mode the "Stop for now?" box warns "This fight will count as lost." before the
child confirms. In kid mode there is no warning and nothing is lost.
- So the box can be opened inside a fight, in both modes.
- Standard mode, child confirms: the fight is recorded as lost at once, the mark is
  removed, the run is saved, the game goes to the title page.
- Standard mode, child goes back: the fight carries on.
- **The combat clock stops while the box is open in a fight** (DEC-095,
  2026-11-28: "Clock stops while the box is open"; Claude had suggested that it
  keeps running). Note: a child can open the box to think without the clock
  running; the owner saw this and chose it.
- Kid mode, child confirms: the mark is removed, nothing is lost, the karma is
  still undefeated.

**The clock of a fight that was left** (DEC-101, 2026-11-28: "Yes, up to the last
finished round"). The game saves the combat clock after each round of a fight,
with the mark. Time inside the round that was never finished is not counted.

**Closing the game during the choose-4 pop-up** (DEC-101: "No, nothing is lost").
The mark is set only when the fight itself opens, after the pop-up. The pop-up time
of that visit is not counted (DEC-110, 2026-11-28: "If the game is closed during
the choose-4 pop-up, that pop-up time is not counted.").

**What the child sees on coming back: nothing, in either mode** (DEC-105,
2026-11-28: "Nothing in either mode"; Claude had suggested a line and the "Move
lost" card in standard mode). The fight still counts as lost in standard mode: the
loss is recorded when the run is opened, and the game goes on with no message.
Two things follow, noted and not changed:
- The line "You left the fight. It counts as lost." was approved as words
  (DEC-098) and is now never shown.
- In standard mode a child who held 5 or more moves may find one gone with no
  message saying why.

## 4.4 Writing safely

1. Write the new text to `[file].new`.
2. Read it back and check it parses.
3. Keep the old file as `[file].old`, then give `.new` the real name.

When reading: if the file cannot be read or fails its checks, try `.old`. If both
fail, set the bad file aside (it is renamed, never deleted), tell the child in plain
words that this character could not be opened, and carry on. The game never crashes
on a bad save. `CANONICAL_JOURNAL.md` §8 ranks "loses a child's saved progress" as
Critical, so this path gets its own tests (section 7).

Save files are only ever read as plain JSON. The game never loads a Godot resource or
script from the save folder. A hand-edited save can change a score, on that computer
only; it cannot run anything.

## 4.5 Versions

Every file carries `"save_version"`. Version 1 is the first release.

- A later release that changes the shape adds one small step "version 1 → 2" in
  `save_codec.gd`. Steps run in order. Each has a GUT test with a real old file.
- A file with a newer version than the game knows is left untouched and the child is
  told. (This happens if an old exe meets a newer save.)
- The save holds move names and karma names as plain names, not positions in a list,
  so a change to a data file does not scramble an old save.

## 4.6 The honest list for the web version

- **Characters live inside one browser, for one Windows user, on one computer.**
  Chrome and Edge on the same PC each have their own. Another Windows log-in has its
  own.
- **Clearing the browser's data deletes every character.** So does a PC set to wipe
  itself. A private window keeps nothing past its closing.
- **Safari on a Mac** may delete them after seven days without a visit.
- The game will ask the browser once for "persistent" storage, which lowers the risk
  of the browser clearing it by itself. It does not protect against a person
  clearing it. (Firefox would show a pop-up for this; to be judged at the thin-slice
  step.)
- **The web version and the exe on the same PC do not share characters** (REQ gap
  G-18). They are two separate stores. This design does not join them: joining needs
  either something online, which DEC-043 rules out, or a hand-made copy file, which
  nobody has asked for. Owner, 2026-11-28 (DEC-104): "Accept, show nothing".
- The exe keeps its files in a normal folder. An adult can copy that folder to keep
  it safe. Claude suggested the exe for the Paathshala for this reason. **The owner
  chose the web link there too (DEC-072, 2026-11-28).** So the Paathshala's 20 to
  30 characters live in one browser on one machine, and risk TR-02 applies to them.
  **Owner, 2026-11-28 (DEC-084): "I accept this risk".**
- The Paathshala has "digital board with websiye access and permission to connect
  to laptop" (owner, 2026-11-28). The board's browser and each laptop's browser
  are separate stores. Children's characters will be on whichever one was used.
  Claude's note, not a decision: use the same machine and browser every time.

## 4.7 Names (DEC-064, REQ-START-26)

- Up to 12 letters. Two children on one computer may not have the same name.
- "The same" is judged ignoring capitals and spaces at the ends, so "Mira" and
  "mira " clash.
- With a controller the name is picked from a letter board on screen.
- A name may hold "A to Z, 0 to 9 and space" (DEC-101, 2026-11-28). The letter
  board shows the same. Small letters are allowed and shown as typed; two names count
  as the same if they differ only in capitals (DEC-110, 2026-11-28). Claude's
  reading, not confirmed: numbers and spaces count toward the 12.
- A removed child's name stays taken (DEC-106; section 4.2).
- The words shown: "That name is taken. Try another." and "Type a name first."
  (approved, DEC-098).
- The search bar (REQ-START-09) finds any name that contains the typed letters,
  ignoring capitals.
- A name is shown as plain text only, never read as formatting.

## 4.8 The Hall of Fame stays on each computer (DEC-078)

Owner, 2026-11-28: "Each computer keeps its own". This closes `TASKS.md` Q36. No
shared file updated by hand is built. The Hall of Fame is worked out from the
profiles on that computer (4.2), and nothing is read from the web.

---

# 5. Sound (D4; REQ-SND-01 to -09)

## 5.1 Facts checked first

- Godot reads WAV, Ogg Vorbis and MP3. It suggests WAV for short repeated effects and
  Ogg Vorbis for music, and notes that many compressed sounds at once can load a web
  or phone processor.
  Checked: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_audio_samples.html
- On the web, since Godot 4.3, sound plays in "Sample mode" by default. In that mode
  sound effects on a bus (echo, filters) do not work. Some browsers refuse to play
  any sound until the person has clicked or pressed a key; Godot suggests asking for
  a click or key press first.
  Checked: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html
- Godot can make sound live from a script (AudioStreamGenerator), but its own page
  says: "Due to performance constraints, this class is best used from C# or from a
  compiled language". So live-made sound in GDScript is not used.
  Checked: https://docs.godotengine.org/en/stable/classes/class_audiostreamgenerator.html
- Godot can speak text with the computer's own voices (Windows, Mac, web). It is off
  until switched on in the project. Voices differ from computer to computer; on the
  web "some of the voices depend on web services" and may be slow to start.
  Checked: https://docs.godotengine.org/en/stable/tutorials/audio/text_to_speech.html
- Piper, a free offline voice program: its current code is under the GPL-3.0 licence;
  each voice has its own licence. The Hindi voice "pratham" is CC BY-NC-SA 4.0
  (credit, non-commercial, share alike). The US English voice "lessac" points to its
  data set's own terms.
  Checked: https://github.com/OHF-Voice/piper1-gpl/releases ,
  https://huggingface.co/rhasspy/piper-voices/raw/main/hi/hi_IN/pratham/medium/MODEL_CARD ,
  https://huggingface.co/rhasspy/piper-voices/raw/main/en/en_US/lessac/medium/MODEL_CARD
- Not verified: that sound files made with a GPL program are themselves free of the
  GPL (the GNU page that answers this could not be opened today).
- Not verified: any voice, in any program, whose licence clearly allows passing the
  files on **and** that says the karma names properly. None was found today.

## 5.2 Music and sound effects

**Made by our own code, ahead of time.** A script in `tools/sound_gen/` builds each
sound from simple waves and writes a file. No downloaded sounds, no recorded sounds,
no account. Because the script is ours, the files carry no one else's licence.

- Effects: short shapes of tone and noise (a soft pluck, a whoosh, a chime).
- Music: tunes written as notes in the script, played by simple made-up
  instruments: a plucked string, a breathy flute-like tone, a bell, a soft hand drum,
  a drone. These are meant to hint at the approved common thread (bansuri, santoor,
  tabla, tanpura, temple bells; `SOUND_DRAFT.md` §1). **They will not sound like the
  real instruments.** DEC-037 accepts computer-made sound for now.
- The four arm tracks: one tune, four lead sounds (`SOUND_DRAFT.md` §2 note).
- Since 2026-12-26 (DEC-120) the music has its own script, `make_music.py`; the effects
  stay in `make_sounds.py`, which borrows its plucked string. Every track goes round
  without a gap, because the end of its last notes and echo is laid over its beginning.
- The owner listens to samples and ticks them before the full set is made. Without
  approved samples nobody can say later that a sound "differs from the approved
  sample".

What the script needs to run on this PC (Python, and a tool to write `.ogg`) is
checked at the sound step. Not verified today.

**File names and format:** exactly those in `SOUND_DRAFT.md` §2 to §5, `.ogg`
(approved with the list, 2026-11-22), in `assets/audio/music` and `assets/audio/sfx`.
`sounds.json` maps each game moment to a name. The loader looks for the name, so if
the speed test ever shows that short effects should be WAV on the web, that is a
change of files, not of code. It would also change approved file names, so it would
be asked first.

**Counts** (`SOUND_DRAFT.md` §6): 12 music files and 79 sounds approved; 8 karma
tunes; the six extra sounds of `SOUND_DRAFT.md` §5 (DEC-102, 2026-11-28: "Approve
all six"); one new soft chime for Clear Lane (DEC-102, below). 28 speech files are
not in the first version (DEC-075).

**Decided 2026-11-28 (DEC-102):**
- A karma's tune plays when the cube enters that karma's combat room, and once
  more, slower and brighter, when its lamp lights ("Use your suggestion").
  It plays every time the cube enters the room (DEC-110, 2026-11-28).
- Clear Lane ("Use your suggestion"): one new soft chime when the lane turns
  green; the far pad uses the "puzzle solved" sound; a bump uses the "room
  resets" sound. The new chime needs a file name; Claude's proposal, not
  approved: `puzzle_lane_green.ogg`.
- Speech details (language, accent, who records): "Leave until speech is added".

## 5.3 Spoken words (REQ-SND-08, REQ-QUIZ-11)

28 lines: 8 karma names, 4 kid-mode questions, 16 kid-mode choices. Language, accent
and when each plays are not decided (gap G-11). Three ways, none needing an account:

| Way | How | Good | Bad |
|---|---|---|---|
| **A. Files made ahead by an offline voice program** | Run once on this PC; save 28 files under the approved names | Same voice on every computer; follows the sliders; follows the missing-file rule | A voice with a clean licence must be found and read line by line; names like "Jnanavaraniya" may come out wrong; a wording change means making that file again |
| **B. The computer's own voice, live** | Godot asks Windows, the Mac or the browser to speak the text | No files, no licence question | A different voice on every computer; may be missing or slow on the web; names likely said wrongly; not the same as "a file that may be missing" |
| **C. A person records them later** | Owner or a teacher speaks 28 lines into a phone | Right pronunciation; no licence question | Not computer-made; DEC-037 says computer-made "for now" |

**Decided, 2026-11-28 (DEC-075): "No speech in the first version".** None of the
three ways is built now. What the design keeps:
- `AudioHub` knows the 28 file names of `SOUND_DRAFT.md` §4 and plays any of them
  that is there. With none there, it is silent (REQ-SND-01). So recorded files can
  be dropped into `assets/audio/speech/` later with no change to the code.
- Text-to-speech is left switched off in the project.
- The kid-mode quiz shows its words as always. The line "This is Jnanavaraniya
  karma." after a right choice is shown on screen (REQ-QUIZ-08).
- "Nothing is told by sound alone" (REQ-SND-02) is untouched: with no speech, every
  word reaches the child by the screen only.
- Side by side, so it is visible: the owner asked for spoken words on 2026-11-22
  ("Both"); on 2026-11-16 the owner said "All kids can read."; on 2026-11-28 "No
  speech in the first version". The newest wins (DEC-023). For the youngest
  children one kid-mode help is missing in the first version; this is part of risk
  R-02, checked at the playtest.
- No language or accent was given. It is asked again when speech is added (gap
  G-11).

Kept as history, Claude's suggestion before the answer: **A**, tried first with a
short sample for the owner's ear, and
only with a voice whose licence has been read and allows the files to be passed on.
If no such voice passes, fall back to **B** or leave speech silent for the first
release and use **C** later. Leaving it silent breaks no rule of play, because every
spoken word is also written on screen (REQ-SND-02) and the game must work with any
sound file missing (REQ-SND-01); it would leave REQ-SND-08 unmet, so it is the
owner's call (question T4; answered by DEC-075, above).

## 5.4 How the game plays sound

- `AudioHub.play("quiz_right")`. The hub looks the name up. **If the file is not in
  the build, nothing plays and nothing breaks** (REQ-SND-01). Sound files are never
  wired into scenes directly, because a scene that points at a missing file fails to
  open.
- Three volume groups: music, sounds, speech. Speech follows the "sounds" slider
  (Settings has two sliders and a mute, REQ-START-02).
- Kevalgyan layer (REQ-SND-06): a second music player started together with the
  track, silent until Kevalgyan. On a bridge the music volume is lowered. Volume
  only, because effects on a bus do not work on the web (5.1). Not verified: that two
  players stay exactly in step on the web; to try at the sound step.
- **Changed 2026-12-26 (DEC-120; Claude's choices).** One track melts into the next over
  0.9 s on two players; the bridge's lowering takes 0.6 s and the Kevalgyan layer comes in
  over 2 s. The layer has no beat, so it plays on through a change of track and need not
  keep in step. The hall and the arms go on from where they were left. The web unpacks a
  whole track at its first play (65 to 129 ms each in Chrome on this PC), so the five
  walking tracks are unpacked while the dungeon loads.
- **Songs, 2026-12-30 (DEC-121).** `AudioHub.SONGS` names two songs and the soft track of
  the same page. A song starts at full loudness. The title song loops; the winning song does not, and
  `_process` moves on when it ends. With no song file the soft track plays at once. The title song is unpacked while the game starts.
  Unpacked tracks are kept in `AudioHub.unpacked`: before, nobody held them, so the web threw
  them away and unpacked them again as they began (measured in Chrome on this PC: the title song
  323 ms before, 72 after; the hall 147 before, 27 after). The halls had this since 2026-12-26.
- **First click rule on the web:** the title page is silent until the child's first
  key press or click, then the music starts. No extra "click to start" screen is
  added. Owner, 2026-11-28 (DEC-104): "Accept the silence".
- **Nothing by sound alone** (REQ-SND-02): every moment in `sounds.json` that tells
  the child something must name the picture or words that tell the same thing. A GUT
  test fails if that field is empty. Spoken lines are always shown as text.

---

# 6. Platforms and release (D7; REQ-PLAT-01 to -08)

## 6.1 Web version

**Facts checked** (all from
https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html
unless another address is given):

- Compatibility drawing only (WebGL 2.0). Godot does not support WebGPU.
- Web exports can be made with or without "threads". **With threads** the web host
  must send two special headers (Cross-Origin-Opener-Policy: same-origin and
  Cross-Origin-Embedder-Policy: require-corp). **Without threads** is supported since
  Godot 4.3 and is now the default; it needs no headers, is somewhat slower, and
  sound in the other play mode has more delay.
- Not verified from a GitHub page: that GitHub Pages cannot send those headers. Its
  limits page says nothing about custom headers. The design does not need them.
- GitHub Pages squeezes files on the way to the browser (gzip). The big engine file
  shrinks "to around a quarter of its original size".
- A controller is not seen until a button on it is pressed. Its buttons may be mapped
  wrongly, depending on the browser, the system and the controller. It needs a secure
  (https) page; GitHub Pages is https.
- Full screen can only be entered in answer to a click or key press. The full-screen
  tick box on the title page (REQ-START-03) is a click, so this fits.
- Godot recommends Chrome-like browsers or Firefox, and says Safari has WebGL 2.0
  problems the others do not.
- C# cannot be used on the web. GDScript (DEC-036) can.
- Size: no official figure was found. People report the engine file at roughly 20 to
  27 MB before squeezing for older Godot 4 versions
  (https://github.com/JohannesDeml/Godot-Web-LoadingTest), and one forum report of
  19 MB going to 5 MB with gzip
  (https://forum.godotengine.org/t/wasm-de-compression-is-this-really-working-or-am-i-getting-it-wrong/71728).
  These came from a web search, not read page by page. Not verified for 4.7 or 4.8.
  It is measured at step 0.
- GitHub Pages limits: a site up to 1 GB; a soft limit of 100 GB of traffic a month;
  a soft limit of 10 builds an hour (not for a GitHub Actions build). It may not be
  used for a business or for taking passwords or payments; this game does neither.
  Checked: https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits

**Export settings:** renderer Compatibility; threads off; the page named
`index.html`; the test add-on and `tests/` left out of the build;
a small "Licences" link in the bottom-right corner of the web page, over the game
picture (DEC-115, 2026-12-05: "It can stay there"; this replaces "under the game"
of DEC-079 for the web page);
Quit returns to the title page
(REQ-START-25).

**Publishing. Decided, 2026-11-28 (DEC-074, "Use your suggestion"): way 1.** GitHub
builds, tests and publishes the game by itself on every push. Way 2 is kept in the
table as history.

The owner's steps to switch Pages on, once (from the GitHub page checked below):
1. Open `https://github.com/rahijaingithub/KarmaDungeon` and sign in.
2. Click **Settings** (top row of the repository).
3. In the left list click **Pages**.
4. Under "Build and deployment", at **Source**, choose **GitHub Actions**.
5. That is all. After Claude's next push, the "Actions" tab shows the build
   running, and the Pages screen shows the link when it is done.
6. Later, once, on the same Pages screen: tick **Enforce HTTPS** if it is not
   ticked.
Not verified: the exact wording of these buttons on the day; GitHub changes its
screens from time to time.

The two ways as they were set out:
Checked: https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site

| | Way 1: GitHub builds it (suggested) | Way 2: built here, uploaded |
|---|---|---|
| How | A small recipe file in the repository (`.github/workflows/`). On a push, a GitHub machine gets Godot, runs the tests, makes the web build and puts it on Pages | The web build is made on this PC and pushed to a separate branch; Pages serves that branch |
| Owner does once | Repository → Settings → Pages → Source: "GitHub Actions" | Repository → Settings → Pages → Source: "Deploy from a branch" |
| Build files in git | No | Yes, on that branch. This clashes with `CLAUDE.md` "Never track build output" and with `.gitignore` (`*.wasm`, `*.pck`) |
| Tests | Run every time, before anything goes live | Only if remembered |
| Depends on | GitHub's build service and Godot's download site staying as they are | This PC |
| Cost | Free: "Standard GitHub-hosted runners in public repositories" are free. Checked: https://docs.github.com/en/billing/concepts/product-billing/github-actions | Free |

Note: Pages can also serve a `/docs` folder, but `docs/` here holds the project
documents, so that choice is not usable.

The link is `https://rahijaingithub.github.io/KarmaDungeon/`. (Written first as "not
verified until Pages is switched on". **Found 2026-11-28:** the owner switched Pages
on; GitHub run 46206253334 ran the tests, the build and the publish and succeeded;
the link works and its files answer 200.)

During the build the link shows work in progress, since no child has the link yet
(DEC-033 gives it to the volunteer at release). From the release on, the link is
only updated on purpose, from a named version.

**Owner by hand for the web:** switch on Pages (once, steps above); open the link and
tick at each step; keep the GitHub account safe (section 7.6).

## 6.2 Windows exe

- Made on this PC from the same project with Godot's export templates (a free
  download inside Godot). One `.exe` with the game data inside it; Godot allows this
  up to about 3.89 GB.
  Checked: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html
- 64-bit (x86_64), the usual PC kind. The Paathshala plays by the web link (DEC-072), so this matters only
  for home PCs.
- Not signed. Signing needs a bought certificate. Not verified: Windows may show a
  blue "Windows protected your PC" box the first time a downloaded, unsigned exe is
  run; if it does, written steps ("More info", then "Run anyway") go with the exe.
- Where the exe comes from (DEC-104, 2026-11-28): "Both": a download on the game's
  GitHub page, and a USB stick. No new account is needed for a download kept on
  the repository's own "Releases" page.
- Quit closes the game (REQ-START-25).

**Owner by hand:** run the exe once on a PC that has never run it (Playtest 2). The
Paathshala plays by the web link (DEC-072), so the exe is not needed there.

## 6.3 Mac version (Q38, REQ gap G-19)

**Facts checked:**
- A Mac app can be exported from Windows. As a **zip** (a `.dmg` can only be made on
  a Mac). Godot's own templates make a "Universal 2" app for both Intel and Apple
  chips. An app exported from Windows as a bare folder loses its "may run" flag; the
  zip avoids that.
- Signing choices: with an Apple Developer ID (from Windows through a tool called
  rcodesign), or Godot's built-in "ad-hoc" signing with no ID. "To notarize an app,
  you must have a valid Apple Developer ID Certificate."
  Checked: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html
- "By default, macOS will run only applications that are signed and notarized." For
  an app that is not, the parent must allow it by hand.
  Checked: https://docs.godotengine.org/en/stable/tutorials/export/running_on_macos.html
- Apple's own steps today: try to open the app; then Apple menu → System Settings →
  Privacy & Security → Security → "Open Anyway" → type the Mac's password. The button
  is there for about an hour after the try.
  Checked: https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unknown-developer-mh40616/mac
- Not verified: the price of Apple's developer membership (about US$99 a year from
  general knowledge; Apple's page did not show a price today). It is a paid Apple
  account either way.
- A GitHub machine running macOS can make and start the app for free in a public
  repository (same billing page as above). Nobody sees its screen.

**The clash:** an app that opens with no warning needs a paid Apple account. The
owner has said no accounts (DEC-043). So the honest choices are:

| Choice | What a Mac family does | What it costs |
|---|---|---|
| **M1. Unsigned Mac app (zip) with written opening steps** (suggested, together with M2 as the easy way) | Downloads the zip, opens it, meets Apple's warning, follows five written steps once | Nothing. But the steps need the Mac's password and some nerve. Apple may change the steps in a new macOS |
| **M2. Mac users play the web link** | Opens the link in Chrome or Firefox on the Mac. Nothing to install | Nothing. Saving is the browser's (section 4.6). Whether this counts as "the Mac version runs" (DEC-069) is for the owner to say |
| **M3. Paid Apple account, signed and notarized app** | Double-clicks, it opens | A yearly fee and an Apple account. Ruled out by "no accounts" unless the owner says otherwise |

**Decided, 2026-11-28 (DEC-073): "Both options should work."** Claude's reading, not
confirmed: M1 and M2 are both made. M3 is not. **Nobody is named to try the download
on a Mac.**

**Decided, 2026-11-28 (DEC-085): "Ship it untested, as a written risk".** The
written risk:
> The Mac download is made on a Windows PC and given out without anyone having
> opened it on a Mac. It may fail to open, may be stopped by Apple's warning in a
> way the written steps do not cover, or may look or play wrongly. Nobody will
> know until a Mac family tries it. A GitHub Mac machine starting it shows only
> that it starts there. Mac families can always use the web link instead.

So that a family is not left stuck: the page with the download says in plain words
that it has not been tried on a Mac and that the web link is the sure way.
(Approved, DEC-110, 2026-11-28.)

**What "the Mac version runs" means now (DEC-093, 2026-11-28, "Use your
suggestion"):** it counts as done when the Mac download builds without errors and
the web link works as the fallback, with the risk written down. The risk is the
text above. Note: "the web link works" can be checked on this PC; on a Mac it
cannot, for the same reason as the download.

**Testing with no Mac: it cannot be done here.** Not by the owner, not by Claude.
What can be done:
- A GitHub Mac machine makes the app, starts it and runs the automated tests on it.
  That shows it starts and the rules work on a Mac. It does not show how it looks,
  sounds or feels, and it does not meet Apple's warning (the warning is for files
  downloaded by a person).
- **One person with a Mac** opens the zip by the written steps and runs the playtest
  item "2b" once before release. Without that person, "the Mac version runs" cannot
  be ticked honestly, and the owner would have to drop it or accept it untested in
  writing. (Written before the answer. The owner chose the second: DEC-085, above.)

**Owner by hand:** nothing before release. If a Mac family reports back, write
down what they saw.

## 6.4 One renderer, three builds

All three builds use the same drawing method and the same data. Per-platform
differences are kept to: Quit (REQ-START-25), where saves live (section 4), the first
click before sound (web), and full screen (web needs the click).

---

# 7. Tests (D11)

## 7.1 Facts checked first

- GUT runs from a command line:
  `godot -d -s --path "<project>" addons/gut/gut_cmdln.gd` with options such as
  `-gdir=res://tests`, `-ginclude_subdirs` and `-gexit`. "0 will be returned if all
  tests pass and 1 will be returned if any fail."
  Checked: https://gut.readthedocs.io/en/latest/Command-Line.html
- Godot has `--headless` ("Useful for servers and with `--script`") and
  `--export-release`, which needs the export templates and a preset in
  `export_presets.cfg`.
  Checked: https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html
- Was not verified: GUT's page does not mention `--headless` or Windows.
  **Found at build step 0, 2026-11-28, on this PC:** with Godot 4.7.2-stable and
  GUT 9.7.1, GUT runs with no window on Windows; 6 of 6 tests pass; a failing
  test gives exit code 1.
- **Found at the same time:** the `-d` flag in the command above makes Godot stop
  and wait for typing when a script has an error. So the project's own command
  leaves `-d` out: `bash tools/run_tests.sh`. Godot must also read the project
  once first (`--import`), which that script does.

## 7.2 How tests are run

- On this PC: one command (a small `run_tests` script) → pass or fail with an exit
  code. Before every commit of game code (Definition of Done item 2, `CLAUDE.md`).
- On GitHub (if publishing way 1): the same command runs before the web build is put
  on the link. A failing test stops the publish.
- Inside Godot: GUT's own panel, for the builder.

**The tidy-code check (DEC-113).** Owner, 2026-12-05: "You decide the tool to use.
No need for my approval." Claude chose Godot's own check; no extra program.
- `game/project.godot`, section `[debug]`: the 37 Godot code warnings that are on
  by default are set to count as errors. The test add-on in `game/addons/` is left
  out by Godot's default rule for that folder.
- `bash tools/check_code.sh` reads every game code file (not `addons/`) with
  Godot's `--check-only` and fails if any file has an error. Exit code 0 means
  every file is clean.
- GitHub runs it before the tests ("Check the code is tidy" in
  `.github/workflows/web.yml`), so an untidy file stops the publish too.
- Found on this PC, 2026-12-05: clean files pass (exit 0); an unused variable put
  in on purpose is caught (exit 1). **Passed on GitHub on 2026-12-05 (run 47484184857).**

## 7.3 What is tested automatically (GUT)

All of `game/rules/` and the data files, with no window:

| Area | Tests |
|---|---|
| Data files | Every file loads and passes its checks; 14 moves, 8 karmas, 4 rooms; every move is given by exactly one room source (REQ-MOVE-04); the 49 table numbers match REQ-MOVE-08; karma colours match REQ-KARMA-02 |
| Fight rules | Each rule REQ-FIGHT-05 to -10, one test each; Heal before loss and never above 6; tie; more energy wins; a round with no move left (DEC-057) |
| Boosts | All of `COMBAT_DRAFT.md` §4a: every Shedding move against every Shielding move, with neither, either and both boosted; "block first" (table 2 → 0, table 3 → 3) |
| Line-ups | At least one Shedding, at most three Shielding; no Shedding move → no entry; pop-up only above 4 moves; time-out with and without a full last line-up (DEC-045) |
| Karma | Signature always present and boosted; the other three from the right seven; new set each try with a fixed random source; never stronger with more Gunas |
| Losing moves | Standard mode only; only with 5 or more; never the last Shedding move; kid mode nothing; tie nothing; quiz strip may take any move |
| Rewards | The whole room table; already held gives nothing; one solve never gives two moves (DEC-049); a lost move can be won back in its room |
| Scoring | Every value in REQ-SCORE-01 to -07; each move scores once (DEC-058); bridge first try only; kid and standard bridge values, before and after Kevalgyan; time bonus never below 0; points never taken away |
| Kevalgyan | The four right karmas first, in every order → yes; any other first four → no, for the whole run |
| Map state | Stages by room (3 or 4); held on entry counts (DEC-052); stays dimmed (DEC-060) |
| Starting moves | Only the six basic; defaults for none picked and for one picked (DEC-059) |
| Names and Hall of Fame | 12 letters; same-name clash; top ten per mode; once per child; earlier stays higher |
| Saving | Save then load gives the same run, for a fresh run, a mid run and a finished run; a cut-off file; an empty file; nonsense text; an old version brought up; a newer version left alone; 30 profiles |
| Bridge and puzzle models | A cube standing still settles; past the limit flips; fall returns to the start end; crates cannot enter a wall or another crate; a touched sweet sends the cube back; gates shut on their share of sand; any press drains the pad (DEC-063); a bump in the lane sends back and loses nothing |
| Whole run, rules only | One scripted run from two starting moves to Moksha, with the final score worked out by hand in the test |
| Against the simulator | The same worked fights give the same energies (section 2.8) |
| Sound list | Every name in `sounds.json` is in `SOUND_DRAFT.md`; a missing file plays nothing and breaks nothing; no meaning-carrying sound without its on-screen twin |

## 7.4 The minimum (DEC-076)

**Decided, 2026-11-28 (DEC-076, "Use your suggestion").** The suggestion as shown on
the checklist: "every game rule has an automatic test; the energy and boost tables
are checked cell by cell; damaged and old saved games are tested; nothing is
published while a test fails; everything else has an item on the playtest
checklist." The five points below are Claude's fuller wording of the same thing:

1. Every build-list item that is a **rule of play or of saving** has at least one GUT
   test that carries its REQ number in its name. That is the groups MOVE (rules),
   FIGHT (rules), KEV, SCORE, QUIZ (rules), PUZ (rewards and models), SAVE, MODE, and
   the rule items in START, DUN, BRIDGE and END listed in 7.3.
2. The energy table and the boost table are tested **cell by cell**, not by sample.
3. Saving has the damaged-file and old-version tests of 7.3.
4. **No release, and no update of the link, with a failing test.**
5. Every other build-list item has a named item in `docs/PLAYTEST_CHECKLIST.md`
   (Definition of Done item 3, `CLAUDE.md`).

Why this and not a percentage: a figure like "80 percent of the code" would be a
number Claude made up, and a tool to measure it for GDScript is not part of what was
checked today (not verified). Counting rules is something the owner can read: each
REQ either has a test or a playtest item, and section 10 shows which.

Why rules get the automated tests: they are where a slip teaches a child something
wrong or loses their progress (the two Critical cases in `CANONICAL_JOURNAL.md` §8),
they never depend on a screen, and they can be checked in seconds.

## 7.5 What stays manual (`docs/PLAYTEST_CHECKLIST.md`)

How things look, sound and feel; every screen's layout; the three ways to control the
game on real devices; opening the link; starting the exe and the Mac app; the title
animation; look C side by side; play by children. The five pass and fail lines for
the playtest with children are approved (DEC-100, 2026-11-28) and are in
`docs/PLAYTEST_CHECKLIST.md`. Most build-list items read "Check:
none yet" (REQ gap G-22); the checks are written step by step, in the build step that
makes each point (DEC-091, section 9). New items
this design needs: look C pairs (3.3); web saving survives closing the browser;
controller in the browser; first-click sound; Mac opening steps; the speed measure
(section 8).

## 7.6 Security check for a public web game

What there is to protect is small, and it is said plainly: no server, no accounts, no
payments, no messages between players, nothing sent anywhere. The only personal data
is a first name and scores, kept on the child's own computer.

The check, run before each release and written down with its date:

1. **Nothing secret in the repository or the build.** No passwords, keys or signing
   files (`CLAUDE.md`; `export_credentials.cfg` is already ignored). Look through the
   files and the git history once.
2. **The game talks to no one.** Search the code for anything that opens a web
   address or calls the browser. In the browser's own network list, a full run shows
   only the game's own files being fetched from the GitHub link.
3. **Saves are read as plain data** (section 4.4): never a script or a Godot resource
   from the save folder; names shown as plain text; a broken or hand-edited file
   cannot crash the game.
4. **Only what is needed is shipped.** The test add-on, tests, tools and documents
   are left out of every build.
5. **Other people's code and its licences.** Godot (MIT; its licence text must be
   included "somewhere in your game", a link to godotengine.org/license is accepted;
   third-party notices in Godot's COPYRIGHT.txt should go with the game).
   Checked: https://docs.godotengine.org/en/stable/about/complying_with_licenses.html
   GUT (MIT, not shipped). The built-in font. Selawik (SIL Open Font License 1.1;
   its licence text is added to the Licences file by `core/make_licences.gd`). No voice is used in the first version
   (DEC-075). **Where the notice goes is decided (DEC-079, 2026-11-28, "Use your
   suggestion"):** a small "Licences" line on the web page and a text file beside
   the exe. On the web page it sits in the bottom-right corner, over the game
   picture (DEC-115, 2026-12-05: "It can stay there"); the title page is not touched. Claude's reading, not
   confirmed: the Mac download gets the same text file.
6. **The GitHub account is the one key.** Whoever can push to the repository can
   change what every child gets. So: only the owner can push; two-step sign-in is on
   for the account; if GitHub builds the site, the recipe has only the rights it
   needs and uses GitHub's own building blocks, with Godot fetched from its official
   download.
7. **Shared computer.** Anyone at that computer sees every child's first name and can
   play as any of them. This follows from "no login" (DEC-043) and is accepted there;
   it is written here so it is not a surprise.
8. **The page is https only** (a Pages setting, "Enforce HTTPS").

---

# 8. Speed target (D12)

**This section is Claude's definition under the owner's delegation (DEC-077). The
numbers are Claude's. They are tuned by measurement.**

## 8.1 What the owner said

Owner, 2026-11-28, checklist item tq_speed, note: "Check and read Path to Moksha
notes to make sure we do not have fps issue. It seems different pcs may show fps
issue and I do not want game to look slow or lagging. You define fps accordingly"

The owner's rule is: **the game must not look slow or lagging, on different PCs.**
Everything below serves that.

## 8.2 What the Path to Moksha notes record

Read on 2026-11-28 by the coordinator, not by the writer of this section:
`Path to Moksha/CLAUDE.md`, `docs/DECISION_LOG.md`, `docs/PLAYTEST_CHECKLIST.md`,
`version 2/docs/ARCHITECTURE.md`.

- **No frame-rate fault across PCs is recorded there.** The owner may have seen
  one that was never written down.
- What they do record: a cap of 60 pictures a second; "Physics are frame-rate
  independent (dt * 60 scaling). Keep it that way."; tests of the real physics
  at 60 and at 30 pictures a second; a playtest on a machine that is not the
  development machine, once per release.

The definition below takes each of those four habits over.

## 8.3 The definition

**(a) The target (REQ-PERF-01).** Aim: 60 pictures a second. Floor: never under 30
on the fixed test walk. The walk: the title animation, the Central Hall with all
eight lamps lit, one bridge, one fight with a boosted move, Room 4. A test build
records the lowest and the average over the walk and shows them at the end.

**(b) Time, not pictures (REQ-PERF-02).** All movement and all timers go by time.
A slow PC draws fewer pictures; the cube still crosses the room in the same
number of seconds, the sand timer still runs as long, and the 20-second rings
still take 20 seconds.

**(c) The game looks after itself (REQ-PERF-03).** It watches its own speed. Under
45 pictures a second for 3 seconds, it steps costly effects down. There is no
setting for this on screen: owner, 2026-11-28 (DEC-089), "No line; the game decides
by itself".

**(d) The Low look is approved first (REQ-PERF-04).** Look C is approved only at
full quality. Before any build ships with a Low level, the owner sees a picture
of Low beside High and ticks it.

**(e) Measured on this PC only (REQ-PERF-05).** Owner, 2026-11-28 (DEC-094): "This PC
only, risk accepted". This replaces the earlier "(e) at least one other PC" of
DEC-077's definition. The accepted risk: nobody knows how the game runs on a
slower machine until someone plays it there.

## 8.4 How (b) is built in Godot

Facts checked: Godot calls one function every picture, at a rate that "depends on
your application's framerate", and another at fixed steps: "By default, it's set
to run 60 times per second." For movement, "you should always multiply a speed
value by `delta`" (delta is the time since the last call).
Checked: https://docs.godotengine.org/en/stable/tutorials/scripting/idle_and_physics_processing.html
That page names the setting "Physics -> Common -> Physics Fps". Not verified: its
name in the newest Godot, and what Godot does when a PC is too slow to keep up
with the fixed steps.

Rules for the builder:
1. The cube, the bridge swing, the sweets, the sand and the pad advance in the
   fixed step, left at Godot's default of 60 a second.
   Changed 2026-12-23 (DEC-117; Claude's proposal, not approved): the walking cube
   and its camera in the dungeon (`WorldView`) advance once for every picture
   drawn, in slices of at most 1/60 s (`WorldView.STEP_MOST`, `walk_step`). Each
   slice is the old fixed step, so speeds, walls, doors and bridge ends work the
   same at any picture rate; on a screen faster than 60 pictures a second the cube
   and the camera no longer stand still on some pictures. The bridge crossing and
   the puzzle rooms still use the fixed step.
2. Every speed is "units per second" in `tuning.json` and is multiplied by the
   step time. Every timer adds up seconds.
3. **No counting of pictures anywhere.** Nothing happens "every N frames" or
   "after N frames". Animations run on Godot's time-based tweens.
4. The models in `rules/` (bridge, four puzzles) take the step time as an input.
   They never read a clock.

The test (GUT): each model is run for the same number of seconds twice, once in
steps of 1/60 second and once in steps of 1/30 second, with the same inputs.
- Things that are yes or no must be **the same**: flipped or not, gate made or
  missed, sweet touched or not, pad full or not, timer ended or not.
- Positions must agree within a small margin written in the test. They cannot be
  equal to the last digit, because the sums are done in bigger steps. If a
  yes-or-no result ever differs, that is a failed test, not a tuning matter.
- The fight rules, scoring and the other turn-based rules do not use time at
  all, so they are the same at any speed by construction. The combat clock is the
  one timed thing in a fight and has its own test.

## 8.5 How (c) is built: the levels

What costs most on the web way of drawing, by Claude's judgement (to be measured
at step 3, not assumed): shadows; glow; the soft ambient shading; edge smoothing;
many lights on one surface; see-through layers on top of each other (mist, light
beams, dust); the size of the 3D picture itself.

| Level | What is on |
|---|---|
| High | Full look C, as approved |
| Middle | Glow, ambient shading and edge smoothing off; half the dust and sparkles; shadows from the main light only |
| Low | As Middle, and: no shadows; lamp lights replaced by glowing lamps; mist and light beams thinned; the 3D picture drawn smaller and stretched to the window |

- The game starts at High. Under 45 for 3 seconds: one level down.
  It does not climb back up in the same sitting, so the picture never flickers
  between looks. The level reached is remembered for that computer.
- There is no Auto, Low, High line in Settings or anywhere else on screen (DEC-089,
  2026-11-28: "No line; the game decides by itself"). A test build can force a
  level, so that each can be looked at and photographed; the released game cannot.
- The count is paused during fades and loading, and while the browser tab is not
  in front. (Not verified: how browsers slow a tab that is not in front.)
- A single stop of over a quarter of a second is not counted, and the count waits
  2 seconds more (2026-12-05): the browser stops like this the first time it
  prepares each kind of surface, which is not a sign of a slow computer. Real
  clock time is used, because the engine caps the frame time it reports.
- Every lit surface shares one set of material switches (`Shapes.mat`), and a glow
  is turned off by setting it to black, so the browser prepares one drawing program
  for all of them instead of one per kind (W-01; DECISION_LOG, 2026-12-05).
- **The rules of play, the sizes, the speeds and every word are the same at every
  level.** Only looks change. Nothing a child needs to see may be removed: the
  green lane, the lean bar, the glowing hint squares and the lit lamps stay.
- The Low look is still shown to the owner as a picture for approval before it
  ships (REQ-PERF-04).
- The cut-offs (45, 3 seconds) and what each level switches off are Claude's and
  are tuned after measuring.

## 8.6 Load time (DEC-088) and size

Owner, 2026-11-28 (DEC-088, "Use your suggestion"): the game first loads within 20
seconds on the web link, and within 5 seconds after that.

| What | Target | How measured |
|---|---|---|
| First load | From clicking the link to the title page: within 20 seconds the first time; within 5 seconds on later visits (DEC-088) | The step-0 page shows its own load time; also timed by a watch |
| Hand-off (Claude's proposal, not approved) | Entering a fight, a puzzle or a bridge never freezes the picture for longer than the fade | The test walk logs the longest single gap |
| Size (a watch, not a target) | The download as GitHub sends it is noted at every step | The browser's network list |

The decision does not say on which internet. It is measured on this PC's internet;
the Paathshala's is not known and cannot be tested (DEC-083).

**First numbers, 2026-11-28, build step 0 page, not a fair measure yet.** GitHub
sends the engine file squeezed to 10.2 MB (39.5 MB before squeezing). In Claude's
built-in browser the page showed a first load of 11.0 seconds and a second load of
8.7 seconds. The second is above the 5-second target. But the pane showing the page was hidden, so the page ran as a background
page, and its timing and pictures a second are not fair measures.
Still not verified: the load time on the link with the page in front, timed by a
person (Playtest 55, 56).

## 8.7 What is still not known

The owner, 2026-11-28: "Paathshala has digital board with websiye access and
permission to connect to laptop". Not known: which laptop, its Windows version,
its browser, the board's own browser, and the internet there (REQ gap G-20).

The very first web build (step 0) shows these facts on screen: browser, graphics
chip as the browser names it, screen size, pictures a second, load time. The owner
can open the link on the board and photograph the screen, if that is allowed; the
laptop cannot be used for testing (DEC-083).

## 8.8 What speed evidence there will be, said plainly

With no second PC named and the Paathshala laptop ruled out (DEC-083):

1. **The test walk on this PC.** One machine. It says nothing sure about a slower
   one.
2. **The game's own step-down** (8.5), which is there for exactly the machines
   nobody could test. It lowers the risk; it is not a measurement.
3. **The facts page** (8.7), if anyone opens the link on another machine and
   sends a photo. That would be real evidence from that machine, without a test
   session.

This is what the owner accepted (DEC-094). TR-01 is an accepted risk.

**An optional extra, not required (Claude's proposal, not approved).** The owner did
not choose the slowed-down test. It is kept here as something the builder may run
at step 3 for their own information: make this PC behave like a weaker one and run
the same walk:
- Chrome's own developer tools can slow the processor for a tab ("CPU
  throttling"). Checked: https://developer.chrome.com/docs/devtools/settings/throttling
  Its limit, from Chrome's own notes: it does not slow the graphics chip, and a
  3D game leans on the graphics chip.
  Seen at: https://developer.chrome.com/blog/devtools-grounded-real-world
- To load the graphics chip, the test build can draw the 3D picture much larger
  than the window. This is Claude's own idea; how well it copies a weak chip is
  not verified.
- Not verified: running the browser with its graphics done in software, which
  would be a harsher test. To be looked up at step 3 before it is named.
- Godot can cap the pictures drawn each second (`Engine.max_fps`: "The maximum
  number of frames that can be rendered every second"). Checked:
  https://docs.godotengine.org/en/stable/classes/class_engine.html
  A cap at 30 shows what the game looks like at the floor, and proves the rules
  do not change with speed. It does not show whether a weak PC reaches 30.
- The same page says the game "will appear to slow down" if the pictures drawn
  fall too far under the fixed step rate (`Engine.max_physics_steps_per_frame`).
  So on a very slow machine the game runs in slow motion instead of jumping. The
  floor of 30 keeps well above that point (to confirm at step 3).

What the stand-in can show: that the step-down works, that Low is fast enough to
matter, and that play is the same at 30. What it cannot show: how a real old
laptop or the board behaves. It is weaker evidence than a second PC and should be
written down as such.

---

# 9. Build order for Phase 3

**A step is done only when its checks are written (DEC-091).** Owner, 2026-11-28:
"Write checks step by step". For every build-list point a step makes, the check is
written in that step, before the step is called done: an automated test where the
point is a rule, otherwise a named item in `docs/PLAYTEST_CHECKLIST.md`; and the
point's "Check:" line in `docs/REQUIREMENTS.md` is filled in. So "done" for every
row below means: built, tests pass, link updated, the owner has looked, **and the
checks for that row's points are written**.

This is an order, not a schedule. No dates. It becomes the Phase 3 plan only when
Phase 2 closes (`CLAUDE.md`, phase gate). Web first throughout (DEC-025). **Every
step ends with the link updated and something the owner can open and tick.**

| Step | What is built | What the owner opens and checks | REQ groups |
|---|---|---|---|
| 0. Set-up | Godot project in `game/`; GUT with one passing test; publishing to the link by GitHub (DEC-074); the "Licences" line (DEC-079); one sky cube on a floor; the facts page of 8.1; type a name, close the browser, open again, name still there; a click makes a sound; press a controller button and see it named | The link opens with nothing to install, on this PC **and on the Paathshala's board or laptop**; photo of the facts | PLAT-01, -02, -03, -07, -09, -11, -12; first proof for SAVE and CTRL |
| 1. Rules and data | All data files; all of `rules/`; the tests of 7.3 except puzzles; the table checks of 2.8 | A plain "fight tester" page on the link: pick two line-ups, read each round as words. A page listing every test and its pass | MOVE, FIGHT, KEV, SCORE, MODE (rules); KARMA-05, -07 |
| 2. Thin slice | Title page (plain) → pick or make a character → Central Hall → walk to Room 1 → its quiz → walk to one combat room → one fight → back. Autosave and Continue. Keyboard and mouse | Play the slice start to end; stop in the middle; come back | START (part), DUN (part), QUIZ (part), FIGHT (part), SAVE, CTRL (part) |
| 3. Look C sample | Lights, sky, materials on the hall, one arm, one room, one karma cube; the look-check scene; the speed walk; the High, Middle and Low levels and the step-down; the slowed-down walk of 8.8, optional | Pairs of pictures beside the video; **a picture of Low beside High, to approve**; the speed numbers on this PC | LOOK; PERF |
| 4. Numbers from the samples | `tuning.json` and `layout.json` filled from the sample pages, each with its source | A list of every number and where it came from | DUN-26; DEC-068 |
| 5. Whole dungeon | Four arms, twelve rooms, roofs, lamps, Siddhashila, walking camera, small map, full map, door and room names | Walk everywhere; open the map | DUN |
| 6. Rope bridges | Twelve bridges, side view, lean bar, flip, fall, kid and standard swing, gusts, first-try bonus | Cross in both modes | BRIDGE; SCORE-04, -05; KEV-04 |
| 7. Fights, complete | Fight screen; all 14 move looks; pre-fight pop-up; karma cubes, colours, headgear; dust; Guna freed and following; lamp lights; tie box; losing a move; a fight left in the middle (DEC-080); the Esc warning (DEC-086) | Fight each karma; watch each move | FIGHT, MOVE, KARMA |
| 8. Quiz rooms | Four quizzes, both wordings, closing after each answer, new-move card, move lost | Answer each choice in both modes | QUIZ; MOVE-05, -06 |
| 9. Puzzles | One at a time: Covered Lamps; Rolling Sweets; Closing Gates; Room 4 (Quiet Pad and Clear Lane); kid-mode hints | Solve each way; fail on purpose | PUZ |
| 10. Start screens, complete | Profile cards and search with 30 players; remove by 20-second hold; colours; mode; starting moves with ring; goal; ready and continue; restart; letter board; controller everywhere; "Stop for now?" | Go through as a new child and as a returning child, with each control | START, CTRL, SAVE-05, -06 |
| 11. Kevalgyan, ending, results | Kevalgyan message, glow, speed and star hints; the ending; end page with score counted up; Hall of Fame | One run with Kevalgyan and one without, to the Hall of Fame | KEV, END, SCORE |
| 12. Sound | Samples first for approval; then effects, music, karma tunes; no speech in the first version (DEC-075), with the 28 file names ready for later; sliders and mute; missing-file check | Listen; play with sound off; remove a file | SND; START-02 |
| 13. Title page, final | The swastika animation with roofs appearing in the tilt; name, line, menu, credits strip; full-screen box; How to play | Compare with title sample v10 | START-01 to -07, -25; CRED |
| 14. Exe and Mac | Windows exe; Mac zip with opening steps; GitHub Mac machine starts it | Exe on a PC that has never run it. The Mac download ships untested, as a written risk (DEC-085) | PLAT-04, -05, -06, -10 |
| 15. Full check | The whole of `PLAYTEST_CHECKLIST.md` on web, exe and Mac; the speed walk on this PC (no other PC is named, 8.8); load times (DEC-088); security check | Tick the list | all; Build Gate |

Steps 2 and 3 come early on purpose: they are where the two biggest unknowns (saving
in a browser, speed and look on the web) show themselves while little has been built
on them (`DECISION_LOG.md` R-03, A-03, A-04, A-05).

The words (gap G-09) and the Guna looks (gap G-13) were approved on 2026-11-28
(DEC-098, DEC-099), so steps 7, 8, 10 and 11 no longer wait for them. Still waiting, as written before the last round:
step 7 for what the child sees after leaving a fight (r5_q_comeback); step 3 for
the Low picture; steps 10 and 11 for the side effects N1 and N2 (section 11.3).

After the last round (DEC-105 to DEC-110): step 7 no longer waits. Step 3 still
needs the Low picture approved before a build that can step down ships. Step 10
has one small point open (N7, section 11.3). (Answered 2026-12-05, DEC-114.)

## 9.1 Build step 0: what was found (2026-11-28)

Step 0 is built (commit 06b741e) and **not yet done**: its checks are written
(`REQUIREMENTS.md` "Check:" lines; `PLAYTEST_CHECKLIST.md` items 55 to 61) and
all seven have passed (2026-12-05, below), but two things are still not given: a
fair second-load time, and the check on the Paathshala board.

Found on this PC:
- Godot 4.7.2-stable with GUT 9.7.1 (DEC-082). Godot is kept in `D:\Software\Godot`
  in self-contained mode (owner: "make sure you do it in software folder of d
  drive").
- Tests with no window work on Windows; see 7.1.
- The web build before squeezing: `index.wasm` 39.5 MB, `index.pck` 12 KB. (The
  engine file is larger than the 20 to 27 MB people reported for older versions,
  section 6.1.)
- In a browser at 127.0.0.1 the page draws, shows the facts, has no console
  errors, and a saved name was there after the page was loaded again. A full
  close of the browser was not tried.
- A browser gives Godot only "WebKit WebGL" as the name of the graphics chip. So
  the page asks the browser directly (`WEBGL_debug_renderer_info`). A browser may
  refuse; then only the general name shows. This weakens the facts page of 8.7
  on such a browser.
- The screen size on the web is also read from the browser, not from Godot.

Found on GitHub and on the link, 2026-11-28, checked by Claude:
- The owner switched GitHub Pages on.
- GitHub run 46206253334 succeeded: tests, build, publish.
- The link `https://rahijaingithub.github.io/KarmaDungeon/` works; its files answer
  200.
- GitHub sends the engine file squeezed to 10.2 MB (39.5 MB before), and
  `licences.txt` squeezed to 27.5 KB.
- In Claude's built-in browser on the link: the page draws, shows the facts, and
  has no console errors. It showed a first load of 11.0 seconds and a second load
  of 8.7 seconds (DEC-088: within 5 seconds after the first). But the pane showing the
  page was hidden, so the page ran as a background page, and its timing and
  pictures a second are not fair measures.

Found 2026-12-05:
- Items 55 to 60 passed on the link, tried by the owner: "All worked". The
  computer and the browser were not stated. Claude's reading, not confirmed:
  this includes a real controller (item 59). So the sound heard after a click,
  a saved name after a full browser close, and the Licences link are now seen
  by a person.
- Item 61 passed, checked by Claude: on a check-only branch with a test made to
  fail, GitHub run 47482777006 stopped at "Run every test"; the web build,
  upload and publish were skipped; the link kept the old page. The branch was
  deleted and never merged.

Still not verified after step 0:
- A fair second-load time, with the page in front (DEC-088: "within 5 seconds
  after that"). The only figure so far, 8.7 seconds, was not a fair measure.
- Anything on the Paathshala board, and a photo of the facts.
- Which computer and browser the owner used for items 55 to 60.

Four open points from this step went to the owner. Answered in chat, 2026-12-05:
- op_tidy: the tool is Claude's to choose (DEC-113); see section 7.2.
- op_freename: a removed child with no Hall of Fame place frees the name
  (DEC-114).
- op_licences: the Licences link stays in the bottom-right corner (DEC-115).
- op_board: "I accept rest of your suggestions". Claude's reading, not
  confirmed: the owner does the board check and photo at the Paathshala, and
  **step 0 stays not done until then**.

Where step 0 differs from this design, to be put right or agreed:
- (Settled 2026-12-05, DEC-115: the "Licences" line stays in the bottom-right
  corner over the game picture.)
- A bad save file is not yet set aside under another name (section 4.4); the
  safe-file code only falls back to ".old". Due with the real saves at step 2.
- The page does not yet ask the browser for "persistent" storage (section 4.6).
  Due at step 2.

## 9.2 Build step 1: what was built (2026-12-05)

Built, not yet looked at by the owner. Owner, 2026-12-05: "Finish all steps and do
not ask me again and again till you have created the complete game".

- **Data files** (`game/data/`): `moves.json`, `energy_table.json`, `karmas.json`,
  `rooms.json`, `quiz.json`, `hints.json`, `scoring.json`, `fight.json`,
  `timers.json`, `palette.json`, `text.json`. Still to come: `tuning.json`,
  `layout.json`, `sounds.json`, `controls.json` (later steps).
- **Rules** (`game/rules/`), pure GDScript, no scenes (rule A1): `tables.gd` (loads
  and checks the data), `fight_rules.gd`, `fight_state.gd`, `fight_words.gd` (the
  approved captions), `boosts.gd`, `lineup_rules.gd`, `karma_lineup.gd`,
  `move_loss.gd`, `rewards.gd`, `kevalgyan.gd`, `map_state.gd`,
  `starting_moves.gd`, `names.gd`, `hall_of_fame.gd`, `results.gd`,
  `run_state.gd`, `save_codec.gd`.
- **Tests** (`game/tests/`): 101 tests in 8 files, all passing on this PC. Each
  test name carries its REQ number (for example `test_req_fight_05_...`). The
  build list's "Check:" lines now name the file.
- **The three table guards of 2.8:** `tools/checks/check_tables.py` compares the
  tables in the documents with `game/data/` (exit 0 = no differences; shown to
  catch a changed number); the 49 numbers written out twice in
  `test_data_files.gd`; 96 worked fights from the simulator's own `resolve()`
  (`tools/checks/make_sim_fights.py` → `game/tests/data/sim_fights.json`) played
  through the game's rules in `test_sim_fights.gd`.
- **Pages on the link:** `screens/hub.gd` is now the front page during the build
  and lists the pages; `screens/fight_tester.gd`: pick a karma, both line-ups,
  freed Gunas and the mode, and read each round in the approved captions; a page
  listing every test and its result (`tests.html`, made by
  `tools/checks/tests_to_html.py`).
- **GitHub** (`.github/workflows/web.yml`): new step "Check the game's tables
  against the documents"; the tests write their results for `tests.html`.
- Settings: the data files are put in the web build (`export_presets.cfg`); the
  window is 1280 x 720 and stretches to fit.

Claude's readings and choices, not confirmed:
- Equal energy after the fourth round is a tie.
- When the choose-4 pop-up times out, the tray is used as it stands (it starts as
  the last fight's four); empty places are filled as DEC-045 says.
- Quiz choices are shown in the fixed order of the approved video's sample
  (`prototypes/dungeon_walkthrough/index.html`).
- Teaching lines are the Puzzle §4 words with a capital and a full stop
  (DEC-109).
- Keys in `text.json` ending `_claude` are Claude's labels for buttons and
  headings that no approved text covers.
- "New best score!" also shows on a first finished run.

Not seen yet: the GitHub run for this step, and the two new pages on the link.

## 9.3 Build step 2: what was built (2026-12-05)

Built under DEC-116; not yet looked at by the owner. The link's front page had
"Play the game (being built)". (Since build step 14 the link opens the game
itself; see 9.8.)

- **Core** (`game/core/`): `main.gd` (the root: screens, the walking view, the mode
  views, the fades); `session.gd`; `save_store.gd`; `controls.gd` with
  `data/controls.json`; `audio_hub.gd` and `sound.gd` (plays by name, silent when
  a file is missing); `look.gd`; `speed_watch.gd` (the step-down of REQ-PERF-03,
  no setting); `ui.gd`.
- **World** (`game/world/`): `layout_map.gd` (layout and walk grid from
  `data/layout.json`, taken from `prototypes/dungeon_walkthrough/index.html`
  lines 94 to 158); `dungeon.gd` (the hall with its ring floor, four arms, eight
  combat rooms, four round quiz rooms with a board and a puzzle arch, twelve
  bridges, roofs, lamps with headgear and kid-mode stars, Siddhashila,
  mushrooms, brick walls); `world_view.gd` (walking; the camera close behind,
  as in the sample lines 443 to 462; prompts; the gate that stops a child with no
  Shedding move, REQ-FIGHT-15).
- **Art from code** (`game/art/`): shapes, the cube, headgear, the Guna light,
  the bridge, the star, effects, and all 14 move looks.
- **Screens** (`game/screens/`): title, how to play, settings, profiles (search,
  20-second hold to remove), new player (five colours, letter board), mode,
  starting moves (20-second ring), goal, ready / continue / start again, quiz
  panel, move card, pre-fight pop-up, the play screen with the small map and
  counts, the small and big map with legend, dialogs, end page, Hall of Fame.
- **Mode views** (`game/modes/`): fight; bridge (with `rules/bridge_model.gd`,
  numbers from the bridge sample); the title backdrop (top view, then the tilt
  with roofs, then the fly-over); the ending; a puzzle stub ("built at step 9").
- **Numbers:** `data/layout.json` and `data/tuning.json`, each number with the
  sample file and line it came from (DEC-068). Walking speed 7 is the video
  sample's. Running speed 10.5 is Claude's (1.5 times walking; the sample has
  none); owner to review.
- **Builder's tool:** `game/dev/autoplay.gd` drives the game on this PC and saves
  pictures. `dev/` is left out of every build.

Claude's choices, owner to review (DEC-116):
- The two lamps of an arm stand on that arm, just inside its door from the hall,
  one against each side wall (changed the same day after the governance check:
  REQ-DUN-11 says "on its arm").
- Where the quiz board and the puzzle arch stand in the round room.
- (Withdrawn the same day: no extra "Move lost" card after a lost fight; only the
  approved caption shows.)
- Walking back off the start of a bridge is not a try.
- Controls follow the camera: up means the way the camera looks.

Seen working on this PC (Windows, Godot 4.7.2), driven by the builder's tool: new
player, mode, starting moves, goal, the hall, the small map, the counts panel, the
kid hall hint, a combat room prompt, a fight round with the right numbers (Push
against boosted Cover: child loses 4, karma loses 2), a quiz answer +25 with the
"New move!" card, a bridge crossing +10, "Stop for now?", and Continue keeping the
score (35).

Not seen yet: the web link, a full run to Moksha, a controller. Checks:
`PLAYTEST_CHECKLIST.md` items 66 to 77.

## 9.4 Build step 3: look C sample (2026-12-05)

Built under DEC-116; not yet looked at by the owner.

- `core/look.gd`: the sky, the soft light, the sun. It sets the level on a scene:
  **High** is full look C; **Middle** has no glow and half the particles; **Low**
  also has no sun shadows, lamp lights off (the bowls still glow), thinner fog,
  and the 3D picture drawn at 0.75 of its size and stretched.
- `core/speed_watch.gd`: under 45 pictures a second for 3 seconds, one level down;
  never back up in the same sitting; the level is kept in `settings.json`
  (`look_level`); the count pauses during fades and when the window is not in
  front. No setting on screen (DEC-089).
- `screens/look_check.gd` on the link: five fixed camera spots to set beside
  stills of the approved video (the hall looking north; the North Arm; the
  Jnanavaraniya Room; the North-East Quiz Room; the Kevalgyan glow); buttons to
  force High, Middle or Low (this test page only); a 24-second speed walk that
  prints the lowest and average pictures a second.
- Brick walls are a picture drawn in code at start-up (`Shapes.brick_texture`).

Speed found on this PC, in the Windows exe, **not in a browser**: before, the
round quiz room fell to about 26 to 39 pictures a second. After drawing repeated
pieces in batches (bridge planks and posts, rails, mushrooms, wall pieces, ceiling
bulbs), the walk gave lowest 60, average 60, at High and at Low.

A picture of the hall at High beside Low exists for the owner (REQ-PERF-04). It
goes on the checklist at the end of the build. Until it is approved, Low is "made
but not approved".

Not seen yet: the speed walk in a browser; the look pairs beside the video stills
(Playtest 78). Checks: `PLAYTEST_CHECKLIST.md` items 78 to 81.

## 9.5 Build step 4: numbers from the samples (2026-12-05)

- `data/tuning.json` and `data/layout.json` carry every number with the sample file
  and line it came from (DEC-068). Walking 7 is from the video sample; running 10.5
  is Claude's (owner to review); the bridge numbers are from the bridge sample; the
  Clear Lane opens for 1.3 seconds every 10 seconds (`PUZZLE_QUIZ_DRAFT.md`
  section 3).
- `screens/numbers_page.gd` lists them on the link.
- The sweets rhythm, the sand timer length and the pad fill time were not found
  at step 4. **Found at step 9 (2026-12-05)** in `prototypes/puzzle_samples/
  index.html` (lines 427 to 845); see 9.6.

Check: `PLAYTEST_CHECKLIST.md` item 82.

## 9.6 Build step 9: the puzzles (2026-12-05)

Built under DEC-116; not yet looked at by the owner.

- `rules/grid_walker.gd`: a floor of squares, one square per press, 0.24 seconds a
  step, 0.86 on sand (puzzle sample lines 309 to 345); sand doubled to 1.72 on
  2026-12-19 (owner: "Yes make sand slower").
- `rules/puzzle_lamps.gd`, Covered Lamps: crates on lamps at (4,2), (3,2), (4,1),
  stone blocks, the lever at (8,0); crates way or lever way, both give Push.
- `rules/puzzle_sweets.gd`, Rolling Sweets: lanes at columns 2, 4, 6, starting at
  0.2, 1.1 and 1.9 seconds, every 2.6 seconds, speed 4.2; buttons pink (1,1),
  yellow (3,3), teal (5,1), order yellow, teal, pink, shown on a sign. Lanes way:
  Hop Away. Buttons way: Heal.
- `rules/puzzle_gates.gd`, Closing Gates: sand timer 9 seconds (4.5 in the sample,
  doubled by the owner, 2026-12-18); gates shut at 3, 6 and 9 seconds; ten sand squares; a miss turns the timer over and
  sends the cube to the door. Stomp.
- `rules/puzzle_room4.gd`, Room 4: a pack of 6 shapes, one lap every 10 seconds;
  the lane is safe and green between 27 and 75 degrees, about 1.33 seconds; the
  centre pad fills at 0.2 a second while still and drains at 0.17 a second on any
  key, button, stick move or click. Pad: Jelly. Far pad: Dash.
- Every number is the puzzle sample's (lines 427 to 845). This closes the step 4
  gap.
- `modes/puzzle_view.gd` draws them on a round island (camera from the sample),
  dims Room 1, and in kid mode shows the hint words after 30 seconds and after
  each failed try, with the picture hints. The green lane shows in both modes.
  Esc leaves with nothing lost; entering again resets the room.
- Tests: `tests/test_puzzles.gd` (13: each way, crates stuck, sweets send back, a
  wrong button, a sand miss, pad fill and drain, the lane open about 1.33
  seconds, no moves needed, and the same yes-or-no results at 60 and 30 steps a
  second, REQ-PERF-02) and `tests/test_bridge.gd` (7, also 60 against 30). 122
  tests pass on this PC.

Claude's choices, owner to review (DEC-116):
- A wrong button pops back up and keeps the order pressed so far.
- The label "Esc: leave the puzzle" (now in `data/text.json` as a `_claude` key;
  see 9.9).
- The hint panel shows the hint words of both ways of the room.
- Room 4's puzzle is titled "Quiet Pad and Clear Lane".

**Put right the same day:** the puzzle numbers first sat as named constants inside
the `rules/puzzle_*.gd` files, against the building rule that numbers live in data
files (DEC-111). They now live in `game/data/puzzles.json`, with the sample lines,
and the models read them from there; the tests read the same file.

Seen on this PC by the builder's tool: all four rooms draw; the lever way solved
Covered Lamps ("You already have this move.", since Push was held); the Room 4 pad
filled. Not seen: the link, a person playing them. Checks: `PLAYTEST_CHECKLIST.md`
items 83 to 91.

## 9.7 Build step 12: sound (2026-12-05)

Built under DEC-116. **Not heard by anyone yet.**

- `tools/sound_gen/make_sounds.py` makes all 114 files from simple waves, on this PC
  with numpy and ffmpeg's Ogg Vorbis writer (`D:\Software\ffmpeg`): a made-up
  plucked string, a breathy flute, a temple bell, a soft hand drum and a
  drone, in a gentle five-note scale. This settles "not verified" point 12
  (section 11.4) for this PC.
- The files: 12 music (the four arm tracks are one tune on four lead sounds), the
  79 approved sounds, 8 karma tunes, 8 lit-lamp karma tunes, the 6 of
  `SOUND_DRAFT.md` §5 (DEC-102), and `puzzle_lane_green.ogg`: 12 music and 102
  sounds. About 2.2 MB in `game/assets/audio/`, kept in git:
  they are game files made by our own script, under no one else's licence.
- No speech (DEC-075).
- `data/sounds.json` names every file, when it plays, and, for each sound that
  tells the child something, what on screen says the same (REQ-SND-02).
- `AudioHub`: a missing file is silence; music loops (the ending does not); the
  Kevalgyan layer plays with the track after Kevalgyan; on a bridge the music
  drops low (volume only); in a browser the title is silent until the first
  press (DEC-104); the Settings sliders and mute apply.
- A karma's tune plays every time the cube enters its room (DEC-110), and once
  more, slower and brighter, when its lamp lights (DEC-102, REQ-SND-09): the
  files `karma_tune_1_lit.ogg` to `karma_tune_8_lit.ogg`, a slower beat, an octave
  up, on bells. (Changed 2026-12-05; it was a pitch change, 0.85, which was not
  brighter.) **The eight file names are Claude's**, owner to review (DEC-116).
- Tests: `tests/test_sounds.gd` (5): every name is in `SOUND_DRAFT.md`; 12 music
  and 94 sounds; every listed file is in the game; no sound that tells something
  without its on-screen twin; a missing file plays nothing. 127 tests pass.

**Differs from section 5.2:** it says the owner ticks samples before the full set
is made. Under DEC-116 the full set was made first; it is put to the owner on the
checklist at the end (Playtest 92).

Checks: `PLAYTEST_CHECKLIST.md` items 92 to 97.

## 9.8 Build step 14: the exe and the Mac version (2026-12-05)

Built under DEC-116.

**The link now opens the game itself** (the title page), as a child will. The
build-step pages open with "?dev" at the end:
`https://rahijaingithub.github.io/KarmaDungeon/?dev`.
The main scene is `res://screens/main.tscn`; on the web it looks for "dev" in the
address.

- **Export presets.** "Windows": x86_64, one `.exe` with the game inside, not
  signed, company "Digamber Paathshala, JSOT". "macOS": a zip, Universal (Intel
  and Apple chips), Godot's built-in ad-hoc signing, no notarization, bundle id
  `org.jsot.karmadungeon` (**Claude's choice**, owner to review).
- The Windows and Mac export templates are unpacked on this PC under
  `D:\Software\Godot\editor_data`.
- Made here: `build/windows/KarmaDungeon.exe` (112 MB) and
  `build/mac/KarmaDungeon.zip` (62 MB). The exe started on this PC with no errors
  (a run with no window, exit 0).
- `.github/workflows/desktop.yml`: on every push it builds both, runs the tests,
  and keeps the two files under the run's Artifacts for 14 days. A GitHub Mac
  machine (macos-latest) unzips the Mac app, starts it with no window, and fails
  on a script error.
- A tag "v..." makes a **draft** release with `KarmaDungeon-Windows.zip` (the exe
  and `licences.txt`, DEC-079), `KarmaDungeon-Mac.zip` and
  `MAC_OPENING_STEPS.md`. A draft is not public until the owner presses Publish.
- `docs/MAC_OPENING_STEPS.md` says plainly that it has not been tried on a Mac and
  that the web link is the sure way (DEC-110), then Apple's "Open Anyway" steps
  (section 6.3). `tools/release_notes.md` is the release page text, with the
  Windows "More info", "Run anyway" steps.

Not done: a person running the exe on a PC that never ran it (Playtest 2, 98); the
USB stick (owner); publishing a release (the owner's Publish); anyone opening the
Mac app on a real Mac (DEC-085, accepted risk). Checks: `PLAYTEST_CHECKLIST.md`
items 98 to 102.

## 9.9 Steps 5 to 8, 10, 11, 13 and 15: where each stands (2026-12-05)

Built under DEC-116. Most was built in early form at step 2 and finished since.
Nothing here has been seen by the owner yet.

| Step | In place now | Still needs from the owner |
|---|---|---|
| 5. Whole dungeon | 4 arms, 12 rooms, roofs, lamps on their arms, Siddhashila north with the crescent facing away, the walking camera, the small map (16% by 31%, no legend), the big map with legend on M or controller Back, room and arm names as signs | Walk it and tick (Playtest 103) |
| 6. Rope bridges | 12 bridges; side view with the bridge sample's camera; lean bar; kid easy swing, standard tough with gusts and a "Wind!" line; quick soft flip and pop back; first-try bonus 10 or 20, 15 or 30 after Kevalgyan; saved after a fall too. Tests in `test_bridge.gd` | Cross them in both modes (104) |
| 7. Fights | All 14 move looks ("watch every move" on `?dev`, plain and boosted); pre-fight pop-up; karma cubes with outline and headgear; dust; Guna freed and following; lamp lights; tie box; move loss; a fight left in the middle; the Esc warning with the clock stopped | Watch the moves and fight each karma (105, 106) |
| 8. Quiz rooms | Four quizzes in both wordings; closes after every answer; the approved result words; the teaching line after a wrong answer; the new-move and move-lost cards | Answer each (107) |
| 10. Start screens | Profiles with search, seen with 30 players (the row now follows the highlighted card for keyboard and controller); 20-second hold to remove (controller: hold A on the button); five colours; letter board; mode; starting moves with ring; goal; ready, continue, start again; "Stop for now?" | Go through as a new and a returning child (108) |
| 11. Kevalgyan, ending, results | Seen on this PC by the builder's tool: the Kevalgyan message with "Absolute Knowledge", the glow, speed 1.2 times; the ending (Gunas merge, shine, shell breaks, soul rises north to Siddhashila); the end page counting up with combat time and "New best score!"; the Hall of Fame with the new row marked | Play a run to the end (109) |
| 13. Title page | Name across the top under the Siddhashila mark, the line, menu on the right, credits strip, full-screen box; behind it the dungeon from straight above with no roofs, then the tilt with roofs appearing, then a fly-over, looping | Compare with title sample v10 (110) |
| 15. Full check | `tools/checks/security_check.py` (design 7.6 items 1 to 4: no secret-looking files or text in the repository or its history; every outward call listed: only reads of the browser's own facts, the `?dev` check and the game's own tests page; no resource loaded from `user://`; test add-on, tests and `dev/` left out of every preset), run on GitHub before the tests. The web version now asks the browser once to keep its data (4.6). 127 tests pass; tidy check clean; speed walk 60 and 60 on this PC (exe) | The whole playtest list on web, exe and Mac; load times on the link timed by a person (DEC-088); design 7.6 items 5 to 8 (licences on the page, two-step sign-in, the shared-computer note, Enforce HTTPS) (112, 113) |

Found while writing this, to be put right or agreed:
- Fixed 2026-12-05 (bug B-01 in DECISION_LOG): the link showed a grey screen in a
  fresh browser because of a script error in the `?dev` check. GitHub now runs
  `tools/checks/web_start_check.py` before publishing: a test build opened in a
  fresh headless Chrome must reach the title page (plain link) and the build-step
  pages (`?dev`) with no script error. Test builds print `KD_START_OK` for this
  check; the published build does not.
- Fixed 2026-12-05: "Wind!", "The bridge flips!", "Rope bridge", "Esc: leave the
  puzzle", "Your four:", the counts panel, the fight round and clock labels, the
  end-page line labels and the profile card lines now come from `data/text.json`,
  keys ending `_claude`. They are Claude's words, not among those approved in
  DEC-098; owner to review (DEC-116).
- Changed 2026-12-05 and 06 (gap B-02, owner: "Yes, match the video"): the look,
  the rooms and every screen are now drawn from the sample pages behind the
  approved video. Screens are laid out at 4/3 of the samples' 960 by 540 size;
  the shared drawing tools are in `screens/screen_base.gd` (screens that extend it
  must not declare the same names). New words from the video are keys ending
  `_video`; approved words were not changed. The look numbers are in
  `data/palette.json` "look"; the drawn wall, floor, roof, wood and face pictures
  come from `tools/art_gen/make_textures.py`. Every lit surface still shares one
  set of switches (W-01). The end page's "Title page" button goes to the title
  page. Choices and the word table: `DECISION_LOG.md`, "Matching the video".
- Changed 2026-12-06 (owner: "Fix the differences"): a rope bridge is crossed
  inside the real dungeon (the world stays on screen; `BridgeView` draws the
  swinging bridge where the still one stands and lifts the two roofs;
  `Dungeon.set_crossing()`); Gunas and lit lamps glow softly so their colours
  show; the lettering is Selawik (3.2, "Letters"); mushrooms use the sample's own
  random numbers so they stand where the video shows them. `DECISION_LOG.md`,
  "Closing the last differences".
- Both 9.1 differences are now done: the browser is asked for "persistent"
  storage (4.6), and a save file that cannot be opened is set aside as ".bad",
  never deleted (4.4; `core/save_store.gd`).

- Changed 2026-12-09 (owner: "Fix all 40"): the 40 problems from Claude's full
  play. The walking camera follows where the cube really goes, keeps inside big
  rooms and off side walls, and "up" is fixed while a press is held
  (`world/world_view.gd`, `LayoutMap.open_facing`, numbers in `data/tuning.json`).
  Lamps, sun, fill, grade and glow start retuned against glare; the cube has a soft
  light of its own colour; the title backdrop walks inside after the top view
  (`TitleBackdrop.WALK`); fight-room lights in `palette.json` "look". Fights: the
  round shown is the round started, choosing is locked during the opening words, a
  floating number shows each hit, a won fight shows the sample's crumble and freed
  Guna (`data/fight.json` "show"). Screens: `last_player` in `meta.json`, `Dialogs`
  boxes close on Esc, B or Start (`BackKey`), words wrap at whole words
  (`ScreenBase.wrap_words`). Ending: caption bar with the video's words, roofs open,
  the camera follows the soul (`modes/ending_view.gd`, `data/tuning.json`).
  `DECISION_LOG.md`, "Fixing the 40 problems from the full play". New checks:
  `tests/test_world_camera.gd`, `test_look.gd`, `test_fight_view.gd`,
  `test_screens_fixes.gd`, `test_ending.gd` (165 tests in all).

- Changed 2026-12-09 (wide test, start):
  Screens: `ScreenBase.line_at()` puts lines on the centred stage (anchored to the
  stage's width), not the window's top. `ScreenBase.type_on_focus()` starts editing a
  LineEdit when it gets the highlight (Godot 4.4 editing mode);
  `ScreenBase.typed_letter()` sends letters typed on a card to the page's box.
  Start flow (`core/main.gd`): `show_mode(kept_mode)`, `show_start_moves(mode,
  kept)`; the moves page's "back" goes to the mode page, the Goal page's "back" to
  the moves page with the two moves kept (`StartMovesScreen.kept`,
  `ModeScreen.kept_mode`).
  `ProfilesScreen.name_lines()` (a name on one or two lines), `no_match_line()`.
  Checks: `tests/test_start_fixes.gd` (9 tests). Total tests: 174.

- Changed 2026-12-09 (wide test, save):
  4.2 Save files, profile: besides `latest` and `best`, a profile may hold
  `pending_end` (the end page's facts: mode, score, seconds, scored, kevalgyan,
  new best flags), kept from `Session.finish_run` until the end page's button is
  pressed. `latest` gains `new_best`. The run gains `keval_seen`.
  2.5 Router: `Main.enter_world` ends with `_resume_moments()`: a run with all eight
  defeated and not finished goes to `_moksha()`; Kevalgyan reached but not seen
  shows `_kevalgyan()` again. Choosing a player with `pending_end` shows the end page
  (`_show_end_page`).
  Settings: `SaveStore.clean_setting()` keeps a value only of the default's kind.
  Fight clock: `FightView.clock_step(delta, away, max_step)`; `away` is set by the
  window and application focus notifications.
  Checks: `tests/test_save_resume.gd` (6 tests).

- Changed 2026-12-09 (wide test, world):
  Walking view (`world/world_view.gd`): "up" is `view_yaw()`, the camera's facing on
  the floor, taken when a press begins. The camera follows travel only within
  `camera_follow_angle`. `best_swing` may look from in front (±2.2, π) when standing
  still and cramped, outside fight rooms; a big swing becomes the camera's new facing
  (`cam_yaw`), eased round. `_prop_between` keeps the camera clear of hall lamps
  (everywhere) and `Dungeon.camera_props` (pillars, boards; sizes in palette.json
  "look" `camera_props`). `board_aim` aims at the quiz board and puzzle corner.
  `_door_view` stays inside the fight room; `_turn_faces` turns both cubes by
  `door_face_turn`. `view_facing` chooses the facing on Continue. Crossings need
  `bridge_view_dot`.
  Dungeon (`world/dungeon.gd`): `near_hide()` sets `visibility_range_begin` on lamps,
  arm signs (`prop_near`) and lanterns, which are now one MeshInstance3D each, same
  mesh and surface (`lantern_near`). Halos use `halo_near`. `name_labels` and
  `signs_off` let the title page leave the signs out.
  Main (`core/main.gd`): `_hold()` pauses the walking world or the bridge under the
  stop box and big map. Stopping on a bridge steps back off it before saving.
  `_face_room_door()` runs after a won fight. Quiz and puzzle points tags show after
  the boxes close.
  HUD (`screens/hud.gd`): points tags on their own CanvasLayer (layer 4).
  Map (`screens/map_view.gd`): quiz room names under their lights in two lines; the
  arrow is kept 15 units from a karma's dot.
  Title backdrop: the walk starts at (0, -3.6).
  Builder's tool: autoplay gained `do where` (prints the cube and camera) and
  `do facedoor KARMA`.
  Checks: `tests/test_world_play2.gd` (13 tests). `test_world_camera.gd`'s bridge
  test now presses the key that points at the bridge on screen. 178 tests in all on
  this branch.

- Changed 2026-12-09 (wide test, fight):
  Fight view (`modes/fight_view.gd`): `open_stop()` pauses the round by setting the
  view's `process_mode` to disabled (the `ui` CanvasLayer is `PROCESS_MODE_ALWAYS`),
  and `_resume()` undoes it. Stop is not offered once `fs.is_over()`. `MoveFx.wait`
  waits on a tween bound to its node, so it stops with a pause. Energy dots:
  `FightView.pip_colour()` and `contrast()`, empty dots `DOT_EMPTY`, at least
  `DOT_CONTRAST` 4.5.
  Pre-fight pop-up (`screens/prefight_popup.gd`): `leave()` on Esc, B or Back ends
  it with `{"go": "back"}`; `Main` then gives the world back with no fight.
  World (`world/world_view.gd`): `refresh_prompt()` works the prompt out at once
  (called as a fight ends); with no Shedding move the carpet prompt says why and
  carries no action.
  Ending (`modes/ending_view.gd`): starts with the cube and camera in the Central
  Hall and holds there 1.6 s.
  Change note: "2026-12-09: fight fixes from the scenario tests (DEC entry of that
  day); checks in tests/test_fight_stop.gd (172 tests in all on this branch)."

- Changed 2026-12-09 (wide test, ../fix11):
  Walking view (`world/world_view.gd`): `bridge_ahead()` (a box in front of each
  bridge end) and `steer_to_bridge()` decide crossings; `ahead_on_line()` limits which
  hall lamps and quiz-room things block the camera; in the hall `best_swing()` may look
  from the hall's middle; `_update_room_name()` hides the current room's big name
  (`Dungeon.hide_room_name()`); `active` holds Enter or A back for
  `choose_after_resume` seconds; `off_pads()` and the fight-room carpet on Continue.
  New numbers in `data/tuning.json`: `bridge_push_reach`, `bridge_push_side`,
  `camera_room_ok_hall`, `camera_hall_middle_bonus`, `camera_prop_skip`,
  `choose_after_resume`; `bridge_view_dot` is now -0.5.
  Dungeon (`world/dungeon.gd`): `_side_door_sign()` for the side doors to quiz rooms;
  `room_labels`.
  Big map (`screens/map_view.gd`): `label_side()`.
  Ending (`modes/ending_view.gd`): Guna lights off, `ending_fill` light on the camera
  (palette "look").
  Checks: `tests/test_final_play.gd`.

- Changed 2026-12-09 (wide test, ../fix12):
  8.5 Speed watch (`core/speed_watch.gd`): `tick()` returns down, up or keep; under
  `speed_cut` for `speed_hold` seconds steps down; after `speed_up_after` seconds at or
  above `speed_up_fps` at a lowered look it steps up; a step down within
  `speed_up_trial` seconds of a step up ends step-ups for the sitting; `speed_warmup`
  seconds after each fade are not counted. `Look.apply` keeps first values in node
  meta ("fog0", "energy0") so a level can be raised.
  World (`world/world_view.gd`): `walk_held`/`held_input()`; `keep_off_props()`,
  `push_out()`; `off_view_line()` for Gunas; camera easing scaled by `speed_factor`;
  `room_key_at()` and `Dungeon.hide_room_names()`.
  Fight (`modes/fight_view.gd`): `window_away()` read each frame; `KindMark` on cards.
  Pre-fight pop-up: `press_go()`, `go_ready()`, `guard_seconds()`.
  Saves (`core/save_store.gd`): `old_user_dir()`, `move_old_saves()`; project.godot
  `config/use_custom_user_dir`, `config/custom_user_dir_name="Karma Dungeon"`.
  Main: `window_min_size` from tuning.json on desktop.
  Checks: `tests/test_wide_test3.gd`.

- Changed 2026-12-09 (wide test, ../fix13):
  4.6 Web saves: `WebGuard` (core/web_guard.gd, web only). An owner mark
  `karma_dungeon_owner` {id, t} in localStorage, refreshed each second; a tab that finds
  a fresh mark (under 5 s) of another tab is "second" and may not write; a tab whose
  mark was taken is "lost". `SafeFile.write_json`, `SaveStore.remove_profile` and the
  ".bad" rename ask `WebGuard.may_save()` first. The console's "Failed to save IDB file
  system" line sets a failed time; `WebGuard.stop_words()` picks the Stop box words. A
  beforeunload question is armed while the dungeon is on screen.
  Checks: tests/test_web_guard.gd (5 tests). Total tests: 213.

- Changed 2026-12-09 (wide test, ../fix14):
  Save files (4.4, 4.5): every field is read through `rules/save_read.gd` (`SaveRead`: int_of, num, flag, text, list, table), which checks the kind and falls back to the default; `RunState.clean_position` keeps a place only as two numbers. `SaveStore.load_profiles` takes the player's id from the file name; `SaveStore.safe_id` keeps file names to letters, digits, _ and -; `SaveStore.highest_made_order` rebuilds a damaged counter.
  Screens: `Main.restore_world_view(with_hud)` is the one way back to the dungeon after a fight, puzzle, quiz, bridge or pop-up. `Main.top_box_open()` tells the fight when a top-layer box is open; `FightView.box_elsewhere()` then leaves it the highlight and the keys. `MapCloser.done` makes the map close once.
  Checks: `tests/test_round4_fixes.gd` (13 tests). Total tests: 242.

- Changed 2026-12-09 (random-input test): `ScreenBase.finish()` mutes the page's keys
  until the next frame (`muted`); every page has a `FocusKeeper` child that gives the
  highlight to `first_focusable()` when nothing has it.

- Changed 2026-12-09 (wide test, ../fix15/long):
  Walking camera (world/world_view.gd): `room_behind` remembers its answers for the cube's place (cleared when the cube moves or `place()` is called) and checks only the props from `_props_near` (lamps and camera props within reach); the answers equal `_prop_between`'s.
  Runs: `RunState.bridges[id]["falls"]` counts falls in the run (saved; old saves read 0); `BridgeView.falls_before` shows it. The static per-session count is gone.
  Sound: `AudioHub.set_layer` keeps the Kevalgyan layer over every new dungeon track (merged with the sound fixes: `layer_wanted`); `Main` turns it on for a Kevalgyan run (`enter_world`) and off at the title and the ending.
  Fight: `FightView.chip_text_size` fits a move card's line between its corner mark and star.
  Builder's tools (dev/, not shipped): autoplay steps `stats`, `newrun`, `again`, `fight`, `bridge`, `bridgeflip`, `bridgecross`, `puzzle`, `solve`, `quiz`, `clock`, `until`, `probe`; `dev/bench_camera.gd` times the camera's work; `dev/print_bridges.gd` lists bridge ends.
  Checks: `tests/test_long_play.gd` (7 tests). Total tests: 252.

- Changed 2026-12-09 (wide test, ../fix15/sound):
  Sound (5.4): `AudioHub.set_layer(on)` keeps the Kevalgyan layer wanted for the run; `_layer_follow()` puts it on top of every track in `LAYER_TRACKS` (hall, arms, quiz, puzzle, combat) and starts it within its own length. `play_sfx(moment, pitch, gain)`: a gain below 1 for a growing sound (the creak); a player is cut when all eight are busy (`_free_player`); the same sound within `SAME_SOUND_MS` (40 ms) plays once. `stop_sfx(moment)` / `Sound.stop` stop the hold tone. `music_missing` stops a missing track being looked for every frame. Music `.import` files have `loop=true` (all but the ending) for gapless loops on the web.
  Screens: `Main.area_music()` picks the music of where the cube stands; `restore_world_view()` calls it, `_on_want_quiz` plays the quiz music, `clear_world()` ends the bridge's lowered music and the layer, `enter_world()` turns the layer on for a run that reached Kevalgyan. `Ring.plain` (the hold-to-remove ring) plays no countdown tick.
  Checks: `tests/test_sound_rules.gd` (10 tests).

- Changed 2026-12-09 (wide test, ../fix15/resume):
  Save files (4.4): `SafeFile.read_order(path)` reads a whole ".new" first, then the file, then ".old"; `SaveStore.load_profiles` lists players from ".json.new" too and passes over a ".new" cut short. `Session.load_all` drops a kept Hall of Fame entry whose player still has a file.
  Saving (4.3): `BridgeView.flipped` → `Main._on_bridge_flipped` saves the try as the cube flips; a crossing is saved at once (`Session.save(quiet)` saves with no sound). `Main._notification` saves the cube's place on the window's close request while walking. `Session.pc_save_failed` is set when the exe or Mac version could not save; `WebGuard.stop_words` then gives `stop_text_unsaved_pc_claude`.
  Builder's tool (`dev/autoplay.gd`, not shipped): new steps `do kill`, `do close`, `do quit`, `do state`, `do at`, `do mode`, `do my_energy`, `do fall`, `do solve`, `do block`.
  Checks: `tests/test_close_anywhere.gd` (8 tests). Total tests: 253.

- Changed 2026-12-09 (wide test, ../fix15/camera):
  Walking camera (5.x): `WorldView.room_behind` lets the camera stand over a quiz room's own bridges (`LayoutMap.over_bridge`, tuning `camera_bridge_half` 0.7); tuning `camera_follow_room` is 3.0 (was 2.0). `Main._land_after` moves a cube landing in a fight room to within the fight door view's reach of the carpet (`Main.toward_carpet`).
  Every game camera (walking, bridge, fight, puzzle, title) has a `WideView` child (`core/wide_view.gd`): below 16:9 it keeps the 16:9 width of view (Camera3D keep width), at 16:9 and wider it keeps the height, on every window size change.
  `Dungeon.sign_shown` hides a fight room's two door signs while the cube or the camera is in that room. The bridge's lean bar is placed from the picture's own width.
  Builder's tool only: autoplay steps `do newrun`, `do window`, `do winmode`, `do go`, `do bridge`, `do screen`; `dev/dump_map.gd` prints the bridges and rooms.
  Checks: `tests/test_round5_camera.gd` (9 tests).

- Changed 2026-12-18 (owner's test, pad):
  Controls (core/controls.gd): controller buttons are put on the actions by `Controls.apply_pads()`, run at start and when a controller is plugged in or out (`Main._on_joy_changed`, a method: a lambda on the Input signal crashed the game as it quit, 19 Dec). A controller named in `data/controls.json` "pads" gets its own buttons for the actions it lists, on its own device number; the others keep the usual set. With no such controller the usual set is on every device (-1), as before.
  Log book (core/play_log.gd, test play only): `PlayLog.wanted()` reads `?log` or `--log`; `_input` writes each press to `user://play_log/<time>/log.jsonl` with a JPEG beside it; F9 builds one HTML page (`book_html`).
  Changed 2026-12-23 (DEC-117): the log book also writes a "speed" line every 5 seconds (pictures a second, average and longest picture, counts over 33, 50 and 100 ms, the look level, the place, and the log book's own time on lines and screenshots), a "long picture" line for a picture over 100 ms (at most one a second), and the screen's refresh rate, vsync and Godot's fixed steps in its start line; the HTML page shows each play's lowest and average speed above its table (`PlayLog.note_picture`, `speed_summary`).
  Title page: the full screen box follows `Main.is_full_screen()`; a refused request shows `full_screen_web_claude`.

- Changed 2026-12-18 (owner's test, play):
  Walking (world/world_view.gd): `fits(from, to)` is `LayoutMap.can_stand` (cube_radius) plus `wall_gap` (the nearest wall in eight ways, up to cube_wall_reach), skipped within cube_door_ease of a door and in quiz rooms; a step that does not bring the cube nearer a wall is allowed.
  Camera: turn_rate 6.4, camera_swing_rate 5.0, camera_room_ok 3.2; `toward_clock` brings the camera round behind a cube walking toward the screen after camera_turn_round_after (0.3 s), outside quiz rooms.
  Gunas: `guna_lift` raises a circling Guna smoothly over the camera-to-head line; `off_view_line` now pushes straight out from the line, the room narrowing to nothing near the head.
  Siddhashila: `Dungeon._build_siddhashila` makes no soul; `EndingView.SOUL` is white.
  Closing Gates: `data/puzzles.json` gates.sand_seconds 9.0; grid.sand_step_seconds 1.72 (2026-12-19).
- Changed 2026-12-20 (the owner's controller): a "pads" kind in `data/controls.json`
  has "actions" (exe numbers) and "actions_web" (browser numbers), chosen by
  `Controls.web`; "web_hat_axis" and "web_hat_buttons" turn a browser's D-pad dial into
  D-pad presses (`Controls.hat_events`, called from `Main._input`). ui_up, ui_down,
  ui_left and ui_right now take their controller buttons from the move actions, as
  ui_accept and ui_cancel take choose and back.

- Changed 2026-12-20 (camera distance): `WorldView.close_fov` widens the walking
  camera's view from camera_fov (62) to camera_fov_close (80) as it comes nearer than
  camera_fov_far_at (4.5 m), through `WideView.set_fov`; with little room behind, the
  camera rises toward camera_height_close (3.3); in fight and quiz rooms
  `best_swing` uses camera_room_ok_rooms (4.5); door_view_back is 5.0.

- Changed 2026-12-22 (smaller cubes): `CubeActor.make` takes a size (SCALE, 0.72, by
  default); `CubeActor.world_size()` reads tuning.json cube_world_scale (0.5) for the
  walking cube (`WorldView`), the bridge cube (`BridgeView`) and the karma cubes at
  the fight doors (`Dungeon._build_combat`). cube_radius 0.29, cube_wall_reach 0.62.

- Changed 2026-12-22 (lamps, bridges, camera): `Dungeon._lamp_dull` and `_lamp_lit`
  give the hall lamps' bowls (palette lamp_dull_mix, new lamp_lit_mix). In
  `WorldView._check_bridge` a push toward the camera needs bridge_start_hold_toward
  (1.1 s) instead of being refused; `steer_to_bridge` lines it up too. The walking
  camera's place is kept as an angle, flat distance and height round the cube
  (`_orbit`), each eased by `smooth_damp` at camera_orbit_rate (8; distance 2x coming
  in, 1.5x going out), in place of the straight-line ease of 6 per second.

- Changed 2026-12-22 (fight bonus, moves left): `RunState.fight_ended` takes the end
  energies and gives "bonus:<karma>" (`fight_bonus_kind`, scoring.json fight_bonus);
  `FightView._finish` passes `fs.child_energy` and `fs.karma_energy`;
  `FightWords.bonus_lines` adds the card line; `EndScreen` has a "bonus" line.
  `Rewards.quiz_left` and `Rewards.ways_left` count what a room still gives;
  `Dungeon.show_left` writes each board's line (called from `Main.refresh_world`);
  `QuizPanel` and `PuzzleView._draw_hud` show theirs; `HowToScreen` adds
  howto_left_claude to the "Moves" words.

Checks: `PLAYTEST_CHECKLIST.md` items 103 to 252.

---

# 10. Trace table (D13)

Checked against `docs/REQUIREMENTS.md` as it stands on 2026-11-28, approved by the
owner that day (DEC-081): 227 items in 20 groups after the first round (216 in 18 groups on
2026-11-27; eleven items and the groups PERF and TEST were added on 2026-11-28 and
approved the same day, DEC-092.) Two more items carry the second round's answers and
are newer than that approval: REQ-FIGHT-29 (DEC-086) and REQ-PERF-06 (DEC-088).
229 items in 20 groups after the second round. The round-5 answers (DEC-093 to
DEC-104) added thirteen items and the group TEXT: **242 items in 21 groups.** Counts
by group are given so a later change
shows. Numbering inside some groups is not in page order in that file (for example
REQ-PUZ-15 to -18 come before -13, and REQ-SCORE-12 before -04); every number from
01 to the last is present.

## 10.1 By group

| Group (items) | Built by | Tested by |
|---|---|---|
| START (27) | `screens/` title, profiles, new player, mode, starting moves, goal, ready; `rules/starting_moves.gd`, `names.gd`; `timers.json`, `text.json`, `palette.json`; title animation in `world/` | GUT for -16, -17, -19, -26, -27 and the search of -09; rest by playtest |
| DUN (26) | `world/` dungeon builder from `layout.json`; cameras; small and full map; `Router` for hand-offs; `rules/map_state.gd`; `tuning.json` | GUT for -19, -20, -21, -25 and layout counts (-01, -04, -05); rest by playtest |
| BRIDGE (10) | `modes/bridge`; `rules/bridge_model.gd`; `tuning.json`; `rules/scoring.gd` for -10 | GUT for -03, -04, -07, -08, -10 (model and bonus); rest by playtest |
| QUIZ (12) | `modes/quiz`; `quiz.json`; `rooms.json`; `rules/rewards.gd`, `move_loss.gd`; `AudioHub` speech for -11 | GUT for -02, -03, -05, -06, -07, -09 (four different names); rest by playtest |
| PUZ (18) | `modes/` four puzzle scenes; `rules/puzzle_*.gd`; `hints.json`; `rooms.json`; `timers.json` | GUT for -02, -03, -05, -06, -07, the models of -08, -09, -11, -12, -15 to -18, hint timing -13; rest by playtest |
| MOVE (18) | `moves.json`, `energy_table.json`, `rooms.json`; `rules/fight_rules.gd`, `boosts.gd`, `rewards.gd`, `move_loss.gd`; move looks in `art/`; new-move card in `screens/` | GUT for -01 to -04, -07 to -12, -16, -17, -18; looks -13, -14, -15 and card -05, -06 by playtest |
| FIGHT (29) | `rules/fight_rules.gd`, `lineup_rules.gd`, `karma_lineup.gd`; `modes/fight`; pre-fight pop-up; `fight.json`; the "fight in progress" mark in the run for -28 (section 4.3) | GUT for -01 to -20 and -25 to -29; view and looks -21 to -24 by playtest; -28 also Playtest 39; -29 (Esc warning) also Playtest 44 |
| KARMA (8) | `karmas.json`, `palette.json`; cube and headgear builders in `art/`; Guna follower in `world/`; `rules/boosts.gd` | GUT for -02 (codes), -05, -07; rest by playtest |
| KEV (7) | `rules/kevalgyan.gd`, `scoring.gd`; glow and message in `world/`; star on lamps; `text.json` | GUT for -01, -02, -04, -05; rest by playtest |
| SCORE (12) | `rules/scoring.gd`, `results.gd`; `scoring.json`; combat clock in `Session` | GUT for all twelve |
| END (9) | Ending scene in `world/`; end page and Hall of Fame in `screens/`; `rules/hall_of_fame.gd` | GUT for -05, -06, -08; -07 by the security check; rest by playtest |
| MODE (3) | A mode value in the run, read by `rules/` and scenes; mode-specific values in data files | GUT: one test per row of the REQ-MODE-02 table |
| CTRL (7) | `InputHub`, `controls.json`; "Stop for now?" box | Playtest 7 to 10; GUT checks every action has a key, a controller button and, where it applies, a click |
| SAVE (9) | `SaveStore`, `rules/save_codec.gd`, `run_state.gd`, `results.gd` (section 4) | GUT for -01, -02, -05, -06, -07; -03, -04 by the security check and playtest |
| SND (12) | `AudioHub`, `sounds.json`, `tools/sound_gen/`, files in `assets/audio/` (section 5) | GUT for -01, -02, the lists of -05, -07; rest by ear |
| LOOK (6) | `Look`, `art/`, `palette.json` (section 3) | Look-check pairs; -02 by checking the build holds no picture files |
| PLAT (13) | One project, three export presets, publishing by GitHub, the licence line (section 6, 7.6) | Playtest 1, 1b, 2, 2b, 2c, 42; step 0 |
| PERF (6) | Fixed-step movement and time-based timers; the level watcher in `Look`; the speed walk; load time (section 8) | GUT for -02 (60 and 30 steps); Playtest 35 to 38 and 45 for the rest |
| TEXT (5) | `text.json`, `quiz.json`; every screen that shows words | GUT compares the stored words with the approved lines, letter for letter; playtest for how they sit on screen |
| TEST (1) | Section 7.4; the publish recipe that stops on a failing test | This table; the recipe itself |
| CRED (4) | Title page credits strip; `text.json` | Playtest 5; GUT compares the two credit lines letter for letter with REQ-CRED-02, -03 |

## 10.2 Single items that need special treatment

| REQ | Why it is special | Where handled |
|---|---|---|
| REQ-START-04, -05 | A 3D animation as a menu background, running on the web | Same dungeon scene, scripted camera; in the speed walk (section 8) |
| REQ-START-09 | Must work with 20 to 30 players | One file per child; a 30-profile test (7.3) |
| REQ-START-25 | Differs by platform | Section 6.4 |
| REQ-START-26 | Letter board for a controller; A to Z, 0 to 9 and space (DEC-101) | Section 4.7 |
| REQ-END-09 | A removed player's place stays (DEC-101): needs a kept record | Section 4.2; side effects N1, N2 |
| REQ-KARMA-08 | A Guna is a small light, not a cube (DEC-099) | Section 3.2 |
| REQ-TEXT-03 | "Sheds up to N energy"; a boosted move can shed more than N | Side effect N3 |
| REQ-DUN-06, -08, -16, -23 | Marked "Claude's reading, not confirmed" in the build list | Built as read; listed for the owner when the build list is approved |
| REQ-DUN-15 | "The same spot" after a fade | `Router` keeps the walking scene alive under the mode scene |
| REQ-DUN-26 | Numbers come from the samples | Section 3.5; build step 4 |
| REQ-BRIDGE-10 | "First attempt" must survive closing the game | Saved after a first fall too (section 4.3) |
| REQ-QUIZ-10 | Wording approval is thin (gap G-17) | Words in `quiz.json`; nothing changed by this design |
| REQ-QUIZ-11, REQ-SND-08 | Speech: not in the first version (DEC-075) | Section 5.3: file names kept ready, nothing spoken |
| REQ-PUZ-15 | "Any press" from any device | `InputHub` reports any input at all |
| REQ-MOVE-08, -10, -11 | The numbers a child's whole fight rests on | Cell-by-cell tests; table checks (2.8) |
| REQ-MOVE-13, REQ-KARMA-06 | Guna look: decided 2026-11-28 (DEC-099) | Section 3.2 |
| REQ-FIGHT-22 | Captions each round: words approved 2026-11-28 (DEC-098) | `text.json` |
| REQ-SCORE-12 | A starting move and its points (gap G-23) | Built as the build list reads it; one data flag to turn if the owner says otherwise |
| REQ-SAVE-03, -04, REQ-END-07 | Nothing online | The game has no network code (security check 2) |
| REQ-SND-01 | Missing file must be silent | `AudioHub` rule (5.4) |
| REQ-SND-03 | Computer-made | `tools/sound_gen/` (5.2) |
| REQ-LOOK-04 | Look C in lights and materials, side by side | Section 3.3 |
| REQ-LOOK-06 | The video differs from later rules | "Newer rules win" (DEC-090, 2026-11-28); the video is the reference for look and feel only |
| REQ-PLAT-05, REQ-PLAT-10 | Mac cannot be tested here; the download ships untested as a written risk (DEC-085) | Section 6.3; the Definition of Done point is open |
| REQ-FIGHT-28 | Needs a mark saved at the start of a fight; what the child sees is open (gap G-24) | Section 4.3 |
| REQ-PERF-03, -04 | A Low look that nobody has approved yet (gap G-26). No setting on screen (DEC-089) | Section 8.5 |
| REQ-PERF-05 | This PC only, risk accepted (DEC-094) | Section 8.3, 8.8 |
| REQ-PLAT-07 | Web first | Section 9 |

## 10.3 What could not be traced

- **Nothing in the 242 items is left without a design part.**
- Items that cannot be **finished** from the documents as they stand: REQ-PERF-04
  (the Low picture, not yet made). Everything else has its answer (DEC-098 to
  DEC-110). The count is unchanged by the last round: 242 items.
- The trace was first made on 2026-11-27 and checked again on 2026-11-28 against
  the approved file: every REQ number named in this document exists there.

---

# 11. Design risks (D14) and questions for the owner

## 11.1 Risks

Numbered TR so they do not mix with R-01 to R-11 in `docs/DECISION_LOG.md`.
"How likely" is Claude's judgement, not a measurement.

| ID | Risk | How likely | How bad | What is done |
|---|---|---|---|---|
| TR-01 | The web version is too slow on the Paathshala PC. The PC is unknown (G-20) | Not known until step 0 | High: the web version is a must | Step 0 on that PC; speed walk at step 3; the fall-backs of 8.3; the exe as the Paathshala's way to play. Same risk as R-03, A-03 |
| TR-02 | A browser or a person clears the saved characters | Likely somewhere, over time | High for that child: all progress gone. The game cannot prevent it | Ask for persistent storage; plain words for the adult; exe on the Paathshala PC; never claim it is safe |
| TR-03 | Look C cannot be matched on the web way of drawing | Some difference is certain; a difference the owner minds: possible | Medium | Look sample at step 3, before the rest is built on it (A-05) |
| TR-04 | The Mac version is never opened on a real Mac | Likely unless a helper is named | Medium: one line of the release Definition of Done cannot be ticked | GitHub Mac machine as a part-check; question T2 |
| TR-05 | Mac families cannot get past Apple's warning | Possible | Medium for them | Written steps with pictures from the helper; web link as the easy way |
| TR-06 | A new Godot (4.8) arrives and GUT, or something in this design, does not fit it yet | Likely: 4.8 is one step from release today | Low to medium: a delay or a version choice | Question T5; every "not verified" in this file is tried at step 0 on the real version |
| TR-07 | No voice with a clean licence says the karma names properly | Likely | Medium: speech is in the approved design | Question T4; speech last; everything spoken is on screen |
| TR-08 | Computer-made music sounds thin or harsh to young ears | Possible | Medium | Samples approved first; real instruments stay possible later (DEC-037 "for now") |
| TR-09 | A controller is mapped wrongly in the Paathshala's browser | Possible | Medium | Tested at step 0 with the real controller; keyboard and mouse always work |
| TR-10 | The game's tables drift from the documents and the simulator | Possible over time | High if unnoticed: wrong fights | The three guards of 2.8 |
| TR-11 | "As in the approved video" (Definition of Done item 3) is read differently by owner and builder, since later rules changed parts of it (clash C-2) | Possible | Medium | The build follows the later decisions; the owner is asked to confirm that reading when the build list is approved |
| TR-12 | A number is only in the video, not in any sample file | Possible | Low | Listed for the owner at step 4, not guessed |
| TR-13 | Publishing breaks when GitHub or Godot change something, and only the owner is there to mend it | Possible over years | Medium: the link stops updating; the last good build stays up | Keep the recipe short; written steps to publish by hand as a fall-back |
| TR-14 | The first load is too long on slow internet | Not known | Medium | Size watched from step 0; sound files kept small; first-load target (8.2) |
| TR-15 | Windows warns about the unsigned exe and the volunteer stops | Possible | Low to medium | Written steps; the volunteer's main way is the link (DEC-033) |
| TR-16 | A later release cannot read older saves | Low with the version steps | High (Critical by the bug rules) | Section 4.5 and its tests |
| TR-17 | Open gaps (G-09 words, G-11 speech, G-13 Guna looks, G-23) stop steps 7 to 12 | Certain unless answered | Medium: waiting | Asked before each step, in one batch each |
| TR-18 | The work is large for one person and no date exists | Likely to take long | Medium | Small steps, each one usable; nothing is built ahead of its check |
| TR-19 | A save written just before the browser is closed is lost | Not verified | Medium: one room's progress | Tested at step 2; the "Stop for now?" box waits for the save before saying goodbye |

**Risks after the answers of 2026-11-28.**
- TR-01: unchanged, and now the only way the Paathshala plays is the web link
  (DEC-072). Answer: section 8 (REQ-PERF-01 to -05). The machine is still unknown.
- TR-02: **larger.** Claude's way round it (the exe at the Paathshala) was not
  chosen. All the Paathshala's characters are in a browser. Accepted by the owner's
  choice of DEC-072, as Claude reads it; not confirmed in the owner's words.
- TR-04, TR-05: **open.** Both Mac ways are made (DEC-073). Nobody is named to try
  the download on a Mac.
- TR-06: open. The Godot version question was not answered.
- TR-07: closed for the first version by DEC-075 (no speech).
- TR-13: unchanged; DEC-074 chooses the GitHub build.
- **TR-20 (new).** With no reading aloud, the youngest children get less help in
  kid mode. Likely to matter for some 5 year olds; how much is not known. Part of
  R-02, checked at the playtest.
- **TR-21 (new).** The Low look may not be something the owner accepts, and then
  slow PCs have no fall-back. Shown early, at step 3.
- **TR-22 (new).** A power cut or a crash during a fight costs a standard-mode
  child a move through no fault of theirs (DEC-080). Rare; small; told to the
  owner here.
- **TR-23 (new).** The Paathshala uses a board and a laptop. If the link is opened
  on different machines on different days, children will not find their
  characters. Follows from DEC-043 and DEC-072.

**Risks after the second round of 2026-11-28.**
- TR-01: **open, and with less evidence than planned.** No second PC; the
  Paathshala laptop cannot be tested (DEC-083). What is left is in section 8.8.
- TR-02, TR-23: **accepted by the owner** (DEC-084: "I accept this risk").
- TR-04, TR-05: **accepted by the owner as a written risk** (DEC-085: "Ship it
  untested, as a written risk"; the text is in 6.3). The Definition of Done point
  stays open.
- TR-06: closed by DEC-082.
- TR-11: closed by DEC-090 ("Newer rules win").
- TR-14: has a target now (DEC-088); still unmeasured.
- TR-17: eased by DEC-091 for checks; the word and look gaps (G-09, G-11, G-13,
  G-23) are unchanged.
- TR-21: unchanged. The Low look is still unseen.
- TR-22: **accepted by the owner** (DEC-087: "Accepted").

**Risks after round 5 (2026-11-28).**
- TR-01: **accepted by the owner** (DEC-094: "This PC only, risk accepted").
- TR-04, TR-05: accepted, and the Definition of Done point is settled (DEC-093).
- TR-17: closed for words, Guna looks, tunes and the starting-move points
  (DEC-098, DEC-099, DEC-101, DEC-102). One point left: r5_q_comeback.
- **TR-24 (new).** A removed player's place stays in the Hall of Fame (DEC-101).
  Over time the list can fill with names of children who no longer play there,
  and nothing in the design removes one. Small. Side effects N1, N2.

**Conflicts.** No two owner decisions clash inside this design. Four places where a
rule and a fact pull apart, each turned into a question or a choice above:
"no accounts" and a warning-free Mac app (T2, DEC-073); "newest Godot" and "tests
with GUT" (T5, settled by DEC-082); "never track build output" and publishing from a branch (T3, avoided by way
1); "as in the approved video" and the later rules (clash C-2, closed by DEC-090). One
point is open between two owner decisions: "Ship it untested" (DEC-085) and "the Mac
version runs" (DEC-069); see 6.3.

## 11.2 Questions for the owner

**Answered on 2026-11-28** (section 0): T1 (DEC-072), T2 (DEC-073), T3 (DEC-074),
T4 (DEC-075), T6 (DEC-076), T7 (DEC-077), T8 (DEC-078), T9 (DEC-079), and small gap
S3 (DEC-080). The build list is approved (DEC-081).

**Answered in the second round, 2026-11-28** (section 0): T5 (DEC-082), T10
(DEC-085), T11 (DEC-083), T12 (DEC-088), S3c (DEC-086), S8 (DEC-089).

**Answered in round 5, 2026-11-28** (section 0): T14 (DEC-094), T15 (DEC-093), S1,
S2, S3b, S3d, S4, S5 (DEC-101), S6, S7 (DEC-104).

**Answered in the last round, 2026-11-28** (section 0): S3a (DEC-105), N1 (DEC-106),
N2 (DEC-107), N3 (DEC-108), N5 (DEC-109).

**Still open.**

**T13. The Low look** (REQ-PERF-04). Nothing to answer today. A picture comes at
build step 3. Blocks: shipping any build that can step down.

## 11.3 Small gaps and side effects

S1 to S8 are answered, except S3a (above): S1 "No, it stays"; S2 "Where it last
saved"; S3b "Yes, up to the last finished round"; S3c DEC-086; S3d "No, nothing is
lost"; S4 "A to Z, 0 to 9 and space"; S5 "For the computer"; S6 "Accept the
silence"; S7 "Both"; S8 DEC-089.

**Side effects of the round-5 answers, and what became of them.**

- **N1.** May a new child take a removed child's name? Answered: "No, it stays
  taken" (DEC-106).
- **N2.** Can a kept Hall of Fame place be taken off? Answered: "No way in the
  first version" (DEC-107).
- **N3.** "Sheds up to 2 energy" on a boosted move. Answered: "Line stays the
  same"; the fight caption shows the real number lost (DEC-108).
- **N4.** The clock stops in the "Stop for now?" box but runs in the pre-fight
  pop-up. Nothing to decide; noted.
- **N5.** Teaching lines. Answered: "Capital and full stop", words unchanged
  (DEC-109).
- **N6.** Gunas are small lights, not cubes (DEC-099). Noted.

**Flagged after the last round. Reported, not settled.**

- **N7.** A removed child with **no** Hall of Fame place: is that name free
  again? Answered 2026-12-05 (DEC-114): "yes, the name is free again".
- **N8.** With DEC-106 and DEC-107 together, a child removed by mistake who had
  a Hall of Fame place cannot be made again under the same name on that
  computer. Follows from the two answers; noted.
- **N9.** "Nothing in either mode" (DEC-105) means a standard-mode child can lose
  a move on coming back with no message. The approved line "You left the fight.
  It counts as lost." is not used. Follows from the answer; noted.

Still open in the build list: G-21 (number, place and date of the playtest), G-22
(checks, written step by step), G-26 (the Low picture). G-24 is closed (DEC-105).

## 11.4 Everything in this file that is "not verified"

1. Whether GitHub Pages can send the two special headers (not needed by this design).
2. The size of the web build for Godot 4.7 or 4.8. (**Found 2026-11-28** for the step
   0 page on 4.7.2: engine file 39.5 MB before squeezing, 10.2 MB as GitHub sends
   it. It will grow as the game is built.)
3. GUT running with no window (`--headless`) on Windows. (**Resolved 2026-11-28:**
   it works, with Godot 4.7.2 and GUT 9.7.1; section 7.1.)
4. A GUT version for Godot 4.8.
5. GPU particles in the web way of drawing (CPU particles used instead).
6. Whether two Godot games on one web address share a save store.
7. Whether a save made just before the tab closes always lands.
8. Whether two music players stay in step on the web.
9. Which font Godot builds in, and its licence wording.
10. Whether files made by a GPL voice program are free of the GPL.
11. Any voice with a clean licence that says the karma names properly.
12. What the sound script needs on this PC to write `.ogg` files. (**Found
    2026-12-05:** numpy and ffmpeg's Ogg Vorbis writer; section 9.7.)
13. The Windows warning for an unsigned exe.
14. The price of Apple's developer membership.
15. The exact web address of the link, until Pages is switched on. (**Resolved
    2026-11-28:** `https://rahijaingithub.github.io/KarmaDungeon/` works.)
16. A tool that measures test coverage for GDScript.
17. Claude did not watch the approved video; what is "in the video" is taken from the
    documents and the sample files.
18. The name of Godot's fixed-step setting in the newest version, and what Godot
    does when a PC cannot keep up with the fixed steps.
19. How browsers slow a tab that is not in front.
20. The exact wording of GitHub's Pages buttons on the day.
21. The Path to Moksha notes were read by the coordinator; the writer of section 8
    did not open them.
22. Running a browser with its graphics done in software, as a harsher speed test.
23. How well drawing the 3D picture larger copies a weak graphics chip.

---

---

# 12. What is still "Claude's proposal, not approved"

After the last round of 2026-11-28. Five of the earlier nine were settled:
- P1 (what a child sees on coming back): decided the other way, "Nothing in
  either mode" (DEC-105).
- P3 (pop-up time not counted), P6 (the Mac download page says it has not been
  tried on a Mac), and from P4 and P5: small letters shown as typed, names the
  same if they differ only in capitals, a karma tune on every entry: approved
  (DEC-110).
- P9 (teaching lines with a capital and a full stop): approved (DEC-109).

What is left:

| # | Where | The proposal |
|---|---|---|
| P2 | 4.2 | A small file `fame_kept.json` holds a removed player's name, colour and best scores (that the place and the name stay is decided, DEC-101, DEC-106; the file is Claude's way of doing it) |
| P4 | 4.7 | Names are compared ignoring spaces at the ends; the search finds any name that contains the typed letters; numbers and spaces count toward the 12 |
| P5 | 5.2 | The new Clear Lane chime is named `puzzle_lane_green.ogg` |
| P7 | 8.6 | Hand-off target: entering a fight, a puzzle or a bridge never freezes the picture for longer than the fade |
| P8 | 8.8 | The slowed-down speed walk on this PC, as an optional extra |

P10 (a removed child with no Hall of Fame place frees the name) was decided by the
owner on 2026-12-05 (DEC-114). The tidy-code tool was Claude's to choose
(DEC-113); it is a delegated choice, not a proposal awaiting approval.

Not proposals, but Claude's own numbers under the owner's delegation (DEC-077),
tuned by measurement: 60 and 30 pictures a second; 45 for 3 seconds; what each
level switches off (section 8).

Also still marked in the build list as "Claude's reading, not confirmed" and built
as read: REQ-DUN-06, -08, -16, -23; "and no others" in REQ-MODE-02; the eight
headgear designs (REQ-KARMA-04); where each lamp stands (REQ-DUN-11).

*Approved by the owner on 2026-11-28 (DEC-097; then DEC-112, "Approved, start
building"), with the "not verified" points of
section 11.4 and the proposals of section 12 left open as said at the top.*
