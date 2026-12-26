# Karma Dungeon — Project Constitution

**Approved by the owner on 2026-11-26** (checklist fs_rules; `docs/CANONICAL_JOURNAL.md`
DEC-017).

This file is loaded into every Claude Code session. It is the lasting memory of the
project: north star, where we are, working rules and quality gates. Keep it under ~150
lines. Detail lives in `docs/` (map at the bottom).

## What this is
A 3D dungeon game that teaches children about the eight karmas (owner, 2026-11-15), for
children aged 5 to 10 (owner, 2026-11-23), played on a Paathshala PC and at home or in
class (owner, 2026-11-25). Built in **Godot 4** (owner, 2026-11-23) as a **web version**
and a **Windows exe** from the same project (owner, 2026-11-25), plus a **Mac version**
(owner, 2026-11-27, DEC-031). The player is a cute
cube that wins moves in quiz and puzzle rooms, defeats the eight karmas in turn-based
fights to free the eight Gunas, attains Moksha and rises to Siddhashila.

## North star (never trade this away)
- **Soft, cute and adventurous, never gloomy, scary or violent** (owner, 2026-11-15).
  Karma cubes fall away like dust; they do not wince (owner, 2026-11-23).
- **The game teaches about the eight karmas** (owner, 2026-11-15). Teachers checked the
  content before (2026-11-17, 2026-11-19). Claude's proposal, not approved: every new
  Jain content change goes to a teacher before it is final.
- **All artwork is made from code**, never supplied by the owner (owner, 2026-11-17).
- **The web version is a must** (owner, 2026-11-25): a child plays from a link with
  nothing to install.
- **The design of record is `docs/DECISIONS_SUMMARY.md`**, with section 18 as the
  latest word. The owner's exact words in `docs/IDEATION.md` win over every other file.
  The approved video `prototypes/karma_dungeon_full_gameplay_v2.mp4` is the
  reference for look and feel; where it differs, newer rules win (DEC-090).

## Where we are (as of 2026-12-26)
- Phases 0 to 2 are complete. Phase 2 closed 2026-11-28 (DEC-112, "Approved, start
  building"): `docs/REQUIREMENTS.md` (242 items) and `docs/TECHNICAL_DESIGN.md`.
- **Phase 3, build, is open.** All 16 steps (0 to 15) are built and on the link,
  none yet done: each waits for the owner's look (DEC-091); step 0 also waits for
  the Paathshala board check. Since 2026-12-05: matched to the approved video;
  Claude's full play and five test rounds (2026-12-09 and 10); the owner's own
  testing of the link, and fixes (2026-12-18 to 22). 307 tests pass (16d7b69).
- Draft release `v2026.12.24-test` made on the owner's "make a fresh draft
  release with the latest build" (2026-12-24), not published. The older draft
  `v2026.12.22-test` (16083d6) is left for the owner to delete or keep.
- The two quality passes on the look (owner, 2026-12-26; DEC-118, DEC-119), the sky
  without a sun and the new music (DEC-120) are on the
  branch `claude/look-craft`, not merged and not on the link; 339 tests pass there.
- The slight lag the owner felt (2026-12-22): likely cause fixed and a speed line
  added to the log book (`?log`), merged 2026-12-23 (DEC-117); not yet seen on the
  owner's screen. Everything waiting on the owner is one tick-box list
  in `docs/TASKS.md`, "Open now".
- The web link is for any child who has it, on GitHub Pages, kept running by the
  owner (DEC-021, DEC-030, DEC-044, DEC-074); the Paathshala plays by it (DEC-072).
  No speech (DEC-075). The Mac download ships untested (DEC-085, DEC-093). Speed
  is measured on this PC only (DEC-094). `prototypes/` is never edited.

## Phase gate
- Work belongs to one phase (`docs/CANONICAL_JOURNAL.md` section 4). Do not start,
  draft or plan in detail a later phase until the current phase's checklist is
  complete, or the owner has said in writing to skip a named item. Write every skip in
  `docs/DECISION_LOG.md`.
- Phase 2 (technical design) closed on 2026-11-28 (DEC-112), so Godot code may now
  be written, step by step.

## Start of every session
1. Read `docs/TASKS.md` for the current phase and open items.
2. Read the parts of `docs/DECISIONS_SUMMARY.md` and `docs/IDEATION.md` the task
   touches. Never answer about this project from memory.
3. Check `git status` before changing files.

## Working process — for any non-trivial task
Ground → Analyze → Evaluate → Refine → Verify → Final.
1. **Ground.** Read the actual file or run the actual command before reasoning.
2. **Analyze.** Name the faulty assumptions in the request, the owner's and your own.
3. **Evaluate.** Critique your own plan. What would make it wrong?
4. **Refine.** Propose the better approach the critique points to.
5. **Verify.** Say how the result is checked outside your own reasoning: a test that
   runs, a command with an exit code, a playtest item. Anything without one is an
   **assumption**, not a conclusion.
6. **Final.** Deliver.
Skip the ceremony for typo fixes and one-line changes.

## Standing rules for Claude
- **Ask before executing or writing anything the owner has not approved.** A question
  is a question: answer it, do not start building.
- **Owner's words and Claude's readings are kept apart.** Record the owner's words
  exactly, with the date, in `docs/IDEATION.md`. Mark every reading "Claude's reading,
  not confirmed" and every suggestion "Claude's proposal, not approved".
- **Never invent a number, name, date or rule.** If it is not in the documents, ask.
- **Approvals are given on a tick-box checklist**, not by typing (owner, 2026-11-22).
- **Plain language.** The owner reads on a phone: short lines, no jargon.
- **A change to how the game behaves and the change to its design text ship
  together**, in the same commit.
- **Git is the only backup.** Never create `*_backup`, `*_v2` or `backups/` copies.
  Commit at every green checkpoint, with a message that says *why* and names the task
  or decision.
- Never track build output, the Godot cache, videos or recorded frames. `.gitignore`
  is authoritative.
- Never commit passwords, keys or export credentials.
- One task per session where possible; name the files in scope.
- Every non-trivial decision gets one dated entry in `docs/DECISION_LOG.md` with the
  *why*.
- Report outcomes faithfully: failing tests with their output, skipped steps named.
- **Status report at the end of every session** (owner, 2026-11-26).
- Bug levels (Critical, High, Medium, Low) and the rule for disagreements are in
  `docs/CANONICAL_JOURNAL.md` section 8 (owner, 2026-11-26).

## Rules the build must keep (from owner decisions)
- One Godot 4 project makes the web version, the Windows exe and the Mac version
  (2026-11-25; DEC-031).
- Keyboard, mouse and game controller, with the approved controls (2026-11-19,
  2026-11-22).
- Each child's profile and run in progress are saved (2026-11-16, 2026-11-19): on
  each computer, nothing online, after every room, fight and bridge (DEC-043,
  DEC-065).
- The game works with any sound file missing; nothing is told by sound alone
  (`docs/SOUND_DRAFT.md` section 1, approved 2026-11-22).
- A build step is done only when its checks are written (DEC-091).
- Nothing is published while a test fails (DEC-076).
- Building rules from the approved technical design (DEC-111): game rules are
  kept apart from pictures; numbers live in data files; movement goes by time,
  not frames.

## Definition of Done (for any build task, once Phase 3 opens)
1. The change is committed with a *why* message naming its task or decision.
2. The automated tests pass. Test tool: the GUT add-on (DEC-036).
3. New behaviour has an automated test or a named item in
   `docs/PLAYTEST_CHECKLIST.md`.
4. `docs/DECISION_LOG.md` updated if a design choice was made.
5. Checked in the web version as well as the exe when the change could differ between
   them.
The release Definition of Done is in `docs/CANONICAL_JOURNAL.md` section 6.

## Build & run
- Game code: all build steps, in `game/` (Godot 4.7.2-stable, GUT 9.7.1; DEC-036,
  DEC-082). Godot is kept in `D:\Software\Godot`. Tidy check: `bash
  tools/check_code.sh` (DEC-113). Tests: `bash tools/run_tests.sh`. GitHub checks,
  tests, builds and publishes: `.github/workflows/web.yml`; exe and Mac:
  `.github/workflows/desktop.yml` (a `v...` tag makes a draft release).
- Git: single `main` branch, first commit 2026-11-26. GitHub (public):
  `https://github.com/rahijaingithub/KarmaDungeon` (remote `origin`, first push
  2026-11-27).

## Docs map
- `docs/IDEATION.md` — owner's exact words, dated. Source of truth.
- `docs/DECISIONS_SUMMARY.md` — every decision by topic; design of record.
- `docs/COMBAT_DRAFT.md`, `docs/PUZZLE_QUIZ_DRAFT.md`, `docs/SOUND_DRAFT.md` — detail
  of fights, quiz and puzzle rooms, sound.
- `docs/DRAFTS_ROUND2.md`, `docs/DRAFTS_ROUND3.md`, `docs/DRAFTS_ROUND4.md` — approval
  rounds, kept as history.
- `docs/approval_checklist.html` — the owner's tick-box approvals. Do not edit.
- `docs/CANONICAL_JOURNAL.md` — charter: goal, phases, locked decisions, Definition of
  Done.
- `docs/TASKS.md` — current checklist and open questions.
- `docs/PLAYTEST_CHECKLIST.md` — manual test before any release.
- `docs/DECISION_LOG.md` — why things are the way they are; risks and assumptions.
