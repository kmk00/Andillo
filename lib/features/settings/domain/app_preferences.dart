import 'package:andillo/features/settings/domain/background_playlist_item.dart';

/// How the app window background is sourced.
enum BackgroundSourceMode {
  /// The default rotating, mirrored collage built from library banners.
  mirror,

  /// A single image copied from the user's disk.
  custom,

  /// A single image downloaded from an explicit user-provided URL.
  url,

  /// A banner or cover taken from the local library.
  library;

  static BackgroundSourceMode fromName(String? value) {
    return values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => BackgroundSourceMode.mirror,
    );
  }
}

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
    this.enforceDailyGoal = false,
    this.backgroundMode = BackgroundSourceMode.mirror,
    this.backgroundPath,
    this.backgroundUrl,
    this.backgroundLibraryShowId,
    this.backgroundScale = 1,
    this.backgroundOffsetX = 0,
    this.backgroundOffsetY = 0,
    this.backgroundDim = 0.70,
    this.backgroundBlur = 3.8,
    this.backgroundMirror = false,
    this.backgroundPlaylist = const [],
    this.backgroundPlaylistEnabled = false,
    this.backgroundRotationSeconds = 30,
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
  final bool enforceDailyGoal;
  final BackgroundSourceMode backgroundMode;
  final String? backgroundPath;
  final String? backgroundUrl;
  final String? backgroundLibraryShowId;
  final double backgroundScale;
  final double backgroundOffsetX;
  final double backgroundOffsetY;
  final double backgroundDim;
  final double backgroundBlur;
  final bool backgroundMirror;
  final List<BackgroundPlaylistItem> backgroundPlaylist;
  final bool backgroundPlaylistEnabled;
  final int backgroundRotationSeconds;
  final String? userFontPath;
  final String? userFontFamily;
  final String? asrWhisperExecutable;
  final String? asrWhisperModelPath;
  final int mobileServerPort;
}
