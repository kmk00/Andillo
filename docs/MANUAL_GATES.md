# Manual release gates

These checks cannot run in the Linux CI container used for this work. They are
release gates, not optional polish. Record the date, OS version, GPU/driver and
result in the release PR.

## 1. Real media_kit player (Linux desktop)

```bash
tool/make_fixtures.sh
flutter test integration_test/player_smoke_test.dart -d linux
```

On a desktop with X11 (tested path) or Wayland:

- open a real episode, seek ±10/15 s, pause/resume, change speed and volume,
- switch audio tracks, load external and embedded subtitles, toggle fullscreen,
- load a second embedded track as translation, check the primary-track conflict,
  bitmap filtering, extraction cache, offset controls and `T` show/hide,
- close during playback and confirm resume,
- confirm a library-bound player hides **Open video** and does not write progress
  for a different file, while a standalone player can still open local files,
- verify that the generated ASR track can be selected as primary.

The automated smoke test opens the 5-second fixture, waits for libmpv and taps
play. It needs a display; it is not part of `flutter test`.

## 2. Clean-VM AppImage

- Fresh VM/user account without GTK dev packages, keyring entries, system ffmpeg
  or prior Andillo data.
- Run `Andillo-x86_64.AppImage` directly (no `--appimage-extract`).
- Add a show, play, hover a word, mine a card, run a review and create a backup.
- Verify bundled `ffmpeg`/`ffprobe` are used (About → ffmpeg path) with system
  ffmpeg removed.
- Verify AI keys fall back gracefully when no keyring is available and the app
  does not lose the rest of the data directory.

## 3. Windows 11

Run on real Windows 11 with Flutter, Visual Studio "Desktop development with
C++" and the Windows 10/11 SDK:

```powershell
flutter pub get
flutter test
./tool/package_windows.ps1
```

Then verify, at minimum:

- launch from `dist\andillo-windows-x64.zip` on a clean account,
- `media_kit`/libmpv playback, audio tracks, subtitles and fullscreen,
- bundled `bin\ffmpeg.exe` / `ffprobe.exe` discovery and clip/thumbnail/WebP
  generation,
- SQLite/drift writes and the app-support data path, covers, banners,
  backgrounds, word notes, backups, staged restore and secure AI key storage,
- file pickers, folder import, subtitle pairing and relink,
- keyboard shortcuts and window management,
- AniList HTTPS and AI streaming,
- Anki import/export,
- `dist\andillo-windows-x64.zip` opens on another machine without Flutter.

Windows CI builds and runs a portable test subset, but does not prove the above.

## 4. ASR quality and performance

With a real whisper.cpp/OpenAI Whisper CLI and model:

- a 24-minute episode with Japanese speech: generation completes, cancel works,
  partial output is removed and regeneration replaces the old track,
- generated subtitles line up with speech and are usable for dictionary hover
  and mining,
- CPU/GPU usage and time are recorded,
- missing binary/model states show an explicit error (no fake completion).

Verified local setup: `~/.local/opt/whisper.cpp/whisper-cli` with
`ggml-large-v3-turbo-q5_0.bin`. A 31-second clip produced 15 Japanese segments in
about 22 seconds and wrote an SRT next to the source. The full-episode run above
is still required; also test the player-settings entry point for both a library
episode (persistent track, replace/keep) and a standalone video (temporary SRT).

## 5. AI providers

- OpenCode Go, a local Ollama endpoint and one OpenAI-compatible API: stream,
  stop, regenerate, switch profiles and restart to check the key persists.
- Verify no API key appears in logs, backups or the diagnostics bundle.
- Run Word, Kanji, Examples, Quiz and Draft card actions, including
  `Shift + right-click` on a subtitle word and changing the selected word while
  a word action is active.
- Generate an AI word note from the editor and from a tutor answer; verify
  categories, custom prompt, existing-note context and duplicate replace/append.
- Generate a draft card with audio/image/video from a playing episode, then
  repeat without a playback source to confirm the text-only fallback and media
  queue behaviour.

## 6. Anki real-world packages

- Import an original AnkiWeb/shared `.apkg` with media and multiple note types.
- Export an Andillo subtree and open the `.apkg` in a real Anki installation.
- Verify duplicate skip/update, tags, media references and review history.
- Test a modern `collection.anki21b` package with and without `zstd` installed.

## 7. Phone access, firewall and PWA

On a Linux desktop with a real phone on the same Wi-Fi/Ethernet:

- start the server, copy the recommended link and open it on the phone,
- confirm only physical Wi-Fi/Ethernet addresses are offered and the
  recommended label matches the reachable link,
- open `/health` on the phone and verify request count/last IP/time update in
  the desktop diagnostics,
- test the same-subnet hint when Ethernet and Wi-Fi share a `/24`,
- with UFW active, verify the warning and each path: `pkexec`, zenity/kdialog
  askpass (including a desktop without a polkit agent), terminal fallback,
  cancel and the manual `sudo ufw allow <port>/tcp`,
- verify scrolling, safe-area spacing, the full-screen card dialog, the service
  worker cache when the browser allows it, and that stopping the server or
  closing Andillo invalidates the link.

## 8. Backgrounds, word notes and library UI

- Try banner collage, local image, image URL, library show and AniList search;
  set and add to the playlist from the same result.
- Verify mirror, zoom, horizontal/vertical offset, dim and blur on every
  single-image source and on playlist items.
- Add at least two playlist items, set rotation to a short interval, confirm
  rotation, removal and reduced-motion behaviour, then restart and restore a
  backup to verify `backgrounds/` and `covers/`.
- Set a per-deck background in deck options, check the deck-list thumbnail and
  the backdrop in deck browsing, card preview and review; remove it and confirm
  fallback to the global background.
- Add a manual show with a JPG/PNG/WebP cover, try a GIF and a corrupt file,
  clear the cover and verify the stable file under `covers/`.
- Create, edit and delete word notes in the popup, card preview and review;
  exercise Markdown shortcuts, AI generation/custom prompt, duplicate
  replace/append and backup/restore of `word_notes`.

## 9. Flatpak/AUR

- Build/install from `packaging/` on a clean distribution.
- Verify icon, `.desktop` entry, data path, bundled ffmpeg and uninstall.
- Fill real checksums before publishing to AUR.
