#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export SORNE_QA_HOME
SORNE_QA_HOME=$(mktemp -d)
export XDG_DATA_HOME=$SORNE_QA_HOME
function launch_quality_test() {
 timeout 90 godot --path game --resolution 480x270 --audio-driver Dummy -s ../tests/quality.gd -- "$@"
}
launch_quality_test forward_plus --toggle
launch_quality_test gl_compatibility --toggle
launch_quality_test forward_plus
