#!/usr/bin/env bash
# Run with DISPLAY and optionally WINE64. Each file keeps both output streams.
set -euo pipefail
cd "$(dirname "$0")/.."
logs=proofs/v11/tests
mkdir -p "$logs"
check_routes() {
 local target=$1 method=$2 display=$3
 shift 3
 local mode log driver
 local -a opts
 opts=(--headless --fixed-fps 8)
 if [[ $display == screen ]]; then
  driver=vulkan
  if [[ $method == gl_compatibility ]]; then
   driver=${GL_DRIVER:-opengl3}
   if [[ $target == wine ]]; then driver=opengl3; fi
  fi
  opts=(--audio-driver Dummy --resolution 480x270 --fixed-fps 1 --rendering-driver "$driver")
 fi
 for mode in suite bot; do
  log=$logs/$target-$method-$display-$mode.txt
  echo "$log"
  timeout 360 "$@" --rendering-method "$method" "${opts[@]}" -- "--$mode" >"$log" 2>&1 || { tail "$log"; return 1; }
  if [[ $mode == suite ]]; then
   grep 'PASS systems: 57 assertions' "$log"
  else
   grep 'PASS both routes' "$log"
   grep -q 'CREDITS — Les ayants droit' "$log"
   grep -q 'CREDITS — Le titulaire' "$log"
  fi
  if [[ $display == screen ]]; then
   if [[ $method == gl_compatibility ]]; then grep -q 'Compatibility - Using Device' "$log"
   else grep -q 'Forward+ - Using Device' "$log"; fi
  fi
  if grep -E 'ERROR|WARNING|FAIL |MESA: error' "$log"; then failures=1; fi
 done
}
failures=0
for method in gl_compatibility forward_plus; do
 if [[ ${1:-all} != wine ]]; then
  for display in screen headless; do
   check_routes source "$method" "$display" godot --path game
   check_routes linux "$method" "$display" ./dist/stage/Linux/Sorne.x86_64
  done
 fi
 if [[ ${1:-all} != linux && -n ${WINE64:-} ]]; then
  check_routes wine "$method" screen "$WINE64" dist/stage/Windows/Sorne.exe
  check_routes wine "$method" headless "$WINE64" dist/stage/Windows/Sorne.exe
 fi
done
if [[ ${1:-all} != wine ]]; then
 timeout 90 godot --headless --path game --fixed-fps 60 -s ../tests/input.gd -- --check-ui >"$logs/input.txt" 2>&1
 grep 'PASS input' "$logs/input.txt"
 if grep -Eq 'ERROR:|WARNING:|FAIL ' "$logs/input.txt"; then exit 1; fi
fi
exit "$failures"
