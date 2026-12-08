import 'package:andillo/core/srs/fsrs_adapter.dart';
import 'package:andillo/features/review/data/review_repository.dart';

class ReviewSummary {
  const ReviewSummary({
    required this.reviewed,
    required this.again,
    required this.hard,
    required this.good,
    required this.easy,
    required this.elapsed,
  });

  final int reviewed;
  final int again;
  final int hard;
  final int good;
  final int easy;
  final Duration elapsed;

  double get retention {
    if (reviewed == 0) {
      return 0;
    }
    return (good + easy) / reviewed;
  }
}

class ReviewSession {
  ReviewSession({
    required this.repository,
    required this.queue,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _startedAt = (clock ?? DateTime.now)();

  final ReviewRepository repository;
  final ReviewQueue queue;
  final DateTime Function() _clock;
  final DateTime _startedAt;
  final _undoStack = <_UndoEntry>[];
  final _ratings = <SrsRating>[];

  int index = 0;
  bool revealed = false;
  bool finished = false;
  DateTime? _shownAt;

  ReviewItem? get current {
    if (finished || index >= queue.items.length) {
      return null;
    }
    return queue.items[index];
  }

  bool get canUndo => _undoStack.isNotEmpty;

  Future<Map<SrsRating, Duration>> previewIntervals() async {
    final item = current;
    if (item == null) {
      return const {};
    }
    return await repository.previewIntervals(item, now: _clock());
  }

  void reveal() {
    if (current == null || revealed) {
      return;
    }
    revealed = true;
    _shownAt ??= _clock();
  }

  Future<ReviewAnswer?> revealAndAnswer(SrsRating rating) {
    reveal();
    return answer(rating);
  }

  Future<ReviewAnswer?> answer(SrsRating rating) async {
    final item = current;
    if (item == null || !revealed) {
      return null;
    }
    final now = _clock();
    final duration = _shownAt == null
        ? null
        : now.difference(_shownAt!).inMilliseconds;
    final result = await repository.answer(
      item,
      rating,
      now: now,
      durationMs: duration,
    );
    _undoStack.add(
      _UndoEntry(answer: result, index: index, revealed: revealed),
    );
    _ratings.add(rating);
    index++;
    revealed = false;
    _shownAt = null;
    if (index >= queue.items.length) {
      finished = true;
    }
    return result;
  }

  Future<bool> undo() async {
    if (_undoStack.isEmpty) {
      return false;
    }
    final entry = _undoStack.removeLast();
    await repository.undo(entry.answer);
    index = entry.index;
    revealed = entry.revealed;
    finished = false;
    _shownAt = _clock();
    if (_ratings.isNotEmpty) {
      _ratings.removeLast();
    }
    return true;
  }

  void skip() {
    if (current == null) {
      return;
    }
    index++;
    revealed = false;
    _shownAt = null;
    if (index >= queue.items.length) {
      finished = true;
    }
  }

  ReviewSummary get summary {
    return ReviewSummary(
      reviewed: _ratings.length,
      again: _ratings.where((rating) => rating == SrsRating.again).length,
      hard: _ratings.where((rating) => rating == SrsRating.hard).length,
      good: _ratings.where((rating) => rating == SrsRating.good).length,
      easy: _ratings.where((rating) => rating == SrsRating.easy).length,
      elapsed: _clock().difference(_startedAt),
    );
  }
}

class _UndoEntry {
  const _UndoEntry({
    required this.answer,
    required this.index,
    required this.revealed,
  });

  final ReviewAnswer answer;
  final int index;
  final bool revealed;
}
