import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/app/router.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AndilloApp extends ConsumerWidget {
  const AndilloApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);
    final preferences =
        ref.watch(appPreferencesProvider).value ?? const AppPreferences();
    final hasDatabaseFile = ref.watch(databaseFilePathProvider) != null;
    if (hasDatabaseFile) {
      ref.listen<MediaJobService>(mediaJobServiceProvider, (previous, next) {
        if (previous == null) {
          unawaited(next.resume());
        }
      });
    }

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AndilloTheme.dark(highContrast: preferences.highContrast),
      routerConfig: router,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(preferences.uiTextScale),
            disableAnimations:
                media.disableAnimations || preferences.reducedMotion,
            highContrast: media.highContrast || preferences.highContrast,
          ),
          child: child!,
        );
      },
    );
  }
}
