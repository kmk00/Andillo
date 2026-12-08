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
- close during playback and confirm resume,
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
- SQLite/drift writes and the app-support data path, covers, banners, backups,
  staged restore and secure AI key storage,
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

## 5. AI providers

- OpenCode Go, a local Ollama endpoint and one OpenAI-compatible API: stream,
  stop, regenerate, switch profiles and restart to check the key persists.
- Verify no API key appears in logs, backups or the diagnostics bundle.

## 6. Anki real-world packages

- Import an original AnkiWeb/shared `.apkg` with media and multiple note types.
- Export an Andillo subtree and open the `.apkg` in a real Anki installation.
- Verify duplicate skip/update, tags, media references and review history.
- Test a modern `collection.anki21b` package with and without `zstd` installed.

## 7. Flatpak/AUR

- Build/install from `packaging/` on a clean distribution.
- Verify icon, `.desktop` entry, data path, bundled ffmpeg and uninstall.
- Fill real checksums before publishing to AUR.
