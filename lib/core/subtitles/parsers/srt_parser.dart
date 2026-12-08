import 'package:andillo/core/subtitles/models.dart';

abstract final class SrtParser {
  static final _timestamp = RegExp(
    r'(\d{1,2}:\d{2}:\d{2}[,.]\d{1,3})\s*-->\s*'
    r'(\d{1,2}:\d{2}:\d{2}[,.]\d{1,3})',
  );
  static final _htmlTags = RegExp('<[^>]+>');
  static final _overrideTags = RegExp(r'\{[^}]*\}');

  static SubtitleDocument parse(
    String content, {
    SubtitleFormat format = SubtitleFormat.srt,
  }) {
    final normalized = content
        .replaceFirst('\uFEFF', '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');

    final blocks = normalized.split(RegExp(r'\n{2,}'));
    final cues = <_Cue>[];

    for (final block in blocks) {
      final lines = block
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();
      if (lines.isEmpty || lines.first == 'WEBVTT') {
        continue;
      }
      if (lines.first.startsWith('NOTE')) {
        continue;
      }

      final timeIndex = lines.indexWhere((line) => line.contains('-->'));
      if (timeIndex < 0) {
        continue;
      }

      final match = _timestamp.firstMatch(lines[timeIndex]);
      if (match == null) {
        continue;
      }

      final startMs = _parseTimestamp(match.group(1)!);
      final endMs = _parseTimestamp(match.group(2)!);
      if (startMs == null || endMs == null || endMs <= startMs) {
        continue;
      }

      final rawText = lines.sublist(timeIndex + 1).join('\n');
      final text = _cleanText(rawText);
      if (text.isEmpty) {
        continue;
      }

      cues.add(
        _Cue(
          startMs: startMs,
          endMs: endMs,
          text: text,
          rawText: rawText,
          isSign: false,
        ),
      );
    }

    cues.sort((a, b) {
      final start = a.startMs.compareTo(b.startMs);
      return start != 0 ? start : a.endMs.compareTo(b.endMs);
    });

    return SubtitleDocument(
      format: format,
      lines: [for (var i = 0; i < cues.length; i++) cues[i].toLine(i)],
    );
  }

  static int? _parseTimestamp(String value) {
    final normalized = value.replaceAll(',', '.');
    final match = RegExp(r'^(\d{1,2}):(\d{2}):(\d{2})\.(\d{1,3})$')
        .firstMatch(normalized);
    if (match == null) {
      return null;
    }
    final hours = int.parse(match.group(1)!);
    final minutes = int.parse(match.group(2)!);
    final seconds = int.parse(match.group(3)!);
    final fraction = match.group(4)!;
    final milliseconds = fraction.length == 1
        ? int.parse(fraction) * 100
        : fraction.length == 2
        ? int.parse(fraction) * 10
        : int.parse(fraction);

    return hours * 3600000 + minutes * 60000 + seconds * 1000 + milliseconds;
  }

  static String _cleanText(String raw) {
    var text = raw.replaceAll(_htmlTags, '');
    text = text.replaceAll(_overrideTags, '');
    text = text.replaceAll('&amp;', '&');
    text = text.replaceAll('&lt;', '<');
    text = text.replaceAll('&gt;', '>');
    text = text.replaceAll('&nbsp;', ' ');
    return text.trim();
  }
}

class _Cue {
  const _Cue({
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.rawText,
    required this.isSign,
  });

  final int startMs;
  final int endMs;
  final String text;
  final String rawText;
  final bool isSign;

  SubtitleLine toLine(int index) => SubtitleLine(
    index: index,
    startMs: startMs,
    endMs: endMs,
    text: text,
    rawText: rawText,
    isSign: isSign,
  );
}
