# Canonical Journal: Karma Dungeon

- **Project:** Karma Dungeon. A children's Jain game. No game code yet.
- **Version:** v1.0 (issued 2026-11-27, when Phase 1 closed)
- **Status:** Approved / Active. Current phase: 2, requirements and technical design.
- **Last entry:** 2026-11-27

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

Build Karma Dungeon in Godot 4, as a web version and a Windows exe, so that children
aged 5 to 10 learn about the eight karmas by playing the game the owner approved in the
final check of 2026-11-26. (Built only from DEC-001, DEC-003, DEC-005, DEC-006 and
DEC-015 below.)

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
| 2 | Requirements and technical design (build list with tests; Godot project structure; web hosting; browser saving; sound production plan) | Requirements Gate, then Design Gate | **open (current)** since 2026-11-27 — checklist in `docs/TASKS.md` |
| 3 | Build in Godot 4 | Build Gate | not started |
| 4 | Playtest with children (`docs/PLAYTEST_CHECKLIST.md`) | QA Gate | not started |
| 5 | Release and hand-over to the stall volunteer | Release Gate | not started |

A phase starts only when the one before it is complete, or when the owner says in
writing to skip a named item. Every skip is written in `docs/DECISION_LOG.md`.

## 5. Scope

- **In scope:** the game design approved by the owner and listed in
  `DECISIONS_SUMMARY.md` sections 1 to 18 (DEC-015), built in Godot 4 as a web version
  and a Windows exe (DEC-005, DEC-006).
- **Out of scope:** nothing named. Owner, 2026-11-26: *"Everything approved is in"*
  (DEC-022).
- **Not decided** (see `docs/TASKS.md`, open questions): Godot project structure;
  hosting for the web version; how saving works in a browser; who makes the sound and
  music files; the teacher check of the karma colours.

## 6. Definition of Done for the release (wording agreed by the owner, 2026-11-26 — DEC-026)

The owner typed the ten points back in a note (DEC-026). The note follows the wording
below almost word for word, so it shows the owner agrees with the wording. It does not
yet settle the three `[CONFIRM]` points inside it (items 5, 9 and 10), which the note
leaves out. Item 5 can be read two ways and changes the build (Q13). The three must be
answered before the Requirements Gate (Phase 2). Each line names the decision it comes
from.

1. The web version opens from a link and plays with nothing to install (DEC-006).
2. The Windows exe runs on a PC (DEC-006, DEC-007).
3. One full run plays from the title page to the Hall of Fame, as in
   `prototypes/karma_dungeon_full_gameplay_v2.mp4` (DEC-015).
4. Keyboard, mouse and game controller all work, with the approved controls (DEC-007).
5. Each child's profile and run in progress are kept and can be continued later
   (DEC-011). `[CONFIRM: on the same device only, or also between the Paathshala PC
   and home?]`
6. All artwork is made from code (DEC-008).
7. The game still works when any sound file is missing (`SOUND_DRAFT.md` section 1,
   approved with the sound list on 2026-11-22).
8. The title page credits read exactly as in DEC-010.
9. `docs/PLAYTEST_CHECKLIST.md` is passed, including play by children aged 5 to 10.
   `[CONFIRM: how many children, and where?]`
10. The stall volunteer has the game and can start it without the owner (DEC-002).
    `[CONFIRM: what does the volunteer need: the link, the exe, written steps?]`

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
  and Shweta Ajmera, Digamber Paathshala, JSOT". `[CONFIRM: use this exact line?]`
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

DEC-030 to DEC-033 were typed by the owner in chat on 2026-11-27, **not ticked on the
checklist** (`IDEATION.md`, second entry of 2026-11-27).

- **DEC-030:** The web version is hosted on GitHub Pages: *"I accept."*
- **DEC-031:** Besides the web version there is a Windows exe and a Mac version:
  *"Both version"*.
- **DEC-032:** The playtest with children has no number, place or date yet: *"None.
  Will happen after I test it myself successfully"*.
- **DEC-033:** *"Stall volunteer will get teh game link."*
- **DEC-034:** No login and no code: *"Game has no login or any such concept. When
  they start game, they will select their existing character."* One list of characters
  is kept online and shown on every computer: *"Yes, one shared list"*.
- **DEC-035:** One shared online Hall of Fame: *"I prefer 1 shared online"*.
  **DEC-034 (the shared list) and DEC-035 are replaced by DEC-043.**
- **DEC-043 (replaces DEC-034 and DEC-035; closes conflict C-01):** *"No online
  account."* Characters, progress and the Hall of Fame are kept on each computer.
  Nothing is kept online. No login and no code.

DEC-036 to DEC-042 were ticked on the checklist on 2026-11-27 (items t3_*).

- **DEC-036:** Godot set-up as Claude suggested: the newest stable Godot 4 on the day
  the build starts, a folder named "game" inside this project, GDScript, tests with
  the GUT add-on.
- **DEC-037:** *"Computer-made sound for now"*.
- **DEC-038:** Teacher check of the karma colours: *"No check needed"*.
- **DEC-039:** A teacher or elder seeing the fights first: *"No need"*.
- **DEC-040:** Look C is built into the game's lights and materials and checked side
  by side with the approved video.
- **DEC-041:** The approved reference video: *"Leave it only on this PC"*.
- **DEC-044:** The owner holds the GitHub account and keeps the web link running
  (*"I have the github account."*; *"Yes."* to Claude's reading, typed in chat).
- **DEC-045 to DEC-054** (checklist items gr_*, 2026-11-27) are the last game rules;
  they are written out in `DECISION_LOG.md`, Phase 2. In short: pop-up fallback as
  suggested; pop-up time counts on the clock; a defeated karma stays defeated; a lost
  move can be won back in its room; no single puzzle solve gives two moves; no extra
  quiz hint; 50 points for each move; a move already held counts as won on the map;
  only the six basic moves at the start; no mention of Bheel se Mahavir.
- **DEC-055 to DEC-068** (2026-11-27; written out in `DECISION_LOG.md`, Phase 2):
  Room 4 has two ways, Quiet Pad gives Jelly and Clear Lane gives Dash, sample
  approved; and the twelve gaps found while writing `REQUIREMENTS.md`.
- **DEC-042:** The credits line is exactly "Developed by Rahi Jain and Shweta Ajmera,
  Digamber Paathshala, JSOT".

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
