#!/usr/bin/env bash
# Runs every automated test (GUT) with no window. Exit code 0 = all pass.
# Used on this PC before every commit of game code and by GitHub before publishing
# (docs/TECHNICAL_DESIGN.md section 7.2; DEC-076: nothing is published while a
# test fails).
# Usage: tools/run_tests.sh            (GODOT may name the Godot program)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-D:/Software/Godot/Godot_v4.7.2-stable_win64_console.exe}"
# No "-d": with it Godot stops and waits for typing when a script fails.
# Godot must read the project once so it knows the script names.
"$GODOT" --headless --path game --import >/dev/null 2>&1 || true
"$GODOT" --headless -s --path game addons/gut/gut_cmdln.gd \
  -gdir=res://tests -ginclude_subdirs -gexit "$@"
