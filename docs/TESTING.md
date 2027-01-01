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
| Unit | `test/unit/` | Database/migrations/integrity, library, dictionary (including kana reading/POS deinflection and kanji-only imports), subtitles, media pipeline, SRS, AI, settings, backups, diagnostics, Anki import/export, ASR, update checks, stress budgets, word notes, background store/rotation, deck backgrounds, Linux firewall helper, quiz generator/scoring/service/clips/translation/migrations/repository |
| Widget | `test/widget/` | Home (including Continue watching slider), dictionary, mining composer, decks, review, library, settings, ASR configuration, AI settings, translation chooser/toggle, word notes/AI notes, background editor, deck background thumbnail, manual show cover, player bound/standalone open-video behaviour, quiz hub/setup/preview and quiz question screen |
| Golden | `test/golden/` | Home screen baseline (`goldens/home_en.png`) |
| Integration | `integration_test/` | Real `media_kit` player smoke test (display required) |
| Fixtures | `test/fixtures/` | Mini Yomitan dictionary, generated video, subtitle formats, AniList and AI SSE fixtures |
| Manual | `docs/MANUAL_GATES.md` | Clean VM AppImage, real player/media, real AI/ASR, phone firewall/PWA, backgrounds, Windows, Anki packages, Flatpak/AUR |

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

1. **Library** — add a show with and without a local cover, add an episode with
   video + subtitles, play it, seek, close and confirm resume; rename the video
   and verify missing/relink.
2. **Player** — check audio track switching, subtitle offset, speed, fullscreen,
   keyboard shortcuts, embedded subtitle selection, a translation track plus
   `T`, and that a library-bound session hides **Open video** and never writes
   progress for a different file.
3. **Dictionary** — import Jitendex or the mini fixture, hover a word, check
   definitions, furigana, kanji, frequency/pitch, known state, “Add to deck” and
   word notes in the popup. Import a kanji-only ZIP such as KANJIDIC and verify
   it appears with a kanji count; check kana lookups (`ごはん`, `おかえりなさい`)
   resolve to the expected entries.
4. **Clip quiz** — open **Sprawdzian** from an episode, choose levels/count/
   types, audio track, subtitle source and offset, scrub the subtitle preview,
   generate a quiz, answer choice/free-form questions, inspect feedback and
   review, verify Shift+hover dictionary lookup in quiz text, replay a saved
   quiz, check results/attempts and delete confirmation; verify kanji questions
   work with Jitendex alone and with KANJIDIC enabled.
5. **Mining** — save a card with audio, image and video; open the media dialog
   and verify statuses, previews and regeneration.
6. **SRS** — run a review session with reveal, ratings, undo, summary and stats.
7. **AI** — configure a provider, stream an explanation, stop/regenerate, try
   the interactive quiz, change thinking effort, run Word/Kanji/Examples/Quiz/
   Draft actions with Shift + right-click, generate an AI word note (including a
   duplicate replace/append), and try a draft card with and without playback
   media. Verify the key survives a restart.
8. **Data** — create a backup, change data, restore the backup, restart and
   verify the restored state including word notes, covers, backgrounds and quiz
   clips/attempts; run verify/GC/VACUUM.
9. **Appearance** — try every background source, mirror, zoom/offset/dim/blur,
   a two-item timed playlist, AniList search set/add and a per-deck background
   in deck browsing, card preview and review.
10. **Phone access** — start the server, open the recommended link on a phone,
    check `/health`, request diagnostics, the responsive card dialog and the UFW
    helper (including cancel/no-polkit paths).
11. **Packaging** — run the release bundle and portable package; AppImage should
    be checked on a clean VM without system ffmpeg.

## Feature visual evidence (2026-12)

These local captures support the manual review of the current feature set. They
are stored outside the published repository and are not bundled into releases.

| Feature | Capture |
| --- | --- |
| Phone access and firewall diagnostics | `.docs/agent-screenshots/features-2026-12/06-phone-access.png` |
| Background editor | `.docs/agent-screenshots/features-2026-12/07-background-editor.png` |
| Background playlist | `.docs/agent-screenshots/features-2026-12/08-background-playlist.png` |
| AniList banner search/results | `.docs/agent-screenshots/features-2026-12/09-background-anilist.png`, `10-background-anilist-results.png` |
| Per-deck background | `.docs/agent-screenshots/features-2026-12/11-deck-background.png` |
| Bound vs standalone player | `.docs/agent-screenshots/features-2026-12/12-player-bound.png`, `13-player-standalone.png` |
| Translation chooser/active/hidden | `.docs/agent-screenshots/features-2026-12/14-translation-chooser.png`, `17-translation-active.png`, `18-translation-hidden.png` |
| Whisper ready state | `.docs/agent-screenshots/features-2026-12/15-whisper-ready.png` |
| AI panel and draft media | `.docs/agent-screenshots/features-2026-12/19-ai-panel.png`, `20-ai-draft-media.png` |
| Word notes and AI note generation | `.docs/agent-screenshots/features-2026-12/21-word-note-editor.png`, `22-word-note-ai.png`, `23-word-note-ai-examples.png`, `24-word-notes.png` |
| Manual show cover | `.docs/agent-screenshots/features-2026-12/05-add-show-cover.png` |
| Responsive PWA on a phone | `.docs/agent-screenshots/features-2026-12/25-pwa-mobile-list.png`, `26-pwa-mobile-detail.png` |
| Clip quiz setup, preview, question and dictionary hover | `docs/screenshots/quiz-hub.webp`, `quiz-preview.webp`, `quiz-question.webp`, `quiz-hover.webp` |

## New automated coverage

- `test/unit/word_note_repository_test.dart` and `test/unit/backup_service_test.dart`
  cover word-note CRUD, AI duplicate lookup and backup/restore of word notes and
  `backgrounds/`.
- `test/unit/background_store_test.dart`, `background_rotation_test.dart` and
  `deck_background_test.dart` cover imports, playlist rotation, schema v9
  migration and deck background persistence.
- `test/widget/player_translation_chooser_test.dart`,
  `player_translation_toggle_test.dart`, `player_open_video_test.dart`,
  `player_settings_asr_test.dart` and `player_asr_generation_test.dart` cover the
  player and ASR additions.
- `test/widget/word_notes_widget_test.dart`, `word_note_ai_test.dart`,
  `ai_action_test.dart` and `ai_draft_media_test.dart` cover word notes, tutor
  action preservation, Shift + right-click and draft media.
- `test/unit/linux_firewall_service_test.dart` and
  `test/widget/mobile_server_widget_test.dart` cover UFW detection, pkexec/
  askpass/terminal fallbacks and the diagnostics UI.
- `test/widget/add_show_cover_test.dart`, `background_editor_test.dart`,
  `deck_options_background_test.dart` and `decks_background_thumbnail_test.dart`
  cover the library/background UI additions.
- `test/unit/quiz_generator_test.dart`, `quiz_scoring_test.dart`,
  `quiz_service_test.dart`, `quiz_repository_test.dart`,
  `quiz_translation_service_test.dart`, `quiz_migration_test.dart` and
  `quiz_clip_service_test.dart` cover clip quiz generation, grading, AI
  translation, persistence, migrations and clip extraction;
  `test/widget/quiz_hub_screen_test.dart` and `quiz_screen_test.dart` cover the
  setup/preview, question, feedback and summary flows.
- `test/unit/dictionary_annotation_boundary_test.dart` covers kana-reading
  lookups and POS-validated deinflection; `dictionary_importer_test.dart` covers
  kanji-only (KANJIDIC) imports. `test/widget/dictionary_widget_test.dart`
  covers quiz Japanese text with Shift-hover and button tap pass-through.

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
  automated tests use mocks/fakes. A 31-second Japanese clip was verified with
  whisper.cpp, but a full episode remains a manual gate.
- Real phone access over a physical Wi-Fi/Ethernet link, the UFW helper with a
  real polkit agent and the full-screen PWA dialog are manual.
- Real Anki shared decks and opening exports in Anki are manual.
- Flatpak/AUR installation is unverified scaffolding.
- The *K-On!* sample used for documentation screenshots is local only and is not
  part of the repository.
