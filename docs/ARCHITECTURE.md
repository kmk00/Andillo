# Architecture

Andillo is a local-first Flutter desktop application. It has no backend and no
cloud dependency; SQLite, media files and settings live in the application
support directory.

## Runtime overview

```text
Flutter UI (Riverpod + go_router)
        │
        ├── drift / SQLite  ── library, dictionary, notes, cards, reviews, AI cache
        ├── media_kit/libmpv ── video playback and audio tracks
        ├── ffmpeg/ffprobe ─── clips, thumbnails, embedded subtitle extraction,
        │                        ASR audio extraction
        ├── Anki SQLite/ZIP ── .apkg import/export and media
        ├── whisper CLI ────── optional local ASR subtitle generation
        ├── LAN HTTP server ── read-only token-gated phone card browser
        └── HTTP (optional) ── AI providers and GitHub update check
```

`media_kit` is pinned to a fork that bundles libmpv and FFmpeg through build
hooks. The player renders subtitles itself, not through mpv, so dictionary
tokens can be interactive.

## Layers

| Layer | Location | Responsibility |
| --- | --- | --- |
| App shell | `lib/app/` | `MaterialApp`, crocodile theme, routing, locale, generated l10n |
| Core | `lib/core/` | Database, subtitles, dictionary, media pipeline, FSRS, settings |
| Features | `lib/features/` | Library, player, dictionary, mining, decks, review, AI, settings |
| Shared | `lib/shared/` | Reusable widgets such as card definition rendering |

Feature code is split into `data/`, `domain/` and `presentation/` where useful.
UI code depends on repositories/services through Riverpod providers.

## Data flow

### Library and playback

1. A show is added manually, through AniList, or by importing a folder.
2. The library scanner parses filenames, groups episodes and pairs subtitles.
3. Episodes store video paths, duration, progress and thumbnail paths.
4. The player opens the video with `media_kit`, resumes from `last_position_ms`
   and saves progress periodically.
5. External subtitle files are parsed by Andillo. Embedded text tracks are
   extracted to a temporary ASS file with `ffmpeg`, then parsed by the same
   subtitle pipeline.

### Dictionary

1. Yomitan ZIP files are imported into `dictionary_sources`, `dict_terms` and
   `dict_kanji` tables in a transaction.
2. The deinflector expands inflected forms using bundled rules.
3. The scanner finds the longest dictionary matches in a line.
4. The annotator adds furigana, known-word state and ranked definitions.
5. The popup renders structured content, frequency, pitch and kanji metadata.

### Mining and media

1. A dictionary match becomes a `MiningDraft` with sentence, timestamp and audio
   track information.
2. The composer writes a note, cards and tags in one transaction.
3. Media jobs are queued for audio, image and optional video.
4. `ffmpeg` writes clips into a content-addressed media store.
5. SHA-256 deduplication and `ref_count` keep repeated clips shared; GC removes
   unreferenced assets.

### SRS

1. `FsrsAdapter` maps card state to the `fsrs` package.
2. The scheduler builds the daily queue with limits, day cutover and sibling
   burying.
3. `ReviewSession` handles reveal, answer, undo and summary.
4. Reviews are persisted in `reviews`; statistics aggregate from cards and
   reviews.

### AI tutor

1. An AI profile stores provider, base URL, model, parameters and a key
   reference. The key itself lives in the system keychain.
2. `PromptBuilder` creates a context payload from the current line, previous
   lines, selected word and dictionary senses.
3. `OpenAiCompatibleClient` streams `POST /chat/completions` over SSE.
4. Responses are cached by prompt version and context hash, and threads are
   stored per line/action.
5. `reasoning_effort` is sent when the profile sets a thinking level.

### Read-only phone browser

1. `Settings → Phone access` starts `MobileCardServer` on a configurable port,
   bound to the LAN interface.
2. `MobileCardExportService.buildHtml()` produces the same self-contained HTML
   used by the file export, with card text and images embedded.
3. Every route is gated by a random token path segment; the server only answers
   `GET`/`HEAD` and has no mutation endpoints.
4. The same route serves a PWA manifest, an app icon and a service worker. The
   screen shows LAN and loopback URLs, and the server stops from the UI or on
   app exit.
5. This is a browser companion, not a synced native app. See `docs/MOBILE.md`.

## Storage layout

Under the application support directory:

```text
andillo.sqlite     # drift schema v9
media/             # generated audio, image and video clips
covers/            # AniList covers
backgrounds/       # user-selected custom/URL app backgrounds
thumbnails/        # episode thumbnails
generated-subtitles/ # optional ASR SRT tracks, per episode
logs/              # rotating application logs
backups/           # ZIP backups created by the app
```

The database stores library, dictionary, notes, cards, reviews, media metadata,
word notes, AI threads/cache and settings. AI keys are stored separately in the system
keychain.

### App background

Settings → Appearance lets users replace the default rotating mirrored banner
collage with a single image. Sources are the library collage (`mirror`, the
default), a local JPG/PNG/WebP copied into `backgrounds/`, an explicit http(s)
image URL downloaded into `backgrounds/`, or a show banner/cover from the
library (falling back to the cached AniList banner). The same editor can search
AniList by title and download a result banner into `covers/` without adding
another API dependency. Downloads only happen on an explicit button press and
are capped at 20 MB with magic-byte validation. Zoom, horizontal/vertical
offset, dimming and blur are persisted preferences and apply to every source;
missing or corrupt files fall back to the built-in gradient.

Single images can opt into the collage's mirror effect (`background.mirror`),
which repeats the image in alternating vertically flipped rows. A persisted
background playlist (`background.playlist`, stored as JSON in `app_settings`)
can hold local, URL, library and AniList items. When rotation is enabled and at
least two files still exist, a shared Riverpod timer advances the playlist at
`background.rotationSeconds` (10 s – 30 min, default 30 s); reduced motion
disables automatic rotation, and missing files are skipped. Playlist images live
in `backgrounds/` or `covers/`, both of which are included in ZIP backups and
staged restores. Imported Anki packages are read from a temporary SQLite file;
exported packages are built the same way and never touch the live database
directly.

Decks can also carry their own background. `decks.background_path` (schema v9)
points at an imported file stored as `backgrounds/deck_<deckId>.<ext>`; the deck
options dialog validates and imports it through `BackgroundStore`. While a deck
is selected in the deck browser, open in card preview, or being reviewed,
`activeDeckBackgroundProvider` exposes its path and `BannerBackdrop` prefers it
over the global image/playlist/collage. The global zoom, offset, dim, blur and
mirror preferences still apply, and a missing file falls back to the normal
global background. Deck options are edited in the same dialog as the FSRS
settings.

Subtitle tracks carry optional JSON metadata (`meta_json`, schema v7). ASR tracks
set `origin=asr`, provider, model, language and segment count so the UI can
regenerate/delete them while treating the result as a normal track everywhere
else.

## Security and privacy

- No telemetry or managed accounts. Optional manual snapshot sync can write a
  backup ZIP to a user-managed folder or WebDAV server; it is not real-time
  multi-device sync.
- AI is optional and receives text context only.
- API keys are never written to SQLite or logs.
- Backups exclude logs, API keys and user-imported fonts.
- Media and database files remain under the user's application data directory.

## Design constraints

- Linux desktop is the primary target; Windows packaging exists but is not
  verified.
- The player must keep subtitle text selectable for dictionary lookup, so mpv
  subtitle rendering is disabled in favour of Andillo's overlay.
- Bitmap subtitles are not supported by the overlay.
- Large dictionaries and media generation run through isolates/subprocesses so
  the UI remains responsive.
- The app must remain usable offline; AI and AniList are optional online
  features.
