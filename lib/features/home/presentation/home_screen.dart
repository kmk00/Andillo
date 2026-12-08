import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/show_cover.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _frameAsset = 'assets/images/croc_frame.png';
  static const _mascotAsset = 'assets/images/croc_mascot.png';
  static const _stickerAsset = 'assets/images/croc_sticker.png';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final locale = Localizations.localeOf(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.bgDeep, colors.bg, colors.surfaceAlt],
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(child: _HomeBannerBackdrop()),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Image.asset(_frameAsset, fit: BoxFit.fill),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact =
                    constraints.maxWidth < 1000 || constraints.maxHeight < 700;
                final insets = compact
                    ? const EdgeInsets.fromLTRB(56, 150, 56, 60)
                    : EdgeInsets.fromLTRB(
                        constraints.maxWidth * 0.07,
                        constraints.maxHeight * 0.25,
                        constraints.maxWidth * 0.07,
                        constraints.maxHeight * 0.10,
                      );

                return Padding(
                  padding: insets,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: _HomeScrollView(
                        child: _HomePanelContent(
                          compact: compact,
                          l10n: l10n,
                          locale: locale,
                          onLocaleChanged: (next) {
                            ref.read(localeProvider.notifier).locale = next;
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static String get mascotAsset => _mascotAsset;

  static String get stickerAsset => _stickerAsset;
}

class _HomeBannerBackdrop extends ConsumerStatefulWidget {
  const _HomeBannerBackdrop();

  @override
  ConsumerState<_HomeBannerBackdrop> createState() =>
      _HomeBannerBackdropState();
}

class _HomeBannerBackdropState extends ConsumerState<_HomeBannerBackdrop> {
  static const _rotationInterval = Duration(seconds: 9);

  List<String> _banners = const [];
  Timer? _timer;
  var _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final shows = await ref.read(libraryRepositoryProvider).getShows();
      CoverCache? cache;
      try {
        cache = ref.read(coverCacheProvider);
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
      if (!mounted) {
        return;
      }
      setState(() {
        _banners = banners;
        _index = 0;
      });
      _timer?.cancel();
      if (banners.length > 1) {
        _timer = Timer.periodic(_rotationInterval, (_) {
          if (!mounted || _banners.length < 2) {
            return;
          }
          setState(() => _index = (_index + 1) % _banners.length);
        });
      }
    } on Object {
      // Banner artwork is decorative; keep the gradient fallback.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_banners.isEmpty) {
      return const SizedBox.shrink();
    }
    final colors = context.andillo;

    return ClipRect(
      key: const ValueKey('home-banner-backdrop'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 2.4, sigmaY: 2.4),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final rows = constraints.maxHeight >= 820 ? 4 : 3;
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 900),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: Column(
                    key: ValueKey(_index),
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
                                File(
                                  _banners[(_index + row) % _banners.length],
                                ),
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
              },
            ),
          ),
          const ColoredBox(color: Color(0x66000000)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.bgDeep.withValues(alpha: 0.62),
                  colors.bg.withValues(alpha: 0.40),
                  colors.bgDeep.withValues(alpha: 0.78),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeScrollView extends StatefulWidget {
  const _HomeScrollView({required this.child});

  final Widget child;

  @override
  State<_HomeScrollView> createState() => _HomeScrollViewState();
}

class _HomeScrollViewState extends State<_HomeScrollView> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _controller,
        padding: const EdgeInsets.all(AndilloSpacing.lg),
        child: widget.child,
      ),
    );
  }
}

class _HomePanelContent extends ConsumerWidget {
  const _HomePanelContent({
    required this.compact,
    required this.l10n,
    required this.locale,
    required this.onLocaleChanged,
  });

  final bool compact;
  final AppLocalizations l10n;
  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.andillo;
    final stats = ref.watch(reviewStatsProvider).value;

    final immerseCard = _ActionCard(
      title: l10n.homeImmerseTitle,
      subtitle: l10n.homeImmerseSubtitle,
      icon: Icons.play_circle_outline,
      accent: colors.primary,
      onTap: () => context.push('/library'),
    );
    final studyCard = _ActionCard(
      title: l10n.homeStudyTitle,
      subtitle: l10n.homeStudySubtitle,
      icon: Icons.menu_book_outlined,
      accent: colors.secondary,
      footer: stats == null
          ? null
          : '${l10n.homeDueLabel(stats.dueNow)} · '
                '${l10n.homeNewLabel(stats.newCards)}',
      onTap: () => context.push('/decks'),
    );

    final cards = compact
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 170, child: immerseCard),
              const SizedBox(height: AndilloSpacing.md),
              SizedBox(height: 170, child: studyCard),
            ],
          )
        : SizedBox(
            height: 220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: immerseCard),
                const SizedBox(width: AndilloSpacing.md),
                Expanded(child: studyCard),
              ],
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _HomeHeader(
          l10n: l10n,
          locale: locale,
          onLocaleChanged: onLocaleChanged,
          compact: compact,
        ),
        const SizedBox(height: AndilloSpacing.lg),
        if (compact) ...[
          cards,
          const SizedBox(height: AndilloSpacing.md),
          const _HomeSetupHint(),
          const SizedBox(height: AndilloSpacing.md),
          const _ContinueWatching(),
          const SizedBox(height: AndilloSpacing.md),
          _HomeFooter(l10n: l10n),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    cards,
                    const SizedBox(height: AndilloSpacing.md),
                    const _HomeSetupHint(),
                    const SizedBox(height: AndilloSpacing.md),
                    const _ContinueWatching(),
                    const SizedBox(height: AndilloSpacing.md),
                    _HomeFooter(l10n: l10n),
                  ],
                ),
              ),
              const SizedBox(width: AndilloSpacing.lg),
              const SizedBox(width: 200, child: _MascotCompanion()),
            ],
          ),
      ],
    );
  }
}

class _HomeSetupHint extends ConsumerWidget {
  const _HomeSetupHint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final stats = ref.watch(reviewStatsProvider).value;
    return FutureBuilder<List<Show>>(
      future: ref.read(libraryRepositoryProvider).getShows(),
      builder: (context, snapshot) {
        final shows = snapshot.data;
        if (shows == null ||
            shows.isNotEmpty ||
            (stats != null && stats.cardsTotal > 0)) {
          return const SizedBox.shrink();
        }
        return Container(
          margin: const EdgeInsets.only(bottom: AndilloSpacing.md),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AndilloRadii.md),
            border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.rocket_launch_outlined, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.homeSetupHint,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => context.push('/onboarding'),
                child: Text(l10n.homeSetupAction),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeFooter extends StatelessWidget {
  const _HomeFooter({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AndilloSpacing.sm,
      children: [
        Text(
          l10n.homeFooter,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.textFaint),
        ),
        TextButton.icon(
          onPressed: () => context.push('/player/spike'),
          icon: const Icon(Icons.movie_outlined, size: 16),
          label: Text(l10n.playerSpikeLabel),
          style: TextButton.styleFrom(
            foregroundColor: colors.primary,
            textStyle: theme.textTheme.bodySmall,
            visualDensity: VisualDensity.compact,
          ),
        ),
        TextButton.icon(
          onPressed: () => context.push('/dictionary'),
          icon: const Icon(Icons.translate_outlined, size: 16),
          label: Text(l10n.dictionaryTitle),
          style: TextButton.styleFrom(
            foregroundColor: colors.primary,
            textStyle: theme.textTheme.bodySmall,
            visualDensity: VisualDensity.compact,
          ),
        ),
        TextButton.icon(
          onPressed: () => context.push('/settings'),
          icon: const Icon(Icons.settings_outlined, size: 16),
          label: Text(l10n.navSettings),
          style: TextButton.styleFrom(
            foregroundColor: colors.primary,
            textStyle: theme.textTheme.bodySmall,
            visualDensity: VisualDensity.compact,
          ),
        ),
        TextButton.icon(
          onPressed: () => context.push('/settings/ai'),
          icon: const Icon(Icons.auto_awesome_outlined, size: 16),
          label: Text(l10n.aiSettings),
          style: TextButton.styleFrom(
            foregroundColor: colors.primary,
            textStyle: theme.textTheme.bodySmall,
            visualDensity: VisualDensity.compact,
          ),
        ),
        TextButton.icon(
          onPressed: () => context.push('/stats'),
          icon: const Icon(Icons.insights_outlined, size: 16),
          label: Text(l10n.statsTitle),
          style: TextButton.styleFrom(
            foregroundColor: colors.primary,
            textStyle: theme.textTheme.bodySmall,
            visualDensity: VisualDensity.compact,
          ),
        ),
        TextButton.icon(
          onPressed: () => context.push('/hover-spike'),
          icon: const Icon(Icons.ads_click_outlined, size: 16),
          label: Text(l10n.hoverSpikeLabel),
          style: TextButton.styleFrom(
            foregroundColor: colors.primary,
            textStyle: theme.textTheme.bodySmall,
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.l10n,
    required this.locale,
    required this.onLocaleChanged,
    required this.compact,
  });

  final AppLocalizations l10n;
  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final titleStyle = compact
        ? theme.textTheme.headlineLarge
        : theme.textTheme.displaySmall;

    return Row(
      children: [
        _StickerAvatar(asset: HomeScreen.stickerAsset),
        const SizedBox(width: AndilloSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n.appTitle,
                      style: titleStyle?.copyWith(color: colors.primary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AndilloSpacing.sm),
                  _JapaneseBadge(),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                l10n.appTagline,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: AndilloSpacing.sm),
        _LanguageToggle(selected: locale, onChanged: onLocaleChanged),
      ],
    );
  }
}

class _StickerAvatar extends StatelessWidget {
  const _StickerAvatar({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: colors.surfaceHi,
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.2),
            blurRadius: 18,
          ),
        ],
      ),
      child: ClipOval(child: Image.asset(asset, fit: BoxFit.cover)),
    );
  }
}

class _JapaneseBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: colors.primary.withValues(alpha: 0.25)),
      ),
      child: Text(
        '日本語',
        style: theme.textTheme.labelSmall?.copyWith(
          fontFamily: 'NotoSansJP',
          color: colors.primarySoft,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _MascotCompanion extends StatelessWidget {
  const _MascotCompanion();

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;

    return SizedBox(
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colors.primary.withValues(alpha: 0.22),
                  colors.primary.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          Image.asset(HomeScreen.mascotAsset, fit: BoxFit.contain),
        ],
      ),
    );
  }
}

class _ActionCard extends StatefulWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.footer,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  final String? footer;

  @override
  State<_ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends State<_ActionCard> {
  var _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AndilloRadii.xl);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.surfaceHi, colors.surface],
          ),
          borderRadius: radius,
          border: Border.all(
            color: _hovered
                ? widget.accent.withValues(alpha: 0.8)
                : colors.border,
            width: _hovered ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.accent.withValues(alpha: _hovered ? 0.2 : 0.06),
              blurRadius: _hovered ? 30 : 16,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: widget.accent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(widget.icon, color: widget.accent, size: 22),
                  ),
                  const Spacer(),
                  Text(
                    widget.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: AndilloSpacing.xs),
                  Text(
                    widget.subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  if (widget.footer != null) ...[
                    const SizedBox(height: AndilloSpacing.sm),
                    Text(
                      widget.footer!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: widget.accent,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.selected, required this.onChanged});

  final Locale selected;
  final ValueChanged<Locale> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;

    return Semantics(
      container: true,
      label: AppLocalizations.of(context).homeLanguageLabel,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AndilloRadii.pill),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageButton(
              label: 'EN',
              selected: selected.languageCode == 'en',
              onTap: () => onChanged(const Locale('en')),
            ),
            _LanguageButton(
              label: 'PL',
              selected: selected.languageCode == 'pl',
              onTap: () => onChanged(const Locale('pl')),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AndilloRadii.pill);

    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.16)
          : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AndilloSpacing.md,
            vertical: AndilloSpacing.xs,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? colors.primary : colors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueWatching extends ConsumerStatefulWidget {
  const _ContinueWatching();

  @override
  ConsumerState<_ContinueWatching> createState() => _ContinueWatchingState();
}

class _ContinueWatchingState extends ConsumerState<_ContinueWatching> {
  late Future<List<ContinueWatchingEntry>> _entries;

  @override
  void initState() {
    super.initState();
    _entries = ref.read(libraryRepositoryProvider).continueWatching();
  }

  void _reload() {
    if (!mounted) {
      return;
    }
    setState(() {
      _entries = ref.read(libraryRepositoryProvider).continueWatching();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    return FutureBuilder<List<ContinueWatchingEntry>>(
      future: _entries,
      builder: (context, snapshot) {
        final entries = snapshot.data;
        if (entries == null || entries.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.play_circle_outline,
                  size: 16,
                  color: colors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.homeContinue,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: colors.primary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: entries.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return _ContinueCard(entry: entry, onReturned: _reload);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({required this.entry, required this.onReturned});

  final ContinueWatchingEntry entry;
  final VoidCallback onReturned;

  Future<void> _play(BuildContext context, WidgetRef ref) async {
    if (!File(entry.episode.videoPath).existsSync()) {
      return;
    }
    final repository = ref.read(libraryRepositoryProvider);
    final track = await repository.getPrimaryTrack(entry.episode.id);
    final episode = await repository.getEpisode(entry.episode.id);
    if (!context.mounted) {
      return;
    }
    final latest = episode ?? entry.episode;
    await context.push(
      '/player/spike',
      extra: LibraryPlayback(
        episodeId: latest.id,
        videoPath: latest.videoPath,
        subtitlePath: track?.path,
        title: latest.title,
        showTitle: entry.show.title,
        number: latest.number,
        startPosition: latest.lastPosition,
      ),
    );
    onReturned();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _play(context, ref),
        child: Container(
          width: 270,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AndilloRadii.md),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              ShowCover(show: entry.show, width: 62, height: 88),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      entry.show.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entry.episode.number == null ? '' : 'E${entry.episode.number} '}'
                      '${entry.episode.title ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: entry.episode.progress,
                      minHeight: 3,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
