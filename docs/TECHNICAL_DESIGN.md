# Karma Dungeon — Technical Design

- **Status: Draft, not approved.**
- **Date:** 2026-11-27
- **Written by:** Claude, from the project documents and from facts checked on the web
  today.
- **Serves:** `docs/TASKS.md` Design Gate items D3, D4, D7, D10, D11, D12, D13, D14.
- **No game code exists.** This file describes how the game would be built. It builds
  nothing.

## How to read this file

- Section 1 is the one-page summary in plain words. The rest is detail for the builder.
- **Everything in this file is "Claude's proposal, not approved"**, except lines that
  name an owner decision (DEC-nnn) or a build-list item (REQ-...).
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
- Open the link on the **Paathshala PC** at the first step and send back a photo of
  the facts it shows.
- At each step: open the link, look, and tick.
- Listen to the sample sounds and voices and tick.
- Find **one person with a Mac** to open the Mac version once before release.

**To decide (section 11 has the choices, with Claude's suggestion first):**

1. Which computer and browser the Paathshala uses. Nothing in the documents names
   them, so no speed target can be fixed yet.
2. How the Mac version is handled. Apple asks for a paid account to make a Mac app
   open without warnings. You have said no accounts.
3. How the web link is published: built by GitHub itself (suggested), or built here
   and uploaded.
4. How the spoken words are made, and in what language and accent.
5. Which Godot version, if the test tool is not yet ready for the very newest one.
6. The least amount of automated testing you accept.
7. The speed target numbers (after point 1).
8. The Hall of Fame question you already have open (Q36).
9. Where the small legal notice for Godot goes.

## What could go wrong

- **A browser can delete the saved characters.** The web version keeps characters
  inside the browser. If someone clears the browser's data, uses a private window, or
  the school PC wipes itself each day, the characters are gone. The game cannot stop
  this. On the Paathshala PC the exe is the safer way to play.
- **The web version and the exe on one PC do not share characters.** A child made in
  one is not in the other.
- **The Mac version cannot be tested here.** There is no Mac. It can be made on this
  PC, but someone with a Mac has to open it. A parent opening it will see a warning
  from Apple and must follow written steps.
- **Speed on the Paathshala PC is unknown** until the link is opened there. This is
  why step 1 is so small and comes first.
- **Look C may not match the video exactly.** The web version must use Godot's
  simpler way of drawing. Some effects in the sample video have no exact twin there.
  The check is your eye, side by side.
- **Computer-made sound will sound simple.** It will not sound like real bansuri or
  tabla. A computer voice may say the karma names wrongly.
- **A game controller may behave differently in different browsers.**
- **The job is big.** 216 build-list items, 14 moves to animate, 4 puzzles, over 100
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
  for a few weeks after a new Godot comes out. See question T5.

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
├── .github/workflows/         new, only if question T3 is answered "GitHub builds"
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
| `quiz.json` | For each room: the question and four choices in kid wording and standard wording; which choice is right, no effect, wrong | REQ-QUIZ-10 (words in `PUZZLE_QUIZ_DRAFT.md` §4) |
| `hints.json` | Kid-mode hint words and which picture hint goes with each | REQ-PUZ-14 |
| `scoring.json` | Every point value, the time-bonus start, Kevalgyan's speed and bonus changes | REQ-SCORE-01 to -07, REQ-KEV-04, -05 |
| `fight.json` | Rounds, moves per side, starting energy, energy cap, line-up limits, move-loss limits | REQ-FIGHT-01, -02, -04; REQ-MOVE-16 |
| `timers.json` | The 20-second choices, the 20-second hold to remove a player, the 30-second hint wait | REQ-START-10, -18; REQ-FIGHT-18; REQ-PUZ-13 |
| `tuning.json` | Speeds and sizes: walk, run, bridge swing for each mode, gusts, room sizes, sweets rhythm, sand timer, pad fill time, lane open time, camera places | DEC-068: read out of the approved samples (section 3.5) |
| `layout.json` | Where the hall, arms, rooms, bridges, lamps and Siddhashila stand | REQ-DUN-01 to -12; sizes from the samples |
| `palette.json` | Karma colours, the five cube colours, look C colours | REQ-KARMA-02, REQ-START-12 |
| `text.json` | Every word shown on screen, by a short key | REQ texts; the missing ones are gap G-09 |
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
| `GameData` | Loads and checks the data files once | read by everything |
| `Session` | Holds the chosen profile and the run in progress; the only part that changes them, always through `rules/` | `rules/`, `SaveStore` |
| `SaveStore` | Reads and writes the save files (section 4) | the disk or the browser's store |
| `AudioHub` | Plays music, sounds and speech by name; silent when a file is missing (section 5) | sound files |
| `Router` | Moves between screens and views, with the fades | scenes |
| `InputHub` | One set of named actions for keyboard, mouse and controller; knows which was used last; reports "any press" for the Quiet Pad | Godot input |
| `Settings` | Music slider, sound slider, mute, full screen | `SaveStore`, `AudioHub` |
| `Look` | Builds the lights, sky and shared materials of look C | `art/` |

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
| Cubes (player, karma, Guna) | A rounded-box mesh built in code. Face (eyes, mouth) from small flat shapes on the front, so faces can change (calm, "ouch" for the player only). Karma cubes: light outline and light face (REQ-KARMA-03). |
| Headgear (8) | Small meshes built from Godot's basic shapes (box, cylinder, cone, ball, ring) by one script per karma. The eight designs are Claude's and not approved one by one (REQ-KARMA-04). |
| Stone, wood, plaster | Godot's noise pictures made at start-up, tinted by the palette. No image files. |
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
| Letters | A font is a file. Godot ships with a built-in font, so none has to be supplied. Not verified: which font that is and its licence wording. To check at set-up. |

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
- Anything the later decisions changed (REQ clash C-2): one Quiet Pad solve giving
  two moves; older scoring of puzzles.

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
| `settings.json` | Music volume, sound volume, mute, full screen. One for the computer, not one per child (the documents do not say; small gap S5 in section 11) |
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
- where the cube was at the last save (small gap S2).

**The Hall of Fame is not a separate file.** It is worked out from the profiles on
that computer: each child's best score in each mode, sorted highest first, top ten,
equal scores in the order they were set (REQ-END-05, -06, -08; DEC-062). The order is
kept by a running count, not by the computer's clock, because a PC clock can be
wrong. What happens to a removed player's place is not decided (small gap S1).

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

Nothing is saved in the middle of a fight, a puzzle or a bridge. Opening the game
again puts the child back before it. What that means for the combat clock is not
decided (small gap S3).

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
  nobody has asked for.
- The exe keeps its files in a normal folder. An adult can copy that folder to keep
  it safe. For the Paathshala PC, where 20 to 30 children's characters matter most,
  the exe is the safer choice (question T1).

## 4.7 Names (DEC-064, REQ-START-26)

- Up to 12 letters. Two children on one computer may not have the same name.
- "The same" is judged ignoring capitals and spaces at the ends, so "Mira" and
  "mira " clash.
- With a controller the name is picked from a letter board on screen.
- Which characters count as "letters" is not decided (small gap S4). The words shown
  when a name is taken are in gap G-09.
- The search bar (REQ-START-09) finds any name that contains the typed letters,
  ignoring capitals.
- A name is shown as plain text only, never read as formatting.

## 4.8 Q36, still open

`TASKS.md` Q36 asks whether the Hall of Fame stays on each computer (today's rule,
DEC-043) or becomes a file the owner updates by hand. This design builds today's
rule. If the owner picks the hand-updated file, the web build would read one extra
file placed beside the game; that is an addition, not a rebuild.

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
tunes, 8 spoken names and 20 quiz speech files from the owner's answers; 6 more
proposed and not approved. No sound is listed for Clear Lane (gap G-11).

## 5.3 Spoken words (REQ-SND-08, REQ-QUIZ-11)

28 lines: 8 karma names, 4 kid-mode questions, 16 kid-mode choices. Language, accent
and when each plays are not decided (gap G-11). Three ways, none needing an account:

| Way | How | Good | Bad |
|---|---|---|---|
| **A. Files made ahead by an offline voice program** | Run once on this PC; save 28 files under the approved names | Same voice on every computer; follows the sliders; follows the missing-file rule | A voice with a clean licence must be found and read line by line; names like "Jnanavaraniya" may come out wrong; a wording change means making that file again |
| **B. The computer's own voice, live** | Godot asks Windows, the Mac or the browser to speak the text | No files, no licence question | A different voice on every computer; may be missing or slow on the web; names likely said wrongly; not the same as "a file that may be missing" |
| **C. A person records them later** | Owner or a teacher speaks 28 lines into a phone | Right pronunciation; no licence question | Not computer-made; DEC-037 says computer-made "for now" |

Claude's suggestion: **A**, tried first with a short sample for the owner's ear, and
only with a voice whose licence has been read and allows the files to be passed on.
If no such voice passes, fall back to **B** or leave speech silent for the first
release and use **C** later. Leaving it silent breaks no rule of play, because every
spoken word is also written on screen (REQ-SND-02) and the game must work with any
sound file missing (REQ-SND-01); it would leave REQ-SND-08 unmet, so it is the
owner's call (question T4).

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
- **First click rule on the web:** the title page is silent until the child's first
  key press or click, then the music starts. No extra "click to start" screen is
  added (small gap S6).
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
`index.html`; the test add-on and `tests/` left out of the build; a "Licences" line
on the page under the game (question T9); Quit returns to the title page
(REQ-START-25).

**Publishing. Two ways, both with no new account.**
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

The link would be `https://rahijaingithub.github.io/KarmaDungeon/` (GitHub's usual
form for a repository's pages; not verified until Pages is switched on).

During the build the link shows work in progress, since no child has the link yet
(DEC-033 gives it to the volunteer at release). From the release on, the link is
only updated on purpose, from a named version.

**Owner by hand for the web:** switch on Pages (once); open the link and tick at each
step; keep the GitHub account safe (section 7.5).

## 6.2 Windows exe

- Made on this PC from the same project with Godot's export templates (a free
  download inside Godot). One `.exe` with the game data inside it; Godot allows this
  up to about 3.89 GB.
  Checked: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html
- 64-bit (x86_64), the usual PC kind. Whether the Paathshala PC is 64-bit is part of
  question T1.
- Not signed. Signing needs a bought certificate. Not verified: Windows may show a
  blue "Windows protected your PC" box the first time a downloaded, unsigned exe is
  run; if it does, written steps ("More info", then "Run anyway") go with the exe.
- Where the exe is fetched from is not decided (small gap S7). No new account is
  needed for a download kept on the repository's own "Releases" page.
- Quit closes the game (REQ-START-25).

**Owner by hand:** copy the exe to the Paathshala PC; run Playtest items there.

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

**Testing with no Mac: it cannot be done here.** Not by the owner, not by Claude.
What can be done:
- A GitHub Mac machine makes the app, starts it and runs the automated tests on it.
  That shows it starts and the rules work on a Mac. It does not show how it looks,
  sounds or feels, and it does not meet Apple's warning (the warning is for files
  downloaded by a person).
- **One person with a Mac** opens the zip by the written steps and runs the playtest
  item "2b" once before release. Without that person, "the Mac version runs" cannot
  be ticked honestly, and the owner would have to drop it or accept it untested in
  writing (question T2).

**Owner by hand:** find the person with a Mac; send them the zip and the steps;
record what they saw.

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
- Not verified: GUT's page does not mention `--headless` or Windows. Running GUT
  with no window on this Windows PC is tried at step 0. If it does not work, the
  tests run with a window that opens and closes by itself; nothing else changes.

## 7.2 How tests are run

- On this PC: one command (a small `run_tests` script) → pass or fail with an exit
  code. Before every commit of game code (Definition of Done item 2, `CLAUDE.md`).
- On GitHub (if publishing way 1): the same command runs before the web build is put
  on the link. A failing test stops the publish.
- Inside Godot: GUT's own panel, for the builder.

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

## 7.4 The minimum — a proposal for the owner to approve (question T6)

**Claude's proposal, not approved:**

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
animation; look C side by side; play by children. Most build-list items read "Check:
none yet" (REQ gap G-22); the playtest list has to grow with the build. New items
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
   GUT (MIT, not shipped). Any voice used (section 5.3). The built-in font.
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

**It cannot be fixed today.** The Paathshala PC and its browser are not named
anywhere in the documents (REQ gap G-20; `DECISION_LOG.md` A-03). A target only
means something on a named machine.

## 8.1 The question to ask (question T1)

> Which computer do the children use at the Paathshala? Please send, if you can:
> the make and model, or a photo of Settings → System → About (it shows the
> processor, the memory and the Windows version); which browser is on it (Chrome,
> Edge, Firefox) ; whether the internet there is steady; and whether you can open a
> test link on it.

To make this easy, the very first web build (step 0) shows these facts on screen:
browser, graphics chip as the browser names it, screen size, pictures drawn each
second, and how long the game took to load. The owner photographs the screen.

## 8.2 The proposed target — Claude's proposal, not approved

Measured on the Paathshala PC, in its browser, at its own screen size, web version
first (DEC-025):

| What | Proposed target | How it is measured |
|---|---|---|
| Smoothness | Never under 30 pictures a second during a fixed test walk: title animation, Central Hall with all eight lamps lit, one bridge, one fight with a boosted move, Room 4 | A test build records the lowest and the average over the walk and shows them at the end |
| First load | From clicking the link to the title page showing: within 20 seconds the first time on the Paathshala's internet; within 5 seconds on later visits | The step-0 page shows its own load time; the owner also times it by a watch |
| Hand-off | Entering a fight, a puzzle or a bridge never freezes the picture for longer than the fade itself | Seen in the test walk; the build logs the longest single gap |
| Size | The download as GitHub sends it is noted at every step, so growth is seen early | The browser's network list |

Why these: the game is slow-paced and turn-based, so 30 a second is enough and is
reachable on older PCs; the approved video itself was recorded at 20 pictures a
second (`prototypes/final_gameplay/BRIEF_SHARED.md`). The load times are Claude's
guess at what a child will wait for; they are the softest numbers here and should be
set again once the Paathshala's internet is known.

## 8.3 If the target is missed

In this order, each one checked on the link: fewer lights that cast shadows; glow
off; fewer particles; draw the 3D picture at a smaller size and stretch it; simpler
materials. The game would choose a "light" setting by itself on a slow machine,
because Settings holds only sound choices (REQ-START-02) and a new option there would
be a design change.

---

# 9. Build order for Phase 3

This is an order, not a schedule. No dates. It becomes the Phase 3 plan only when
Phase 2 closes (`CLAUDE.md`, phase gate). Web first throughout (DEC-025). **Every
step ends with the link updated and something the owner can open and tick.**

| Step | What is built | What the owner opens and checks | REQ groups |
|---|---|---|---|
| 0. Set-up | Godot project in `game/`; GUT with one passing test; publishing to the link; one sky cube on a floor; the facts page of 8.1; type a name, close the browser, open again, name still there; a click makes a sound; press a controller button and see it named | The link opens with nothing to install, on this PC **and on the Paathshala PC**; photo of the facts | PLAT-01, -02, -03, -07; first proof for SAVE and CTRL |
| 1. Rules and data | All data files; all of `rules/`; the tests of 7.3 except puzzles; the table checks of 2.8 | A plain "fight tester" page on the link: pick two line-ups, read each round as words. A page listing every test and its pass | MOVE, FIGHT, KEV, SCORE, MODE (rules); KARMA-05, -07 |
| 2. Thin slice | Title page (plain) → pick or make a character → Central Hall → walk to Room 1 → its quiz → walk to one combat room → one fight → back. Autosave and Continue. Keyboard and mouse | Play the slice start to end; stop in the middle; come back | START (part), DUN (part), QUIZ (part), FIGHT (part), SAVE, CTRL (part) |
| 3. Look C sample | Lights, sky, materials on the hall, one arm, one room, one karma cube; the look-check scene; the speed walk | Pairs of pictures beside the video; the speed numbers on the Paathshala PC | LOOK; D12 |
| 4. Numbers from the samples | `tuning.json` and `layout.json` filled from the sample pages, each with its source | A list of every number and where it came from | DUN-26; DEC-068 |
| 5. Whole dungeon | Four arms, twelve rooms, roofs, lamps, Siddhashila, walking camera, small map, full map, door and room names | Walk everywhere; open the map | DUN |
| 6. Rope bridges | Twelve bridges, side view, lean bar, flip, fall, kid and standard swing, gusts, first-try bonus | Cross in both modes | BRIDGE; SCORE-04, -05; KEV-04 |
| 7. Fights, complete | Fight screen; all 14 move looks; pre-fight pop-up; karma cubes, colours, headgear; dust; Guna freed and following; lamp lights; tie box; losing a move | Fight each karma; watch each move | FIGHT, MOVE, KARMA |
| 8. Quiz rooms | Four quizzes, both wordings, closing after each answer, new-move card, move lost | Answer each choice in both modes | QUIZ; MOVE-05, -06 |
| 9. Puzzles | One at a time: Covered Lamps; Rolling Sweets; Closing Gates; Room 4 (Quiet Pad and Clear Lane); kid-mode hints | Solve each way; fail on purpose | PUZ |
| 10. Start screens, complete | Profile cards and search with 30 players; remove by 20-second hold; colours; mode; starting moves with ring; goal; ready and continue; restart; letter board; controller everywhere; "Stop for now?" | Go through as a new child and as a returning child, with each control | START, CTRL, SAVE-05, -06 |
| 11. Kevalgyan, ending, results | Kevalgyan message, glow, speed and star hints; the ending; end page with score counted up; Hall of Fame | One run with Kevalgyan and one without, to the Hall of Fame | KEV, END, SCORE |
| 12. Sound | Samples first for approval; then effects, music, karma tunes, speech; sliders and mute; missing-file check | Listen; play with sound off; remove a file | SND; START-02 |
| 13. Title page, final | The swastika animation with roofs appearing in the tilt; name, line, menu, credits strip; full-screen box; How to play | Compare with title sample v10 | START-01 to -07, -25; CRED |
| 14. Exe and Mac | Windows exe; Mac zip with opening steps; GitHub Mac machine starts it | Exe on the Paathshala PC; the Mac helper's report | PLAT-04, -05, -06 |
| 15. Full check | The whole of `PLAYTEST_CHECKLIST.md` on web, exe and Mac; speed target; security check | Tick the list | all; Build Gate |

Steps 2 and 3 come early on purpose: they are where the two biggest unknowns (saving
in a browser, speed and look on the web) show themselves while little has been built
on them (`DECISION_LOG.md` R-03, A-03, A-04, A-05).

Words not yet written (gap G-09) and Guna looks (gap G-13) are needed at steps 7, 8,
10 and 11. They are asked before those steps, not guessed.

---

# 10. Trace table (D13)

Checked against `docs/REQUIREMENTS.md` as it stood when this file was finished on
2026-11-27: **216 items in 18 groups.** Counts by group are given so a later change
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
| FIGHT (27) | `rules/fight_rules.gd`, `lineup_rules.gd`, `karma_lineup.gd`; `modes/fight`; pre-fight pop-up; `fight.json` | GUT for -01 to -20 and -25, -26, -27; view and looks -21 to -24 by playtest |
| KARMA (7) | `karmas.json`, `palette.json`; cube and headgear builders in `art/`; Guna follower in `world/`; `rules/boosts.gd` | GUT for -02 (codes), -05, -07; rest by playtest |
| KEV (7) | `rules/kevalgyan.gd`, `scoring.gd`; glow and message in `world/`; star on lamps; `text.json` | GUT for -01, -02, -04, -05; rest by playtest |
| SCORE (12) | `rules/scoring.gd`, `results.gd`; `scoring.json`; combat clock in `Session` | GUT for all twelve |
| END (8) | Ending scene in `world/`; end page and Hall of Fame in `screens/`; `rules/hall_of_fame.gd` | GUT for -05, -06, -08; -07 by the security check; rest by playtest |
| MODE (3) | A mode value in the run, read by `rules/` and scenes; mode-specific values in data files | GUT: one test per row of the REQ-MODE-02 table |
| CTRL (7) | `InputHub`, `controls.json`; "Stop for now?" box | Playtest 7 to 10; GUT checks every action has a key, a controller button and, where it applies, a click |
| SAVE (7) | `SaveStore`, `rules/save_codec.gd`, `run_state.gd`, `results.gd` (section 4) | GUT for -01, -02, -05, -06, -07; -03, -04 by the security check and playtest |
| SND (9) | `AudioHub`, `sounds.json`, `tools/sound_gen/`, files in `assets/audio/` (section 5) | GUT for -01, -02, the lists of -05, -07; rest by ear |
| LOOK (6) | `Look`, `art/`, `palette.json` (section 3) | Look-check pairs; -02 by checking the build holds no picture files |
| PLAT (8) | One project, three export presets, publishing (section 6) | Playtest 1, 2, 2b; step 0 |
| CRED (4) | Title page credits strip; `text.json` | Playtest 5; GUT compares the two credit lines letter for letter with REQ-CRED-02, -03 |

## 10.2 Single items that need special treatment

| REQ | Why it is special | Where handled |
|---|---|---|
| REQ-START-04, -05 | A 3D animation as a menu background, running on the web | Same dungeon scene, scripted camera; in the speed walk (section 8) |
| REQ-START-09 | Must work with 20 to 30 players | One file per child; a 30-profile test (7.3) |
| REQ-START-25 | Differs by platform | Section 6.4 |
| REQ-START-26 | Letter board for a controller; "letters" not defined | Section 4.7; small gap S4 |
| REQ-DUN-06, -08, -16, -23 | Marked "Claude's reading, not confirmed" in the build list | Built as read; listed for the owner when the build list is approved |
| REQ-DUN-15 | "The same spot" after a fade | `Router` keeps the walking scene alive under the mode scene |
| REQ-DUN-26 | Numbers come from the samples | Section 3.5; build step 4 |
| REQ-BRIDGE-10 | "First attempt" must survive closing the game | Saved after a first fall too (section 4.3) |
| REQ-QUIZ-10 | Wording approval is thin (gap G-17) | Words in `quiz.json`; nothing changed by this design |
| REQ-QUIZ-11, REQ-SND-08 | Speech; language, voice and timing open (gap G-11) | Section 5.3; question T4 |
| REQ-PUZ-15 | "Any press" from any device | `InputHub` reports any input at all |
| REQ-MOVE-08, -10, -11 | The numbers a child's whole fight rests on | Cell-by-cell tests; table checks (2.8) |
| REQ-MOVE-13, REQ-KARMA-06 | Guna look not defined (gap G-13) | Cannot be built until answered |
| REQ-FIGHT-22 | Captions each round: words missing (gap G-09) | `text.json`; asked before step 7 |
| REQ-SCORE-12 | A starting move and its points (gap G-23) | Built as the build list reads it; one data flag to turn if the owner says otherwise |
| REQ-SAVE-03, -04, REQ-END-07 | Nothing online | The game has no network code (security check 2) |
| REQ-SND-01 | Missing file must be silent | `AudioHub` rule (5.4) |
| REQ-SND-03 | Computer-made | `tools/sound_gen/` (5.2) |
| REQ-LOOK-04 | Look C in lights and materials, side by side | Section 3.3 |
| REQ-LOOK-06 | The video differs from later rules (clash C-2) | Later decisions win, as the build list reads it; not confirmed by the owner |
| REQ-PLAT-05 | Mac cannot be tested here | Section 6.3; question T2 |
| REQ-PLAT-07 | Web first | Section 9 |

## 10.3 What could not be traced

- **Nothing in the 216 items is left without a design part.**
- Items that cannot be **finished** from the documents as they stand, because a gap
  is open: REQ-MOVE-13 and REQ-KARMA-06 (G-13); REQ-SND-08, REQ-SND-09 and
  REQ-QUIZ-11 (G-11); every screen that shows words listed in G-09 (REQ-KEV-03,
  REQ-FIGHT-11, -15, -22, REQ-MOVE-05, REQ-CTRL-07, REQ-START-01 "How to play",
  REQ-START-26, REQ-QUIZ-04).
- `REQUIREMENTS.md` was being edited by another session while this file was written.
  The trace was made from the file as read on 2026-11-27 and the item count was
  checked again at the end. Groups and counts must be checked once more when the
  build list is approved.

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

**Conflicts.** No two owner decisions clash inside this design. Four places where a
rule and a fact pull apart, each turned into a question or a choice above:
"no accounts" and a warning-free Mac app (T2); "newest Godot" and "tests with GUT"
(T5); "never track build output" and publishing from a branch (T3, avoided by way
1); "as in the approved video" and the later rules (clash C-2, TR-11).

## 11.2 Questions for the owner

Only the ones that block or shape the build. Claude's suggestion is first in each.

**T1. The Paathshala PC and its browser** (REQ gap G-20; blocks D12).
The question is in section 8.1. And with it: on that PC, should the children play
- (a) **the exe** (suggested: characters are kept in a normal folder that cannot be
  wiped by clearing a browser), with the web link for home; or
- (b) the web link there too.

**T2. The Mac version** (Q38, REQ gap G-19; blocks D7).
- (a) **An unsigned Mac app with written opening steps, and the web link named as
  the easy way for Mac families** (suggested). Needs one person with a Mac to try it
  once before release. Who could that be?
- (b) Mac families use the web link only. You would need to say that this counts as
  "the Mac version runs".
- (c) A paid Apple account, so the app opens with no warning. This goes against "no
  accounts".
If nobody with a Mac can be found: drop the Mac line from the Definition of Done, or
accept it untested, in writing.

**T3. How the link is published** (shapes step 0).
- (a) **GitHub builds and publishes it after the tests pass** (suggested). You switch
  on Pages once and choose "GitHub Actions" as the source. No new account.
- (b) It is built on this PC and uploaded to a separate branch. This needs an
  exception to the rule "never track build output".

**T4. The spoken words** (REQ gap G-11; shapes step 12).
First: which language and accent should the voice have, for the karma names and for
the kid-mode quiz? Then how they are made:
- (a) **Files made ahead by an offline voice program, if a voice with a clean licence
  passes your ear** (suggested);
- (b) the computer's own voice, different on each computer;
- (c) no speech in the first release; a person records the 28 lines later.

**T5. The Godot version** (shapes step 0).
4.7.2 is the newest stable today; 4.8 is about to come out. The test add-on may not
be ready for a new Godot on its first day.
- (a) **The newest stable Godot 4 that the GUT add-on supports on the day the build
  starts** (suggested);
- (b) the very newest stable, even if tests have to wait for the add-on.

**T6. The least automated testing you accept** (D11).
Approve the five points of section 7.4, or say what to change.

**T7. The speed target** (D12). After T1: approve the numbers of section 8.2 or set
your own.

**T8. Q36, still open in `TASKS.md`.** Hall of Fame:
- (a) **each computer keeps its own** (today's rule, DEC-043; suggested, because it
  needs nothing online and no hand work);
- (b) a shared file that you update by hand.

**T9. Where Godot's licence notice goes** (needed for any release).
- (a) **A small "Licences" line on the web page under the game, and a text file with
  the exe and the Mac app; the title page stays exactly as approved** (suggested);
- (b) a line or button inside the game (changes an approved screen).

## 11.3 Small gaps found while designing

Not blocking today. Each is asked before the step that needs it. None is filled in.

- **S1.** A removed player: does their place in the Hall of Fame go too? (Needed at
  step 11. The design in 4.2 makes it go, unless told otherwise.)
- **S2.** On "Continue", where does the cube stand: where it last saved, or in the
  Central Hall? (Step 2.)
- **S3.** The game is closed in the middle of a fight. Does that fight's time count
  on the combat clock, and in standard mode is it a lost fight? As designed, an
  unfinished fight leaves no trace, which lets a child escape a loss by closing the
  game. (Step 7.)
- **S4.** Which characters a name may hold: only A to Z, or also numbers, spaces,
  other alphabets? What is on the letter board? (Step 10.)
- **S5.** Are the sound settings and full screen one for the computer, or one for
  each child? (Step 10.)
- **S6.** On the web the title page is silent until the first click or key press.
  Accept, or add a "click to start" screen? (Step 12.)
- **S7.** Where is the Windows exe fetched from: a download on the GitHub page, or
  handed over on a USB stick? (Step 14.)
- Already in the build list and still open: G-09 (missing words), G-10 (kid-mode
  wording outside the quiz), G-11 (speech and tunes; no sound for Clear Lane), G-13
  (Guna looks), G-17 (quiz wording approval), G-21 (playtest with children), G-22
  (checks), G-23 (a starting move and its points).

## 11.4 Everything in this file that is "not verified"

1. Whether GitHub Pages can send the two special headers (not needed by this design).
2. The size of the web build for Godot 4.7 or 4.8.
3. GUT running with no window (`--headless`) on Windows.
4. A GUT version for Godot 4.8.
5. GPU particles in the web way of drawing (CPU particles used instead).
6. Whether two Godot games on one web address share a save store.
7. Whether a save made just before the tab closes always lands.
8. Whether two music players stay in step on the web.
9. Which font Godot builds in, and its licence wording.
10. Whether files made by a GPL voice program are free of the GPL.
11. Any voice with a clean licence that says the karma names properly.
12. What the sound script needs on this PC to write `.ogg` files.
13. The Windows warning for an unsigned exe.
14. The price of Apple's developer membership.
15. The exact web address of the link, until Pages is switched on.
16. A tool that measures test coverage for GDScript.
17. Claude did not watch the approved video; what is "in the video" is taken from the
    documents and the sample files.

---

*End of draft. Nothing in this file is approved until the owner ticks it.*
