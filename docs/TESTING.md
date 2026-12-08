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

## Test layers

| Layer | Location | Covers |
| --- | --- | --- |
| Unit | `test/unit/` | Database and migrations, library, dictionary import/deinflection, subtitles, media pipeline, SRS, AI client/prompts/cache, settings, backups, data tools |
| Widget | `test/widget/` | Home, dictionary, mining composer, decks, review, library, settings, AI settings |
| Fixtures | `test/fixtures/` | Mini Yomitan dictionary, generated video, subtitle formats, AniList and AI SSE fixtures |
| Manual | `docs/TESTING.md` and local notes | Player, media generation, AI providers, backup/restore, packaging |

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

## Known test gaps

- Clean-VM AppImage test (no GTK/keyring/system ffmpeg) is still pending.
- Windows build and packaging are not verified on a Windows VM.
- Real OpenCode Go/Ollama conversations are tested manually; automated tests use
  a mock SSE server.
- Full 100-show library and 30-minute episode acceptance runs are still pending.
- The *K-On!* sample used for documentation screenshots is local only and is not
  part of the repository.
