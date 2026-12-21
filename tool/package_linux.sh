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
FFMPEG_URL="https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz"
FFMPEG_ARCHIVE="$CACHE/ffmpeg-static.tar.xz"
FFMPEG_HEADERS="$CACHE/ffmpeg-static.headers"
FFMPEG_META="$CACHE/ffmpeg-static.curl"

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

show_download_diagnostics() {
  local archive="$1" headers="$2" meta="$3"
  local bytes magic
  {
    echo "--- download diagnostics ---"
    if [[ -f "$meta" ]]; then
      cat "$meta"
    fi
    if [[ -f "$headers" ]]; then
      echo "--- last HTTP response headers ---"
      tail -n 20 "$headers"
    fi
    if [[ -f "$archive" ]]; then
      bytes="$(wc -c < "$archive" | tr -d ' \n')"
      magic="$(od -An -tx1 -N6 "$archive" | tr -d ' \n')"
      echo "--- payload (bytes=$bytes, magic=$magic) ---"
      head -c 300 "$archive" | tr -cd '\11\12\15\40-\176'
      echo
    fi
  } >&2
}

fetch_ffmpeg_archive() {
  local archive="$1" headers="$2" meta="$3"
  local curl_status=0 http_code content_type size url_effective magic bytes

  rm -f "$archive" "$headers" "$meta"
  curl -fL --retry 3 --retry-delay 2 --retry-all-errors --connect-timeout 30 \
    -D "$headers" \
    -o "$archive" \
    -w 'http_code=%{http_code}\ncontent_type=%{content_type}\nsize_download=%{size_download}\nurl_effective=%{url_effective}\n' \
    "$FFMPEG_URL" > "$meta" || curl_status=$?

  http_code="$(awk -F= '$1 == "http_code" { print $2 }' "$meta" 2>/dev/null || true)"
  content_type="$(awk -F= '$1 == "content_type" { print $2 }' "$meta" 2>/dev/null || true)"
  size="$(awk -F= '$1 == "size_download" { print $2 }' "$meta" 2>/dev/null || true)"
  url_effective="$(awk -F= '$1 == "url_effective" { print $2 }' "$meta" 2>/dev/null || true)"

  if [[ "$curl_status" -ne 0 ]]; then
    echo "error: ffmpeg download failed (curl exit $curl_status, HTTP ${http_code:-unknown})" >&2
    show_download_diagnostics "$archive" "$headers" "$meta"
    return 1
  fi

  echo "ffmpeg download: HTTP ${http_code:-unknown}, type=${content_type:-unknown}, size=${size:-unknown} bytes"
  echo "ffmpeg url: ${url_effective:-$FFMPEG_URL}"

  if [[ "$http_code" != "200" ]]; then
    echo "error: unexpected HTTP status for ffmpeg archive: ${http_code:-unknown}" >&2
    show_download_diagnostics "$archive" "$headers" "$meta"
    return 1
  fi

  if [[ ! -s "$archive" ]]; then
    echo "error: ffmpeg download produced an empty file" >&2
    show_download_diagnostics "$archive" "$headers" "$meta"
    return 1
  fi

  magic="$(od -An -tx1 -N6 "$archive" | tr -d ' \n')"
  if [[ "$magic" != "fd377a585a00" ]]; then
    bytes="$(wc -c < "$archive" | tr -d ' \n')"
    echo "error: ffmpeg download is not an xz archive (magic=$magic, bytes=$bytes)" >&2
    show_download_diagnostics "$archive" "$headers" "$meta"
    return 1
  fi

  if ! tar -tJf "$archive" >/dev/null 2>&1; then
    echo "error: ffmpeg download is not a valid .tar.xz archive" >&2
    show_download_diagnostics "$archive" "$headers" "$meta"
    return 1
  fi

  return 0
}

download_ffmpeg_archive() {
  local archive="$1" headers="$2" meta="$3"
  local attempt
  for attempt in 1 2 3; do
    if fetch_ffmpeg_archive "$archive" "$headers" "$meta"; then
      return 0
    fi
    if [[ "$attempt" -lt 3 ]]; then
      echo "retrying ffmpeg archive download (attempt $((attempt + 1))/3)" >&2
      sleep $((attempt * 2))
    fi
  done
  echo "error: could not download a valid ffmpeg .tar.xz archive after 3 attempts" >&2
  return 1
}

if [[ -n "${ANDILLO_FFMPEG:-}" && -n "${ANDILLO_FFPROBE:-}" ]]; then
  echo "== bundled ffmpeg from ANDILLO_FFMPEG/ANDILLO_FFPROBE"
  copy_ffmpeg "$ANDILLO_FFMPEG" "$ANDILLO_FFPROBE"
elif [[ "$STATIC_FFMPEG" == 1 ]]; then
  mkdir -p "$CACHE"
  STATIC_DIR="$CACHE/ffmpeg-static"
  if [[ ! -x "$STATIC_DIR/ffmpeg" || ! -x "$STATIC_DIR/ffprobe" ]]; then
    echo "== downloading static ffmpeg"
    rm -rf "$STATIC_DIR"
    download_ffmpeg_archive "$FFMPEG_ARCHIVE" "$FFMPEG_HEADERS" "$FFMPEG_META"
    EXTRACT_ROOT="$CACHE/ffmpeg-extract"
    rm -rf "$EXTRACT_ROOT"
    mkdir -p "$EXTRACT_ROOT"
    tar -xJf "$FFMPEG_ARCHIVE" -C "$EXTRACT_ROOT"
    FFMPEG_BIN="$(find "$EXTRACT_ROOT" -maxdepth 3 -type f -path '*/bin/ffmpeg' -print -quit)"
    FFPROBE_BIN="$(find "$EXTRACT_ROOT" -maxdepth 3 -type f -path '*/bin/ffprobe' -print -quit)"
    if [[ -z "$FFMPEG_BIN" || -z "$FFPROBE_BIN" || ! -x "$FFMPEG_BIN" || ! -x "$FFPROBE_BIN" ]]; then
      echo "error: downloaded ffmpeg archive did not contain bin/ffmpeg and bin/ffprobe" >&2
      exit 1
    fi
    mkdir -p "$STATIC_DIR"
    install -m 0755 "$FFMPEG_BIN" "$STATIC_DIR/ffmpeg"
    install -m 0755 "$FFPROBE_BIN" "$STATIC_DIR/ffprobe"
    rm -rf "$EXTRACT_ROOT"
    rm -f "$FFMPEG_ARCHIVE" "$FFMPEG_HEADERS" "$FFMPEG_META"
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
