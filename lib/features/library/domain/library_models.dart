import 'package:andillo/core/subtitles/models.dart';

enum SubtitleEncoding {
  utf8,
  shiftJis,
  eucJp,
  utf16;

  static SubtitleEncoding fromName(String? value) {
    return switch (value) {
      'shiftJis' => SubtitleEncoding.shiftJis,
      'eucJp' => SubtitleEncoding.eucJp,
      'utf16' => SubtitleEncoding.utf16,
      _ => SubtitleEncoding.utf8,
    };
  }
}

class Show {
  Show({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.titleRomaji,
    this.titleNative,
    this.anilistId,
    this.coverPath,
    this.bannerPath,
    this.description,
    List<String> genres = const [],
    this.totalEpisodes,
    this.seasonYear,
    this.format,
    this.status,
    Map<String, dynamic> metadata = const {},
  }) : genres = List.unmodifiable(genres),
       metadata = Map.unmodifiable(metadata) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'must not be empty');
    }
    if (title.trim().isEmpty) {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
    if (totalEpisodes != null && totalEpisodes! < 0) {
      throw ArgumentError.value(totalEpisodes, 'totalEpisodes', 'must be >= 0');
    }
  }

  final String id;
  final String title;
  final String? titleRomaji;
  final String? titleNative;
  final int? anilistId;
  final String? coverPath;
  final String? bannerPath;
  final String? description;
  final List<String> genres;
  final int? totalEpisodes;
  final int? seasonYear;
  final String? format;
  final String? status;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  Show copyWith({
    String? title,
    String? titleRomaji,
    String? titleNative,
    int? anilistId,
    String? coverPath,
    String? bannerPath,
    String? description,
    List<String>? genres,
    int? totalEpisodes,
    int? seasonYear,
    String? format,
    String? status,
    Map<String, dynamic>? metadata,
    DateTime? updatedAt,
  }) {
    return Show(
      id: id,
      title: title ?? this.title,
      titleRomaji: titleRomaji ?? this.titleRomaji,
      titleNative: titleNative ?? this.titleNative,
      anilistId: anilistId ?? this.anilistId,
      coverPath: coverPath ?? this.coverPath,
      bannerPath: bannerPath ?? this.bannerPath,
      description: description ?? this.description,
      genres: genres ?? this.genres,
      totalEpisodes: totalEpisodes ?? this.totalEpisodes,
      seasonYear: seasonYear ?? this.seasonYear,
      format: format ?? this.format,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

class Episode {
  Episode({
    required this.id,
    required this.showId,
    required this.videoPath,
    required this.addedAt,
    required this.updatedAt,
    this.number,
    this.title,
    this.videoHash,
    this.thumbnailPath,
    this.duration,
    this.lastPosition = Duration.zero,
    this.watched = Duration.zero,
    this.finished = false,
    Map<String, dynamic> metadata = const {},
  }) : metadata = Map.unmodifiable(metadata) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'must not be empty');
    }
    if (showId.trim().isEmpty) {
      throw ArgumentError.value(showId, 'showId', 'must not be empty');
    }
    if (videoPath.trim().isEmpty) {
      throw ArgumentError.value(videoPath, 'videoPath', 'must not be empty');
    }
    if (number != null && number! < 0) {
      throw ArgumentError.value(number, 'number', 'must be >= 0');
    }
    if (lastPosition.isNegative || watched.isNegative) {
      throw ArgumentError('positions must not be negative');
    }
  }

  final String id;
  final String showId;
  final double? number;
  final String? title;
  final String videoPath;
  final String? videoHash;
  final String? thumbnailPath;
  final Duration? duration;
  final Duration lastPosition;
  final Duration watched;
  final bool finished;
  final Map<String, dynamic> metadata;
  final DateTime addedAt;
  final DateTime updatedAt;

  Episode copyWith({
    double? number,
    String? title,
    String? videoPath,
    String? videoHash,
    String? thumbnailPath,
    Duration? duration,
    Duration? lastPosition,
    Duration? watched,
    bool? finished,
    Map<String, dynamic>? metadata,
    DateTime? updatedAt,
  }) {
    return Episode(
      id: id,
      showId: showId,
      number: number ?? this.number,
      title: title ?? this.title,
      videoPath: videoPath ?? this.videoPath,
      videoHash: videoHash ?? this.videoHash,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      duration: duration ?? this.duration,
      lastPosition: lastPosition ?? this.lastPosition,
      watched: watched ?? this.watched,
      finished: finished ?? this.finished,
      metadata: metadata ?? this.metadata,
      addedAt: addedAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  double get progress {
    final total = duration?.inMilliseconds ?? 0;
    if (total <= 0) {
      return 0;
    }
    return (lastPosition.inMilliseconds / total).clamp(0, 1).toDouble();
  }
}

class SubtitleTrack {
  SubtitleTrack({
    required this.id,
    required this.episodeId,
    required this.format,
    required this.path,
    required this.createdAt,
    this.language = 'ja',
    this.offset = Duration.zero,
    this.isPrimary = false,
    this.encoding = SubtitleEncoding.utf8,
    Map<String, dynamic> metadata = const {},
  }) : metadata = Map.unmodifiable(metadata) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'must not be empty');
    }
    if (episodeId.trim().isEmpty) {
      throw ArgumentError.value(episodeId, 'episodeId', 'must not be empty');
    }
    if (path.trim().isEmpty) {
      throw ArgumentError.value(path, 'path', 'must not be empty');
    }
    if (language.trim().isEmpty) {
      throw ArgumentError.value(language, 'language', 'must not be empty');
    }
  }

  final String id;
  final String episodeId;
  final String language;
  final SubtitleFormat format;
  final String path;
  final Duration offset;
  final bool isPrimary;
  final SubtitleEncoding encoding;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  bool get isGenerated =>
      metadata['origin'] == 'asr' || metadata['generated'] == true;

  SubtitleTrack copyWith({
    String? language,
    SubtitleFormat? format,
    String? path,
    Duration? offset,
    bool? isPrimary,
    SubtitleEncoding? encoding,
    Map<String, dynamic>? metadata,
  }) {
    return SubtitleTrack(
      id: id,
      episodeId: episodeId,
      language: language ?? this.language,
      format: format ?? this.format,
      path: path ?? this.path,
      offset: offset ?? this.offset,
      isPrimary: isPrimary ?? this.isPrimary,
      encoding: encoding ?? this.encoding,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt,
    );
  }
}

class LibraryShowSummary {
  const LibraryShowSummary({
    required this.show,
    required this.episodeCount,
    required this.watchedCount,
    required this.progress,
    this.nextEpisode,
  });

  final Show show;
  final int episodeCount;
  final int watchedCount;
  final double progress;
  final Episode? nextEpisode;
}

class ContinueWatchingEntry {
  const ContinueWatchingEntry({required this.show, required this.episode});

  final Show show;
  final Episode episode;
}

class LibraryPlayback {
  const LibraryPlayback({
    required this.episodeId,
    required this.videoPath,
    this.subtitlePath,
    this.title,
    this.showTitle,
    this.number,
    this.startPosition = Duration.zero,
  });

  final String episodeId;
  final String videoPath;
  final String? subtitlePath;
  final String? title;
  final String? showTitle;
  final double? number;
  final Duration startPosition;

  String get label {
    final parts = <String>[
      if (showTitle != null && showTitle!.isNotEmpty) showTitle!,
      if (number != null) 'E${_numberLabel(number!)}',
      if (title != null && title!.isNotEmpty) title!,
    ];
    return parts.isEmpty ? videoPath : parts.join(' · ');
  }

  static String _numberLabel(double number) {
    return number == number.roundToDouble()
        ? '${number.toInt()}'.padLeft(2, '0')
        : number.toStringAsFixed(1);
  }
}
