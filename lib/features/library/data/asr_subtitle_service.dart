import 'dart:io';

import 'package:andillo/core/asr/asr_models.dart';
import 'package:andillo/core/asr/asr_service.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/core/subtitles/subtitle_loader.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

final Provider<AsrService> asrServiceProvider = Provider<AsrService>(
  (ref) => AsrService(),
);

final Provider<AsrSubtitleService> asrSubtitleServiceProvider =
    Provider<AsrSubtitleService>((ref) {
      final databasePath = ref.watch(databaseFilePathProvider);
      if (databasePath == null) {
        throw StateError('Subtitle generation requires a file-backed database');
      }
      return AsrSubtitleService(
        ref.watch(libraryRepositoryProvider),
        ref.watch(asrServiceProvider),
        outputRoot: Directory(
          p.join(p.dirname(databasePath), 'generated-subtitles'),
        ),
      );
    });

class AsrSubtitleService {
  AsrSubtitleService(
    this._library,
    this._asr, {
    required this.outputRoot,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final LibraryRepository _library;
  final AsrService _asr;
  final Directory outputRoot;
  final Uuid _uuid;

  Future<AsrAvailability> availability({
    String? executable,
    String? modelPath,
  }) {
    return _asr.check(executable: executable, modelPath: modelPath);
  }

  Future<SubtitleTrack> generateForEpisode({
    required String episodeId,
    String language = 'ja',
    int audioTrack = 0,
    String? executable,
    String? modelPath,
    bool setPrimary = true,
    bool replaceGenerated = true,
    AsrCancellation? cancellation,
    void Function(AsrProgress progress)? onProgress,
  }) async {
    final episode = await _library.getEpisode(episodeId);
    if (episode == null) {
      throw const AsrException('Episode not found');
    }
    final directory = Directory(p.join(outputRoot.path, episodeId));
    await directory.create(recursive: true);
    final output = File(
      p.join(
        directory.path,
        'asr-${DateTime.now().millisecondsSinceEpoch}.srt',
      ),
    );
    final availability = await _asr.check(
      executable: executable,
      modelPath: modelPath,
    );
    if (!availability.available) {
      throw AsrUnavailableException(availability.label);
    }
    final result = await _asr.generate(
      media: File(episode.videoPath),
      output: output,
      language: language,
      audioTrack: audioTrack,
      executable: executable,
      modelPath: modelPath,
      cancellation: cancellation,
      onProgress: onProgress,
    );
    final document = await SubtitleLoader.load(result.file.path);
    if (document.lines.isEmpty) {
      throw const AsrException('Generated subtitle file is empty');
    }
    final tracks = await _library.getTracks(episodeId);
    if (replaceGenerated) {
      for (final track in tracks.where((track) => track.isGenerated)) {
        await _library.deleteTrack(track.id);
        final file = File(track.path);
        if (file.existsSync()) {
          await file.delete();
        }
      }
    }
    final remaining = tracks
        .where((track) => !(replaceGenerated && track.isGenerated))
        .toList(growable: false);
    final hasPrimary = remaining.any((track) => track.isPrimary);
    final track = SubtitleTrack(
      id: _uuid.v4(),
      episodeId: episodeId,
      language: language,
      format: SubtitleFormat.srt,
      path: result.file.path,
      isPrimary: setPrimary || !hasPrimary,
      createdAt: DateTime.now(),
      metadata: {
        'origin': 'asr',
        'provider': 'whisper.cpp',
        'executable': availability.executable,
        'model': p.basename(availability.modelPath ?? ''),
        'modelPath': availability.modelPath,
        'language': language,
        'segments': result.segments,
        'generatedAt': DateTime.now().toIso8601String(),
      },
    );
    if (track.isPrimary) {
      for (final existing in remaining.where((track) => track.isPrimary)) {
        await _library.upsertTrack(existing.copyWith(isPrimary: false));
      }
    }
    await _library.upsertTrack(track);
    await _library.replaceLines(track.id, document.lines);
    return track;
  }

  Future<void> deleteGeneratedTrack(SubtitleTrack track) async {
    if (!track.isGenerated) {
      return;
    }
    await _library.deleteTrack(track.id);
    final file = File(track.path);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
