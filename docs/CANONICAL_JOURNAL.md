# Canonical Journal: Karma Dungeon

- **Project:** Karma Dungeon. A children's Jain game. All 16 build steps are built in
  `game/` (as of 2026-12-22); none is done until the owner has looked (DEC-091).
- **Version:** v1.8 (2026-12-23: status lines brought up to 2026-12-22, no decision
  added or changed; v1.7 of 2026-12-05 added DEC-113 to DEC-116; v1.0 issued
  2026-11-27, when Phase 1 closed)
- **Status:** Approved / Active. Current phase: 3, build in Godot 4.
- **Last entry:** 2026-12-23 (status only). Last decision written here: DEC-116,
  2026-12-05. The owner's answers since then are in `IDEATION.md` and
  `DECISION_LOG.md` (Phase 3) and are not numbered here.

This file is the project charter. It names the goal, who decides, the phases, the
locked decisions and the Definition of Done. It became **v1.0** on 2026-11-27, when
every Phase 1 item in `docs/TASKS.md` was complete, n/a or bypassed by the owner.

**Which document wins.** The owner's own words in `docs/IDEATION.md` are the source of
truth. `docs/DECISIONS_SUMMARY.md` lists every decision by topic; its section 18
(approved 2026-11-26) is the latest word where it differs from earlier sections. If
this journal ever differs from `IDEATION.md`, `IDEATION.md` is right and this file is
corrected.

**How to read this file.** "Owner" lines quote `IDEATION.md` with their date. Lines
marked **Proposal** or **Claude's reading** are not decisions. `[CONFIRM: ...]` means
an answer is needed from the owner.

## 1. Project goal

Build Karma Dungeon in Godot 4, as a web version, a Windows exe and a Mac version, so
that children aged 5 to 10 learn about the eight karmas by playing the game the owner
approved in the final check of 2026-11-26. (Built only from DEC-001, DEC-003, DEC-005,
DEC-006, DEC-015 and DEC-031 below.)

How success is measured: **no learning check in the first version** (DEC-024). The
owner approved what children should take away (`DRAFTS_ROUND2.md` part 6, point 3,
approved 2026-11-22); whether they take it away is not checked in this version.

## 2. Who decides

- **Solo mode.** The owner is the only developer and the only person who approves
  (owner, 2026-11-15: *"I will be sole person in development."*).
- The stall volunteer receives the finished game and lets the children play
  (same entry). The volunteer does not approve design.
- Teachers check the Jain content when the owner asks them (owner reported
  *"Teacher check passed."* on 2026-11-19).
- Approvals are given on a tick-box checklist, not by typing (DEC-013).

## 3. Audience and evidence

- **Audience:** *"Any child who has the link"* (DEC-021). So the players include
  children the owner does not work with, not only the Paathshala classes.
- **First-hand evidence:** the owner has watched children aged 5 to 10 play Path to
  Moksha. Owner, 2026-11-26: *"Yes, see note"*, note: *"The enjoyed Path to Moksha for
  concept but not much for graphics."* (Claude's reading, not confirmed: "The enjoyed"
  means "They enjoyed", and the note is about Path to Moksha only.)
- **No child has played any part of Karma Dungeon yet.** The fight numbers "were
  checked only by simulation, never by a child playing" (`COMBAT_DRAFT.md`, status
  block). Every number in the design (scores, bridge swing, fight balance, 3 to 5
  minute sittings) is a belief until children play it at the playtest (Phase 4).

## 4. Phases (approved by the owner, 2026-11-26 — DEC-018)

| # | Phase | Gate that closes it | Status |
|---|---|---|---|
| 0 | Ideation and game design (2026-11-15 to 2026-11-26) | Final check before coding | complete: owner approved, 2026-11-26 (`DECISIONS_SUMMARY.md` §18) |
| 1 | Formal setup | Charter Gate | complete: closed 2026-11-27 (`docs/TASKS.md`: 17 complete, 1 n/a, 2 bypassed) |
| 2 | Requirements and technical design (build list with tests; Godot project structure; web hosting; browser saving; sound production plan) | Requirements Gate, then Design Gate | complete: closed 2026-11-28 (`docs/TASKS.md`: 18 complete, 1 bypassed in part, 1 n/a; DEC-112) |
| 3 | Build in Godot 4 | Build Gate | **open (current)** since 2026-11-28 — checklist in `docs/TASKS.md`. As of 2026-12-22 all 16 steps are built, 0 done (waiting for the owner's look; step 0 also for the board check); Build Gate 0 of 8 |
| 4 | Playtest with children (`docs/PLAYTEST_CHECKLIST.md`) | QA Gate | not started |
| 5 | Release and hand-over to the stall volunteer | Release Gate | not started |

A phase starts only when the one before it is complete, or when the owner says in
writing to skip a named item. Every skip is written in `docs/DECISION_LOG.md`.

## 5. Scope

- **In scope:** the game design approved by the owner and listed in
  `DECISIONS_SUMMARY.md` sections 1 to 18 (DEC-015) and the Phase 2 decisions DEC-030
  to DEC-068, built in Godot 4 as a web version, a Windows exe and a Mac version
  (DEC-005, DEC-006, DEC-031).
- **Out of scope:** nothing named. Owner, 2026-11-26: *"Everything approved is in"*
  (DEC-022). Since 2026-11-27 nothing is kept online (DEC-043).
- **Decided on 2026-11-27** (were "not decided" in v1.0): Godot set-up (DEC-036); web
  hosting (DEC-030, DEC-044); saving (DEC-043); sound, computer-made for now (DEC-037);
  no teacher check of the karma colours (DEC-038).
- **Decided on 2026-11-28:** Hall of Fame per computer, no shared list by hand
  (DEC-078); the Mac version is a download plus the web link (DEC-073); the frame-rate
  target is left to Claude (DEC-077); no speech in the first version (DEC-075).
- **Not decided** (see `docs/TASKS.md`, open questions): which laptop, Windows version
  and browser connect to the Paathshala board (DEC-083: not known); when, if ever,
  real-instrument sound replaces computer-made sound. Settled since v1.0 and taken off
  this line on 2026-12-23: the Godot version (Q39, DEC-082) and who tries the Mac
  download (Q38, DEC-085: shipped untested).

## 6. Definition of Done for the release (wording agreed by the owner, 2026-11-26 — DEC-026)

The owner typed the ten points back in a note (DEC-026). The note follows the wording
below almost word for word, so it shows the owner agrees with the wording. The three
points it left open (items 5, 9 and 10) were answered on 2026-11-27 (DEC-043, DEC-032,
DEC-033); the answers are written under each item and do not change the agreed wording.
Each line names the decision it comes from.

The Mac version (DEC-031) came after this wording. On 2026-11-27 the owner added it
(DEC-069, item 2b).

1. The web version opens from a link and plays with nothing to install (DEC-006).
2. The Windows exe runs on a PC (DEC-006, DEC-007).
   2b. The Mac version runs (DEC-069; owner, 2026-11-27: *"Yes, add "the Mac version
   runs"."*). **Counts as done** (DEC-093, 2026-11-28, "Use your suggestion"): when
   the Mac download builds without errors and the web link works as the fallback,
   with the risk written down (R-11). Nobody opens it on a Mac first (DEC-085).
3. One full run plays from the title page to the Hall of Fame, as in
   `prototypes/karma_dungeon_full_gameplay_v2.mp4` (DEC-015).
4. Keyboard, mouse and game controller all work, with the approved controls (DEC-007).
5. Each child's profile and run in progress are kept and can be continued later
   (DEC-011). Answered: on each computer only; nothing is kept online (DEC-043).
6. All artwork is made from code (DEC-008).
7. The game still works when any sound file is missing (`SOUND_DRAFT.md` section 1,
   approved with the sound list on 2026-11-22).
8. The title page credits read exactly as in DEC-010 and DEC-042.
9. `docs/PLAYTEST_CHECKLIST.md` is passed, including play by children aged 5 to 10.
   Answered: no number, place or date is set; the playtest comes after the owner's own
   successful test (DEC-032).
10. The stall volunteer has the game and can start it without the owner (DEC-002).
    Answered: the volunteer gets the game link (DEC-033).

## 7. Locked decisions

Each one is the owner's, with the date of the `IDEATION.md` entry. Change only by a new
dated owner statement in `IDEATION.md`, then a line in `docs/DECISION_LOG.md`.

- **DEC-001 (2026-11-15):** The game is "Karma Dungeon", a 3D dungeon game that teaches
  children about the 8 karmas. Owner: *"I want to create a new game themed "Karma
  Dungeon"."* and *"I imagine a 3d game to teach kids about 8 karmas. It is dungeon
  themed game."*
- **DEC-002 (2026-11-15):** The owner is the only developer; the finished game is handed
  to the stall volunteer. Owner: *"I will be sole person in development. Final game, I
  will hand it over to the volunteer who manage the stall to let children play the
  game."*
- **DEC-003 (2026-11-23, replaces the 2026-11-15 age range):** Players are 5 to 10 years
  old (*"Age of players is 5-10 years"*); all can read (2026-11-16: *"All kids can
  read."*); about 20 to 30 children play (2026-11-15).
- **DEC-004 (2026-11-25, checklist):** Where the game is played: **"Both"** — a
  Paathshala PC, and at home or in class.
- **DEC-005 (2026-11-23):** The engine is Godot 4. Owner: *"I accept the idea to go with
  Godot 4."*
- **DEC-006 (2026-11-25, checklist):** Godot makes both a web version and an exe. Owner:
  *"Go with Godot 4 and use godot to create both web version and exe version"*. Playing
  from a web link with nothing to install: *"Yes, it is a must"*.
- **DEC-007 (2026-11-19; mapping approved on the checklist 2026-11-22):** The device is
  a PC; controls are keyboard, mouse and game controller, *"Similar to path to Moksha"*.
  Mapping: `DECISIONS_SUMMARY.md` section 2.
- **DEC-008 (2026-11-17):** All artwork is made from code. Owner: *"i want you to develop
  artwork, images, eveything from code and not from me providing you the artwork."*
- **DEC-009 (2026-11-15):** Soft, cute and adventurous, not gloomy, scary or dark;
  characters are cute cubes, not humans; fights are cute and soft, not violent.
- **DEC-010 (2026-11-22, checklist):** The title page bottom shows "Developed by" and
  "Ideation by", as Path to Moksha does. "Developed by": *"Same as Path to Moksha"*.
  "Ideation by": *"Melody Zhong, Anthony Zhong and Rahi Jain"*. Derived, not typed by
  the owner: Path to Moksha's line, read on 2026-11-26 from
  `Path to Moksha/version 2/src/title_screen.py` line 414, is "Developed by Rahi Jain
  and Shweta Ajmera, Digamber Paathshala, JSOT". Confirmed by the owner on 2026-11-27
  (DEC-042).
- **DEC-011 (2026-11-16, 2026-11-17, 2026-11-19):** Progress is saved per child in a
  profile; the latest and best results are kept; the run in progress is kept so the
  child can stop and carry on later.
- **DEC-012 (2026-11-15):** The documents follow the Path to Moksha layout, and
  `IDEATION.md` is the raw ideas space. Owner: *"I prefer Path to Moksha type layout for
  more consistency design and I agree ideation.md could be raw ideas space."*
- **DEC-013 (2026-11-22):** Approvals are given on a tick-box checklist. Owner: *"Create
  a checklist for my approval. I can't type things"*.
- **DEC-014 (2026-11-26):** Formal setup starts now, in the Path to Moksha style,
  including GitHub and version control. Owner: *"Yes. start setup. We will proceed in
  same style in terms of documentation etc, the way we did for path to moksha of
  creating GitHub etc"* and *"Including version control"*. This replaces the checklist
  answers of 2026-11-22: formal setup *"After all approvals"* and save in git *"Not
  yet"*.
- **DEC-015 (2026-11-26, checklist "Rebuilt full video (25 November)"):** The rebuilt
  full gameplay video `prototypes/karma_dungeon_full_gameplay_v2.mp4` and the six other
  items of that section are approved, with no notes. The **game design to build** is
  every owner decision in `DECISIONS_SUMMARY.md` sections 1 to 18. Lines there marked
  "Claude's reading, not confirmed" or "Claude's proposal, not approved" are **not**
  part of it.
- **DEC-016 (2026-11-19; answers 2026-11-22):** Sound: the design is written now and the
  audio files are added later (*"Create sound and music. We can add later the files for
  the same."*). Music: *"Real instruments"*. Spoken words: *"Both"*. Each karma has its
  own short tune: *"Yes"*.

DEC-017 to DEC-026 are the owner's answers on the checklist section "Formal setup (26
November)", 2026-11-26 (`IDEATION.md`, entry "Added my approval as nd comments").

- **DEC-017 (fs_rules):** The working rules (`CLAUDE.md`) and the document layout:
  *Approved*.
- **DEC-018 (fs_phases):** The phases 0 to 5 (section 4): *Approved*.
- **DEC-019 (fs_reponame, fs_repovis):** GitHub repository name *"Karma_Dungeon"*;
  *"Public, like Path to Moksha"*. (The name part is replaced by DEC-027.)
- **DEC-020 (fs_shots):** Screenshots of other games: *"Keep them out of GitHub"*.
- **DEC-021 (fs_audience):** Who gets the web link: *"Any child who has the link"*.
- **DEC-022 (fs_scope):** *"Everything approved is in"*.
- **DEC-023 (fs_bugs, fs_disagree, fs_status):** How serious a bug is (`TASKS.md`
  P-1): *Approved*. When two things disagree (P-2): *Approved*. Status reports: *"At
  the end of every session"*.
- **DEC-024 (fs_success):** How success is measured: *"No check for the first
  version"*.
- **DEC-025 (fs_risk_young, fs_risk_web):** Too much for a 5 year old (R-02): *"Accept
  the risk, check at the playtest"*. Web version meets its limits late (R-03): *"Build
  and test the web version first"*.
- **DEC-026 (fs_done):** Release Definition of Done: *"Agree, see my words in the
  note"*. Note: *"the web link opens and plays with nothing to install; the exe runs;
  one full run plays from title page to Hall of Fame as in the approved video;
  keyboard, mouse and controller work; each child's progress is kept; all art is from
  code; the game works without sound files; credits are exact; children aged 5 to 10
  have playtested it; the stall volunteer can start it without you"*.

DEC-027 to DEC-029 were typed by the owner in chat on 2026-11-27, **not ticked on the
checklist** (`IDEATION.md`, entry 2026-11-27).

- **DEC-027 (replaces the name part of DEC-019):** The GitHub repository is the one
  the owner created: *"https://github.com/rahijaingithub/KarmaDungeon: Repository
  created."* Its name is "KarmaDungeon", not "Karma_Dungeon" as answered on
  2026-11-26. The created name is the one in use. Public, as in DEC-019, is unchanged.
- **DEC-028:** The three remaining stop reasons approved on 2026-11-22 (teachers find
  the teaching cannot be shown truly in this form; test children find the fights
  confusing; the team cannot keep the game working after release) are checked at the
  playtest with children. Owner: *"I agree"*, in reply to Claude's suggestion "At the
  playtest with children". No calendar date is set for that playtest.
- **DEC-029:** The owner's own two rusty-chain photos stay out of GitHub with the other
  screenshots: *"Stay Out."*

DEC-030 to DEC-068 are all from 2026-11-27 (`IDEATION.md`, entries of 2026-11-27).
Each line says how the answer came: **ticked** on the checklist (with the item id), or
**typed in chat**. Where `IDEATION.md` does not say which, the line says "message".
"Use your suggestion" means the owner chose Claude's suggestion as worded on the
checklist; that wording is in `IDEATION.md`.

- **DEC-030 (typed in chat):** The web version is hosted on GitHub Pages: *"I
  accept."*
- **DEC-031 (typed in chat):** Besides the web version there is a Windows exe and a
  Mac version: *"Both version"* (Claude's reading of "Both version", not confirmed).
- **DEC-032 (typed in chat):** The playtest with children has no number, place or
  date: *"None. Will happen after I test it myself successfully"*.
- **DEC-033 (typed in chat):** *"Stall volunteer will get teh game link."* This
  replaced *"Nothing."*, written a few minutes before.
- **DEC-034 (typed in chat; replaced by DEC-043, except "no login"):** *"Game has no
  login or any such concept. When they start game, they will select their existing
  character."*, then *"Yes, one shared list"*: one list of characters kept online.
- **DEC-035 (typed in chat; replaced by DEC-043):** *"I prefer 1 shared online"* (the
  Hall of Fame). The owner's word was "prefer".
- **DEC-036 (ticked, t3_godot):** *"Use your suggestion"*: the newest stable Godot 4
  on the day the build starts, a folder named "game" inside this project, GDScript,
  tests with the GUT add-on.
- **DEC-037 (ticked, t3_sound):** *"Computer-made sound for now"*. "Real instruments"
  (DEC-016) is set aside for now (Claude's reading of "for now", not confirmed).
- **DEC-038 (ticked, t3_colours):** Teacher check of the karma colours: *"No check
  needed"*.
- **DEC-039 (ticked, t3_fights):** A teacher or elder seeing the fights first: *"No
  need"*.
- **DEC-040 (ticked, t3_lookc):** *"Use your suggestion"*: look C is built into the
  lights and materials, checked side by side with the approved video.
- **DEC-041 (ticked, t3_video):** The approved reference video: *"Leave it only on this
  PC"*.
- **DEC-042 (ticked, t3_credit):** "Developed by Rahi Jain and Shweta Ajmera, Digamber
  Paathshala, JSOT": *"Yes, exactly this"*.
- **DEC-043 (message; replaces DEC-034's shared list and DEC-035; closes conflict
  C-01):** *"No online account."*, after Claude set out two choices ("Each computer, no
  account" or "Shared, with one account"). Claude's reading, not confirmed, as written
  in `IDEATION.md`: this is the first choice. Characters, progress and the Hall of
  Fame are kept on each computer; nothing is kept online; a child's character on the
  Paathshala PC is not there at home. No login (DEC-034) stands. **Still open:** later
  the same day the owner asked *"Since game is hosted on github, can't github save the
  hall of fame?"*; Claude's choice of a Hall of Fame file the owner updates by hand was
  put to the owner and is not answered (`TASKS.md` Q36).
- **DEC-044 (ticked t3_keeper, then typed in chat):** Tick "Someone else, see note",
  note *"I have the github account."*; then *"Yes."* to Claude's reading that the
  owner holds the GitHub account and keeps the web link running.
- **DEC-045 (ticked, gr_popup):** Pre-fight pop-up with no full last line-up: empty
  places filled with the first moves the child holds, always keeping at least one
  Shedding move. *"Use your suggestion"*.
- **DEC-046 (ticked, gr_clock):** *"Pop-up time counts"* on the combat clock.
- **DEC-047 (ticked, gr_refight):** *"No, it stays defeated"*: a defeated karma cannot
  be fought again in the same run.
- **DEC-048 (ticked, gr_winback):** Standard mode, a lost move: *"Yes, in its room"*.
- **DEC-049 (ticked, gr_quietpad):** Note: *"No single solve can give two moves."*
  Then, in a message: *"Quiet Pad should only give 1 move or add one more puzzle to
  Quiet pad"*. Settled by DEC-055 and DEC-056.
- **DEC-050 (ticked, gr_quizhint):** Kid-mode quiz: *"No extra hint"*.
- **DEC-051 (ticked, gr_score50):** A puzzle that gives two moves: *"50 for each
  move"*.
- **DEC-052 (ticked, gr_dim):** Map dimming, a move already held on entering:
  *"Counts as won"*.
- **DEC-053 (ticked, gr_startsix):** Starting moves screen: *"Yes, only the six basic
  moves"*.
- **DEC-054 (ticked, gr_bheel):** Bheel se Mahavir: *"No mention needed"*.
- **DEC-055 (message):** Room 4 gets two ways, one move each: *"I accept your
  suggestion and create sample video for approval"*. Way 1, Quiet Pad, gives Jelly;
  way 2, Claude's Clear Lane, gives Dash.
- **DEC-056 (ticked, r4_way2, r4_way1, r4_green, r4_speed):** Way 2 Clear Lane gives
  Dash: *Approved*. Way 1 Quiet Pad gives Jelly only: *Approved*. *"Green lane in both
  modes"*. Time the lane stays open: *"Same in both modes"*. Sample:
  `prototypes/room4_two_ways_sample.mp4`.
- **DEC-057 (ticked, gp_nomove):** *"Use your suggestion"*: a fight round when the
  child has no move left, the child's cube does nothing and the karma still plays its
  move.
- **DEC-058 (ticked, gp_heldpoints):** Points when the move is already held: *"Each
  move scores once"*.
- **DEC-059 (ticked, gp_startone):** *"Use your suggestion"*: starting moves, time runs
  out with one move picked: the picked move is kept, the missing one gets its default,
  Push or Jelly.
- **DEC-060 (ticked, gp_dimlost):** A move won in a room is later lost: *"Light stays
  dimmed"* on the map.
- **DEC-061 (ticked, gp_karmamoves):** After a lost or tied fight: *"New random moves
  each try"* for the karma.
- **DEC-062 (ticked, gp_fame):** *"Use your suggestion"*: Hall of Fame ranked by score,
  highest first; on equal scores the earlier one stays higher; each row shows place,
  the child's cube, name and score; a child appears once in the kid-mode list and once
  in the standard-mode list.
- **DEC-063 (ticked, gp_padkeys):** *"Use your suggestion"*: on the Quiet Pad any key,
  button, stick move or mouse click counts as a press.
- **DEC-064 (ticked, gp_names):** *"Use your suggestion"*: names up to 12 letters; no
  two children with the same name on one computer; a letter board on screen for a
  controller.
- **DEC-065 (ticked, gp_saving):** *"Use your suggestion"*: the game saves by itself
  after every room, fight and bridge; Esc or the controller's menu button opens "Stop
  for now?"; the run is kept.
- **DEC-066 (ticked, gp_quit):** *"Use your suggestion"*: in the web version Quit goes
  back to the title page; in the exe it closes the game.
- **DEC-067 (ticked, gp_camera):** *"Use your suggestion"*: the fight camera rests in
  the side view and may move a little during a move, as in the approved fight clips.
- **DEC-068 (ticked, gp_numbers):** *"Use your suggestion"*: speeds and sizes start
  from the approved video's numbers and are tuned after the owner's own test.
- **DEC-069 (typed in chat):** *"Yes, add "the Mac version runs"."* Added to the
  Definition of Done as item 2b. Closes Q37.
- **DEC-070 (typed in chat; replaced the same day by DEC-071):** *"Approve new table"*. The room-to-move table of
  2026-11-22 is replaced: Room 1 quiz Big Press, Shape-Shift, puzzle Heal; Room 2 quiz
  Hot and Cold, Fog, puzzle Stomp and Hop Away; Room 3 quiz Cover, Rock, puzzle Push;
  Room 4 quiz Sticky, Anchor, puzzle Jelly and Dash (`DECISION_LOG.md`, Phase 2).
- **DEC-071 (typed in chat) replaces DEC-070:** *"Move back to old table. I am fine
  with skewed winning chances"*. The room-to-move table of 2026-11-22 is current
  again, with Room 4's two ways (DEC-055, DEC-056).

DEC-072 to DEC-081 are the owner's ticks on the checklist section "Technical design
questions (27 November)", read on 2026-11-28 (`IDEATION.md`, entries of 2026-11-28).
Ten of the eleven items were answered; item 5, the Godot version (tq_godot), was not.

- **DEC-072 (ticked, tq_pc):** How the game runs on the Paathshala PC: *"The web link
  on that PC too"*.
- **DEC-073 (ticked, tq_mac, "See note"):** Note: *"Both options should work.
  Paathshala has digital board with websiye access and permission to connect to
  laptop"*. Claude's reading, not confirmed (`IDEATION.md`): a Mac download that shows
  Apple's warning, with written steps, is made, and Mac families can also use the web
  link. The Paathshala has a digital board that can open websites, and a laptop may be
  connected to it. **Not established:** which laptop, its Windows version, its browser.
  **Not named:** who tries the Mac download on a real Mac (risk R-11).
- **DEC-074 (ticked, tq_publish):** *"Use your suggestion"*: GitHub builds, tests and
  publishes the game by itself on every push (GitHub Actions); the owner switches
  GitHub Pages on once in the repository settings.
- **DEC-075 (ticked, tq_speech):** *"No speech in the first version"*. No language was
  given. This sets aside, for the first version, the spoken karma names and the
  kid-mode quiz read aloud (DEC-016 "Spoken words: Both").
- **DEC-076 (ticked, tq_tests):** *"Use your suggestion"*: every game rule has an
  automatic test; the energy and boost tables are checked cell by cell; damaged and old
  saved games are tested; nothing is published while a test fails; everything else has
  an item on the playtest checklist.
- **DEC-077 (ticked, tq_speed, "See note"):** Note: *"Check and read Path to Moksha
  notes to make sure we do not have fps issue. It seems different pcs may show fps
  issue and I do not want game to look slow or lagging. You define fps accordingly"*.
  The owner's decision is to leave the frame-rate target to Claude, on the condition
  that the game does not look slow or lagging.
  - **What the Path to Moksha notes say** (read 2026-11-28): the game is capped at 60
    frames a second (`version 2/src/settings.py` line 72; `main.py` line 125);
    *"Physics are frame-rate independent (`dt * 60` scaling). Keep it that way."*
    (`CLAUDE.md` line 74); its real-physics tests walk every slope "at 60 and 30 fps"
    (`docs/DECISION_LOG.md` line 349); the playtest runs on a machine that is not the
    development machine at least once per release (`docs/PLAYTEST_CHECKLIST.md`). No
    frame-rate fault is recorded in the files searched.
  - **Claude's definition under the owner's delegation. The numbers are Claude's, not
    the owner's words, and are tuned by measurement:** (a) aim for 60 frames a second,
    never under 30 on the fixed test walk; (b) all movement and timers go by time, not
    by frames, and the rule tests give the same result at 60 and at 30 steps a second;
    (c) the game watches its own frame rate and turns costly effects (shadows, glow)
    down in steps when it stays under 45 for 3 seconds, with a setting Auto / Low /
    High; (d) the Low look is shown to the owner as a picture for approval before it
    ships, since look C is approved only at full quality; (e) measured on this PC and
    on at least one other PC before release, the laptop that connects to the Paathshala
    board if the owner can lend it.
  - **Claude's proposal, not approved:** first load within 20 seconds, later loads
    within 5. It was in the suggestion; the owner's note does not mention it.
- **DEC-078 (ticked, tq_hall):** *"Each computer keeps its own"* Hall of Fame. No
  shared list kept by hand. Closes Q36.
- **DEC-079 (ticked, tq_licence):** *"Use your suggestion"*: a small "Licences" line on
  the web page under the game and a text file beside the exe; the title page is not
  touched.
- **DEC-080 (ticked, tq_midfight):** *"Use your suggestion"*: in standard mode a fight
  left in the middle counts as lost; in kid mode it costs nothing.
- **DEC-081 (ticked, tq_buildlist):** The build list `docs/REQUIREMENTS.md`:
  *"Approved"*. No note. The file the owner approved is the one committed at 15bf9d2
  (its last commit before the answer; its own header still read "Draft, not
  approved"). Any later change to it needs a new approval.

**Not answered:** tq_godot, the Godot version (`TASKS.md` Q39). Answered later the same
day by DEC-082.

DEC-082 to DEC-092 are the owner's ticks on the checklist section "Technical design,
follow-up questions (28 November)", read on 2026-11-28 (`IDEATION.md`, newest entries
of 2026-11-28). All eleven were answered; no notes were typed. "Use your suggestion"
means the suggestion as shown on the checklist, quoted in `IDEATION.md`.

- **DEC-082 (ticked, n2_godot; refines DEC-036; closes Q39):** *"Use your
  suggestion"*: the newest stable Godot 4 that the test add-on supports on the day
  the build starts.
- **DEC-083 (ticked, n2_laptop):** The laptop that connects to the Paathshala board:
  *"You can not test on it"*. Whose laptop, its Windows version and its browser: not
  known (no note). So DEC-077 (e), "at least one other PC", has no named PC (risk
  R-12).
- **DEC-084 (ticked, n2_websave):** Saved characters at the Paathshala live inside one
  browser on one machine: *"I accept this risk"* (risk R-13).
- **DEC-085 (ticked, n2_mactest):** Who tries the Mac download: *"Ship it untested, as
  a written risk"* (risk R-11, now accepted). How this sits with Definition of Done
  item 2b, "The Mac version runs" (DEC-069), is not said: conflict C-04, open.
- **DEC-086 (ticked, n2_esc):** *"Use your suggestion"*: inside a fight in standard
  mode the box warns "This fight will count as lost." before the child confirms. Kid
  mode: no warning, nothing is lost.
- **DEC-087 (ticked, n2_crash):** A power cut or browser crash in a fight counts as a
  lost fight in standard mode: *"Accepted"*.
- **DEC-088 (ticked, n2_load):** *"Use your suggestion"*: the game first loads within
  20 seconds on the web link, and within 5 seconds after that. (Was Claude's proposal,
  not approved, under DEC-077; now approved.)
- **DEC-089 (ticked, n2_quality):** A picture-quality setting: *"No line; the game
  decides by itself"*. Claude's reading, not confirmed: no quality line on the
  Settings page; the game lowers its effects by itself. This replaces the "Auto / Low
  / High" setting in DEC-077 (c). The Low look still goes to the owner as a picture
  before it ships (DEC-077 d).
- **DEC-090 (ticked, n2_video; closes clash C-2 of `REQUIREMENTS.md`):** *"Newer rules
  win"*: where the approved video and the newer rules differ, the newer rules win; the
  video stays the reference for the look and feel only.
- **DEC-091 (ticked, n2_checks):** *"Write checks step by step"*: Claude writes the
  check for each build-list point in the build step that makes it, before that step is
  called done, instead of writing all 147 now. Logged as an owner-instructed deferral
  of the "how it is checked" part of `TASKS.md` R1.
- **DEC-092 (ticked, n2_newitems):** The eleven build-list points added on 2026-11-28
  (REQ-PLAT-09 to -12, REQ-PERF-01 to -05, REQ-FIGHT-28, REQ-TEST-01): *"Approved"*.

DEC-093 to DEC-104 are the owner's ticks on the round 5 checklist (five sections),
read on 2026-11-28 (`IDEATION.md`, newest entries of 2026-11-28). 38 of 39 items were
answered; one note was typed (r5_q_kevalwords). The drafts are in
`docs/DRAFTS_ROUND5.md`. "Use your suggestion" means the suggestion as shown, quoted in
`IDEATION.md`.

- **DEC-093 (ticked, r5_macdone; closes conflict C-04):** *"Use your suggestion"*:
  "the Mac version runs" counts as done when the Mac download builds without errors
  and the web link works as the fallback, with the risk written down. Definition of
  Done item 2b updated (section 6).
- **DEC-094 (ticked, r5_secondpc; replaces DEC-077 e):** *"This PC only, risk
  accepted"* (R-12 accepted). Claude had suggested a slowed-down test on this PC.
- **DEC-095 (ticked, r5_escclock):** The clock while the "Stop for now?" box is open
  in a fight: *"Clock stops while the box is open"*. Claude had suggested that it keeps
  running. (DEC-046, the choose-4 pop-up's time counting, is a different box and is
  unchanged.)
- **DEC-096 (ticked, r5_twopoints):** The two more build-list points, the Esc warning
  inside a fight and the loading times (REQ-FIGHT-29, REQ-PERF-06): *"Approved"*.
- **DEC-097 (ticked, r5_techdesign):** `docs/TECHNICAL_DESIGN.md`: *"Approved"*. The
  item said the design has 23 points marked "not verified" that can only be tried when
  building starts, and that lines marked as Claude's proposals stay proposals. The
  version approved is the one committed at 5f6e109 (the file's last commit before the
  answer; its header still read "Draft, not approved"). Risk R-14.
- **DEC-098 (ticked, words on screen):** The seven word groups *"Approved"*
  (r5_words_keval, _noshed, _howto, _moves, _fight, _quiz, _small), with:
  r5_q_kevalwords *"Change it, see note"*, note *"Absolute Knowledge "* (Claude's
  reading, not confirmed: the line under Kevalgyan reads "Absolute Knowledge" in place
  of "Perfect knowledge"); r5_q_sheds *'Write "Sheds up to 2 energy"'* (Claude's
  reading, not confirmed: every Shedding line gets "up to", so 3-energy moves read
  "Sheds up to 3 energy"; Heal's "Restores 3 energy" unchanged); r5_q_teachline *"Yes,
  show it"*; r5_q_kidwords *"No, one wording for both"*. Closes gaps G-09 and G-10.
- **DEC-099 (ticked, Guna look):** r5_guna_look *"Approved"*; r5_q_gunashape *"A small
  light"*; r5_q_gunacolour *"Its karma's colour"*. Closes gap G-13.
- **DEC-100 (ticked, playtest pass and fail):** r5_playtest_passfail, the five things
  watched: *"Approved"*; r5_q_passmark *"No number, I judge by watching"*;
  r5_q_whojudges *"The owner"*; r5_q_onfail *"I decide on the day"*. Closes
  `TASKS.md` R4. Risk R-15.
- **DEC-101 (ticked, small rules):** r5_q_startpoints *"Yes, once"* (a lost starting
  move won back in its room scores 50; closes G-23); r5_q_leftclock *"Yes, up to the
  last finished round"*; r5_q_popupleave *"No, nothing is lost"*; r5_q_removedfame
  *"No, it stays"* (Claude had suggested it goes); r5_q_continueplace *"Where it last
  saved"*; r5_q_nameletters *"A to Z, 0 to 9 and space"*; r5_q_settingsfor *"For the
  computer"*.
- **DEC-102 (ticked, sound):** r5_q_tunes *"Use your suggestion"* (a karma's tune plays
  when the cube enters its combat room, and once more, slower and brighter, when its
  lamp lights); r5_q_sounds6 *"Approve all six"*; r5_q_lanesound *"Use your
  suggestion"* (one new soft chime when the lane turns green; the far pad uses "puzzle
  solved"; a bump uses "room resets"); r5_q_speechlater *"Leave until speech is
  added"*. Closes gap G-11.
- **DEC-103 (ticked, r5_q_quizwords):** The Room 1 and Room 2 questions and all answer
  choices in both modes: *"Approve as written"*. Closes gap G-17.
- **DEC-104 (ticked, versions):** r5_q_twoversions *"Accept, show nothing"* (closes
  G-18); r5_q_websilent *"Accept the silence"*; r5_q_exewhere *"Both"* (a download on
  the GitHub page, and a USB stick).

**Not answered:** r5_q_comeback, "Coming back after leaving a fight" (what the child
sees; gap G-24). `TASKS.md` Q44. Answered later the same day by DEC-105.

DEC-105 to DEC-112 are the owner's ticks on the checklist section "Last points before
building (28 November)", read on 2026-11-28 (`IDEATION.md`). All eight were answered;
no notes were typed.

- **DEC-105 (ticked, fin_comeback; closes G-24, Q44):** Coming back after leaving a
  fight: *"Nothing in either mode"*. Claude had suggested a line and the "Move lost"
  card in standard mode. The rules themselves are unchanged: a fight left in the
  middle still counts as lost in standard mode (DEC-080, DEC-087).
- **DEC-106 (ticked, fin_newname):** A new child may not take the name of a removed
  player whose Hall of Fame place stays: *"No, it stays taken"*. Claude had suggested
  the name is free again. **Not asked:** a removed child with no Hall of Fame place.
  Claude's proposal, not approved: that name is free again (risk R-16).
- **DEC-107 (ticked, fin_fameremove):** Taking a kept place off the Hall of Fame: *"No
  way in the first version"*. Claude's reading, not confirmed (`IDEATION.md`): with
  DEC-106, a name that has a Hall of Fame place can never be used again on that
  computer in the first version.
- **DEC-108 (ticked, fin_boostline):** "Sheds up to 2 energy" on a boosted move: *"Line
  stays the same"*: the move's line is the same everywhere; the fight caption shows the
  real number lost.
- **DEC-109 (ticked, fin_teachcaps):** Teaching lines after a wrong answer: *"Capital
  and full stop"*, words unchanged.
- **DEC-110 (ticked, fin_smalltech):** *"Approved"*, the five as shown: "Small letters
  are allowed in a name and shown as typed. Two names count as the same if they differ
  only in capitals. A karma tune plays every time the cube enters its room. The Mac
  download page says it has not been tried on a Mac. If the game is closed during the
  choose-4 pop-up, that pop-up time is not counted." (The last one is an exception to
  DEC-046 for a closed game only.)
- **DEC-111 (ticked, fin_rules):** *"Yes, update these lines"* in `CLAUDE.md`, as shown
  in `IDEATION.md`: the Mac version; saving per computer, nothing online, after every
  room, fight and bridge; the video for look and feel, newer rules win; a build step
  is done only when its checks are written; nothing published while a test fails; the
  Godot version rule; the building rules from the approved technical design.
- **DEC-112 (ticked, fin_final; closes Q45):** *"Approved, start building"*. As the
  item said: the build list (242 points) and the technical design are approved as they
  stand at GitHub version af3980a, with the answers of this section written in. Phase
  2 closes and building starts, step 0 first.

DEC-113 to DEC-115 were typed by the owner in chat on 2026-12-05, answering the
checklist section "Still open after build step 0 (5 December)"; nothing was ticked on
the checklist itself (`IDEATION.md`, entry 2026-12-05).

- **DEC-113 (typed in chat, op_tidy; closes Q46):** *"A tool that checks the code is
  tidy:You decide the tool to use. No need for my approval."* The owner delegates the
  choice. Claude's choice under that delegation: Godot's own check. Every Godot code
  warning that is on by default (37) counts as an error (`game/project.godot`);
  `tools/check_code.sh` checks every game `.gd` file (not `addons/`) and fails on any
  error; GitHub runs it before the tests (`.github/workflows/web.yml`, step "Check the
  code is tidy").
- **DEC-114 (typed in chat, op_freename; closes R-16):** *"A removed child's name, when
  that child has no Hall of Fame place: yes, the name is free again"*. With DEC-106: a
  removed child who has a Hall of Fame place keeps the name taken.
- **DEC-115 (typed in chat, op_licences; replaces "under the game" in DEC-079 for the
  web page):** *"Where the "Licences" link sits: It can stay there"*. Claude's reading,
  not confirmed (`IDEATION.md`): the link stays small in the bottom-right corner of
  the page, over the game picture.
- **Not numbered:** *"I accept rest of your suggestions and comment"*. Claude's
  reading, not confirmed: it answers op_board with its suggestion, "I will do it at
  the Paathshala"; the board check and photo stay part of step 0. No skip.
- **DEC-116 (typed in chat, 2026-12-05):** *"Finish all steps and do not ask me again
  and again till you have created the complete game"*, in answer to "Start build step
  1 while step 0 waits for the board check?". Claude's reading, not confirmed
  (`IDEATION.md`): yes to step 1 now; build steps 1 to 15 in order without stopping to
  ask; where the documents do not settle a choice, Claude makes the plainest choice
  that keeps the approved design, logs it in `DECISION_LOG.md` as "Claude's choice,
  owner to review", and carries on; what only the owner can do stays open and is
  listed at the end (the Paathshala board check, playtests and looks, the Low look
  picture, teacher checks of new Jain wording). This does not let Claude change what
  the documents already settle.

Earlier decisions changed by these: DEC-006 and DEC-007 now also cover a Mac version
(DEC-031). DEC-010's open "Developed by" line is settled by DEC-042. DEC-011's per-child
saving is per computer (DEC-043). DEC-016's "Real instruments" is set aside for now
(DEC-037), and its "Spoken words: Both" is set aside for the first version (DEC-075).
DEC-019's name is replaced by DEC-027.

## 8. Thresholds and limits

- **How serious a bug is** (DEC-023): Critical: the game cannot start, cannot be
  finished, loses a child's saved progress, or teaches something wrong about Jain
  teaching. High: an approved rule works differently from the design. Medium: the look
  or sound differs from the approved sample. Low: small visual or wording slips.
  Critical and High stop a release.
- **Status report:** at the end of every session (DEC-023).
- **When two things disagree** (DEC-023): write both sides down, stop that piece of
  work, and decide the next day with both sides in front of you. The owner's newest
  dated statement in `IDEATION.md` wins.
- The game's own numbers (scores, timers, swing) are in the design documents.

## 9. Version history

- **v0.1 — 2026-11-26.** First draft at formal setup. Written by Claude from
  `IDEATION.md`, `DECISIONS_SUMMARY.md` and the drafts. Not yet approved.
- **v0.2 — 2026-11-26.** The owner's formal setup answers added: DEC-017 to DEC-026;
  audience, evidence, phases, scope, success measure, Definition of Done wording, bug
  levels, status reports. Not v1.0: Phase 1 items F12 and F19 are still open
  (`docs/TASKS.md`).
- **v1.0 — 2026-11-27.** Phase 1 closed: F12 settled (DEC-028), F19 done (repository
  created by the owner and first push made; DEC-027), DEC-029 added. Phase 2 opened as
  the current phase.
- **v1.1 — 2026-11-27.** Phase 2 decisions DEC-030 to DEC-068 written out in number
  order, each marked ticked, typed in chat, or message. Sections 1, 5 and 6 brought up
  to date (Mac version; the Definition of Done items 5, 9 and 10 answered; DEC-010
  confirmed by DEC-042). New open points: Q36 (Hall of Fame by hand), Q37 (Mac in the
  Definition of Done). Minor version: approved decisions added; goal and scope changed
  only to carry those decisions.
- **v1.2 — 2026-11-28.** DEC-072 to DEC-081 added (technical design answers; the build
  list approved). DEC-069 to DEC-071 put in number order. Requirements Gate not
  passed (`docs/TASKS.md`). Minor version: approved decisions added.
- **v1.3 — 2026-11-28.** DEC-082 to DEC-092 added (follow-up answers). Conflict C-04
  opened (Definition of Done 2b against shipping the Mac download untested).
  Requirements Gate rerun: not passed. Minor version: approved decisions and a new
  conflict.
- **v1.4 — 2026-11-28.** DEC-093 to DEC-104 added (round 5; technical design
  approved). C-04 closed; Definition of Done 2b says when it counts as done (DEC-093).
  Gates rerun: Requirements Gate not passed, one item open (r5_q_comeback). Minor
  version.
- **v1.5 — 2026-11-28.** DEC-105 to DEC-112 added. Requirements Gate and Design Gate
  passed; Phase 2 closed; Phase 3 (build) opened, step 0 first. Approved baseline:
  `docs/REQUIREMENTS.md` (242 points) and `docs/TECHNICAL_DESIGN.md` at af3980a with
  DEC-105 to DEC-112 written in (DEC-112). Minor version: phase closure.
- **v1.6 — 2026-12-05.** DEC-113 to DEC-115 added (code-check tool delegated to
  Claude; removed name free again when no Hall of Fame place; Licences link stays in
  the corner). Minor version: approved decisions.
- **v1.7 — 2026-12-05.** DEC-116 added: build steps 1 to 15 go on without asking;
  unsettled choices are Claude's, logged for the owner to review. Minor version.
- **v1.8 — 2026-12-23.** Status lines only, on the owner's "Tidy-up first"
  (2026-12-23): the header, the Phase 3 row in section 4, and section 5's "Not
  decided" line (two points closed earlier by DEC-082 and DEC-085). No decision added
  or changed. Claude's choice, owner to review: a status-only change is a minor
  version. Not done: numbering the owner's answers of 2026-12-05 to 2026-12-22 as DEC
  entries here (they are in `IDEATION.md` and `DECISION_LOG.md`).
