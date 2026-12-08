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
    this.dailyGoal = 50,
    this.userFontPath,
    this.userFontFamily,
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
  final int dailyGoal;
  final String? userFontPath;
  final String? userFontFamily;
}
