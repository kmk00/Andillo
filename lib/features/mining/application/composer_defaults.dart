import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Deck and tag selections remembered for the current viewing session.
///
/// The state is intentionally in-memory: it lives for as long as the app is
/// running and is scoped to the player source (usually the episode file), so
/// opening a different episode starts with a clean composer.
class ComposerDefaultsState {
  const ComposerDefaultsState({this.deckId, this.tags = const [], this.scope});

  static const empty = ComposerDefaultsState();

  final String? deckId;
  final List<String> tags;
  final String? scope;

  bool get isEmpty => deckId == null && tags.isEmpty;

  bool get hasDeck => deckId != null;

  bool matchesScope(String? value) => scope == value;

  ComposerDefaultsState copyWith({
    String? deckId,
    List<String>? tags,
    String? scope,
  }) {
    return ComposerDefaultsState(
      deckId: deckId ?? this.deckId,
      tags: tags ?? this.tags,
      scope: scope ?? this.scope,
    );
  }
}

final NotifierProvider<ComposerDefaultsController, ComposerDefaultsState>
composerDefaultsProvider =
    NotifierProvider<ComposerDefaultsController, ComposerDefaultsState>(
      ComposerDefaultsController.new,
    );

class ComposerDefaultsController extends Notifier<ComposerDefaultsState> {
  @override
  ComposerDefaultsState build() => ComposerDefaultsState.empty;

  /// Defaults usable for [scope]. A different source starts fresh.
  ComposerDefaultsState forScope(String? scope) {
    return state.matchesScope(scope) ? state : ComposerDefaultsState.empty;
  }

  /// Stores the deck and tags after a successful player save.
  void remember({
    required String? scope,
    required String deckId,
    required Iterable<String> tags,
  }) {
    final cleanTags = tags
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList(growable: false);
    state = ComposerDefaultsState(
      deckId: deckId,
      tags: List.unmodifiable(cleanTags),
      scope: scope,
    );
  }

  void clear() {
    state = ComposerDefaultsState.empty;
  }
}
