# Testing

Andillo uses Flutter's test runner, generated local fixtures and a small set of
manual release checks.

## Commands

```bash
tool/make_fixtures.sh
dart format .
flutter analyze
flutter test
flutter build linux --debug
```

Release gate:

```bash
tool/verify_v1.sh
```

`tool/verify_v1.sh` regenerates fixtures, formats, analyzes, runs the full test
suite and builds a Linux release bundle.

## Development-only routes

The hover performance spike is no longer linked from the Home menu. Its route is
registered only in debug builds or when debug tools are explicitly enabled:

```bash
ANDILLO_DEBUG_TOOLS=1 flutter run -d linux
# then open /hover-spike from the app's router (for example via a deep link)
ANDILLO_START_ROUTE=/hover-spike flutter run -d linux
```

Release builds keep the route disabled unless `ANDILLO_DEBUG_TOOLS=1` is set.

## Test layers

| Layer | Location | Covers |
| --- | --- | --- |
| Unit | `test/unit/` | Database/migrations/integrity, library, dictionary, subtitles, media pipeline, SRS, AI, settings, backups, diagnostics, Anki import/export, ASR, update checks, stress budgets |
| Widget | `test/widget/` | Home, dictionary, mining composer, decks, review, library, settings, ASR configuration, AI settings |
| Golden | `test/golden/` | Home screen baseline (`goldens/home_en.png`) |
| Integration | `integration_test/` | Real `media_kit` player smoke test (display required) |
| Fixtures | `test/fixtures/` | Mini Yomitan dictionary, generated video, subtitle formats, AniList and AI SSE fixtures |
| Manual | `docs/MANUAL_GATES.md` | Clean VM AppImage, real player/media, real AI/ASR, Windows, Anki packages, Flatpak/AUR |

The suite uses in-memory drift databases, fake clocks where needed, local mock
HTTP servers and generated media. It does not require network access.

## Fixtures

`tool/make_fixtures.sh` generates:

- a 5-second H.264/AAC MP4 and MKV,
- a Shift_JIS SRT fixture,
- a mini Yomitan dictionary ZIP,
- an MKV with an embedded ASS subtitle track.

Large generated media and the ZIP are gitignored. Tests generate them on demand
when missing.

## Manual smoke checklist

1. **Library** — add a show, add an episode with video + subtitles, play it,
   seek, close and confirm resume; rename the video and verify missing/relink.
2. **Player** — check audio track switching, subtitle offset, speed, fullscreen,
   keyboard shortcuts and embedded subtitle selection.
3. **Dictionary** — import Jitendex or the mini fixture, hover a word, check
   definitions, furigana, kanji, frequency/pitch, known state and “Add to deck”.
4. **Mining** — save a card with audio, image and video; open the media dialog
   and verify statuses, previews and regeneration.
5. **SRS** — run a review session with reveal, ratings, undo, summary and stats.
6. **AI** — configure a provider, stream an explanation, stop/regenerate, try
   the interactive quiz, change thinking effort and verify the key survives a
   restart.
7. **Data** — create a backup, change data, restore the backup, restart and
   verify the restored state; run verify/GC/VACUUM.
8. **Packaging** — run the release bundle and portable package; AppImage should
   be checked on a clean VM without system ffmpeg.

## Player integration test

```bash
tool/make_fixtures.sh
flutter test integration_test/player_smoke_test.dart -d linux
```

This opens the generated 5-second MP4 through the real `media_kit` player. It
needs a display (X11 is the tested path) and is therefore not part of plain
`flutter test`. CI runs it only on a documented desktop/self-hosted gate.

## Performance and stress budgets

`test/unit/performance_test.dart` and `test/unit/stress_test.dart` measure:

- annotation of 100 subtitle lines,
- 100-show / 1200-episode library aggregate queries,
- a 4000-note deck with 4000 cards (queue, browse and stats),
- 5000 subtitle lines across a long timeline.

The tests print timings and assert generous upper bounds so they catch
regressions without being flaky on slow CI machines. These are not a substitute
for the manual long-episode and real-device gates.

## Reliability checks

- `DiagnosticsService.checkIntegrity()` runs `PRAGMA integrity_check` and
  `PRAGMA foreign_key_check`.
- The Data settings section exposes the check and an opt-in diagnostic ZIP with
  logs, counts, platform/ffmpeg info and integrity output — never the database,
  media, AI keys or conversation history.
- Backups remain the recovery path for a corrupted database: restore a ZIP from
  **Settings → Data → Restore**, which is staged and applied on the next launch.

## Known test gaps

See [MANUAL_GATES.md](MANUAL_GATES.md) for the exact procedures. In short:

- Clean-VM AppImage test (no GTK/keyring/system ffmpeg) is still pending.
- Windows build and packaging are built in CI but not verified on real Windows
  hardware.
- Real OpenCode Go/Ollama conversations and real Whisper quality are manual;
  automated tests use mocks/fakes.
- Real Anki shared decks and opening exports in Anki are manual.
- Flatpak/AUR installation is unverified scaffolding.
- The *K-On!* sample used for documentation screenshots is local only and is not
  part of the repository.
