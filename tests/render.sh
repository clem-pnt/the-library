#!/usr/bin/env bash
# Requires a display (can be Xvfb) and OpenGL 3.3.
set -euo pipefail
cd "$(dirname "$0")/.."
function render_bot() {
    local target="$1"
    shift
    local log="proofs/graphics-$target.txt"
    timeout 240 "$@" --audio-driver Dummy --resolution 768x432 --fixed-fps 10 -- --bot >"$log" 2>&1
    grep 'PASS both routes' "$log"
    if grep -Eq 'SCRIPT ERROR:|FAIL |resources still in use' "$log"; then exit 1; fi
}
render_bot linux ./dist/Linux/Sorne.x86_64
if [[ -n "${WINE64:-}" ]]; then render_bot wine "$WINE64" dist/Windows/Sorne.exe; fi
