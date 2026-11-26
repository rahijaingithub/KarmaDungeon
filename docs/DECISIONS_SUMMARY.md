# Karma Dungeon — Decisions Summary

**Status: Updated to owner decisions up to 2026-11-26.**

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

## 2. Engine, device, controls and saving

- 2026-11-23: The game engine is Godot 4.
- 2026-11-25 (checklist): "Go with Godot 4 and use godot to create both web version and
  exe version". Godot 4 makes both a web version and a Windows program.
- 2026-11-25 (checklist): Playing from a web link with nothing to install: "Yes, it is a
  must".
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
  good".
- 2026-11-22 (checklist): The karma colours are approved: Mohaniya black, Jnanavaraniya
  dark blue, Darshanavaraniya grey, Antaraya deep violet, Vedaniya honey amber, Ayu iron
  rust, Nama bright green, Gotra clay ochre.
- 2026-11-19: Each karma has its own headgear. (The eight designs are Claude's; see
  `COMBAT_DRAFT.md` section 5.)
- 2026-11-22 (checklist): Children share cube colours; with 20 or 30 players and 6
  colours, a colour is not marked as taken.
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
  light in 4 stages and 3 moves dot room will dim the light in 3 stages." (Claude's
  reading, not confirmed: a move already held on entering counts as won for that room.)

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
- 2026-11-22 (checklist): The combat design in `COMBAT_DRAFT.md` is approved.
- 2026-11-23: The two move groups are called Shedding moves and Shielding moves.
- 2026-11-23: When a karma cube loses energy it does not wince; its karma falls away
  like dust. It keeps its size.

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
  (Room 3) gives Stomp; Quiet Pad (Room 4) gives Dash and Jelly.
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
  quiz Shape-Shift, Sticky, puzzle Dash, Jelly.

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

## 18. Final check before coding (approved 2026-11-26)

The rebuilt full gameplay video (`prototypes/karma_dungeon_full_gameplay_v2.mp4`) and
every item in the checklist section "Rebuilt full video (25 November)" were approved by
the owner on 2026-11-26, with no notes. Where an earlier section of this summary says one
of these points is open or needs changes, this section is the later word.

- **Look:** look C, brighter and more colourful (owner, 2026-11-25: "C, sky cube").
  In the sample video it is a colour grade on the dungeon and fights, with a lighter
  lift on the puzzle rooms. How the real game reaches this look is not decided.
- **Cube colours:** a child cannot pick amber. Five colours remain: coral, mint, sky,
  lilac, rose. The sample child uses sky.
- **Fights:** side view, the two cubes facing each other.
- **Quiz:** closes after every answer, showing the move gained or the move lost.
- **Puzzle:** the puzzle room closes after one solve; the cube may enter again to solve
  the same way or the other way.
- **Map:** a dot room dims one stage for each move won there (3 or 4 stages).

## Raised by the owner and not yet decided, or shown and not approved

- The "Developed by" line is "Same as Path to Moksha"; the sample uses "Developed by
  Rahi Jain and Shweta Ajmera, Digamber Paathshala, JSOT". The owner has not typed the
  line out for this game.
- Whether the starting moves screen should offer only the six basic moves (the owner
  asked on 2026-11-21; start screens v5, which work this way, were approved the next
  day).
- The full gameplay video of 2026-11-23 is not approved. The owner on the checklist,
  2026-11-25: "Video quality and graphics was dull. Fight, quiz and puzzle needs edit."
  The quiz and puzzle edits are the two rules in section 12.
- **The overall look** is being reworked: "Video quality and graphics was dull."
  (Claude's reading, not confirmed: "dull" covers both the compressed phone copies and
  the dim, low-colour look.)
- **The fight camera** is not approved and is being reworked: "Fight is fine but not the
  camera and cube position..cube should look each other. Camera should not be corner but
  proper side view. Show sample video."
- **Cube colours:** what replaces amber in the list a child can choose from, and what
  colour the sample child's cube is.
- **The web version** (Claude's note, not decided): where it is hosted; and how saving
  works in a browser, for the profiles of 20 to 30 children, a run in progress, and the
  Hall of Fame. A browser keeps saved data on the one device and browser it was played
  in, so a child's profile on the Paathshala PC would not be there at home unless
  something else is built; a Hall of Fame shared between devices would need the same.
- How the single Quiet Pad puzzle hands out its two moves, Dash and Jelly. (Claude's
  reading, not confirmed: solving it once gives both; asked on 2026-11-23, the owner
  answered "Yes".)
- When the karma tunes and spoken names play, and who records them (`SOUND_DRAFT.md`).
- The owner's question of 2026-11-23, whether the player's cube acting against karma
  will be acceptable to the community, led to the new group names and the dust
  reaction. Claude also suggested asking a teacher or community elder before the look
  is fixed; the owner has not answered that.

## Points that are unclear in `IDEATION.md`

- **Bheel se Mahavir.** The approved answer on the link to the earlier games still
  needs the owner's words on Bheel se Mahavir.
