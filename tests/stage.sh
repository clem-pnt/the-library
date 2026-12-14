#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for m in suite bot; do
 f=/tmp/"$1-$m.log"
 timeout 120 godot --headless --path game --fixed-fps 8 -- --"$m" >"$f" 2>&1 || { head "$f"; exit 1; }
 if grep -Eq 'ERROR|WARNING|FAIL' "$f"; then head "$f"; exit 1; fi
 grep -E 'PASS systems: 57 assertions|PASS both routes' "$f" >>proofs/v11/"$1".txt
done
