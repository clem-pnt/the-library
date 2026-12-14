#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
image="$PWD/dist/v11/La-Part-du-silence-1.1.0-Linux-x86_64.AppImage"
tmp=$(mktemp -d)
(cd "$tmp" && "$image" --appimage-extract >/dev/null)
root="$tmp/squashfs-root"
cmp "$root/usr/bin/Sorne.x86_64" dist/stage/Linux/Sorne.x86_64
diff -r "$root/usr/share/doc/sorne" dist/stage/Notices
test -x "$root/AppRun"
test -s "$root/.DirIcon"
test -s "$root/sorne.png"
cmp "$root/sorne.desktop" packaging/sorne.desktop
for s in 16 24 32 48 64 128 256 512; do
 test -s "$root/usr/share/icons/hicolor/${s}x${s}/apps/sorne.png"
done
echo 'PASS AppImage contents, executable, notices, launcher, desktop, icons 16–512'
for mode in suite bot; do
 timeout 150 "$image" --appimage-extract-and-run --headless --fixed-fps 8 -- "--$mode"
done
