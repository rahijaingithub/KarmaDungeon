#!/usr/bin/env bash
# Tidy-code check (Build Gate B5). Uses the check built into Godot itself:
# every game code file is read with "--check-only", and Godot's code warnings are
# set to count as errors in game/project.godot ([debug] section). Exit code 0 means
# every file is clean. The test add-on in game/addons/ is not checked.
# Owner, 2026-12-05: "You decide the tool to use. No need for my approval."
# Usage: tools/check_code.sh            (GODOT may name the Godot program)
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-D:/Software/Godot/Godot_v4.7.2-stable_win64_console.exe}"
"$GODOT" --headless --path game --import >/dev/null 2>&1 || true
# Four files at a time, so the check takes a quarter of the time.
check_one() {
  rel="res://${1#game/}"
  out="$("$GODOT" --headless --path game --check-only -s "$rel" 2>&1)"
  code=$?
  if [ $code -ne 0 ] || printf '%s' "$out" | grep -q "SCRIPT ERROR\|ERROR:"; then
    printf 'NOT TIDY: %s\n%s\n' "$rel" "$(printf '%s\n' "$out" | grep -A1 "SCRIPT ERROR\|ERROR:" | sed 's/\x1b\[[0-9;]*m//g')"
  fi
}
export -f check_one
export GODOT
files="$(find game -name '*.gd' -not -path 'game/addons/*' -not -path 'game/.godot/*' | sort)"
found="$(printf '%s\n' "$files" | xargs -P "${JOBS:-4}" -I{} bash -c 'check_one "$1"' _ {})"
[ -n "$found" ] && printf '%s\n' "$found"
failed=$(printf '%s\n' "$found" | grep -c "^NOT TIDY")
echo "Checked $(printf '%s\n' "$files" | wc -l) code files, $failed not tidy."
[ "$failed" -eq 0 ]
