import 'dart:async';
import 'dart:ui';

import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

const localeSettingKey = 'locale';

/// Locale loaded from settings during bootstrap; `null` means follow the OS.
final Provider<Locale?> initialLocaleProvider = Provider<Locale?>(
  (ref) => null,
);

final NotifierProvider<LocaleController, Locale?> localeProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends Notifier<Locale?> {
  static final _logger = Logger('LocaleController');

  @override
  Locale? build() => ref.watch(initialLocaleProvider);

  Locale? get locale => state;

  set locale(Locale? value) {
    unawaited(setLocale(value));
  }

  Future<void> setLocale(Locale? value) async {
    state = value;
    await _persist(value);
  }

  Future<void> _persist(Locale? value) async {
    try {
      final repository = ref.read(settingsRepositoryProvider);
      if (value == null) {
        await repository.remove(localeSettingKey);
      } else {
        await repository.setString(localeSettingKey, value.languageCode);
      }
    } on Object catch (error, stackTrace) {
      _logger.warning('Failed to persist locale', error, stackTrace);
    }
  }
}
