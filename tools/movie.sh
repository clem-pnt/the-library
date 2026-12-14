#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist
raw="${TMPDIR:-/tmp}/sorne-24.avi"
godot --path game --write-movie "$raw" --fixed-fps 24 --quit-after 1730 -- --film
ffmpeg -v error -y -i "$raw" -t 70 -vf "fade=t=in:st=0:d=1,fade=t=out:st=68.5:d=1.5,format=yuv420p" -af "volume=3dB,afade=t=in:st=0:d=1,afade=t=out:st=68:d=2" -c:v libx264 -preset fast -crf 17 -movflags +faststart -c:a aac -b:a 192k dist/La-Part-du-silence.mp4
