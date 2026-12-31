# Karma Dungeon — Tasks and Checklist

The live checklist for the current phase, the phases ahead, and every open question.
Phases and their gates are in `docs/CANONICAL_JOURNAL.md` section 4.

Each item reads `complete`, `incomplete`, `bypassed`, `retroactive` or `n/a (reason)`.
An item is `complete` only with evidence written beside it. Questions are marked
**Q-number** and are listed at the bottom.

## Phase 0 — Ideation and game design: complete

Evidence: the owner approved the rebuilt full gameplay video and every item of the
"Rebuilt full video (25 November)" section on 2026-11-26 (`IDEATION.md`, entry
2026-11-26; `DECISIONS_SUMMARY.md` section 18).

## Phase 1 — Formal setup: complete (closed 2026-11-27)

| ID | Item | Status | Evidence, or what closes it |
|---|---|---|---|
| F1 | Who decides, and Solo mode | complete | `IDEATION.md` 2026-11-15: *"I will be sole person in development."* |
| F2 | Which files hold the charter, checklist and log | complete | Owner approved the document layout, 2026-11-26 (fs_rules; DEC-017). Charter `docs/CANONICAL_JOURNAL.md`, checklist this file, log `docs/DECISION_LOG.md`; `IDEATION.md` and `DECISIONS_SUMMARY.md` kept as they are |
| F3 | Audience: who gets the game | complete | Owner, 2026-11-26 (fs_audience): *"Any child who has the link"* (DEC-021) |
| F4 | First-hand evidence check | complete | Owner, 2026-11-26 (fs_seenplay): *"Yes, see note"*, note *"The enjoyed Path to Moksha for concept but not much for graphics."* Claude's reading, not confirmed: about Path to Moksha only. No child has played any part of Karma Dungeon (`COMBAT_DRAFT.md` status block) |
| F5 | Owner's words kept apart from Claude's readings | complete | `IDEATION.md` header and its labelling of every entry |
| F6 | Problem statement (who, when, how often, what they do now, what it costs), written with no game words in it | bypassed | Owner, 2026-11-26 (fs_problem): *"Skip it"*. Logged in `docs/DECISION_LOG.md`, bypass log |
| F7 | Someone outside the project reads the problem statement and says it back | bypassed | Same answer as F6. Logged in `docs/DECISION_LOG.md`, bypass log |
| F8 | Goal and how success is measured | n/a (owner: *"No check for the first version"*, fs_success, 2026-11-26; DEC-024) | Goal: charter section 1. No learning check in the first version |
| F9 | In scope and out of scope | complete | Owner, 2026-11-26 (fs_scope): *"Everything approved is in"* (DEC-022). In scope: DEC-015. Out of scope: nothing named |
| F10 | List of assumptions, with which ones the project rests on | complete | `docs/DECISION_LOG.md`, RAID register, A-01 to A-09 |
| F11 | Strongest case against the project, and most likely way it fails | complete | Owner, 2026-11-26: R-02 *"Accept the risk, check at the playtest"*; R-03 *"Build and test the web version first"* (DEC-025; `docs/DECISION_LOG.md`) |
| F12 | When the project would stop, with a date | complete | Owner, 2026-11-26 (fs_firstfight): *"Ignore it. I do not remember context anymore"* (first-fight reason dropped; Claude's reading, not confirmed). Owner, 2026-11-27, typed in chat, not ticked on the checklist: *"I agree"* to Claude's suggestion "At the playtest with children" for the three remaining stop reasons (DEC-028). The check point is an event, not a calendar date: no date for the playtest is set (risk R-08) |
| F13 | Working rules (`CLAUDE.md`) approved | complete | Owner, 2026-11-26 (fs_rules): *Approved* (DEC-017) |
| F14 | How serious a bug is, and how often status is reported | complete | Owner, 2026-11-26: P-1 *Approved* (fs_bugs); status *"At the end of every session"* (fs_status). DEC-023 |
| F15 | What happens when two things disagree (Solo mode) | complete | Owner, 2026-11-26 (fs_disagree): P-2 *Approved* (DEC-023) |
| F16 | Decision log and RAID register started | complete | `docs/DECISION_LOG.md`, written 2026-11-26 |
| F17 | Charter v1.0 issued | complete | F2 to F15 all complete, n/a or bypassed on 2026-11-27; `CANONICAL_JOURNAL.md` issued as v1.0 the same day |
| F18 | Working rules installed where every session reads them | complete | `CLAUDE.md` at the project root, approved 2026-11-26 (DEC-017) |
| F19 | Git repository and GitHub (DEC-014) | complete | Owner created the repository, 2026-11-27: *"https://github.com/rahijaingithub/KarmaDungeon: Repository created."* Named "KarmaDungeon", not "Karma_Dungeon" as answered on 2026-11-26; the created name is used (DEC-027). Remote `origin` = `https://github.com/rahijaingithub/KarmaDungeon.git`; `git ls-remote origin` on 2026-11-27 shows `refs/heads/main` at 3e778cb, the same as local `HEAD`. `docs/reference_screenshots/` not tracked (`git ls-files`: 0 files; DEC-020, DEC-029) |
| F20 | `.gitignore` and `README.md` brought up to date | complete | Both rewritten 2026-11-26 |

**Final count (2026-11-27): 17 complete, 1 n/a (F8), 2 bypassed (F6, F7),
0 incomplete, out of 20. 0 retroactive. Phase 1 gate passed; Phase 1 closed.**

Any `incomplete` item can be skipped if the owner says so in writing, naming the item.
The skip and its risk are then written in `docs/DECISION_LOG.md`.

### Proposals for F14 and F15 (approved by the owner 2026-11-26, DEC-023; kept as history — the current wording is in `CANONICAL_JOURNAL.md` section 8)

- **P-1. How serious a bug is.** Critical: the game cannot start, cannot be finished,
  loses a child's saved progress, or teaches something wrong about Jain teaching. High:
  an approved rule works differently from the design. Medium: the look or sound differs
  from the approved sample. Low: small visual or wording slips. Critical and High stop
  a release.
- **P-1b. Status reports:** `[CONFIRM: how often do you want a status report, and in
  what form?]` Claude has no basis to suggest one.
- **P-2. When two things disagree:** write both sides down, stop that piece of work,
  and decide the next day with both sides in front of you. The owner's newest dated
  statement in `IDEATION.md` wins.

## Phase 2 — Requirements and technical design: complete (closed 2026-11-28)

Two gates, in order: the **Requirements Gate** (R items), then the **Design Gate**
(D items). No Godot code until both close.

**Closed 2026-11-28.** Both gates passed after the owner's last answers (DEC-105 to
DEC-112, *"Approved, start building"*). The rows below are kept as the record.

| ID | Item | Status | Evidence, or what closes it |
|---|---|---|---|
| R1 | Numbered build list made from `DECISIONS_SUMMARY.md`: every item has an ID, its source date, and how it is checked | bypassed (the check part only) | Approved (DEC-081, DEC-092, DEC-096). Check part deferred by the owner: *"Write checks step by step"* (DEC-091); bypass log in `DECISION_LOG.md` |
| R2 | Every build-list item traces to a decision | complete | Every item has a Source line or its group's source (counted 2026-11-28); approved |
| R3 | Open points inside the release Definition of Done answered | complete | Items 5, 9, 10 (DEC-043, DEC-032, DEC-033); item 2b, how it is met (DEC-093) |
| R4 | Playtest pass or fail written **before** the playtest | complete | Five lines approved; no number, the owner judges by watching; the owner judges the teaching; after a fail the owner decides on the day (DEC-100). Risk R-15 accepted |
| R5 | Game rules still open answered, or put off with a named risk | complete | G-09 to G-24 closed (DEC-098 to DEC-105; G-24 by DEC-105, *"Nothing in either mode"*). One small point put off with a named risk: a removed child with no Hall of Fame place (DEC-106 not asked; R-16), recorded as undecided in the build list the owner approved with *"Approved, start building"* (DEC-112). Claude's judgement that this counts as put off; see `DECISION_LOG.md` |
| R6 | No two approved rules clash | complete | C-04 closed (DEC-093); C-2 closed (DEC-090); C-01 closed (DEC-043, DEC-078). DEC-089 over REQ-PERF-03's setting: newest statement wins (DEC-023) |
| D1 | Godot project structure | complete | DEC-036, DEC-082 |
| D2 | Hosting, and who keeps it running | complete | DEC-030, DEC-044, DEC-074 |
| D3 | How saving works | complete | Owner answers (DEC-043, DEC-065, DEC-078, DEC-084, DEC-087, DEC-101, DEC-104); design approved (DEC-097) |
| D4 | Plan for making the music and voices | complete | DEC-037, DEC-075, DEC-102; design approved (DEC-097) |
| D5 | Content checks | n/a (owner: *"No check needed"*, DEC-038; *"No need"*, DEC-039) | A-06 and A-07 untested |
| D6 | How the real game reaches look C | complete | DEC-040; the Low look picture still needs approval before it ships (DEC-077 d) |
| D7 | Which programs are made | complete | DEC-031, DEC-073, DEC-085, DEC-093, DEC-104 |
| D8 | Reference video kept safe | complete | DEC-041 (R-10 accepted) |
| D9 | Credits line | complete | DEC-042 |
| D10 | How the game is built inside Godot, written and approved | complete | `docs/TECHNICAL_DESIGN.md` approved as at af3980a with DEC-105 to DEC-112 written in (DEC-097, DEC-112); 23 points "not verified" (R-14) |
| D11 | Test approach, minimum, security check | complete | DEC-076; security check in the approved design, section 7.6 |
| D12 | Speed target | complete | DEC-077 (Claude's numbers under the owner's delegation), DEC-088 load times, DEC-089 no setting, DEC-094 this PC only (R-12 accepted) |
| D13 | Every build-list item traced to the design | complete | Checked in af3980a: design section 10.1 covers all 21 REQ groups, 242 points, the same as the build list |
| D14 | Design risks logged; no open conflicts | complete | Risks up to R-15 logged; no conflict open (C-04 closed 2026-11-28) |

**Final count (2026-11-28): 18 complete (R2 to R6; D1 to D4, D6 to D14), 1 bypassed
in part (R1, the check part, DEC-091), 1 n/a (D5), 0 incomplete, out of 20. 0
retroactive.**

**Requirements Gate: passed 2026-11-28. Design Gate: passed 2026-11-28. Phase 2
closed.** Approved baseline: `docs/REQUIREMENTS.md` (242 points) and
`docs/TECHNICAL_DESIGN.md`, as at af3980a with DEC-105 to DEC-112 written in.

## Phase 3 — Build in Godot 4 (current, opened 2026-11-28)

Gate that closes it: the **Build Gate** (charter section 4). The build order is the
approved design's steps 0 to 15 (`TECHNICAL_DESIGN.md`, build order table). Web first
(DEC-025). A step is **done** only when: it is built; its tests pass; the link is
updated; the owner has looked; and the checks for its points are written (DEC-091;
`TECHNICAL_DESIGN.md`, the line above the table). No publishing while a test fails
(DEC-076).

### Build steps

| Step | What is built (from the approved design) | Status |
|---|---|---|
| 0 | Set-up: Godot project in `game/`; GUT with one passing test; publishing to the link by GitHub (DEC-074); the "Licences" line (DEC-079); one sky cube on a floor; the facts page; a name kept after closing the browser; a click makes a sound; a controller button named | incomplete — **one part left: the Paathshala board.** Done: built (06b741e); published (6bc012a, GitHub run 46206253334); owner ticked playtest 55 to 60 (*"All worked"*, 2026-12-05); item 61 seen on GitHub (run 47482777006: a failing test stopped the publish); checks written for REQ-PLAT-01, -02, -03, -07, -09, -11, -12. **Not done:** the design's check "on the Paathshala's board or laptop; photo of the facts". Closes when the owner does it, or skips it in writing (checklist op_board). Watch W-01: second-load time not yet given |
| 1 | Rules and data | incomplete — built; waiting for the owner's look (commit 8fe8413) |
| 2 | Thin slice | incomplete — built; waiting for the owner's look (commit 8186210); six Claude's choices to review, including the lamps' place against REQ-DUN-11 |
| 3 | Look C sample | incomplete — built; waiting for the owner's look (commit e6812c5) |
| 4 | Numbers from the samples | incomplete — built; waiting for the owner's look (commit e6812c5) |
| 5 | Whole dungeon | incomplete — built; waiting for the owner's look (commit 8186210, finished along the way) |
| 6 | Rope bridges | incomplete — built; waiting for the owner's look (commit 8186210, finished along the way) |
| 7 | Fights, complete | incomplete — built; waiting for the owner's look (commit 8186210, finished along the way) |
| 8 | Quiz rooms | incomplete — built; waiting for the owner's look (commit 8186210, finished along the way) |
| 9 | Puzzles | incomplete — built; waiting for the owner's look (commit 688d9d4) |
| 10 | Start screens, complete | incomplete — built; waiting for the owner's look (commit 8186210, finished along the way) |
| 11 | Kevalgyan, ending, results | incomplete — built; waiting for the owner's look (commit 8186210, finished along the way) |
| 12 | Sound | incomplete — built; waiting for the owner's look (commit 13cc920); the full set was made before the owner ticked samples (design 5.2); finding F-02 fixed 2026-12-05 (the lit-lamp tunes now slower and brighter) |
| 13 | Title page, final | incomplete — built; waiting for the owner's look (commit 8186210, finished along the way) |
| 14 | Exe and Mac | incomplete — built; waiting for the owner's look (commit 6e1faee) |
| 15 | Full check | incomplete — Claude's part done (reported: 127 tests, tidy check, table check, security check on GitHub, speed walk 60 of 60 on this PC, exe starts, GitHub's Mac machine starts the Mac app); the rest is the owner's. Since then (2026-12-22, commit 16d7b69): 307 tests pass, and GitHub's web build and exe and Mac build both completed "success" (checked 2026-12-23) |

**Changes since 2026-12-05, to steps already built** (each written in
`DECISION_LOG.md`, Phase 3, with its playtest items): the game matched to the
approved video (B-02, 2026-12-05 and 06); the D-pad walks (2026-12-06); Claude's
full play, the 40 problems and five test rounds (2026-12-09 and 10); the owner's
controller, the full screen box and the log book (2026-12-18 and 20); puzzle time,
camera, walls, Gunas and Siddhashila (2026-12-18 and 19); the camera further back
(2026-12-20); the dungeon's cubes about 2/3 size, clearer lamps, bridges, a
smoother camera, fight bonuses and moves left (2026-12-22). The owner has been
testing the link since 2026-12-18 (*"The game is fine so far. I am still
testing"*, 2026-12-21) and has not yet said which steps are looked at, so no step
is marked done.

**Before step 0 can be done:**
- The owner switches GitHub Pages on once in the repository settings (DEC-074;
  `TECHNICAL_DESIGN.md` section 6.1). Done 2026-11-28 (owner: *"Done, switched
  on"*; `DECISION_LOG.md`).
- Step 0's check in the design says the link opens "on this PC **and on the
  Paathshala's board or laptop**". Claude cannot test on the laptop (DEC-083), so the
  owner opens it there.

### Build Gate items (closed only when every one is met or skipped by the owner)

| ID | Item | Status |
|---|---|---|
| B1 | Every build step 0 to 15 done, as defined above | incomplete |
| B2 | Each change reviewed before it is called done (Solo mode: Claude's self-review against the diff, written down) | incomplete |
| B3 | Every build-list point has its check written and traced to code and a test or playtest item (DEC-091, DEC-076) | incomplete |
| B4 | The test minimum met (DEC-076); every test passes in GitHub's build | incomplete — **met for the rules, reported** (127 tests on 2026-12-05; 307 at 16d7b69, 2026-12-22); GitHub's builds for 16d7b69 completed "success" (checked 2026-12-23). Owner to confirm the minimum is met |
| B5 | Lint and static checks clean | incomplete — the tidy check (DEC-113) reported clean on every file; it runs in every GitHub build, and the builds for 16d7b69 passed (checked 2026-12-23). Closes when the build ends with it still clean |
| B6 | No Critical or High problem open (bug levels, DEC-023) | incomplete |
| B7 | The design documents and `docs/PLAYTEST_CHECKLIST.md` updated with each change (`CLAUDE.md`: behaviour and text ship together) | incomplete — reported kept up with each change (the documents agent is writing `TECHNICAL_DESIGN.md` 9.9 now); not yet checked here |
| B8 | The Low look shown to the owner as a picture and approved before it ships (DEC-077 d; REQ-PERF-04) | incomplete — the Low picture is made; waiting for the owner's approval |

**How steps go now (DEC-116, 2026-12-05):** one after another without asking the
owner. Choices the documents leave open are Claude's, logged in `DECISION_LOG.md` as
"Claude's choice, owner to review". What only the owner can do (the board check, the
owner looking at each step, playtests, the Low look picture, teacher checks of new
Jain wording) stays open and is gathered for the end. A step is still **done** only
by the definition above, so steps can be built while earlier ones wait for the
owner.

**Count (2026-12-22): 0 of 16 steps done. All 16 are built and on the link;
none is done until the owner has looked (DEC-091). Step 0 also waits for the board
check. Build Gate: 0 of 8 items; B4 and B5 are met on Claude's side, waiting for the
owner or for the end. Findings open: none written (F-01, F-02 fixed). The slight lag
the owner felt on 2026-12-22: a likely cause fixed and a speed line added to the log
book (pull request #2, merged 2026-12-23, DEC-117); not yet seen on the owner's
screen (item 8 in "Open now").**

(Count of 2026-12-05, kept as history: the same, with 127 tests.)

## Phases 4 and 5 — not started

Not planned in detail until Phase 3 closes.

## Open questions

### Open now (as of 2026-12-22): everything waiting on the owner

One list. Tick a box when it is done, or say in writing that an item is skipped
(the skip goes in `DECISION_LOG.md`). Claude ticks nothing here. The web link is
`https://rahijaingithub.github.io/KarmaDungeon/`; add `?dev` for the build-step
pages, `?log` for the log book (F9 saves it).

**Play and check**

- [ ] 1. **Full run.** Play from the title page to the Hall of Fame on the web
      link. Where: the link. Why: release Definition of Done item 3; playtest
      item 113.
- [ ] 2. **Say which build steps you have looked at.** Steps 0 to 15 are built
      but none is done until you have looked (DEC-091). Where: the link and
      `?dev`; the steps are listed under Phase 3 above.
- [ ] 3. **Playtest checklist.** Tick, date and name the items in
      `docs/PLAYTEST_CHECKLIST.md` (1 to 252). Items 55 to 61 are ticked
      (2026-12-05). Items 234 to 252 cover the fixes of 2026-12-18 to 22.
- [ ] 4. **Windows exe.** Download `KarmaDungeon-Windows.zip` from the draft
      release on GitHub (Releases), unzip it and start `KarmaDungeon.exe`
      (Definition of Done item 2; playtest items 2 and 244). Use the draft
      `v2026.12.24-test`: it has the smaller cubes, the 2026-12-22 fixes and the
      lag fix.
- [ ] 5. **Credits line.** On the title page, check the words read exactly as
      playtest item 5 says (Definition of Done item 8).
- [ ] 6. **Sounds.** Listen to the music, sounds and the eight karma tunes and
      tick playtest item 92. Nobody has heard them yet.
- [ ] 7. **Load time.** In your own browser, time the first load (limit 20
      seconds) and a second load (limit 5 seconds) (DEC-088; watch W-01). Claude
      measured about 19 and 4.6 seconds on this PC on 2026-12-05, not over the
      internet.
- [ ] 8. **The lag (2026-12-22).** Fixed for the likely cause on 2026-12-23
      (DEC-117): the cube and camera now move on every picture. Play the link with
      `?log` for a few minutes, press F9 and send the page: its speed line shows
      whether any lag is left, and where.

- [ ] 8b. **The new look (2026-12-26, DEC-118 to DEC-120).** Look at the pictures and the film,
      listen to the new music, then say whether it may go on the link. It waits on the branch
      `claude/look-craft`. Playtest items 256 to 275.

- [ ] 8c. **The bhajan (2026-12-28, third set).** Recorded, and made as Indian classical, rock and rap
      (`saved_versions/6 The bhajan, three versions/`). You listen, and say which one goes
      in the game and where.
- [ ] 8d. **The heroic rap (2026-12-28).** `saved_versions/7 Heroic rap/`. You listen, approve or
      change the 16 draft rap lines, and record them over the beat-only track if you like them.
- [ ] 8e. **Two new songs (2026-12-29).** `saved_versions/7 Heroic rap/5 Heroic rap, real drums.mp3`
      and `saved_versions/8 EDM, one line/2 Moksha ke premi, EDM, own pitch.mp3`. You listen and say what
      still sounds wrong, with the time.
- [ ] 8f. **The two raps in the game (2026-12-30, DEC-121).** Number 10 (Indian band) is on the title page and
      number 9 (clean voice, short) on the winning page, in the new-look game on this laptop. You play it and say
      if they start, end and sound right. Before the new look goes on the link, you also say whether your voice may be public.

- [x] 8g. **The classical version (2026-12-30).** `saved_versions/9 Indian classical/`. Not chosen: you asked
      for a devotional version instead.
- [ ] 8h. **The devotional bhajan (2026-12-30).** `saved_versions/10 Devotional bhajan/`. Left as it is, on your word
      ("Leave it."). Two tries were made and both sounded off to you. Nothing to do unless you want it again.

**Approve or answer**

- [ ] 9. **Low look picture.** Approve it before a build that can step down to
      Low ships (Build Gate B8; DEC-077 d; REQ-PERF-04).
- [ ] 10. **Claude's on-screen words.** 62 labels with keys ending `_claude` in
      `game/data/text.json` (counted 2026-12-23). On 2026-12-22 you said *"words
      OK"* to the moves-left words (`quiz_left_claude`, `puzzle_left_claude`,
      `howto_left_claude`). The other 59, including the three fight-bonus lines,
      wait for your approval. Where: `text.json`; each is listed with where it
      shows in `DECISION_LOG.md`, Phase 3.
- [ ] 11. **Claude's choices.** The choices Claude made where the documents were
      silent (DEC-116), from step 1 to 2026-12-22: the entries in
      `DECISION_LOG.md`, Phase 3, marked "owner to review" or "Claude's
      choices", and the numbers with "claude" in their source in
      `game/data/tuning.json`.
- [ ] 12. **Siddhashila marks on the pages.** The small marks on the title, map
      and goal pages still draw the dot above the crescent, as the symbol. Keep
      it or take it off (Claude's note, `DECISION_LOG.md`, 2026-12-18, item 5).
- [ ] 13. **Teacher check of new Jain words, if you want one.** Claude's
      proposal, not approved (`CLAUDE.md`, north star); DEC-116 lists it among
      the things only you can do.

**At the Paathshala**

- [ ] 14. **Board check.** Open the link on the Paathshala board or its laptop
      and take a photo of the facts page. This closes step 0 (op_board,
      2026-12-05).

**On GitHub**

- [ ] 15. **Two-step sign-in and "Enforce HTTPS".** Turn them on for the GitHub
      account and the Pages link, if not on already (playtest item 112; design
      7.6).
- [ ] 16. **Publish the release.** On GitHub, Releases: check the draft
      `v2026.12.24-test` (made 2026-12-24 from the latest build), rename it if
      you like, then press Publish (DEC-104). The older draft `v2026.12.22-test`
      can be deleted.
- [ ] 17. **USB stick.** Copy `KarmaDungeon-Windows.zip` to a stick and unzip it
      on another PC (DEC-104; playtest item 102).

**After your own successful test (DEC-032)**

- [ ] 18. **Children's playtest.** Set the number of children, the place and the
      date, then watch the five lines in `docs/PLAYTEST_CHECKLIST.md`, "With
      children" (Definition of Done item 9; DEC-100).
- [ ] 19. **Stall volunteer.** Give the volunteer the link and see them start the
      game without you (Definition of Done item 10; DEC-033).

Set aside by the owner, not on this list: the 3D-glasses idea (*"Skip the
question. Lets focus back to current game"*, 2026-12-20).

Closed on 2026-12-23 (checked in the files): the three document fixes listed on
2026-12-05 as "Not for the owner". REQ-PLAT-11 no longer says "not yet seen";
`TECHNICAL_DESIGN.md` 7.1 notes that `-d` is left out (`bash tools/run_tests.sh`);
REQ-PLAT-12 and the design's Licences line now follow DEC-115.

Closed on 2026-12-05: Q46 (DEC-113), R-16 (DEC-114), op_licences (DEC-115).
Closed on 2026-11-28: Q44 (DEC-105), Q45 (DEC-112), Q41, Q42, Q43, Q38, Q39, Q40.
Earlier: Q36, Q37, Q26.

All other questions below are answered and kept as history.

### Batch 1 — needed to close Phase 1 (formal setup)

**Answered on the checklist, 2026-11-26** (`IDEATION.md`, entry "Added my approval as
nd comments"): Q1 (DEC-017), Q2 (DEC-021), Q3 (F4), Q4 (DEC-022), Q6 (DEC-023), Q7
(DEC-019), Q8 (skipped: F6/F7 bypassed), Q9 (DEC-024), Q10 (DEC-025). Q5: the
first-fight reason was answered *"Ignore it. I do not remember context anymore"*; the
date part is still open as Q5b. The questions below are kept as history.

**Answered in chat, 2026-11-27** (typed, not ticked on the checklist): Q5b — *"I
agree"* to "At the playtest with children" (DEC-028). Q19b — *"Stay Out."* (DEC-029).
**Batch 1 is closed.**

- **Q5b. Still open (blocks F12).** The other stop reasons approved on 2026-11-22
  still stand: teachers find the teaching cannot be shown truly in this form; test
  children find the fights confusing; the team cannot keep the game working after
  release. A stop reason needs a time when it is looked at. Choose one: (a) a date you
  give; (b) "at the Phase 4 playtest" (it matches your answer to R-02, "check at the
  playtest"); (c) skip F12, and the skip is logged.

- **Q1.** Do you approve the file layout (F2) and the working rules in `CLAUDE.md`
  (F13)? Tick yes, or name what to change.
- **Q2.** Who will get the web link: only children of your Paathshala classes, or any
  child who has the link?
- **Q3.** Have you watched children aged 5 to 10 play any of the samples, or Path to
  Moksha? What did you see?
- **Q4.** Is there anything you already know the first version will not have?
- **Q5.** The approved stop reasons include "if test children could not finish the
  first fight". Two readings: (a) the child could not get to the end of a fight, win or
  lose; (b) the child could not win it. You also said the player "is weak initially and
  expected to lose" (2026-11-15). Which did you mean? And by what date should children
  first play the game, so these reasons can be checked?
- **Q6.** Do you accept P-1 and P-2? How often do you want a status report?
- **Q7.** GitHub: what should the repository be called, and should it be public or
  private? (Answered: *"Karma_Dungeon"*, *"Public, like Path to Moksha"*. Created on
  2026-11-27 as "KarmaDungeon"; that name is used, DEC-027.)
- **Q8.** Do you want a problem statement and an outside read-back (F6, F7), or skip
  them? If you skip, the risk logged is that nobody outside the project has checked why
  the game is needed.
- **Q9.** How will you know a child has learned about the karmas from the game?
- **Q10.** Your answer to R-02 and R-03 in `docs/DECISION_LOG.md`.

### Batch 2 — needed before Phase 2 (technical design) can close

**All answered by 2026-11-27:** Q11 DEC-036; Q12 DEC-030, DEC-044; Q13/Q33 DEC-043
(Q36 follows from it); Q14 DEC-037; Q15 DEC-038; Q16 DEC-040; Q17 DEC-031; Q18
DEC-041; Q20 DEC-039; Q21 DEC-042; Q34 DEC-032; Q35 DEC-033. The questions as they
stood are kept as history below; the answer notes inside them are from the day.

- **Q11. Godot project structure:** which Godot 4 version, which folder the project
  lives in, GDScript or another language, and how tests run.
- **Q12. Hosting for the web version:** where the web link lives, and who keeps it
  running.
- **Q13. Browser saving:** a browser keeps saved data on the one device and browser it
  was played in (Claude's note in `DECISIONS_SUMMARY.md`, not decided). How should the
  profiles of 20 to 30 children, a run in progress and the Hall of Fame work, given
  play at both the Paathshala PC and home (DEC-004)? Since 2026-11-26 the link is
  for any child who has it (DEC-021); a Hall of Fame shared online would then show
  children's names to strangers. This is also the open point in Definition of Done item
  5.
- **Q14. Sound production:** who makes the files and plays the real instruments; who
  speaks the karma names and the kid-mode quiz, in what language and accent; recorded
  or computer voice; when each karma tune and spoken name plays (`SOUND_DRAFT.md`
  section 7).
- **Q15. Teacher check of the karma colours:** the colours were approved on
  2026-11-22, after the teacher check of 2026-11-19, so that check did not cover them.
  The colour proposal itself said "teachers should check" (`DRAFTS_ROUND2.md` part 2).
  Who checks, and by when?
- **Q16.** How the real game reaches look C ("not decided", `DECISIONS_SUMMARY.md`
  section 18).
- **Q17.** Windows exe only, or also macOS as Path to Moksha has? (Only "exe" was
  said.)
- **Q18.** Where the approved reference video is kept safe. It is 186 MB, which is too
  big for plain git, and today it exists only on this PC.
- **Q19.** `docs/reference_screenshots/` holds screenshots of other companies' games
  (Steam store pictures). Should they go into the GitHub repository? (Answered
  2026-11-26: *"Keep them out of GitHub"*, DEC-020. The whole folder is now in
  `.gitignore`.)
- **Q19b.** The same folder also holds your own two rusty-chain photos
  (`owner_rusty_iron_chain.jpg`, `owner_rusty_iron_chain_2.jpg`), which the Anchor look
  is based on. Leaving out the whole folder leaves them out too. Should your two photos
  go into GitHub? (Answered 2026-11-27: *"Stay Out."*, DEC-029.)
- **Answers of 2026-11-27 (typed in chat):** Q12: GitHub Pages, *"I accept."*
  (DEC-030; who keeps it running is not answered). Q17: *"Both version"*, Windows exe
  and Mac (DEC-031). Q34: *"None. Will happen after I test it myself successfully"*
  (DEC-032). Q35: *"Stall volunteer will get teh game link."* (DEC-033). Q13/Q33: the
  owner prefers progress that follows the child and one shared online Hall of Fame,
  and asked how following would work; the method is open (checklist td2_*,
  `DECISION_LOG.md` R-09). Later the same day: *"Game has no login or any such
  concept. When they start game, they will select their existing character."* and
  *"Yes, one shared list"* (DEC-034, DEC-035).
- **Checklist answers of 2026-11-27 (t3_*):** Q11 *"Use your suggestion"* (DEC-036).
  Q14 *"Computer-made sound for now"* (DEC-037). Q15 *"No check needed"* (DEC-038).
  Q20 *"No need"* (DEC-039). Q16 *"Use your suggestion"* (DEC-040). Q18 *"Leave it
  only on this PC"* (DEC-041). Q21 *"Yes, exactly this"* (DEC-042). Open: the online
  store, *"No Online account."*, clashes with DEC-034 and DEC-035 (`DECISION_LOG.md`
  conflict C-01); who keeps the link running is unclear. C-01 closed the same day:
  *"No online account."* (DEC-043: saving and Hall of Fame on each computer).
- **Q33.** Definition of Done item 5, "each child's progress is kept": on the same
  device only, or also between the Paathshala PC and home? (Same as Q13.)
- **Q34.** Definition of Done item 9: how many children playtest, and where?
- **Q35.** Definition of Done item 10: what does the stall volunteer get: the link, the
  exe, written steps?
- **Q20.** Should a teacher or community elder see the fights before the look is fixed?
  (Claude's suggestion of 2026-11-23, not answered.)
- **Q21.** Confirm the exact "Developed by" line (DEC-010).

### Batch 3 — game rules still open, needed before that part is built

**Answered on the checklist, 2026-11-27** (DEC-045 to DEC-054, `CANONICAL_JOURNAL.md`
§7), all but Q26, which is Claude's job. The point left open inside Q27 (which of Dash
and Jelly the Quiet Pad gives) was settled the same day: Room 4 has two ways, Quiet Pad
gives Jelly, Clear Lane gives Dash (DEC-055, DEC-056). The questions as they stood:

- **Q22.** Pre-fight pop-up: what is used when time runs out and there is no full
  last-fight line-up (`COMBAT_DRAFT.md` §7.1).
- **Q23.** Does time in the pre-fight pop-up count on the combat clock (§7.2)?
- **Q24.** Can a defeated karma be fought again in the same run (§7.4)?
- **Q25.** Can a move lost after a lost fight be won back in its room (§7.5)?
- **Q26 (done 2026-11-27, `tools/fight_sim/`, `DECISION_LOG.md` R-11).** The fight simulation has not been re-run for the approved room table
  (§7.6).
- **Q27.** Quiet Pad: does one solve give both Dash and Jelly? (Owner answered "Yes" on
  2026-11-23; Claude's reading of it, not confirmed. `PUZZLE_QUIZ_DRAFT.md` §7.1.)
- **Q28.** Does the kid-mode quiz get a hint (§7.2)?
- **Q29.** Does a two-move puzzle score 50 once, or 50 for each move (§7.3)?
- **Q30.** Map dimming: does a move already held on entering count as won for that dot
  room (§7.4)?
- **Q31.** Does the starting moves screen offer only the six basic moves?
  (`DECISIONS_SUMMARY.md`, "not yet decided" list.)
- **Q32.** Your words on Bheel se Mahavir for the link to the earlier games.
