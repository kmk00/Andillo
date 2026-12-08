enum AnkiDuplicatePolicy {
  skip('skip', 'Skip existing notes'),
  update('update', 'Update existing notes');

  AnkiDuplicatePolicy(this.value, this.label);

  final String value;
  final String label;
}

class AnkiImportOptions {
  const AnkiImportOptions({
    this.duplicatePolicy = AnkiDuplicatePolicy.skip,
    this.importScheduling = true,
  });

  final AnkiDuplicatePolicy duplicatePolicy;
  final bool importScheduling;
}

class AnkiExportOptions {
  const AnkiExportOptions({
    this.deckId,
    this.includeMedia = true,
    this.includeScheduling = true,
  });

  final String? deckId;
  final bool includeMedia;
  final bool includeScheduling;
}

class AnkiDeckPreview {
  const AnkiDeckPreview({required this.name, required this.noteCount});

  final String name;
  final int noteCount;
}

class AnkiImportPreview {
  const AnkiImportPreview({
    required this.packageName,
    required this.noteCount,
    required this.cardCount,
    required this.newNoteCount,
    required this.duplicateNoteCount,
    required this.mediaReferenceCount,
    required this.decks,
    required this.tags,
    required this.warnings,
    required this.unsupportedModels,
    required this.hasScheduling,
  });

  final String packageName;
  final int noteCount;
  final int cardCount;
  final int newNoteCount;
  final int duplicateNoteCount;
  final int mediaReferenceCount;
  final List<AnkiDeckPreview> decks;
  final List<String> tags;
  final List<String> warnings;
  final List<String> unsupportedModels;
  final bool hasScheduling;

  bool get hasDuplicates => duplicateNoteCount > 0;
}

class AnkiImportResult {
  const AnkiImportResult({
    required this.importedNotes,
    required this.updatedNotes,
    required this.skippedNotes,
    required this.importedCards,
    required this.importedTags,
    required this.importedMedia,
    required this.createdDecks,
    required this.warnings,
  });

  final int importedNotes;
  final int updatedNotes;
  final int skippedNotes;
  final int importedCards;
  final int importedTags;
  final int importedMedia;
  final int createdDecks;
  final List<String> warnings;

  int get touchedNotes => importedNotes + updatedNotes;
}

class AnkiExportResult {
  const AnkiExportResult({
    required this.filePath,
    required this.bytes,
    required this.notes,
    required this.cards,
    required this.mediaFiles,
    required this.warnings,
  });

  final String filePath;
  final int bytes;
  final int notes;
  final int cards;
  final int mediaFiles;
  final List<String> warnings;
}

class AnkiFormatException implements Exception {
  const AnkiFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}
