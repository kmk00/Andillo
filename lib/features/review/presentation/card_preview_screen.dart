import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mining/presentation/mining_labels.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:andillo/features/review/presentation/review_card_view.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Browses all cards in a deck without starting an SRS session.
class CardPreviewScreen extends ConsumerStatefulWidget {
  const CardPreviewScreen({this.deckId, super.key});

  static const navigationKey = ValueKey<String>('card-preview-navigation');

  final String? deckId;

  @override
  ConsumerState<CardPreviewScreen> createState() => _CardPreviewScreenState();
}

class _CardPreviewScreenState extends ConsumerState<CardPreviewScreen> {
  final _focusNode = FocusNode(debugLabel: 'card-preview');
  final _listController = ScrollController();
  List<ReviewItem> _items = const [];
  MediaStore? _store;
  String? _deckName;
  var _index = 0;
  var _loading = true;
  var _leechThreshold = 8;
  String? _error;
  late final ActiveDeckBackground _deckBackground;

  @override
  void initState() {
    super.initState();
    _deckBackground = ref.read(activeDeckBackgroundProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _listController.dispose();
    final controller = _deckBackground;
    unawaited(
      Future.microtask(() {
        try {
          controller.path = null;
        } on Object {
          // The provider container may already be disposed with the app.
        }
      }),
    );
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final repository = ref.read(reviewRepositoryProvider);
      final items = await repository.browseCards(deckId: widget.deckId);
      final threshold = await repository.leechThresholdFor(widget.deckId);
      final store = ref.read(mediaStoreProvider);
      String? deckName;
      String? backgroundPath;
      final deckId = widget.deckId;
      if (deckId != null) {
        final deck = await ref.read(miningRepositoryProvider).getDeck(deckId);
        deckName = deck?.displayPath;
        backgroundPath = deck?.backgroundPath;
      }
      if (!mounted) {
        return;
      }
      ref.read(activeDeckBackgroundProvider.notifier).path = backgroundPath;
      setState(() {
        _items = items;
        _store = store;
        _deckName = deckName;
        _index = 0;
        _leechThreshold = threshold;
        _loading = false;
        _error = null;
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '$error';
        });
      }
    }
  }

  Future<void> _setSuspended(ReviewItem item, bool suspended) async {
    await ref
        .read(reviewRepositoryProvider)
        .suspend(item.card.id, suspended: suspended);
    await _load();
  }

  Future<void> _reset(ReviewItem item) async {
    await ref.read(reviewRepositoryProvider).reset(item.card.id);
    await _load();
  }

  void _select(int index) {
    if (index < 0 || index >= _items.length) {
      return;
    }
    if (index != _index) {
      setState(() => _index = index);
    }
    _focusNode.requestFocus();
    _ensureVisible(index);
  }

  void _next() {
    if (_index + 1 < _items.length) {
      _select(_index + 1);
    }
  }

  void _previous() {
    if (_index > 0) {
      _select(_index - 1);
    }
  }

  void _ensureVisible(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_listController.hasClients) {
        return;
      }
      final position = _listController.position;
      final start = index * _PreviewWordTile.extent;
      final end = start + _PreviewWordTile.extent;
      final viewStart = position.pixels;
      final viewEnd = viewStart + position.viewportDimension;
      double? target;
      if (start < viewStart) {
        target = start;
      } else if (end > viewEnd) {
        target = end - position.viewportDimension;
      }
      if (target == null) {
        return;
      }
      _listController.animateTo(
        target.clamp(0.0, position.maxScrollExtent),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;

    return BannerScaffold(
      appBar: AppBar(
        title: Text(
          _deckName == null
              ? l10n.decksPreviewTitle
              : '${l10n.decksPreviewTitle} · $_deckName',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [HomeButton()],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Text(_error!, style: TextStyle(color: colors.coral)),
            )
          : _items.isEmpty
          ? _EmptyPreview(l10n: l10n)
          : _buildContent(l10n, colors),
    );
  }

  Widget _buildContent(AppLocalizations l10n, AndilloColors colors) {
    final theme = Theme.of(context);
    final item = _items[_index];
    final store = _store!;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
        const SingleActivator(LogicalKeyboardKey.arrowDown): _next,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _previous,
        const SingleActivator(LogicalKeyboardKey.arrowUp): _previous,
      },
      child: Focus(
        focusNode: _focusNode,
        autofocus: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 306,
              child: ColoredBox(
                color: colors.surface.withValues(alpha: 0.55),
                child: ListView.builder(
                  controller: _listController,
                  itemExtent: _PreviewWordTile.extent,
                  itemCount: _items.length,
                  itemBuilder: (context, index) => _PreviewWordTile(
                    item: _items[index],
                    store: store,
                    selected: index == _index,
                    l10n: l10n,
                    onTap: () => _select(index),
                  ),
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Row(
                      children: [
                        Text(
                          l10n.reviewProgress(_index + 1, _items.length),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            l10n.decksPreviewHint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (item.card.lapses >= _leechThreshold)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: colors.amber.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AndilloRadii.md),
                          border: Border.all(
                            color: colors.amber.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: colors.amber,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.cardLeechWarning(item.card.lapses),
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                            TextButton(
                              onPressed: item.card.suspended
                                  ? () => unawaited(_setSuspended(item, false))
                                  : () => unawaited(_setSuspended(item, true)),
                              child: Text(
                                item.card.suspended
                                    ? l10n.cardUnsuspend
                                    : l10n.decksBulkSuspend,
                              ),
                            ),
                            TextButton(
                              onPressed: () => unawaited(_reset(item)),
                              child: Text(l10n.decksBulkReset),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: ReviewCardView(
                          key: ValueKey(item.card.id),
                          item: item,
                          revealed: true,
                          store: store,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    key: CardPreviewScreen.navigationKey,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          onPressed: _index == 0 ? null : _previous,
                          tooltip: l10n.decksPreviewPrevious,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          '${_index + 1} / ${_items.length}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                        const SizedBox(width: 14),
                        IconButton.filledTonal(
                          onPressed: _index >= _items.length - 1 ? null : _next,
                          tooltip: l10n.decksPreviewNext,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewWordTile extends StatelessWidget {
  const _PreviewWordTile({
    required this.item,
    required this.store,
    required this.selected,
    required this.l10n,
    required this.onTap,
  });

  static const double extent = 64;

  final ReviewItem item;
  final MediaStore store;
  final bool selected;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final image = item.media['image'];
    final file = image == null ? null : store.fileFor(image);
    final hasImage = file?.existsSync() ?? false;
    final reading = item.note.reading;
    final cardType = cardTypeLabel(
      l10n,
      CardType.fromValue(item.card.cardType),
    );

    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.14)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AndilloRadii.sm),
                child: SizedBox(
                  width: 68,
                  height: 40,
                  child: hasImage
                      ? Image.file(
                          file!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _placeholder(colors),
                        )
                      : _placeholder(colors),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.note.expression,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontFamily: 'NotoSansJP',
                        color: selected ? colors.primary : colors.text,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      [
                        if (reading != null && reading.isNotEmpty) reading,
                        cardType,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.textFaint,
                      ),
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

  Widget _placeholder(AndilloColors colors) {
    return ColoredBox(
      color: colors.surfaceAlt,
      child: Icon(Icons.image_outlined, size: 16, color: colors.textFaint),
    );
  }
}

class _EmptyPreview extends StatelessWidget {
  const _EmptyPreview({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.view_carousel_outlined, size: 48, color: colors.primary),
          const SizedBox(height: 12),
          Text(
            l10n.decksPreviewEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(l10n.commonBack),
          ),
        ],
      ),
    );
  }
}
