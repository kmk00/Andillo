import 'package:andillo/core/subtitles/models.dart';

abstract final class AssParser {
  static final _signStyles = {
    'sign',
    'signs',
    'op',
    'ed',
    'title',
    'song',
    'insert',
  };

  static final _signTags = RegExp(r'\\(pos|move|clip|org|p[1-9])');

  static SubtitleDocument parse(String content) {
    final lines = content.replaceFirst('\uFEFF', '').split(RegExp(r'\r?\n'));
    var inEvents = false;
    var fields = <String>[
      'Layer',
      'Start',
      'End',
      'Style',
      'Name',
      'MarginL',
      'MarginR',
      'MarginV',
      'Effect',
      'Text',
    ];

    final cues = <_Cue>[];
    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.startsWith('[')) {
        inEvents = line.toLowerCase() == '[events]';
        continue;
      }
      if (!inEvents) {
        continue;
      }
      if (line.startsWith('Format:')) {
        final value = line.substring('Format:'.length).trim();
        final parsed = value.split(',').map((part) => part.trim()).toList();
        if (parsed.isNotEmpty) {
          fields = parsed;
        }
        continue;
      }
      if (!line.startsWith('Dialogue:')) {
        continue;
      }

      final payload = line.substring('Dialogue:'.length).trimLeft();
      final parts = _splitFields(payload, fields.length);
      if (parts.length < fields.length) {
        continue;
      }

      final startIndex = fields.indexOf('Start');
      final endIndex = fields.indexOf('End');
      final textIndex = fields.indexOf('Text');
      final styleIndex = fields.indexOf('Style');
      if (startIndex < 0 || endIndex < 0 || textIndex < 0) {
        continue;
      }

      final startMs = _parseTimestamp(parts[startIndex]);
      final endMs = _parseTimestamp(parts[endIndex]);
      if (startMs == null || endMs == null || endMs <= startMs) {
        continue;
      }

      final rawText = parts[textIndex];
      final text = _cleanText(rawText);
      if (text.isEmpty) {
        continue;
      }

      final style = styleIndex >= 0 ? parts[styleIndex].trim() : null;
      final isSign = _isSign(style, rawText);
      cues.add(
        _Cue(
          startMs: startMs,
          endMs: endMs,
          text: text,
          rawText: rawText,
          style: style,
          isSign: isSign,
        ),
      );
    }

    cues.sort((a, b) {
      final start = a.startMs.compareTo(b.startMs);
      return start != 0 ? start : a.endMs.compareTo(b.endMs);
    });

    return SubtitleDocument(
      format: SubtitleFormat.ass,
      lines: [for (var i = 0; i < cues.length; i++) cues[i].toLine(i)],
    );
  }

  static List<String> _splitFields(String input, int fieldCount) {
    final parts = <String>[];
    final buffer = StringBuffer();
    var field = 0;

    for (final codeUnit in input.codeUnits) {
      if (codeUnit == 0x2C && field < fieldCount - 1) {
        parts.add(buffer.toString());
        buffer.clear();
        field++;
      } else {
        buffer.writeCharCode(codeUnit);
      }
    }
    parts.add(buffer.toString());
    return parts;
  }

  static int? _parseTimestamp(String value) {
    final match = RegExp(r'^\s*(\d+):(\d{1,2}):(\d{1,2})[.,](\d{1,3})\s*$')
        .firstMatch(value);
    if (match == null) {
      return null;
    }
    final hours = int.parse(match.group(1)!);
    final minutes = int.parse(match.group(2)!);
    final seconds = int.parse(match.group(3)!);
    final fraction = match.group(4)!;
    final milliseconds = fraction.length == 2
        ? int.parse(fraction) * 10
        : int.parse(fraction);

    return hours * 3600000 + minutes * 60000 + seconds * 1000 + milliseconds;
  }

  static String _cleanText(String raw) {
    var text = raw.replaceAll(RegExp(r'\{[^}]*\}'), '');
    text = text.replaceAll(r'\h', ' ');
    text = text.replaceAll(RegExp(r'\\[Nn]'), '\n');
    text = text.replaceAll(RegExp(r'\\p\d'), '');
    final cleaned = text
        .split('\n')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join('\n');
    return cleaned.trim();
  }

  static bool _isSign(String? style, String rawText) {
    if (style != null && _signStyles.contains(style.toLowerCase())) {
      return true;
    }
    return _signTags.hasMatch(rawText);
  }
}

class _Cue {
  const _Cue({
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.rawText,
    required this.style,
    required this.isSign,
  });

  final int startMs;
  final int endMs;
  final String text;
  final String rawText;
  final String? style;
  final bool isSign;

  SubtitleLine toLine(int index) => SubtitleLine(
    index: index,
    startMs: startMs,
    endMs: endMs,
    text: text,
    rawText: rawText,
    style: style,
    isSign: isSign,
  );
}
