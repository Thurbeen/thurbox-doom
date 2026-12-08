#!/usr/bin/env bash
set -euo pipefail

REPO=$(cd "$(dirname "$0")/.." && pwd)
cd "$REPO"

for tool in lua luac stylua shellcheck make cc thurbox thurbox-cli tmux sqlite3 python3; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 2; }
done

luac -p plugins/40_doom.lua
stylua --check plugins/40_doom.lua
shellcheck scripts/check.sh tests/smoke.sh tests/independence.sh tests/recipe.sh tests/needs_program.sh tests/demo_media.sh tests/no_committed_media.sh demo/record.sh
bash tests/no_committed_media.sh

# The engine test writes this executable in the source directory. Keep any
# executable that was already there, and remove only the one this gate created.
had_release_test=false
[ -e engine/src/release_test ] && had_release_test=true
# Invoked through the EXIT trap.
# shellcheck disable=SC2329
cleanup() {
  if [ "$had_release_test" = false ]; then rm -f engine/src/release_test; fi
}
trap cleanup EXIT
make -C engine/src test
python3 tests/input_latency.py
python3 tests/graphics_output.py
python3 tests/mouse_input.py
python3 tests/fire_input.py
bash tests/needs_program.sh
bash tests/smoke.sh
bash tests/independence.sh
bash tests/recipe.sh
