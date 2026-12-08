import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/srs/fsrs_adapter.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DeckOptionsDialog extends ConsumerStatefulWidget {
  const DeckOptionsDialog({required this.deckId, super.key});

  final String deckId;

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final options = await ref
        .read(reviewRepositoryProvider)
        .optionsForDeck(widget.deckId);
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
