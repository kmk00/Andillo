class AppPreferences {
  const AppPreferences({
    this.subtitleFontSize = 30,
    this.subtitleFontFamily = 'NotoSansJP',
    this.showFurigana = true,
    this.autoPlayAudio = true,
    this.includeVideo = true,
    this.videoHeight = 540,
    this.miningPaddingMs = 150,
    this.aiIncludePreviousLines = true,
    this.dayCutoverHour = 4,
    this.userFontPath,
    this.userFontFamily,
    this.asrWhisperExecutable,
    this.asrWhisperModelPath,
  });

  final double subtitleFontSize;
  final String subtitleFontFamily;
  final bool showFurigana;
  final bool autoPlayAudio;
  final bool includeVideo;
  final int videoHeight;
  final int miningPaddingMs;
  final bool aiIncludePreviousLines;
  final int dayCutoverHour;
  final String? userFontPath;
  final String? userFontFamily;
  final String? asrWhisperExecutable;
  final String? asrWhisperModelPath;
}
