import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/parsers/ass_parser.dart';
import 'package:andillo/core/subtitles/parsers/srt_parser.dart';
import 'package:charset/charset.dart';
import 'package:path/path.dart' as p;

abstract final class SubtitleLoader {
  static Future<SubtitleDocument> load(String path) async {
    final bytes = await File(path).readAsBytes();
    final content = _decode(bytes);
    final extension = p.extension(path).toLowerCase();

    return switch (extension) {
      '.ass' || '.ssa' => AssParser.parse(content),
      '.srt' => SrtParser.parse(content),
      '.vtt' => SrtParser.parse(content, format: SubtitleFormat.vtt),
      _ => throw FormatException('Unsupported subtitle format: $extension'),
    };
  }

  static String _decode(List<int> bytes) {
    // UTF-8 is the common case; keep the BOM out of the parsed text.
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return utf8.decode(bytes.sublist(3));
    }
    try {
      return utf8.decode(bytes);
    } on FormatException {
      // Older anime subtitles are often Shift-JIS or EUC-JP.
    }
    for (final encoding in const [shiftJis, eucJp]) {
      try {
        return encoding.decode(bytes);
      } on FormatException {
        // Try the next legacy encoding.
      }
    }
    return utf8.decode(bytes, allowMalformed: true);
  }
}
