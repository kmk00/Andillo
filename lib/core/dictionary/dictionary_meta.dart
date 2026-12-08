import 'dart:convert';

class FrequencyDisplay {
  const FrequencyDisplay({required this.label, this.rank});

  final String label;
  final int? rank;
}

class PitchAccent {
  const PitchAccent({this.reading, this.patterns = const []});

  final String? reading;
  final List<PitchPattern> patterns;

  bool get isEmpty => patterns.isEmpty;
}

class PitchPattern {
  const PitchPattern({required this.position, this.tags = const []});

  final int position;
  final List<String> tags;

  String? get pattern {
    for (final tag in tags) {
      final cleaned = tag.toUpperCase();
      if (cleaned.length >= 2 &&
          cleaned.split('').every((char) => char == 'L' || char == 'H')) {
        return cleaned;
      }
    }
    return null;
  }
}

FrequencyDisplay? parseFrequencyJson(String? raw) {
  if (raw == null || raw.isEmpty) {
    return null;
  }
  final decoded = _decode(raw);
  if (decoded == null) {
    return null;
  }
  return _frequencyFrom(decoded);
}

PitchAccent? parsePitchJson(String? raw) {
  if (raw == null || raw.isEmpty) {
    return null;
  }
  final decoded = _decode(raw);
  if (decoded is! Map) {
    return null;
  }
  final map = Map<String, dynamic>.from(decoded);
  final reading = map['reading'];
  final pitches = map['pitches'];
  final patterns = <PitchPattern>[];
  if (pitches is List) {
    for (final item in pitches) {
      if (item is! Map) {
        continue;
      }
      final position = item['position'];
      final tags = item['tags'];
      patterns.add(
        PitchPattern(
          position: position is int ? position : 0,
          tags: tags is List
              ? tags.whereType<String>().toList(growable: false)
              : const [],
        ),
      );
    }
  }
  if (patterns.isEmpty) {
    return null;
  }
  return PitchAccent(
    reading: reading is String ? reading : null,
    patterns: patterns,
  );
}

FrequencyDisplay? _frequencyFrom(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return FrequencyDisplay(label: _formatNumber(value));
  }
  if (value is String) {
    return value.isEmpty ? null : FrequencyDisplay(label: value);
  }
  if (value is List) {
    for (final item in value) {
      final parsed = _frequencyFrom(item);
      if (parsed != null) {
        return parsed;
      }
    }
    return null;
  }
  if (value is Map) {
    final map = Map<String, dynamic>.from(value);
    final display = map['displayValue'] ?? map['display'];
    if (display is String && display.isNotEmpty) {
      final rank = map['frequency'] ?? map['value'] ?? map['rank'];
      return FrequencyDisplay(
        label: display,
        rank: rank is num ? rank.toInt() : null,
      );
    }
    for (final key in const ['frequency', 'value', 'rank', 'freq']) {
      final candidate = map[key];
      if (candidate is num) {
        return FrequencyDisplay(
          label: _formatNumber(candidate),
          rank: candidate.toInt(),
        );
      }
      if (candidate is String && candidate.isNotEmpty) {
        return FrequencyDisplay(label: candidate);
      }
    }
    for (final item in map.values) {
      final parsed = _frequencyFrom(item);
      if (parsed != null) {
        return parsed;
      }
    }
  }
  return null;
}

Object? _decode(String raw) {
  try {
    return jsonDecode(raw);
  } on FormatException {
    return null;
  }
}

String _formatNumber(num value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toString();
}
