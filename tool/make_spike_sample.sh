#!/usr/bin/env bash
# Generate a small 1080p HEVC 10-bit MKV with two audio tracks and one ASS track.
# Used by the P0.5 player spike. The output is gitignored.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT/test/fixtures/generated"
ASS_FILE="$OUT_DIR/sample.ass"
OUT_FILE="$OUT_DIR/sample_hevc_10bit.mkv"

mkdir -p "$OUT_DIR"

cat >"$ASS_FILE" <<'EOF'
[Script Info]
ScriptType: v4.00+
PlayResX: 1920
PlayResY: 1080
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Default,Noto Sans JP,56,&H00FFFFFF,&H000000FF,&H00000000,&H80000000,0,0,0,0,100,100,0,0,1,2,0,2,80,80,60,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
Dialogue: 0,0:00:00.50,0:00:07.50,Default,,0,0,0,,これはテスト字幕です
EOF

ffmpeg -hide_banner -y \
  -f lavfi -i "testsrc2=size=1920x1080:rate=24" \
  -f lavfi -i "sine=frequency=440:sample_rate=48000" \
  -f lavfi -i "sine=frequency=880:sample_rate=48000" \
  -f ass -i "$ASS_FILE" \
  -t 8 \
  -map 0:v:0 -map 1:a:0 -map 2:a:0 -map 3:s:0 \
  -c:v libx265 -preset ultrafast -crf 28 -pix_fmt yuv420p10le \
  -x265-params log-level=error \
  -c:a aac -b:a 96k \
  -c:s ass \
  -metadata:s:a:0 language=jpn \
  -metadata:s:a:0 title="Japanese tone" \
  -metadata:s:a:1 language=eng \
  -metadata:s:a:1 title="English tone" \
  -metadata:s:s:0 language=jpn \
  -metadata:s:s:0 title="Japanese test subtitles" \
  "$OUT_FILE"

echo "created: $OUT_FILE"
ffprobe -v error -show_entries stream=index,codec_type,codec_name,pix_fmt,channels:stream_tags=language,title -of compact "$OUT_FILE"
ls -lh "$OUT_FILE"
