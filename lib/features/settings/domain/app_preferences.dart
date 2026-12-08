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
    this.autoPauseOnLookup = true,
    this.dayCutoverHour = 4,
    this.mascotEnabled = true,
    this.reducedMotion = false,
    this.highContrast = false,
    this.uiTextScale = 1,
    this.dailyGoal = 50,
    this.userFontPath,
    this.userFontFamily,
    this.asrWhisperExecutable,
    this.asrWhisperModelPath,
    this.mobileServerPort = 8642,
  });

  final double subtitleFontSize;
  final String subtitleFontFamily;
  final bool showFurigana;
  final bool autoPlayAudio;
  final bool includeVideo;
  final int videoHeight;
  final int miningPaddingMs;
  final bool aiIncludePreviousLines;
  final bool autoPauseOnLookup;
  final int dayCutoverHour;
  final bool mascotEnabled;
  final bool reducedMotion;
  final bool highContrast;
  final double uiTextScale;
  final int dailyGoal;
  final String? userFontPath;
  final String? userFontFamily;
  final String? asrWhisperExecutable;
  final String? asrWhisperModelPath;
  final int mobileServerPort;
}
