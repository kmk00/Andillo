import 'dart:convert';

import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/features/settings/domain/background_playlist_item.dart';
import 'package:andillo/features/settings/domain/shortcuts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<PreferencesRepository> preferencesRepositoryProvider =
    Provider<PreferencesRepository>(
      (ref) => PreferencesRepository(ref.watch(settingsRepositoryProvider)),
    );

final FutureProvider<AppPreferences> appPreferencesProvider =
    FutureProvider<AppPreferences>(
      (ref) => ref.watch(preferencesRepositoryProvider).load(),
    );

final FutureProvider<ShortcutMap> shortcutMapProvider =
    FutureProvider<ShortcutMap>(
      (ref) => ref.watch(preferencesRepositoryProvider).loadShortcuts(),
    );

class PreferencesRepository {
  PreferencesRepository(this._settings);

  final SettingsRepository _settings;

  static const _fontSizeKey = 'player.subtitleFontSize';
  static const _fontFamilyKey = 'player.subtitleFontFamily';
  static const _furiganaKey = 'player.showFurigana';
  static const _autoPlayKey = 'player.autoPlayAudio';
  static const _includeVideoKey = 'mining.includeVideo';
  static const _videoHeightKey = 'mining.videoHeight';
  static const _paddingKey = 'mining.paddingMs';
  static const _aiPreviousKey = 'ai.includePreviousLines';
  static const _autoPauseLookupKey = 'player.autoPauseOnLookup';
  static const _cutoverKey = 'srs.dayCutoverHour';
  static const _mascotKey = 'ui.mascotEnabled';
  static const _reducedMotionKey = 'ui.reducedMotion';
  static const _highContrastKey = 'ui.highContrast';
  static const _uiTextScaleKey = 'ui.textScale';
  static const _dailyGoalKey = 'study.dailyGoal';
  static const _enforceDailyGoalKey = 'study.enforceDailyGoal';
  static const _userFontPathKey = 'fonts.userPath';
  static const _userFontFamilyKey = 'fonts.userFamily';
  static const _shortcutsKey = 'shortcuts.review';
  static const _asrExecutableKey = 'asr.whisperExecutable';
  static const _asrModelKey = 'asr.whisperModelPath';
  static const _mobileServerPortKey = 'mobile.serverPort';
  static const _backgroundModeKey = 'background.mode';
  static const _backgroundPathKey = 'background.path';
  static const _backgroundUrlKey = 'background.url';
  static const _backgroundLibraryShowKey = 'background.libraryShowId';
  static const _backgroundScaleKey = 'background.scale';
  static const _backgroundOffsetXKey = 'background.offsetX';
  static const _backgroundOffsetYKey = 'background.offsetY';
  static const _backgroundDimKey = 'background.dim';
  static const _backgroundBlurKey = 'background.blur';
  static const _backgroundMirrorKey = 'background.mirror';
  static const _backgroundPlaylistKey = 'background.playlist';
  static const _backgroundPlaylistEnabledKey = 'background.playlistEnabled';
  static const _backgroundRotationSecondsKey = 'background.rotationSeconds';

  static const int minBackgroundRotationSeconds = 10;
  static const int maxBackgroundRotationSeconds = 1800;
  static const int defaultBackgroundRotationSeconds = 30;

  /// Zero means “no daily goal”; positive values are capped to keep queues sane.
  static const int maxDailyGoal = 10000;

  Future<AppPreferences> load() async {
    return AppPreferences(
      subtitleFontSize: await _settings.getDouble(_fontSizeKey) ?? 30,
      subtitleFontFamily:
          await _settings.getString(_fontFamilyKey) ?? 'NotoSansJP',
      showFurigana: await _settings.getBool(_furiganaKey, defaultValue: true),
      autoPlayAudio: await _settings.getBool(_autoPlayKey, defaultValue: true),
      includeVideo: await _settings.getBool(
        _includeVideoKey,
        defaultValue: true,
      ),
      videoHeight: await _settings.getInt(_videoHeightKey) ?? 540,
      miningPaddingMs: await _settings.getInt(_paddingKey) ?? 150,
      aiIncludePreviousLines: await _settings.getBool(
        _aiPreviousKey,
        defaultValue: true,
      ),
      autoPauseOnLookup: await _settings.getBool(
        _autoPauseLookupKey,
        defaultValue: true,
      ),
      dayCutoverHour: await _settings.getInt(_cutoverKey) ?? 4,
      mascotEnabled: await _settings.getBool(_mascotKey, defaultValue: true),
      reducedMotion: await _settings.getBool(_reducedMotionKey),
      highContrast: await _settings.getBool(_highContrastKey),
      uiTextScale: await _settings.getDouble(_uiTextScaleKey) ?? 1,
      dailyGoal: (await _settings.getInt(_dailyGoalKey) ?? 50).clamp(
        0,
        maxDailyGoal,
      ),
      enforceDailyGoal: await _settings.getBool(_enforceDailyGoalKey),
      backgroundMode: BackgroundSourceMode.fromName(
        await _settings.getString(_backgroundModeKey),
      ),
      backgroundPath: await _settings.getString(_backgroundPathKey),
      backgroundUrl: await _settings.getString(_backgroundUrlKey),
      backgroundLibraryShowId: await _settings.getString(
        _backgroundLibraryShowKey,
      ),
      backgroundScale: await _settings.getDouble(_backgroundScaleKey) ?? 1,
      backgroundOffsetX: await _settings.getDouble(_backgroundOffsetXKey) ?? 0,
      backgroundOffsetY: await _settings.getDouble(_backgroundOffsetYKey) ?? 0,
      backgroundDim: await _settings.getDouble(_backgroundDimKey) ?? 0.70,
      backgroundBlur: await _settings.getDouble(_backgroundBlurKey) ?? 3.8,
      backgroundMirror: await _settings.getBool(_backgroundMirrorKey),
      backgroundPlaylist: _parsePlaylist(
        await _settings.getString(_backgroundPlaylistKey),
      ),
      backgroundPlaylistEnabled: await _settings.getBool(
        _backgroundPlaylistEnabledKey,
      ),
      backgroundRotationSeconds: clampBackgroundRotationSeconds(
        await _settings.getInt(_backgroundRotationSecondsKey) ??
            defaultBackgroundRotationSeconds,
      ),
      userFontPath: await _settings.getString(_userFontPathKey),
      userFontFamily: await _settings.getString(_userFontFamilyKey),
      asrWhisperExecutable: await _settings.getString(_asrExecutableKey),
      asrWhisperModelPath: await _settings.getString(_asrModelKey),
      mobileServerPort: await _settings.getInt(_mobileServerPortKey) ?? 8642,
    );
  }

  Future<void> setSubtitleFontSize(double value) =>
      _settings.setDouble(_fontSizeKey, value: value);

  Future<void> setSubtitleFontFamily(String value) =>
      _settings.setString(_fontFamilyKey, value);

  Future<void> setShowFurigana(bool value) =>
      _settings.setBool(_furiganaKey, value: value);

  Future<void> setAutoPlayAudio(bool value) =>
      _settings.setBool(_autoPlayKey, value: value);

  Future<void> setIncludeVideo(bool value) =>
      _settings.setBool(_includeVideoKey, value: value);

  Future<void> setVideoHeight(int value) =>
      _settings.setInt(_videoHeightKey, value: value);

  Future<void> setMiningPadding(int value) =>
      _settings.setInt(_paddingKey, value: value);

  Future<void> setAiIncludePrevious(bool value) =>
      _settings.setBool(_aiPreviousKey, value: value);

  Future<void> setAutoPauseOnLookup(bool value) =>
      _settings.setBool(_autoPauseLookupKey, value: value);

  Future<void> setDayCutover(int value) =>
      _settings.setInt(_cutoverKey, value: value);

  Future<void> setMascotEnabled(bool value) =>
      _settings.setBool(_mascotKey, value: value);

  Future<void> setReducedMotion(bool value) =>
      _settings.setBool(_reducedMotionKey, value: value);

  Future<void> setHighContrast(bool value) =>
      _settings.setBool(_highContrastKey, value: value);

  Future<void> setUiTextScale(double value) =>
      _settings.setDouble(_uiTextScaleKey, value: value);

  Future<void> setDailyGoal(int value) =>
      _settings.setInt(_dailyGoalKey, value: value.clamp(0, maxDailyGoal));

  Future<void> setEnforceDailyGoal(bool value) =>
      _settings.setBool(_enforceDailyGoalKey, value: value);

  Future<void> setAsrWhisperExecutable(String? path) {
    return path == null || path.isEmpty
        ? _settings.remove(_asrExecutableKey)
        : _settings.setString(_asrExecutableKey, path);
  }

  Future<void> setAsrWhisperModelPath(String? path) {
    return path == null || path.isEmpty
        ? _settings.remove(_asrModelKey)
        : _settings.setString(_asrModelKey, path);
  }

  Future<void> setMobileServerPort(int port) =>
      _settings.setInt(_mobileServerPortKey, value: port);

  Future<void> setBackgroundMode(BackgroundSourceMode mode) =>
      _settings.setString(_backgroundModeKey, mode.name);

  Future<void> setBackgroundPath(String? path) {
    return path == null || path.isEmpty
        ? _settings.remove(_backgroundPathKey)
        : _settings.setString(_backgroundPathKey, path);
  }

  Future<void> setBackgroundUrl(String? url) {
    return url == null || url.isEmpty
        ? _settings.remove(_backgroundUrlKey)
        : _settings.setString(_backgroundUrlKey, url);
  }

  Future<void> setBackgroundLibraryShowId(String? id) {
    return id == null || id.isEmpty
        ? _settings.remove(_backgroundLibraryShowKey)
        : _settings.setString(_backgroundLibraryShowKey, id);
  }

  Future<void> setBackgroundScale(double value) =>
      _settings.setDouble(_backgroundScaleKey, value: value);

  Future<void> setBackgroundOffsetX(double value) =>
      _settings.setDouble(_backgroundOffsetXKey, value: value);

  Future<void> setBackgroundOffsetY(double value) =>
      _settings.setDouble(_backgroundOffsetYKey, value: value);

  Future<void> setBackgroundDim(double value) =>
      _settings.setDouble(_backgroundDimKey, value: value);

  Future<void> setBackgroundBlur(double value) =>
      _settings.setDouble(_backgroundBlurKey, value: value);

  Future<void> setBackgroundMirror(bool value) =>
      _settings.setBool(_backgroundMirrorKey, value: value);

  Future<void> setBackgroundPlaylist(List<BackgroundPlaylistItem> items) =>
      _settings.setString(
        _backgroundPlaylistKey,
        jsonEncode(BackgroundPlaylistItem.toJsonList(items)),
      );

  Future<void> setBackgroundPlaylistEnabled(bool value) =>
      _settings.setBool(_backgroundPlaylistEnabledKey, value: value);

  Future<void> setBackgroundRotationSeconds(int seconds) => _settings.setInt(
    _backgroundRotationSecondsKey,
    value: clampBackgroundRotationSeconds(seconds),
  );

  /// Keeps rotation intervals in the supported 10 s – 30 min range.
  static int clampBackgroundRotationSeconds(int seconds) =>
      seconds.clamp(minBackgroundRotationSeconds, maxBackgroundRotationSeconds);

  static List<BackgroundPlaylistItem> _parsePlaylist(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      return BackgroundPlaylistItem.listFromJson(jsonDecode(raw));
    } on FormatException {
      return const [];
    }
  }

  /// Stores [path] as the custom local background and selects that mode.
  Future<void> setCustomBackground(String path) async {
    await setBackgroundPath(path);
    await setBackgroundMode(BackgroundSourceMode.custom);
  }

  /// Stores a downloaded [path] together with the original [url].
  Future<void> setDownloadedBackground(String path, String url) async {
    await setBackgroundPath(path);
    await setBackgroundUrl(url);
    await setBackgroundMode(BackgroundSourceMode.url);
  }

  /// Stores the resolved image [path] for a library [showId].
  Future<void> setLibraryBackground(String showId, String path) async {
    await setBackgroundPath(path);
    await setBackgroundLibraryShowId(showId);
    await setBackgroundMode(BackgroundSourceMode.library);
  }

  /// Returns every background setting to its default value (mirror mode).
  Future<void> resetBackground() async {
    for (final key in const [
      _backgroundModeKey,
      _backgroundPathKey,
      _backgroundUrlKey,
      _backgroundLibraryShowKey,
      _backgroundScaleKey,
      _backgroundOffsetXKey,
      _backgroundOffsetYKey,
      _backgroundDimKey,
      _backgroundBlurKey,
      _backgroundMirrorKey,
      _backgroundPlaylistKey,
      _backgroundPlaylistEnabledKey,
      _backgroundRotationSecondsKey,
    ]) {
      await _settings.remove(key);
    }
  }

  Future<void> setUserFont(String path, String family) async {
    await _settings.setString(_userFontPathKey, path);
    await _settings.setString(_userFontFamilyKey, family);
    await _settings.setString(_fontFamilyKey, family);
  }

  Future<ShortcutMap> loadShortcuts() async {
    final raw = await _settings.getString(_shortcutsKey);
    if (raw == null || raw.isEmpty) {
      return ShortcutMap.defaults;
    }
    try {
      final decoded = jsonDecode(raw);
      return ShortcutMap.fromJson(
        decoded is Map<String, dynamic> ? decoded : null,
      );
    } on FormatException {
      return ShortcutMap.defaults;
    }
  }

  Future<void> saveShortcuts(ShortcutMap shortcuts) =>
      _settings.setString(_shortcutsKey, jsonEncode(shortcuts.toJson()));

  Future<void> resetShortcuts() => _settings.remove(_shortcutsKey);
}
