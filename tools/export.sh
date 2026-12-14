#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist/{Linux,Windows}
godot --headless --path game --import
godot --headless --path game --export-release "Linux" ../dist/Linux/Sorne.x86_64
godot --headless --path game --export-release "Windows Desktop" ../dist/Windows/Sorne.exe
