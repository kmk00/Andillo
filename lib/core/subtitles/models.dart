enum SubtitleFormat { ass, srt, vtt }

class SubtitleLine {
  const SubtitleLine({
    required this.index,
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.rawText,
    this.style,
    this.isSign = false,
  });

  final int index;
  final int startMs;
  final int endMs;
  final String text;
  final String rawText;
  final String? style;
  final bool isSign;

  int get durationMs => endMs - startMs;

  bool isActiveAt(int positionMs) =>
      startMs <= positionMs && positionMs < endMs;

  @override
  String toString() =>
      'SubtitleLine($index, $startMs..$endMs, "$text", sign: $isSign)';
}

class SubtitleDocument {
  const SubtitleDocument({required this.lines, required this.format});

  final List<SubtitleLine> lines;
  final SubtitleFormat format;
}
