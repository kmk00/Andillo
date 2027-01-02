<p align="center">
  <img src="assets/images/app_icon.png" alt="Andillo logo" width="148" height="148">
</p>

<h1 align="center">Andillo</h1>

<p align="center">
  <strong>Local-first desktop app for immersive Japanese learning.</strong>
</p>

Watch anime with Japanese subtitles, hover words for dictionary lookups, mine
sentences into media-rich flashcards, review them with FSRS, and ask an optional
AI tutor for context-aware explanations.

<p align="center">
  <img src="docs/screenshots/player-bound.webp" alt="Andillo player with K-ON! episode, Japanese subtitles, heatmap and dictionary hover" width="920">
</p>

<p align="center">
  <strong>Version 1.6.1+21</strong> · Linux desktop · Flutter 3.50.2 · Dart 3.14.2
</p>

> The screenshots use *K-On!* and *Gotoubun no Hanayome* episodes with Japanese
> subtitles as local sample media. Video and subtitle files are **not** included
> in this repository.

## Screenshots

All captures come from the current desktop build using the user's own K-ON! and
*Gotoubun no Hanayome* library, Japanese subtitles, Jitendex/KANJIDIC
dictionaries, word notes and the user's background artwork. Images are published
as compact WebP files in [`docs/screenshots/`](docs/screenshots/).

### Core workflow

<table>
<tr>
<td width="50%"><img src="docs/screenshots/home.webp" alt="Home with Continue watching slider" width="100%"><br><sub><b>Home</b> — Continue watching slider with arrows and remove buttons, daily study status and the feature menu.</sub></td>
<td width="50%"><img src="docs/screenshots/library.webp" alt="Library grid with real covers" width="100%"><br><sub><b>Library</b> — real covers, search, filters, optional manual cover and bottom-inset titles.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/show-detail.webp" alt="Show detail" width="100%"><br><sub><b>Show detail</b> — AniList metadata, episodes, subtitles, clip quiz entry and progress.</sub></td>
<td><img src="docs/screenshots/composer.webp" alt="Card composer" width="100%"><br><sub><b>Card composer</b> — word, reading, sentence, translation, card types, media and deck.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/review.webp" alt="FSRS review" width="100%"><br><sub><b>Review</b> — FSRS session with media, heatmap and reveal controls.</sub></td>
<td><img src="docs/screenshots/stats.webp" alt="Statistics" width="100%"><br><sub><b>Statistics</b> — review forecast, retention and deck activity.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/dictionary.webp" alt="Dictionary management" width="100%"><br><sub><b>Dictionary</b> — Jitendex/KANJIDIC-style sources, priorities, updates and lookup preview.</sub></td>
<td><img src="docs/screenshots/settings.webp" alt="Settings" width="100%"><br><sub><b>Settings</b> — appearance, subtitles, playback, SRS, AI, data and shortcuts.</sub></td>
</tr>
</table>

### Player and subtitles

<table>
<tr>
<td width="50%"><img src="docs/screenshots/player-bound.webp" alt="Library-bound player" width="100%"><br><sub><b>Library-bound player</b> — episode scope, Japanese subtitles, heatmap and no “Open video” replacement.</sub></td>
<td width="50%"><img src="docs/screenshots/player-standalone.webp" alt="Standalone player" width="100%"><br><sub><b>Standalone player</b> — local file opening stays available outside library episodes.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/translation-chooser.webp" alt="Translation subtitle chooser" width="100%"><br><sub><b>Translation chooser</b> — external file or embedded text tracks; bitmap PGS/DVD tracks filtered out.</sub></td>
<td><img src="docs/screenshots/translation-active.webp" alt="Translation subtitles active" width="100%"><br><sub><b>Translation active</b> — second track below the primary line with its own offset and clear action.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/translation-hidden.webp" alt="Translation hidden with T" width="100%"><br><sub><b>Toggle with T</b> — hides only the translation; primary subtitles and dictionary hover keep working.</sub></td>
<td><img src="docs/screenshots/whisper.webp" alt="Whisper from player settings" width="100%"><br><sub><b>Whisper</b> — generate subtitles from player settings when no track exists; installed CLI/model is detected.</sub></td>
</tr>
</table>

### Clip quiz ("Sprawdzian")

<table>
<tr>
<td width="50%"><img src="docs/screenshots/quiz-hub.webp" alt="Clip quiz setup" width="100%"><br><sub><b>Quiz setup</b> — JLPT levels, question count, eight task types, audio track and subtitle source.</sub></td>
<td width="50%"><img src="docs/screenshots/quiz-preview.webp" alt="Quiz subtitle preview and offset" width="100%"><br><sub><b>Subtitle preview</b> — offset controls and a mini player to check subtitle sync before generating clips.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/quiz-question.webp" alt="Clip quiz question" width="100%"><br><sub><b>Question</b> — short video clip with four-choice or free-form tasks and instant feedback.</sub></td>
<td><img src="docs/screenshots/quiz-hover.webp" alt="Dictionary hover inside a quiz" width="100%"><br><sub><b>Dictionary in quiz</b> — Shift+hover on Japanese quiz text opens full dictionary definitions, readings and kanji.</sub></td>
</tr>
</table>

### AI tutor and word notes

<table>
<tr>
<td width="50%"><img src="docs/screenshots/ai-tutor.webp" alt="AI tutor panel" width="100%"><br><sub><b>AI tutor</b> — actions, preserved selection and the Shift + right-click hint.</sub></td>
<td width="50%"><img src="docs/screenshots/ai-draft.webp" alt="AI card draft" width="100%"><br><sub><b>AI card draft</b> — source, definitions, notes and media options; falls back to text without a source.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/word-notes.webp" alt="Word notes on a card" width="100%"><br><sub><b>Word notes</b> — notes attached to the dictionary word, visible in card preview and review.</sub></td>
<td><img src="docs/screenshots/word-note-editor.webp" alt="Word note editor" width="100%"><br><sub><b>Note editor</b> — Markdown, live preview and the full shortcut list.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/word-note-ai.webp" alt="AI note generation" width="100%"><br><sub><b>AI note generation</b> — Word/Kanji/Examples/Quiz/Translate categories plus a custom prompt.</sub></td>
<td><img src="docs/screenshots/word-note-examples.webp" alt="AI word examples" width="100%"><br><sub><b>Examples</b> — three usage sentences with readings and translations, not a form analysis.</sub></td>
</tr>
</table>

### Library, decks and backgrounds

<table>
<tr>
<td width="50%"><img src="docs/screenshots/decks.webp" alt="Decks with per-deck thumbnail" width="100%"><br><sub><b>Decks</b> — deck list with the K-ON! background thumbnail and study plan.</sub></td>
<td width="50%"><img src="docs/screenshots/deck-background.webp" alt="Deck background editor" width="100%"><br><sub><b>Deck background</b> — choose, preview or remove the image used while browsing and reviewing that deck.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/card-preview.webp" alt="Card preview" width="100%"><br><sub><b>Card preview</b> — arrow spacing, dictionary details and word notes.</sub></td>
<td><img src="docs/screenshots/add-show-cover.webp" alt="Manual show cover" width="100%"><br><sub><b>Manual cover</b> — optional local JPG/PNG/WebP with preview and validation.</sub></td>
</tr>
<tr>
<td><img src="docs/screenshots/background-editor.webp" alt="Background editor" width="100%"><br><sub><b>Background editor</b> — mirror, zoom, position, dim and blur; the K-ON! cover is the selected background.</sub></td>
<td><img src="docs/screenshots/background-playlist.webp" alt="Background playlist" width="100%"><br><sub><b>Playlist</b> — saved backgrounds with automatic rotation and a configurable interval.</sub></td>
</tr>
<tr>
<td colspan="2"><img src="docs/screenshots/background-anilist-results.webp" alt="AniList banner search" width="100%"><br><sub><b>AniList search</b> — find an anime banner and set it as the background or add it to the playlist.</sub></td>
</tr>
</table>

### Phone access and PWA

<table>
<tr>
<td width="50%"><img src="docs/screenshots/phone-access.webp" alt="Phone access with firewall helper" width="100%"><br><sub><b>Phone access</b> — recommended LAN interface, <code>/health</code>, request diagnostics and the UFW firewall helper.</sub></td>
<td width="50%"><img src="docs/screenshots/pwa-mobile-list.webp" alt="Mobile PWA card list" width="100%"><br><sub><b>Mobile list</b> — responsive card list with safe-area padding and real scrolling.</sub></td>
</tr>
<tr>
<td colspan="2"><img src="docs/screenshots/pwa-mobile-detail.webp" alt="Mobile PWA card detail" width="100%"><br><sub><b>Mobile detail</b> — full-screen dialog with independently scrolling content and a sticky close button.</sub></td>
</tr>
</table>

## What Andillo does

Andillo combines the tools usually spread across a video player, a dictionary
extension, Anki and a chat window into one local desktop workflow:

1. **Watch** local anime with Japanese subtitles and a dictionary on hover.
2. **Mine** a word or sentence into a card with audio, an image and an optional
   video clip.
3. **Review** cards with FSRS, including media and furigana.
4. **Ask** an optional AI tutor about the current line, word, kanji or grammar.
5. Keep everything **local**: SQLite, media files, settings and backups.

There is no account, managed cloud service or telemetry. Optional snapshot sync
uses a folder you control or your own WebDAV server; AI is optional and only
receives text context.

## Features

### Library and playback

- Local library with covers, search, filters, sorting and a **Continue watching**
  horizontal slider (up to 20 entries, arrow buttons, scrollbar and per-card
  remove with Undo).
- Manual show creation with an optional local JPG/PNG/WebP cover, plus AniList
  GraphQL search with cached covers.
- Folder import with filename parsing, recursive scanning, subtitle pairing and
  duplicate skipping.
- Episode thumbnails generated from video frames and stored as WebP.
- Episode progress, resume, finished state, missing-file detection and relink.
- Player built on `media_kit`/libmpv with HEVC 10-bit support, multiple audio
  tracks, seeking, volume, speed and fullscreen.
- External subtitles: `.ass`, `.ssa`, `.srt`, `.vtt`.
- Embedded text subtitles: detects tracks with `ffprobe`, extracts them with
  `ffmpeg` and renders them through Andillo’s own overlay. Bitmap subtitles
  (PGS/DVD) are intentionally not supported.
- **Translation subtitles:** a second embedded text track or external file can
  be shown below the primary line. The chooser filters bitmap tracks, reuses
  extracted files from a session cache and refuses to reuse the primary track.
  `T` shows or hides the translation at any time.
- Subtitle offset, previous/next line navigation and an interactive shortcuts
  help dialog.
- **Optional local ASR:** generate Japanese subtitles for media without any
  subtitles using a configured whisper.cpp/OpenAI Whisper CLI. Generation is
  available from Show detail and from player settings; library episodes register
  a normal persistent track, while standalone videos use a temporary SRT.
  Missing binaries or models produce an explicit "not installed" state with a
  link to settings, never a fake track. See [docs/ASR.md](docs/ASR.md).
- Library-bound playback is scoped to its episode: **Open video** is hidden and
  progress is only written when the loaded file matches the bound episode.
  Standalone sessions still open local files normally.
- **Episode script view:** synchronized line list with a sticky mini player,
  Japanese audio preference with manual audio-track switching, subtitle-track
  switching, unknown/not-mined filters, mark-known/mine/copy line actions and
  Shift+hover dictionary lookups.
- Keyboard shortcuts: `Space`/`K` play-pause, `←`/`→` ±15 s, `J`/`L` ±10 s,
  `A`/`D` subtitle lines, `T` translation visibility, `F` fullscreen, `Esc` exit
  fullscreen, `M` mute, `[`/`]` speed, `Shift+T` explain the current line with
  the AI tutor, `H`/`?` help.

### Yomitan dictionary

- Import Yomitan ZIP dictionaries such as Jitendex, JMdict and KANJIDIC — including
  kanji-only dictionaries (ZIP with `kanji_bank_*` but no `term_bank_*`).
- Background import through an isolate with progress and cancellation.
- Multiple dictionary sources with enable/disable, priority and deletion.
- Deinflection rules validate the matched part of speech, kana lookups resolve
  through dictionary readings (`ごはん` → `ご飯`, `おかえりなさい` →
  `お帰りなさい`) and longest-prefix scanning ranks multiple dictionaries.
- Furigana, structured-content rendering, kanji metadata, frequency and pitch.
- Hover/click popup with definitions, deinflection chain, copy, “Mark known”
  and “Add to deck”.
- Known words are dimmed in subtitles and previews.
- Demo fixture and seeding tools for development.

### Word notes

- Notes attached to a dictionary expression, independent of mined cards.
- Shown in the dictionary popup, card preview and review card view.
- Markdown editor with a live preview and shortcuts: `Ctrl+B` bold, `Ctrl+I`
  italic, `Ctrl+Shift+X` strikethrough, `Ctrl+K` link, `Ctrl+E` code,
  `Ctrl+Shift+1/2/3` headings and `Ctrl+Shift+U` bullet.
- AI note generation from the editor: choose word/kanji/examples/quiz/translate,
  add an optional custom prompt and insert the Markdown into the note.
- AI answers can be saved directly from the tutor; duplicate AI notes for the
  same word and action offer replace, append or cancel.
- Notes store their AI action/profile/context metadata and are included in
  backups and snapshot sync through the SQLite database.

### Mining and media

- Card composer pre-filled from the player or dictionary popup.
- Editable word, reading, sentence, translation, notes, deck and tags.
- Card types: sentence recognition, listening, word recognition and cloze.
- Audio is generated by default; image and 540p/720p video are optional.
- `ffmpeg`/`ffprobe` pipeline with audio AAC, WebP images and H.264 video.
- Content-addressed media store: SHA-256 deduplication, atomic writes,
  `ref_count`, garbage collection and a persistent job queue.
- Media dialog with statuses, previews, sizes, regeneration and per-role delete.
- Deck tree, note search, tag filters and saved filters.
- **Anki interoperability:** import `.apkg` decks/notes/tags/media with a
  dry-run preview, duplicate skip/update and best-effort scheduling; export a
  deck or subtree back to a `.apkg` with media and review history. See
  [docs/ANKI.md](docs/ANKI.md).

### FSRS review

- FSRS scheduling with four ratings, learning/relearning steps and retention.
- Daily queue with new/review limits, day cutover, new-card order and sibling
  burying.
- Review screen with reveal, media, furigana, interval previews, keyboard
  shortcuts, undo and a session summary.
- Card preview browser with thumbnails.
- Deck options UI and card actions: suspend, bury, reset and set due.
- Statistics: due/new counts, retention, average time, 30-day forecast and
  heatmap.

### JLPT study

- JLPT vocabulary coverage for a whole show or a single episode, computed from
  its Japanese subtitle track and the imported dictionary.
- Per-level (N5–N1) unique/known/unknown word counts, coverage and share of the
  episode vocabulary, plus a browsable word list with readings and examples.
- A difficulty score and label derived from the level distribution and the
  unknown-word ratio.
- Dictionary JLPT tags are used when present; a bundled community word list
  (MIT, based on Jonathan Waller's lists) provides an offline fallback.
- Practice exams generated from the analysed episode/show: meaning, reading and
  cloze questions with four choices, level/count selection, instant feedback,
  keyboard shortcuts and a score summary.
- Open from the show detail screen or an episode menu; episodes without
  subtitles show a clear empty state.

### Clip quiz ("Sprawdzian")

- Episode-level quiz mode that cuts short video clips from the video with
  `ffmpeg` and asks questions about each clip.
- Setup chooses mixable JLPT levels (N5–N1), question count, the eight task
  types, the audio track used for clips/preview, and the subtitle source: any
  existing track, a newly imported subtitle file or subtitles generated from
  Whisper transcription. The shared subtitle offset is saved with the quiz.
- Mini subtitle preview player in setup: play/pause, scrub slider, previous/next
  subtitle line and live Japanese + translation overlay to verify sync before
  generating clips.
- Eight task types: ABCD word meaning, writing what the scene is about,
  translation, kanji meaning, listening word choice, reading, cloze and
  true/false. Speaker labels and filler/onomatopoeia-only lines are skipped;
  each clip is used at most once.
- Listening questions play the whole utterance first and then the focus
  fragment containing the target word. Free-form answers show a model answer,
  keywords and a heuristic suggestion, then let the learner confirm the grade.
  When no translation track exists, the active AI profile can translate
  utterances during generation; offline generation still works.
- The whole quiz UI uses slightly larger typography, and Japanese prompts,
  choices, transcripts, answers and previews support **Shift+hover** dictionary
  lookups without spoiling reading questions (furigana stays off in the quiz).
- Kanji-meaning questions work with term-only dictionaries such as Jitendex —
  if no kanji bank is installed, meanings/distractors are derived from
  single-character dictionary entries — and with a full KANJIDIC import.
- Generated quizzes and every completed attempt (answers and score) are saved
  locally; replay the same quiz with its clips, inspect results, review the
  “Questions and clips” list or generate a new one. Generated clips live in
  `quizzes/` and are included in ZIP backups.
- Open **Sprawdzian** from the episode row or episode menu.

### AI tutor

- OpenAI-compatible profiles: OpenCode Go, Ollama, LM Studio and custom.
- API keys stored in the system keychain, never in SQLite or logs.
- Streaming SSE responses with stop, regenerate, copy and clear.
- Context-aware actions: explain line, explain word, kanji breakdown,
  translation, examples, quiz, card draft and free-form questions.
- **Interactive quiz mode:** structured multiple-choice questions with clickable
  answers, immediate feedback, explanations and a “Next question” action.
- **Card draft:** the tutor proposes an editable expression, reading, sentence,
  translation, definitions and notes, then saves a normal card only after
  confirmation. Inside the player, the draft also offers audio, image and video
  generation from the current playback source; without a playback source it
  saves as a text-only card with a clear warning.
- Word/Kanji/Examples/Quiz/Draft actions are preserved when the selected word
  changes; `Shift + right-click` on a subtitle word runs the current action
  directly. A subtle Shift-hover highlight and a second hint paragraph make the
  gesture discoverable.
- The Examples action returns usage examples with readings and translations
  instead of grammar/form analysis.
- **Thinking effort per profile:** default/provider, off/none, low, medium, high
  and max. Sent as `reasoning_effort` when configured.
- 30-day response cache and per-line/action conversation history.
- AI panel in the player and “Ask AI” from the dictionary popup; answers can be
  saved as word notes.
- 44-expression crocodile reaction sticker set for the AI tutor, grouped by
  mood and rotated by tutor state (idle, thinking, answer, quiz feedback, error).
- Animated WebP reactions replace the static tutor stickers when motion is
  allowed; the PNG set remains as the reduced-motion fallback.
- `Ctrl+T` toggles the tutor panel; `Shift+T` opens it and explains the current
  subtitle line.

### Settings, data and release

- English/Polish UI, dark crocodile theme and bundled Japanese fonts.
- App background editor: banner collage, local image, downloaded image URL or a
  show banner/cover from the library, plus a timed playlist and AniList banner
  search. Zoom, position, dim, blur and a mirror toggle apply to every
  single-image source and to playlist items. Decks can override the global
  background with their own image.
- First-run onboarding wizard, resumable from Settings.
- Snapshot sync to a user-managed cloud folder or a self-hosted WebDAV server
  (Nextcloud/ownCloud): upload a full backup, inspect remote size/timestamp and
  stage a restore on the next start. See [docs/SYNC.md](docs/SYNC.md).
- Read-only mobile card export: one self-contained HTML file with search, card
  detail, definitions, tags and embedded images.
- Phone access: a token-gated LAN card server with physical-interface filtering,
  a recommended Wi-Fi/Ethernet link, a token-free `/health` probe, request
  diagnostics, a same-subnet warning and a Linux UFW helper (pkexec, zenity or
  kdialog password dialog, terminal fallback and the manual `ufw` command). The
  responsive PWA has safe-area padding, a full-screen card dialog, a service
  worker shell cache and a home-screen manifest. It is a browser companion, not
  a native mobile app; see [docs/MOBILE.md](docs/MOBILE.md).
- Subtitle size/font, custom font import, furigana and playback preferences.
- SRS, dictionary, AI and library settings in one place.
- Review shortcut editor with conflict detection.
- Data tools: media usage, verify, GC, VACUUM, clear AI cache/history and reset.
- Backup ZIP with manifest, SQLite database, media, covers and backgrounds;
  staged restore on the next launch.
- Diagnostics, log rotation, copy-to-clipboard and “Open data folder”.
- Database integrity check, sync/foreign-key report and opt-in diagnostic ZIP
  export (no database, media, AI keys or conversations).
- **In-app update check** against the latest GitHub release, with a link to the
  release page and no automatic download.
- Linux release bundle, portable `tar.gz`, AppImage and checksums; Flatpak/AUR
  scaffolding. Windows packaging script and CI build are prepared but **not
  verified on a real Windows machine**.

## Tech stack

- **Flutter 3.50.2 / Dart 3.14.2**
- `material_ui` for Material widgets
- `media_kit` fork with bundled libmpv/FFmpeg
- `drift` + SQLite (schema v15: JLPT analysis in v12, clip quizzes in v13,
  quiz subtitle offset in v14 and audio track in v15)
- `ffmpeg`/`ffprobe` for media clips, thumbnails and embedded subtitle extraction
- `fsrs` for scheduling
- `riverpod` for state, `go_router` for navigation
- `flutter_secure_storage` for AI keys
- `intl` / ARB for English and Polish UI

## Requirements

- Linux desktop (X11 or Wayland; X11 is the tested path).
- Flutter 3.50.2 / Dart 3.14.2.
- `clang`, `cmake`, `ninja`, `pkg-config`, GTK 3, libsecret, libepoxy.
- `ffmpeg` and `ffprobe` for media generation and thumbnails. Release packages
  can bundle static binaries.
- A system keyring for AI API keys (gnome-keyring, kwallet, etc.).

On CachyOS/Arch:

```bash
sudo pacman -S --needed base-devel clang cmake ninja pkgconf gtk3 \
  libmpv libsecret libepoxy ffmpeg
```

> `media_kit` is pinned to a fork that bundles libmpv/FFmpeg through build hooks.
> A system libmpv is useful for diagnostics but is not required at runtime.

## Quick start

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build
flutter run -d linux
```

Run the checks:

```bash
tool/make_fixtures.sh
dart format .
flutter analyze
flutter test
```

Useful development routes:

```bash
ANDILLO_START_ROUTE=/library flutter run -d linux
ANDILLO_START_ROUTE=/dictionary flutter run -d linux
ANDILLO_START_ROUTE=/decks flutter run -d linux
ANDILLO_START_ROUTE=/review/all flutter run -d linux
ANDILLO_START_ROUTE=/stats flutter run -d linux
ANDILLO_START_ROUTE=/settings flutter run -d linux
ANDILLO_START_ROUTE=/settings/phone flutter run -d linux
ANDILLO_START_ROUTE=/settings/ai flutter run -d linux
```

### Demo data

Import the bundled mini dictionary or a real Yomitan ZIP into the app database:

```bash
dart run tool/seed_dictionary.dart [sqlite-path] [yomitan-zip]
```

Import a folder of local media into a show library:

```bash
dart run tool/seed_library.dart [sqlite-path] [media-folder]
```

These helpers are intended for local development, demos and screenshots.

## Installation

Download the artifact for your platform from the latest GitHub release:

- **AppImage (Linux, recommended fallback):** `Andillo-x86_64.AppImage` —
  `chmod +x`, then run it. No installation required.
- **Portable Linux bundle:** `andillo-linux-x86_64.tar.gz` — extract and run
  `./andillo`; bundled `ffmpeg`/`ffprobe` live in `bin/`.
- **Windows:** `andillo-windows-x64.zip` — extract and run `andillo.exe`.
  Windows support is still a manual verification target.
- **Flatpak/AUR:** scaffolding is in `packaging/`; see
  [docs/RELEASING.md](docs/RELEASING.md). These routes are not yet published or
  verified on a clean machine.

Every release publishes `SHA256SUMS-linux.txt` and
`SHA256SUMS-windows.txt`. Settings → About → **Check for updates** compares the
installed version with the latest GitHub release and links to its page.

## Release

Building locally:

```bash
# Linux: portable tar.gz + AppImage (and static ffmpeg)
tool/package_linux.sh

# Windows (PowerShell with Flutter + Visual Studio C++ workload)
./tool/package_windows.ps1
```

Pushing a `v*` tag runs `.github/workflows/release.yml`, which checks formatting,
analysis and tests, builds Linux and Windows artifacts, computes checksums and
publishes a GitHub release. See [docs/RELEASING.md](docs/RELEASING.md).

## Project structure

```text
lib/
├── app/          # MaterialApp, theme, routing, localization
├── core/         # database, subtitles, dictionary, media, SRS, settings
├── features/     # library, player, dictionary, quiz, word notes, mining, decks, review, AI, settings
└── shared/       # shared widgets

assets/           # fonts, images and bundled dictionary rules
test/             # unit, widget and fixture tests
tool/             # fixture, seed, screenshot and packaging scripts
docs/             # public architecture, testing and screenshots
```

## Data and privacy

- All user data stays on the machine, under the application support directory:
  SQLite database, `media/`, `covers/`, `backgrounds/`, `quizzes/`,
  `thumbnails/`, `generated-subtitles/`, `logs/` and `backups/`.
- AI keys live in the system keychain. They are never written to SQLite or logs.
- AI requests send text context only (line, previous lines, selected word and
  dictionary definitions); no video, audio or file paths are sent. AI card
  drafts can use local playback metadata to queue media generation, but that
  metadata stays on the machine.
- Backups contain the database, media, covers, backgrounds and generated quiz
  clips. They do **not** contain logs, API keys or user-imported fonts. Word
  notes and quiz attempts are part of the database.
- No telemetry or managed accounts. Optional snapshot sync writes a backup ZIP
  to a folder or WebDAV server chosen by the user.

## Known limitations

- Linux desktop is the primary target. The Windows packaging script is prepared
  but has not been verified on a Windows VM.
- Mobile review and live multi-device sync are out of scope for the current
  release. The read-only LAN/PWA browser is a companion to the desktop app, not
  the native mobile app or a live sync protocol.
- Snapshot sync is whole-database upload/restore: no incremental merge or
  conflict resolution.
- WebDAV sync is tested against a loopback mock server, not a live
  Nextcloud/ownCloud install. The remote folder must already exist.

- Anki import/export has documented mapping limits: modern zstd
  `collection.anki21b` needs `zstd`, rich templates/deck options are not
  imported, and exporting one Andillo note with multiple card types produces
  multiple Anki notes.
- ASR is foreground-only, requires a user-provided Whisper CLI/model, has no
  automatic model download or real-time generation, and remains a manual quality
  gate. Standalone-video tracks are temporary and are not added to the library;
  only library episodes persist them under `generated-subtitles/`.
- Phone access is plain HTTP on the LAN. The app detects UFW and offers an
  explicit firewall helper, but it never changes firewall rules on its own; the
  user still has to confirm the polkit/sudo prompt.
- AppImage has been smoke-tested on the development machine, not on a clean VM
  without GTK/keyring.
- Bitmap subtitles (PGS/DVD) cannot be rendered by the custom overlay; external
  or embedded text subtitles are required for dictionary hover.
- Some full manual acceptance scenarios (100-show libraries, 30-minute episode
  runs, clean-VM AppImage) are still pending.
- The *K-On!* and *Gotoubun no Hanayome* screenshots are documentation examples
  only. The repository does not distribute the episodes or subtitle files.

## Public documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Testing](docs/TESTING.md)
- [Phone access](docs/MOBILE.md)
- [Cloud snapshot sync](docs/SYNC.md)
- [Anki interoperability](docs/ANKI.md)
- [Local ASR subtitles](docs/ASR.md)
- [Releasing](docs/RELEASING.md)
- [Manual release gates](docs/MANUAL_GATES.md)
- [Changelog](CHANGELOG.md)
- [Screenshots](docs/screenshots/)

Internal planning notes are kept locally in `.docs/` and are intentionally not
published.
