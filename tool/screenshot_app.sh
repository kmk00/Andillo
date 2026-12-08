#!/usr/bin/env bash
# Capture the Andillo window to a PNG.
#
# Usage:
#   tool/screenshot_app.sh <output.png> [width] [height]
#
# Requires: X11 (DISPLAY), xdotool, ImageMagick (import/identify).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="${ANDILLO_BIN:-$ROOT/build/linux/x64/debug/bundle/andillo}"
OUT="${1:-$ROOT/.docs/screenshots/andillo-$(date +%Y%m%d-%H%M%S).png}"
WIDTH="${2:-}"
HEIGHT="${3:-}"
LOG="${TMPDIR:-/tmp}/andillo-screenshot.log"

if [[ ! -x "$BIN" ]]; then
  echo "error: binary not found: $BIN" >&2
  echo "run: flutter build linux --debug" >&2
  exit 1
fi

if [[ -z "${DISPLAY:-}" ]]; then
  echo "error: DISPLAY is not set (X11 required)" >&2
  exit 1
fi

for cmd in xdotool import identify; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "error: missing command: $cmd" >&2
    exit 1
  fi
done

mkdir -p "$(dirname "$OUT")"

"$BIN" >"$LOG" 2>&1 &
pid=$!

cleanup() {
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
}
trap cleanup EXIT

wid=""
for _ in $(seq 1 40); do
  if ! kill -0 "$pid" 2>/dev/null; then
    break
  fi
  for candidate in $(xdotool search --pid "$pid" 2>/dev/null); do
    name="$(xdotool getwindowname "$candidate" 2>/dev/null || true)"
    if [[ "$name" == "Andillo" ]]; then
      wid="$candidate"
      break
    fi
  done
  if [[ -n "$wid" ]]; then
    break
  fi
  sleep 0.25
done

if [[ -z "$wid" ]]; then
  echo "error: app window not found" >&2
  tail -20 "$LOG" >&2 || true
  exit 1
fi

# Let window_manager apply its initial size before we override it.
sleep 2

if [[ -n "$WIDTH" && -n "$HEIGHT" ]]; then
  xdotool windowsize "$wid" "$WIDTH" "$HEIGHT"
  sleep 0.8
fi

# Give Flutter time to decode the large PNG assets and paint the first frame.
sleep 3
import -window "$wid" "$OUT"
identify "$OUT"
echo "screenshot: $OUT"
