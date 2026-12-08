import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AiCardDraftDialog extends ConsumerStatefulWidget {
  const AiCardDraftDialog({
    required this.draft,
    this.sourceTitle,
    this.sourceEpisodeLabel,
    super.key,
  });

  final AiCardDraft draft;
  final String? sourceTitle;
  final String? sourceEpisodeLabel;

  @override
  ConsumerState<AiCardDraftDialog> createState() => _AiCardDraftDialogState();
}

class _AiCardDraftDialogState extends ConsumerState<AiCardDraftDialog> {
  late final TextEditingController _expression;
  late final TextEditingController _reading;
  late final TextEditingController _sentence;
  late final TextEditingController _translation;
  late final TextEditingController _definitions;
  late final TextEditingController _notes;
  List<DeckNode> _decks = const [];
  String? _deckId;
  var _loading = true;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    _expression = TextEditingController(text: draft.expression);
    _reading = TextEditingController(text: draft.reading ?? '');
    _sentence = TextEditingController(text: draft.sentence);
    _translation = TextEditingController(text: draft.translation ?? '');
    _definitions = TextEditingController(text: draft.definitions.join('\n'));
    _notes = TextEditingController(text: draft.notes ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDecks());
  }

  Future<void> _loadDecks() async {
    final repository = ref.read(miningRepositoryProvider);
    final fallback = await repository.ensureDefaultDeck();
    final decks = await repository.getDecks();
    if (!mounted) {
      return;
    }
    setState(() {
      _decks = decks;
      _deckId = decks.any((deck) => deck.id == fallback)
          ? fallback
          : decks.firstOrNull?.id;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _expression.dispose();
    _reading.dispose();
    _sentence.dispose();
    _translation.dispose();
    _definitions.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final deckId = _deckId;
    final expression = _expression.text.trim();
    final sentence = _sentence.text.trim();
    if (deckId == null || expression.isEmpty || sentence.isEmpty) {
      setState(() => _error = l10n.miningRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final definitions = _definitions.text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList(growable: false);
      final reading = _reading.text.trim();
      final translation = _translation.text.trim();
      final noteId = await ref
          .read(miningRepositoryProvider)
          .createNote(
            NoteInput(
              deckId: deckId,
              draft: MiningDraft(
                expression: expression,
                reading: reading.isEmpty ? null : reading,
                sentence: sentence,
                translation: translation.isEmpty ? null : translation,
                definitions: definitions.isEmpty
                    ? const []
                    : [
                        MiningDefinition(
                          source: 'AI draft',
                          expression: expression,
                          reading: reading.isEmpty ? null : reading,
                          definitions: definitions,
                        ),
                      ],
                sourceTitle: widget.sourceTitle,
                sourceEpisodeLabel: widget.sourceEpisodeLabel,
              ),
              userNotes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
              includeAudio: false,
              includeImage: false,
              includeVideo: false,
            ),
          );
      if (mounted) {
        Navigator.of(context).pop(noteId);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = '$error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 820),
        child: _loading
            ? const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.playlist_add, color: colors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.aiDraftReview,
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
                    const SizedBox(height: 6),
                    Text(
                      l10n.aiDraftHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _deckId,
                      decoration: InputDecoration(
                        labelText: l10n.aiDraftDeck,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final deck in _decks)
                          DropdownMenuItem(
                            value: deck.id,
                            child: Text(deck.displayPath),
                          ),
                      ],
                      onChanged: (value) => setState(() => _deckId = value),
                    ),
                    const SizedBox(height: 10),
                    _field(_expression, l10n.aiDraftExpression),
                    const SizedBox(height: 10),
                    _field(_reading, l10n.aiDraftReading),
                    const SizedBox(height: 10),
                    _field(_sentence, l10n.aiDraftSentence, maxLines: 2),
                    const SizedBox(height: 10),
                    _field(_translation, l10n.aiDraftTranslation, maxLines: 2),
                    const SizedBox(height: 10),
                    _field(_definitions, l10n.aiDraftDefinitions, maxLines: 4),
                    const SizedBox(height: 10),
                    _field(_notes, l10n.aiDraftNotes, maxLines: 2),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(_error!, style: TextStyle(color: colors.coral)),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _saving
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: Text(l10n.commonCancel),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: const Icon(Icons.check, size: 18),
                          label: Text(l10n.aiDraftSave),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
