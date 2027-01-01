import 'dart:convert';

sealed class GlossaryNode {
  const GlossaryNode();
}

class GlossaryText extends GlossaryNode {
  const GlossaryText(this.text);

  final String text;
}

class GlossaryElement extends GlossaryNode {
  const GlossaryElement({
    required this.tag,
    required this.children,
    this.data = const {},
    this.style = const {},
  });

  final String tag;
  final List<GlossaryNode> children;
  final Map<String, dynamic> data;
  final Map<String, String> style;
}

String glossaryPlainText(List<GlossaryNode> nodes) {
  const blockTags = {
    'div',
    'p',
    'li',
    'ul',
    'ol',
    'table',
    'tr',
    'td',
    'th',
    'details',
    'summary',
  };
  final buffer = StringBuffer();

  void ensureBreak() {
    final text = buffer.toString();
    if (text.isNotEmpty && !text.endsWith('\n')) {
      buffer.write('\n');
    }
  }

  for (final node in nodes) {
    if (node is GlossaryText) {
      buffer.write(node.text);
    } else if (node is GlossaryElement) {
      final tag = node.tag.toLowerCase();
      if (tag == 'br') {
        buffer.write('\n');
        continue;
      }
      final isBlock = blockTags.contains(tag);
      if (isBlock) {
        ensureBreak();
      }
      buffer.write(glossaryPlainText(node.children));
      if (isBlock) {
        ensureBreak();
      }
    }
  }
  return buffer
      .toString()
      .replaceAll(RegExp(r'[ \t]+\n'), '\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

const _glossaryIgnoredContents = <String>{
  'part-of-speech-info',
  'misc-info',
  'extra-info',
  'example-sentence',
  'example-sentence-a',
  'example-sentence-b',
  'attribution',
};

/// Returns only the dictionary meanings/glosses from structured glossary
/// nodes, skipping part-of-speech labels, tags, examples and other metadata
/// that Jitendex/Yomitan embed in the same tree.
String glossaryDefinitionText(List<GlossaryNode> nodes) {
  final items = _findGlossaryItems(nodes);
  if (items != null) {
    final cleaned = items
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
    if (cleaned.isNotEmpty) {
      return cleaned.join('; ');
    }
  }
  return _plainDefinitionText(nodes).trim();
}

List<String>? _findGlossaryItems(List<GlossaryNode> nodes) {
  for (final node in nodes) {
    if (node is GlossaryElement) {
      if (node.data['content'] == 'glossary') {
        final items = _glossaryItems(node.children);
        if (items.isNotEmpty) {
          return items;
        }
      }
      final nested = _findGlossaryItems(node.children);
      if (nested != null) {
        return nested;
      }
    }
  }
  return null;
}

List<String> _glossaryItems(List<GlossaryNode> nodes) {
  final items = <String>[];
  for (final node in nodes) {
    if (node is GlossaryElement && node.tag.toLowerCase() == 'li') {
      final text = _glossaryNodeText(node.children).trim();
      if (text.isNotEmpty) {
        items.add(text);
      }
    }
  }
  if (items.isNotEmpty) {
    return items;
  }
  final text = _glossaryNodeText(nodes).trim();
  return text.isEmpty ? const [] : [text];
}

String _glossaryNodeText(List<GlossaryNode> nodes) {
  final buffer = StringBuffer();
  for (final node in nodes) {
    if (node is GlossaryText) {
      buffer.write(node.text);
    } else if (node is GlossaryElement) {
      final content = node.data['content'];
      if (content is String && _glossaryIgnoredContents.contains(content)) {
        continue;
      }
      if (node.data['class'] == 'tag') {
        continue;
      }
      final tag = node.tag.toLowerCase();
      if (tag == 'rt') {
        continue;
      }
      if (tag == 'br') {
        buffer.write('\n');
        continue;
      }
      buffer.write(_glossaryNodeText(node.children));
    }
  }
  return buffer.toString();
}

String _plainDefinitionText(List<GlossaryNode> nodes) {
  const blockTags = {
    'div',
    'p',
    'li',
    'ul',
    'ol',
    'tr',
    'td',
    'th',
    'details',
    'summary',
  };
  final buffer = StringBuffer();

  void ensureBreak() {
    final text = buffer.toString();
    if (text.isNotEmpty && !text.endsWith('\n')) {
      buffer.write('\n');
    }
  }

  void visit(GlossaryNode node) {
    if (node is GlossaryText) {
      buffer.write(node.text);
      return;
    }
    if (node is GlossaryElement) {
      final content = node.data['content'];
      if (content is String && _glossaryIgnoredContents.contains(content)) {
        return;
      }
      if (node.data['class'] == 'tag') {
        return;
      }
      final tag = node.tag.toLowerCase();
      if (tag == 'rt') {
        return;
      }
      if (tag == 'br') {
        buffer.write('\n');
        return;
      }
      final isBlock = blockTags.contains(tag);
      if (isBlock) {
        ensureBreak();
      }
      node.children.forEach(visit);
      if (isBlock) {
        ensureBreak();
      }
    }
  }

  nodes.forEach(visit);
  return buffer
      .toString()
      .replaceAll(RegExp(r'[ \t]+\n'), '\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n');
}

List<GlossaryNode> parseGlossaryJson(String? raw) {
  if (raw == null || raw.isEmpty) {
    return const [];
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      final nodes = <GlossaryNode>[];
      for (var index = 0; index < decoded.length; index++) {
        if (index > 0) {
          nodes.add(const GlossaryText('\n'));
        }
        nodes.addAll(parseGlossary(decoded[index]));
      }
      return nodes;
    }
    return parseGlossary(decoded);
  } on FormatException {
    return [GlossaryText(raw)];
  }
}

List<GlossaryNode> parseGlossary(Object? value) {
  if (value is String) {
    return [GlossaryText(value)];
  }
  if (value is List) {
    return [for (final item in value) ...parseGlossary(item)];
  }
  if (value is Map) {
    final map = Map<String, dynamic>.from(value);
    if (map['type'] == 'structured-content') {
      return parseGlossary(map['content']);
    }
    final tag = map['tag'];
    if (tag is String) {
      final data = map['data'] is Map
          ? Map<String, dynamic>.from(map['data'] as Map)
          : <String, dynamic>{};
      final style = data['style'] is Map
          ? (data['style'] as Map).map(
              (key, value) => MapEntry('$key', '$value'),
            )
          : <String, String>{};
      return [
        GlossaryElement(
          tag: tag,
          children: parseGlossary(map['content']),
          data: data,
          style: style,
        ),
      ];
    }
    if (map.containsKey('content')) {
      return parseGlossary(map['content']);
    }
  }
  return const [];
}

class DictionarySource {
  const DictionarySource({
    required this.id,
    required this.name,
    required this.formatVersion,
    required this.priority,
    required this.enabled,
    required this.termCount,
    required this.kanjiCount,
    required this.importedAt,
    this.revision,
    this.attribution,
    this.description,
    this.frequencyMode,
    this.metadata = const {},
  });

  final String id;
  final String name;
  final int formatVersion;
  final String? revision;
  final int priority;
  final bool enabled;
  final int termCount;
  final int kanjiCount;
  final DateTime importedAt;
  final String? attribution;
  final String? description;
  final String? frequencyMode;
  final Map<String, dynamic> metadata;
}

class DictionaryEntry {
  const DictionaryEntry({
    required this.sourceId,
    required this.sourceName,
    required this.expression,
    required this.definitions,
    this.reading,
    this.tags = const [],
    this.termTags = const [],
    this.rules = const [],
    this.score = 0,
    this.sequence,
    this.frequencyJson,
    this.pitchJson,
    this.glossaryJson,
  });

  final String sourceId;
  final String sourceName;
  final String expression;
  final String? reading;
  final List<GlossaryNode> definitions;
  final List<String> tags;
  final List<String> termTags;
  final List<String> rules;
  final int score;
  final int? sequence;
  final String? frequencyJson;
  final String? pitchJson;
  final String? glossaryJson;
}

class DictionaryKanji {
  const DictionaryKanji({
    required this.sourceId,
    required this.character,
    this.onyomi = const [],
    this.kunyomi = const [],
    this.tags = const [],
    this.meanings = const [],
    this.stats = const {},
  });

  final String sourceId;
  final String character;
  final List<String> onyomi;
  final List<String> kunyomi;
  final List<String> tags;
  final List<String> meanings;
  final Map<String, dynamic> stats;
}

class DeinflectedForm {
  const DeinflectedForm({
    required this.text,
    required this.reasons,
    required this.depth,
    this.rulesOut = const [],
  });

  final String text;
  final List<String> reasons;
  final int depth;
  final List<String> rulesOut;
}

/// Part-of-speech bits used to validate deinflected forms against dictionary
/// entries. Deinflection chains end with `rulesOut`; a term is only a valid
/// match when its own `rules` tags intersect that set (e.g. `します` may only
/// resolve to `する` (vs), not to `知る` (v5)).
abstract final class DictionaryPos {
  static const int adjI = 1 << 0;
  static const int iru = 1 << 1;
  static const int v1 = 1 << 2;
  static const int v5 = 1 << 3;
  static const int vk = 1 << 4;
  static const int vs = 1 << 5;
  static const int vz = 1 << 6;

  static int maskForTag(String rawTag) {
    final tag = rawTag.trim();
    if (tag == 'adj-i') {
      return adjI;
    }
    if (tag == 'iru') {
      return iru;
    }
    if (tag == 'v1') {
      return v1;
    }
    if (tag.startsWith('v5')) {
      return v5;
    }
    if (tag == 'vk') {
      return vk;
    }
    if (tag.startsWith('vs')) {
      return vs;
    }
    if (tag == 'vz') {
      return vz;
    }
    return 0;
  }

  static int maskForTags(Iterable<String> tags) {
    var mask = 0;
    for (final tag in tags) {
      mask |= maskForTag(tag);
    }
    return mask;
  }

  /// Parses Yomitan `rules` fields, which may use commas or spaces.
  static int maskForRuleCsv(String? raw) {
    if (raw == null || raw.isEmpty) {
      return 0;
    }
    return maskForTags(raw.split(RegExp(r'[,\s]+')));
  }
}

class DictionaryMatch {
  const DictionaryMatch({
    required this.surface,
    required this.matchedForm,
    required this.start,
    required this.end,
    required this.entries,
    required this.reasons,
    required this.isKnown,
    this.reading,
  });

  final String surface;
  final String matchedForm;
  final int start;
  final int end;
  final List<DictionaryEntry> entries;
  final List<String> reasons;
  final bool isKnown;
  final String? reading;
}

class AnnotatedToken {
  const AnnotatedToken({
    required this.text,
    required this.start,
    required this.end,
    this.match,
  });

  final String text;
  final int start;
  final int end;
  final DictionaryMatch? match;

  bool get isKnown => match?.isKnown ?? false;
  String? get reading => match?.reading;
  List<DictionaryEntry> get entries => match?.entries ?? const [];
}

class AnnotatedLine {
  const AnnotatedLine({required this.text, required this.tokens});

  final String text;
  final List<AnnotatedToken> tokens;
}
