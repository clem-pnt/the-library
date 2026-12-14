#!/usr/bin/env bash
set -euo pipefail
umask 022
cd "$(dirname "$0")/.."
stage="$PWD/dist/stage"
mkdir -p "$stage"/{Windows,Linux}
godot --headless --path game --import
godot --headless --path game --export-release "Linux" "$stage/Linux/Sorne.x86_64"
godot --headless --path game --export-release "Windows Desktop" "$stage/Windows/Sorne.exe"
godot --headless --path game --export-release "macOS" "$stage/macOS.zip"
