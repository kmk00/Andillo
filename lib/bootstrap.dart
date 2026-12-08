// window_manager 0.7.2 still exposes the legacy bridge; keep it for the
// smallest cross-platform window setup and migrate to the native API later.
// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/core/app_paths.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/logging/app_logger.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/data/backup_service.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/legacy.dart';

class AppBootstrapResult {
  const AppBootstrapResult({
    required this.database,
    required this.databasePath,
    required this.initialLocale,
  });

  final AppDatabase database;
  final String databasePath;
  final Locale? initialLocale;
}

Future<AppBootstrapResult> bootstrapApp() async {
  final supportDirectory = await getApplicationSupportDirectory();
  final paths = AppPaths(supportDirectory);
  await paths.ensureDirectories();
  await AppLogger.initialize(paths.logsDirectory);
  await BackupService.applyStagedRestore(supportDirectory);
  await paths.ensureDirectories();

  final database = AppDatabase.open(paths.databaseFile);
  final settings = SettingsRepository(database);
  final initialLocale = _parseLocale(
    await settings.getString(localeSettingKey),
  );
  await _loadUserFont(settings);

  MediaKit.ensureInitialized();
  await _configureWindow();

  return AppBootstrapResult(
    database: database,
    databasePath: paths.databaseFile,
    initialLocale: initialLocale,
  );
}

Locale? _parseLocale(String? code) {
  return switch (code) {
    'en' => const Locale('en'),
    'pl' => const Locale('pl'),
    _ => null,
  };
}

Future<void> _configureWindow() async {
  await windowManager.ensureInitialized();

  const options = WindowOptions(
    size: Size(1600, 900),
    minimumSize: Size(1000, 640),
    center: true,
    title: 'Andillo',
  );

  unawaited(
    windowManager.waitUntilReadyToShow(options, () async {
      try {
        // window_manager resolves this against data/flutter_assets on supported
        // platforms. On Linux the icon is finalized during packaging (P8).
        await windowManager.setIcon('assets/images/app_icon.png');
      } on Object catch (error, stackTrace) {
        Logger('Bootstrap')
            .warning('Could not set window icon', error, stackTrace);
      }
      await windowManager.show();
      await windowManager.focus();
    }),
  );
}

Future<void> _loadUserFont(SettingsRepository settings) async {
  final path = await settings.getString('fonts.userPath');
  final family = await settings.getString('fonts.userFamily');
  if (path == null || family == null || !File(path).existsSync()) {
    return;
  }
  try {
    final bytes = await File(path).readAsBytes();
    final loader = FontLoader(family)
      ..addFont(
        Future.syncValue(ByteData.view(Uint8List.fromList(bytes).buffer)),
      );
    await loader.load();
  } on Object catch (error, stackTrace) {
    Logger('Bootstrap').warning('Could not load user font', error, stackTrace);
  }
}
