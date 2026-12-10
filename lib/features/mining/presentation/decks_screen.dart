import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/anki/data/anki_service.dart';
import 'package:andillo/features/anki/domain/anki_models.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mining/presentation/mining_labels.dart';
import 'package:andillo/features/mining/presentation/note_media_dialog.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:andillo/features/review/presentation/daily_study_plan_card.dart';
import 'package:andillo/features/review/presentation/deck_options_dialog.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DecksScreen extends ConsumerStatefulWidget {
  const DecksScreen({super.key});

  static ValueKey<String> deckThumbnailKey(String deckId) =>
      ValueKey('deck-background-thumbnail-$deckId');

  @override
  ConsumerState<DecksScreen> createState() => _DecksScreenState();
}

class _DecksScreenState extends ConsumerState<DecksScreen> {
  List<DeckNode> _decks = const [];
  List<NoteSummary> _notes = const [];
  List<String> _tags = const [];
  List<SavedFilter> _savedFilters = const [];
  String? _selectedDeckId;
  String? _tagFilter;
  String _stateFilter = 'all';
  String _mediaFilter = 'all';
  String _dueFilter = 'all';
  final Set<String> _selectedNoteIds = {};
  Set<String> _leechNoteIds = {};
  bool _loading = true;
  Timer? _searchDebounce;
  final _searchController = TextEditingController();
  late final ActiveDeckBackground _deckBackground;

  @override
  void initState() {
    super.initState();
    _deckBackground = ref.read(activeDeckBackgroundProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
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

  Future<void> _loadAll() async {
    try {
      final repository = ref.read(miningRepositoryProvider);
      await repository.ensureDefaultDeck();
      final decks = await repository.getDecks();
      final tags = await repository.getTags();
      final filters = await repository.getSavedFilters();
      if (!mounted) {
        return;
      }
      final selected = decks.any((deck) => deck.id == _selectedDeckId)
          ? _selectedDeckId
          : (decks.isEmpty ? null : decks.first.id);
      setState(() {
        _decks = decks;
        _tags = tags;
        _savedFilters = filters;
        _selectedDeckId = selected;
        _loading = false;
      });
      _syncActiveDeckBackground();
      await _loadNotes();
      if (Platform.environment['ANDILLO_OPEN_FIRST_NOTE'] == '1' &&
          _notes.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            unawaited(_openNote(_notes.first));
          }
        });
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _loadNotes() async {
    final repository = ref.read(miningRepositoryProvider);
    final notes = await repository.getNotes(
      deckId: _selectedDeckId,
      search: _searchController.text,
      tag: _tagFilter,
      states: switch (_stateFilter) {
        'new' => const {'new'},
        'learning' => const {'learning', 'relearning'},
        'review' => const {'review'},
        _ => const {},
      },
      hasMedia: switch (_mediaFilter) {
        'with' => true,
        'without' => false,
        _ => null,
      },
      dueBefore: _dueFilter == 'today' ? _endOfToday() : null,
    );
    final leeches = await ref
        .read(reviewRepositoryProvider)
        .leeches(deckId: _selectedDeckId);
    if (!mounted) {
      return;
    }
    final noteIds = notes.map((note) => note.id).toSet();
    setState(() {
      _notes = notes;
      _leechNoteIds = leeches.map((item) => item.note.id).toSet();
      _selectedNoteIds.removeWhere((id) => !noteIds.contains(id));
    });
  }

  DateTime _endOfToday() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  void _selectDeck(String? id) {
    setState(() {
      _selectedDeckId = id;
      _selectedNoteIds.clear();
    });
    _syncActiveDeckBackground();
    unawaited(_loadNotes());
  }

  void _syncActiveDeckBackground() {
    final deck = _decks.where((node) => node.id == _selectedDeckId).firstOrNull;
    ref.read(activeDeckBackgroundProvider.notifier).path = deck?.backgroundPath;
  }

  Future<void> _createDeck() async {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController();
    var parentId = _selectedDeckId ?? (_decks.isEmpty ? null : _decks.first.id);
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.decksCreateTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.decksName,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: parentId,
                decoration: InputDecoration(
                  labelText: l10n.decksParent,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<String?>(child: Text(l10n.decksAllNotes)),
                  for (final deck in _decks)
                    DropdownMenuItem<String?>(
                      value: deck.id,
                      child: Text(deck.displayPath),
                    ),
                ],
                onChanged: (value) => setDialogState(() => parentId = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.commonCreate),
            ),
          ],
        ),
      ),
    );
    if (created != true) {
      nameController.dispose();
      return;
    }
    final name = nameController.text.trim();
    nameController.dispose();
    if (name.isEmpty) {
      return;
    }
    final id = await ref
        .read(miningRepositoryProvider)
        .createDeck(name, parentId: parentId);
    await _loadAll();
    _selectDeck(id);
  }

  Future<void> _renameDeck(DeckNode deck) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: deck.name);
    final renamed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.decksRenameTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.decksName,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    final name = controller.text.trim();
    controller.dispose();
    if (renamed != true || name.isEmpty) {
      return;
    }
    await ref.read(miningRepositoryProvider).renameDeck(deck.id, name);
    await _loadAll();
  }

  Future<void> _deleteDeck(DeckNode deck) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.decksDeleteTitle),
        content: Text(l10n.decksDeleteConfirm(deck.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(miningRepositoryProvider).deleteDeck(deck.id);
    if (_selectedDeckId == deck.id) {
      _selectedDeckId = null;
    }
    await _loadAll();
  }

  Future<void> _openOptions(DeckNode deck) async {
    await showDialog<bool>(
      context: context,
      builder: (context) => DeckOptionsDialog(
        deckId: deck.id,
        onBackgroundChanged: (path) {
          if (_selectedDeckId == deck.id) {
            ref.read(activeDeckBackgroundProvider.notifier).path = path;
          }
        },
      ),
    );
    await _loadAll();
  }

  Future<void> _openNote(NoteSummary note) async {
    final row = await ref.read(miningRepositoryProvider).getNote(note.id);
    if (!mounted || row == null) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => NoteMediaDialog(note: row, summary: note),
    );
  }

  Future<void> _deleteNote(NoteSummary note) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.decksDeleteNote),
        content: Text(l10n.decksDeleteNoteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final repository = ref.read(miningRepositoryProvider);
    try {
      await repository.deleteNote(note.id);
      if (mounted) {
        setState(() {
          _notes = _notes
              .where((item) => item.id != note.id)
              .toList(growable: false);
        });
      }
      await _loadAll();
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  void _toggleNote(NoteSummary note, bool selected) {
    setState(() {
      if (selected) {
        _selectedNoteIds.add(note.id);
      } else {
        _selectedNoteIds.remove(note.id);
      }
    });
  }

  void _selectLeeches() {
    setState(
      () => _selectedNoteIds
        ..clear()
        ..addAll(_leechNoteIds),
    );
  }

  Future<void> _bulkTags() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.decksBulkTags),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.decksTagsLabel,
            helperText: l10n.decksTagsHint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    final tags = controller.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();
    controller.dispose();
    if (saved != true || tags.isEmpty) {
      return;
    }
    await ref
        .read(miningRepositoryProvider)
        .addTagsToNotes(_selectedNoteIds, tags);
    await _afterBulk(l10n.decksBulkDone(_selectedNoteIds.length));
  }

  Future<void> _bulkSuspend() async {
    final l10n = AppLocalizations.of(context);
    await ref
        .read(miningRepositoryProvider)
        .setNotesSuspended(_selectedNoteIds, suspended: true);
    await _afterBulk(l10n.decksBulkDone(_selectedNoteIds.length));
  }

  Future<void> _bulkReset() async {
    final l10n = AppLocalizations.of(context);
    await ref.read(miningRepositoryProvider).resetNotes(_selectedNoteIds);
    await _afterBulk(l10n.decksBulkDone(_selectedNoteIds.length));
  }

  Future<void> _bulkDelete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.decksBulkDelete),
        content: Text(l10n.decksBulkDeleteConfirm(_selectedNoteIds.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final count = _selectedNoteIds.length;
    await ref.read(miningRepositoryProvider).deleteNotes(_selectedNoteIds);
    await _afterBulk(l10n.decksBulkDone(count));
  }

  Future<void> _bulkMove() async {
    final l10n = AppLocalizations.of(context);
    final ids = _selectedNoteIds.toSet();
    if (ids.isEmpty) {
      return;
    }
    final selectedNotes = _notes
        .where((note) => ids.contains(note.id))
        .toList();
    final originalByDeck = <String, List<String>>{};
    for (final note in selectedNotes) {
      originalByDeck.putIfAbsent(note.deckId, () => []).add(note.id);
    }
    final target = await _pickMoveTarget(
      title: l10n.decksMoveTitle,
      disabledDeckIds: originalByDeck.keys.toSet(),
    );
    if (target == null || !mounted) {
      return;
    }
    await _moveNotes(
      ids: ids,
      targetDeckId: target,
      originalByDeck: originalByDeck,
    );
  }

  Future<void> _moveNote(NoteSummary note) async {
    final l10n = AppLocalizations.of(context);
    final target = await _pickMoveTarget(
      title: l10n.decksMoveTitle,
      disabledDeckIds: {note.deckId},
    );
    if (target == null || !mounted) {
      return;
    }
    await _moveNotes(
      ids: {note.id},
      targetDeckId: target,
      originalByDeck: {
        note.deckId: [note.id],
      },
    );
  }

  Future<void> _moveNotes({
    required Set<String> ids,
    required String targetDeckId,
    required Map<String, List<String>> originalByDeck,
  }) async {
    final l10n = AppLocalizations.of(context);
    final targetDeck = _decks
        .where((deck) => deck.id == targetDeckId)
        .firstOrNull;
    try {
      final moved = await ref
          .read(miningRepositoryProvider)
          .moveNotes(ids, targetDeckId);
      if (!mounted) {
        return;
      }
      setState(_selectedNoteIds.clear);
      await _loadAll();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            l10n.decksMoved(
              moved,
              targetDeck?.displayPath ?? l10n.decksMoveTitle,
            ),
          ),
          action: SnackBarAction(
            label: l10n.commonUndo,
            onPressed: () => unawaited(_undoMove(originalByDeck)),
          ),
        ),
      );
    } on Object catch (error) {
      if (mounted) {
        _snack('$error');
      }
    }
  }

  Future<void> _undoMove(Map<String, List<String>> originalByDeck) async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(miningRepositoryProvider);
    try {
      for (final entry in originalByDeck.entries) {
        await repository.moveNotes(entry.value, entry.key);
      }
      if (!mounted) {
        return;
      }
      await _loadAll();
      if (mounted) {
        _snack(l10n.decksMoveUndone);
      }
    } on Object catch (error) {
      if (mounted) {
        _snack('$error');
      }
    }
  }

  Future<String?> _pickMoveTarget({
    required String title,
    required Set<String> disabledDeckIds,
  }) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 440,
          height: 420,
          child: _decks.isEmpty
              ? Center(
                  child: Text(
                    l10n.decksNoDecks,
                    style: TextStyle(color: colors.textMuted),
                  ),
                )
              : ListView.builder(
                  itemCount: _decks.length,
                  itemBuilder: (context, index) {
                    final deck = _decks[index];
                    final disabled = disabledDeckIds.contains(deck.id);
                    return Padding(
                      padding: EdgeInsets.only(left: deck.depth * 14.0),
                      child: ListTile(
                        dense: true,
                        enabled: !disabled,
                        leading: Icon(
                          disabled
                              ? Icons.folder_off_outlined
                              : Icons.folder_outlined,
                          color: disabled ? colors.textFaint : colors.primary,
                        ),
                        title: Text(deck.displayPath),
                        subtitle: Text(
                          disabled
                              ? l10n.decksMoveCurrent
                              : l10n.decksCardsCount(deck.noteCount),
                          style: TextStyle(color: colors.textFaint),
                        ),
                        onTap: disabled
                            ? null
                            : () => Navigator.of(context).pop(deck.id),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
  }

  Future<void> _afterBulk(String message) async {
    if (!mounted) {
      return;
    }
    setState(_selectedNoteIds.clear);
    await _loadAll();
    if (mounted) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _showDuplicates() async {
    final l10n = AppLocalizations.of(context);
    final groups = await ref
        .read(reviewRepositoryProvider)
        .findDuplicateNotes(deckId: _selectedDeckId);
    if (!mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.decksDuplicatesTitle),
        content: SizedBox(
          width: 620,
          height: 420,
          child: groups.isEmpty
              ? Center(child: Text(l10n.decksDuplicatesNone))
              : ListView.builder(
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    final keep = group.notes.first;
                    return ListTile(
                      title: Text(keep.expression),
                      subtitle: Text(
                        '${keep.sentence}\n'
                        '${l10n.decksDuplicateCopies(group.notes.length)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: true,
                      trailing: FilledButton.tonal(
                        onPressed: group.notes.length < 2
                            ? null
                            : () async {
                                Navigator.of(context).pop();
                                await _mergeGroup(group);
                              },
                        child: Text(l10n.decksMerge),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonBack),
          ),
        ],
      ),
    );
  }

  Future<void> _mergeGroup(DuplicateNoteGroup group) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.decksMerge),
        content: Text(
          l10n.decksMergeConfirm(group.notes.length - 1, group.expression),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.decksMerge),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final repository = ref.read(reviewRepositoryProvider);
    final keepId = group.notes.first.id;
    for (final note in group.notes.skip(1)) {
      await repository.mergeDuplicateNotes(
        keepId: keepId,
        duplicateId: note.id,
      );
    }
    await _loadAll();
    if (mounted) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(l10n.decksMergeDone)));
    }
  }

  Future<void> _saveFilter() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: _tagFilter ?? _searchController.text,
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.decksSaveFilter),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.decksFilterName,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    final name = controller.text.trim();
    controller.dispose();
    if (saved != true || name.isEmpty) {
      return;
    }
    await ref.read(miningRepositoryProvider).saveFilter(name, {
      'deckId': _selectedDeckId,
      'tag': _tagFilter,
      'search': _searchController.text.trim(),
      'state': _stateFilter,
      'media': _mediaFilter,
      'due': _dueFilter,
    });
    await _loadAll();
  }

  Future<void> _applyFilter(SavedFilter filter) async {
    final deckId = filter.query['deckId'];
    final tag = filter.query['tag'];
    final search = filter.query['search'];
    final state = filter.query['state'];
    final media = filter.query['media'];
    final due = filter.query['due'];
    setState(() {
      if (deckId is String && _decks.any((deck) => deck.id == deckId)) {
        _selectedDeckId = deckId;
      }
      _tagFilter = tag is String ? tag : null;
      _searchController.text = search is String ? search : '';
      _stateFilter = state is String ? state : 'all';
      _mediaFilter = media is String ? media : 'all';
      _dueFilter = due is String ? due : 'all';
      _selectedNoteIds.clear();
    });
    await _loadNotes();
  }

  Future<void> _deleteFilter(SavedFilter filter) async {
    await ref.read(miningRepositoryProvider).deleteFilter(filter.id);
    await _loadAll();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), _loadNotes);
  }

  Future<void> _importAnki() async {
    final l10n = AppLocalizations.of(context);
    const typeGroup = XTypeGroup(label: 'Anki', extensions: ['apkg', 'zip']);
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) {
      return;
    }
    try {
      final service = ref.read(ankiServiceProvider);
      final preview = await service.previewImport(File(file.path));
      if (!mounted) {
        return;
      }
      final options = await showDialog<AnkiImportOptions>(
        context: context,
        builder: (context) => _AnkiImportDialog(preview: preview, l10n: l10n),
      );
      if (options == null) {
        return;
      }
      final result = await service.importPackage(
        File(file.path),
        options: options,
      );
      await _loadAll();
      if (mounted) {
        _snack(
          l10n.ankiImportDone(
            result.importedNotes,
            result.updatedNotes,
            result.skippedNotes,
          ),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        _snack(l10n.ankiImportFailed('$error'));
      }
    }
  }

  Future<void> _exportAnki() async {
    final l10n = AppLocalizations.of(context);
    final deck = _decks.where((deck) => deck.id == _selectedDeckId).firstOrNull;
    if (deck == null) {
      _snack(l10n.ankiExportNoDeck);
      return;
    }
    const typeGroup = XTypeGroup(label: 'Anki', extensions: ['apkg']);
    final location = await getSaveLocation(
      suggestedName: '${deck.name.replaceAll(' ', '-')}.apkg',
      acceptedTypeGroups: [typeGroup],
    );
    if (location == null) {
      return;
    }
    try {
      final result = await ref
          .read(ankiServiceProvider)
          .exportDeck(
            File(location.path),
            options: AnkiExportOptions(deckId: deck.id),
          );
      if (mounted) {
        _snack(
          l10n.ankiExportDone(result.notes, result.cards, result.mediaFiles),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        _snack(l10n.ankiExportFailed('$error'));
      }
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openPreview() async {
    final deckId = _selectedDeckId;
    final path = deckId == null
        ? '/decks/preview'
        : '/decks/preview?deckId=${Uri.encodeQueryComponent(deckId)}';
    await context.push(path);
    if (mounted) {
      _syncActiveDeckBackground();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final compactActions = MediaQuery.sizeOf(context).width < 900;

    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.navDecks),
        actions: [
          const HomeButton(),
          IconButton(
            tooltip: l10n.mobileExportTitle,
            onPressed: () => context.push('/decks/export'),
            icon: const Icon(Icons.phone_android_outlined),
          ),
          if (compactActions) ...[
            IconButton(
              tooltip: l10n.reviewStart,
              onPressed: () async {
                await context.push(
                  _selectedDeckId == null
                      ? '/review/all'
                      : '/review/deck-$_selectedDeckId',
                );
                if (mounted) {
                  await _loadAll();
                }
              },
              icon: const Icon(Icons.play_circle_outline),
            ),
            PopupMenuButton<String>(
              tooltip: l10n.ankiImport,
              onSelected: (value) {
                switch (value) {
                  case 'import':
                    unawaited(_importAnki());
                  case 'export':
                    unawaited(_exportAnki());
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'import',
                  child: Text(l10n.ankiImportTitle),
                ),
                PopupMenuItem(
                  value: 'export',
                  child: Text(l10n.ankiExportTitle),
                ),
              ],
            ),
            IconButton(
              tooltip: l10n.miningCreateDeck,
              onPressed: _createDeck,
              icon: const Icon(Icons.create_new_folder_outlined),
            ),
            const SizedBox(width: 8),
          ] else ...[
            TextButton.icon(
              onPressed: () async {
                await context.push(
                  _selectedDeckId == null
                      ? '/review/all'
                      : '/review/deck-$_selectedDeckId',
                );
                if (mounted) {
                  await _loadAll();
                }
              },
              icon: const Icon(Icons.play_circle_outline, size: 18),
              label: Text(l10n.reviewStart),
            ),
            PopupMenuButton<String>(
              tooltip: l10n.ankiImport,
              onSelected: (value) {
                switch (value) {
                  case 'import':
                    unawaited(_importAnki());
                  case 'export':
                    unawaited(_exportAnki());
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'import',
                  child: Text(l10n.ankiImportTitle),
                ),
                PopupMenuItem(
                  value: 'export',
                  child: Text(l10n.ankiExportTitle),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: _createDeck,
                icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                label: Text(l10n.miningCreateDeck),
              ),
            ),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 1000;
                if (narrow) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _CompactDeckSelector(
                          decks: _decks,
                          selectedId: _selectedDeckId,
                          l10n: l10n,
                          onSelect: _selectDeck,
                          onRename: _renameDeck,
                          onDelete: _deleteDeck,
                          onOptions: _openOptions,
                          onCreate: _createDeck,
                        ),
                        const SizedBox(height: 10),
                        Expanded(child: _buildNotes(l10n)),
                      ],
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 340,
                        child: _DeckList(
                          decks: _decks,
                          selectedId: _selectedDeckId,
                          l10n: l10n,
                          onSelect: _selectDeck,
                          onRename: _renameDeck,
                          onDelete: _deleteDeck,
                          onOptions: _openOptions,
                          onCreate: _createDeck,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: _buildNotes(l10n)),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildNotes(AppLocalizations l10n) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final selected = _decks
        .where((deck) => deck.id == _selectedDeckId)
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DailyStudyPlanCard(deckId: _selectedDeckId, compact: true),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, size: 20),
                  hintText: l10n.decksSearchHint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 10),
            DropdownButton<String?>(
              value: _tagFilter,
              hint: Text(l10n.decksAllTags),
              items: [
                DropdownMenuItem<String?>(child: Text(l10n.decksAllTags)),
                for (final tag in _tags)
                  DropdownMenuItem<String?>(value: tag, child: Text(tag)),
              ],
              onChanged: (value) {
                setState(() => _tagFilter = value);
                unawaited(_loadNotes());
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DropdownButton<String>(
              value: _stateFilter,
              items: [
                DropdownMenuItem(value: 'all', child: Text(l10n.decksStateAll)),
                DropdownMenuItem(value: 'new', child: Text(l10n.decksStateNew)),
                DropdownMenuItem(
                  value: 'learning',
                  child: Text(l10n.decksStateLearning),
                ),
                DropdownMenuItem(
                  value: 'review',
                  child: Text(l10n.decksStateReview),
                ),
              ],
              onChanged: (value) {
                setState(() => _stateFilter = value ?? 'all');
                unawaited(_loadNotes());
              },
            ),
            DropdownButton<String>(
              value: _mediaFilter,
              items: [
                DropdownMenuItem(value: 'all', child: Text(l10n.decksMediaAll)),
                DropdownMenuItem(
                  value: 'with',
                  child: Text(l10n.decksMediaWith),
                ),
                DropdownMenuItem(
                  value: 'without',
                  child: Text(l10n.decksMediaWithout),
                ),
              ],
              onChanged: (value) {
                setState(() => _mediaFilter = value ?? 'all');
                unawaited(_loadNotes());
              },
            ),
            DropdownButton<String>(
              value: _dueFilter,
              items: [
                DropdownMenuItem(value: 'all', child: Text(l10n.decksDueAll)),
                DropdownMenuItem(
                  value: 'today',
                  child: Text(l10n.decksDueToday),
                ),
              ],
              onChanged: (value) {
                setState(() => _dueFilter = value ?? 'all');
                unawaited(_loadNotes());
              },
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final filter in _savedFilters)
                InputChip(
                  label: Text(filter.name),
                  onPressed: () => _applyFilter(filter),
                  onDeleted: () => _deleteFilter(filter),
                ),
              TextButton.icon(
                onPressed: _saveFilter,
                icon: const Icon(Icons.filter_alt_outlined, size: 16),
                label: Text(l10n.decksSaveFilter),
              ),
              TextButton.icon(
                onPressed: _showDuplicates,
                icon: const Icon(Icons.join_inner, size: 16),
                label: Text(l10n.decksDuplicates),
              ),
            ],
          ),
        ),
        if (_leechNoteIds.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6, bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.amber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AndilloRadii.md),
              border: Border.all(color: colors.amber.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: colors.amber),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.decksLeechWarning(_leechNoteIds.length),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: _selectLeeches,
                  child: Text(l10n.decksLeechSelect),
                ),
              ],
            ),
          ),
        if (_selectedNoteIds.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4, bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AndilloRadii.md),
              border: Border.all(color: colors.primary.withValues(alpha: 0.35)),
            ),
            child: Wrap(
              spacing: 4,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.decksBulkSelected(_selectedNoteIds.length),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
                TextButton(
                  onPressed: _bulkTags,
                  child: Text(l10n.decksBulkTags),
                ),
                TextButton(
                  onPressed: _bulkMove,
                  child: Text(l10n.decksBulkMove),
                ),
                TextButton(
                  onPressed: _bulkSuspend,
                  child: Text(l10n.decksBulkSuspend),
                ),
                TextButton(
                  onPressed: _bulkReset,
                  child: Text(l10n.decksBulkReset),
                ),
                TextButton(
                  onPressed: _bulkDelete,
                  style: TextButton.styleFrom(foregroundColor: colors.coral),
                  child: Text(l10n.decksBulkDelete),
                ),
                IconButton(
                  onPressed: () => setState(_selectedNoteIds.clear),
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: l10n.commonCancel,
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              selected?.displayPath ?? l10n.decksAllNotes,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              l10n.decksCardsCount(_notes.length),
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.textFaint,
              ),
            ),
            OutlinedButton.icon(
              onPressed: _openPreview,
              icon: const Icon(Icons.view_carousel_outlined, size: 16),
              label: Text(l10n.decksPreview),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _notes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.style_outlined,
                        size: 40,
                        color: colors.textFaint,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.decksNoNotes,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.decksNoNotesBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  itemCount: _notes.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final note = _notes[index];
                    return _NoteCard(
                      note: note,
                      l10n: l10n,
                      selected: _selectedNoteIds.contains(note.id),
                      isLeech: _leechNoteIds.contains(note.id),
                      onSelected: (value) => _toggleNote(note, value),
                      onDelete: () => _deleteNote(note),
                      onMove: () => _moveNote(note),
                      onOpen: () => _openNote(note),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _AnkiImportDialog extends StatefulWidget {
  const _AnkiImportDialog({required this.preview, required this.l10n});

  final AnkiImportPreview preview;
  final AppLocalizations l10n;

  @override
  State<_AnkiImportDialog> createState() => _AnkiImportDialogState();
}

class _AnkiImportDialogState extends State<_AnkiImportDialog> {
  AnkiDuplicatePolicy _policy = AnkiDuplicatePolicy.skip;
  bool _scheduling = true;

  @override
  Widget build(BuildContext context) {
    final preview = widget.preview;
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(l10n.ankiImportPreviewTitle),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                preview.packageName,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.ankiImportSummary(
                  preview.noteCount,
                  preview.cardCount,
                  preview.mediaReferenceCount,
                ),
              ),
              const SizedBox(height: 6),
              Text(l10n.ankiImportNew(preview.newNoteCount)),
              if (preview.hasDuplicates)
                Text(l10n.ankiImportDuplicates(preview.duplicateNoteCount)),
              const SizedBox(height: 12),
              Text(l10n.ankiImportDecksLabel),
              for (final deck in preview.decks.take(8))
                Text('• ${deck.name} (${deck.noteCount})'),
              if (preview.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '${l10n.ankiImportTagsLabel}: ${preview.tags.take(12).join(', ')}',
                ),
              ],
              if (preview.unsupportedModels.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.ankiImportUnsupported,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                for (final model in preview.unsupportedModels.take(5))
                  Text('• $model'),
              ],
              if (preview.warnings.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(l10n.ankiImportWarnings),
                for (final warning in preview.warnings.take(5))
                  Text('• $warning'),
              ],
              const SizedBox(height: 12),
              if (preview.hasDuplicates)
                DropdownButtonFormField<AnkiDuplicatePolicy>(
                  initialValue: _policy,
                  decoration: InputDecoration(
                    labelText: l10n.ankiImportDuplicatePolicy,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final policy in AnkiDuplicatePolicy.values)
                      DropdownMenuItem(
                        value: policy,
                        child: Text(
                          policy == AnkiDuplicatePolicy.skip
                              ? l10n.ankiImportPolicySkip
                              : l10n.ankiImportPolicyUpdate,
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _policy = value);
                    }
                  },
                ),
              if (preview.hasScheduling)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _scheduling,
                  title: Text(l10n.ankiImportScheduling),
                  onChanged: (value) => setState(() => _scheduling = value),
                ),
              const SizedBox(height: 4),
              Text(
                l10n.ankiImportMediaNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            AnkiImportOptions(
              duplicatePolicy: _policy,
              importScheduling: _scheduling,
            ),
          ),
          child: Text(l10n.ankiImportConfirm),
        ),
      ],
    );
  }
}

class _DeckList extends StatelessWidget {
  const _DeckList({
    required this.decks,
    required this.selectedId,
    required this.l10n,
    required this.onSelect,
    required this.onRename,
    required this.onDelete,
    required this.onOptions,
    required this.onCreate,
  });

  final List<DeckNode> decks;
  final String? selectedId;
  final AppLocalizations l10n;
  final ValueChanged<String?> onSelect;
  final ValueChanged<DeckNode> onRename;
  final ValueChanged<DeckNode> onDelete;
  final ValueChanged<DeckNode> onOptions;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              leading: Icon(Icons.all_inbox_outlined, color: colors.primary),
              title: Text(l10n.decksAllNotes),
              selected: selectedId == null,
              selectedTileColor: colors.primary.withValues(alpha: 0.12),
              onTap: () => onSelect(null),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: decks.isEmpty
                ? Center(
                    child: Text(
                      l10n.decksNoDecks,
                      style: TextStyle(color: colors.textMuted),
                    ),
                  )
                : ListView.builder(
                    itemCount: decks.length,
                    itemBuilder: (context, index) {
                      final deck = decks[index];
                      final selected = deck.id == selectedId;
                      return Padding(
                        padding: EdgeInsets.only(left: deck.depth * 12.0),
                        child: Material(
                          color: Colors.transparent,
                          child: ListTile(
                            dense: true,
                            selected: selected,
                            selectedTileColor: colors.primary.withValues(
                              alpha: 0.12,
                            ),
                            leading: _DeckAvatar(
                              deck: deck,
                              selected: selected,
                            ),
                            title: Text(deck.name),
                            subtitle: Text(
                              '${l10n.decksNewCount(deck.newCount)} · '
                              '${l10n.decksDueCount(deck.dueCount)} · '
                              '${l10n.decksCardsCount(deck.noteCount)}',
                              style: TextStyle(color: colors.textFaint),
                            ),
                            onTap: () => onSelect(deck.id),
                            trailing: PopupMenuButton<String>(
                              tooltip: l10n.commonRename,
                              onSelected: (value) {
                                switch (value) {
                                  case 'rename':
                                    onRename(deck);
                                  case 'options':
                                    onOptions(deck);
                                  case 'delete':
                                    onDelete(deck);
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'rename',
                                  child: Text(l10n.commonRename),
                                ),
                                PopupMenuItem(
                                  value: 'options',
                                  child: Text(l10n.decksOptions),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l10n.commonDelete),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1),
          TextButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.miningCreateDeck),
          ),
        ],
      ),
    );
  }
}

class _DeckAvatar extends StatelessWidget {
  const _DeckAvatar({required this.deck, required this.selected});

  final DeckNode deck;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final path = deck.backgroundPath;
    final hasImage = path != null && path.isNotEmpty && File(path).existsSync();
    final radius = BorderRadius.circular(8);
    return SizedBox(
      width: 34,
      height: 34,
      child: ClipRRect(
        key: DecksScreen.deckThumbnailKey(deck.id),
        borderRadius: radius,
        child: hasImage
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _fallback(colors),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selected ? colors.primary : colors.border,
                      ),
                      borderRadius: radius,
                    ),
                  ),
                  if (deck.depth > 0)
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: colors.bgDeep.withValues(alpha: 0.7),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(6),
                          ),
                        ),
                        child: Icon(
                          Icons.subdirectory_arrow_right,
                          size: 11,
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                ],
              )
            : _fallback(colors),
      ),
    );
  }

  Widget _fallback(AndilloColors colors) {
    return ColoredBox(
      color: colors.surface.withValues(alpha: 0.8),
      child: Icon(
        deck.depth == 0
            ? Icons.folder_outlined
            : Icons.subdirectory_arrow_right,
        size: 18,
        color: selected ? colors.primary : colors.textMuted,
      ),
    );
  }
}

class _CompactDeckSelector extends StatelessWidget {
  const _CompactDeckSelector({
    required this.decks,
    required this.selectedId,
    required this.l10n,
    required this.onSelect,
    required this.onRename,
    required this.onDelete,
    required this.onOptions,
    required this.onCreate,
  });

  final List<DeckNode> decks;
  final String? selectedId;
  final AppLocalizations l10n;
  final ValueChanged<String?> onSelect;
  final ValueChanged<DeckNode> onRename;
  final ValueChanged<DeckNode> onDelete;
  final ValueChanged<DeckNode> onOptions;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final selected = decks.where((deck) => deck.id == selectedId).firstOrNull;
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 4),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.all_inbox_outlined, size: 18, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                isExpanded: true,
                value: selectedId,
                hint: Text(
                  l10n.decksAllNotes,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    child: Text(
                      l10n.decksAllNotes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  for (final deck in decks)
                    DropdownMenuItem<String?>(
                      value: deck.id,
                      child: Text(
                        deck.displayPath,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: onSelect,
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.decksOptions,
            onSelected: (value) {
              switch (value) {
                case 'create':
                  onCreate();
                case 'rename':
                  if (selected != null) {
                    onRename(selected);
                  }
                case 'options':
                  if (selected != null) {
                    onOptions(selected);
                  }
                case 'delete':
                  if (selected != null) {
                    onDelete(selected);
                  }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'create',
                child: Text(l10n.miningCreateDeck),
              ),
              if (selected != null) ...[
                PopupMenuItem(value: 'rename', child: Text(l10n.commonRename)),
                PopupMenuItem(value: 'options', child: Text(l10n.decksOptions)),
                PopupMenuItem(value: 'delete', child: Text(l10n.commonDelete)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.l10n,
    required this.selected,
    required this.isLeech,
    required this.onSelected,
    required this.onDelete,
    required this.onMove,
    required this.onOpen,
  });

  final NoteSummary note;
  final AppLocalizations l10n;
  final bool selected;
  final bool isLeech;
  final ValueChanged<bool> onSelected;
  final VoidCallback onDelete;
  final VoidCallback onMove;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AndilloRadii.md);
    return Semantics(
      button: true,
      label: note.expression,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onOpen,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected
                  ? colors.primary.withValues(alpha: 0.10)
                  : colors.surface.withValues(alpha: 0.72),
              borderRadius: radius,
              border: Border.all(
                color: selected
                    ? colors.primary
                    : colors.primary.withValues(
                        alpha: AndilloGlass.borderAlpha,
                      ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: selected,
                  onChanged: (value) => onSelected(value ?? false),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            note.expression,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontFamily: 'NotoSansJP',
                              color: colors.primarySoft,
                            ),
                          ),
                          if (note.reading != null)
                            Text(
                              note.reading!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          for (final type in note.cardTypes.take(2))
                            _Chip(
                              label: cardTypeLabel(
                                l10n,
                                CardType.fromValue(type),
                              ),
                              color: colors.primary,
                            ),
                          if (isLeech)
                            _Chip(
                              label: l10n.decksLeechBadge,
                              color: colors.amber,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        note.sentence,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontFamily: 'NotoSansJP',
                        ),
                      ),
                      if (note.tags.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (final tag in note.tags)
                              _Chip(label: tag, color: colors.sky),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.decksMoveAction,
                  onPressed: onMove,
                  icon: const Icon(Icons.drive_file_move_outline, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  tooltip: l10n.decksDeleteNote,
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  color: colors.coral,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}
