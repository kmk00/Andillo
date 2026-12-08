import 'dart:io';

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/mining/data/mining_repository.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mobile/data/mobile_card_export_service.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exports a self-contained mobile card browser', () async {
    final database = AppDatabase.memory();
    final mediaRoot = await Directory.systemTemp.createTemp('andillo-mobile-');
    addTearDown(() async {
      await database.close();
      if (mediaRoot.existsSync()) {
        await mediaRoot.delete(recursive: true);
      }
    });

    final mining = MiningRepository(database);
    final deckId = await mining.ensureDefaultDeck();
    await mining.createNote(
      NoteInput(
        deckId: deckId,
        draft: const MiningDraft(
          expression: '映画',
          reading: 'えいが',
          sentence: '映画を見ました。',
          translation: 'I watched a movie.',
          definitions: [
            MiningDefinition(
              source: 'Test Dictionary',
              expression: '映画',
              reading: 'えいが',
              definitions: ['movie', 'film'],
            ),
          ],
        ),
        tags: const ['jlpt::n4'],
      ),
    );

    final output = File('${mediaRoot.path}/andillo-mobile/index.html');
    final result = await MobileCardExportService(
      reviews: ReviewRepository(database, MediaRepository(database)),
      store: MediaStore(mediaRoot),
    ).export(deckId: deckId, deckName: 'Anime', output: output);

    expect(result.cards, 1);
    expect(output.existsSync(), isTrue);
    final html = output.readAsStringSync();
    expect(html, contains('Anime'));
    expect(html, contains('映画'));
    expect(html, contains('I watched a movie.'));
    expect(html, contains('Test Dictionary'));
    expect(html, contains('movie'));
  });
}
