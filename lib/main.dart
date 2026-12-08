import 'package:andillo/app/app.dart';
import 'package:andillo/app/bootstrap_failure_app.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/bootstrap.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final bootstrap = await bootstrapApp();
    runApp(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(bootstrap.database),
          databaseFilePathProvider.overrideWithValue(bootstrap.databasePath),
          initialLocaleProvider.overrideWithValue(bootstrap.initialLocale),
        ],
        child: const AndilloApp(),
      ),
    );
  } on Object catch (error, stackTrace) {
    Logger('Bootstrap').severe('Fatal bootstrap error', error, stackTrace);
    runApp(BootstrapFailureApp(error: error));
  }
}
