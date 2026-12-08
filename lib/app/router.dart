import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/features/home/presentation/home_screen.dart';
import 'package:andillo/shared/widgets/placeholder_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: '/',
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
