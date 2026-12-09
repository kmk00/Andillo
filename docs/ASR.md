# Local ASR subtitle generation

Andillo can generate a normal subtitle track for media that has no subtitles.
This is optional and local-first: the app never uploads audio and never claims
that generation succeeded when no local recognizer is installed.

## Requirements

- `ffmpeg` (already required by the media pipeline).
- A Whisper-compatible CLI on `PATH` or selected in settings:
  - `whisper.cpp` builds usually expose `whisper-cli` or `whisper.cpp`
    (`-m model -f audio -l ja -osrt -of out`), or
  - the OpenAI `whisper` Python CLI
    (`--model … --language ja --output_format srt --output_dir …`).
- A local model file, e.g. a whisper.cpp `ggml-*.bin` model.

Generate a model from the whisper.cpp project or convert one with its tools,
then choose it in **Settings → Subtitles → Local speech recognition**. A known
working local setup is `~/.local/opt/whisper.cpp/whisper-cli` with
`ggml-large-v3-turbo-q5_0.bin`; that exact CLI/model pair was used for the
manual verification described below. The app does not assume that path — select
the executable and model explicitly.

The `ANDILLO_WHISPER` and `ANDILLO_WHISPER_MODEL` environment variables are
accepted as fallbacks for development and packaged builds.

## Usage

1. Open a show with an episode that has no subtitle track.
2. In the episode menu choose **Generate subtitles (ASR)**.
3. If the CLI/model is missing, a dialog explains exactly what is missing and
   links to Settings. There is no fake progress or empty track.
4. Otherwise confirm generation. Andillo:
   - extracts mono 16 kHz PCM audio with `ffmpeg`,
   - runs the configured Whisper CLI in Japanese,
   - validates that the SRT contains at least one line,
   - registers it as a regular `SubtitleTrack` and makes it primary by default.
5. The generated track is usable by the player, dictionary hover, mining and
   review exactly like an external subtitle file.

### From the player

**Player settings → Subtitles** shows **Generate subtitles with Whisper** when
the current video has no external, embedded or generated track:

- For a library episode the player calls `AsrSubtitleService.generateForEpisode`,
  registers the track, and loads it immediately. Existing generated tracks can
  be replaced or kept.
- For a standalone video the player runs the same local recognizer into a
  temporary SRT and loads it for the session; the file is removed when the
  player closes or opens another video.
- Playback pauses while generation runs. Progress and cancel reuse the same ASR
  dialog as Show detail.
- When the CLI or model is missing the action links directly to
  **Settings → Subtitles** instead of pretending generation can start.

Generated files live under:

```text
<app support>/generated-subtitles/<episode-id>/asr-<timestamp>.srt
```

The source video is never modified. Regenerating replaces the previous generated
track and deletes its file. Failure or cancellation removes the temporary audio
and partial output.

## Metadata

Generated tracks store JSON metadata in `subtitle_tracks.meta_json`:

```json
{
  "origin": "asr",
  "provider": "whisper.cpp",
  "executable": "/usr/bin/whisper-cli",
  "model": "ggml-large-v3.bin",
  "modelPath": "/models/ggml-large-v3.bin",
  "language": "ja",
  "segments": 412,
  "generatedAt": "2026-12-08T20:00:00.000"
}
```

This is how the UI and repository distinguish generated tracks from external
files. Schema version 7 adds the `meta_json` column with an in-place migration.

## Manual verification (2026-12)

A local whisper.cpp build at `~/.local/opt/whisper.cpp/whisper-cli` with the
`ggml-large-v3-turbo-q5_0.bin` model was run against a 31-second Japanese clip.
It produced 15 Japanese segments in about 22 seconds and wrote an SRT next to
the source file. That test validates the CLI flags, model and Japanese output on
real speech; the app itself still stores library tracks under
`generated-subtitles/<episode-id>/` and keeps the source video untouched.

The remaining long-form quality gate (a full 24-minute episode, cancellation and
regeneration) is tracked in [MANUAL_GATES.md](MANUAL_GATES.md).

## Current limitations

- Generation is foreground and synchronous from the UI. It supports cancel, but
  the job is not yet persisted in `media_jobs` across app restarts.
- There is no automatic model download, GPU configuration UI, punctuation /
  segmentation post-processing pass, translation pass or real-time generation.
- The SRT output is the CLI's native segmentation; Japanese punctuation quality
  depends on the model and CLI flags.
- Subtitle alignment against an existing track is out of scope.
- Only one generated track per episode is kept; regenerating replaces it.
- Standalone-video generation is session-only: the SRT lives in a temporary
  directory and is removed when the player closes or opens another video.

## Tests

`test/unit/asr_service_test.dart` covers:
- the explicit not-installed/not-configured states,
- ffmpeg extraction plus a fake whisper.cpp-compatible CLI,
- generated track registration, metadata, line persistence, primary selection
  and regeneration cleanup.

Real recognizer quality and long-running CPU/GPU behavior remain a manual gate;
see [MANUAL_GATES.md](MANUAL_GATES.md).
