import 'package:andillo/core/dictionary/models.dart';

class DeinflectionStep {
  const DeinflectionStep({
    required this.group,
    required this.kanaIn,
    required this.kanaOut,
    required this.rulesIn,
    required this.rulesOut,
  });

  final String group;
  final String kanaIn;
  final String kanaOut;
  final List<String> rulesIn;
  final List<String> rulesOut;
}

class _PathState {
  const _PathState({
    required this.text,
    required this.steps,
    required this.outMask,
  });

  final String text;
  final List<DeinflectionStep> steps;
  final int outMask;
}

class Deinflector {
  Deinflector(this._groups);

  factory Deinflector.fromJson(Map<String, dynamic> json) {
    final groups = <_RuleGroup>[];
    for (final entry in json.entries) {
      final rules = entry.value;
      if (rules is! List) {
        continue;
      }
      final parsed = <_Rule>[];
      for (final raw in rules) {
        if (raw is! Map) {
          continue;
        }
        final map = Map<String, dynamic>.from(raw);
        final kanaIn = map['kanaIn'];
        final kanaOut = map['kanaOut'];
        if (kanaIn is! String || kanaOut is! String || kanaIn.isEmpty) {
          continue;
        }
        parsed.add(
          _Rule(
            kanaIn: kanaIn,
            kanaOut: kanaOut,
            rulesIn: _strings(map['rulesIn']),
            rulesOut: _strings(map['rulesOut']),
          ),
        );
      }
      if (parsed.isNotEmpty) {
        groups.add(_RuleGroup(name: entry.key, rules: parsed));
      }
    }
    return Deinflector(List.unmodifiable(groups));
  }

  final List<_RuleGroup> _groups;
  Map<String, _RuleGroup>? _groupByName;

  _RuleGroup? _group(String name) {
    final groups = _groupByName ??= {
      for (final group in _groups) group.name: group,
    };
    return groups[name];
  }

  List<DeinflectedForm> deinflect(
    String input, {
    int maxDepth = 8,
    int maxForms = 300,
  }) {
    if (input.isEmpty) {
      return const [];
    }

    final results = <String, DeinflectedForm>{
      input: DeinflectedForm(text: input, reasons: const [], depth: 0),
    };
    final queue = <String>[input];
    var head = 0;

    while (head < queue.length && results.length < maxForms) {
      final current = queue[head++];
      final state = results[current];
      if (state == null || state.depth >= maxDepth) {
        continue;
      }

      for (final group in _groups) {
        for (final rule in group.rules) {
          if (!current.endsWith(rule.kanaIn)) {
            continue;
          }
          final candidate =
              '${current.substring(0, current.length - rule.kanaIn.length)}'
              '${rule.kanaOut}';
          if (candidate.isEmpty || candidate == current) {
            continue;
          }
          final existing = results[candidate];
          if (existing != null) {
            // Different rules can reach the same dictionary form while
            // requiring different parts of speech (e.g. はしります →
            // はしる as both v1 and v5). Keep every valid condition so the
            // dictionary lookup can match the right entry.
            if (rule.rulesOut.isNotEmpty) {
              final merged = <String>{
                ...existing.rulesOut,
                ...rule.rulesOut,
              }.toList(growable: false);
              if (merged.length != existing.rulesOut.length) {
                results[candidate] = DeinflectedForm(
                  text: existing.text,
                  reasons: existing.reasons,
                  depth: existing.depth,
                  rulesOut: merged,
                );
              }
            }
            continue;
          }
          results[candidate] = DeinflectedForm(
            text: candidate,
            reasons: [...state.reasons, group.name],
            depth: state.depth + 1,
            rulesOut: rule.rulesOut,
          );
          queue.add(candidate);
          if (results.length >= maxForms) {
            break;
          }
        }
        if (results.length >= maxForms) {
          break;
        }
      }
    }

    final forms = results.values.toList(growable: false)
      ..sort((a, b) {
        final depth = a.depth.compareTo(b.depth);
        return depth != 0 ? depth : a.text.compareTo(b.text);
      });
    return forms;
  }

  /// Finds the shortest deinflection path from [input] to [dictionaryForm].
  ///
  /// [posMask] narrows the accepted final part of speech. The returned steps
  /// can be replayed in reverse by [inflectLike] to give another dictionary
  /// word the same grammatical form.
  List<DeinflectionStep>? findDeinflectionPath(
    String input,
    String dictionaryForm, {
    int posMask = 0,
    int maxDepth = 8,
    int maxStates = 1200,
  }) {
    if (input.isEmpty || dictionaryForm.isEmpty) {
      return null;
    }
    if (input == dictionaryForm) {
      return const [];
    }
    final queue = <_PathState>[
      _PathState(text: input, steps: const [], outMask: 0),
    ];
    final seen = <String>{'$input\u00000'};
    var head = 0;
    while (head < queue.length && seen.length < maxStates) {
      final state = queue[head++];
      if (state.steps.length >= maxDepth) {
        continue;
      }
      for (final group in _groups) {
        for (final rule in group.rules) {
          if (!state.text.endsWith(rule.kanaIn)) {
            continue;
          }
          if (state.steps.isNotEmpty) {
            final requiredIn = DictionaryPos.maskForTags(rule.rulesIn);
            if (requiredIn != 0 &&
                (state.outMask == 0 || (state.outMask & requiredIn) == 0)) {
              continue;
            }
          }
          final candidate =
              '${state.text.substring(0, state.text.length - rule.kanaIn.length)}'
              '${rule.kanaOut}';
          if (candidate.isEmpty ||
              candidate == state.text ||
              candidate == input) {
            continue;
          }
          final outMask = DictionaryPos.maskForTags(rule.rulesOut);
          final step = DeinflectionStep(
            group: group.name,
            kanaIn: rule.kanaIn,
            kanaOut: rule.kanaOut,
            rulesIn: rule.rulesIn,
            rulesOut: rule.rulesOut,
          );
          final steps = [...state.steps, step];
          if (candidate == dictionaryForm) {
            if (posMask != 0 && (outMask & posMask) == 0) {
              continue;
            }
            return steps;
          }
          if (steps.length >= maxDepth) {
            continue;
          }
          final key = '$candidate\u0000$outMask';
          if (!seen.add(key)) {
            continue;
          }
          queue.add(
            _PathState(text: candidate, steps: steps, outMask: outMask),
          );
        }
      }
    }
    return null;
  }

  /// Applies the grammatical transformation seen in [surface] (the inflected
  /// form of [dictionaryForm]) to [targetDictionaryForm].
  ///
  /// For example, if `残っています` deinflects to `残る`, then calling this for
  /// `残す` returns `残しています`. Returns null when no equivalent
  /// transformation exists for the target part of speech.
  String? inflectLike({
    required String surface,
    required String dictionaryForm,
    required String targetDictionaryForm,
    required int posMask,
    required int targetPosMask,
  }) {
    if (surface == dictionaryForm) {
      return targetDictionaryForm;
    }
    if (targetDictionaryForm.isEmpty || targetPosMask == 0) {
      return null;
    }
    final path = findDeinflectionPath(
      surface,
      dictionaryForm,
      posMask: posMask,
    );
    if (path == null || path.isEmpty) {
      return null;
    }
    return inflectWithPath(
      path,
      targetDictionaryForm: targetDictionaryForm,
      targetPosMask: targetPosMask,
    );
  }

  /// Replays a previously found deinflection [path] in reverse on another
  /// dictionary word.
  String? inflectWithPath(
    List<DeinflectionStep> path, {
    required String targetDictionaryForm,
    required int targetPosMask,
  }) {
    if (path.isEmpty) {
      return targetDictionaryForm;
    }
    if (targetDictionaryForm.isEmpty || targetPosMask == 0) {
      return null;
    }
    final sourceMask = DictionaryPos.maskForTags(path.last.rulesOut);
    if (sourceMask != 0 &&
        (_posFamilyMask(sourceMask) & _posFamilyMask(targetPosMask)) == 0) {
      return null;
    }
    var current = targetDictionaryForm;
    var currentMask = targetPosMask;
    for (final step in path.reversed) {
      final group = _group(step.group);
      if (group == null) {
        return null;
      }
      String? next;
      var nextMask = 0;
      for (final rule in group.rules) {
        if (rule.kanaOut.isEmpty || !current.endsWith(rule.kanaOut)) {
          continue;
        }
        final outMask = DictionaryPos.maskForTags(rule.rulesOut);
        if (outMask == 0 || (outMask & currentMask) == 0) {
          continue;
        }
        final candidate =
            '${current.substring(0, current.length - rule.kanaOut.length)}'
            '${rule.kanaIn}';
        if (candidate.isEmpty || candidate == current) {
          continue;
        }
        next = candidate;
        nextMask = DictionaryPos.maskForTags(rule.rulesIn);
        break;
      }
      if (next == null) {
        return null;
      }
      current = next;
      currentMask = nextMask;
    }
    return current;
  }

  /// Collapses specific conjugation classes into the family that can share a
  /// grammatical transformation (all verbs, or i-adjectives).
  static int _posFamilyMask(int mask) {
    const verbs =
        DictionaryPos.v1 |
        DictionaryPos.v5 |
        DictionaryPos.vk |
        DictionaryPos.vs |
        DictionaryPos.vz;
    if ((mask & verbs) != 0) {
      return verbs;
    }
    if ((mask & DictionaryPos.adjI) != 0) {
      return DictionaryPos.adjI;
    }
    return mask;
  }

  static List<String> _strings(Object? value) {
    if (value is List) {
      return value.whereType<String>().toList(growable: false);
    }
    return const [];
  }
}

class _RuleGroup {
  const _RuleGroup({required this.name, required this.rules});

  final String name;
  final List<_Rule> rules;
}

class _Rule {
  const _Rule({
    required this.kanaIn,
    required this.kanaOut,
    required this.rulesIn,
    required this.rulesOut,
  });

  final String kanaIn;
  final String kanaOut;
  final List<String> rulesIn;
  final List<String> rulesOut;
}
