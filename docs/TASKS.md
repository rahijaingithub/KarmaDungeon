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

**Where it stands (2026-11-27).** The owner has answered the Phase 2 questions
(DEC-030 to DEC-068). An answer settles what to do; it is not the same as a written
design or build list that the owner has approved. A build list draft exists
(`docs/REQUIREMENTS.md`, "Draft, not approved", being rewritten). No technical design
is written yet. Below, **complete** means the item's own question is settled with
evidence; items that need a written document stay **incomplete** until it is written
and approved.

| ID | Item | Status | What closes it |
|---|---|---|---|
| R1 | Numbered build list made from `DECISIONS_SUMMARY.md`: every item has an ID, its source date, and how it is checked | incomplete | **Drafted, not approved:** `docs/REQUIREMENTS.md` (201 items, "Draft, not approved", 2026-11-27), being rewritten for DEC-055 to DEC-068. Closes when the owner approves it |
| R2 | Every build-list item traces to a decision in `CANONICAL_JOURNAL.md` or `DECISIONS_SUMMARY.md` | incomplete | Part of the same draft; not checked or approved |
| R3 | Open points inside the release Definition of Done answered (items 5, 9, 10) | complete | **Answered by the owner** 2026-11-27: item 5 DEC-043, item 9 DEC-032, item 10 DEC-033 (`CANONICAL_JOURNAL.md` §6). The new Mac point is under R6 (Q37) |
| R4 | What counts as pass or fail at the playtest is written **before** the playtest, for R-02 and the three stop reasons (DEC-028) | incomplete | Not written. The playtest has no date (DEC-032) |
| R5 | Game rules still open answered, or put off with a named risk | incomplete | **Answered by the owner:** Q22 to Q25 and Q27 to Q32 (DEC-045 to DEC-056). Not done: Q26, re-running the fight simulation for the approved room table (Claude's task) |
| R6 | No two approved rules clash | incomplete | C-01 closed (DEC-043). Still open: Q36 (Hall of Fame by hand, asked after DEC-043); Q37 (Mac not in the Definition of Done wording); the clash list in the build list draft is being rewritten |
| D1 | Godot project structure: version, folder, language, how tests run | complete | **Answered by the owner:** DEC-036 (newest stable Godot 4 on the day the build starts, folder "game", GDScript, GUT) |
| D2 | Where the web version is hosted, and who keeps it running | complete | **Answered by the owner:** DEC-030 (GitHub Pages), DEC-044 (the owner keeps it running) |
| D3 | How saving works on the web and in the exe (profiles, run in progress, Hall of Fame) | incomplete | **Answered in part by the owner:** per computer, nothing online (DEC-043); saves after every room, fight and bridge (DEC-065); names (DEC-064); Hall of Fame order (DEC-062). Open: Q36. Not written: how saving is built |
| D4 | Plan for making the music and voices | incomplete | **Answered by the owner:** computer-made sound for now (DEC-037). Not written: how the computer-made music, sounds and spoken words are made |
| D5 | Content checks: teacher check of the karma colours; teacher or elder look at the fights | n/a (owner: *"No check needed"*, DEC-038; *"No need"*, DEC-039) | Assumptions A-06 and A-07 go untested before release |
| D6 | How the real game reaches look C | complete | **Answered by the owner:** DEC-040 (lights and materials; checked side by side with the approved video). The side-by-side check itself happens in Phase 3 |
| D7 | Which programs are made (Windows exe; Mac or not) | incomplete | **Answered by the owner:** web, Windows exe and Mac (DEC-031). Not decided: how the Mac version is made and tested from a Windows PC |
| D8 | Where the approved reference video is kept safe | complete | **Answered by the owner:** *"Leave it only on this PC"* (DEC-041); risk R-10 accepted |
| D9 | Credits line confirmed | complete | **Answered by the owner:** DEC-042 |
| D10 | How the game is built inside Godot (scenes, data, saving) written and approved | incomplete | Not written |
| D11 | Test approach and minimum test coverage approved; security check for a public web link named | incomplete | Test tool chosen (GUT, DEC-036). Not written: coverage minimum, security check |
| D12 | Speed target on the Paathshala PC and in a browser, with the web version tested first (DEC-025) | incomplete | Not written. The PC and browser are not established |
| D13 | Every build-list item traced to a part of the design | incomplete | Needs R1 and D10 |
| D14 | Design risks logged; no open conflicts | incomplete | No conflict is open today (C-01 closed). Closes when the design is written and its risks logged |

**Count (2026-11-27): 6 complete (R3, D1, D2, D6, D8, D9), 1 n/a (D5), 13 incomplete,
out of 20. Requirements Gate: 1 of 6 complete. Design Gate: 5 of 14 complete, 1 n/a.
No item is complete because a document was written and approved; every complete item
is an owner answer.**

## Phases 3 to 5 — not started

Not planned in detail until Phase 2 closes.

## Open questions

### Open now (2026-11-27)

For the owner:

- **Q36.** After choosing "No online account." you asked: *"Since game is hosted on
  github, can't github save the hall of fame?"* The game can read a Hall of Fame file
  from GitHub, but cannot write to it by itself. Choose: (a) each computer keeps its
  own Hall of Fame (today's rule, DEC-043); (b) a shared Hall of Fame file that you
  update by hand.
- **Q37.** The Mac version (DEC-031) came after the agreed Definition of Done, which
  says only "the exe runs". Add "the Mac version runs"? Yes / no. **Answered
  2026-11-27:** *"Yes, add "the Mac version runs"."* (DEC-069).
- **Q38.** How the Mac version is made and tested, since the game is built on a
  Windows PC (Design Gate D7). Claude to set out choices first; not yet asked.

Not for the owner:

- **Q26.** Re-run the fight simulation for the approved room table (Claude's task).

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
