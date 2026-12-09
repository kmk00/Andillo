import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/features/settings/domain/background_playlist_item.dart';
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

/// Playlist items whose local image still exists, in stored order.
List<BackgroundPlaylistItem> usablePlaylistItems(AppPreferences prefs) {
  return [
    for (final item in prefs.backgroundPlaylist)
      if (item.path.isNotEmpty && File(item.path).existsSync()) item,
  ];
}

/// Returns the next rotation index, wrapping around a playlist.
int nextPlaylistIndex(int current, int length) {
  if (length <= 1) {
    return 0;
  }
  return (current + 1) % length;
}

/// Shared rotation index for the timed background playlist.
final NotifierProvider<PlaylistRotation, int>
backgroundPlaylistRotationProvider = NotifierProvider<PlaylistRotation, int>(
  PlaylistRotation.new,
);

class PlaylistRotation extends Notifier<int> {
  Timer? _timer;

  @override
  int build() {
    final prefs =
        ref.watch(appPreferencesProvider).value ?? const AppPreferences();
    final items = usablePlaylistItems(prefs);
    _timer?.cancel();
    _timer = null;
    ref.onDispose(() {
      _timer?.cancel();
    });
    if (prefs.backgroundPlaylistEnabled &&
        !prefs.reducedMotion &&
        items.length > 1) {
      final seconds = prefs.backgroundRotationSeconds.clamp(10, 1800);
      _timer = Timer.periodic(Duration(seconds: seconds), (_) {
        state = nextPlaylistIndex(state, items.length);
      });
    }
    return 0;
  }
}

/// Background image of the deck currently being browsed or studied.
///
/// When set to an existing file, [BannerBackdrop] prefers it over the global
/// background and playlist. `null` restores the global behaviour.
final NotifierProvider<ActiveDeckBackground, String?>
activeDeckBackgroundProvider = NotifierProvider<ActiveDeckBackground, String?>(
  ActiveDeckBackground.new,
);

class ActiveDeckBackground extends Notifier<String?> {
  @override
  String? build() => null;

  String? get path => state;

  set path(String? value) {
    state = value;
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

  /// Identifies one mirrored row so tests can assert the mirror layout.
  static ValueKey<String> mirrorRowKey(int row) =>
      ValueKey('app-background-mirror-row-$row');

  /// When true, the crocodile frame asset is layered over the banners.
  final bool showFrame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.andillo;
    final media = MediaQuery.maybeOf(context);
    final reducedMotion = media?.disableAnimations ?? false;
    final prefs =
        ref.watch(appPreferencesProvider).value ?? const AppPreferences();
    final deckImagePath = ref.watch(activeDeckBackgroundProvider);
    final deckImage =
        deckImagePath != null &&
            deckImagePath.isNotEmpty &&
            File(deckImagePath).existsSync()
        ? deckImagePath
        : null;
    final playlistItems = usablePlaylistItems(prefs);
    final usePlaylist =
        deckImage == null &&
        prefs.backgroundPlaylistEnabled &&
        playlistItems.isNotEmpty;
    final playlistIndex = usePlaylist
        ? ref.watch(backgroundPlaylistRotationProvider) % playlistItems.length
        : 0;
    final playlistItem = usePlaylist ? playlistItems[playlistIndex] : null;
    final useCollage =
        deckImage == null &&
        !usePlaylist &&
        prefs.backgroundMode == BackgroundSourceMode.mirror;
    final banners = useCollage
        ? (ref.watch(bannerListProvider).value ?? const <String>[])
        : const <String>[];
    final index = banners.isEmpty ? 0 : ref.watch(bannerRotationProvider);
    final transition = reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 900);
    final blurSigma = prefs.backgroundBlur.clamp(0.0, 40.0);
    final dim = prefs.backgroundDim.clamp(0.0, 0.95);
    final imagePath = prefs.backgroundPath;
    final hasImage =
        deckImage == null &&
        !usePlaylist &&
        prefs.backgroundMode != BackgroundSourceMode.mirror &&
        imagePath != null &&
        File(imagePath).existsSync();

    final Widget? artwork;
    if (deckImage != null) {
      artwork = prefs.backgroundMirror
          ? _buildMirrorRows(
              <String>[deckImage],
              0,
              transition,
              prefs,
              animate: false,
            )
          : _buildSingleImage(deckImage, prefs);
    } else if (playlistItem != null) {
      artwork = prefs.backgroundMirror
          ? _buildMirrorRows(
              <String>[playlistItem.path],
              0,
              transition,
              prefs,
              animate: false,
            )
          : _buildSingleImage(playlistItem.path, prefs);
    } else if (useCollage) {
      artwork = banners.isEmpty
          ? null
          : _buildMirrorRows(banners, index, transition, prefs);
    } else if (hasImage) {
      artwork = prefs.backgroundMirror
          ? _buildMirrorRows(
              <String>[imagePath],
              0,
              transition,
              prefs,
              animate: false,
            )
          : _buildSingleImage(imagePath, prefs);
    } else {
      artwork = null;
    }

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

  /// Builds alternating vertically flipped image rows.
  ///
  /// [images] can hold one path (single-image mirror) or the collage banners;
  /// [index] selects the starting image for the collage.
  Widget _buildMirrorRows(
    List<String> images,
    int index,
    Duration transition,
    AppPreferences prefs, {
    bool animate = true,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = constraints.maxHeight >= 820 ? 4 : 3;
        Widget buildRows() {
          return Column(
            key: ValueKey(index),
            children: [
              for (var row = 0; row < rows; row++)
                Expanded(
                  key: BannerBackdrop.mirrorRowKey(row),
                  child: ClipRect(
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.diagonal3Values(
                        1,
                        row.isOdd ? -1 : 1,
                        1,
                      ),
                      child: Image.file(
                        File(images[(index + row) % images.length]),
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
          );
        }

        final collage = animate
            ? AnimatedSwitcher(
                duration: transition,
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: buildRows(),
              )
            : buildRows();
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
