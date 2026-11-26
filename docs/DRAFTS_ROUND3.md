# Karma Dungeon — drafts for approval, round 3

**Status added 2026-11-23 (body below is unchanged and is history).** From `IDEATION.md`:
on the Round 3 checklist of 2026-11-22 the owner chose placement A, across the top, in
part 1; approved part 2 (goals 3 and 4 follow the gameplay ending); and approved part 3
(each room gives the moves that help against its own karmas, including which move each
of the four puzzles gives). Part 4: the owner asked for more on the engine, and chose
Godot 4 on 2026-11-23. On 2026-11-25 the owner added: "Go with Godot 4 and use godot to create both web
version and exe version", and playing from a web link with nothing to install "is a
must". The current wording lives in `COMBAT_DRAFT.md`,
`PUZZLE_QUIZ_DRAFT.md`, `SOUND_DRAFT.md` and `DECISIONS_SUMMARY.md`, which say "Shedding
moves" and "Shielding moves" where this draft says attack and defend.

**Status (2026-11-22): Claude's drafts. Not approved.** Written in reply to the owner's
Round 2 answers on the approval checklist. Each part has a matching item on the
checklist page under "Round 3".

## 1. Title placement (owner: "I am not satisfied with Title Karma Dungeon Placement")

The title is now a sign: a dark plaque with a gold frame, the Siddhashila mark (crescent
and three dots) above the name, and one short line under it: "Defeat the karmas · Free
the Gunas · Attain Moksha". The old two lines under the title named only two of the four
goals. The credits now sit on a soft dark strip so they can be read over the bright hall
floor. Three placements to choose from (picture: `prototypes/start_screens/title_placement_options.jpg`):

- **A. Across the top.** "Karma Dungeon" in one line, centred at the top. The top view is
  moved down so the crescent and dots sit just under the sign. The menu is on the right.
- **B. On the left.** The sign and the menu together on the left; the dungeon on the right.
  The credits move to the bottom left, under the menu.
- **C. On the right.** The sign and the menu together on the right, the sign directly
  above the menu; the dungeon on the left. Closest to the current page.

Sample: `prototypes/dungeon_walkthrough/index.html?title=1&tpos=top` (or `left`, `right`).

## 2. Goals 3 and 4 now follow the gameplay ending (owner: "The Goal 3 and Goal 4 do not match the simulation we designed in gameplay.")

The ending designed for gameplay (owner, 2026-11-17, and the walkthrough sample): the
eight Gunas circle the cube and merge into it, the cube shines bright, its outer shell
breaks apart and the soul, a small white light, is released; the soul rises out of the
Central Hall, travels north past the three dots and comes to rest at Siddhashila in the
crescent, which glows.

The goal screen now shows exactly that:

- **3. Attain Moksha** — "The Gunas merge, the shell breaks, the soul is released." The
  eight Guna lights circle the cube and merge into it; the cube shines; the shell breaks
  into pieces; the white soul light remains.
- **4. Rise to Siddhashila** — "The soul rises and rests at Siddhashila for ever." A small
  swastika dungeon seen from above, north at the top. The soul light rises from the
  Central Hall, passes the three dots and rests in the crescent, which glows.

Before, goal 3 showed the cube with rings and goal 4 showed the whole cube rising on a
beam. Both are gone. Sample: `prototypes/start_screens/game_screens_sample_v3.mp4`.

The approved karma colours are now used in this sample (section 2 of
`DRAFTS_ROUND2.md`). The dark karmas (Mohaniya black, Jnanavaraniya dark blue,
Darshanavaraniya grey, Antaraya deep violet) have a light outline and a light face so
they stay visible. The 3D walkthrough still has the old colours until it is re-recorded.

## 3. Each room gives the moves that help against its own karmas (owner: "Each puzzle and quiz rooms give those moves which are relevant to defeat the karma rooms connected to it.")

Worked out from the damage table in `COMBAT_DRAFT.md` section 4 (as the owner reviewed it
on 2026-11-18). Each karma always brings its signature move, so the useful moves are the
ones that stop that signature (for an attacking karma) or get through it (for a defending
karma). All 14 moves are still handed out once each.

| Arm | Karmas (signature move) | Quiz gives | Puzzle gives |
|---|---|---|---|
| 1 | Jnanavaraniya (Cover), Darshanavaraniya (Fog) | Anchor, Big Press | Push |
| 2 | Mohaniya (Sticky), Vedaniya (Hot and Cold) | Fog, Rock | Hop Away, Heal |
| 3 | Antaraya (Rock), Ayu (Anchor) | Hot and Cold, Cover | Stomp |
| 4 | Nama (Shape-Shift), Gotra (Big Press) | Shape-Shift, Sticky | Dash, Jelly |

Why each move helps there (numbers are energy lost, from the damage table):

- **Arm 1.** Anchor stops Cover completely (0). Big Press is the hardest hit through Fog
  (3). Push is the only basic attack that gets through Fog at all (1).
- **Arm 2.** Hop Away stops both Sticky and Hot and Cold completely (0). Fog stops Sticky
  completely (0). Rock lets Sticky through for only 1. Heal wins back energy against two
  karmas that both attack.
- **Arm 3.** Hot and Cold is the best attack against Rock (3) and also hurts Anchor (2).
  Cover gets through Rock (2). Stomp gets through Anchor (2) and Rock (1).
- **Arm 4.** Shape-Shift and Jelly both stop Big Press completely (0). Dash gets through
  Shape-Shift (2), and Sticky gets through it (1).

Weak spot, said openly: when a karma uses its own signature it is boosted, and a boosted
Anchor or Shape-Shift stops every attack. Against Ayu and Nama the help is in timing
(defend or Heal when they defend), not a move that breaks through. That is how the table
already works; this proposal does not change it.

What changes from the earlier table: before, each quiz gave the two karmas' own moves
(Room 1 gave Cover and Fog). Now a quiz gives the moves that beat its karmas. The quiz
questions themselves do not change: the two right choices each give one of the two moves.
The four approved puzzles stay as they are; only the move each one gives changes:

- Covered Lamps (arm 1): gives Push by either way (Jelly moves to arm 4).
- Rolling Sweets (arm 2): the lanes way gives Hop Away; the buttons way gives Heal (was
  Stomp).
- Closing Gates (arm 3): gives Stomp (was Dash).
- Quiet Pad (arm 4): gives Dash and Jelly (was Heal).

## 4. Game engine, in plain words (owner: "How easy or tough it is. I am not clear. What better copability it possess compared to python?")

**How easy or tough.**

- Godot is one free program to download, under 100 MB. No account, no licence fee,
  nothing to install: unzip it and run it.
- Its language (GDScript) is written like Python: the same indenting, `if`, `for`, and
  `func` in place of `def`. Someone who wrote Path to Moksha can read it within a day or
  two.
- The new thing to learn is the editor: the dungeon is built from pieces you can see and
  move in a 3D view, and you press one key to play it. That takes a week or two to feel
  at home.
- Claude would write most of the code. The team mainly runs the game, tests it and asks
  for changes, as now.
- The hard part of this game is the 3D dungeon itself. That is hard in any tool; Godot
  gives most of it ready-made.

**What Godot can do that Python with Pygame cannot, or only with a lot of extra work:**

| Need in Karma Dungeon | Python with Pygame | Godot 4 |
|---|---|---|
| 3D dungeon with roofs, walls and a camera that walks through it | Not built in. Pygame draws flat 2D pictures; 3D would have to be written from scratch | Built in |
| Lights, shadows, glow (lamps, Kevalgyan glow, the soul light) | Not built in | Built in |
| Smooth on school PCs | Draws with the main processor; heavy scenes slow down | Uses the graphics card |
| Animating the cube's moves and the camera | Every frame written by hand in code | Built-in animation tool, plus code |
| Game controllers | Basic support; buttons can differ between controllers | Built in, with a standard button layout |
| Music and sound sliders, fading music | Basic | Built in (separate Music and Sounds channels) |
| Saving each child's profile | Yes | Yes (equal) |
| Making the Windows program | Needs an extra packing tool; packed Python programs are sometimes flagged by antivirus | One menu step makes the .exe |

**Where Python is as good or better:** the team already knows it, and for a flat 2D game
like Path to Moksha it is simpler. Karma Dungeon is a 3D game, which is why Godot is
recommended.
