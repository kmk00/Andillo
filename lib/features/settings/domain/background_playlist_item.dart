/// Where a background playlist item originally came from.
enum BackgroundPlaylistSource {
  custom,
  url,
  library,
  anilist;

  static BackgroundPlaylistSource fromName(String? value) {
    return values.firstWhere(
      (source) => source.name == value,
      orElse: () => BackgroundPlaylistSource.custom,
    );
  }
}

/// One image in the timed background playlist.
///
/// [path] points at a local image under `backgrounds/` or `covers/`, so the
/// item travels with backups. [originalUrl] keeps the remote source for URL and
/// AniList entries, while [showId] links library entries back to their show.
class BackgroundPlaylistItem {
  const BackgroundPlaylistItem({
    required this.id,
    required this.path,
    required this.label,
    this.source = BackgroundPlaylistSource.custom,
    this.originalUrl,
    this.showId,
  });

  final String id;
  final String path;
  final String label;
  final BackgroundPlaylistSource source;
  final String? originalUrl;
  final String? showId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'path': path,
    'label': label,
    'source': source.name,
    if (originalUrl != null && originalUrl!.isNotEmpty)
      'originalUrl': originalUrl,
    if (showId != null && showId!.isNotEmpty) 'showId': showId,
  };

  /// Parses one playlist item, returning `null` for malformed entries.
  static BackgroundPlaylistItem? fromJson(Object? value) {
    if (value is! Map) {
      return null;
    }
    final id = value['id'];
    final path = value['path'];
    if (id is! String || id.trim().isEmpty) {
      return null;
    }
    if (path is! String || path.trim().isEmpty) {
      return null;
    }
    final label = value['label'];
    final source = value['source'];
    final originalUrl = value['originalUrl'];
    final showId = value['showId'];
    return BackgroundPlaylistItem(
      id: id,
      path: path,
      label: label is String && label.trim().isNotEmpty
          ? label
          : path.split(RegExp(r'[/\\]')).last,
      source: BackgroundPlaylistSource.fromName(
        source is String ? source : null,
      ),
      originalUrl: originalUrl is String && originalUrl.trim().isNotEmpty
          ? originalUrl
          : null,
      showId: showId is String && showId.trim().isNotEmpty ? showId : null,
    );
  }

  /// Parses a persisted JSON list, dropping malformed entries.
  static List<BackgroundPlaylistItem> listFromJson(Object? value) {
    if (value is! List) {
      return const [];
    }
    final items = <BackgroundPlaylistItem>[];
    for (final entry in value) {
      final item = fromJson(entry);
      if (item != null) {
        items.add(item);
      }
    }
    return List.unmodifiable(items);
  }

  static List<Map<String, dynamic>> toJsonList(
    Iterable<BackgroundPlaylistItem> items,
  ) => [for (final item in items) item.toJson()];
}
