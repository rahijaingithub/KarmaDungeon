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

## Phase 2 — Requirements and technical design (current, opened 2026-11-27)

Two gates, in order: the **Requirements Gate** (R items), then the **Design Gate**
(D items). No Godot code until both close.

**Where it stands (2026-11-28, after the follow-up answers DEC-082 to DEC-092).** The owner has approved the build list (DEC-081, DEC-092) and
answered all the technical design questions (DEC-072 to DEC-080, DEC-082 to DEC-091).
The technical design `docs/TECHNICAL_DESIGN.md` is a draft, not approved.
**Requirements Gate: not passed** (2 complete, 1 bypassed in part, of 6). **Design Gate: not passed** (5 of 14, 1 n/a). Below,
**complete** means the item's own condition is met, with evidence. An owner answer
that settles part of an item does not make the item complete; the "What closes it"
column says what is still missing.

| ID | Item | Status | What closes it |
|---|---|---|---|
| R1 | Numbered build list made from `DECISIONS_SUMMARY.md`: every item has an ID, its source date, and how it is checked | bypassed (the check part only) | **Approved by the owner** (DEC-081; the eleven new points DEC-092): `docs/REQUIREMENTS.md`, 227 items, each with an ID. The check part is deferred by the owner: *"Write checks step by step"* (DEC-091): each check is written in the build step that makes the point, before that step is called done. Logged in `DECISION_LOG.md`, bypass log |
| R2 | Every build-list item traces to a decision in `CANONICAL_JOURNAL.md` or `DECISIONS_SUMMARY.md` | complete | 227 items (counted 2026-11-28, commit d1c4de9): 222 have their own "Source:" line; REQ-PERF-01 to -05 share the group source above them (DEC-077). Approved (DEC-081, DEC-092) |
| R3 | Open points inside the release Definition of Done answered (items 5, 9, 10) | complete | Item 5 DEC-043, item 9 DEC-032, item 10 DEC-033; the Mac line added by DEC-069 (`CANONICAL_JOURNAL.md` §6) |
| R4 | What counts as pass or fail at the playtest is written **before** the playtest, for R-02 and the three stop reasons (DEC-028) | incomplete | Not written. The playtest has no date (DEC-032) |
| R5 | Game rules still open answered, or put off with a named risk | incomplete | Answered: Q22 to Q32 (DEC-045 to DEC-056); Q26 done (simulation reported 2026-11-27, `IDEATION.md`; owner kept the room table, DEC-071); mid-fight quit (DEC-080). **Still undecided** in the approved build list, Part 4: G-23 (a starting move and its points), G-09 (words on screen), G-10 (kid-mode language outside the quiz), G-11 (when the karma tunes play; speech itself settled by DEC-075), G-13 (each Guna's look), G-17 (quiz wording approval), G-18 (web and exe on one computer: shared characters or not) |
| R6 | No two approved rules clash | incomplete | **Open:** conflict C-04 (`DECISION_LOG.md`): Definition of Done 2b "The Mac version runs" (DEC-069) against "Ship it untested, as a written risk" (DEC-085). Closed: C-01 (DEC-043, DEC-078), clash C-2 (DEC-090, *"Newer rules win"*), Q37 (DEC-069). Note: REQ-PERF-03 names an Auto / Low / High setting, which DEC-089 removes; read as DEC-089 winning (Claude's reading, not confirmed) |
| D1 | Godot project structure: version, folder, language, how tests run | complete | DEC-036, refined by DEC-082 (the newest stable Godot 4 that GUT supports on the day the build starts). Q39 closed |
| D2 | Where the web version is hosted, and who keeps it running | complete | DEC-030, DEC-044; publishing by GitHub Actions (DEC-074) |
| D3 | How saving works on the web and in the exe (profiles, run in progress, Hall of Fame) | incomplete | Owner answers: DEC-043, DEC-062, DEC-064, DEC-065, DEC-078, DEC-080, DEC-084 (one browser at the Paathshala, risk accepted), DEC-087. How it is built: in the design draft, not approved. Open: G-18 |
| D4 | Plan for making the music and voices | incomplete | Owner answers: computer-made sound for now (DEC-037); no speech in the first version (DEC-075). Plan: in the design draft, not approved. Open: G-11 (when tunes play) |
| D5 | Content checks: teacher check of the karma colours; teacher or elder look at the fights | n/a (owner: *"No check needed"*, DEC-038; *"No need"*, DEC-039) | Assumptions A-06 and A-07 go untested before release |
| D6 | How the real game reaches look C | complete | DEC-040. The side-by-side check happens in Phase 3. A Low look (DEC-077 d) needs its own approval later |
| D7 | Which programs are made (Windows exe; Mac or not) | incomplete | Owner answers: web, Windows exe and Mac (DEC-031); a Mac download plus the web link (DEC-073); the Mac download ships untested (DEC-085, R-11 accepted). Open: conflict C-04 with Definition of Done 2b |
| D8 | Where the approved reference video is kept safe | complete | DEC-041; risk R-10 accepted |
| D9 | Credits line confirmed | complete | DEC-042 |
| D10 | How the game is built inside Godot (scenes, data, saving) written and approved | incomplete | Written as a draft (`docs/TECHNICAL_DESIGN.md`, "Draft, not approved"). Closes when the owner approves it |
| D11 | Test approach and minimum test coverage approved; security check for a public web link named | incomplete | Test minimum approved (DEC-076). Security check: in the design draft (§7.6), not approved |
| D12 | Speed target on the Paathshala PC and in a browser, with the web version tested first (DEC-025) | incomplete | Target set by Claude under the owner's delegation (DEC-077); no quality setting (DEC-089); load times approved (DEC-088). **Not met:** no second PC to measure on (DEC-083: *"You can not test on it"*; risk R-12) |
| D13 | Every build-list item traced to a part of the design | incomplete | Needs D10 approved |
| D14 | Design risks logged; no open conflicts | incomplete | Risks logged up to R-11. Closes with D10 approved and C-2 closed |

**Count (2026-11-28, after DEC-082 to DEC-092): 7 complete (R2, R3, D1, D2, D6, D8,
D9), 1 bypassed in part (R1), 1 n/a (D5), 11 incomplete, out of 20.**

**Requirements Gate (rerun 2026-11-28): not passed.** R1 bypassed (check part, by
the owner), R2 complete, R3 complete; R4, R5, R6 incomplete. What blocks it:
1. R4: the playtest pass/fail is not written and approved (DEC-028, R-02).
2. R5: gaps still undecided in the build list: G-09 (words on screen), G-10
   (kid-mode language outside the quiz), G-11 (when the karma tunes play), G-13
   (each Guna's look), G-17 (quiz wording approval), G-18 (web and exe on one
   computer), G-23 (a starting move and its points).
3. R6: conflict C-04 (Definition of Done 2b against the untested Mac download).
Drafts for 1 and 2 are being written in `docs/DRAFTS_ROUND5.md`; they are not
approved and are not counted.

Design Gate items are not counted as passed: the technical design is a draft the
owner has not approved, and the Design Gate comes after the Requirements Gate.

## Phases 3 to 5 — not started

Not planned in detail until Phase 2 closes.

## Open questions

### Open now (2026-11-28, after the follow-up answers)

For the owner:

- **Q41.** The open gaps in the build list (R5: G-09, G-10, G-11, G-13, G-17, G-18,
  G-23) and the playtest pass/fail (R4). Drafts are being prepared for approval.
- **Q42.** Conflict C-04: how is Definition of Done 2b, "The Mac version runs", met
  when the Mac download ships untested? Options in `DECISION_LOG.md`, Conflicts.
- **Q43.** Risk R-12: name a second PC for the speed check, or accept measuring on
  this PC only.

Closed on 2026-11-28: Q38 (DEC-085: ship untested), Q39 (DEC-082), Q40 (DEC-083: the
laptop cannot be used; its details stay unknown). Earlier: Q36 (DEC-078), Q37
(DEC-069), Q26 (simulation done, 2026-11-27).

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
