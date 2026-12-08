import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/features/debug/presentation/hover_spike_screen.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_screen.dart';
import 'package:andillo/features/home/presentation/home_screen.dart';
import 'package:andillo/features/player/presentation/player_spike_screen.dart';
import 'package:andillo/shared/widgets/placeholder_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter() {
  final spikeVideo = Platform.environment['ANDILLO_SPIKE_VIDEO'];
  final startRoute = Platform.environment['ANDILLO_START_ROUTE'];
  final initialLocation = startRoute != null && startRoute.isNotEmpty
      ? startRoute
      : (spikeVideo != null && spikeVideo.isNotEmpty ? '/player/spike' : '/');
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/library',
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return PlaceholderScreen(
            title: l10n.navLibrary,
            body: l10n.placeholderBody,
          );
        },
      ),
      GoRoute(
        path: '/decks',
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return PlaceholderScreen(
            title: l10n.navDecks,
            body: l10n.placeholderBody,
          );
        },
      ),
      GoRoute(
        path: '/dictionary',
        builder: (context, state) => const DictionaryScreen(),
      ),
      GoRoute(
        path: '/hover-spike',
        builder: (context, state) => const HoverSpikeScreen(),
      ),
      GoRoute(
        path: '/player/spike',
        builder: (context, state) => const PlayerSpikeScreen(),
      ),
      GoRoute(
        path: '/player/:episodeId',
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          final id = state.pathParameters['episodeId'] ?? '—';
          return PlaceholderScreen(
            title: l10n.navPlayer,
            body: l10n.playerEpisodeLabel(id),
          );
        },
      ),
      GoRoute(
        path: '/review/:scope',
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return PlaceholderScreen(
            title: l10n.navReview,
            body: l10n.placeholderBody,
          );
        },
      ),
      GoRoute(
        path: '/stats',
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return PlaceholderScreen(
            title: l10n.navStats,
            body: l10n.placeholderBody,
          );
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return PlaceholderScreen(
            title: l10n.navSettings,
            body: l10n.placeholderBody,
          );
        },
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return PlaceholderScreen(
            title: l10n.navOnboarding,
            body: l10n.placeholderBody,
          );
        },
      ),
    ],
  );
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter();
  ref.onDispose(router.dispose);
  return router;
});
