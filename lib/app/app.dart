import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/app/router.dart';
import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/mobile/data/mobile_card_server_controller.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AndilloApp extends ConsumerStatefulWidget {
  const AndilloApp({super.key});

  @override
  ConsumerState<AndilloApp> createState() => _AndilloAppState();
}

class _AndilloAppState extends ConsumerState<AndilloApp> {
  @override
  void initState() {
    super.initState();
    if (ref.read(databaseFilePathProvider) != null) {
      unawaited(ref.read(mediaJobServiceProvider).resume());
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);
    final preferences =
        ref.watch(appPreferencesProvider).value ?? const AppPreferences();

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
        return _MobileServerLifecycle(
          child: MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(preferences.uiTextScale),
              disableAnimations:
                  media.disableAnimations || preferences.reducedMotion,
              highContrast: media.highContrast || preferences.highContrast,
            ),
            child: child!,
          ),
        );
      },
    );
  }
}

/// Stops the LAN card server as the desktop app exits or detaches.
class _MobileServerLifecycle extends ConsumerStatefulWidget {
  const _MobileServerLifecycle({required this.child});

  final Widget child;

  @override
  ConsumerState<_MobileServerLifecycle> createState() =>
      _MobileServerLifecycleState();
}

class _MobileServerLifecycleState
    extends ConsumerState<_MobileServerLifecycle> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onExitRequested: _stopServer,
      onDetach: () => unawaited(_stopServer()),
    );
  }

  Future<AppExitResponse> _stopServer() async {
    await ref.read(mobileCardServerControllerProvider.notifier).stop();
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
