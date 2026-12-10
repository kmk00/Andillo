import 'package:andillo/features/mining/application/composer_defaults.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('remembers and clears the last deck and tags', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(composerDefaultsProvider.notifier);

    expect(container.read(composerDefaultsProvider).isEmpty, isTrue);

    controller.remember(
      scope: 'episode-1',
      deckId: 'deck-1',
      tags: const ['source::frieren', '  ', 'jlpt::n4'],
    );
    final state = container.read(composerDefaultsProvider);
    expect(state.deckId, 'deck-1');
    expect(state.tags, ['source::frieren', 'jlpt::n4']);
    expect(state.matchesScope('episode-1'), isTrue);
    expect(state.matchesScope('episode-2'), isFalse);

    controller.clear();
    expect(container.read(composerDefaultsProvider).isEmpty, isTrue);
  });

  test('forScope hides defaults from a different source', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(composerDefaultsProvider.notifier)
      ..remember(
        scope: 'episode-1',
        deckId: 'deck-1',
        tags: const ['session::tag'],
      );

    expect(controller.forScope('episode-1').deckId, 'deck-1');
    expect(controller.forScope('episode-2').isEmpty, isTrue);
  });
}
