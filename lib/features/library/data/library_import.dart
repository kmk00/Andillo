import 'dart:io';

import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

class ParsedMediaName {
  const ParsedMediaName({
    required this.showName,
    this.episode,
    this.season,
    this.isSpecial = false,
  });

  final String showName;
  final double? episode;
  final int? season;
  final bool isSpecial;
}

class LibraryNameParser {
  const LibraryNameParser();

  ParsedMediaName parse(String path) {
    var name = p.basenameWithoutExtension(path);
    name = name.replaceAllMapped(RegExp(r'\[([^\]]*)\]'), (match) {
      final inner = match.group(1) ?? '';
      return RegExp(r'^\d+(?:\.\d+)?$').hasMatch(inner) ? ' $inner ' : ' ';
    });
    name = name.replaceAll(
      RegExp(
        r'\((?:1080p|720p|480p|4k|hevc|x26[45]|h\.?26[45]|aac|flac|dual|multi)[^)]*\)',
        caseSensitive: false,
      ),
      ' ',
    );
    name = name.replaceAll(
      RegExp(
        r'\b(?:1080p|720p|480p|2160p|4k|x26[45]|h\.?26[45]|hevc|av1|aac|flac|web-?dl|bluray|bdrip|webrip)\b.*$',
        caseSensitive: false,
      ),
      ' ',
    );
    name = name.replaceAll(RegExp(r'\s+'), ' ').trim();

    var showName = name;
    double? episode;
    int? season;
    var special = false;

    final seasonEpisode = RegExp(
      r'S(\d+)\s*E(\d+(?:\.\d+)?)',
      caseSensitive: false,
    ).firstMatch(name);
    if (seasonEpisode != null) {
      season = int.tryParse(seasonEpisode.group(1)!);
      episode = double.tryParse(seasonEpisode.group(2)!);
      showName = name.substring(0, seasonEpisode.start);
    } else {
      final explicit = RegExp(
        r'(?:^|[\s_.-])(?:EP?|Episode)\s*[._-]?\s*(\d+(?:\.\d+)?)',
        caseSensitive: false,
      ).firstMatch(name);
      if (explicit != null) {
        episode = double.tryParse(explicit.group(1)!);
        showName = name.substring(0, explicit.start);
      } else {
        final numbered = RegExp(
          r'(?:^|[\s_.-])-?\s*(\d+(?:\.\d+)?)(?:v\d+)?(?:[\s_.\-\[]|$)',
        ).firstMatch(name);
        if (numbered != null) {
          episode = double.tryParse(numbered.group(1)!);
          showName = name.substring(0, numbered.start);
        } else if (RegExp(
          r'\b(?:SP|OVA|OAD|Special|Movie)\s*\d*',
          caseSensitive: false,
        ).hasMatch(name)) {
          special = true;
          showName = name.replaceAll(
            RegExp(
              r'\b(?:SP|OVA|OAD|Special|Movie)\s*\d*',
              caseSensitive: false,
            ),
            ' ',
          );
        }
      }
    }

    showName = showName
        .replaceAll(RegExp('[._]+'), ' ')
        .replaceAll(RegExp(r'\s*[-–—]\s*$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (showName.isEmpty) {
      showName = p.basename(p.dirname(path));
    }
    return ParsedMediaName(
      showName: showName,
      episode: episode,
      season: season,
      isSpecial: special,
    );
  }

  static String normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\u3040-\u30ff\u3400-\u9fff]+'), '')
        .trim();
  }
}

class SubtitleCandidate {
  const SubtitleCandidate({
    required this.path,
    required this.language,
    required this.format,
    required this.score,
  });

  final String path;
  final String language;
  final SubtitleFormat format;
  final int score;
}

class ImportEpisode {
  const ImportEpisode({
    required this.videoPath,
    required this.parsed,
    required this.subtitles,
  });

  final String videoPath;
  final ParsedMediaName parsed;
  final List<SubtitleCandidate> subtitles;
}

class ImportGroup {
  const ImportGroup({required this.showName, required this.episodes});

  final String showName;
  final List<ImportEpisode> episodes;
}

class LibraryScanResult {
  const LibraryScanResult({required this.groups, required this.errors});

  final List<ImportGroup> groups;
  final List<String> errors;
}

class LibraryScanner {
  const LibraryScanner();

  static const _videoExtensions = {
    '.mkv',
    '.mp4',
    '.webm',
    '.avi',
    '.m4v',
    '.mov',
  };
  static const _subtitleExtensions = {'.ass', '.ssa', '.srt', '.vtt'};

  Future<LibraryScanResult> scan(Directory directory) async {
    final errors = <String>[];
    final videos = <File>[];
    final subtitles = <File>[];
    try {
      await for (final entity in directory.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is! File) {
          continue;
        }
        final extension = p.extension(entity.path).toLowerCase();
        if (_videoExtensions.contains(extension)) {
          videos.add(entity);
        } else if (_subtitleExtensions.contains(extension)) {
          subtitles.add(entity);
        }
      }
    } on FileSystemException catch (error) {
      errors.add('${directory.path}: ${error.message}');
    }

    const parser = LibraryNameParser();
    final parsedSubtitles = <_ParsedSubtitle>[
      for (final file in subtitles)
        _ParsedSubtitle(file: file, parsed: parser.parse(file.path)),
    ];
    final grouped = <String, List<ImportEpisode>>{};
    for (final video in videos) {
      final parsed = parser.parse(video.path);
      final key = LibraryNameParser.normalize(parsed.showName);
      final paired = _pairSubtitles(
        video: video,
        videoName: parsed,
        subtitles: parsedSubtitles,
      );
      grouped
          .putIfAbsent(
            key.isEmpty ? p.basename(directory.path) : parsed.showName,
            () => [],
          )
          .add(
            ImportEpisode(
              videoPath: video.path,
              parsed: parsed,
              subtitles: paired,
            ),
          );
    }
    final groups = [
      for (final entry in grouped.entries)
        ImportGroup(
          showName: entry.key,
          episodes: entry.value
            ..sort((a, b) {
              final aNumber = a.parsed.episode ?? 1 << 30;
              final bNumber = b.parsed.episode ?? 1 << 30;
              final number = aNumber.compareTo(bNumber);
              return number != 0 ? number : a.videoPath.compareTo(b.videoPath);
            }),
        ),
    ]..sort((a, b) => a.showName.compareTo(b.showName));
    return LibraryScanResult(groups: groups, errors: errors);
  }

  List<SubtitleCandidate> _pairSubtitles({
    required File video,
    required ParsedMediaName videoName,
    required List<_ParsedSubtitle> subtitles,
  }) {
    final videoDirectory = p.dirname(video.path);
    final videoBase = LibraryNameParser.normalize(
      p.basenameWithoutExtension(video.path),
    );
    final scored = <SubtitleCandidate>[];
    for (final subtitle in subtitles) {
      final subtitleDirectory = p.dirname(subtitle.file.path);
      final sameDirectory =
          p.equals(subtitleDirectory, videoDirectory) ||
          p.isWithin(videoDirectory, subtitleDirectory);
      if (!sameDirectory) {
        continue;
      }
      final subtitleBase = LibraryNameParser.normalize(
        p.basenameWithoutExtension(subtitle.file.path),
      );
      final baseMatch =
          subtitleBase.startsWith(videoBase) ||
          videoBase.startsWith(subtitleBase);
      final episodeMatch =
          _sameEpisode(videoName, subtitle.parsed) ||
          (subtitle.parsed.episode == null && baseMatch);
      if (!episodeMatch) {
        continue;
      }
      var score = 0;
      if (baseMatch) {
        score += 4;
      }
      if (subtitle.parsed.episode != null &&
          videoName.episode != null &&
          subtitle.parsed.episode == videoName.episode) {
        score += 6;
      }
      if (p.equals(subtitleDirectory, videoDirectory)) {
        score += 3;
      }
      final language = _language(subtitle.file.path);
      if (language == 'ja') {
        score += 5;
      }
      final extension = p.extension(subtitle.file.path).toLowerCase();
      if (extension == '.ass' || extension == '.ssa') {
        score += 2;
      }
      scored.add(
        SubtitleCandidate(
          path: subtitle.file.path,
          language: language,
          format: _format(extension),
          score: score,
        ),
      );
    }
    scored.sort((a, b) => b.score.compareTo(a.score));
    if (scored.isEmpty) {
      return const [];
    }
    final best = scored.first.score;
    return scored
        .where((candidate) => candidate.score == best)
        .take(3)
        .toList(growable: false);
  }

  static bool _sameEpisode(ParsedMediaName a, ParsedMediaName b) {
    if (a.episode == null || b.episode == null) {
      return false;
    }
    return (a.episode! - b.episode!).abs() < 0.001;
  }

  static String _language(String path) {
    final lower = path.toLowerCase();
    if (RegExp(r'[.\s_-](?:ja|jp|jpn|japanese)\b').hasMatch(lower)) {
      return 'ja';
    }
    if (RegExp(r'[.\s_-](?:en|eng|english)\b').hasMatch(lower)) {
      return 'en';
    }
    if (RegExp(r'[.\s_-](?:pl|pol|polish)\b').hasMatch(lower)) {
      return 'pl';
    }
    return 'ja';
  }

  static SubtitleFormat _format(String extension) {
    return switch (extension) {
      '.srt' => SubtitleFormat.srt,
      '.vtt' => SubtitleFormat.vtt,
      _ => SubtitleFormat.ass,
    };
  }
}

class _ParsedSubtitle {
  const _ParsedSubtitle({required this.file, required this.parsed});

  final File file;
  final ParsedMediaName parsed;
}

class ImportResult {
  const ImportResult({
    required this.showsCreated,
    required this.episodesImported,
    required this.subtitlesLinked,
    required this.skipped,
    this.episodes = const [],
  });

  final int showsCreated;
  final int episodesImported;
  final int subtitlesLinked;
  final int skipped;
  final List<Episode> episodes;
}

class LibraryImportService {
  LibraryImportService(this._repository, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final LibraryRepository _repository;
  final Uuid _uuid;

  Future<ImportResult> importGroup(ImportGroup group) async {
    var show = await _repository.findShowByTitle(group.showName);
    var showsCreated = 0;
    if (show == null) {
      final now = DateTime.now();
      show = Show(
        id: _uuid.v4(),
        title: group.showName,
        createdAt: now,
        updatedAt: now,
      );
      await _repository.upsertShow(show);
      showsCreated++;
    }
    var episodesImported = 0;
    var subtitlesLinked = 0;
    var skipped = 0;
    final createdEpisodes = <Episode>[];
    final existingEpisodes = await _repository.getEpisodes(show.id);
    final usedNumbers = <double>{
      for (final episode in existingEpisodes)
        if (episode.number != null) episode.number!,
    };
    var fallbackNumber = 1.0;
    for (final episode in group.episodes) {
      final existing = await _repository.findEpisodeByPath(episode.videoPath);
      if (existing != null) {
        skipped++;
        continue;
      }
      var number = episode.parsed.episode ?? fallbackNumber;
      while (usedNumbers.contains(number)) {
        number = number + 0.01;
      }
      usedNumbers.add(number);
      fallbackNumber = number + 1;
      final now = DateTime.now();
      final id = _uuid.v4();
      final title = episode.parsed.showName == group.showName
          ? null
          : episode.parsed.showName;
      final episodeRow = Episode(
        id: id,
        showId: show.id,
        number: number,
        title: title,
        videoPath: episode.videoPath,
        addedAt: now,
        updatedAt: now,
      );
      await _repository.upsertEpisode(episodeRow);
      createdEpisodes.add(episodeRow);
      episodesImported++;
      var primary = true;
      for (final subtitle in episode.subtitles) {
        await _repository.upsertTrack(
          SubtitleTrack(
            id: _uuid.v4(),
            episodeId: id,
            language: subtitle.language,
            format: subtitle.format,
            path: subtitle.path,
            isPrimary: primary,
            createdAt: now,
          ),
        );
        primary = false;
        subtitlesLinked++;
      }
    }
    return ImportResult(
      showsCreated: showsCreated,
      episodesImported: episodesImported,
      subtitlesLinked: subtitlesLinked,
      skipped: skipped,
      episodes: createdEpisodes,
    );
  }
}
