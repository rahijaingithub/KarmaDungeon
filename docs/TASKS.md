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
| F2 | Which files hold the charter, checklist and log | incomplete | Claude's proposal: charter `docs/CANONICAL_JOURNAL.md`, checklist this file, log `docs/DECISION_LOG.md`; `IDEATION.md` and `DECISIONS_SUMMARY.md` kept as they are. Closes on the owner's tick (Q1) |
| F3 | Audience: who gets the game | incomplete | Q2 |
| F4 | First-hand evidence check | incomplete | Known: no child has played any part of the game (`COMBAT_DRAFT.md` status block). Q3 |
| F5 | Owner's words kept apart from Claude's readings | complete | `IDEATION.md` header and its labelling of every entry |
| F6 | Problem statement (who, when, how often, what they do now, what it costs), written with no game words in it | incomplete | None exists. The approved "six basic questions" (`DRAFTS_ROUND2.md` part 6) describe the game, not the problem. Q8 |
| F7 | Someone outside the project reads the problem statement and says it back | incomplete | Needs F6. Q8 |
| F8 | Goal and how success is measured | incomplete | Goal: charter section 1. Measure: Q9 |
| F9 | In scope and out of scope | incomplete | In scope: DEC-015. Out of scope: Q4 |
| F10 | List of assumptions, with which ones the project rests on | complete | `docs/DECISION_LOG.md`, RAID register, A-01 to A-09 |
| F11 | Strongest case against the project, and most likely way it fails | incomplete | Written in `docs/DECISION_LOG.md` (R-02, R-03). Closes on the owner's answer to each (Q10) |
| F12 | When the project would stop, with a date | incomplete | The reasons were approved on 2026-11-22 (`DRAFTS_ROUND2.md` part 6, point 6). No date. Q5 |
| F13 | Working rules (`CLAUDE.md`) approved | incomplete | Written 2026-11-26 as a proposal. Q1 |
| F14 | How serious a bug is, and how often status is reported | incomplete | Proposal P-1 below; Q6 |
| F15 | What happens when two things disagree (Solo mode) | incomplete | Proposal P-2 below; Q6 |
| F16 | Decision log and RAID register started | complete | `docs/DECISION_LOG.md`, written 2026-11-26 |
| F17 | Charter v1.0 issued | incomplete | Needs F2 to F15 complete or bypassed |
| F18 | Working rules installed where every session reads them | incomplete | `CLAUDE.md` written 2026-11-26; counts once F13 is approved. Until then the rules are advice only |
| F19 | Git repository and GitHub (DEC-014) | incomplete | First commit made on this PC on 2026-11-26 (`git log`: edcc33b). No GitHub remote yet: needs the name and public/private answer (Q7), and the screenshots answer (Q19) before the first push |
| F20 | `.gitignore` and `README.md` brought up to date | complete | Both rewritten 2026-11-26 |

**Count: 5 of 20 complete. 0 retroactive. 0 bypassed.**

Any `incomplete` item can be skipped if the owner says so in writing, naming the item.
The skip and its risk are then written in `docs/DECISION_LOG.md`.

### Proposals for F14 and F15 (Claude's, not approved)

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
  private?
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
  play at both the Paathshala PC and home (DEC-004)?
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
  (Steam store pictures). Should they go into the GitHub repository?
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
