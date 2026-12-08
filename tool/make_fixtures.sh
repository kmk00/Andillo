#!/usr/bin/env bash
# Generate local media fixtures and the mini Yomitan dictionary.
# Run from anywhere; paths are resolved from the repo root.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/test/fixtures/generated"
DICT_SRC="$ROOT/test/fixtures/dictionary/src"
DICT_ZIP="$ROOT/test/fixtures/dictionary/mini_dict.zip"

mkdir -p "$OUT" "$DICT_SRC"

echo "== video: 5s H.264/AAC MP4"
ffmpeg -hide_banner -loglevel error -y \
  -f lavfi -i "testsrc2=size=640x360:rate=24" \
  -f lavfi -i "sine=frequency=440:sample_rate=48000" \
  -t 5 -shortest \
  -c:v libx264 -preset ultrafast -crf 30 -pix_fmt yuv420p \
  -c:a aac -b:a 96k \
  "$OUT/sample_5s.mp4"

echo "== video: remux MKV"
ffmpeg -hide_banner -loglevel error -y \
  -i "$OUT/sample_5s.mp4" \
  -c copy \
  "$OUT/sample_5s.mkv"

echo "== video: MKV with embedded ASS subtitles"
ffmpeg -hide_banner -loglevel error -y \
  -f lavfi -i "testsrc2=size=640x360:rate=24" \
  -f lavfi -i "sine=frequency=440:sample_rate=48000" \
  -f ass -i "$ROOT/test/fixtures/subtitles/spike.ass" \
  -t 8 \
  -map 0:v:0 -map 1:a:0 -map 2:s:0 \
  -c:v libx264 -preset ultrafast -crf 30 -pix_fmt yuv420p \
  -c:a aac -b:a 96k \
  -c:s ass \
  -metadata:s:s:0 language=jpn \
  -metadata:s:s:0 title="Japanese" \
  "$OUT/sample_embedded_subs.mkv"

echo "== subtitles: Shift_JIS SRT"
python3 - "$OUT/shift_jis.srt" <<'PY'
import sys
from pathlib import Path
text = (
    "1\n"
    "00:00:00,000 --> 00:00:02,000\n"
    "こんにちは、世界。\n\n"
    "2\n"
    "00:00:02,000 --> 00:00:04,000\n"
    "これはシフトJISのテストです。\n"
)
Path(sys.argv[1]).write_bytes(text.encode("shift_jis"))
PY

echo "== dictionary: mini Yomitan ZIP"
if [[ ! -f "$DICT_ZIP" || "${1:-}" == "--force" ]]; then
  python3 - "$DICT_SRC" "$DICT_ZIP" <<'PY'
import os
import sys
import zipfile

src, out = sys.argv[1], sys.argv[2]
names = ["index.json", "term_bank_1.json", "kanji_bank_1.json", "meta_bank_1.json"]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as archive:
    for name in names:
        path = os.path.join(src, name)
        if not os.path.exists(path):
            raise SystemExit(f"missing dictionary source: {path}")
        archive.write(path, name)
print(f"wrote {out}")
PY
else
  echo "exists: $DICT_ZIP (use --force to rebuild)"
fi

echo "== fixtures ready"
ls -lh "$OUT/sample_5s.mp4" "$OUT/sample_5s.mkv" "$OUT/shift_jis.srt" "$DICT_ZIP"
