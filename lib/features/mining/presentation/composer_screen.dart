import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mining/presentation/mining_labels.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ComposerScreen extends ConsumerStatefulWidget {
  const ComposerScreen({required this.draft, super.key});

  final MiningDraft draft;

  @override
  ConsumerState<ComposerScreen> createState() => _ComposerScreenState();
}

class _ComposerScreenState extends ConsumerState<ComposerScreen> {
  late final TextEditingController _expression;
  late final TextEditingController _reading;
  late final TextEditingController _sentence;
  late final TextEditingController _translation;
  late final TextEditingController _notes;
  final _tagController = TextEditingController();

  List<DeckNode> _decks = const [];
  List<String> _existingTags = const [];
  String? _deckId;
  final _tags = <String>{};
  final _cardTypes = <CardType>{CardType.sentenceRecognition};
  var _includeAudio = true;
  var _includeImage = true;
  var _includeVideo = true;
  var _videoHeight = 540;
  var _loading = true;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _expression = TextEditingController(text: widget.draft.expression);
    _reading = TextEditingController(text: widget.draft.reading);
    _sentence = TextEditingController(text: widget.draft.sentence);
    _translation = TextEditingController(text: widget.draft.translation);
    _notes = TextEditingController();
    final canGenerate = widget.draft.canGenerateAudio;
    _includeAudio = canGenerate;
    _includeImage = canGenerate;
    _includeVideo = canGenerate;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final repository = ref.read(miningRepositoryProvider);
    final fallback = await repository.ensureDefaultDeck();
    final decks = await repository.getDecks();
    final tags = await repository.getTags();
    if (!mounted) {
      return;
    }
    setState(() {
      _decks = decks;
      _existingTags = tags;
      _deckId = decks.any((deck) => deck.id == fallback)
          ? fallback
          : (decks.isEmpty ? null : decks.first.id);
      _loading = false;
    });
  }

  @override
  void dispose() {
    _expression.dispose();
    _reading.dispose();
    _sentence.dispose();
    _translation.dispose();
    _notes.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _addTag(String raw) {
    final tag = raw.trim();
    if (tag.isEmpty) {
      return;
    }
    setState(() {
      _tags.add(tag);
      _tagController.clear();
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final expression = _expression.text.trim();
    final sentence = _sentence.text.trim();
    if (expression.isEmpty || sentence.isEmpty || _deckId == null) {
      _showMessage(_deckId == null ? l10n.miningNoDecks : l10n.miningRequired);
      return;
    }
    setState(() => _saving = true);
    try {
      final repository = ref.read(miningRepositoryProvider);
      final noteId = await repository.createNote(
        NoteInput(
          deckId: _deckId!,
          draft: widget.draft,
          translation: _translation.text.trim().isEmpty
              ? null
              : _translation.text.trim(),
          userNotes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          cardTypes: _cardTypes.isEmpty
              ? const [CardType.sentenceRecognition]
              : _cardTypes.toList(growable: false),
          tags: _tags.toList(growable: false),
          includeAudio: _includeAudio,
          includeImage: _includeImage,
          includeVideo: _includeVideo,
          videoHeight: _videoHeight,
        ),
      );
      final draft = widget.draft;
      final hasMedia =
          (_includeAudio || _includeImage || _includeVideo) &&
          draft.canGenerateAudio;
      if (hasMedia) {
        try {
          final jobs = ref.read(mediaJobServiceProvider);
          await jobs.enqueueNote(
            noteId: noteId,
            payload: MediaJobPayload(
              sourcePath: draft.sourcePath!,
              startMs: draft.sourceTimestampMs!,
              endMs: draft.sentenceEndMs!,
              role: 'sentence_audio',
              audioTrack: draft.audioTrack,
            ),
            includeAudio: _includeAudio,
            includeImage: _includeImage,
            includeVideo: _includeVideo,
            videoHeight: _videoHeight,
          );
        } on Object {
          // The card is already saved; media can be regenerated later.
        }
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            hasMedia
                ? '${l10n.miningSaved} · ${l10n.miningMediaQueued}'
                : l10n.miningSaved,
          ),
        ),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/decks');
      }
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
        _showMessage(l10n.miningSaveError);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final draft = widget.draft;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.miningComposeTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: Text(_saving ? l10n.commonSave : l10n.miningSave),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.bgDeep, colors.bg, colors.surfaceAlt],
          ),
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 980),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Preview(
                            draft: draft,
                            expression: _expression.text,
                            reading: _reading.text,
                            sentence: _sentence.text,
                            l10n: l10n,
                          ),
                          const SizedBox(height: 14),
                          _Panel(
                            title: l10n.miningComposeHint,
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: TextField(
                                        controller: _expression,
                                        onChanged: (_) => setState(() {}),
                                        decoration: InputDecoration(
                                          labelText: l10n.miningExpression,
                                          border: const OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      flex: 2,
                                      child: TextField(
                                        controller: _reading,
                                        onChanged: (_) => setState(() {}),
                                        decoration: InputDecoration(
                                          labelText: l10n.miningReading,
                                          border: const OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _sentence,
                                  onChanged: (_) => setState(() {}),
                                  minLines: 1,
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    labelText: l10n.miningSentence,
                                    border: const OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _translation,
                                  decoration: InputDecoration(
                                    labelText: l10n.miningTranslation,
                                    border: const OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _notes,
                                  minLines: 1,
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    labelText: l10n.miningNotes,
                                    border: const OutlineInputBorder(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _Panel(
                                  title: l10n.miningCardTypes,
                                  child: Column(
                                    children: [
                                      for (final type in CardType.values)
                                        CheckboxListTile(
                                          contentPadding: EdgeInsets.zero,
                                          dense: true,
                                          value: _cardTypes.contains(type),
                                          title: Text(
                                            cardTypeLabel(l10n, type),
                                          ),
                                          onChanged: (checked) {
                                            setState(() {
                                              if (checked ?? false) {
                                                _cardTypes.add(type);
                                              } else {
                                                _cardTypes.remove(type);
                                              }
                                            });
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _Panel(
                                  title: l10n.miningMedia,
                                  child: Column(
                                    children: [
                                      SwitchListTile(
                                        contentPadding: EdgeInsets.zero,
                                        dense: true,
                                        value: _includeAudio,
                                        title: Text(l10n.miningAudio),
                                        subtitle: Text(l10n.miningAudioAlways),
                                        onChanged: (value) => setState(
                                          () => _includeAudio = value,
                                        ),
                                      ),
                                      SwitchListTile(
                                        contentPadding: EdgeInsets.zero,
                                        dense: true,
                                        value: _includeImage,
                                        title: Text(l10n.miningImage),
                                        onChanged: (value) => setState(
                                          () => _includeImage = value,
                                        ),
                                      ),
                                      SwitchListTile(
                                        contentPadding: EdgeInsets.zero,
                                        dense: true,
                                        value: _includeVideo,
                                        title: Text(l10n.miningVideo),
                                        onChanged: (value) => setState(
                                          () => _includeVideo = value,
                                        ),
                                      ),
                                      if (!draft.canGenerateAudio)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 6,
                                          ),
                                          child: Text(
                                            l10n.miningMediaUnavailable,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: colors.textFaint,
                                                ),
                                          ),
                                        )
                                      else
                                        Row(
                                          children: [
                                            Text(
                                              l10n.miningVideoHeight,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: colors.textMuted,
                                                  ),
                                            ),
                                            const SizedBox(width: 8),
                                            DropdownButton<int>(
                                              value: _videoHeight,
                                              items: const [
                                                DropdownMenuItem(
                                                  value: 360,
                                                  child: Text('360p'),
                                                ),
                                                DropdownMenuItem(
                                                  value: 480,
                                                  child: Text('480p'),
                                                ),
                                                DropdownMenuItem(
                                                  value: 540,
                                                  child: Text('540p'),
                                                ),
                                                DropdownMenuItem(
                                                  value: 720,
                                                  child: Text('720p'),
                                                ),
                                              ],
                                              onChanged: (value) => setState(
                                                () =>
                                                    _videoHeight = value ?? 540,
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _Panel(
                            title: l10n.miningDeck,
                            child: DropdownButtonFormField<String>(
                              initialValue: _deckId,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: [
                                for (final deck in _decks)
                                  DropdownMenuItem(
                                    value: deck.id,
                                    child: Text(deck.displayPath),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _deckId = value),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _Panel(
                            title: l10n.miningTags,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final tag in _tags)
                                      InputChip(
                                        label: Text(tag),
                                        onDeleted: () =>
                                            setState(() => _tags.remove(tag)),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _tagController,
                                  decoration: InputDecoration(
                                    hintText: l10n.miningTagsHint,
                                    border: const OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  onSubmitted: _addTag,
                                ),
                                if (_existingTags.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.miningTagSuggestions,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.textFaint,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 4,
                                    runSpacing: 4,
                                    children: [
                                      for (final tag in _existingTags.take(20))
                                        FilterChip(
                                          label: Text(tag),
                                          selected: _tags.contains(tag),
                                          onSelected: (selected) {
                                            setState(() {
                                              if (selected) {
                                                _tags.add(tag);
                                              } else {
                                                _tags.remove(tag);
                                              }
                                            });
                                          },
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          _Panel(
                            title: l10n.miningDefinition,
                            child: draft.definitions.isEmpty
                                ? Text(
                                    l10n.miningNoDefinitions,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      for (final entry in draft.definitions)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                entry.source,
                                                style: theme
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: colors.primary,
                                                    ),
                                              ),
                                              Text(
                                                entry.definitions.join('; '),
                                                style:
                                                    theme.textTheme.bodyMedium,
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                          if (draft.sourcePath != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              '${l10n.miningSource}: ${draft.sourceTitle ?? draft.sourcePath}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.textFaint,
                              ),
                            ),
                          ],
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.draft,
    required this.expression,
    required this.reading,
    required this.sentence,
    required this.l10n,
  });

  final MiningDraft draft;
  final String expression;
  final String reading;
  final String sentence;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(AndilloRadii.xl),
        border: Border.all(color: colors.primary.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.style_outlined, color: colors.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                l10n.miningPreview,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                expression.isEmpty ? draft.expression : expression,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontFamily: 'NotoSansJP',
                  color: colors.primarySoft,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                reading.isEmpty ? (draft.reading ?? '') : reading,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DictionaryHoverText(
            text: sentence.isEmpty ? draft.sentence : sentence,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'NotoSansJP',
              fontSize: 24,
              height: 1.5,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        side: BorderSide(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(color: colors.text),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
