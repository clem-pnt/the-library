#!/usr/bin/env bash
# Paquets de distribution supplémentaires (.deb, .rpm, .msi) construits à partir des
# archives déjà vérifiées de la release : le jeu n'est pas réexporté, les exécutables
# empaquetés sont exactement ceux qui ont passé la recette.
# Usage : tools/distro.sh <archive-linux.tar.gz> <archive-windows.zip> <dossier-sortie>
# Outils : dpkg-deb, fakeroot, rpmbuild, wixl (msitools), bsdtar.
set -euo pipefail
LIN_TGZ=$(realpath "$1"); WIN_ZIP=$(realpath "$2"); OUT=$(realpath -m "$3")
VERSION=1.1.0
PKG=la-part-du-silence
NAME="La Part du silence"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUT"

tar -xzf "$LIN_TGZ" -C "$WORK"
LIN="$WORK/La-Part-du-silence-$VERSION"
[[ -x "$LIN/Sorne.x86_64" ]] || { echo "archive Linux inattendue" >&2; exit 1; }

# ---------- Arborescence Linux commune (FHS) ----------
stage_linux() {
  local d="$1"
  install -d "$d/opt/$PKG" "$d/usr/games" "$d/usr/share/applications" "$d/usr/share/doc/$PKG" "$d/usr/share/man/man6"
  install -m 0755 "$LIN/Sorne.x86_64" "$d/opt/$PKG/Sorne.x86_64"
  cp -r "$LIN/licenses" "$d/opt/$PKG/"
  chmod -R u=rwX,go=rX "$d/opt/$PKG/licenses"
  install -m 0644 "$LIN/README.txt" "$LIN/CREDITS.md" "$d/opt/$PKG/"
  # Lanceur : le PCK est intégré à l'exécutable, les sauvegardes vont dans le profil de l'utilisateur.
  printf '#!/bin/sh\nexec /opt/%s/Sorne.x86_64 "$@"\n' "$PKG" > "$d/usr/games/$PKG"
  chmod 0755 "$d/usr/games/$PKG"
  printf '.TH LA-PART-DU-SILENCE 6 "2026-12-14" "%s" "Jeux"\n.SH NOM\nla-part-du-silence \\- jeu d'"'"'horreur et d'"'"'énigmes dans une bibliothèque\n.SH SYNOPSIS\n.B la-part-du-silence\n.SH DESCRIPTION\nLance La Part du silence. Les sauvegardes et réglages sont stockés dans le profil de l'"'"'utilisateur.\n.SH VOIR AUSSI\nhttps://github.com/clem-pnt/the-library\n' "$VERSION" | gzip -9n > "$d/usr/share/man/man6/$PKG.6.gz"
  cat > "$d/usr/share/applications/$PKG.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$NAME
Comment=Explorez les archives de Sorne
Exec=$PKG
Icon=$PKG
Categories=Game;AdventureGame;
Keywords=horreur;bibliothèque;énigmes;
Terminal=false
EOF
  for s in 16 24 32 48 64 128 256 512; do
    install -Dm0644 "$LIN/icons/hicolor/${s}x${s}/apps/sorne.png" "$d/usr/share/icons/hicolor/${s}x${s}/apps/$PKG.png"
  done
}

# ---------- .deb ----------
DEB="$WORK/deb"
stage_linux "$DEB"
cat > "$DEB/usr/share/doc/$PKG/copyright" <<EOF
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: $NAME
Source: https://github.com/clem-pnt/the-library

Files: *
Copyright: 2026 clem-pnt
License: voir /opt/$PKG/licenses (moteur Godot : MIT ; polices : SIL OFL 1.1 ; eSpeak NG : GPL-3)
EOF
printf '%s (%s) stable; urgency=medium\n\n  * Niveau continu, énigmes ancrées dans le décor, passe graphique Forward+.\n\n -- clem-pnt <noreply@github.com>  Mon, 14 Dec 2026 17:00:00 +0100\n' "$PKG" "$VERSION" | gzip -9n > "$DEB/usr/share/doc/$PKG/changelog.gz"
install -d "$DEB/DEBIAN"
SIZE=$(du -sk --exclude=DEBIAN "$DEB" | cut -f1)
cat > "$DEB/DEBIAN/control" <<EOF
Package: $PKG
Version: $VERSION
Section: games
Priority: optional
Architecture: amd64
Installed-Size: $SIZE
Depends: libc6 (>= 2.28), libgl1 | libvulkan1
Recommends: libx11-6, libxcursor1, libxinerama1, libxrandr2, libxi6, libxext6, libasound2t64 | libasound2, libpulse0, libvulkan1, libfontconfig1
Maintainer: clem-pnt <noreply@github.com>
Homepage: https://github.com/clem-pnt/the-library
Description: jeu d'horreur et d'énigmes dans une bibliothèque municipale
 La Part du silence : trois salles d'archives reliées, un fonds municipal noyé
 en 1964 et le Blanc, qui parcourt les rayonnages. Énigmes de déduction,
 deux fins. Moteur Godot 4.8, rendu Forward+ ou Compatibilité.
EOF
fakeroot dpkg-deb --build -Zxz "$DEB" "$OUT/${PKG}_${VERSION}_amd64.deb" >/dev/null

# ---------- .rpm ----------
RPMTOP="$WORK/rpm"; mkdir -p "$RPMTOP"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
STAGE="$WORK/rpmstage"; stage_linux "$STAGE"
cat > "$RPMTOP/SPECS/$PKG.spec" <<EOF
# L'exécutable contient le PCK du jeu : ne jamais le stripper ni générer de debuginfo.
%global debug_package %{nil}
%global __os_install_post %{nil}
%global _build_id_links none
Name:           $PKG
Version:        $VERSION
Release:        1
Summary:        Jeu d'horreur et d'énigmes dans une bibliothèque municipale
License:        MIT and OFL-1.1 and GPL-3.0-only
URL:            https://github.com/clem-pnt/the-library
BuildArch:      x86_64
AutoReqProv:    no
Requires:       glibc >= 2.28
Requires:       (mesa-libGL or vulkan-loader or libGL1 or libvulkan1)
Recommends:     libX11 libXcursor libXinerama libXrandr libXi alsa-lib

%description
La Part du silence : trois salles d'archives reliées, un fonds municipal noyé
en 1964 et le Blanc, qui parcourt les rayonnages. Énigmes de déduction, deux fins.

%install
cp -a $STAGE/. %{buildroot}/

%files
/opt/$PKG
/usr/games/$PKG
/usr/share/man/man6/$PKG.6.gz
/usr/share/applications/$PKG.desktop
/usr/share/icons/hicolor/*/apps/$PKG.png
EOF
rpmbuild --quiet -bb --define "_topdir $RPMTOP" "$RPMTOP/SPECS/$PKG.spec"
cp "$RPMTOP"/RPMS/x86_64/*.rpm "$OUT/$PKG-$VERSION-1.x86_64.rpm"

# ---------- .msi (Windows x64) ----------
WIN="$WORK/win"; mkdir -p "$WIN"; bsdtar -xf "$WIN_ZIP" -C "$WIN"
[[ -f "$WIN/Sorne.exe" && -f "$WIN/Sorne.pck" ]] || { echo "archive Windows inattendue" >&2; exit 1; }
python3 "$ROOT/tools/msi_wxs.py" "$WIN" "$VERSION" > "$WORK/sorne.wxs"
wixl -a x64 -o "$OUT/La-Part-du-silence-$VERSION-Windows-x64.msi" "$WORK/sorne.wxs"

(cd "$OUT" && sha256sum *.deb *.rpm *.msi > SHA256SUMS-paquets.txt)
ls -la "$OUT"
