import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AiCardDraftDialog extends ConsumerStatefulWidget {
  const AiCardDraftDialog({
    required this.draft,
    this.sourceTitle,
    this.sourceEpisodeLabel,
    this.playbackContext,
    super.key,
  });

  final AiCardDraft draft;
  final String? sourceTitle;
  final String? sourceEpisodeLabel;
  final AiPlaybackContext? playbackContext;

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
  late final AppPreferences _preferences;
  var _preferencesApplied = false;
  var _includeAudio = false;
  var _includeImage = false;
  var _includeVideo = false;
  late int _videoHeight;
  late int _paddingMs;

  bool get _canGenerateMedia =>
      widget.playbackContext?.canGenerateMedia ?? false;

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
    final loaded = ref.read(appPreferencesProvider).value;
    _preferences = loaded ?? const AppPreferences();
    _applyPreferences(_preferences, markApplied: loaded != null);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDecks());
  }

  void _applyPreferences(
    AppPreferences preferences, {
    bool markApplied = true,
  }) {
    _preferencesApplied = markApplied;
    _videoHeight = preferences.videoHeight;
    _paddingMs = preferences.miningPaddingMs;
    final canGenerate = _canGenerateMedia;
    _includeAudio = canGenerate;
    _includeImage = canGenerate;
    _includeVideo = canGenerate && preferences.includeVideo;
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
      final playback = widget.playbackContext;
      final canGenerate = playback?.canGenerateMedia ?? false;
      final includeAudio = canGenerate && _includeAudio;
      final includeImage = canGenerate && _includeImage;
      final includeVideo = canGenerate && _includeVideo;
      final draft = MiningDraft(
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
        sourcePath: playback?.sourcePath,
        sourceTimestampMs: playback?.sentenceStartMs,
        sentenceEndMs: playback?.sentenceEndMs,
        sourceTitle: playback?.sourceTitle ?? widget.sourceTitle,
        sourceEpisodeLabel:
            playback?.sourceEpisodeLabel ?? widget.sourceEpisodeLabel,
        audioTrack: playback?.audioTrack ?? 0,
        origin: MiningOrigin.ai,
      );
      final repository = ref.read(miningRepositoryProvider);
      final noteId = await repository.createNote(
        NoteInput(
          deckId: deckId,
          draft: draft,
          userNotes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          includeAudio: includeAudio,
          includeImage: includeImage,
          includeVideo: includeVideo,
          videoHeight: _videoHeight,
          paddingMs: _paddingMs,
        ),
      );
      final hasMedia = includeAudio || includeImage || includeVideo;
      if (hasMedia) {
        try {
          await ref
              .read(mediaJobServiceProvider)
              .enqueueNote(
                noteId: noteId,
                payload: MediaJobPayload(
                  sourcePath: draft.sourcePath!,
                  startMs: draft.sourceTimestampMs!,
                  endMs: draft.sentenceEndMs!,
                  role: 'sentence_audio',
                  audioTrack: draft.audioTrack,
                  paddingMs: _paddingMs,
                  videoHeight: _videoHeight,
                ),
                includeAudio: includeAudio,
                includeImage: includeImage,
                includeVideo: includeVideo,
                videoHeight: _videoHeight,
                paddingMs: _paddingMs,
              );
        } on Object {
          // The card is saved; media can be regenerated from the deck.
        }
      }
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
    ref.listen(appPreferencesProvider, (previous, next) {
      final preferences = next.value;
      if (preferences == null || _preferencesApplied) {
        return;
      }
      setState(() => _applyPreferences(preferences));
    });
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
                    const SizedBox(height: 12),
                    _buildMediaSection(l10n, colors, theme),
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

  Widget _buildMediaSection(
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    final playback = widget.playbackContext;
    if (playback == null || !_canGenerateMedia) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.amber.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AndilloRadii.md),
          border: Border.all(color: colors.amber.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 16, color: colors.amber),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.aiDraftMediaUnavailable,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      );
    }
    final items = [
      if (_includeAudio) l10n.aiDraftMediaAudio,
      if (_includeImage) l10n.aiDraftMediaImage,
      if (_includeVideo) l10n.aiDraftMediaVideo,
    ];
    return Material(
      color: colors.surface.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        side: BorderSide(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.movie_outlined, size: 16, color: colors.primary),
                const SizedBox(width: 6),
                Text(
                  l10n.aiDraftMedia,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primarySoft,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              l10n.aiDraftSource(playback.sourceLabel),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textFaint,
              ),
            ),
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _includeAudio,
              onChanged: (value) =>
                  setState(() => _includeAudio = value ?? false),
              title: Text(l10n.aiDraftMediaAudio),
            ),
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _includeImage,
              onChanged: (value) =>
                  setState(() => _includeImage = value ?? false),
              title: Text(l10n.aiDraftMediaImage),
            ),
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _includeVideo,
              onChanged: (value) =>
                  setState(() => _includeVideo = value ?? false),
              title: Text(l10n.aiDraftMediaVideo),
            ),
            Text(
              items.isEmpty
                  ? l10n.aiDraftMediaNone
                  : l10n.aiDraftMediaSummary(items.join(', ')),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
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
