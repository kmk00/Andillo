#!/usr/bin/env bash
# Build a portable Linux bundle and (optionally) an AppImage.
#
# Usage:
#   tool/package_linux.sh [--no-appimage] [--no-static-ffmpeg]
#
# Outputs:
#   dist/andillo-linux-x86_64.tar.gz
#   dist/Andillo-x86_64.AppImage  (when appimagetool is available)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
VERSION="$(awk -F'version: ' '/^version:/{print $2}' pubspec.yaml | cut -d+ -f1)"
DIST="$ROOT/dist"
CACHE="$ROOT/tool/cache"
BUNDLE="$ROOT/build/linux/x64/release/bundle"
PORTABLE="$DIST/andillo-linux-x86_64"
APPIMAGE=1
STATIC_FFMPEG=1

for arg in "$@"; do
  case "$arg" in
    --no-appimage) APPIMAGE=0 ;;
    --no-static-ffmpeg) STATIC_FFMPEG=0 ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

echo "== release build"
flutter build linux --release

echo "== portable bundle"
rm -rf "$PORTABLE"
mkdir -p "$PORTABLE"
cp -a "$BUNDLE/." "$PORTABLE/"
mkdir -p "$PORTABLE/bin"

copy_ffmpeg() {
  local ffmpeg="$1" ffprobe="$2"
  install -m 0755 "$ffmpeg" "$PORTABLE/bin/ffmpeg"
  install -m 0755 "$ffprobe" "$PORTABLE/bin/ffprobe"
}

if [[ -n "${ANDILLO_FFMPEG:-}" && -n "${ANDILLO_FFPROBE:-}" ]]; then
  echo "== bundled ffmpeg from ANDILLO_FFMPEG/ANDILLO_FFPROBE"
  copy_ffmpeg "$ANDILLO_FFMPEG" "$ANDILLO_FFPROBE"
elif [[ "$STATIC_FFMPEG" == 1 ]]; then
  mkdir -p "$CACHE"
  STATIC_DIR="$CACHE/ffmpeg-static"
  if [[ ! -x "$STATIC_DIR/ffmpeg" ]]; then
    echo "== downloading static ffmpeg"
    rm -rf "$STATIC_DIR" "$CACHE/ffmpeg-static.tar.xz"
    curl -L --fail --retry 3 \
      -o "$CACHE/ffmpeg-static.tar.xz" \
      https://johnvansickle.com/ffmpeg/releases/ffmpeg-release-amd64-static.tar.xz
    mkdir -p "$STATIC_DIR"
    tar -xJf "$CACHE/ffmpeg-static.tar.xz" -C "$CACHE"
    EXTRACTED="$(find "$CACHE" -maxdepth 1 -type d -name 'ffmpeg-*-amd64-static' | head -1)"
    cp "$EXTRACTED/ffmpeg" "$EXTRACTED/ffprobe" "$STATIC_DIR/"
    rm -rf "$EXTRACTED"
  fi
  copy_ffmpeg "$STATIC_DIR/ffmpeg" "$STATIC_DIR/ffprobe"
else
  echo "== ffmpeg not bundled (system PATH required)"
fi

cp assets/images/app_icon.png "$PORTABLE/andillo.png"
cat > "$PORTABLE/io.andillo.Andillo.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Andillo
Comment=Local-first Japanese immersion learning
Exec=andillo
Icon=andillo
Terminal=false
Categories=Education;AudioVideo;
StartupWMClass=io.andillo.Andillo
DESKTOP
cat > "$PORTABLE/RUNNING.txt" <<TXT
Andillo $VERSION — portable Linux build

Run ./andillo from this directory.
ffmpeg/ffprobe are bundled in ./bin when the release was built with static ffmpeg.
Data lives in ~/.local/share/io.andillo.andillo/.
TXT

tar -C "$DIST" -czf "$DIST/andillo-linux-x86_64.tar.gz" andillo-linux-x86_64
echo "portable: $DIST/andillo-linux-x86_64.tar.gz"

if [[ "$APPIMAGE" == 0 ]]; then
  exit 0
fi

mkdir -p "$CACHE"
mkdir -p "$CACHE/appimage"
LINUXDEPLOY="$CACHE/linuxdeploy-x86_64.AppImage"
APPIMAGETOOL="$CACHE/appimagetool-x86_64.AppImage"
if [[ ! -x "$LINUXDEPLOY" ]]; then
  echo "== downloading linuxdeploy"
  curl -L --fail --retry 3 -o "$LINUXDEPLOY" \
    https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage
  chmod +x "$LINUXDEPLOY"
fi
if [[ ! -x "$APPIMAGETOOL" ]]; then
  echo "== downloading appimagetool"
  curl -L --fail --retry 3 -o "$APPIMAGETOOL" \
    https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
  chmod +x "$APPIMAGETOOL"
fi

APPDIR="$CACHE/appimage/Andillo.AppDir"
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/applications" \
  "$APPDIR/usr/share/icons/hicolor/512x512/apps"
cp -a "$PORTABLE/." "$APPDIR/usr/bin/"
rm -f "$APPDIR/usr/bin/io.andillo.Andillo.desktop" "$APPDIR/usr/bin/RUNNING.txt"
cp assets/images/app_icon.png "$APPDIR/usr/share/icons/hicolor/512x512/apps/io.andillo.Andillo.png"
cat > "$APPDIR/usr/share/applications/io.andillo.Andillo.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Andillo
Comment=Local-first Japanese immersion learning
Exec=andillo
Icon=io.andillo.Andillo
Terminal=false
Categories=Education;AudioVideo;
StartupWMClass=io.andillo.Andillo
DESKTOP
echo "== linuxdeploy"
APPIMAGE_EXTRACT_AND_RUN=1 "$LINUXDEPLOY" \
  --appdir "$APPDIR" \
  --executable "$APPDIR/usr/bin/andillo" \
  --desktop-file "$APPDIR/usr/share/applications/io.andillo.Andillo.desktop" \
  --icon-file "$APPDIR/usr/share/icons/hicolor/512x512/apps/io.andillo.Andillo.png" ||
  echo "linuxdeploy failed; packaging current AppDir anyway" >&2

rm -f "$APPDIR/AppRun"
cat > "$APPDIR/AppRun" <<'APPRUN'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
export LD_LIBRARY_PATH="$HERE/usr/bin/lib:$HERE/usr/lib:${LD_LIBRARY_PATH:-}"
exec "$HERE/usr/bin/andillo" "$@"
APPRUN
chmod +x "$APPDIR/AppRun"

echo "== appimagetool"
OUTPUT="$DIST/Andillo-x86_64.AppImage"
ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 \
  "$APPIMAGETOOL" "$APPDIR" "$OUTPUT"
chmod +x "$OUTPUT"
echo "appimage: $OUTPUT"
