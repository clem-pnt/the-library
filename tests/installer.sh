#!/usr/bin/env bash
# Use a dedicated test prefix. Never uninstall an existing copy.
set -euo pipefail
cd "$(dirname "$0")/.."
user="${WINEPREFIX:?Provide a disposable Wine prefix}/drive_c/users/${WINEUSER:-$(id -un)}"
name='La Part du silence'
folder="$user/AppData/Local/Programs/$name"
desktop="$user/Desktop/$name.lnk"
menu="$user/AppData/Roaming/Microsoft/Windows/Start Menu/Programs/$name.lnk"
test -d "$user"
[[ ! -e $folder && ! -e $desktop && ! -e $menu ]]
timeout 120 "${WINE64:?}" dist/v11/La-Part-du-silence-1.1.0-Windows-Setup.exe /S
test -s "$desktop" && test -s "$menu" || exit 1
test -s "$folder/Uninstall.exe"
for f in Sorne.exe Sorne.pck README.txt CREDITS.md licenses/*.txt game/art/FONT_LICENSE.txt; do
 if [[ $f == game/* ]]; then f=licenses/FONT_LICENSE.txt; fi
 cmp "$folder/$f" "dist/stage/Windows/$f"
done
echo 'PASS silent installation, desktop and Start menu shortcuts, binary, PCK, notices'
timeout 120 "$WINE64" "$folder/Uninstall.exe" /S
for i in {1..60}; do
 if [[ ! -e $folder && ! -e $desktop && ! -e $menu ]]; then
  echo 'PASS silent uninstall, files and shortcuts removed'
  exit 0
 fi
 sleep 1
done
exit 1
