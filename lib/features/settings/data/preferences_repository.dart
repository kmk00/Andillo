import 'dart:convert';

import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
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
  static const _cutoverKey = 'srs.dayCutoverHour';
  static const _userFontPathKey = 'fonts.userPath';
  static const _userFontFamilyKey = 'fonts.userFamily';
  static const _shortcutsKey = 'shortcuts.review';
  static const _asrExecutableKey = 'asr.whisperExecutable';
  static const _asrModelKey = 'asr.whisperModelPath';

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
      dayCutoverHour: await _settings.getInt(_cutoverKey) ?? 4,
      userFontPath: await _settings.getString(_userFontPathKey),
      userFontFamily: await _settings.getString(_userFontFamilyKey),
      asrWhisperExecutable: await _settings.getString(_asrExecutableKey),
      asrWhisperModelPath: await _settings.getString(_asrModelKey),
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

  Future<void> setDayCutover(int value) =>
      _settings.setInt(_cutoverKey, value: value);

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
