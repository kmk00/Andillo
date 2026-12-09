import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/srs/fsrs_adapter.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:andillo/features/settings/data/background_store.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DeckOptionsDialog extends ConsumerStatefulWidget {
  const DeckOptionsDialog({
    required this.deckId,
    this.pickBackgroundFile,
    this.onBackgroundChanged,
    super.key,
  });

  static const backgroundChooseKey = ValueKey<String>('deck-background-choose');
  static const backgroundRemoveKey = ValueKey<String>('deck-background-remove');
  static const backgroundPreviewKey = ValueKey<String>(
    'deck-background-preview',
  );

  final String deckId;

  /// Overrides the native file picker so tests can inject a file.
  final Future<XFile?> Function()? pickBackgroundFile;

  /// Called with the new path after the deck background is set or cleared.
  final ValueChanged<String?>? onBackgroundChanged;

  @override
  ConsumerState<DeckOptionsDialog> createState() => _DeckOptionsDialogState();
}

class _DeckOptionsDialogState extends ConsumerState<DeckOptionsDialog> {
  final _newPerDay = TextEditingController();
  final _reviewsPerDay = TextEditingController();
  final _learningSteps = TextEditingController();
  final _relearningSteps = TextEditingController();
  final _maximumInterval = TextEditingController();
  final _leechThreshold = TextEditingController();
  var _retention = 0.9;
  var _burySiblings = false;
  var _newOrder = 'source';
  var _loading = true;
  String? _error;
  String? _backgroundPath;
  var _backgroundBusy = false;
  String? _backgroundError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final options = await ref
        .read(reviewRepositoryProvider)
        .optionsForDeck(widget.deckId);
    final deck = await ref
        .read(miningRepositoryProvider)
        .getDeck(widget.deckId);
    if (!mounted) {
      return;
    }
    _newPerDay.text = '${options.newPerDay}';
    _reviewsPerDay.text = '${options.reviewsPerDay}';
    _learningSteps.text = _stepsLabel(options.learningSteps);
    _relearningSteps.text = _stepsLabel(options.relearningSteps);
    _maximumInterval.text = '${options.maximumIntervalDays}';
    _leechThreshold.text = '${options.leechThreshold}';
    setState(() {
      _retention = options.desiredRetention;
      _burySiblings = options.burySiblings;
      _newOrder = options.newOrder;
      _backgroundPath = deck?.backgroundPath;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _newPerDay.dispose();
    _reviewsPerDay.dispose();
    _learningSteps.dispose();
    _relearningSteps.dispose();
    _maximumInterval.dispose();
    _leechThreshold.dispose();
    super.dispose();
  }

  Future<void> _pickBackground() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _backgroundBusy = true;
      _backgroundError = null;
    });
    try {
      final picked =
          await (widget.pickBackgroundFile ??
              () => openFile(
                acceptedTypeGroups: const [
                  XTypeGroup(
                    label: 'Images',
                    extensions: ['jpg', 'jpeg', 'png', 'webp'],
                  ),
                ],
              ))();
      if (picked == null || !mounted) {
        return;
      }
      final result = await ref
          .read(backgroundStoreProvider)
          .importDeckBackground(File(picked.path), widget.deckId);
      if (!mounted) {
        return;
      }
      if (!result.ok) {
        setState(
          () => _backgroundError = _backgroundFailureMessage(
            l10n,
            result.failure,
          ),
        );
        return;
      }
      await ref
          .read(miningRepositoryProvider)
          .setDeckBackground(widget.deckId, result.path);
      if (!mounted) {
        return;
      }
      setState(() => _backgroundPath = result.path);
      widget.onBackgroundChanged?.call(result.path);
    } on Object {
      if (mounted) {
        setState(() => _backgroundError = l10n.settingsBackgroundUnreadable);
      }
    } finally {
      if (mounted) {
        setState(() => _backgroundBusy = false);
      }
    }
  }

  Future<void> _clearBackground() async {
    setState(() {
      _backgroundBusy = true;
      _backgroundError = null;
    });
    try {
      await ref
          .read(miningRepositoryProvider)
          .setDeckBackground(widget.deckId, null);
      try {
        await ref
            .read(backgroundStoreProvider)
            .removeDeckBackground(widget.deckId);
      } on Object {
        // The database reference is already cleared; leftover files are
        // harmless and still included in backups.
      }
      if (!mounted) {
        return;
      }
      setState(() => _backgroundPath = null);
      widget.onBackgroundChanged?.call(null);
    } finally {
      if (mounted) {
        setState(() => _backgroundBusy = false);
      }
    }
  }

  String _backgroundFailureMessage(
    AppLocalizations l10n,
    BackgroundFailure? failure,
  ) {
    return switch (failure) {
      BackgroundFailure.missingFile => l10n.settingsBackgroundMissingFile,
      BackgroundFailure.unsupportedFormat => l10n.settingsBackgroundUnsupported,
      BackgroundFailure.unreadableImage => l10n.settingsBackgroundUnreadable,
      BackgroundFailure.tooLarge => l10n.settingsBackgroundTooLarge,
      BackgroundFailure.invalidUrl ||
      BackgroundFailure.downloadFailed ||
      null => l10n.settingsBackgroundUnreadable,
    };
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final newPerDay = int.tryParse(_newPerDay.text.trim()) ?? -1;
    final reviewsPerDay = int.tryParse(_reviewsPerDay.text.trim()) ?? -1;
    final maxInterval = int.tryParse(_maximumInterval.text.trim()) ?? -1;
    final leechThreshold = int.tryParse(_leechThreshold.text.trim()) ?? 8;
    final learning = parseSteps(_learningSteps.text);
    final relearning = parseSteps(_relearningSteps.text);
    if (newPerDay < 0 ||
        reviewsPerDay < 0 ||
        maxInterval < 1 ||
        learning.isEmpty ||
        relearning.isEmpty) {
      setState(() => _error = l10n.miningRequired);
      return;
    }
    await ref
        .read(reviewRepositoryProvider)
        .saveOptions(
          widget.deckId,
          SrsOptions(
            newPerDay: newPerDay,
            reviewsPerDay: reviewsPerDay,
            learningSteps: learning,
            relearningSteps: relearning,
            desiredRetention: _retention,
            maximumIntervalDays: maxInterval,
            leechThreshold: leechThreshold,
            burySiblings: _burySiblings,
            newOrder: _newOrder,
          ),
        );
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Widget _buildBackgroundPreview(AppLocalizations l10n) {
    final path = _backgroundPath;
    final theme = Theme.of(context);
    final colors = context.andillo;
    if (path == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_not_supported_outlined, color: colors.textFaint),
            const SizedBox(height: 6),
            Text(
              l10n.deckBackgroundNone,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      );
    }
    final file = File(path);
    if (!file.existsSync()) {
      return Center(
        child: Text(
          l10n.settingsBackgroundMissingFile,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.coral),
        ),
      );
    }
    return Image.file(
      file,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Center(
        child: Text(
          l10n.settingsBackgroundUnreadable,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.coral),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 760),
        child: _loading
            ? const SizedBox(
                height: 240,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.decksOptions,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.dictionaryClose,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 24),
                    Text(
                      l10n.deckBackgroundTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.deckBackgroundDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AndilloRadii.md),
                      child: Container(
                        key: DeckOptionsDialog.backgroundPreviewKey,
                        height: 150,
                        decoration: BoxDecoration(
                          color: colors.surface.withValues(alpha: 0.6),
                          border: Border.all(color: colors.border),
                          borderRadius: BorderRadius.circular(AndilloRadii.md),
                        ),
                        child: _buildBackgroundPreview(l10n),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          key: DeckOptionsDialog.backgroundChooseKey,
                          onPressed: _backgroundBusy ? null : _pickBackground,
                          icon: const Icon(Icons.image_outlined, size: 18),
                          label: Text(l10n.deckBackgroundChoose),
                        ),
                        TextButton.icon(
                          key: DeckOptionsDialog.backgroundRemoveKey,
                          onPressed: _backgroundBusy || _backgroundPath == null
                              ? null
                              : _clearBackground,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: Text(l10n.deckBackgroundRemove),
                        ),
                        if (_backgroundBusy)
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    if (_backgroundError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _backgroundError!,
                        style: TextStyle(color: colors.coral),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _NumberField(
                            controller: _newPerDay,
                            label: l10n.srsNewPerDay,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _NumberField(
                            controller: _reviewsPerDay,
                            label: l10n.srsReviewsPerDay,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _learningSteps,
                      decoration: InputDecoration(
                        labelText: l10n.srsLearningSteps,
                        helperText: '1m,10m',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _relearningSteps,
                      decoration: InputDecoration(
                        labelText: l10n.srsRelearningSteps,
                        helperText: '10m',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${l10n.srsDesiredRetention}: '
                      '${(_retention * 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.bodyMedium,
                    ),
                    Slider(
                      min: 0.7,
                      max: 0.97,
                      divisions: 27,
                      value: _retention.clamp(0.7, 0.97),
                      onChanged: (value) => setState(() => _retention = value),
                    ),
                    TextField(
                      controller: _maximumInterval,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.srsMaximumInterval,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _leechThreshold,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.srsLeechThreshold,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _burySiblings,
                      title: Text(l10n.srsBurySiblings),
                      onChanged: (value) =>
                          setState(() => _burySiblings = value),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _newOrder,
                      decoration: InputDecoration(
                        labelText: l10n.srsNewOrder,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'source',
                          child: Text(l10n.srsOrderSource),
                        ),
                        DropdownMenuItem(
                          value: 'random',
                          child: Text(l10n.srsOrderRandom),
                        ),
                        DropdownMenuItem(
                          value: 'created',
                          child: Text(l10n.srsOrderCreated),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => _newOrder = value ?? 'source'),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(_error!, style: TextStyle(color: colors.coral)),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(l10n.commonCancel),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _save,
                          child: Text(l10n.commonSave),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  static String _stepsLabel(List<Duration> steps) {
    return steps
        .map((step) {
          if (step.inSeconds < 60) {
            return '${step.inSeconds}s';
          }
          if (step.inMinutes < 60) {
            return '${step.inMinutes}m';
          }
          if (step.inHours < 24) {
            return '${step.inHours}h';
          }
          return '${step.inDays}d';
        })
        .join(',');
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
