import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_timeline.dart';

/// One primary/translation subtitle pair at a playback position.
class DualSubtitleLine {
  const DualSubtitleLine({this.primary, this.translation});

  final SubtitleLine? primary;
  final SubtitleLine? translation;

  bool get isEmpty => primary == null && translation == null;

  String? get translationText {
    final text = translation?.text.trim();
    return text == null || text.isEmpty ? null : text;
  }
}

/// Active-line lookup for a primary subtitle track plus an optional translation
/// track.
///
/// Each track keeps its own offset so loading a translated file does not break
/// the primary subtitle timing. Missing translation tracks or gap lines simply
/// produce a pair with one side `null`.
class DualSubtitleTimeline {
  const DualSubtitleTimeline({
    required this.primary,
    this.translation,
    this.primaryOffsetMs = 0,
    this.translationOffsetMs = 0,
  });

  final SubtitleTimeline primary;
  final SubtitleTimeline? translation;
  final int primaryOffsetMs;
  final int translationOffsetMs;

  bool get hasTranslation =>
      translation != null && translation!.lines.isNotEmpty;

  DualSubtitleLine activeAt(int positionMs) {
    return DualSubtitleLine(
      primary: primary.activeAt(positionMs + primaryOffsetMs),
      translation: translation?.activeAt(positionMs + translationOffsetMs),
    );
  }
}
