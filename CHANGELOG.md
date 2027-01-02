# Changelog

## 1.6.1 — 2027-01-02

### Clip quiz ("Sprawdzian")
- Cloze questions now use the inflected form from the clip as the correct
  answer (e.g. `残っています` instead of dictionary `残る`) and inflect the
  three distractors into the same grammatical form. The explanation shows both
  the in-clip form and the dictionary headword.

## 1.6.0 — 2027-01-01

### Clip quiz ("Sprawdzian")
- Question count can now be set up to **100** (5, 10, 15, 20, 30, 50, 100).
  When the episode does not contain enough material for the requested count,
  the generator returns as many distinct questions as it can build instead of
  stopping at one question per clip.
- Subsequent quizzes for the same episode avoid repeating questions that were
  already asked and reuse previously missed questions (~20% of the quiz when
  available) so problem items are revisited automatically. If fresh material
  runs out, remaining slots are filled with the maximum available review
  questions.

## 1.5.1 — 2027-01-01

### Script view
- Dictionary hover in the episode script now requires holding **Shift**, matching
  the player and quiz behaviour; plain hover no longer opens the lookup popup.
- The script mini player now detects the episode's audio tracks, prefers the
  Japanese track by default and lets the learner switch audio tracks (for example
  English vs. Japanese), matching the quiz preview.

## 1.5.0 — 2027-01-01

### Clip quiz ("Sprawdzian")
- Fixed word-meaning choices using part-of-speech tags (e.g. “noun”) instead
  of dictionary meanings; glossary extraction now skips tags and examples.
- Free-response reference answers use clean meanings and clearly mark when no
  translation subtitle is available.
- Added a subtitle offset control (ms, ± buttons and text field) in the quiz
  setup before generation so clips and listening focus fragments are cut with
  the same offset as the player. The offset is saved with the quiz and reused
  as the default for the next quiz on that episode (schema v14 adds
  `quizzes.subtitle_offset_ms`).
- Added a mini preview player in the quiz setup: play/pause, scrub slider,
  previous/next subtitle line buttons and a live subtitle overlay (Japanese +
  translation if available) that updates immediately when the offset changes.
- Quiz setup now lets the learner choose the **audio track** used by clips and
  the preview player (Japanese is preferred by default when available), and the
  **subtitle source**: any existing subtitle track, a newly imported subtitle
  file, or subtitles generated from Whisper transcription using the selected
  audio track. Choices are saved with the quiz; schema v15 adds
  `quizzes.audio_track` while the selected subtitle track uses
  `quizzes.source_track_id`.
- Quiz Japanese text and answer choices no longer dim or underline known
  words; dictionary lookups in the quiz now require holding **Shift** while
  hovering.
- Single-kana stutter/interjection fragments (e.g. the `ど` from `ど… どうも`
  or `あ` from `あ… あの時？`) are no longer accepted as target vocabulary.
- Quiz generation now strips fansub speaker labels (`（四葉）`, `(Yotsuba)`)
  and skips useless onomatopoeia/filler-only lines such as `むむむむ…`,
  `ドキドキ`, `ああ～ッ` or `うーん`, so they no longer become questions.
- Level filtering now targets words from the selected JLPT levels without
  discarding lines that merely contain harder supporting words, so a 20-question
  N5 quiz can use 20 different clips (easier clips are still preferred first).
- Every clip is used by at most one question; duplicate clips, questions and
  target words are no longer generated.
- Clips have a longer lead-in/tail so the first word is not cut off.
- Listening questions play the whole utterance first and then the fragment
  containing the target word, with a manual “Play fragment” control.
- Quiz summary and saved quiz history include a “Questions and clips” preview
  with the clip for each question.
- When an episode has no translation subtitle track, quiz generation asks the
  active AI profile (if available) for translations of the whole utterances and
  stores them with the quiz, so feedback, missed-question cards and the review
  list show the full translation. Generation still works offline when AI is
  unavailable or fails.
- New **Sprawdzian** mode for every library episode: short video clips are cut
  from the episode with `ffmpeg` and turned into a generated quiz.
- Mixable JLPT levels (N5–N1), question count and eight task types: ABCD word
  meaning, writing what a scene is about, translation, kanji meaning, listening
  word choice, reading, cloze and true/false.
- Free-form answers show a model answer, keywords and a heuristic hint before
  the learner confirms the grade.
- Every generated quiz (questions + clip paths) and every completed attempt
  (answers + score) is saved locally. Saved quizzes can be replayed with the
  same clips or regenerated as a new quiz.
- Added `quizzes` and `quiz_attempts` tables (schema v13). Generated clips live
  in `quizzes/` and are included in ZIP backups and restores.
- Japanese text in quiz prompts, choices, transcripts, answers and the question
  preview now supports dictionary hover lookups; answer buttons still select on
  click. Quiz screen typography is 20% larger for easier reading.
- Kanji-meaning questions work with term-only dictionaries such as Jitendex:
  when no kanji bank is installed, kanji meanings and distractors are derived
  from single-character dictionary entries.

### Home
- **Continue watching** on the home screen is now a draggable horizontal slider
  with a visible scrollbar and previous/next arrow buttons (up to 20 entries).
- Each continue-watching card has a remove button; removing clears the saved
  resume position without deleting the episode or watched statistics, and the
  snackbar offers an Undo action.

### Dictionary
- Kanji-only Yomitan dictionaries such as KANJIDIC (ZIP with `kanji_bank_*`
  but no `term_bank_*`) now import successfully.
- Kana input now resolves through dictionary readings (`ごはん` → `ご飯`,
  `おかえりなさい` → `お帰りなさい`) and deinflection respects part-of-speech
  tags, so lookups no longer split valid words or pick bogus deinflected
  matches (e.g. `はんでき` → `はぶ`, `します` → `しる`).

## 1.4.6 — 2026-12-21

### Card media job recovery
- The app now resumes the media job queue directly when it starts, so jobs
  left in `running` after closing or crashing during clip generation are reset
  to `pending` and processed. Previously the resume listener was not invoked
  at startup, leaving the "Generating card…" indicator spinning forever.
- Processing the queue also recovers orphaned `running` jobs before draining
  pending work.

## 1.4.5 — 2026-12-21

### Card media generation
- Image clips now seek before decoding (`-ss` before `-i`) and skip audio,
  matching audio and video clips. Previously thumbnails for 4K AV1 videos
  decoded from the start of the file and hit the two-minute timeout, were
  retried three times and blocked the media queue behind them, so the
  "Generating card…" indicator appeared stuck.

### Packaging
- Linux packaging now downloads the static FFmpeg archive from
  BtbN/FFmpeg-Builds on GitHub. johnvansickle.com started returning an HTML
  anti-bot challenge page with HTTP 200 instead of the .tar.xz archive.

## 1.4.4 — 2026-12-21

### Windows packaging and card clip generation
- Windows release archives now bundle `ffmpeg.exe` and `ffprobe.exe` in
  `bin/`, so audio, image and video clips for cards are generated without a
  separate FFmpeg installation.
- The Windows package script downloads and validates a static FFmpeg build when
  neither `ANDILLO_FFMPEG`/`ANDILLO_FFPROBE` nor tools on `PATH` are available,
  and fails instead of silently publishing a bundle without them.
- FFmpeg lookup now splits Windows `PATH` on `;`, looks for `.exe`, `.cmd` and
  `.bat` executables, and matches environment variable names
  case-insensitively.

## 1.4.3 — 2026-12-21

### Player
- Disabled hardware decoding for AV1 on Linux. media_kit's bundled libmpv
  could select `vdpau-copy` for AV1, spinning the mpv core thread at 100% CPU
  and freezing the whole app on 4K AV1 YouTube imports. AV1 now uses software
  `libdav1d`, while HEVC/VP9/H.264 keep hardware decoding.

## 1.4.2 — 2026-12-10

### Subtitles, JLPT and script view
- External subtitle files added with "Add episode" or folder import are now
  parsed and cached in `subtitle_lines` on first use. Previously only the file
  path was stored, so the player worked but JLPT analysis and the script view
  incorrectly reported that there were no subtitles.
- `getPrimaryTrack` falls back to the first subtitle track when an older import
  or YouTube caption was stored without the primary flag.
- YouTube caption tracks are now marked as primary on import.
- Subtitle loading auto-detects UTF-8, Shift-JIS and EUC-JP, including a UTF-8
  BOM, so legacy external subtitles show correctly.

## 1.4.1 — 2026-12-10

### Player and mining
- Media clips generated while mining from the player now respect the active
  subtitle offset. Clip start/end use video time (subtitle time minus offset),
  matching the subtitle overlay and line-seek logic, so the beginning/end of
  the line is no longer cut off when subtitles are shifted.
- AI draft cards created from the player use the same corrected range.
- Cards mined before this fix may need their media regenerated.

## 1.4.0 — 2026-12-10

### JLPT
- JLPT vocabulary analysis for a whole show or a single episode: per-level
  unique/known/unknown word counts, coverage and vocabulary share, plus a
  persisted word list with readings and example lines.
- Difficulty score (1.0–5.0) and label derived from the JLPT level distribution
  and the unknown-word ratio.
- JLPT-aware practice exams generated from the analysed media: meaning,
  reading and cloze questions with four choices, level and question-count
  selection, instant feedback, keyboard shortcuts and a score summary.
- New `JLPT` action on the show detail screen and in the episode menu. Episodes
  without Japanese subtitles show an explicit empty state.

### Study and library
- Local Ollama profiles now use a longer, configurable connect timeout and
  give actionable errors instead of always timing out.
- Fixed duplicate AI profiles when using “Fetch models” before saving.
- The daily goal can be enforced as a session limit, with presets and a
  progress header in review.
- Listening cards play prompt audio before reveal, with replay and a fallback
  to the video soundtrack.
- Review cards use a calmer card-type/tag metadata header instead of bordered
  pills.
- Notes can be moved between decks in bulk with undo.
- Dictionary-origin cards default to word recognition; the player mining flow
  remembers the last deck and tags for the viewing session.
- New episode script view with a mini player, dictionary hover, known-word
  marking and mining from subtitle lines.
- Japanese YouTube search/import through yt-dlp with Japanese subtitle
  preference and Whisper fallback.

### Mascot and gamification
- Achievements, coins, a mascot gallery/shop and a progress screen.
- 10 px breathing room above the AI tutor reaction bubble.

## 1.3.2 — 2026-12-10

### AI tutor
- The tutor's reaction stickers are now animated WebP clips (16 clips grouped
  by expression: happy, love, approval, thinking, shy, sad, annoyed and sleepy)
  instead of static PNGs. Both the header avatar and the large reaction sticker
  animate; the PNG set is used automatically when reduced motion is enabled.
  The main-menu mascot is unchanged.

## 1.3.1 — 2026-12-09

### AI tutor
- Show the completed-answer reaction sticker as a large bottom-right anchor
  above the AI panel composer, with the mascot's short status message directly
  above it as a speech bubble pointing at the mascot, instead of a small badge
  next to the header bubble.

## 1.3.0 — 2026-12-09

### Onboarding and study workflow
- Resumable first-run setup wizard: language, dictionary, library, AI and ready
  steps; skippable and reopenable from Settings.
- Leech detection with suspend/reset actions, bulk note actions, exact duplicate
  merge, saved card-browser views and a daily study plan from the real queue.
- AI tutor now uses local note-aware context, cheap/balanced/thorough presets,
  token caps/cost display, saved prompt presets, profile instructions and
  confirmed AI card drafts.

### Immersion and accessibility
- Optional pause-on-dictionary-lookup and line-loop/shadowing mode in the player.
- AI tutor mascot stickers and localized speech bubbles, with a disable setting.
- AI tutor now rotates through 44 sorted crocodile reaction stickers (neutral,
  happy, love, approval, thinking, shy, sad, annoyed, shocked, sleepy) and shows
  a larger reaction sticker with every completed answer and error instead of two
  static mascot images.
- App-wide banner backdrop with darker overlay/blur and liquid-glass surfaces.
- Reduced motion, high contrast, UI text scale and improved keyboard/semantic
  labels across primary flows.

### Cloud sync and mobile browsing
- Cloud-folder snapshot sync: upload a full backup to a user cloud folder, view
  status and stage a restore for the next start.
- Self-hosted WebDAV snapshot sync (Nextcloud/ownCloud/generic): Basic auth,
  PROPFIND/HEAD status, PUT upload and GET restore. Passwords stay in the system
  keychain; non-localhost plain HTTP is rejected. See `docs/SYNC.md`.
- Read-only mobile card export as a self-contained HTML file with search, card
  detail, definitions, tags, source and embedded images.
- Phone access: start a token-gated HTTP card browser on the LAN from Settings,
  copy the phone link, and add it to the home screen with the included manifest
  and mobile meta tags. The server is read-only, stops from the UI or on app
  exit, and is documented as a browser companion rather than a native app in
  `docs/MOBILE.md`.

### Word notes and AI study aids
- Added the `word_notes` table (schema v8) with manual and AI notes keyed by
  dictionary expression. Notes appear in the dictionary popup, card preview and
  review card view and are included in ZIP backups and snapshot sync.
- Markdown word-note editor with preview and shortcuts: `Ctrl+B`, `Ctrl+I`,
  `Ctrl+Shift+X`, `Ctrl+K`, `Ctrl+E`, `Ctrl+Shift+1/2/3` and `Ctrl+Shift+U`.
- AI note generation from the editor with word/kanji/examples/quiz/translate
  categories, an optional custom prompt and existing-note context. Saving an AI
  answer for the same word/action offers replace, append or cancel.
- Word notes store AI action/profile/context metadata and can be saved directly
  from the AI tutor.
- AI tutor keeps Word/Kanji/Examples/Quiz/Draft card actions when the selected
  word changes; `Shift + right-click` on a subtitle word runs the current action.
  Added a subtle Shift-hover token highlight and a second hint paragraph.
- Examples now returns usage examples with readings and translations instead of
  grammar/form analysis. AI card drafts include local source metadata and can
  queue audio/image/video media, with a text-only fallback when no source is
  available.

### Player subtitles and Whisper
- Embedded text tracks can be used as a second translation subtitle. The chooser
  filters bitmap tracks, shares the session extraction cache with the primary
  track, rejects the primary track and supports external translation files.
- `T` toggles translation visibility; translation offset controls sit in the
  subtitle toolbar.
- Library-bound playback hides **Open video** and only writes progress when the
  loaded file matches the bound episode. Standalone playback still opens local
  files.
- Whisper generation is available from player settings when no subtitle track
  exists. Library episodes call `generateForEpisode`, register a normal track and
  select it immediately; standalone videos use a temporary SRT. Existing
  generated tracks offer replace/keep, and generation pauses playback with
  progress/cancel. Missing CLI/model links to subtitle settings.
- Manually verified a local `whisper.cpp` setup
  (`~/.local/opt/whisper.cpp/whisper-cli` with
  `ggml-large-v3-turbo-q5_0.bin`): a 31-second file produced 15 Japanese
  segments in about 22 seconds.

### Phone access firewall and PWA
- Physical-interface filtering with a recommended Wi-Fi/Ethernet link and a
  same-subnet hint; loopback, Docker, veth, VPN and Tailscale addresses are
  hidden.
- Token-free `/health` reachability probe and token-gated diagnostics for bind
  address, request count, last request time/IP/path.
- Linux firewall helper for UFW: detection, explicit `pkexec ufw allow`, a
  `zenity`/`kdialog` sudo askpass dialog, terminal fallback and copyable manual
  `sudo ufw allow 8642/tcp`.
- Responsive phone UI: scrollable/safe-area layout, full-screen card dialog,
  service worker cache v2 and an updated PWA manifest.

### Background editor and library UI
- App background editor with banner-collage, local image, image URL and library
  show sources; the mirror toggle applies to every single-image source and to
  playlist items.
- Timed background playlist with add/remove, source labels and a configurable
  10 s – 30 min rotation interval. Reduced motion disables rotation.
- AniList banner search can set a result as the background or add it to the
  playlist.
- Per-deck background images (schema v9 `decks.background_path`) set from deck
  options, shown as a deck-list thumbnail and used as the active backdrop in the
  deck browser, card preview and review. Files live under `backgrounds/`.
- Manual Add show accepts an optional JPG/PNG/WebP cover with preview, header
  validation and stable storage under `covers/`.
- Card preview arrow spacing and library-card bottom text inset were adjusted;
  the Hover spike was removed from Home and is debug-only behind
  `ANDILLO_DEBUG_TOOLS=1`.
- The internal PDF guide layout was compacted from 22 to 16 pages.

### Data and schema
- Schema v8 adds `word_notes`; schema v9 adds nullable `decks.background_path`.
  Both use in-place migrations.
- Backups now explicitly include `covers/` and `backgrounds/` alongside the
  database and media.

### Anki interoperability
- Import `.apkg` packages with decks, notes, cards, tags, media and best-effort
  scheduling; dry-run preview with duplicate skip/update and warnings.
- Export a deck/subtree to a valid `.apkg` with media, scheduling and review
  history. Mapping and limitations are documented in `docs/ANKI.md`.
- Uses the existing `sqlite3` and `archive` dependencies; modern zstd
  `collection.anki21b` is supported when `zstd` is available.

### Local ASR subtitles
- Optional “Generate subtitles (ASR)” action for episodes without subtitles.
- whisper.cpp / OpenAI Whisper CLI detection, user-selected model, ffmpeg audio
  extraction, progress and cancellation.
- Generated tracks are registered as normal subtitle tracks with `meta_json`
  origin/provider/model/language metadata; regeneration replaces the old track.
- Missing CLI/model produces an explicit “not installed” dialog; nothing is
  faked. See `docs/ASR.md`.

### Reliability and diagnostics
- Database integrity + foreign-key check in Settings → Data.
- Opt-in diagnostic ZIP export with logs, counts, platform/ffmpeg and integrity
  output; no database, media, AI keys or conversations.
- Added stress budgets for 100-show libraries, 4000-card decks and 5000-line
  subtitles; fixed SRT parsing for 3+ digit hours.
- Added a home-screen golden, settings widget coverage and a real `media_kit`
  integration smoke test (manual display gate).

### Distribution and updates
- GitHub Actions: CI (Linux analyze/test/build, Windows build) and a tagged
  release workflow producing Linux/Windows artifacts with SHA-256 checksums.
- In-app update check against the latest GitHub release (no auto-download).
- Flatpak/AUR scaffolding, release and manual-gate documentation.
- Schema v7 adds `subtitle_tracks.meta_json`.
- Version bumped to 1.3.0+8.

### Player and library
- Home menu now uses a rotating collage of AniList banners from the library, mirrored across the background with a dark overlay and a subtle blur.
- Embedded text subtitles: detect tracks with `ffprobe`, extract them with
  `ffmpeg`, render them through the Andillo overlay and switch them from the
  player settings.
- Player keyboard shortcuts for play/pause, ±15 s and ±10 s seeking, subtitle
  line navigation, volume, mute, speed, fullscreen and help.
- `Ctrl+T` toggles the AI tutor panel; `Shift+T` opens it and explains the
  current subtitle line.
- Card generation progress is shown in the player.
- Home “Study” card now shows real due/new counts from the review queue.
- Default window size increased to 1600×900.
- Playback resume and library polish.

### AI
- Per-profile thinking effort (`default`, `off/none`, `low`, `medium`, `high`,
  `max`) sent as `reasoning_effort`.
- Interactive quiz mode with clickable multiple-choice answers, feedback,
  explanations and a “Next question” action.
- Fixed AI profile helper text overlap in the profile editor.

### Dictionary and mining
- Card definitions are formatted from structured glossary content.
- “Add to deck” in the dictionary popup is clickable again.
- Dictionary and library seed tools accept custom ZIP/folder paths.

### Review and decks
- Card preview browser with thumbnails.
- Card definitions render as Markdown in review.
- Deck menu opens deck options instead of deleting the deck.

### Documentation
- Rewritten public README with feature overview, screenshots and release notes.
- Added public architecture and testing documentation.
- Added curated screenshots using a local *K-On!* sample episode.

## 1.2.2 — 2026-12-08

- Naprawiono „Add to deck” w popupie słownika: przycisk jest znów klikalny
  (Shift+hover → popup → dodanie słowa/wyrażenia do talii).
- Stopka popupu zawija akcje zamiast przepełniać się przy wąskim panelu.

## 1.2.1 — 2026-12-08

- OpenCode Go: wysyłany jest stabilny `x-opencode-session` i własny User-Agent.
- „Wyjaśnij kwestię” nie dokleja już zaznaczonego słowa z poprzedniej akcji.
- Usunięto ryzyko pokazywania starej odpowiedzi z historii; cache nadal działa
  tylko dla identycznego kontekstu.

## 1.2.0 — 2026-12-08

- Miniatury odcinków: losowa klatka z wideo zapisywana jako WebP.
- Automatyczne generowanie miniatur dla nowych/importowanych odcinków oraz
  brakujących miniatur przy wejściu w serial.
- Miniatury w liście odcinków i akcje „Generate thumbnail” / „Generate all thumbnails”.
- Schemat DB v6: `library_episodes.thumbnail_path` z migracją.

## 1.1.0 — 2026-12-08

- Pauza w playerze: podpowiedź i tryb przeglądania napisów.
- Hover nad słowem z przytrzymanym **Shift** otwiera słownik Yomitan
  (definicje, czytanie, deinfleksja, kanji, freq/pitch).
- Podczas odtwarzania hover nie otwiera popupu; po pauzie działa stabilnie.
- Kliknięcie tokena nadal otwiera/pinuje słownik.

## 1.0.2 — 2026-12-08

- Biblioteka odświeża się po powrocie z ekranu serialu, więc usunięty show znika od razu.
- Usuwanie notatki natychmiast usuwa ją z listy (optymistycznie) i pokazuje błąd, jeśli DB odmówi.
- Talie odświeżają liczniki po powrocie z sesji powtórek.

## 1.0.1 — 2026-12-08

- Home „Study” otwiera menu talii zamiast od razu sesji powtórek.
- Dodano spójny przycisk Home w taliach, powtórkach, bibliotece, statystykach, ustawieniach, słowniku i AI.
- Po zakończeniu sesji można wrócić do menu głównego z ekranu talii.

## 1.0.0 — 2026-12-08

Pierwsze wydanie Andillo — lokalnej aplikacji do immersyjnej nauki japońskiego.

### Biblioteka i odtwarzacz
- Biblioteka seriali z okładkami, wyszukiwaniem, filtrami i sortowaniem.
- AniList GraphQL, cache okładek offline, ręczne dodawanie seriali.
- Import folderów z parserem nazw i parowaniem napisów (`.ass`/`.srt`/`.vtt`).
- Odcinki, postęp oglądania, „Continue watching”, missing video i relink.
- Player media_kit z HEVC 10-bit, wyborem audio, napisami ASS/SRT/VTT i offsetem.

### Słownik
- Import Yomitan ZIP (Jitendex/JMdict/KANJIDIC), kanji, frequency i pitch.
- Deinflekcja, skaner, furigana, hover popup, znane słowa.
- Structured-content, wiele źródeł, priorytety, zarządzanie słownikami.

### Mining i media
- Kompozytor kart z podglądu słownika, typy kart i tagi.
- Audio AAC, WebP i wideo H.264 540p przez ffmpeg.
- Magazyn SHA-256 z dedupe, `ref_count`, GC i kolejką jobów.
- Podgląd/regeneracja/usuwanie mediów, backup ZIP.

### SRS
- FSRS z kolejką dzienną, limitami, day cutover, sibling bury i undo.
- Ekran powtórki z mediami, furiganą, skrótami i podsumowaniem.
- Opcje talii, statystyki, prognoza 30 dni i heatmapa.

### AI
- Profile OpenAI-compatible: OpenCode Go, Ollama, LM Studio, custom.
- Klucze w systemowym keychain, streaming SSE, stop/regenerate/copy.
- Akcje line/word/kanji/translate/examples/quiz, cache 30 dni i historia.
- Panel AI w playerze i „Ask AI” w popupie słownika.

### Ustawienia i dane
- Język EN/PL, motyw krokodyla, fonty napisów z importem.
- Edytor skrótów, opcje playera/wideo/SRS/AI.
- Data tools: usage, GC, verify, VACUUM, reset.
- Backup/restore ze stagingiem przy starcie, diagnostyka i rotacja logów.
- Linux: portable `tar.gz` i AppImage. Windows: skrypt pakujący w `tool/`.

### Znane ograniczenia
- Mobile review, Anki `.apkg` i sync są poza v1.
- Windows nie był zweryfikowany na tej maszynie.
- AppImage wymaga testu na czystym systemie.
- P1.4–P1.14 (pełny docelowy player/UI biblioteki) są częściowo oparte na
  spike'u playera; P1.3 Library UI dostarczono w P6.
