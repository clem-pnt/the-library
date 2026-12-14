#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for platform in Windows Linux; do
    folder="dist/$platform"
    mkdir -p "$folder/licenses"
    cp README.md KNOWN_ISSUES.md CREDITS.md "$folder/"
    cp licenses/*.txt game/art/FONT_LICENSE.txt "$folder/licenses/"
    (cd "$folder" && zip -q -r -9 "../La-Part-du-silence-$platform.zip" .)
done
git archive --format=zip --prefix=La-Part-du-silence/ -o dist/Sources.zip HEAD
(cd dist && sha256sum *.zip *.mp4 > SHA256SUMS.txt)
