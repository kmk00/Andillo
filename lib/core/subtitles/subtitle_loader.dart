import 'dart:convert';
import 'dart:io';

import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/parsers/ass_parser.dart';
import 'package:andillo/core/subtitles/parsers/srt_parser.dart';
import 'package:path/path.dart' as p;

abstract final class SubtitleLoader {
  static Future<SubtitleDocument> load(String path) async {
    final bytes = await File(path).readAsBytes();
    final content = utf8.decode(bytes, allowMalformed: true);
    final extension = p.extension(path).toLowerCase();

    return switch (extension) {
      '.ass' || '.ssa' => AssParser.parse(content),
      '.srt' => SrtParser.parse(content),
      '.vtt' => SrtParser.parse(content, format: SubtitleFormat.vtt),
      _ => throw FormatException('Unsupported subtitle format: $extension'),
    };
  }
}
