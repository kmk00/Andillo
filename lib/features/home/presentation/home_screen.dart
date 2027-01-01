import 'dart:async';
import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/gamification/presentation/equipped_mascot.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/show_cover.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _mascotAsset = 'assets/images/croc_mascot.png';
  static const _stickerAsset = 'assets/images/croc_sticker.png';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const BannerBackdrop(showFrame: true),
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
    // The action cards use a fixed visual height on desktop. Scale that height
    // with the text scaler so large accessibility fonts do not overflow.
    final cardHeight = MediaQuery.textScalerOf(context)
        .scale(compact ? 170.0 : 220.0);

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
              SizedBox(height: cardHeight, child: immerseCard),
              const SizedBox(height: AndilloSpacing.md),
              SizedBox(height: cardHeight, child: studyCard),
            ],
          )
        : SizedBox(
            height: cardHeight,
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
          onPressed: () => context.push('/progress'),
          icon: const Icon(Icons.emoji_events_outlined, size: 16),
          label: Text(l10n.navProgress),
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

class _MascotCompanion extends ConsumerWidget {
  const _MascotCompanion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.andillo;
    final equipped = ref
        .watch(equippedMascotProvider)
        .value
        ?.definition
        .assetPath;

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
          Image.asset(equipped ?? HomeScreen.mascotAsset, fit: BoxFit.contain),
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
        duration: context.andilloQuickMotion,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                Colors.white.withValues(alpha: _hovered ? 0.12 : 0.07),
                colors.surface.withValues(alpha: 0.62),
              ),
              colors.surface.withValues(alpha: 0.74),
            ],
          ),
          borderRadius: radius,
          border: Border.all(
            color: _hovered
                ? widget.accent.withValues(alpha: 0.8)
                : colors.primary.withValues(alpha: AndilloGlass.borderAlpha),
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
  static const _continueLimit = 20;

  late Future<List<ContinueWatchingEntry>> _entries;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _entries = _loadEntries();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<List<ContinueWatchingEntry>> _loadEntries() {
    return ref
        .read(libraryRepositoryProvider)
        .continueWatching(limit: _continueLimit);
  }

  void _reload() {
    if (!mounted) {
      return;
    }
    setState(() {
      _entries = _loadEntries();
    });
  }

  Future<void> _removeEntry(ContinueWatchingEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(libraryRepositoryProvider);
    final episode = entry.episode;
    await repository.clearContinuePosition(episode.id);
    if (!mounted) {
      return;
    }
    _reload();
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(l10n.homeContinueRemoved),
        action: SnackBarAction(
          label: l10n.homeContinueUndo,
          onPressed: () {
            unawaited(
              repository.updateProgress(
                episodeId: episode.id,
                position: episode.lastPosition,
                watched: episode.watched,
                finished: episode.finished,
              ),
            );
            _reload();
          },
        ),
      ),
    );
  }

  void _scrollBy(double delta) {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    final target = (_scrollController.offset + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (context.andilloReducedMotion) {
      _scrollController.jumpTo(target);
      return;
    }
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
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
                Expanded(
                  child: Text(
                    l10n.homeContinue,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: colors.primary),
                  ),
                ),
                if (entries.length > 1) ...[
                  IconButton(
                    key: const ValueKey('home-continue-previous'),
                    tooltip: l10n.homeContinuePrevious,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _scrollBy(-292),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    key: const ValueKey('home-continue-next'),
                    tooltip: l10n.homeContinueNext,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _scrollBy(292),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 124,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: const {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                    PointerDeviceKind.stylus,
                  },
                ),
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: entries.length > 1,
                  interactive: true,
                  thickness: 5,
                  radius: const Radius.circular(AndilloRadii.pill),
                  scrollbarOrientation: ScrollbarOrientation.bottom,
                  child: ListView.separated(
                    key: const ValueKey('home-continue-slider'),
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.only(bottom: 10),
                    itemCount: entries.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return _ContinueCard(
                        entry: entry,
                        onReturned: _reload,
                        onRemove: () => unawaited(_removeEntry(entry)),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({
    required this.entry,
    required this.onReturned,
    required this.onRemove,
  });

  final ContinueWatchingEntry entry;
  final VoidCallback onReturned;
  final VoidCallback onRemove;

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
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AndilloRadii.md);
    return Semantics(
      button: true,
      label: '${l10n.homeContinue}: ${entry.show.title}',
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => _play(context, ref),
          child: Container(
            width: 270,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.72),
              borderRadius: radius,
              border: Border.all(
                color: colors.primary.withValues(
                  alpha: AndilloGlass.borderAlpha,
                ),
              ),
            ),
            child: Stack(
              children: [
                Row(
                  children: [
                    ShowCover(show: entry.show, width: 62, height: 88),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 24),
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
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    key: ValueKey('home-continue-remove-${entry.episode.id}'),
                    tooltip: l10n.homeContinueRemove,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    padding: EdgeInsets.zero,
                    iconSize: 16,
                    color: colors.textMuted,
                    onPressed: onRemove,
                    icon: const Icon(Icons.close),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
