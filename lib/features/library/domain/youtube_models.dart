import 'dart:convert';

class YoutubeSearchParseException implements Exception {
  const YoutubeSearchParseException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A single YouTube search result or resolved video.
class YoutubeVideo {
  const YoutubeVideo({
    required this.id,
    required this.title,
    required this.url,
    required this.isJapanese,
    this.channel,
    this.channelUrl,
    this.channelId,
    this.description,
    this.duration,
    this.thumbnailUrl,
    this.language,
    this.uploadDate,
    this.tags = const [],
    this.japaneseSignals = const [],
  });

  final String id;
  final String title;
  final String url;
  final String? channel;
  final String? channelUrl;
  final String? channelId;
  final String? description;
  final Duration? duration;
  final String? thumbnailUrl;
  final String? language;
  final String? uploadDate;
  final List<String> tags;
  final bool isJapanese;
  final List<String> japaneseSignals;

  String get channelOrFallback {
    final value = channel?.trim();
    return value == null || value.isEmpty ? 'YouTube' : value;
  }

  Map<String, dynamic> toMetadata({
    required String importedAt,
    String? thumbnailPath,
    bool captionsImported = false,
  }) {
    return {
      'source': 'youtube',
      'sourceId': id,
      'sourceUrl': url,
      'channel': channel,
      'channelUrl': channelUrl,
      'channelId': channelId,
      'uploadDate': uploadDate,
      'durationSeconds': duration?.inSeconds,
      'thumbnailUrl': thumbnailUrl,
      'thumbnailPath': thumbnailPath,
      'language': language,
      'captions': captionsImported ? 'youtube' : 'missing',
      'importedAt': importedAt,
    };
  }
}

/// Metadata-only heuristics for deciding whether a result is Japanese.
///
/// Users can always turn the filter off in the import dialog. Metadata language
/// wins; otherwise kana, Japanese words, known broadcasters/channels and CJK
/// characters in the title, description or channel are used as hints.
class JapaneseDetection {
  const JapaneseDetection({required this.isJapanese, required this.signals});

  final bool isJapanese;
  final List<String> signals;
}

class JapaneseDetector {
  static final _kana = RegExp(r'[\u3040-\u30ff]');
  static final _kanji = RegExp(r'[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff]');
  static final _japaneseWord = RegExp(
    'japanese|日本語|にほんご|nihongo',
    caseSensitive: false,
  );

  static const _knownChannels = <String>[
    'nhk',
    'テレ東',
    'テレビ東京',
    'フジテレビ',
    'tbs',
    '日テレ',
    '日本テレビ',
    'テレビ朝日',
    'annnews',
    '毎日放送',
    'mbs',
    '関西テレビ',
    '読売テレビ',
    '中京テレビ',
    'cbc',
    'rkb',
    'kbs京都',
    'sbs',
    'ytv',
  ];

  static JapaneseDetection detect({
    String? title,
    String? description,
    String? channel,
    String? language,
    List<String> tags = const [],
  }) {
    final signals = <String>{};
    final cleanLanguage = language?.trim().toLowerCase();
    if (cleanLanguage != null && cleanLanguage.isNotEmpty) {
      if (cleanLanguage == 'ja' ||
          cleanLanguage == 'jp' ||
          cleanLanguage == 'jpn' ||
          cleanLanguage.startsWith('ja-') ||
          cleanLanguage.startsWith('ja_') ||
          cleanLanguage.contains('japanese')) {
        signals.add('language');
      }
    }

    final cleanChannel = channel?.trim();
    if (cleanChannel != null && cleanChannel.isNotEmpty) {
      final lower = cleanChannel.toLowerCase();
      if (_knownChannels.any(lower.contains)) {
        signals.add('channel');
      }
      if (_kana.hasMatch(cleanChannel) || _kanji.hasMatch(cleanChannel)) {
        signals.add('channel-script');
      }
    }

    final text = [title, description].whereType<String>().join(' ');
    if (_kana.hasMatch(text)) {
      signals.add('kana');
    }
    if (_kanji.hasMatch(text)) {
      signals.add('kanji');
    }
    if (_japaneseWord.hasMatch(text)) {
      signals.add('japanese-word');
    }
    for (final tag in tags) {
      if (_japaneseWord.hasMatch(tag)) {
        signals.add('tag');
        break;
      }
    }
    return JapaneseDetection(
      isJapanese: signals.isNotEmpty,
      signals: List.unmodifiable(signals),
    );
  }
}

class YoutubeJsonParser {
  const YoutubeJsonParser._();

  static List<YoutubeVideo> parseSearch(String raw) {
    final decoded = _decode(raw);
    final entries = decoded['entries'];
    if (entries is! List) {
      return [parseEntry(decoded)];
    }
    final videos = <YoutubeVideo>[];
    for (final entry in entries) {
      if (entry is Map<String, dynamic>) {
        videos.add(parseEntry(entry));
      } else if (entry is Map) {
        videos.add(parseEntry(Map<String, dynamic>.from(entry)));
      }
    }
    return videos;
  }

  static YoutubeVideo parseVideo(String raw) {
    final decoded = _decode(raw);
    final entries = decoded['entries'];
    if (entries is List && entries.isNotEmpty) {
      final first = entries.first;
      if (first is Map<String, dynamic>) {
        return parseEntry(first);
      }
      if (first is Map) {
        return parseEntry(Map<String, dynamic>.from(first));
      }
    }
    return parseEntry(decoded);
  }

  static YoutubeVideo parseEntry(Map<String, dynamic> json) {
    final rawUrl = _string(json, const ['webpage_url', 'original_url', 'url']);
    final id =
        _string(json, const ['id']) ??
        _idFromUrl(rawUrl) ??
        'unknown-${rawUrl.hashCode}';
    final url = rawUrl != null && rawUrl.startsWith('http')
        ? rawUrl
        : 'https://www.youtube.com/watch?v=$id';
    final title = _string(json, const ['title']) ?? id;
    final channel = _string(json, const [
      'channel',
      'uploader',
      'channel_id',
      'uploader_id',
    ]);
    final channelUrl = _string(json, const ['channel_url', 'uploader_url']);
    final channelId = _string(json, const ['channel_id', 'uploader_id']);
    final description = _string(json, const ['description']);
    final tags = _stringList(json['tags']);
    final language = _language(json);
    final detection = JapaneseDetector.detect(
      title: title,
      description: description,
      channel: channel,
      language: language,
      tags: tags,
    );
    return YoutubeVideo(
      id: id,
      title: title,
      url: url,
      channel: channel,
      channelUrl: channelUrl,
      channelId: channelId,
      description: description,
      duration: _duration(json),
      thumbnailUrl: _thumbnail(json),
      language: language,
      uploadDate: _uploadDate(json),
      tags: tags,
      isJapanese: detection.isJapanese,
      japaneseSignals: detection.signals,
    );
  }

  static Map<String, dynamic> _decode(String raw) {
    final clean = raw.trim();
    if (clean.isEmpty) {
      throw const YoutubeSearchParseException(
        'yt-dlp returned no search results.',
      );
    }
    try {
      final decoded = jsonDecode(clean);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } on FormatException {
      // Some builds print warnings around the JSON document.
    }
    final start = clean.indexOf('{');
    final end = clean.lastIndexOf('}');
    if (start >= 0 && end > start) {
      try {
        final decoded = jsonDecode(clean.substring(start, end + 1));
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } on FormatException {
        // Fall through to the typed error below.
      }
    }
    throw const YoutubeSearchParseException(
      'yt-dlp returned data that was not valid JSON.',
    );
  }

  static String? _string(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  static String? _idFromUrl(String? url) {
    if (url == null) {
      return null;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return null;
    }
    final id = uri.queryParameters['v'];
    if (id != null && id.isNotEmpty) {
      return id;
    }
    if (uri.host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.first;
    }
    return null;
  }

  static List<String> _stringList(Object? value) {
    if (value is List) {
      return value.whereType<String>().toList(growable: false);
    }
    return const [];
  }

  static Duration? _duration(Map<String, dynamic> json) {
    final seconds = json['duration'];
    if (seconds is num && seconds >= 0) {
      return Duration(milliseconds: (seconds * 1000).round());
    }
    final text = _string(json, const ['duration_string']);
    if (text == null) {
      return null;
    }
    final parts = text.split(':');
    if (parts.length < 2 || parts.length > 3) {
      return null;
    }
    var total = 0;
    for (final part in parts) {
      final value = int.tryParse(part);
      if (value == null || value < 0) {
        return null;
      }
      total = total * 60 + value;
    }
    return Duration(seconds: total);
  }

  static String? _thumbnail(Map<String, dynamic> json) {
    final direct = _string(json, const ['thumbnail']);
    if (direct != null) {
      return direct;
    }
    final thumbnails = json['thumbnails'];
    if (thumbnails is List) {
      for (final item in thumbnails.reversed) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          final url = _string(map, const ['url']);
          if (url != null) {
            return url;
          }
        }
      }
    }
    return null;
  }

  static String? _language(Map<String, dynamic> json) {
    final direct = _string(json, const [
      'language',
      'language_code',
      'original_language',
    ]);
    if (direct != null) {
      return direct;
    }
    for (final key in const ['subtitles', 'automatic_captions']) {
      final value = json[key];
      if (value is Map) {
        for (final lang in value.keys) {
          if (lang is String && (lang == 'ja' || lang.startsWith('ja-'))) {
            return 'ja';
          }
        }
      }
    }
    return null;
  }

  static String? _uploadDate(Map<String, dynamic> json) {
    final raw = _string(json, const ['upload_date', 'release_date']);
    if (raw != null && RegExp(r'^\d{8}$').hasMatch(raw)) {
      return '${raw.substring(0, 4)}-${raw.substring(4, 6)}-'
          '${raw.substring(6, 8)}';
    }
    final timestamp = json['timestamp'];
    if (timestamp is num) {
      final date = DateTime.fromMillisecondsSinceEpoch(
        timestamp.toInt() * 1000,
        isUtc: true,
      );
      return date.toIso8601String();
    }
    return raw;
  }
}
