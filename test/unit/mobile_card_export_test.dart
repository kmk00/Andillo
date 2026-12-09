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
    final fixture = await _seed();

    final output = File('${fixture.mediaRoot.path}/andillo-mobile/index.html');
    final result = await fixture.service.export(
      deckId: fixture.deckId,
      deckName: 'Anime',
      output: output,
    );

    expect(result.cards, 1);
    expect(output.existsSync(), isTrue);
    final html = output.readAsStringSync();
    expect(html, contains('Anime'));
    expect(html, contains('映画'));
    expect(html, contains('I watched a movie.'));
    expect(html, contains('Test Dictionary'));
    expect(html, contains('movie'));
  });

  test('PWA HTML advertises a manifest and home-screen metadata', () async {
    final fixture = await _seed();

    final html = await fixture.service.buildHtml(
      deckId: fixture.deckId,
      deckName: 'Anime',
      pwa: true,
    );

    expect(html, contains('<link rel="manifest" href="manifest.webmanifest">'));
    expect(html, contains('name="apple-mobile-web-app-capable"'));
    expect(html, contains('name="theme-color"'));
    expect(html, contains("navigator.serviceWorker.register('sw.js')"));
    expect(html, contains('serviceWorker'));
  });

  test('generated HTML is mobile-first and scrolls on phones', () async {
    final fixture = await _seed();

    final html = await fixture.service.buildHtml(
      deckId: fixture.deckId,
      deckName: 'Anime',
      pwa: true,
    );

    // Page scrolling and dynamic viewport units.
    expect(html, contains('min-height:100dvh'));
    expect(html, contains('overflow-y:auto'));
    expect(html, contains('-webkit-overflow-scrolling:touch'));
    expect(html, contains('overscroll-behavior-y:contain'));

    // Safe-area handling for notches and the home indicator.
    expect(html, contains('env(safe-area-inset-top)'));
    expect(html, contains('env(safe-area-inset-bottom)'));
    expect(html, contains('env(safe-area-inset-left)'));
    expect(html, contains('env(safe-area-inset-right)'));

    // Phone layout and full-screen detail dialog.
    expect(html, contains('@media (max-width: 640px)'));
    expect(html, contains('height:100dvh'));
    expect(html, contains('max-height:100dvh'));
    expect(html, contains('max-height:none'));
    expect(html, contains('dialog::backdrop'));

    // Long unbroken strings and button reset must not overflow at 320px.
    expect(html, contains('overflow-wrap:anywhere'));
    expect(html, contains('word-break:break-word'));
    expect(html, contains('appearance:none'));
    expect(html, contains('min-width:0'));
    expect(html, contains('cursor:pointer'));

    // Accessibility and iOS input zoom.
    expect(html, contains('@media (prefers-reduced-motion: reduce)'));
    expect(html, contains('font-size:16px'));
    expect(html, contains('modal-open'));
  });

  test('empty decks render a friendly browser empty state', () async {
    final fixture = await _seed(withNote: false);

    final html = await fixture.service.buildHtml(
      deckId: fixture.deckId,
      deckName: 'Anime',
      pwa: true,
    );

    expect(html, contains('No cards in this deck yet.'));
  });
}

class _Fixture {
  const _Fixture({
    required this.database,
    required this.mediaRoot,
    required this.deckId,
    required this.service,
  });

  final AppDatabase database;
  final Directory mediaRoot;
  final String deckId;
  final MobileCardExportService service;
}

Future<_Fixture> _seed({bool withNote = true}) async {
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
  if (withNote) {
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
  }

  return _Fixture(
    database: database,
    mediaRoot: mediaRoot,
    deckId: deckId,
    service: MobileCardExportService(
      reviews: ReviewRepository(database, MediaRepository(database)),
      store: MediaStore(mediaRoot),
    ),
  );
}
