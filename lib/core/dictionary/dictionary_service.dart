import 'dart:convert';
import 'dart:math' as math;

import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/dictionary/deinflector.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final FutureProvider<DictionaryService> dictionaryServiceProvider =
    FutureProvider<DictionaryService>((ref) async {
      final rules = await rootBundle.loadString(
        'assets/dictionary/deinflect.json',
      );
      final deinflector = Deinflector.fromJson(
        jsonDecode(rules) as Map<String, dynamic>,
      );
      final service = DictionaryService(
        DictionaryRepository(ref.watch(appDatabaseProvider)),
        deinflector,
      );
      await service.initialize();
      return service;
    });

class DictionaryService {
  DictionaryService(this._repository, this._deinflector);

  final DictionaryRepository _repository;
  final Deinflector _deinflector;

  Deinflector get deinflector => _deinflector;

  List<DictionarySource> _sources = const [];
  Map<String, DictionarySource> _sourceById = const {};
  Set<String> _enabledSourceIds = const {};
  Map<String, int> _lookupMasks = const {};
  Set<String> _knownExpressions = const {};
  final _annotationCache = <String, AnnotatedLine>{};
  final _deinflectCache = <String, List<DeinflectedForm>>{};
  final _entryCache = <String, List<DictionaryEntry>>{};
  int _revision = 0;

  Future<void> initialize() => refresh();

  Future<void> refresh() async {
    _sources = await _repository.getSources();
    _sourceById = {for (final source in _sources) source.id: source};
    _enabledSourceIds = {
      for (final source in _sources)
        if (source.enabled) source.id,
    };
    _lookupMasks = await _repository.getLookupFormMasks(_enabledSourceIds);
    _knownExpressions = await _repository.getKnownExpressions();
    _annotationCache.clear();
    _deinflectCache.clear();
    _entryCache.clear();
    _revision++;
  }

  List<DictionarySource> get sources => _sources;

  /// Whether at least one imported source is enabled. The player uses this to
  /// avoid starting an annotation pass when no dictionary can answer lookups.
  bool get hasEnabledSources => _enabledSourceIds.isNotEmpty;

  /// Bumped whenever dictionary sources or known words change. Caches keyed by
  /// this value are invalidated after imports, refresh or known-word toggles.
  int get revision => _revision;

  Future<AnnotatedLine> annotate(String text) async {
    final cached = _annotationCache[text];
    if (cached != null) {
      return cached;
    }
    if (text.isEmpty) {
      return AnnotatedLine(text: text, tokens: const []);
    }

    final rawTokens = <_RawToken>[];
    final matchedForms = <String>{};
    var offset = 0;

    while (offset < text.length) {
      _RawToken? best;
      _RawToken? fallback;
      final maxLength = math.min(24, text.length - offset);
      for (var length = maxLength; length >= 1; length--) {
        final prefix = text.substring(offset, offset + length);
        final forms = _deinflectCache.putIfAbsent(prefix, () {
          return _deinflector
              .deinflect(prefix, maxForms: 120)
              .where(_formMatchesDictionary)
              .toList(growable: false);
        });
        if (forms.isEmpty) {
          continue;
        }
        final sorted = [...forms]..sort((a, b) => a.depth.compareTo(b.depth));
        final candidate = _RawToken(
          start: offset,
          end: offset + length,
          surface: prefix,
          form: sorted.first,
        );
        if (_hasPlausibleBoundary(candidate)) {
          best = candidate;
          break;
        }
        // Keep the longest candidate as a fallback so unusual dictionary
        // entries still resolve instead of degrading into single characters.
        fallback ??= candidate;
      }
      best ??= fallback;

      if (best == null) {
        rawTokens.add(
          _RawToken(start: offset, end: offset + 1, surface: text[offset]),
        );
        offset += 1;
      } else {
        rawTokens.add(best);
        matchedForms.add(best.form!.text);
        offset = best.end;
      }
    }

    final rowsByExpression = await _repository.getTermsForForms(
      matchedForms,
      _enabledSourceIds,
    );
    final tokens = <AnnotatedToken>[];
    for (final raw in rawTokens) {
      final form = raw.form;
      if (form == null) {
        tokens.add(
          AnnotatedToken(text: raw.surface, start: raw.start, end: raw.end),
        );
        continue;
      }

      final entries = _entriesFor(form, rowsByExpression);
      final known = entries.any(
        (entry) => _knownExpressions.contains(entry.expression),
      );
      tokens.add(
        AnnotatedToken(
          text: raw.surface,
          start: raw.start,
          end: raw.end,
          match: DictionaryMatch(
            surface: raw.surface,
            matchedForm: form.text,
            start: raw.start,
            end: raw.end,
            entries: entries,
            reasons: form.reasons,
            isKnown: known,
            reading: entries.isEmpty ? null : entries.first.reading,
          ),
        ),
      );
    }

    final annotated = AnnotatedLine(text: text, tokens: tokens);
    _annotationCache[text] = annotated;
    return annotated;
  }

  /// Sentence punctuation that should never be swallowed by a lookup token.
  static const _boundaryPunctuation =
      '、。，．！？!?;；:：…‥・「」『』（）()［］[]｛｝{}〈〉《》【】〔〕〜～　 \t\r\n';

  /// Particles and common auxiliary tails that usually belong to the next
  /// token rather than to the matched dictionary entry.
  static const _boundaryTails = {
    'は',
    'が',
    'を',
    'に',
    'で',
    'と',
    'も',
    'の',
    'へ',
    'や',
    'か',
    'ね',
    'よ',
    'わ',
    'ぞ',
    'ぜ',
    'さ',
    'な',
    'から',
    'まで',
    'より',
    'ので',
    'のに',
    'けど',
    'けれど',
    'ながら',
    'たり',
    'たら',
    'って',
    'です',
    'でした',
    'だ',
    'だった',
    'ます',
    'ました',
    'ません',
    'ませんでした',
  };

  /// Whether a greedy prefix ends on a plausible word boundary.
  ///
  /// This is deliberately a lightweight rule set, not a full morphological
  /// lattice: a match may not end with sentence punctuation, and when the
  /// deinflected form is only a prefix of the matched surface the leftover
  /// must not be a bare particle/auxiliary (for example `静かな` should surface
  /// as `静か` + `な`, not as a single lookup token).
  bool _hasPlausibleBoundary(_RawToken token) {
    final form = token.form;
    if (form == null || token.surface.isEmpty) {
      return form != null;
    }
    final surface = token.surface;
    if (_boundaryPunctuation.contains(surface[surface.length - 1])) {
      return false;
    }
    if (form.text != surface && surface.startsWith(form.text)) {
      final tail = surface.substring(form.text.length);
      if (_boundaryTails.contains(tail)) {
        return false;
      }
    }
    return true;
  }

  Future<List<DictionaryKanji>> getKanji(String expression) async {
    final characters = <String>{
      for (final rune in expression.runes)
        if (rune >= 0x3400 && rune <= 0x9FFF) String.fromCharCode(rune),
    };
    if (characters.isEmpty) {
      return const [];
    }
    final rows = await _repository.getKanjiFor(characters, _enabledSourceIds);
    return rows
        .map(
          (row) => DictionaryKanji(
            sourceId: row.sourceId,
            character: row.character,
            onyomi: _stringList(row.onyomiJson),
            kunyomi: _stringList(row.kunyomiJson),
            tags: _csv(row.tags) ?? const [],
            meanings: _stringList(row.meaningsJson),
            stats: _jsonMap(row.statsJson),
          ),
        )
        .toList(growable: false);
  }

  Future<void> markKnown(DictionaryMatch match) async {
    if (match.entries.isEmpty) {
      return;
    }
    final entry = match.entries.first;
    await _repository.markKnown(
      expression: entry.expression,
      reading: entry.reading,
    );
    _knownExpressions = {..._knownExpressions, entry.expression};
    _annotationCache.clear();
    _revision++;
  }

  Future<void> unmarkKnown(String expression) async {
    await _repository.unmarkKnown(expression);
    _knownExpressions = {..._knownExpressions}..remove(expression);
    _annotationCache.clear();
    _revision++;
  }

  bool _formMatchesDictionary(DeinflectedForm form) {
    final mask = _lookupMasks[form.text];
    if (mask == null) {
      return false;
    }
    if (form.rulesOut.isEmpty) {
      return true;
    }
    final required = DictionaryPos.maskForTags(form.rulesOut);
    return required == 0 || (mask & required) != 0;
  }

  List<DictionaryEntry> _entriesFor(
    DeinflectedForm form,
    Map<String, List<DictTermRow>> rowsByExpression,
  ) {
    final cacheKey = '${form.text}\u0000${form.rulesOut.join(',')}';
    final cached = _entryCache[cacheKey];
    if (cached != null) {
      return cached;
    }
    final rows = rowsByExpression[form.text] ?? const [];
    final required = DictionaryPos.maskForTags(form.rulesOut);
    final entries =
        rows
            .where((row) {
              if (form.rulesOut.isEmpty || required == 0) {
                return true;
              }
              return (DictionaryPos.maskForRuleCsv(row.rules) & required) != 0;
            })
            .map(_entryFromRow)
            .toList(growable: false)
          ..sort((a, b) {
            final priorityA = _sourceById[a.sourceId]?.priority ?? 0;
            final priorityB = _sourceById[b.sourceId]?.priority ?? 0;
            final priority = priorityA.compareTo(priorityB);
            return priority != 0 ? priority : b.score.compareTo(a.score);
          });
    _entryCache[cacheKey] = entries;
    return entries;
  }

  DictionaryEntry _entryFromRow(DictTermRow row) {
    final source = _sourceById[row.sourceId];
    return DictionaryEntry(
      sourceId: row.sourceId,
      sourceName: source?.name ?? 'Dictionary',
      expression: row.expression,
      reading: row.reading,
      definitions: parseGlossaryJson(row.glossaryJson),
      tags: _csv(row.definitionTags) ?? const [],
      termTags: _csv(row.termTags) ?? const [],
      rules: _csv(row.rules) ?? const [],
      score: row.score,
      sequence: row.sequence,
      frequencyJson: row.frequencyJson,
      pitchJson: row.pitchJson,
      glossaryJson: row.glossaryJson,
    );
  }

  static List<String>? _csv(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    return value.split(',').map((part) => part.trim()).toList(growable: false);
  }

  static List<String> _stringList(String? raw) {
    if (raw == null) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList(growable: false);
      }
    } on FormatException {
      // Ignore malformed metadata.
    }
    return const [];
  }

  static Map<String, dynamic> _jsonMap(String? raw) {
    if (raw == null) {
      return const {};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Ignore malformed metadata.
    }
    return const {};
  }
}

class _RawToken {
  const _RawToken({
    required this.start,
    required this.end,
    required this.surface,
    this.form,
  });

  final int start;
  final int end;
  final String surface;
  final DeinflectedForm? form;
}
