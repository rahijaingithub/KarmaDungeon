# Decision Log

Why things are the way they are in *Karma Dungeon*. Append only: new entries go at the
end of their section, old entries are never edited or deleted. A changed decision gets
a new entry that names the one it replaces.

Every entry names who decided and the date. The owner's own words are in
`docs/IDEATION.md`; this log points to them and does not repeat the game design, which
is listed by topic in `docs/DECISIONS_SUMMARY.md`.

## Phase 0: Ideation and game design (2026-11-15 to 2026-11-26)

* **Record:** Every owner decision from this phase is in `IDEATION.md` (owner's exact
  words, dated) and `DECISIONS_SUMMARY.md` (by topic). The phase closed when the owner
  approved the final check before coding on 2026-11-26 (`DECISIONS_SUMMARY.md` §18).
  * *Why it is not copied here:* two copies of the same decisions would drift apart.

## Phase 1: Formal setup (2026-11-26)

* **Decision (owner, 2026-11-26):** Start formal setup in the Path to Moksha style,
  with GitHub and version control (DEC-014 in `CANONICAL_JOURNAL.md`).
  * *Replaces:* the checklist answers of 2026-11-22, formal setup "After all approvals"
    and save in git "Not yet". The final check was approved the same day, so "after all
    approvals" has been met.
* **Proposal (Claude, 2026-11-26, not approved):** File roles. Charter:
  `docs/CANONICAL_JOURNAL.md`. Checklist and open questions: `docs/TASKS.md` (in the
  place of Path to Moksha's `V2_TASKS.md`; this game has no version 1). Log: this
  file. Release test: `docs/PLAYTEST_CHECKLIST.md`. Working rules: `CLAUDE.md`.
  `IDEATION.md` and `DECISIONS_SUMMARY.md` stay the source of truth as they are.
  * *Why:* the owner asked for the Path to Moksha layout (2026-11-15, 2026-11-26) and
    those are its files. No second set of design files was made.
* **Proposal (Claude, 2026-11-26, not approved):** `.gitignore` keeps out the Godot 4
  cache (`.godot/`), build output (web and exe), every video (`*.mp4` and similar) and
  recorded frame folders.
  * *Why:* `prototypes/` is 1.2 GB, of which about 1,135 MB is `.mp4` video and about
    36 MB is everything else (measured 2026-11-26). The approved reference video alone
    is 186 MB. The pictures, sample pages and helper scripts stay in git.
* **Written (Claude, 2026-11-26):** `CLAUDE.md` working rules, as a proposal for the
  owner to approve (checklist F13). Until approved, the rules are advice only.
* **Correction (Claude, 2026-11-26):** `DECISIONS_SUMMARY.md` section 1 still read
  "Save in git: Not yet" with nothing after it. One line was added there for the
  2026-11-26 decision, and its status line now says 2026-11-26.

## RAID register (Risks, Assumptions, Issues, Dependencies)

All raised by Claude on 2026-11-26 unless marked. Owner: the owner (Solo mode).
Status OPEN unless marked.

### Assumptions (Y = the project rests on it)

| ID | Assumption | Rests on it | How it gets tested |
|---|---|---|---|
| A-01 | Children aged 5 to 10 can understand and play blind, turn-based fights with 4 moves | Y | Children play a build (playtest) |
| A-02 | A 3 to 5 minute sitting (owner, 2026-11-16) is enough to make progress, with saving | Y | Time children in a playtest |
| A-03 | The Godot 4 web version runs well enough on the Paathshala PC and home PCs in look C | Y | An early web build on the real Paathshala PC. Which PC and browser: not established |
| A-04 | Browser saving can do what DEC-011 needs (20 to 30 profiles, run in progress, Hall of Fame) | Y | Answer Q13, then test in the browser |
| A-05 | Look C can be made from code in Godot (DEC-008) | Y | A Godot look sample set beside the reference video |
| A-06 | The Jain content is correct. "Teacher check passed" (2026-11-19) is read by Claude, not confirmed, as covering quiz wording, headgear and pairings; it came before the karma colours were approved (2026-11-22) | Y | Teacher check (Q15) |
| A-07 | The community accepts the player's cube acting against karma cubes (owner's own question, 2026-11-23) | Y | Teacher or elder check (Q20) |
| A-08 | The game's numbers (scores, swing, fight balance) suit children. They were chosen by Claude, accepted by the owner, and checked only by simulation | N (can be tuned) | Playtest |
| A-09 | The stall volunteer can start and run the game without the owner | Y | Hand-over test before release |

### Risks

| ID | Risk | Impact | Likelihood | Plan |
|---|---|---|---|---|
| R-01 | The whole design was approved before any child played it, so the build rests on A-01, A-02 and A-08 | High | not established | Playtest early; keep numbers in data so they can change |
| R-02 | **Strongest case against building it:** for a 5 year old, 14 moves, blind fights, 12 swinging bridges and the Kevalgyan order rule may be too much to follow in 3 to 5 minute sittings | High | not established | Owner's answer needed (Q10) |
| R-03 | **Most likely way it fails:** the web version, which is a must (DEC-006), meets its limits late (speed on school PCs, saving per device) after the look has been built for the exe | High | not established | Build and test a web version first in Phase 3. Owner's answer needed (Q10) |
| R-04 | The approved reference video exists only on this PC; it is too large for plain git | Medium | not established | Q18 |
| R-05 | Screenshots of other companies' games in `docs/reference_screenshots/` would be published if the repository is public | Medium | not established | Q19 before the first push |

### Issues

| ID | Issue | Status |
|---|---|---|
| I-01 | Some older text still says "not approved" for points the owner approved on 2026-11-26: `COMBAT_DRAFT.md` §7.7 and §12 (fight camera, look), `PUZZLE_QUIZ_DRAFT.md` §7.5 and §7.6, and the "not yet decided" list in `DECISIONS_SUMMARY.md` (look, fight camera, cube colours). `DECISIONS_SUMMARY.md` §18 says it is the later word, so nothing is wrong to build from. Left unedited | OPEN |
| I-02 | The stop reasons approved on 2026-11-22 have no date (Q5) | OPEN |

### Dependencies

| ID | Dependency | Status |
|---|---|---|
| D-01 | Godot 4 (free download) installed on the owner's PC; version not chosen (Q11) | OPEN |
| D-02 | A GitHub account and repository (Q7). The owner's Path to Moksha repository is on GitHub | OPEN |
| D-03 | Teachers for the content checks (Q15, Q20) | OPEN |
| D-04 | Whoever records the music and voices (Q14) | OPEN |

## Conflicts

None open.

## Skipped checklist items (bypass log)

None.

## Changes to the working rules

None.
