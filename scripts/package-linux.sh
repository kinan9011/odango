#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2019-Present Christian Kußowski
# SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# Packages build/linux/<arch>/release/bundle as .deb, .rpm, .AppImage and .flatpak
# into the current directory. Needs: fpm (+ rpm), yq, flatpak-builder, curl.
# Usage: scripts/package-linux.sh x64|arm64

set -euo pipefail

arch=${1:?usage: package-linux.sh x64|arm64}
case "$arch" in
  x64) deb_arch=amd64; rpm_arch=x86_64; appimage_arch=x86_64 ;;
  arm64) deb_arch=arm64; rpm_arch=aarch64; appimage_arch=aarch64 ;;
  *) echo "unknown arch: $arch" >&2; exit 1 ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
bundle="$root/build/linux/$arch/release/bundle"
out=$PWD
version=$(sed -nE 's/^version: *([0-9]+\.[0-9]+\.[0-9]+).*/\1/p' "$root/pubspec.yaml")
work=$(mktemp -d)
trap 'rm -rf "$work" "$root/flatpak/ci-manifest.yml"' EXIT

[ -x "$bundle/odango" ] || { echo "no bundle at $bundle" >&2; exit 1; }
[ -n "$version" ] || { echo "no version in pubspec.yaml" >&2; exit 1; }

desktop="$root/flatpak/de.swovo.odango.desktop"
icon="$root/snap/gui/odango.png"

# .deb / .rpm
stage="$work/stage"
mkdir -p "$stage/opt" "$stage/usr/bin" "$stage/usr/share/applications" "$stage/usr/share/icons/hicolor/512x512/apps"
cp -a "$bundle" "$stage/opt/odango"
ln -s /opt/odango/odango "$stage/usr/bin/odango"
install -m644 "$desktop" "$stage/usr/share/applications/de.swovo.odango.desktop"
install -m644 "$icon" "$stage/usr/share/icons/hicolor/512x512/apps/de.swovo.odango.png"

fpm_common=(
  -s dir -C "$stage" -n odango -v "$version"
  --license AGPL-3.0-or-later --url https://github.com/kinan9011/odango
  --maintainer "Odango <noreply@github.com>"
  --description "Odango, a Matrix client"
)
fpm "${fpm_common[@]}" -t deb -a "$deb_arch" \
  -d 'libgtk-3-0t64 | libgtk-3-0' -d libwebkit2gtk-4.1-0 -d libsecret-1-0 -d libgbm1 \
  -p "$out/odango-linux-$arch.deb" .
fpm "${fpm_common[@]}" -t rpm -a "$rpm_arch" \
  -d gtk3 -d webkit2gtk4.1 -d libsecret -d mesa-libgbm \
  -p "$out/odango-linux-$arch.rpm" .

# .AppImage (GTK and WebKitGTK come from the host, same as the tar.gz)
appdir="$work/Odango.AppDir"
mkdir -p "$appdir/usr"
cp -a "$bundle" "$appdir/usr/bin"
install -m644 "$desktop" "$appdir/de.swovo.odango.desktop"
install -m644 "$icon" "$appdir/de.swovo.odango.png"
printf '#!/bin/sh\nexec "$APPDIR/usr/bin/odango" "$@"\n' > "$appdir/AppRun"
chmod +x "$appdir/AppRun"
appimagetool=appimagetool
if ! command -v appimagetool > /dev/null; then
  appimagetool="$work/appimagetool"
  curl -fsSL -o "$appimagetool" "https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-$appimage_arch.AppImage"
  chmod +x "$appimagetool"
fi
ARCH=$appimage_arch APPIMAGE_EXTRACT_AND_RUN=1 "$appimagetool" --no-appstream "$appdir" "$out/odango-linux-$arch.AppImage"

# .flatpak: same manifest as the Flathub one, with the local bundle instead of the release archives
BUNDLE="$bundle" yq '.modules[0].sources |= ([{"type": "dir", "path": strenv(BUNDLE), "dest": "odango-bundle"}] + map(select(.type != "archive")))' \
  "$root/flatpak/de.swovo.odango.yml" > "$root/flatpak/ci-manifest.yml"
# Flathub CDN intermittently answers with a redirect loop
retry() {
  for i in 1 2 3 4 5; do
    "$@" && return 0
    echo "attempt $i failed: $*" >&2
    sleep 15
  done
  return 1
}
retry flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
retry flatpak-builder --user --force-clean --install-deps-from=flathub --state-dir="$work/fb-state" --repo="$work/repo" "$work/fb-build" "$root/flatpak/ci-manifest.yml"
flatpak build-bundle "$work/repo" "$out/odango-linux-$arch.flatpak" de.swovo.odango
