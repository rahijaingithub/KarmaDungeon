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
  The approved reference is `prototypes/karma_dungeon_full_gameplay_v2.mp4`.

## Where we are (as of 2026-11-28)
- Phase 0, ideation and game design, is complete: final check approved 2026-11-26.
- Phase 1, formal setup, is complete (closed 2026-11-27). Charter v1.0.
- **Phase 2, requirements and technical design.** Build list
  `docs/REQUIREMENTS.md`: approved 2026-11-28 (DEC-081, DEC-092, DEC-096), 242
  items. Technical design `docs/TECHNICAL_DESIGN.md`: approved by the owner
  2026-11-28 (DEC-097); its 23 "not verified" points are tried at build steps and
  its section 12 lists what is still Claude's proposal. Gate status and counts:
  `docs/TASKS.md`.
- The web link is for any child who has it (owner, 2026-11-26). It is hosted on GitHub
  Pages and the owner keeps it running (DEC-030, DEC-044).
- Nothing is kept online: characters, progress and Hall of Fame stay on each computer
  (DEC-043).
- **No game code exists yet.** `prototypes/` holds throwaway Three.js samples and
  videos. They show what was approved; they are not the game and are not edited.
- Decided 2026-11-28: the Paathshala plays by the web link too (DEC-072); both Mac
  ways, a download with Apple's warning and the web link (DEC-073); GitHub builds
  and publishes (DEC-074); no speech in the first version (DEC-075); each computer
  keeps its own Hall of Fame (DEC-078).
- Also 2026-11-28: Godot is the newest stable 4 that GUT supports (DEC-082); the
  Paathshala laptop cannot be tested on (DEC-083); the Mac download ships untested
  as a written risk (DEC-085); newer rules win over the video (DEC-090); checks
  are written step by step (DEC-091).
- Round 5, 2026-11-28 (DEC-093 to DEC-104): words on screen, Guna look, playtest
  pass and fail, small rules and sound details approved (`docs/DRAFTS_ROUND5.md`).
- Not decided: what a child sees on coming back after leaving a fight; the Low
  look picture (`docs/TASKS.md`, "Open now").

## Phase gate
- Work belongs to one phase (`docs/CANONICAL_JOURNAL.md` section 4). Do not start,
  draft or plan in detail a later phase until the current phase's checklist is
  complete, or the owner has said in writing to skip a named item. Write every skip in
  `docs/DECISION_LOG.md`.
- In particular: **no Godot code until Phase 2 (technical design) is closed.**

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
- One Godot 4 project makes both the web version and the Windows exe (2026-11-25).
- Keyboard, mouse and game controller, with the approved controls (2026-11-19,
  2026-11-22).
- Each child's profile and run in progress are saved (2026-11-16, 2026-11-19).
- The game works with any sound file missing; nothing is told by sound alone
  (`docs/SOUND_DRAFT.md` section 1, approved 2026-11-22).
- Architecture rules: none yet. Written at the Design gate (Phase 2).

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
- No game code yet. Set-up decided (DEC-036): the newest stable Godot 4 on the day the
  build starts, project in a folder named `game/`, GDScript, tests with GUT. Run and
  export commands: written at the Design gate.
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
