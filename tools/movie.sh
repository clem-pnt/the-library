#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist/v11
raw="${TMPDIR:-/tmp}/sorne-11.avi"
movie=dist/v11/La-Part-du-silence-1.1.0.mp4
if [[ ${1:-} != --encode-only ]]; then
 godot --path game --rendering-method forward_plus --resolution 960x540 --write-movie "$raw" --fixed-fps 12 --quit-after 880 -- --film
fi
# Analyse the final cut, including fades, before applying the measured gain.
gain='afade=t=in:st=0:d=1,afade=t=out:st=68:d=2,loudnorm=I=-16:TP=-1.9:LRA=12'
stats=$(ffmpeg -nostats -i "$raw" -vn -t 70 -af "$gain:print_format=json" -f null - 2>&1 | sed -n '/^{$/,/^}$/p')
params=$(python3 -c 'import json,sys
m=json.load(sys.stdin)
print(":measured_I={input_i}:measured_TP={input_tp}:measured_LRA={input_lra}:measured_thresh={input_thresh}:offset={target_offset}:linear=true".format(**m))' <<<"$stats")
ffmpeg -v error -y -i "$raw" -t 70 -vf "fade=t=in:st=0:d=1,fade=t=out:st=68.5:d=1.5,format=yuv420p" -af "$gain$params" -ar 48000 -c:v libx264 -preset fast -crf 16 -movflags +faststart -c:a aac -b:a 192k "$movie"
tests/media.sh
ffmpeg -v error -y -i "$movie" -an -vf 'fps=8,scale=640:360:flags=lanczos,hqdn3d=3:2:4:3' -c:v libwebp_anim -quality 62 -compression_level 3 -loop 0 proofs/bande-annonce.webp
