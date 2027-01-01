import 'package:andillo/core/dictionary/models.dart';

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
    required this.rulesOut,
  });

  final String kanaIn;
  final String kanaOut;
  final List<String> rulesOut;
}
