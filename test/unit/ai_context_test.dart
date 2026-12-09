import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/data/ai_context_repository.dart';
import 'package:andillo/features/ai/data/ai_prompt_preset_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/word_notes/data/word_note_repository.dart';
import 'package:andillo/features/word_notes/domain/word_note_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late MiningRepository mining;

  setUp(() {
    database = AppDatabase.memory();
    mining = MiningRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('finds related local notes for the selected word only', () async {
    final deck = await mining.ensureDefaultDeck();
    await mining.createNote(
      NoteInput(
        deckId: deck,
        draft: const MiningDraft(
          expression: '映画',
          reading: 'えいが',
          sentence: '昨日は友達と新しい映画を見ました。',
        ),
        tags: const ['source::k-on'],
      ),
    );
    await mining.createNote(
      NoteInput(
        deckId: deck,
        draft: const MiningDraft(
          expression: '電車',
          reading: 'でんしゃ',
          sentence: '電車で学校へ行きます。',
        ),
      ),
    );

    final notes = await AiContextRepository(database).findRelatedNotes(
      context: const AiContext(
        locale: 'en',
        currentLine: AiLine(text: '映画を見ました。'),
        selectedWord: AiWordContext(expression: '映画', matchedForm: '映画'),
      ),
    );

    expect(notes, hasLength(1));
    expect(notes.single.expression, '映画');
    expect(notes.single.reading, 'えいが');
    expect(notes.single.tags, contains('source::k-on'));
    expect(notes.single.state, 'new');
  });

  test('includes word notes as local AI context', () async {
    await WordNoteRepository(database).create(
      const WordNoteInput(
        expression: '映画',
        reading: 'えいが',
        title: 'Mnemonic',
        body: 'A moving picture = movie.',
        origin: WordNoteOrigin.ai,
        aiAction: 'explain_word',
      ),
    );

    final notes = await AiContextRepository(database).findRelatedNotes(
      context: const AiContext(
        locale: 'en',
        currentLine: AiLine(text: '映画を見ました。'),
        selectedWord: AiWordContext(expression: '映画', matchedForm: '映画'),
      ),
    );

    expect(notes, isNotEmpty);
    expect(notes.first.expression, '映画');
    expect(notes.first.tags, contains('word_note'));
    expect(notes.first.state, 'word_note');
    expect(notes.first.sentence, contains('Mnemonic'));
    expect(notes.first.sentence, contains('movie'));
  });

  test('returns nothing when the line has no usable local matches', () async {
    final notes = await AiContextRepository(database).findRelatedNotes(
      context: const AiContext(
        locale: 'en',
        currentLine: AiLine(text: 'hello'),
      ),
    );
    expect(notes, isEmpty);
  });

  test('saved prompt presets survive repository recreation', () async {
    final settings = SettingsRepository(database);
    final repository = AiPromptPresetRepository(settings);
    final saved = await repository.save(
      name: 'JLPT focus',
      instruction: 'Prefer N3 vocabulary and mark harder words.',
    );

    final reopened = AiPromptPresetRepository(SettingsRepository(database));
    final presets = await reopened.list();
    expect(presets.map((preset) => preset.name), contains('JLPT focus'));
    expect(
      presets.firstWhere((preset) => preset.id == saved.id).instruction,
      contains('N3'),
    );

    await reopened.delete(saved.id);
    expect(
      (await reopened.list()).map((preset) => preset.id),
      isNot(contains(saved.id)),
    );
  });
}
