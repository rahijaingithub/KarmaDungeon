# Playtest Checklist — manual test before any release

**Status (2026-11-26, updated 2026-11-27 and 2026-11-28): Proposal, not approved, except the section
"With children: pass and fail", approved by the owner on 2026-11-28 (DEC-100).**
**Status (2026-12-22): all build steps are built, so items can now be ticked. Items 1 to 252. Ticked:
55 to 61 (the owner, 2026-12-05, step 0). Nothing else is ticked. Items 234 to 252 cover the fixes of
2026-12-18 to 2026-12-22.** Every item comes from a decision the owner has made; the date in brackets
points to `DECISIONS_SUMMARY.md` and `IDEATION.md`. Items are added as the build list
is written in Phase 2.

Run before any release, on the web version, the Windows exe (DEC-006) and the Mac
version (DEC-031, 2026-11-27), and at least once on a PC that is not the
development PC: the Paathshala's digital board, or the laptop that connects to it,
by the web link (DEC-004; DEC-072 and the owner's note, 2026-11-28). The owner tests first; the playtest with children comes after
the owner's own successful test (DEC-032). Tick, date, and write who tested.

## Start and first run

1. [ ] Web version: opens from the link, nothing to install, plays (2026-11-25).
1b. [ ] Paathshala: the link opens and plays on the digital board, or on the laptop
        that connects to it (DEC-072, 2026-11-28: "The web link on that PC too").
        Which laptop and browser: not known.
2. [ ] Windows exe: starts on a PC that has never run it, no error (2026-11-25).
2b. [ ] Mac download: it builds without errors (DEC-093, 2026-11-28: "the Mac
        version runs" counts as done when the Mac download builds without errors
        and the web link works as the fallback, with the risk written down). It
        ships without anyone opening it on a Mac (DEC-085).
2c. [ ] The web link works as the fallback for Mac families (DEC-093). It can be
        opened here on this PC only; no Mac is at hand.
3. [ ] Title page: animation of the swastika dungeon, seen straight from above with no
       roofs, then the walk through with roofs, looping, no pause as the roofs appear
       (2026-11-21, 2026-11-22).
4. [ ] Title page: "Karma Dungeon" across the top, not overlapping the line under it
       (2026-11-22, 2026-11-23); options Play, How to play, Settings, Quit; full screen
       check box on the title page itself (2026-11-21, 2026-11-22).
5. [ ] Credits read exactly: "Developed by Rahi Jain and Shweta Ajmera, Digamber
       Paathshala, JSOT" (DEC-042) and "Ideation by Melody Zhong, Anthony Zhong and Rahi
       Jain" (DEC-010).
6. [ ] Settings holds music and the other sound choices (2026-11-21).

## Controls (approved 2026-11-22)

7. [ ] Keyboard only: arrows and WASD move; Shift runs; Enter or Space chooses; Esc goes
       back. Every screen can be reached.
8. [ ] Controller only: left stick moves, and the D-pad moves too (2026-12-06);
       right trigger runs; A chooses; B goes back; Back opens the full map. Try a
       controller with no sticks (like Path to Moksha's Retro-bit) if one is at hand.
9. [ ] Mouse: click chooses on every menu.
10. [ ] M opens the full-size map with the legend.

## Profiles and saving (2026-11-16, 2026-11-17, 2026-11-19, 2026-11-22)

11. [ ] With 20 to 30 profiles: the scrolling row and the name search both work.
12. [ ] Removing a player needs the button held for 20 seconds.
13. [ ] Amber cannot be picked as a cube colour; coral, mint, sky, lilac and rose can,
        and a colour used by another child is not marked as taken (2026-11-22,
        2026-11-25).
14. [ ] Stop mid-run, close the game, open it again: Continue brings back karmas
        defeated, moves held, bridges crossed, score and Kevalgyan.
15. [ ] Restart: begins from zero, no moves, no Gunas; best result kept.

## Starting moves and fights

16. [ ] Starting moves: 20 second countdown ring at the side; if nothing is chosen,
        Push and Jelly (2026-11-15, 2026-11-21).
17. [ ] No Shedding move held: the combat room does not open and the game says why
        (2026-11-16).
18. [ ] More than 4 moves held: the choose-4 pop-up appears, 20 second ring, last
        fight's moves already chosen (2026-11-21, 2026-11-22).
19. [ ] Fight in side view, the two cubes facing each other (2026-11-26).
20. [ ] A karma losing energy does not wince or shrink; it falls away like dust; a
        defeated karma becomes dust (2026-11-23).
21. [ ] Standard mode, lost fight: one random move lost only if 4 remain afterwards,
        never the last Shedding move; tie costs nothing; kid mode loses nothing
        (2026-11-18).

## Quiz and puzzle rooms

22. [ ] Quiz closes after every answer and shows the move gained or lost (2026-11-25).
23. [ ] Puzzle room closes after one solve; the cube can enter again to solve the same
        way or the other way (2026-11-25).
24. [ ] A new move shows its card with the cube doing it once; a move already held shows
        no card (2026-11-21, 2026-11-25).
25. [ ] Kid mode: puzzle hints show; quiz choices have no karma names. Standard mode: no
        hints; all four choices name a karma (2026-11-16, 2026-11-18).

## Dungeon, bridges and map

26. [ ] Rope bridge: switches to the side view by itself; a fall puts the cube back at
        the end it started from; kid mode very rarely falls (2026-11-19, 2026-11-25).
27. [ ] Map: combat rooms bright red while the karma is active, faded red after; dot
        rooms dim one stage per move won there (2026-11-19, 2026-11-25).
28. [ ] Lamp of a defeated karma lights on that karma's arm, in its colour (2026-11-18,
        2026-11-19).

## Kevalgyan, ending and score

29. [ ] Kevalgyan only if the first four karmas defeated are Jnanavaraniya,
        Darshanavaraniya, Mohaniya and Antaraya; otherwise no message, no bonus, no
        glow; kid mode shows the gold star on those four lamps (2026-11-19,
        2026-11-22).
30. [ ] Ending: Gunas merge, the shell breaks, the soul is released and rests at
        Siddhashila; no final boss (2026-11-17, 2026-11-22).
31. [ ] End page and Hall of Fame: score counted up line by line, combat time; top ten
        for each mode; each child once, best run (2026-11-22).

## Sound

32. [ ] Remove any sound file: the game still works, that sound is silent
        (`SOUND_DRAFT.md` §1, approved 2026-11-22).
33. [ ] With the sound off, nothing the child needs is lost; every spoken word is also
        on screen (`SOUND_DRAFT.md` §1, approved 2026-11-22). The first version has
        no spoken words (DEC-075).

## With children (DEC-003)

34. [ ] Children aged 5 to 10 play: write down what they could and could not do.
        Owner, 2026-11-27: *"None. Will happen after I test it myself successfully"*
        (DEC-032): no number of children, place or date is set.

## Speed (DEC-077, 2026-11-28)

Owner: "I do not want game to look slow or lagging". The numbers are Claude's, set
under the owner's delegation, and tuned by measurement (`TECHNICAL_DESIGN.md` §8).

35. [ ] The fixed test walk on the development PC, web version: aims for 60 pictures
        a second and is never under 30. Write down the lowest and the average.
36. [ ] (Dropped.) A second PC is not needed: owner, 2026-11-28 (DEC-094): "This PC
        only, risk accepted".
37. [ ] On a slow or slowed-down PC the game steps its effects down by itself;
        there is no line for it in Settings (DEC-089, 2026-11-28: "No line; the
        game decides by itself"); the game plays the same at every level and
        nothing the child needs to see is missing at the lowest.
38. [ ] The picture of the Low look was approved by the owner before release.
        (Look C is approved only at full quality.)

## Decisions of 2026-11-28

39. [ ] Standard mode: close the game in the middle of a fight and open it again:
        the fight counts as lost. Kid mode: the same costs nothing (DEC-080). What
        the child sees on coming back is not decided.
40. [ ] Web version: make a character, close the browser, open the link again (not
        in a private window): the character and its run are still there.
41. [ ] The Hall of Fame shows only children on this computer (DEC-078: "Each
        computer keeps its own").
42. [ ] A small "Licences" line is on the web page under the game; a text file is
        beside the exe; the title page is unchanged (DEC-079).
43. [ ] No speech in the first version (DEC-075): a kid-mode quiz and every fight
        can be played with all words on screen and nothing waiting for a voice.
44. [ ] Standard mode: press Esc inside a fight: the box warns "This fight will
        count as lost." before the child confirms. Kid mode: no warning, nothing
        lost (DEC-086).
45. [ ] Web link: the game first loads within 20 seconds, and within 5 seconds
        after that (DEC-088). Write down the two times and the PC.

## Round 5 decisions (2026-11-28)

46. [ ] In a fight the combat clock stops while the "Stop for now?" box is open
        (DEC-095).
47. [ ] Remove a player who is in the Hall of Fame: their place stays (DEC-101).
48. [ ] "Continue" puts the cube where it last saved (DEC-101).
49. [ ] Change the sound sliders as one child, pick another child: the settings are
        the same, kept for the computer (DEC-101). A name takes A to Z, 0 to 9 and
        space, on the keyboard and on the letter board.
50. [ ] Kevalgyan message: under the word Kevalgyan it reads "Absolute Knowledge"
        (DEC-098).
51. [ ] Each Shedding move's line reads "Sheds up to 2 energy" or "Sheds up to 3
        energy"; after a wrong quiz answer the room's teaching line is shown
        (DEC-098).
52. [ ] A freed Guna is a small light in its karma's colour; the four dark ones have
        a pale halo and can be seen (DEC-099).
53. [ ] Standard mode: lose a starting move, win it back in its room: 50 points,
        once (DEC-101).
54. [ ] Close the game during the choose-4 pop-up: nothing is lost. Close it in
        round 3 of a fight: the clock has the time up to the end of round 2
        (DEC-101).

## Build step 0: the set-up check page (written 2026-11-28, DEC-091)

The page is not part of the game. It is replaced at build step 2. Open the web
link `https://rahijaingithub.github.io/KarmaDungeon/`.

Results, 2026-12-05: items 55 to 60 were tried by the owner on the link. Owner, in
chat: "All worked". The computer and the browser were not stated. Item 61 was
checked by Claude on GitHub.

55. [x] The link opens the set-up check page with nothing to install: a blue cube
        turns on a floor, and the heading reads "Karma Dungeon: set-up check (build
        step 0)".
        Result: passed, owner, 2026-12-05, on the link ("All worked";
        computer and browser not stated).
56. [x] The page shows the facts: Browser, Graphics, Screen and Game area, Pictures
        a second, Load time, Godot version. Photograph them, on this PC and, if it
        is allowed, on the Paathshala board.
        Result: the facts show: passed, owner, 2026-12-05, on the link
        ("All worked"; computer and browser not stated).
        **Not given yet:** a photo of the facts, and the check on the Paathshala
        board.
57. [x] Type a name, press Save ("Saved: ..."). Close the browser fully, open the
        link again (not a private window): "Found from last time: ..." shows the
        name.
        Result: passed, owner, 2026-12-05, on the link ("All worked";
        computer and browser not stated).
58. [x] Press "Make a sound": a short soft tone is heard.
        Result: passed, owner, 2026-12-05, on the link ("All worked";
        computer and browser not stated).
59. [x] Press any button on a game controller: the page names the controller and
        the button.
        Result: passed, owner, 2026-12-05, on the link ("All worked";
        computer and browser not stated).
        Claude's reading, not confirmed: a controller was tried, since "All
        worked" covers this item (Claude had written "If you have a game
        controller").
60. [x] The small "Licences" line on the page opens the licence text
        (`licences.txt`), and the text starts "Karma Dungeon is made with Godot
        Engine."
        Result: passed, owner, 2026-12-05, on the link ("All worked";
        computer and browser not stated).
61. [x] GitHub: after a push, the "Actions" tab shows "Run every test" passing,
        then the build, then the publish. With a test made to fail on purpose,
        the run stops at "Run every test" and the link does not change.
        Result: passed, checked by Claude, 2026-12-05. A passing run: GitHub run
        46206253334 (2026-11-28). A failing run: on a check-only branch with a
        test made to fail, GitHub run 47482777006 stopped at "Run every test";
        the web build, upload and publish were skipped; the link kept the old
        page. The branch was deleted and never merged.

Seen so far, 2026-11-28, by Claude on the development PC, with the web build opened
at 127.0.0.1 (not the link): the page draws; the facts show; there are no errors
in the browser's console; a saved name was still there after the page was loaded
again. **Not seen:** a full close of the browser (57); the sound heard (58); a real
controller (59); anything on GitHub or on the link (55, 60 on the link, 61); the
Paathshala board (56). Automated, passing on this PC: the six tests of
`game/tests/test_safe_file.gd` (`bash tools/run_tests.sh`).

Later, 2026-11-28, checked by Claude, not by a person at the link: the owner
switched GitHub Pages on; GitHub run 46206253334 succeeded (tests, build,
publish); the link `https://rahijaingithub.github.io/KarmaDungeon/` works and its
files answer 200; GitHub sends the engine file squeezed to 10.2 MB. In Claude's
built-in browser on the link the page draws, shows the facts, and has no console
errors; it showed a first load of 11.0 seconds and a second of 8.7 seconds, but
the pane was hidden, so those times and the pictures a second are not fair.
(Both paragraphs above were written before 2026-12-05. The results are at each
item.)

**Still not given, 2026-12-05:** the second-load time against DEC-088 ("within 5
seconds after that"); the check on the Paathshala board, with a photo of the
facts.

## Build step 1: rules and data (written 2026-12-05, DEC-091)

The rules are checked by 101 automated tests. These items are for the two pages
on the link. Open the build-step pages with "?dev" at the end of the link
(`https://rahijaingithub.github.io/KarmaDungeon/?dev`; changed at build step 14).

62. [ ] Fight tester: pick a karma, the child's four moves, freed Gunas and the
        mode. Each round shows both moves only after both are picked (blind
        pick), and a caption in the approved words. The fight ends in a win, a
        loss or a tie as the rules say.
63. [ ] Fight tester: a boosted move shows the Guna's name; "Sheds up to N
        energy" stays the same, and the caption shows the real number lost
        (DEC-108).
64. [ ] The page "Every test and its result" opens from the front page and lists
        every test, each with its result. All pass.
65. [ ] GitHub: the run for step 1 passes "Check the game's tables against the
        documents", the tidy check and the tests before it publishes.

## Build step 2: the thin slice (written 2026-12-05, DEC-091)

Open the link: since build step 14 it opens the game itself, at the title page, as
a child will. Items marked "Claude's choice" are under DEC-116 and are for the owner to review.

66. [ ] Title page: the dungeon backdrop (top view, then the tilt with roofs
        appearing, then the fly-over, looping); "Karma Dungeon" under the
        Siddhashila mark; the line under it; Play, How to play, Settings, Quit;
        the full-screen box; the credits strip. How to play and Settings open.
67. [ ] New player: five colours (no amber), a name typed or picked on the letter
        board. The profile cards scroll, the search finds a name, and removing a
        player needs the button held for 20 seconds.
68. [ ] Mode, then the starting moves (six basic moves, 20-second ring, Push and
        Jelly if nothing is picked), then the goal screen, then Ready. A child
        with a saved run gets Continue, and can start again.
69. [ ] The Central Hall: the camera is close behind the cube; the small map shows
        the cube, north and room names; the lamps stand with their headgear (kid
        mode: stars on four, and the hint on first entry). Claude's choice: the
        two lamps of an arm stand on that arm, just inside its door.
70. [ ] Walk to a quiz room and press Enter at the board. Answer each kind once:
        a right answer (+25, the "New move!" card), the no-effect choice, the
        wrong choice (the "Move lost" card), and a right answer whose move is
        held (no card). The quiz closes after every answer. Claude's choice:
        where the board and the puzzle arch stand in the round room.
71. [ ] Step onto a bridge: the view turns to the side by itself; cross it; first
        try gives 10 (kid) or 20 (standard). Claude's choice: walking back off
        the start of a bridge is not a try.
72. [ ] With no Shedding move, a combat room does not open and the game says why.
73. [ ] Play from the title page to a fight and back: the fight fades in, side view,
        cubes facing; move buttons red and green, round, clock, energy dots,
        caption each round; at the end it fades back with the cube on the same
        spot. A lost fight shows only its caption.
74. [ ] Esc (or the controller's menu button) in the middle of a run opens "Stop
        for now?". Stop, close the browser, open the link again: Continue puts
        the cube where it last saved, with the score kept.
75. [ ] M (or Back on a controller) opens the big map with its legend; the map is
        hidden during a fight and a quiz.
76. [ ] Controls: arrows or WASD or the left stick move; Shift or the right
        trigger run; Enter, Space, A or a click choose; Esc or B go back. Claude's
        choice: up means the way the camera looks. Claude's number: running is
        1.5 times walking (no run speed in the sample).
77. [ ] Quit on the title page, in the web version, goes back to the title page.

Seen 2026-12-05 by Claude on this PC (Windows, Godot 4.7.2), with a builder's tool
that drives the game, not on the link and not by a person: a new player, mode,
starting moves, goal, the hall, the small map, the counts panel, the kid hall hint,
a combat room prompt, a fight round with the right numbers (Push against boosted
Cover: child loses 4, karma loses 2), a quiz answer (+25 and "New move!"), a
bridge (+10), "Stop for now?", and Continue keeping the score (35). **Not seen:** the
link, a person playing, a full run to Moksha, a controller. Nothing above is
ticked.

## Build steps 3 and 4: look C sample and numbers (written 2026-12-05, DEC-091)

Open `https://rahijaingithub.github.io/KarmaDungeon/?dev`; it lists "Build step 3: look check and speed walk" and
"Build step 4: numbers from the samples".

78. [ ] Look check: at each of the five fixed spots (the hall looking north; the
        North Arm; the Jnanavaraniya Room; the North-East Quiz Room; the Kevalgyan
        glow) put the picture beside the matching still of the approved video.
        The owner ticks each pair: look C, soft and bright, never gloomy.
79. [ ] Speed walk, on the link with the page in front: the 24-second walk prints
        the lowest and the average pictures a second. Aim 60; never under 30.
        Write down both numbers and the PC.
80. [ ] Step-down: on the look check page, force High, Middle and Low and look at
        each; nothing a child needs to see is missing at Low. (On a slow PC the
        game steps down by itself under 45 for 3 seconds; it never steps back up
        in the same sitting; there is no setting for it, DEC-089.)
81. [ ] The picture of High beside Low (the hall) is approved by the owner. Until
        then Low is made but not approved. Put to the owner at the end of the
        build (REQ-PERF-04).
82. [ ] Numbers page: every number shows the sample file and line it came from;
        the numbers that are Claude's say so (running speed 10.5). The numbers
        not found in any sample (sweets rhythm, sand timer, pad fill time) are
        listed for the owner, not guessed.

Seen 2026-12-05 by Claude on this PC, in the Windows exe, not in a browser: the
speed walk gave lowest 60, average 60, at High and at Low, after repeated pieces
were drawn in batches (before that the round quiz room fell to about 26 to 39).
**Not measured in a browser yet.** Nothing above is ticked.

## Build step 9: the puzzles (written 2026-12-05, DEC-091)

Enter each puzzle from its quiz room (the arch). Claude's choices are under
DEC-116, for the owner to review.

83. [ ] Covered Lamps, crates way: the room is dim; walking into a crate slides it
        one square; it cannot go into a wall or another crate; with all three
        lamps uncovered the puzzle is solved: Push.
84. [ ] Covered Lamps, lever way: the path to the lever at the back lifts every
        crate: Push (or "You already have this move." if Push is held).
85. [ ] Rolling Sweets, lanes way: sweets roll in a steady rhythm; touching one
        sends the cube back to the door, nothing lost; reaching the far door gives
        Hop Away.
86. [ ] Rolling Sweets, buttons way: the three buttons in the order the wall sign
        shows close the chute: Heal. Claude's choice: a wrong button pops back up
        and the order pressed so far is kept.
87. [ ] Closing Gates: soft sand is slow, firm squares are fast; a gate shuts when
        its share of sand is gone; on a miss the timer turns over and the cube
        goes back to the door; through all three gates: Stomp.
88. [ ] Quiet Pad: standing on the pad and pressing nothing fills it with light;
        any key, button, stick move or click drains it; full gives Jelly.
89. [ ] Clear Lane: the lane turns green when it is safe, in both modes; walking
        across to the far pad gives Dash; a bump sends the cube back to the door
        and nothing is lost.
90. [ ] After one solve the puzzle closes and the cube is back in the quiz room;
        it can enter again to solve the same way or the other way. A move already
        held gives nothing more. Esc leaves with nothing lost; entering again
        starts the room fresh. The puzzle floor (a round island) may be bigger
        than its room.
91. [ ] Kid mode: a hint panel shows after 30 seconds without solving, and again
        after each failed try, with the approved words and picture hints (the
        wobbling crate and glowing lever path; the blinking next button and slower
        sweets; brighter firm squares and slower sand; the green lane). Standard
        mode: no hints. Claude's choice: the panel shows the hint words of both
        ways of the room.

Seen 2026-12-05 by Claude on this PC with the builder's tool, not on the link and
not by a person: all four puzzle rooms draw; the lever way solved Covered Lamps
("You already have this move.", Push was held); the Room 4 pad filled. Automated:
13 puzzle tests and 7 bridge tests pass (122 tests in all). Nothing above is
ticked.

## Build step 12: sound (written 2026-12-05, DEC-091)

All sound is made by our own script (DEC-037). No speech in the first version
(DEC-075). Nobody has heard the sounds yet.

92. [ ] The owner listens to the music, the sounds and the eight karma tunes and
        ticks them: gentle, never scary or harsh; karma cubes cheeky, not
        frightening; a fall, a lost fight and a wrong answer soft and a little
        funny. (Design 5.2 meant samples to be ticked before the full set was
        made; under DEC-116 the full set was made first, so it is put to the
        owner here.)
93. [ ] Play with the sound muted: nothing the child needs is lost.
94. [ ] Take one sound file out of the build: the game still works and that
        sound is simply silent.
95. [ ] Web link: the title page is silent until the first key press or click,
        then the title music starts (DEC-104).
96. [ ] Settings: the music slider, the sounds slider and mute each work, and are
        kept for the computer.
97. [ ] On a rope bridge the music drops low. After Kevalgyan a bright layer plays
        on top. A karma's tune plays every time the cube enters its room, and once
        more, slower and brighter (an octave up, on bells), when its lamp lights.
        The eight lit-lamp tune files and their names are Claude's, owner to review.

Automated, passing on this PC: the five tests of `game/tests/test_sounds.gd` (127
tests in all). Nothing above is ticked.

## Build step 14: the exe and the Mac version (written 2026-12-05, DEC-091)

98. [ ] Windows exe on a PC that has never run it: unzip
        `KarmaDungeon-Windows.zip` (from the GitHub run's Artifacts or a
        release) and start `KarmaDungeon.exe`. If Windows warns, "More info",
        then "Run anyway" (the release text says so). It starts with no error.
        (The same as item 2, with this step's file.)
99. [ ] Quit on the title page closes the exe (DEC-066).
100. [ ] GitHub: the "desktop" run is green: both builds, the tests, and the
         GitHub Mac machine unzips the Mac app and starts it with no script error.
         (This shows it starts there only. Nobody has opened it on a real Mac,
         DEC-085.)
101. [ ] A tag "v..." makes a draft release with `KarmaDungeon-Windows.zip` (the
         exe and `licences.txt`), `KarmaDungeon-Mac.zip` and
         `MAC_OPENING_STEPS.md`; the release text (`tools/release_notes.md`)
         reads right. The draft is not public until the owner presses Publish.
102. [ ] USB stick: copy `KarmaDungeon-Windows.zip` to a stick, unzip it on
         another PC and start the game (DEC-104, "Both").

Seen 2026-12-05 by Claude on this PC: `build/windows/KarmaDungeon.exe` (112 MB)
and `build/mac/KarmaDungeon.zip` (62 MB) were made; the exe started with no
errors (a run with no window, exit 0). **Not done:** a person running the exe on
a fresh PC; the USB stick; publishing a release; anyone opening the Mac app on a
real Mac. Nothing above is ticked.

## Build steps 5 to 8, 10, 11, 13 and 15 (written 2026-12-05, DEC-091)

Most of these were built in early form at step 2 (TECHNICAL_DESIGN.md 9.9).

103. [ ] Whole dungeon: walk all four arms and the twelve rooms; roofs; room and arm
         names as signs; each lamp on its arm, in its karma's colour, with its
         headgear; Siddhashila to the north, the crescent facing away; the small map
         (about 16% by 31% of the screen, no legend) and the big map on M or Back.
104. [ ] All twelve rope bridges: the side view; the lean bar; kid mode easy and
         very rarely falls; standard mode tough, with gusts; a quick soft flip and
         pop back at the start end; first-try bonus 10 or 20 (15 or 30 after
         Kevalgyan); after a fall, closing and opening the game does not give the
         first try back.
105. [ ] "Watch every move" (at the link with `?dev`): each of the 14 moves, plain
         and boosted, looks as REQ-MOVE-14 says; Rock and Anchor are easy to tell
         apart; a boosted move shows the Guna's name and glow.
106. [ ] Fight each of the eight karmas: the dark ones have a light outline and
         face; each wears its headgear; a karma losing energy loses dust and does
         not wince; a defeated one becomes dust, its Guna is freed and follows, and
         its lamp lights; a tie offers "Try again" or "Leave the room"; time in
         the pre-fight pop-up counts on the combat clock.
107. [ ] All four quiz rooms in both modes: kid wording with no karma names, then
         "This is ... karma."; standard wording with four different names; the
         teaching line after a wrong answer; no extra hint; a room can be visited
         again and again.
108. [ ] Start screens with 30 players: the row follows the highlighted card with
         keyboard and controller; the search finds a name; removing needs a
         20-second hold (controller: hold A on the button); starting again drops
         the unfinished run and keeps the best.
109. [ ] A run with Kevalgyan to the end: the message with "Absolute Knowledge",
         the glow, faster everywhere; all 14 moves can be held; the ending (Gunas
         merge, the cube shines, the shell breaks, the soul rises north to
         Siddhashila); the end page counts up the score with the combat time (fight
         time only) and "New best score!"; the Hall of Fame marks the new row. A
         run without the right first four shows no Kevalgyan.
110. [ ] Title page beside title sample v10: the name under the Siddhashila mark,
         the line, the menu on the right, the credits strip with the exact words,
         the full-screen box; behind it the dungeon from straight above with no
         roofs, then the tilt with the roofs appearing, then the fly-over, looping.
111. [ ] Kid mode beside standard mode: the only differences are those listed in
         REQ-MODE-02; outside the quiz the words are the same.
112. [ ] Security: `python tools/checks/security_check.py` passes on GitHub before
         the tests. By a person (design 7.6 items 5 to 8): the licences are on the
         page; two-step sign-in is on for the GitHub account; the shared-computer
         note is understood; "Enforce HTTPS" is ticked for Pages.
113. [ ] Full check: this whole list on the web version, the exe and the Mac
         version; load times on the link timed by a person (DEC-088); the stall
         volunteer can open the link.
114. [ ] Fresh browsers (bug B-01): open the link in Brave and in a Chrome
         private window; each reaches the title page. GitHub's start check
         (`web_start_check.py`) passes before publishing.
115. [ ] Beside the approved video (gap B-02): each screen in the video's style
         and colours, from the title page to the Hall of Fame; the dungeon dark
         with warm lamps, purple stone walls and cubes with faces; the approved
         words kept where the video's differ (`DECISION_LOG.md`, "Matching the
         video", item 9). The end page's "Title page" button goes to the title page.
116. [ ] Last differences (2026-12-06): a rope bridge is crossed with the real
         dungeon behind it, roofs lifting at both ends and coming back after;
         left and right on a bridge go the way the cube moves on screen; the
         Gunas and lit lamps show their own colours in the ending close-up; all
         words in the Selawik font, nothing cut off or overlapping on any page;
         the end page's minus sign shows; the Licences file includes Selawik;
         the quiz rooms, corridors, sky and mist look as in the video; the
         mushrooms stand where the video shows them.

The full-play fixes (2026-12-09, owner: "Fix all 40"):
117. [ ] The coral cube looks coral in the hall (front and back), the corridors, a
         quiz room, a karma room and a fight; never dark brown or cream.
118. [ ] No white glare: ceilings, room floors and lamps keep their colours; the
         fight room is not pale next to the video.
119. [ ] After a karma is defeated, its lamp in the hall clearly glows in its own
         colour with a soft halo.
120. [ ] The title page: the top view fits between the sign and the credits; then
         the camera comes down and walks inside along a corridor into a room, then
         loops. Nothing shows through the title sign.
121. [ ] Walking down an arm, the "Bridge to ..." sign can be read whole; no
         lantern covers an arm's name in the hall.
122. [ ] Hold right (or the stick right) in the Central Hall for 3 seconds: the
         cube walks right in a straight line and the camera swings behind it,
         never round in circles. A short tap turns the cube all the way.
123. [ ] Start a run: the first view of the hall shows the cube and the ring from
         inside, no wall filling the sides. In passages, quiz rooms and combat
         rooms the camera never sits against a wall and the cube never fills the
         picture.
124. [ ] On a combat room's carpet both cubes are seen side by side. With Gunas
         freed, they never fill the picture.
125. [ ] Fall off a bridge (standard mode, run onto it): the cube comes back
         facing the bridge. Cross a bridge: the cube faces along the passage.
         Turning near a bridge end and tapping up does not start a crossing;
         holding up does.
126. [ ] Fight: the round top right reads Round 1 to Round 4 only (never "Round 5
         of 4"). Pressing a move during the opening words does nothing.
127. [ ] First fight: the pop-up's highlight starts on the first move. Its preview
         karma is that karma's colour.
128. [ ] Each landing move shows a big "-N" over the cube that lost energy ("0"
         when blocked), and its dots change at the same moment.
129. [ ] Win a fight: the karma shakes and falls away into soft dust of its own
         colour, its Guna rises, grows and floats to your cube, which hops.
130. [ ] A fight with only 2 or 3 moves says "The karma takes four moves into the
         fight. You take 2." A tie highlights "Try again". After a mouse click on
         a used move, A still plays the highlighted move. The two cubes look at
         each other.
131. [ ] "Who is playing?" starts on the child who played last; Enter opens their
         card.
132. [ ] Esc, B or Start closes every box like its safe button; "Stop for now?"
         closes as "Keep playing".
133. [ ] Search a name: the word stays readable on the cards; Esc clears it. After
         How to play or Settings the title page highlights that button; on Welcome
         back, Right reaches "Start again".
134. [ ] On the Goal page, the Welcome back panel and the starting-moves page no
         word runs past or under a card, and no line is one word.
135. [ ] "+10 bridge bonus" shows as a big bold yellow box above the cube. Inside
         a room its floating name is hidden.
136. [ ] Big map: solid, its key inside the panel, the arrow covers no name,
         defeated karmas grey, active ones red.
137. [ ] After a puzzle, "already held" is said once. After Moksha, the player's
         card shows all eight lamps lit and "Kid mode run complete" (or Standard).
138. [ ] Kevalgyan: the cube visibly starts to glow with "+200 Kevalgyan" readable
         over it before the message comes; the card sits under the banner and the
         cube is seen below.
139. [ ] Ending: the video's captions show at each step; the soul is a warm-gold
         ball; the roofs visibly open; the camera follows the soul to the
         crescent, never still for long; the Siddhashila glow shows no rings.
140. [ ] New player, keyboard only: press Down to the name box and type MIRA with no
         Enter first; the letters show. With a cube card highlighted, typing M puts
         M in the box. On "Who is playing?", typing a letter on a card starts the
         search.
141. [ ] At 800 x 600, a tall window and 1366 x 768: the heading, the hints and the
         name page's last line never sit on a card or the letter board.
142. [ ] A player named WWWWWWWWWWWW: the name shows whole on two lines on the card.
143. [ ] Letter board with a controller: type GHI, press B: GH stays. B with nothing
         typed goes back to "Who is playing?".
144. [ ] Goal page: Esc or B (or Back) goes back to the starting moves with the two
         moves kept; Ready starts the game.
145. [ ] Starting moves: Esc, B or Back goes back to the mode page with the mode
         chosen before highlighted.
146. [ ] Search QQQ: the words "No player has "QQQ" in their name." show beside
         New player; clearing the search brings the cards back.
147. [ ] Win the eighth fight, then close the game before the ending (during the
         dust). Open it, choose the player, Continue: the ending starts by itself.
148. [ ] Close the game while the Kevalgyan message shows. Continue: the cube glows
         and the message comes again; the score is the same as before (no second
         +200). Close it with Carry on, quit, Continue: no message.
149. [ ] Close the game during the ending. Choose the player again: the end page
         shows with the score; after a button, it does not show again.
150. [ ] A settings.json with a word where a number or yes/no should be: the game
         opens with no error and the default sound settings.
151. [ ] On the end page, Esc or B does nothing while the score counts up, then goes
         to the title page.
152. [ ] In a fight, switch to another window or browser tab for a minute, then come
         back: the combat time has not grown by that minute.
153. [ ] Finish a run with the same score as the best: the Hall of Fame row shows no
         "New!". A higher score shows "New!".
154. [ ] Keys follow the screen: in a fight room with your back near a wall, in a quiz
         room, at a fight door and after a bridge, Right always moves the cube right
         on the screen and Up into it.
155. [ ] Hold Down in the hall or a passage: the cube walks toward you and shows its
         face; the camera does not swing round.
156. [ ] Walk into each corner of the Central Hall: the cube is always in sight, seen
         between the lamps; no lamp, star or arm sign fills the picture.
157. [ ] Stand at a quiz board: the board is seen face on. Stand at the puzzle corner:
         no crate or pillar fills the picture.
158. [ ] In a quiz room, walk Down into a bridge end: no crossing starts. Walk into it
         (Up, or Left/Right toward it) for a moment: it starts.
159. [ ] On a rope bridge, Esc opens "Stop for now?" and M the big map; the bridge
         holds still. Stop, then Continue: the cube is at the bridge end it started
         from, and the first try is not used.
160. [ ] Stop facing a passage's side wall, then Continue: the cube faces along the
         passage, with the camera behind it.
161. [ ] On each fight room's carpet, both cubes' faces are seen, from inside the room.
162. [ ] Cross into a fight room: the karma is in the picture. Win a fight and press
         Carry on: the cube faces the room's door, with the camera behind it, and the
         freed Guna does not pass the lens.
163. [ ] Walk the passages: no lantern or halo turns into a big pale blob.
164. [ ] Answer a quiz right: "+25 points" pops up as a clean yellow tag once the boxes
         close, then shrinks away (no grey box).
165. [ ] Big map: the quiz room names sit under their lights in two lines and cross no
         slice or other name; at a fight door the arrow sits beside the karma's dot.
166. [ ] Title page: no sign or room name shows under the title sign; no karma lamp
         fills the side of the picture during the walk inside.
167. [ ] In a fight, press Esc or B during the opening words, then again mid-round:
         "Stop for now?" opens, and nothing moves behind it (the clock, the cubes,
         the words). Enter or A on "Keep playing" carries on from where it stopped.
168. [ ] Standard mode: in the round that defeats the karma, press Esc while the
         round shows. No Stop box opens; the karma falls away, its Guna is freed and
         no move is taken.
169. [ ] Never two boxes at once in a fight (Stop box and the tie or result box).
170. [ ] The pre-fight pop-up: Esc, B or Back goes back to the dungeon; no fight
         starts later and no move is lost. Enter on the carpet opens it again.
171. [ ] With no Shedding move, a fight carpet's prompt says "You have no Shedding
         move." and "Win one in a quiz or puzzle room. Then come back."
172. [ ] Win the fourth ghati fight: "Press Enter to fight ..." is gone during the
         Kevalgyan glow and card.
173. [ ] Fight Mohaniya (black) and Darshanavaraniya (grey): full and empty energy
         dots are easy to tell apart.
174. [ ] Win the eighth fight: the ending's first words, "All eight lamps are lit.",
         show over the Central Hall, never over the fight room.
175. [ ] With the arrow keys or the D-pad only: in a corridor, walk level with a side door
      to a quiz room and press toward it: the rope bridge starts. Inside a quiz room,
      walk toward each fight room's bridge, a little to one side: the bridge starts.
      Walking back toward the screen into a bridge end does not.
176. [ ] In each corner of the Central Hall, tap left or right: the camera looks from the
      hall's middle; no lamp fills the picture.
177. [ ] Kevalgyan: the "+200 Kevalgyan" tag has gone before the yellow banner shows.
178. [ ] Inside a fight room or quiz room, its big floating name is not shown.
179. [ ] Big map with the cube in the East Arm: no name is under the arrow; the North-East
      room's name is beside its light, clear of its bridge.
180. [ ] Walking down an arm: the "Bridge to ..." sign is on the wall over the side door,
      readable from either end; from inside the quiz room it is not seen.
181. [ ] End page: press A or Enter at once: nothing happens until the score has counted
      up; then the highlighted button works. With the mouse over a button its words are
      dark on the pale highlight.
182. [ ] A run without Kevalgyan: in the ending's close view the cube keeps its colour.
183. [ ] Pre-fight pop-up for a karma: the preview's karma cube is whole. On a first fight
      with two moves already in the tray, A puts a new move in the tray.
184. [ ] Stop in a fight room after a win, then Continue: the cube is on the carpet facing
      the door, the camera well behind it.
185. [ ] Win a puzzle move and press A several times quickly: the puzzle does not open
      again. Stop on a puzzle pad, then Continue: the cube is in the room's middle.
186. [ ] Letter board with the controller: Right from the space key goes to the first key
      of its row.
187. [ ] East Arm, at the door to the North-East Quiz Room: hold the key that points at
         the bridge (Left) and keep holding it. The crossing starts and the cube walks
         on across; it does not step straight back off. Let go, then Left and Right
         follow the screen on the bridge again.
188. [ ] Make the PC busy for a few seconds while playing (another program): the look may
   step down; with the PC quiet again, after about half a minute it climbs back one
   level, lamps and glow included. It never flickers up and down.
189. [ ] Close a quiz, a fight's box or land after a bridge while still holding a walking
   key: the cube stays put until the key is let go, then walks on a new press.
190. [ ] Lose a fight and walk away: the karma never fills the picture and no room name
   shows cut off.
191. [ ] After Kevalgyan, walk fast through a quiz room: no pillar or Guna fills the
   picture; the Gunas never sit between the camera and the cube.
192. [ ] "+25 points" and "+10 bridge bonus" shrink away; no grey or olive box is left.
193. [ ] Mid-fight, switch full screen on and off: the combat clock keeps counting.
   Minimise: it stops.
194. [ ] The exe window cannot be dragged smaller than 800 x 450.
195. [ ] Settings: each slider shows its whole track, the empty part too.
196. [ ] Fight cards: the "SHEDDING MOVE" / "SHIELDING MOVE" label reads easily; each
   card has a point (Shedding) or a shield (Shielding) mark in its corner.
197. [ ] Lose a fight, then press Enter fast many times: the pop-up opens but the fight
    does not start until a moment has passed.
198. [ ] On a PC that played the exe before: the new exe opens with the same players; the
199. [ ] Open the link in two tabs. The second shows "Karma Dungeon is open in another tab
      or window…". Make a player in the first tab; close it; press Try again in the
      second: the player is there.
200. [ ] Reload the page during a run: the game opens normally (no "other tab" box).
201. [ ] During a run, press the browser's Back button: the browser asks before leaving.
202. [ ] (Grown-up check) In the browser's settings, clear this site's data while a run is
      open, then make a move: the game says the browser did not keep the save, and the
      Stop box no longer says "Your game is saved".
203. [ ] Open the link with ?dev, then Build step 0: Back (or Esc) returns to the list.
204. [ ] A tie in a fight with more than four moves held: Try again, then Back (Esc) on the pre-fight pop-up. The dungeon and the cube show, with the walking camera; walking works.
205. [ ] A player file with one damaged field (for example "made_order": {} or "combat_seconds": [1]): every player is still listed, that one included; Continue works.
206. [ ] Type "José" or a Hindi name on the keyboard: the letters that cannot be used are left out, and the words "A name can use the letters A to Z, the numbers 0 to 9 and spaces." show.
207. [ ] On the big map, press Esc and Enter together: the map closes, with no error.
208. [ ] With ten or more players, move the highlight to the last card: no arrow covers it.
209. [ ] Mash keys (letters, arrows, Enter, Esc) while pages change on the title, players,
         new player and mode pages: a button is always highlighted afterwards, or the
         first arrow or Enter brings the highlight back. The keyboard never goes dead.
210. [ ] Walk to a bridge end, and land in a quiz room after a bridge: the picture stays smooth (no stutter), standing still and walking.
211. [ ] Fall off a bridge twice, then let another child (or a new run) step on the same bridge: "Falls" starts at 0 for them; close and reopen the game: the first child's "Falls" is still 2.
212. [ ] After Kevalgyan, walk into an arm, a puzzle and a fight: the bright Kevalgyan music stays on top each time; close and reopen the game, Continue: it is still on. A run with no Kevalgyan never has it.
213. [ ] Free Ayu and Gotra, then fight holding Anchor or Big Press: the move card's three lines (Guna name, move, kind) sit inside the card, clear of the corner mark.
214. [ ] Play three runs in a row without closing the game: each new run starts with no glow, no lamps lit and the clock at 0:00.
215. [ ] Open the quiz in a quiz room: the quiet quiz music plays; close it: the arm's music comes back.
216. [ ] Solve or leave a puzzle, and win a fight, in an arm: back in the dungeon the arm's music plays, not the Central Hall's.
217. [ ] After Kevalgyan, go into a fight, a puzzle and the quiz, then close and reopen the game: the bright layer is on top every time.
218. [ ] On a rope bridge press Esc, then Stop: the title music is at full volume.
219. [ ] Hold the remove button on a player card, then let go after 3 seconds: the rising tone stops at once; no countdown ticks play.
220. [ ] Lean a bridge a little, then a lot: the creak is louder the further it leans.
221. [ ] On the web link, leave the title music playing for a minute: it loops with no clear gap (a gap of about 0.03 s at each loop is known, 10 Dec).
222. [ ] Exe: start a bridge crossing and let the cube flip; close the game from Task Manager while it falls. Start again: the bridge shows as tried, and crossing it now gives no first-try bonus.
223. [ ] Exe: walk a few steps from the hall and close the window with its X. Start again and Continue: the cube is where it stopped.
224. [ ] Exe, standard mode: win a fight and close the game from Task Manager during the win show. Start again: the karma stays defeated, its points kept, no move lost.
225. [ ] Exe: fill the disk (or make the save folder read-only) and win a quiz move. The box "This computer did not keep the save..." shows once; Esc shows the Stop box saying the run may be lost.
226. [ ] Close the game from Task Manager during the Kevalgyan glow, and during the ending. Start again: the Kevalgyan message comes again with the score unchanged; the end page shows with Moksha counted once.
227. [ ] Cross a bridge from a corridor into a quiz room: the camera stands back over the bridge and shows the whole room, not just the cube.
228. [ ] Cross a bridge into a fight room: the cube stops at the edge of the carpet, both cubes show side by side, and "Press Enter to fight" shows.
229. [ ] Inside a fight room, look toward its doors: no "... Room" sign shows over them. From the corridor the signs show.
230. [ ] In a corridor, press right (or left) to cross it: the view keeps looking down the corridor, not at the wall.
231. [ ] Make the window 4:3 (for example 1024 x 768) or narrow the browser window: the walking view, the bridge, the fight and the puzzle show the same width as before, with more above and below.
232. [ ] Make the window very wide and start a bridge: the lean bar is at the top right.
233. [ ] Hold an arrow key across a bridge and keep holding after landing: the cube stays still until the key is let go.
234. [ ] With the Retro-bit Controller: on every page the buttons that choose in Path to Moksha choose here, and the ones that go back go back. Another controller: A chooses, B goes back.
235. [ ] Web link, controller only: choose "Full screen" on the title page. The box unticks and the line under it says what works; press Enter or click: full screen comes on. Esc leaves it and the box unticks.
236. [ ] Web link with `?log`: play a little, press F9: a page downloads listing each press with time, place, what the game took it as, what changed, and a picture. Without `?log` there is no log and no line at the bottom left.
237. [ ] Closing Gates (South-West room): the sand runs for 9 seconds; the gates shut at about 3, 6 and 9 seconds.
238. [ ] Walk toward the screen and keep going: within about half a second the camera comes round behind the cube, at a distance. A short tap toward the screen does not turn it.
239. [ ] Walk into every kind of wall (corridor, hall, fight room, corner): no part of the cube goes into the wall; doors and bridge ends still let the cube through.
240. [ ] With Gunas freed, stand still and watch them circle: each passes over the line to the cube smoothly, with no jerk.
241. [ ] Before the ending, Siddhashila (title backdrop, and over the roof) has no white dot in the crescent. At Moksha the soul is a white light that rises and rests in the crescent, alone.
242. [ ] Closing Gates: walk straight right through the soft sand: the cube is slow on it and the first gate shuts before you reach it. The firm path (down, along the bottom, up and round) is in time with room to spare.
243. [ ] Web link, blue Retro-bit: grey D-pad, yellow C buttons and stick each move through the title options and walk the cube; blue A and green B choose; red START goes back from a page and opens the stop box while walking; L, R and Z do nothing.
244. [ ] Windows exe, blue Retro-bit: the same as item 243.
245. [ ] Walk into a fight room, round it and up to the fight door: the cube never fills the picture; the room and the karma show round it. Do the same in a quiz room and the hall's corners.
246. [ ] The cubes in the dungeon are about 2/3 of their old size (walking, on a bridge, the karma at its fight door); the fight screen's cubes are as before. The cube still goes through every door and onto every bridge, and does not sink into walls.
247. [ ] Free two or three Gunas, then stand in the Central Hall: every lit lamp glows bright and warm, every unlit lamp is dark stone, whatever the karma's colour.
248. [ ] In each quiz room, turn so the camera looks across a bridge toward the cube, then hold the key that points at the bridge (toward the screen): the crossing starts after about a second. A short step back onto a bridge end does not start it.
249. [ ] Walk round the Central Hall and up and down an arm, changing keys often and walking toward the screen: the camera goes round the cube smoothly, never whips round and never comes right up to the cube.
250. [ ] Win a fight with the karma's energy down to 0: the end card says "Energy down to 0: +50 bonus points" and the tag shows 150. Win one with all 6 of your energy dots still full: "Knockout with full energy: +100 bonus points", tag 200. Win one on more energy after round 4: no bonus line. The end page's "Fight bonuses" line adds them up.
251. [ ] Each quiz board says "Answers left: 2" at first, and the number drops as its moves are won; the quiz card says the same at its top right. Each puzzle room says "Ways left: N of M" under "Moves held".
252. [ ] How to play: the moves-left line is under "Moves", and every row fits inside the panel, above the Back button.
253. [ ] Walk round the Central Hall and up and down an arm on the web link: the cube and the camera glide with no small jerks, at the same walking speed as before (DEC-117).
254. [ ] Play with `?log` for a few minutes and press F9: the log book page shows "Speed: lowest ..., average ... pictures a second" above the table, a grey speed row every 5 seconds and a pink row for any long picture. Note where the speed drops.
255. [ ] Walk into a wall and onto each bridge end: the cube stops at the wall and the crossing starts as before.
256. [ ] The new look (DEC-118), web link and exe: walk the hall, an arm, a quiz room and a fight room. Nothing flickers, shimmers or has a cut edge; it is soft and cheerful, never gloomy.
257. [ ] Walk close past the hall's lamps, pillars and crates: the cube slides round them, never sticks, and the camera stays calm.
258. [ ] Title page, left alone for 20 seconds: all roofs come in together, softly, as the camera comes down.
259. [ ] Cross each rope bridge both ways: no bare roof fills a corner, and all roofs are back after it.
260. [ ] The ending: the shell pieces melt, the soul glows softly, the camera rises through the open roof with no flash, and the crescent and three dots appear as the soul goes to them.
261. [ ] The carpet, seen from high up on the title page and close by in the hall: no rings or lines run across it.
262. [ ] First load on the web link after the new look: still within 20 seconds (DEC-088); the download is about 4 MB bigger.
263. [ ] Pages (players, mode, moves, goal, settings, results): the dungeon shows softly behind them, and every word is easy to read.
264. [ ] A fight room, walking all round it: the camera never jumps, never stands in a wall, and both cubes stay in view.
265. [ ] Into and out of a fight room with one key held: a soft dip of the light, and the cube keeps walking the same way.
266. [ ] Move cards and the players page show the same cubes as the dungeon, with their karma's headgear.
267. [ ] The four puzzles: every piece is easy to tell apart (which button is 1, 2, 3; where the sand is; which gate is shut).
268. [ ] Turning right round in a passage: a short dip of the light, then the view is behind the cube; it does not feel like a fault.
269. [ ] The clouds, from the quiz rooms, a bridge and the title page: round and soft, no black gaps, and the walls sink into them with no cut line.
270. [ ] The ending: the soul rises up to the crescent among the stars; the three dots are under it, and the words do not cover them.
271. [ ] Walking: the cube's two feet step in turn, stop when it stops, and it stands on the floor, not over it.
272. [ ] The sky: no sun and no moon anywhere. In the ending the soul is a small light with a trail, and Siddhashila stands alone among the stars.
273. [ ] Music, by ear: the hall, each arm, a quiz room, a puzzle and a fight each sound right for the place, none is louder than the others, and nothing sounds out of tune.
274. [ ] Music at doorways: one tune melts softly into the next, and the hall's tune goes on where it was. Staying in one place for two minutes, no gap or click is heard.
275. [ ] The ending, with sound: the music rises with the soul and comes to rest at Siddhashila; no sound is harsh.
    saves are in "Karma Dungeon" in the user's app data folder.

Seen 2026-12-05 by Claude on this PC with the builder's tool, not by a person: the
Kevalgyan message with "Absolute Knowledge", the glow and the faster cube; the
ending; the end page counting up with "New best score!"; the Hall of Fame with the
new row marked; 30 profiles. Security check, 127 tests and the tidy check pass;
speed walk 60 and 60 in the exe. Nothing above is ticked.

## With children: pass and fail (approved by the owner, 2026-11-28, DEC-100)

The five lines below were ticked "Approved" (`DRAFTS_ROUND5.md` part 3). Each line
is watched by an adult. The children are not asked test questions.

| # | What is watched | Pass | Fail |
|---|---|---|---|
| 1 | Fights are not confusing | After being shown once, a child picks moves in a fight by themself and can say which cube won | A child cannot pick a move without an adult choosing it, or cannot tell who won |
| 2 | Not too much for the youngest (R-02), kid mode | A 5 or 6 year old, after being shown once, walks the dungeon, crosses a rope bridge, wins a move in a quiz or puzzle room and plays one fight to its end, win or lose | The child cannot do one of these even with the kid-mode hints |
| 3 | Soft, never scary (north star) | No child is frightened or upset by what the game shows | Any child is frightened by a karma cube, a fight, a fall or a sound |
| 4 | The teaching is shown truly | The adult watching sees nothing on screen that says something wrong about Jain teaching | Anything on screen teaches something wrong (a Critical bug, charter section 8) |
| 5 | The game keeps working | No Critical or High bug is seen; a child's saved run is still there after the game is closed and opened | Any Critical or High bug |

- Pass mark for lines 1 and 2: "No number, I judge by watching" (owner).
- Who judges the teaching (line 4): "The owner".
- After a fail: "I decide on the day" (owner).
- Still not set: the number of children, the place and the date (DEC-032).
