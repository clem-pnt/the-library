#!/usr/bin/env bash
# Validate actual outcome as well as exit status. Missing output is a failure.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p proofs
function check_routes() {
    local target="$1"
    shift
    for mode in suite bot; do
        local log="proofs/$target-$mode.txt"
        timeout 120 "$@" --headless --fixed-fps 60 -- "--$mode" > "$log" 2>&1 || { cat "$log"; return 1; }
        cat "$log"
        if grep -Eq 'ERROR:|WARNING:|FAIL ' "$log"; then return 1; fi
        if [[ "$mode" == suite ]]; then
            grep -q 'PASS systems: 37 assertions' "$log"
        else
            grep -q 'PASS both routes' "$log"
            grep -q 'CREDITS — Les ayants droit' "$log"
            grep -q 'CREDITS — Le titulaire' "$log"
        fi
    done
}
check_routes source godot --path game
check_routes linux ./dist/Linux/Sorne.x86_64
if [[ -n "${WINE64:-}" ]]; then
    check_routes wine "$WINE64" dist/Windows/Sorne.exe
fi
