import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/presentation/ai_settings_screen.dart';
import 'package:andillo/features/debug/presentation/hover_spike_screen.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_screen.dart';
import 'package:andillo/features/gamification/presentation/progress_screen.dart';
import 'package:andillo/features/home/presentation/home_screen.dart';
import 'package:andillo/features/jlpt/presentation/jlpt_screen.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/episode_script_screen.dart';
import 'package:andillo/features/library/presentation/library_screen.dart';
import 'package:andillo/features/library/presentation/show_detail_screen.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mining/presentation/composer_screen.dart';
import 'package:andillo/features/mining/presentation/decks_screen.dart';
import 'package:andillo/features/mobile/presentation/mobile_export_screen.dart';
import 'package:andillo/features/mobile/presentation/mobile_server_screen.dart';
import 'package:andillo/features/onboarding/data/onboarding_repository.dart';
import 'package:andillo/features/onboarding/presentation/onboarding_screen.dart';
import 'package:andillo/features/player/presentation/player_spike_screen.dart';
import 'package:andillo/features/quiz/presentation/quiz_hub_screen.dart';
import 'package:andillo/features/review/presentation/card_preview_screen.dart';
import 'package:andillo/features/review/presentation/review_screen.dart';
import 'package:andillo/features/review/presentation/stats_screen.dart';
import 'package:andillo/features/settings/presentation/settings_screen.dart';
import 'package:andillo/features/sync/presentation/cloud_sync_screen.dart';
import 'package:andillo/shared/widgets/placeholder_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter({Future<bool> Function()? shouldShowOnboarding}) {
  final spikeVideo = Platform.environment['ANDILLO_SPIKE_VIDEO'];
  final startRoute = Platform.environment['ANDILLO_START_ROUTE'];
  final skipOnboarding = Platform.environment['ANDILLO_SKIP_ONBOARDING'] == '1';
  final debugToolsEnabled =
      kDebugMode || Platform.environment['ANDILLO_DEBUG_TOOLS'] == '1';
  final initialLocation = startRoute != null && startRoute.isNotEmpty
      ? startRoute
      : (spikeVideo != null && spikeVideo.isNotEmpty ? '/player/spike' : '/');
  var onboardingGateChecked = false;
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) async {
      if (onboardingGateChecked || skipOnboarding) {
        return null;
      }
      onboardingGateChecked = true;
      if (state.matchedLocation == '/onboarding') {
        return null;
      }
      final shows = await shouldShowOnboarding?.call() ?? false;
      return shows ? '/onboarding' : null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/library',
        builder: (context, state) => const LibraryScreen(),
      ),
      GoRoute(
        path: '/library/:showId',
        builder: (context, state) =>
            ShowDetailScreen(showId: state.pathParameters['showId'] ?? ''),
      ),
      GoRoute(
        path: '/library/:showId/episode/:episodeId/script',
        builder: (context, state) => EpisodeScriptScreen(
          showId: state.pathParameters['showId'] ?? '',
          episodeId: state.pathParameters['episodeId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/library/:showId/episode/:episodeId/quiz',
        builder: (context, state) => QuizHubScreen(
          showId: state.pathParameters['showId'] ?? '',
          episodeId: state.pathParameters['episodeId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/library/:showId/jlpt',
        builder: (context, state) => JlptScreen(
          showId: state.pathParameters['showId'] ?? '',
          initialEpisodeId: state.uri.queryParameters['episode'],
        ),
      ),
      GoRoute(path: '/decks', builder: (context, state) => const DecksScreen()),
      GoRoute(
        path: '/decks/preview',
        builder: (context, state) =>
            CardPreviewScreen(deckId: state.uri.queryParameters['deckId']),
      ),
      GoRoute(
        path: '/decks/export',
        builder: (context, state) => const MobileExportScreen(),
      ),
      GoRoute(
        path: '/settings/phone',
        builder: (context, state) => const MobileServerScreen(),
      ),
      GoRoute(
        path: '/mining/compose',
        builder: (context, state) {
          final demo = Platform.environment['ANDILLO_COMPOSE_DEMO'] == '1';
          final draft = state.extra is MiningDraft
              ? state.extra! as MiningDraft
              : demo
              ? const MiningDraft(
                  expression: '映画',
                  reading: 'えいが',
                  sentence: '昨日は友達と新しい映画を見ました。',
                  definitions: [
                    MiningDefinition(
                      source: 'Mini Test Dictionary',
                      expression: '映画',
                      reading: 'えいが',
                      definitions: ['movie', 'film'],
                    ),
                  ],
                  origin: MiningOrigin.dictionary,
                )
              : const MiningDraft(expression: '', sentence: '');
          return ComposerScreen(draft: draft);
        },
      ),
      GoRoute(
        path: '/dictionary',
        builder: (context, state) => const DictionaryScreen(),
      ),
      if (debugToolsEnabled)
        GoRoute(
          path: '/hover-spike',
          builder: (context, state) => const HoverSpikeScreen(),
        ),
      GoRoute(
        path: '/player/spike',
        builder: (context, state) => PlayerSpikeScreen(
          playback: state.extra is LibraryPlayback
              ? state.extra! as LibraryPlayback
              : null,
        ),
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
        builder: (context, state) =>
            ReviewScreen(scope: state.pathParameters['scope'] ?? 'all'),
      ),
      GoRoute(path: '/stats', builder: (context, state) => const StatsScreen()),
      GoRoute(
        path: '/progress',
        builder: (context, state) => const ProgressScreen(),
      ),
      GoRoute(
        path: '/settings/ai',
        builder: (context, state) => const AiSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/sync',
        builder: (context, state) => const CloudSyncScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => SettingsScreen(
          initialSection: state.uri.queryParameters['section'],
        ),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
    ],
  );
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final onboarding = OnboardingRepository(
    ref.watch(settingsRepositoryProvider),
  );
  final router = createAppRouter(
    shouldShowOnboarding: onboarding.shouldAutoStart,
  );
  ref.onDispose(router.dispose);
  return router;
});
