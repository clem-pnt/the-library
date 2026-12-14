#!/usr/bin/env bash
# Requires a display (can be Xvfb) and Vulkan.
set -euo pipefail
cd "$(dirname "$0")/.."
function render_bot() {
    local target="$1"
    shift
    local log="proofs/v11/graphics-$target.txt"
    timeout 240 "$@" --audio-driver Dummy --resolution 768x432 --fixed-fps 10 -- --bot >"$log" 2>&1
    grep 'PASS both routes' "$log"
    if grep -Eq 'SCRIPT ERROR:|FAIL |resources still in use' "$log"; then exit 1; fi
}
render_bot linux ./dist/stage/Linux/Sorne.x86_64
if [[ -n "${WINE64:-}" ]]; then render_bot wine "$WINE64" dist/stage/Windows/Sorne.exe; fi
