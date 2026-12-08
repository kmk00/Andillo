# Test fixtures

This directory contains small, deterministic fixtures used by unit and
integration tests. Application code must not import these files.

## Layout

```
test/fixtures/
├── ai/                  # OpenAI-compatible SSE / models responses
├── anilist/             # AniList GraphQL responses
├── dictionary/
│   ├── mini_dict.zip    # generated Yomitan v3 dictionary
│   └── src/             # source JSON used to build the ZIP
├── generated/           # generated media / Shift_JIS SRT (gitignored)
├── subtitles/           # ASS/SRT/VTT fixtures, overlap
└── media/               # optional hand-made media (gitignored)
```

## Regenerate

```bash
tool/make_fixtures.sh
```

The script creates:

- `generated/sample_5s.mp4` — 5 s, 640×360 H.264/AAC test pattern
- `generated/sample_5s.mkv` — remux of the MP4
- `generated/shift_jis.srt` — Shift_JIS encoded subtitles (for P1.6)
- `dictionary/mini_dict.zip` — 10 terms, 10 kanji, frequency/pitch metadata

Media and Shift_JIS files are gitignored. The mini dictionary ZIP is committed
so tests can run without invoking ffmpeg unless media is needed. Rebuild the ZIP
explicitly with `tool/make_fixtures.sh --force`.

## Dictionary fixture

`mini_dict.zip` follows the Yomitan v3 layout: `index.json`,
`term_bank_1.json`, `kanji_bank_1.json`, `meta_bank_1.json`. It includes one
structured-content definition (映画) for renderer tests and frequency/pitch
metadata.

## Mock HTTP

`ai/` contains SSE/chunk fixtures; `anilist/` contains a GraphQL response.
`test/helpers/mock_http_server.dart` can serve them from a loopback server.
