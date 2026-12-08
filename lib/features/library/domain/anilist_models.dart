class AniListMedia {
  const AniListMedia({
    required this.id,
    required this.title,
    this.romaji,
    this.native,
    this.coverUrl,
    this.bannerUrl,
    this.description,
    this.genres = const [],
    this.episodes,
    this.seasonYear,
    this.format,
    this.status,
  });

  final int id;
  final String title;
  final String? romaji;
  final String? native;
  final String? coverUrl;
  final String? bannerUrl;
  final String? description;
  final List<String> genres;
  final int? episodes;
  final int? seasonYear;
  final String? format;
  final String? status;

  String get subtitle {
    return [
      if (seasonYear != null) '$seasonYear',
      ?format,
      if (episodes != null) '$episodes ep',
    ].join(' · ');
  }
}

class AniListFailure implements Exception {
  const AniListFailure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'AniListFailure(${statusCode ?? '—'}): $message';
}

String stripHtml(String? input) {
  if (input == null || input.isEmpty) {
    return '';
  }
  var text = input
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp('</p>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp('<[^>]+>'), '');
  const entities = {
    '&amp;': '&',
    '&quot;': '"',
    '&#039;': "'",
    '&apos;': "'",
    '&lt;': '<',
    '&gt;': '>',
    '&nbsp;': ' ',
  };
  entities.forEach((key, value) => text = text.replaceAll(key, value));
  return text.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}
