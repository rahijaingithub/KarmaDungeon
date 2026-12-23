# Karma Dungeon

**Status (2026-12-22):** Building (phase 3). All 16 build steps are built and the
game plays at the web link, https://rahijaingithub.github.io/KarmaDungeon/. None is
counted done until the owner has looked at it. A draft release (Windows and Mac
downloads), `v2026.12.22-test`, is not published yet. What waits on the owner is in
`docs/TASKS.md`, "Open now".

A 3D dungeon game for children aged 5 to 10 that teaches the eight karmas. A cute cube
wins moves in quiz and puzzle rooms, defeats the eight karmas in soft, turn-based
fights to free the eight Gunas, attains Moksha and rises to Siddhashila.

It is built in Godot 4 as a web version, played from a link with nothing to install,
a Windows exe and a Mac version (the Mac version has not been tried on a Mac). All
artwork is made from code.

Ideation by Melody Zhong, Anthony Zhong and Rahi Jain.

## Layout

- `CLAUDE.md` — working rules for every session (approved 2026-11-26).
- `docs/IDEATION.md` — the owner's exact words, dated. Source of truth.
- `docs/DECISIONS_SUMMARY.md` — every decision by topic.
- `docs/COMBAT_DRAFT.md`, `docs/PUZZLE_QUIZ_DRAFT.md`, `docs/SOUND_DRAFT.md` — design
  detail.
- `docs/CANONICAL_JOURNAL.md` — charter: goal, phases, locked decisions.
- `docs/TASKS.md` — current checklist and open questions.
- `docs/PLAYTEST_CHECKLIST.md` — manual test before any release.
- `docs/DECISION_LOG.md` — why things are the way they are.
- `prototypes/` — throwaway samples (Three.js pages and helper scripts). They are not
  the game. Their videos are kept out of git because of their size; the approved
  reference video is `prototypes/karma_dungeon_full_gameplay_v2.mp4`.

- `game/` — the Godot 4.7.2 project, with its tests (GUT).
- `tools/` — the tidy check (`check_code.sh`), the test run (`run_tests.sh`), and the
  scripts that make the sounds and pictures.
- `.github/workflows/` — GitHub tests, builds and publishes the web version
  (`web.yml`) and builds the exe and Mac version (`desktop.yml`; a `v...` tag makes a
  draft release).
