#!/usr/bin/env bash
# Full release from the committed game assets. The two switches reuse local builds.
set -euo pipefail
umask 022
cd "$(dirname "$0")/.."
prefix=La-Part-du-silence-1.1.0
stage="$PWD/dist/stage"
out="$PWD/dist/v11"
mkdir -p "$stage" "$out"
if [[ ${REUSE_EXPORTS:-0} != 1 ]]; then tools/export.sh; fi
runtime=${APPIMAGE_RUNTIME:-$stage/runtime-x86_64}
if [[ ! -s $runtime ]]; then
 curl -fL https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64 -o "$runtime"
fi
echo "617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46  $runtime" | sha256sum -c -
inkscape game/art/seal.svg --export-width=1024 --export-filename="$stage/seal.png"
python3 - "$stage" <<'PY'
from PIL import Image
from pathlib import Path
import sys
base=Path(sys.argv[1])
im=Image.open(base/'seal.png').convert('RGBA')
im.save(base/'sorne.ico',sizes=[(s,s) for s in (16,24,32,48,64,128,256)])
for size in (16,24,32,48,64,128,256,512):
 p=base/'Linux'/f'icons/hicolor/{size}x{size}/apps'
 p.mkdir(parents=True,exist_ok=True)
 im.resize((size,size),Image.Resampling.LANCZOS).save(p/'sorne.png')
PY
for folder in Windows Linux Notices; do
 mkdir -p "$stage/$folder/licenses"
 cp packaging/README.txt CREDITS.md "$stage/$folder/"
 cp game/art/FONT_LICENSE.txt licenses/*.txt "$stage/$folder/licenses/"
done
for file in "$stage"/Windows/licenses/*; do
 printf ' Delete "$INSTDIR\\licenses\\%s"\n' "${file##*/}"
done >"$stage/remove-licenses.nsh"
makensis -V2 -NOCD packaging/installer.nsi
(cd "$stage/Windows" && zip -q -r -FS "$out/$prefix-Windows-x64.zip" Sorne.exe Sorne.pck README.txt CREDITS.md licenses)
cp "$stage/macOS.zip" "$out/$prefix-macOS-universal.zip"
(cd "$stage/Notices" && zip -q -r "$out/$prefix-macOS-universal.zip" README.txt CREDITS.md licenses)
cp packaging/sorne.desktop "$stage/Linux/"
tar -C "$stage" --transform="s,^Linux,$prefix," -czf "$out/$prefix-Linux-x86_64.tar.gz" Linux
app="$stage/AppDir"
mkdir -p "$app"/usr/{bin,share/applications,share/doc/sorne}
install -m 755 packaging/AppRun "$app/"
cp "$stage/Linux/Sorne.x86_64" "$app/usr/bin/"
cp -r "$stage"/Notices/* "$app/usr/share/doc/sorne/"
cp -r "$stage/Linux/icons" "$app/usr/share/"
cp packaging/sorne.desktop "$app/"
cp packaging/sorne.desktop "$app/usr/share/applications/"
cp "$stage/Linux/icons/hicolor/256x256/apps/sorne.png" "$app/"
cp "$app/sorne.png" "$app/.DirIcon"
chmod -R a+rX "$app"
image="$out/$prefix-Linux-x86_64.AppImage"
mksquashfs "$app" "$image" -noappend -all-root -processors 3 -comp gzip -offset "$(stat -c%s "$runtime")" -no-progress
dd if="$runtime" of="$image" conv=notrunc status=none
chmod +x "$image"
if [[ ${REUSE_MOVIE:-0} != 1 ]]; then tools/movie.sh; else tests/media.sh; fi
(cd "$out" && sha256sum "$prefix"-{Linux-x86_64.{tar.gz,AppImage},macOS-universal.zip,Windows-x64.zip,Windows-Setup.exe} "$prefix.mp4" > SHA256SUMS.txt && sha256sum -c SHA256SUMS.txt)
