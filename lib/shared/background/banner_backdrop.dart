import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Banner artwork loaded once per app session and reused by every backdrop.
///
/// Keeping this at app scope means navigating between screens never triggers a
/// second AniList download or a second rotation timer.
final FutureProvider<List<String>> bannerListProvider =
    FutureProvider<List<String>>((ref) async {
      final shows = await ref.watch(libraryRepositoryProvider).getShows();
      CoverCache? cache;
      try {
        cache = ref.watch(coverCacheProvider);
      } on Object {
        // The app can run with an in-memory database in tests.
        cache = null;
      }
      final banners = <String>[];
      for (final show in shows.take(12)) {
        final local = show.bannerPath;
        if (local != null && File(local).existsSync()) {
          banners.add(local);
          continue;
        }
        final anilist = show.metadata['anilist'];
        final url = anilist is Map ? anilist['banner'] : null;
        if (url is! String || url.trim().isEmpty || cache == null) {
          continue;
        }
        final key = 'banner_${show.anilistId ?? show.id}';
        final path = await cache.cacheStable(key, url);
        if (path != null && File(path).existsSync()) {
          banners.add(path);
        }
      }
      return List.unmodifiable(banners);
    });

/// Shared rotation index for [BannerBackdrop]. One timer for the whole app.
final NotifierProvider<BannerRotation, int> bannerRotationProvider =
    NotifierProvider<BannerRotation, int>(BannerRotation.new);

class BannerRotation extends Notifier<int> {
  static const rotationInterval = Duration(seconds: 9);

  Timer? _timer;

  @override
  int build() {
    final banners = ref.watch(bannerListProvider).value ?? const <String>[];
    final prefs =
        ref.watch(appPreferencesProvider).value ?? const AppPreferences();
    _timer?.cancel();
    _timer = null;
    ref.onDispose(() {
      _timer?.cancel();
    });
    if (prefs.backgroundMode == BackgroundSourceMode.mirror &&
        !prefs.reducedMotion &&
        banners.length > 1) {
      _timer = Timer.periodic(rotationInterval, (_) {
        state = (state + 1) % banners.length;
      });
    }
    return 0;
  }
}

/// Full-window rotating banner collage with the gradient fallback.
///
/// This is intentionally a single blurred layer: glass surfaces above it use
/// translucent fills rather than their own expensive backdrop filters.
class BannerBackdrop extends ConsumerWidget {
  const BannerBackdrop({this.showFrame = false, super.key});

  static const ValueKey<String> backdropKey = ValueKey('app-banner-backdrop');
  static const ValueKey<String> fallbackKey = ValueKey('app-banner-fallback');
  static const ValueKey<String> imageKey = ValueKey('app-background-image');

  /// When true, the crocodile frame asset is layered over the banners.
  final bool showFrame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.andillo;
    final media = MediaQuery.maybeOf(context);
    final reducedMotion = media?.disableAnimations ?? false;
    final prefs =
        ref.watch(appPreferencesProvider).value ?? const AppPreferences();
    final banners = ref.watch(bannerListProvider).value ?? const <String>[];
    final index = banners.isEmpty ? 0 : ref.watch(bannerRotationProvider);
    final transition = reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 900);
    final blurSigma = prefs.backgroundBlur.clamp(0.0, 40.0);
    final dim = prefs.backgroundDim.clamp(0.0, 0.95);
    final imagePath = prefs.backgroundPath;
    final hasImage =
        prefs.backgroundMode != BackgroundSourceMode.mirror &&
        imagePath != null &&
        File(imagePath).existsSync();

    final artwork = prefs.backgroundMode == BackgroundSourceMode.mirror
        ? (banners.isEmpty
              ? null
              : _buildMirror(banners, index, transition, prefs))
        : (hasImage ? _buildSingleImage(imagePath, prefs) : null);

    return ClipRect(
      key: backdropKey,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Always present so screens without banner artwork keep a readable
          // gradient fallback.
          const DecoratedBox(
            key: fallbackKey,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF07110B),
                  Color(0xFF0B1A12),
                  Color(0xFF163322),
                ],
              ),
            ),
          ),
          if (artwork != null)
            if (blurSigma > 0.01)
              ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: blurSigma,
                  sigmaY: blurSigma,
                ),
                child: artwork,
              )
            else
              artwork,
          ColoredBox(color: Color.fromRGBO(0, 0, 0, dim)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.bgDeep.withValues(alpha: 0.72),
                  colors.bg.withValues(alpha: 0.48),
                  colors.bgDeep.withValues(alpha: 0.84),
                ],
              ),
            ),
          ),
          if (showFrame)
            Positioned.fill(
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/croc_frame.png',
                  fit: BoxFit.fill,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMirror(
    List<String> banners,
    int index,
    Duration transition,
    AppPreferences prefs,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = constraints.maxHeight >= 820 ? 4 : 3;
        final collage = AnimatedSwitcher(
          duration: transition,
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: Column(
            key: ValueKey(index),
            children: [
              for (var row = 0; row < rows; row++)
                Expanded(
                  child: ClipRect(
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.diagonal3Values(
                        1,
                        row.isOdd ? -1 : 1,
                        1,
                      ),
                      child: Image.file(
                        File(banners[(index + row) % banners.length]),
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
        return _applyAdjustments(collage, prefs, constraints);
      },
    );
  }

  Widget _buildSingleImage(String path, AppPreferences prefs) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return _applyAdjustments(
          Image.file(
            File(path),
            key: imageKey,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
          prefs,
          constraints,
        );
      },
    );
  }

  Widget _applyAdjustments(
    Widget child,
    AppPreferences prefs,
    BoxConstraints constraints,
  ) {
    final scale = prefs.backgroundScale.clamp(1.0, 2.5);
    final offsetX = prefs.backgroundOffsetX.clamp(-1.0, 1.0);
    final offsetY = prefs.backgroundOffsetY.clamp(-1.0, 1.0);
    return ClipRect(
      child: Transform.translate(
        offset: Offset(
          offsetX * constraints.maxWidth * 0.2,
          offsetY * constraints.maxHeight * 0.2,
        ),
        child: Transform.scale(scale: scale, child: child),
      ),
    );
  }
}

/// Scaffold wrapper that paints the shared backdrop behind both the AppBar and
/// the page body. The player screen deliberately does not use this.
class BannerScaffold extends StatelessWidget {
  const BannerScaffold({
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.endDrawer,
    super.key,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final Widget? endDrawer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transparentAppBar = appBar == null
        ? null
        : PreferredSize(
            preferredSize: appBar!.preferredSize,
            child: Theme(
              data: theme.copyWith(
                appBarTheme: theme.appBarTheme.copyWith(
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                ),
              ),
              child: appBar!,
            ),
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        const BannerBackdrop(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: transparentAppBar,
          body: body,
          floatingActionButton: floatingActionButton,
          bottomNavigationBar: bottomNavigationBar,
          drawer: drawer,
          endDrawer: endDrawer,
        ),
      ],
    );
  }
}
