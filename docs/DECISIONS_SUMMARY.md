# Karma Dungeon — Decisions Summary

**Status: Updated to owner decisions up to 2026-12-05 (DEC-030 to DEC-115).**

The decisions of 2026-11-27 carry their number from `CANONICAL_JOURNAL.md` and
`DECISION_LOG.md` (DEC-030 to DEC-071). Where one of them replaced an older line, the
older line is kept and marked "Replaced". The numbered build list made from this
summary is `REQUIREMENTS.md`, approved by the owner on 2026-11-28 (DEC-081:
"Approved"), with its open gaps still open. The decisions of 2026-11-28 are DEC-072
to DEC-092. The eleven build-list points added that day: "Approved" (DEC-092). How
each point is checked: "Write checks step by step" (DEC-091): the check for each
point is written in the build step that makes it, before that step is called done.

A plain list of every decision the owner has made, grouped by topic, with the date of
the `IDEATION.md` entry it comes from. `IDEATION.md` stays the source of truth and holds
the owner's exact words; if this list and `IDEATION.md` ever differ, `IDEATION.md` is
right. Where a later decision replaced an earlier one, only the later one is listed.

Each line is a decision unless it is marked otherwise. Lines marked "Claude's reading,
not confirmed" or "Claude's proposal, not approved" are **not** decisions. "Checklist"
means the owner's answer on the approval checklist (`approval_checklist.html`).

Detail for three topics is in its own document: fights in `COMBAT_DRAFT.md`, quiz and
puzzle rooms in `PUZZLE_QUIZ_DRAFT.md`, sound in `SOUND_DRAFT.md`.

## 1. The project, the players and the process

- 2026-11-15: The game is called "Karma Dungeon". It is a 3D, dungeon-themed game that
  teaches children about the 8 karmas.
- 2026-11-15: The owner is the only developer. The finished game is handed to the
  volunteer who manages the stall, who lets the children play.
- 2026-11-23: The players are 5 to 10 years old ("Age of players is 5-10 years"). This
  replaces the first note of 5–6 to 14–15 years.
- 2026-11-15: About 20 to 30 children play.
- 2026-11-25 (checklist): Where the game is played: "Both", a Paathshala PC, and at home
  or in class.
- 2026-11-22 (checklist): The answers to the six basic questions in `DRAFTS_ROUND2.md`
  part 6 are approved as drafted.
- 2026-11-16: All the children can read.
- 2026-11-16: A sitting is expected to last 3 to 5 minutes.
- 2026-11-17: Longer runs are allowed.
- 2026-11-15: The objective is to win over all the karmas and achieve Moksha.
- 2026-11-15: The project documents follow the Path to Moksha layout; `IDEATION.md` is
  the raw ideas space.
- 2026-11-22: Approvals are given on a tick-box checklist, not by typing.
- 2026-11-22: A sample is built for every accepted screen that has none.
- 2026-11-22 (checklist): Re-record the full walkthrough: "Later". Formal project
  setup: "After all approvals". Save in git: "Not yet".
- 2026-11-26: Formal setup starts, in the Path to Moksha style, including GitHub and
  version control ("Yes. start setup. We will proceed in same style in terms of
  documentation etc, the way we did for path to moksha of creating GitHub etc";
  "Including version control"). This replaces the two answers above.
- 2026-11-23: "Update everything. This is a final decision making video before we code
  the game. Don't cut corners. Show me the full gameplay. Start to end."
- 2026-11-26 (checklist): Who gets the web link: "Any child who has the link"
  (DEC-021).
- 2026-11-27 (DEC-032): The playtest with children has no number, place or date yet:
  "None. Will happen after I test it myself successfully".
- 2026-11-27 (DEC-033): "Stall volunteer will get teh game link."
- 2026-11-27 (DEC-041, checklist): The approved reference video: "Leave it only on
  this PC".
- 2026-11-27 (DEC-054, checklist): Bheel se Mahavir: "No mention needed".

## 2. Engine, device, controls and saving

- 2026-11-23: The game engine is Godot 4.
- 2026-11-25 (checklist): "Go with Godot 4 and use godot to create both web version and
  exe version". Godot 4 makes both a web version and a Windows program.
- 2026-11-25 (checklist): Playing from a web link with nothing to install: "Yes, it is a
  must".
- 2026-11-27 (DEC-031): Besides the web version there is a Windows exe and a Mac
  version: "Both version". How the Mac version is made and tested from a Windows PC
  is not decided. (How it is made: settled by DEC-073 below. Who tests it: open.)
- 2026-11-28 (DEC-073, checklist "See note"): the Mac version, note: "Both options
  should work. Paathshala has digital board with websiye access and permission to
  connect to laptop". (Claude's reading, not confirmed: a Mac download that shows
  Apple's warning, with written steps, is made, and Mac families can also use the
  web link. The second sentence describes the Paathshala; it does not say which
  laptop, its Windows version or its browser.) Nobody is named to try the
  download on a Mac.
- 2026-11-28 (DEC-085, checklist): who tries the Mac download: "Ship it untested,
  as a written risk". (Claude's reading, not confirmed: the Mac download is made
  and given out without anyone opening it on a Mac first. The owner has not said
  how this sits with "the Mac version runs" in the Definition of Done, DEC-069.)
- 2026-11-28 (DEC-072, checklist): how the game runs at the Paathshala: "The web
  link on that PC too". (Claude's reading, not confirmed: the web version is the
  main one everywhere; the exe is still made.)
- 2026-11-27 (DEC-069): "The Mac version runs" is added to the release Definition of
  Done: 'Yes, add "the Mac version runs".'
- 2026-11-27 (DEC-030): The web version is hosted on GitHub Pages: "I accept."
- 2026-11-27 (DEC-044): The owner holds the GitHub account and keeps the web link
  running ("I have the github account."; "Yes." to Claude's reading).
- 2026-11-28 (DEC-074, checklist "Use your suggestion"): GitHub builds, tests and
  publishes the game by itself every time Claude pushes (GitHub Actions); the
  owner switches GitHub Pages on once in the repository settings.
- 2026-11-28 (DEC-079, checklist "Use your suggestion"): Godot's licence notice is
  a small "Licences" line on the web page under the game and a text file beside
  the exe; the title page is not touched.
- 2026-11-27 (DEC-036, checklist): Godot set-up, "Use your suggestion": the newest
  stable Godot 4 on the day the build starts, a folder named "game" inside this
  project, GDScript, tests with the GUT add-on.
- 2026-11-28 (DEC-082, checklist "Use your suggestion"): the newest stable Godot 4
  that the test add-on supports on the day the build starts.
- 2026-11-28 (DEC-076, checklist "Use your suggestion"): the test minimum: every
  game rule has an automatic test; the energy and boost tables are checked cell by
  cell; damaged and old saved games are tested; nothing is published while a test
  fails; everything else has an item on the playtest checklist.
- 2026-11-28 (DEC-077, checklist "See note"): speed: "Check and read Path to
  Moksha notes to make sure we do not have fps issue. It seems different pcs may
  show fps issue and I do not want game to look slow or lagging. You define fps
  accordingly". (Claude's reading, not confirmed: the owner leaves the frame-rate
  target to Claude, on condition that the game does not look slow or lagging on
  different PCs.) Claude's definition under that delegation, numbers Claude's and
  tuned by measurement: aim 60 pictures a second, never under 30 on a fixed test
  walk; movement and timers by time, not pictures; costly effects step down under
  45 for 3 seconds, with a setting Auto, Low, High; the Low look is shown to the
  owner for approval before it ships; measured on this PC and at least one other
  (`REQUIREMENTS.md` REQ-PERF-01 to -05; `TECHNICAL_DESIGN.md` section 8). The
  Path to Moksha notes record no frame-rate fault across PCs.
- 2026-11-28 (DEC-083, checklist): the laptop that connects to the Paathshala
  board: "You can not test on it". Whose laptop, its Windows version and its
  browser are still not known. No second PC is named for the speed measure.
- 2026-11-28 (DEC-088, checklist "Use your suggestion"): the game first loads
  within 20 seconds on the web link, and within 5 seconds after that.
- 2026-11-28 (DEC-089, checklist): a picture-quality setting: "No line; the game
  decides by itself". The Auto, Low, High setting in DEC-077's definition is
  dropped; the automatic step-down stays, and so does the Low picture for
  approval.
- 2026-11-19: The device is a PC.
- 2026-11-19: Controls are keyboard, mouse and game controller, as in Path to Moksha.
- 2026-11-19: The cube walks by default and runs while a button is held.
- 2026-11-22 (checklist): Controls approved: arrows or WASD and left stick to move;
  Shift or right trigger to run; Enter, Space, A button or click to choose; Esc or B
  button to go back.
- 2026-11-22 (checklist): A button (M on the keyboard, Back on a controller) opens a
  full-size map with the legend.
- 2026-11-16: Progress is saved per child.
- 2026-11-17: The player creates a profile; its progress and performance are saved.
- 2026-11-19: The game keeps everything the cube has completed so far in the run
  (karmas defeated, moves held, bridges crossed, score, Kevalgyan), so the child can
  stop and carry on later.
- 2026-11-27 (DEC-043): "No online account." Characters, progress and the Hall of
  Fame are kept on each computer. Nothing is kept online. There is no login and no
  code: "Game has no login or any such concept. When they start game, they will
  select their existing character." A child's character on the Paathshala PC is not
  there at home.
  - Replaced the same day by DEC-043: DEC-034 (one list of characters kept online,
    "Yes, one shared list") and DEC-035 (one shared online Hall of Fame, "I prefer 1
    shared online").
- 2026-11-27 (DEC-065, checklist "Use your suggestion"): The game saves by itself
  after every room, fight and bridge. Esc, or the controller's menu button, opens a
  small "Stop for now?" box; the run is kept and the child continues next time.
- 2026-11-28 (DEC-078, checklist): Hall of Fame: "Each computer keeps its own".
  There is no shared list updated by hand. (This answers the owner's question of
  2026-11-27, "Since game is hosted on github, can't github save the hall of
  fame?")
- 2026-11-28 (DEC-084, checklist): saved characters at the Paathshala live inside
  one browser on one machine; clearing the browser data loses all: "I accept this
  risk".

## 3. Tone, characters and look

- 2026-11-15: Fights are cute and soft, not aggressive or violent.
- 2026-11-15: The characters are cute cubes (player, karmas and Gunas), not humans.
- 2026-11-15: Although it is a dungeon, it is not gloomy, scary or dark; it is soft,
  cute and adventurous.
- 2026-11-15: The freed companions are called Gunas.
- 2026-11-17: All artwork and images are made from code, not supplied by the owner.
- 2026-11-23: A defeated karma cube becomes dust (replaces "pops into sparkles").
- 2026-11-23: The richer look (stone and wood surfaces, light beams, soft sparkles) is
  the direction, with more softness and cuteness.
- 2026-11-23: The richer look is made less bright. The owner then said "It looks all
  good". **Replaced** for brightness by look C, brighter and more colourful
  (2026-11-25, approved 2026-11-26; section 18). The richer surfaces stay.
- 2026-11-22 (checklist): The karma colours are approved: Mohaniya black, Jnanavaraniya
  dark blue, Darshanavaraniya grey, Antaraya deep violet, Vedaniya honey amber, Ayu iron
  rust, Nama bright green, Gotra clay ochre.
- 2026-11-27 (DEC-038, checklist): Teacher check of the karma colours: "No check
  needed".
- 2026-11-19: Each karma has its own headgear. (The eight designs are Claude's; see
  `COMBAT_DRAFT.md` section 5.)
- 2026-11-22 (checklist): Children share cube colours; with 20 or 30 players and 6
  colours, a colour is not marked as taken. ("6 colours" is **replaced**: five
  remain since amber left the list, approved 2026-11-26; section 18. Sharing
  stands.)
- 2026-11-25 (checklist): "Child cannot pick amber", because Vedaniya's cube is amber.
  Amber leaves the list of cube colours a child can choose.

## 4. The dungeon

- 2026-11-15: 12 rooms: 8 combat rooms and 4 quiz and puzzle rooms.
- 2026-11-17: The dungeon has the shape of a swastika.
- 2026-11-17: The four arms are named for karma pairs only, not for the gatis.
- 2026-11-18: The rooms sit inside the shape, not outside it. (Claude's reading, not
  confirmed: inside the bend of each arm.)
- 2026-11-18: The four arms are equal and the shape is symmetrical, as in the owner's
  reference picture. (Claude's reading, not confirmed: the bent end of each arm runs as
  far out as the next arm, so the shape fills a square.)
- 2026-11-18: The Siddhashila crescent faces away from the swastika.
- 2026-11-19: Siddhashila is to the north.
- 2026-11-19: The four quiz and puzzle rooms stand at the four dots of the swastika.
- 2026-11-19: Names approved: North, East, South and West Arm; quiz rooms named by
  corner (North-East Quiz Room and so on); combat rooms named after their karma.
- 2026-11-19: A combat room can be entered both from the arm's bent end and across a
  bridge.
- 2026-11-19: The arms and the rooms have roofs.
- 2026-11-18: When a karma is defeated, the lamp on that karma's arm lights, so the
  child can see which arms and rooms are cleared.
- 2026-11-19: Each lamp has its karma's colour, and its top has that karma's headgear.
- 2026-11-19: The dungeon is made larger so that every bridge is as long as the one in
  the bridge sample. (The sizes, arms of about 33 units, are Claude's.)

## 5. Rope bridges

- 2026-11-19: Rope bridges join each quiz and puzzle room to the rest of the dungeon.
  There are 12 bridges: each of the four rooms has three.
- 2026-11-19: The three bridges of a room go to the two combat rooms of its own arm and
  to the other arm that borders the same corner (for example the Nama and Gotra room
  bridges to arm 1).
- 2026-11-19: A bridge swings and can flip, making the cube fall. A fall puts the cube
  back at the end of the bridge it started from.
- 2026-11-19: The swing follows the stop-and-go rule of the bridge sample: the lean
  grows with speed and settles when the cube stands still. The exact numbers are
  Claude's and can change.
- 2026-11-27 (DEC-068, checklist "Use your suggestion"): Speeds and sizes (walk
  speed, bridge swing, room sizes, sweets rhythm, sand timer, pad fill time) start
  from the numbers in the approved video and are tuned after the owner's own test.
- 2026-11-19: Kid mode: the swing is easy and very rarely makes the cube fall. Standard
  mode: it is tough, with gusts of wind. "It is okay, for standard model to be hard."
- 2026-11-19: Each bridge is short, about three to four seconds to cross carefully; a
  full flip is quick and soft, with the cube dropping out of sight and popping back.
  (The owner repeated Claude's suggestions back; Claude reads this as agreement.)
- 2026-11-19: Bonus points for crossing a bridge, once per bridge, and only if the
  child's first attempt at that bridge succeeds. In standard mode the bridge bonus is 2
  times.
- 2026-11-19: On a bridge the view changes by itself when the cube steps on. The camera
  angle and distance, the bridge length and the lean bar match the original bridge
  sample.
- 2026-11-25 (checklist): Rope bridges switching to the side view: approved.

## 6. Camera, hand-off and map

- 2026-11-19: In the walking view the camera is close behind the cube.
- 2026-11-19: A fight, a puzzle, a quiz and a bridge crossing each switch to their own
  view.
- 2026-11-19: A puzzle and a fight each move to their own world (the original puzzle
  and combat scenes), not a view inside the dungeon room.
- 2026-11-20: The hand-off is approved: a bridge switches by itself; a puzzle and a
  fight fade from the dungeon into their own world and fade back with the cube on the
  same spot. The quiz hand-off is approved. (Claude's reading, not confirmed: the quiz
  is a panel over the room, and a quiz, a puzzle and a fight each start when the child
  presses Enter at a marked spot.)
- 2026-11-18: During a move in a fight the camera is not fixed; it can move around the
  room.
- 2026-11-19: A dungeon map is shown at the side with the cube's position. Combat rooms
  have a bright red dot while the karma is active and a faded red dot once it is
  defeated. Quiz and puzzle rooms are green. Rooms and doors have names. The map shows
  which way is north.
- 2026-11-22 (checklist): The smaller in-game map is approved: about 16% of the screen
  width and 31% of its height, with no legend on the small map.
- 2026-11-25 (checklist): On the map a dot room's light dims in stages, one for each
  move won there, like a cleared karma room dims: "4 moves in a dot room should dim
  light in 4 stages and 3 moves dot room will dim the light in 3 stages."
- 2026-11-27 (DEC-052, checklist): A move already held on entering: "Counts as won"
  for that room. (This confirms what was marked here as Claude's reading.)
- 2026-11-27 (DEC-060, checklist): If a move won in a room is later lost: "Light
  stays dimmed". Chosen against Claude's suggestion.

## 7. Title page

- 2026-11-21: The title page has a "Settings" option; music and the other sound choices
  sit inside Settings. The other options (Play, How to play, Quit) stay.
- 2026-11-21: The background is an animation of the swastika dungeon, not the cube:
  first the full view with Siddhashila, then a walk through the whole swastika, looping.
- 2026-11-21: The full view at the start is seen straight from above, not tilted, and
  has no roofs.
- 2026-11-21: Inside the dungeon the animation shows the proper roofs and everything, so
  the child gets the feel of the real game.
- 2026-11-22: The roofs appear naturally while the camera tilts down; there is no pause.
  (The checklist note on v6 said a small pause was still visible; v7 uses one continuous
  camera glide.)
- 2026-11-22: Full screen is a check box on the title page itself, not in Settings.
- 2026-11-22: The bottom of the title page shows "Developed by" and "Ideation by", as
  Path to Moksha does.
- 2026-11-22 (checklist): "Developed by" is the same as Path to Moksha. "Ideation by":
  Melody Zhong, Anthony Zhong and Rahi Jain.
- 2026-11-27 (DEC-042, checklist): The line is exactly "Developed by Rahi Jain and
  Shweta Ajmera, Digamber Paathshala, JSOT": "Yes, exactly this".
- 2026-11-27 (DEC-066, checklist "Use your suggestion"): Quit goes back to the title
  page in the web version, and closes the game in the exe.
- 2026-11-22 (checklist): The title "Karma Dungeon" sits across the top (choice A).
- 2026-11-23: The name "Karma Dungeon" and the line under it must not overlap; the space
  between the Siddhashila mark and the name is used (title page sample v10).
- 2026-11-25 (checklist): Title page v10 is approved.

## 8. Start and profile screens

- 2026-11-22 (checklist): Start and profile screens v5 are approved: search bar,
  scrolling cards, 20-second hold to remove, cube, name, mode, starting moves with a
  countdown ring, Ready, Continue.
- 2026-11-21: The profile screen is a scrolling row of cards with a search bar at the
  top to find a player by name, so that it works with 20 or 30 players.
- 2026-11-22: Removing a player needs the button held for 20 seconds.
- 2026-11-21: The mode selection screen does not say what differs between kid mode and
  standard mode.
- 2026-11-21: The time to choose the starting moves is 20 seconds in both modes. The
  screen shows a countdown timer at the side, not the words "You have 20 seconds to
  choose".
- 2026-11-15: The player selects the two starting moves; Push and Jelly are the default
  if nothing is selected or time runs out.
- 2026-11-27 (DEC-053, checklist): The starting moves screen offers "Yes, only the
  six basic moves" (Push, Dash, Stomp; Jelly, Hop Away, Heal).
- 2026-11-27 (DEC-059, checklist "Use your suggestion"): If time runs out with one
  move picked, the picked move is kept and the missing one gets its default (Push
  for Shedding, Jelly for Shielding).
- 2026-11-27 (DEC-064, checklist "Use your suggestion"): A name has up to 12
  letters; two children may not have the same name on one computer; with a
  controller the name is picked from a letter board on screen.
- 2026-11-21: The start screens set inside the 3D Central Hall are not wanted; the flat
  screens are preferred.
- 2026-11-17: A child may restart before finishing a run.

## 9. Goal screen

- 2026-11-22: The game objective is shown before the game starts.
- 2026-11-22 (checklist): Goal wording approved: "Defeat the eight karmas that hold your
  soul. Each one you defeat frees a Guna. Free all eight to attain Moksha, then rise to
  Siddhashila."
- 2026-11-22 (checklist): The goal screen has four goals: defeat the 8 karmas, free the
  8 Gunas, attain Moksha, rise to Siddhashila.
- 2026-11-22 (checklist): Goals 3 and 4 follow the gameplay ending, as in
  `game_screens_sample_v3.mp4`: for Moksha the Gunas merge, the shell breaks and the
  soul is released; for Siddhashila the soul rises and rests in the crescent.

## 10. Fights (detail in `COMBAT_DRAFT.md`)

- 2026-11-15: Fights are turn based. Each karma has one signature move and other moves.
  Healing is a Shielding move.
- 2026-11-15: A fight is 4 moves long; both sides choose 4 moves before the fight; a
  move is used once; at least 1 Shedding move on each side; up to 3 Shielding moves.
- 2026-11-15: The karma always takes its signature move and picks the other three at
  random.
- 2026-11-15: 6 energy each.
- 2026-11-15: Moves are chosen blind; both sides see all moves remaining on both sides.
- 2026-11-15: When moves run out, more energy wins. On a tie: restart the match or exit
  the room.
- 2026-11-15: Karmas do not get stronger as Gunas are collected.
- 2026-11-15: The player starts with one basic Shedding move and one basic Shielding
  move, is weak at first and is expected to lose.
- 2026-11-15: A Guna boosts the player's copy of its karma's signature move. Gunas do
  not fight.
- 2026-11-16: A player with no Shedding move cannot enter a combat room; the game says
  why.
- 2026-11-18: The cap of 8 moves held is removed for good; a player can hold all 14.
- 2026-11-18: Standard mode only: a lost fight costs one random move, never the last
  Shedding move, and only if 4 moves are still held afterwards. A tie costs nothing.
- 2026-11-18: Cover against Anchor sheds 0; Hot and Cold against Hop Away sheds 0; the
  rest of the table is fine.
- 2026-11-18: Only the eight special moves can be boosted; Heal and the other basic
  moves never are.
- 2026-11-18: A karma's own signature move is boosted too.
- 2026-11-18: Boosted Shedding move against boosted Shielding move: block first.
- 2026-11-18: A win chance of almost 0% with the two starting moves is accepted.
- 2026-11-19: A boosted move takes the Guna's glow.
- 2026-11-22 (checklist): A boosted move takes the Guna's name (boosted Cover is "Anant
  Gyan", with "Cover" small underneath).
- 2026-11-21: Before a fight, if more than 4 moves are held, a pop-up lets the child
  choose 4. No pop-up with 4 or fewer; at least 1 Shedding move; a time limit; when time
  runs out the last fight's 4 moves are used; the last fight's moves are shown already
  chosen at the bottom.
- 2026-11-22 (checklist): The pre-fight pop-up sample is approved, with a 20-second
  ring.
- 2026-11-27 (DEC-045, checklist "Use your suggestion"): If time runs out in the
  pop-up and there is no full last line-up, the empty places are filled with the
  first moves the child holds, keeping at least one Shedding move.
- 2026-11-27 (DEC-046, checklist): "Pop-up time counts" on the combat clock. Chosen
  against Claude's suggestion.
- 2026-11-22 (checklist): The combat design in `COMBAT_DRAFT.md` is approved.
- 2026-11-23: The two move groups are called Shedding moves and Shielding moves.
- 2026-11-23: When a karma cube loses energy it does not wince; its karma falls away
  like dust. It keeps its size.
- 2026-11-27 (DEC-047, checklist): A defeated karma cannot be fought again in the
  same run: "No, it stays defeated".
- 2026-11-27 (DEC-048, checklist): Standard mode, a lost move can be won back: "Yes,
  in its room".
- 2026-11-27 (DEC-057, checklist "Use your suggestion"): In a round after the
  child's moves have run out, the child's cube does nothing and the karma still
  plays its move.
- 2026-11-27 (DEC-061, checklist): After a lost or tied fight the karma takes "New
  random moves each try".
- 2026-11-28 (DEC-080, checklist "Use your suggestion"): Closing the game in the
  middle of a fight: in standard mode a fight left in the middle counts as lost;
  in kid mode it costs nothing. Not decided: what the child sees on coming back,
  and whether "Stop for now?" inside a fight counts as leaving it
  (`REQUIREMENTS.md` gap G-24).
- 2026-11-28 (DEC-086, checklist "Use your suggestion"): Esc inside a fight: in
  standard mode the box warns "This fight will count as lost." before the child
  confirms. Kid mode: no warning, nothing is lost.
- 2026-11-28 (DEC-087, checklist): a power cut or browser crash in a fight counts
  as a lost fight in standard mode: "Accepted".
- 2026-11-27 (DEC-067, checklist "Use your suggestion"): The side view is where the
  fight camera rests; it may move a little during a move. (This settles "the camera
  is not fixed", 2026-11-18, against "proper side view", 2026-11-25.)
- 2026-11-27 (DEC-039, checklist): A teacher or elder seeing the fights first: "No
  need".

## 11. How the moves look

- 2026-11-18: Cover: a cloth is thrown, the covered cube moves about haphazardly and
  bumps into a nearby wall. Accepted ("Cover looks fine").
- 2026-11-18: Anchor does not show a physical anchor.
- 2026-11-18: Hot and Cold works by touch: flames rise, then the cube freezes and the
  ice cracks. No ball is thrown.
- 2026-11-22 (checklist): The four reworked looks (Cover, Anchor, Jelly, Hot and Cold)
  are approved.
- 2026-11-22: The Jelly preview is redrawn because it did not feel like jelly. The owner
  then said "It's better". (Claude's reading, not confirmed: accepted.)
- 2026-11-23: Anchor turns the cube a rusty iron colour, with rust spots and patches, in
  the colour and patch style of the owner's two photos
  (`reference_screenshots/owner_rusty_iron_chain.jpg`, `owner_rusty_iron_chain_2.jpg`).
  The Rock colour stays. The owner then said "Alright all good now". (Claude's reading,
  not confirmed: the Anchor look is approved.)

## 12. Quiz and puzzle rooms (detail in `PUZZLE_QUIZ_DRAFT.md`)

- 2026-11-15: Each room is a mix of one quiz and one puzzle and teaches about 2 karmas.
  The outcome depends on the child's choices.
- 2026-11-15: A quiz has 4 choices: two right (each gives a move), one with no effect,
  one wrong (strips a random move).
- 2026-11-16: One question per quiz.
- 2026-11-16: All 14 moves are in the four rooms; a move already held gives nothing
  more. A player can return to a quiz or puzzle as many times as they want.
- 2026-12-22 (owner, chat, "words OK"): the room shows how many ways to win a move are
  left: "Answers left: 2" on the quiz board and the quiz card, "Ways left: 1 of 2" in
  the puzzle room, and in How to play: "Each quiz room has 2 answers and 1 or 2 puzzle
  ways that win moves. The room shows how many are left." Counted from the moves
  held now, so a lost move counts as left again.
- 2026-11-16: Learning the answers by trial is fine. A wrong choice can strip any move.
  Failing a puzzle has no penalty. The second move of a two-move puzzle is earned by
  replaying the other way through. Kid mode: hints for puzzles and easier quiz language.
- 2026-11-18: Either all four quiz choices name a karma or none do. Kid mode: none, and
  the name is shown after a right choice. Standard mode: all four, and the wrong choice
  uses a fourth karma's name.
- 2026-11-18: A question must be something kids can connect with.
- 2026-11-18: Room 3 question: "A cube is on a train ride. It wants to run and play, but
  it has to stay in its seat."
- 2026-11-18: The Room 4 classroom story is liked.
- 2026-11-18: Moves do nothing inside a puzzle room.
- 2026-11-18: Puzzle 2 has one room design, with the buttons, the sign and the far door
  always present.
- 2026-11-19: "Teacher check passed."
- 2026-11-21: A newly unlocked move is shown by the cube doing the move once, with its
  name and a one-line description, then a button to carry on. A move already owned
  shows no sample.
- 2026-11-22 (checklist): The four puzzle samples are approved (Covered Lamps, Rolling
  Sweets, Closing Gates, Quiet Pad).
- 2026-11-22 (checklist, Round 3): The four puzzles stay as they are; only the move each
  one gives changes. Covered Lamps (Room 1) gives Push by either way; Rolling Sweets
  (Room 2) gives Hop Away by the lanes way and Heal by the buttons way; Closing Gates
  (Room 3) gives Stomp; Quiet Pad (Room 4) gives Dash and Jelly. (The Room 4 part
  is **replaced** by DEC-055 below. The other rewards stand.)
- 2026-11-27 (DEC-049, checklist): "No single solve can give two moves." Then:
  "Quiet Pad should only give 1 move or add one more puzzle to Quiet pad".
- 2026-11-27 (DEC-055): Room 4 has two ways, one move each: "I accept your
  suggestion and create sample video for approval". Way 1, Quiet Pad, gives Jelly.
  Way 2, Clear Lane, gives Dash.
- 2026-11-27 (DEC-056, checklist): The Room 4 sample
  (`prototypes/room4_two_ways_sample.mp4`) is approved. Clear Lane: a second pad on
  the far wall; the shapes go round in a pack; when they are away the child walks
  straight across to the far pad; a bump from a shape sends the cube back to the
  door and nothing is lost. Quiet Pad gives Jelly only; the shapes go round in a
  pack until the cube stands on the pad, and the far pad and lane are visible in
  the room. The lane turns green when safe: "Green lane in both modes". How long
  the lane stays open: "Same in both modes" (against Claude's suggestion). Kid-mode
  hint: "Try going when the lane turns green." (Claude's reading, not confirmed:
  the hint words were approved with the green lane, since no change was asked.)
- 2026-11-27 (DEC-063, checklist "Use your suggestion"): On the Quiet Pad any key,
  button, stick move or mouse click counts as a press.
- 2026-11-27 (DEC-050, checklist): The kid-mode quiz gets "No extra hint".
- 2026-11-22 (checklist): The kid-mode hint wording is approved.
- 2026-11-25 (checklist): The "New move" card is approved.
- 2026-11-25 (checklist): Which right quiz answer gives which move is approved: Room 1
  Jnanavaraniya Anchor, Darshanavaraniya Big Press; Room 2 Mohaniya Fog, Vedaniya Rock;
  Room 3 Antaraya Hot and Cold, Ayu Cover; Room 4 Nama Shape-Shift, Gotra Sticky.
- 2026-11-25 (checklist): The quiz closes after every response. "If it wrong it shows
  wrong and close with effects it has. If correct, it close and shows the effect it has.
  That is move gained or lost." To answer again the child opens the quiz again.
- 2026-11-25 (checklist): One visit solves a puzzle one way. "After solving one puzzle,
  close puzzle room and come back to dot room. If cube to wants, it should again enter
  puzzle room to solve the puzzle in same way or the other way."
- 2026-11-25 (checklist): The puzzle floor may be bigger than the dot room: "I am fine
  with it."
- 2026-11-22: A room's quiz and puzzle give the moves that help defeat that arm's two
  karmas. Table approved: Room 1 quiz Anchor, Big Press, puzzle Push; Room 2 quiz Fog,
  Rock, puzzle Hop Away, Heal; Room 3 quiz Hot and Cold, Cover, puzzle Stomp; Room 4
  quiz Shape-Shift, Sticky, puzzle Dash, Jelly. (Since DEC-055 the Room 4 puzzle
  gives Jelly by the Quiet Pad way and Dash by the Clear Lane way.)
- 2026-11-27 (DEC-071, typed in chat): "Move back to old table. I am fine with skewed
  winning chances". The table above, of 2026-11-22, is the current table, and the
  quiz answer pairing approved on 2026-11-25 stands. The uneven win chances found by
  the fight simulation are accepted by the owner (`DECISION_LOG.md`, risk R-11;
  `tools/fight_sim/`; a model, not a playtest).
  - History: earlier the same day the owner approved a different table (DEC-070,
    "Approve new table"). DEC-071 replaced it. It was in force for part of one day
    and nothing was built on it; the table is in `DECISION_LOG.md`.

## 13. Kevalgyan

- 2026-11-17: The teacher approved the Kevalgyan midpoint; at that point the cube glows.
- 2026-11-19: Kevalgyan (message and bonus) happens only if the first four karmas
  defeated in a run are Jnanavaraniya, Darshanavaraniya, Mohaniya and Antaraya, in any
  order. Otherwise there is no message, no bonus and no glow in that run.
- 2026-11-19: Kid mode shows a hint for which four to defeat first; standard mode shows
  none.
- 2026-11-22 (checklist): The kid-mode hint is a gold star on those four lamps.
- 2026-11-19: After Kevalgyan the cube moves 20 percent faster everywhere, rope bridges
  included.
- 2026-11-19: After Kevalgyan only the bridge bonus is 50 percent larger.

## 14. The ending, the end page and the Hall of Fame

- 2026-11-17: There is no final boss.
- 2026-11-17: At the end all eight Gunas merge into the player cube; it shines bright,
  its outer shell breaks apart and the soul is released.
- 2026-11-22 (checklist, Round 3): The soul then rises and rests at Siddhashila in the
  crescent, as in the goal screen that follows the gameplay ending.
- 2026-11-22: There is an end-of-game page and a Hall of Fame page at the end.
- 2026-11-22 (checklist): End of game page approved: Moksha, all eight lamps lit, the
  score counted up line by line, the combat time, "New best score!".
- 2026-11-22 (checklist): Hall of Fame approved: top ten for kid mode and for standard
  mode; the new score is marked; each child appears once, with their best run.
- 2026-11-27 (DEC-043): The Hall of Fame is kept on each computer; nothing is
  online. (DEC-035, one shared online Hall of Fame, was replaced the same day.)
- 2026-11-27 (DEC-062, checklist "Use your suggestion"): The Hall of Fame is ranked
  by score, highest first; on equal scores the earlier one stays higher; each row
  shows the place, the child's cube, the name and the score; a child appears once
  in the kid-mode list and once in the standard-mode list.
- 2026-11-28 (DEC-078, checklist): "Each computer keeps its own". No shared Hall of
  Fame file updated by hand.

## 15. Score and clock

- 2026-11-17: Performance is the time the player takes to complete the game. The latest
  and the best are stored.
- 2026-11-17: The clock counts combat time: the time taken to defeat all 8 karmas. Time
  in lost and tied fights counts.
- 2026-11-17: A restart begins from zero, with no moves and no Gunas; the profile keeps
  its times. An unfinished run that is restarted is dropped; the best stays; "latest"
  updates only when a run is completed.
- 2026-11-19: Score accepted: karma defeated 100; quiz answer 25; puzzle 50; bridge 10,
  or 20 in standard mode; Kevalgyan 200; Moksha 300; time bonus 600 minus combat
  seconds, never below 0. Points are never taken away; each item scores once per run.
- 2026-11-19: Best score and best time are kept separately for kid mode and standard
  mode.
- 2026-11-27 (DEC-046, checklist): Time in the pre-fight pop-up counts on the
  combat clock: "Pop-up time counts".
- 2026-11-27 (DEC-051, checklist): A puzzle that gives two moves scores "50 for each
  move". ("puzzle 50" above now reads: 50 for each move a puzzle gives.)
- 2026-11-27 (DEC-058, checklist): "Each move scores once" in a run: a puzzle way or
  right quiz answer whose move is already held gives no points again.
- 2026-12-22 (owner, chat): a fight bonus on top of the 100 for a karma: "draining its
  complete energy (50 points extra)" and "knockout, i.e., player has full energy (100
  points extra)"; a knockout gives "100 in all", not 50 + 100. A win on more energy
  after the last round gives no bonus (Claude's reading, not confirmed). Once per
  karma, like its 100. The end page has a "Fight bonuses" line.

## 16. Kid mode and standard mode

- 2026-11-15: There is a kid mode and a standard mode. They differ in the language
  used.
- Every other difference is listed with its date in `COMBAT_DRAFT.md` section 10.

## 17. Sound (detail in `SOUND_DRAFT.md`)

- 2026-11-19: A sound and music design is written now; the audio files are added later.
- 2026-11-22 (checklist): The sound and music list is approved.
- 2026-11-22 (checklist): Spoken words: "Both" (karma names spoken, and the quiz read
  aloud in kid mode). Music: "Real instruments". Each karma has its own short tune:
  "Yes".
- 2026-11-27 (DEC-037, checklist): "Computer-made sound for now". This sets "Real
  instruments" aside for now. (Claude's reading, not confirmed: not for good, and it
  covers the voices too, since the question was who makes the music and voices.)
- 2026-11-28 (DEC-075, checklist): Spoken karma names and the kid-mode quiz read
  aloud: "No speech in the first version". No language was given. This replaces
  "Both" (2026-11-22) for the first version; the spoken lines can be added later
  as recorded files. (Claude's reading, not confirmed: "Both" still stands for a
  later version.) Also on record: 2026-11-16, "All kids can read."

## 18. Final check before coding (approved 2026-11-26)

The rebuilt full gameplay video (`prototypes/karma_dungeon_full_gameplay_v2.mp4`) and
every item in the checklist section "Rebuilt full video (25 November)" were approved by
the owner on 2026-11-26, with no notes. Where an earlier section of this summary says one
of these points is open or needs changes, this section is the later word.

- **Look:** look C, brighter and more colourful (owner, 2026-11-25: "C, sky cube").
  In the sample video it is a colour grade on the dungeon and fights, with a lighter
  lift on the puzzle rooms. 2026-11-27 (DEC-040, checklist "Use your suggestion"):
  in the real game look C is built into the lights and materials and checked side
  by side with the approved video.
- **Cube colours:** a child cannot pick amber. Five colours remain: coral, mint, sky,
  lilac, rose. The sample child uses sky.
- **Fights:** side view, the two cubes facing each other. (DEC-067, 2026-11-27: the
  camera rests there and may move a little during a move.)
- **Quiz:** closes after every answer, showing the move gained or the move lost.
- **Puzzle:** the puzzle room closes after one solve; the cube may enter again to solve
  the same way or the other way.
- **Later than the video (2026-11-27):** the approved video shows one Quiet Pad
  solve giving both Dash and Jelly; that no longer holds (DEC-049, DEC-055,
  DEC-056; section 12). The video was also made before the other rules of
  2026-11-27 (DEC-045 to DEC-068); where it differs from them, they are the later
  word. (Claude's reading, not confirmed; the owner has not said this in their own
  words.)
  2026-11-28 (DEC-090, checklist): "Newer rules win". Where the video and the
  newer rules differ, the newer rules win; the video stays the reference for the
  look and feel only.
- **Map:** a dot room dims one stage for each move won there (3 or 4 stages).

## 19. Round 5 (2026-11-28, DEC-093 to DEC-104)

Checklist round 5; the drafts are in `DRAFTS_ROUND5.md`. Where a line here differs
from an earlier section, this section is the later word.

- DEC-093: what "the Mac version runs" means: "Use your suggestion": done when the
  Mac download builds without errors and the web link works as the fallback, with
  the risk written down.
- DEC-094: a second PC for the speed test: "This PC only, risk accepted". This
  replaces "at least one other PC" in the speed definition (section 2).
- DEC-095: the clock while "Stop for now?" is open in a fight: "Clock stops while
  the box is open". (Claude had suggested that it keeps running.)
- DEC-096: the two build-list points REQ-FIGHT-29 and REQ-PERF-06: "Approved".
- DEC-097: the technical design `TECHNICAL_DESIGN.md`: "Approved". Its 23 "not
  verified" points are tried at the build steps; lines in it marked as Claude's
  proposals stay proposals (its section 12).
- DEC-098, words on screen: the seven groups "Approved" (Kevalgyan message; no
  Shedding move; How to play; one line for each of the 14 moves; fight captions
  and the tie; quiz results; "Stop for now?", names and small messages).
  - Under the word Kevalgyan: "Absolute Knowledge " (owner's note; in place of
    "Perfect knowledge". Claude's reading, not confirmed: the rest stays).
  - 'Write "Sheds up to 2 energy"'. (Claude's reading, not confirmed: every
    Shedding move's line gets "up to", so the 3-energy moves read "Sheds up to 3
    energy".)
  - Teaching line after a wrong answer: "Yes, show it".
  - Kid-mode wording outside the quiz: "No, one wording for both".
- DEC-099, the look of each Guna: "Approved"; "A small light"; "Its karma's
  colour"; a pale halo for the four dark ones. (This replaces "cubes" for the
  Gunas, 2026-11-15, section 3.)
- DEC-100, playtest with children: the five pass and fail lines "Approved"; pass
  mark "No number, I judge by watching"; the teaching is judged by "The owner";
  after a fail "I decide on the day".
- DEC-101, small rules:
  - A lost starting move, won back in its room, scores 50: "Yes, once".
  - The clock of a fight that was left: "Yes, up to the last finished round".
  - Closing the game during the choose-4 pop-up: "No, nothing is lost".
  - A removed player's place in the Hall of Fame: "No, it stays". (Claude had
    suggested that it goes.)
  - "Continue" puts the cube: "Where it last saved".
  - Letters in a name: "A to Z, 0 to 9 and space".
  - Sound and full screen settings: "For the computer".
- DEC-102, sound: a karma tune plays when the cube enters that karma's combat
  room, and once more, slower and brighter, when its lamp lights ("Use your
  suggestion"); six extra sounds: "Approve all six"; Clear Lane: one new soft
  chime when the lane turns green, the far pad uses the "puzzle solved" sound, a
  bump uses the "room resets" sound ("Use your suggestion"); speech details:
  "Leave until speech is added".
- DEC-103, quiz wording (Room 1 and Room 2 questions and all answer choices in
  both modes): "Approve as written".
- DEC-104, versions: web link and exe on one computer: "Accept, show nothing";
  silent title page in a browser: "Accept the silence"; the Windows exe comes
  from "Both" (a download on the GitHub page, and a USB stick).
- Not answered in round 5: "Coming back after leaving a fight" (r5_q_comeback).
  Answered the same day, below.

## 20. Last points before building (2026-11-28, DEC-105 to DEC-112)

- DEC-105: coming back after leaving a fight: "Nothing in either mode". (Claude had
  suggested a line and the "Move lost" card in standard mode.) The fight still
  counts as lost in standard mode (DEC-080).
- DEC-106: a removed child's name: "No, it stays taken". (Claude had suggested that
  the name is free again. Claude's reading, not confirmed: this is about a removed
  player whose Hall of Fame place stays; a removed child with no place was not
  asked.)
- DEC-107: taking a kept place off the Hall of Fame: "No way in the first version".
- DEC-108: "Sheds up to 2 energy" on a boosted move: "Line stays the same"; the
  fight caption shows the real number lost.
- DEC-109: teaching lines after a wrong answer: "Capital and full stop", words
  unchanged.
- DEC-110: five small choices: "Approved". "Small letters are allowed in a name and
  shown as typed. Two names count as the same if they differ only in capitals. A
  karma tune plays every time the cube enters its room. The Mac download page says
  it has not been tried on a Mac. If the game is closed during the choose-4 pop-up,
  that pop-up time is not counted."
- DEC-111: bring the project rules file `CLAUDE.md` up to date: "Yes, update these
  lines".
- DEC-112: final approval: "Approved, start building". The build list (242 items)
  and the technical design are approved as they stood at GitHub version af3980a,
  with these answers written in. Phase 2 closes; building starts with step 0.

## 21. After build step 0 (2026-12-05, DEC-113 to DEC-115)

Typed in chat, answering the checklist section "Still open after build step 0 (5
December)".

- DEC-113: the tool that checks the code is tidy: "You decide the tool to use. No
  need for my approval." (Claude chose Godot's own check; `TECHNICAL_DESIGN.md`
  section 7.2.)
- DEC-114: a removed child's name, when that child has no Hall of Fame place: "yes,
  the name is free again".
- DEC-115: where the "Licences" link sits: "It can stay there". (Claude's reading,
  not confirmed: small, in the bottom-right corner of the web page, over the game
  picture, in place of "under the game", DEC-079.)
- "I accept rest of your suggestions and comment". (Claude's reading, not
  confirmed: this is op_board, "I will do it at the Paathshala": the board check
  and photo stay part of build step 0, done when the owner is next there.)

## Raised by the owner and not yet decided, or shown and not approved

Still open on 2026-12-05:

- The Low look, to be shown as a picture during the build (DEC-077).
- The playtest with children: number, place and date (DEC-032).
- Speech, when it is added: language, accent and who records (DEC-102).
- The board check and photo at the Paathshala, for build step 0 (the owner will
  do it there).

Settled since this list was first written (kept so nothing is lost silently):

- The "Developed by" line: settled by DEC-042, 2026-11-27 (section 7).
- Whether the starting moves screen offers only the six basic moves: settled by
  DEC-053, 2026-11-27 (section 8).
- The full gameplay video of 2026-11-23 was not approved ("Video quality and graphics
  was dull. Fight, quiz and puzzle needs edit."). The rebuilt video was approved on
  2026-11-26 (section 18).
- The overall look: settled as look C, 2026-11-26 (section 18), and DEC-040.
- The fight camera: side view approved 2026-11-26 (section 18); DEC-067.
- Cube colours: amber is out and five remain; the sample child uses sky; approved
  2026-11-26 (section 18).
- The web version, hosting and saving: settled by DEC-030, DEC-043 and DEC-044,
  2026-11-27 (section 2).
- How Quiet Pad hands out Dash and Jelly: Claude's reading "solving it once gives
  both" was wrong. Settled by DEC-049, DEC-055 and DEC-056, 2026-11-27 (section 12).
- Whether a teacher or community elder should see the fights before the look is
  fixed: "No need" (DEC-039, 2026-11-27).
- How the Mac version is made: settled by DEC-073, 2026-11-28 (section 2).
- A Hall of Fame file updated by hand: not built, DEC-078, 2026-11-28.
- Closing the game in the middle of a fight: DEC-080, 2026-11-28 (section 10).

## Points that are unclear in `IDEATION.md`

- **Bheel se Mahavir.** Settled by DEC-054, 2026-11-27: "No mention needed".
