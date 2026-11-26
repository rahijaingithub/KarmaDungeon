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

## Phase 1 — Formal setup (current)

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
| F12 | When the project would stop, with a date | incomplete | Owner, 2026-11-26 (fs_firstfight): *"Ignore it. I do not remember context anymore"*. Claude's reading, not confirmed: the "could not finish the first fight" reason is dropped. The other stop reasons approved on 2026-11-22 still stand and still have no date or check point. Q5b |
| F13 | Working rules (`CLAUDE.md`) approved | complete | Owner, 2026-11-26 (fs_rules): *Approved* (DEC-017) |
| F14 | How serious a bug is, and how often status is reported | complete | Owner, 2026-11-26: P-1 *Approved* (fs_bugs); status *"At the end of every session"* (fs_status). DEC-023 |
| F15 | What happens when two things disagree (Solo mode) | complete | Owner, 2026-11-26 (fs_disagree): P-2 *Approved* (DEC-023) |
| F16 | Decision log and RAID register started | complete | `docs/DECISION_LOG.md`, written 2026-11-26 |
| F17 | Charter v1.0 issued | incomplete | Needs F2 to F15 complete or bypassed: F12 is still open. Charter is v0.2 |
| F18 | Working rules installed where every session reads them | complete | `CLAUDE.md` at the project root, approved 2026-11-26 (DEC-017) |
| F19 | Git repository and GitHub (DEC-014) | incomplete | First commit made on this PC on 2026-11-26 (`git log`: edcc33b). Name *"Karma_Dungeon"*, *"Public, like Path to Moksha"* (DEC-019); other games' screenshots kept out (DEC-020, `.gitignore`). No GitHub remote yet: the owner creates the empty public repository Karma_Dungeon under the Path to Moksha account, then the first push |
| F20 | `.gitignore` and `README.md` brought up to date | complete | Both rewritten 2026-11-26 |

**Count (2026-11-26, after the owner's answers): 14 complete, 1 n/a, 2 bypassed,
3 incomplete (F12, F17, F19), out of 20. 0 retroactive.**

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

## Phases 2 to 5 — not started

Not planned in detail until Phase 1 closes. When Phase 2 opens, its first task is to
turn `DECISIONS_SUMMARY.md` into a numbered build list where every item has a source
date and a way to test it.

## Open questions

### Batch 1 — needed to close Phase 1 (formal setup)

**Answered on the checklist, 2026-11-26** (`IDEATION.md`, entry "Added my approval as
nd comments"): Q1 (DEC-017), Q2 (DEC-021), Q3 (F4), Q4 (DEC-022), Q6 (DEC-023), Q7
(DEC-019), Q8 (skipped: F6/F7 bypassed), Q9 (DEC-024), Q10 (DEC-025). Q5: the
first-fight reason was answered *"Ignore it. I do not remember context anymore"*; the
date part is still open as Q5b. The questions below are kept as history.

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
  private? (Answered: *"Karma_Dungeon"*, *"Public, like Path to Moksha"*.)
- **Q8.** Do you want a problem statement and an outside read-back (F6, F7), or skip
  them? If you skip, the risk logged is that nobody outside the project has checked why
  the game is needed.
- **Q9.** How will you know a child has learned about the karmas from the game?
- **Q10.** Your answer to R-02 and R-03 in `docs/DECISION_LOG.md`.

### Batch 2 — needed before Phase 2 (technical design) can close

Not decided by the owner:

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
  go into GitHub?
- **Q33.** Definition of Done item 5, "each child's progress is kept": on the same
  device only, or also between the Paathshala PC and home? (Same as Q13.)
- **Q34.** Definition of Done item 9: how many children playtest, and where?
- **Q35.** Definition of Done item 10: what does the stall volunteer get: the link, the
  exe, written steps?
- **Q20.** Should a teacher or community elder see the fights before the look is fixed?
  (Claude's suggestion of 2026-11-23, not answered.)
- **Q21.** Confirm the exact "Developed by" line (DEC-010).

### Batch 3 — game rules still open, needed before that part is built

From the design documents; none is decided:

- **Q22.** Pre-fight pop-up: what is used when time runs out and there is no full
  last-fight line-up (`COMBAT_DRAFT.md` §7.1).
- **Q23.** Does time in the pre-fight pop-up count on the combat clock (§7.2)?
- **Q24.** Can a defeated karma be fought again in the same run (§7.4)?
- **Q25.** Can a move lost after a lost fight be won back in its room (§7.5)?
- **Q26.** The fight simulation has not been re-run for the approved room table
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
