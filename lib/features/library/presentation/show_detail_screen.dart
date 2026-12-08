import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/asr/asr_models.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/asr_subtitle_service.dart';
import 'package:andillo/features/library/data/episode_thumbnail_service.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/add_episode_dialog.dart';
import 'package:andillo/features/library/presentation/show_cover.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class ShowDetailScreen extends ConsumerStatefulWidget {
  const ShowDetailScreen({required this.showId, super.key});

  final String showId;

  @override
  ConsumerState<ShowDetailScreen> createState() => _ShowDetailScreenState();
}

class _ShowDetailScreenState extends ConsumerState<ShowDetailScreen> {
  Show? _show;
  List<Episode> _episodes = const [];
  Map<String, List<SubtitleTrack>> _tracks = const {};
  var _loading = true;
  var _generatingThumbnails = false;
  var _autoThumbnailStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final repository = ref.read(libraryRepositoryProvider);
    final show = await repository.getShow(widget.showId);
    final episodes = show == null
        ? const <Episode>[]
        : await repository.getEpisodes(show.id);
    final tracks = <String, List<SubtitleTrack>>{};
    for (final episode in episodes) {
      tracks[episode.id] = await repository.getTracks(episode.id);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _show = show;
      _episodes = episodes;
      _tracks = tracks;
      _loading = false;
    });
    _maybeAutoGenerateThumbnails();
  }

  void _maybeAutoGenerateThumbnails() {
    if (_autoThumbnailStarted) {
      return;
    }
    final missing = _episodes.where(
      (episode) =>
          (episode.thumbnailPath == null ||
              !File(episode.thumbnailPath!).existsSync()) &&
          File(episode.videoPath).existsSync(),
    );
    if (missing.isEmpty) {
      return;
    }
    _autoThumbnailStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_generateMissingThumbnails());
      }
    });
  }

  Future<void> _generateMissingThumbnails() async {
    if (_generatingThumbnails) {
      return;
    }
    setState(() => _generatingThumbnails = true);
    try {
      final service = ref.read(episodeThumbnailServiceProvider);
      for (final episode in List<Episode>.from(_episodes)) {
        if (episode.thumbnailPath != null &&
            File(episode.thumbnailPath!).existsSync()) {
          continue;
        }
        if (!File(episode.videoPath).existsSync()) {
          continue;
        }
        final path = await service.generate(
          episodeId: episode.id,
          videoPath: episode.videoPath,
          duration: episode.duration,
        );
        if (path == null) {
          continue;
        }
        await ref
            .read(libraryRepositoryProvider)
            .updateEpisodeThumbnail(episode.id, path);
        if (mounted) {
          setState(() {
            _episodes = [
              for (final item in _episodes)
                if (item.id == episode.id)
                  item.copyWith(thumbnailPath: path)
                else
                  item,
            ];
          });
        }
      }
    } on Object {
      // Thumbnails are best effort; per-episode action reports details.
    } finally {
      if (mounted) {
        setState(() => _generatingThumbnails = false);
      }
    }
  }

  Future<void> _generateThumbnail(Episode episode) async {
    final l10n = AppLocalizations.of(context);
    try {
      final path = await ref
          .read(episodeThumbnailServiceProvider)
          .generate(
            episodeId: episode.id,
            videoPath: episode.videoPath,
            duration: episode.duration,
          );
      if (path != null) {
        await ref
            .read(libraryRepositoryProvider)
            .updateEpisodeThumbnail(episode.id, path);
        await _load();
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text('${l10n.libraryThumbnail}: $error')),
        );
      }
    }
  }

  Future<void> _generateAllThumbnails() async {
    if (_generatingThumbnails) {
      return;
    }
    setState(() => _generatingThumbnails = true);
    try {
      final service = ref.read(episodeThumbnailServiceProvider);
      for (final episode in _episodes) {
        final path = await service.generate(
          episodeId: episode.id,
          videoPath: episode.videoPath,
          duration: episode.duration,
        );
        if (path != null) {
          await ref
              .read(libraryRepositoryProvider)
              .updateEpisodeThumbnail(episode.id, path);
        }
      }
      await _load();
    } on Object {
      // The per-episode action reports the concrete error.
    } finally {
      if (mounted) {
        setState(() => _generatingThumbnails = false);
      }
    }
  }

  Future<void> _addEpisode() async {
    final show = _show;
    if (show == null) {
      return;
    }
    final draft = await showDialog<EpisodeDraft>(
      context: context,
      builder: (context) => const AddEpisodeDialog(),
    );
    if (draft == null) {
      return;
    }
    final repository = ref.read(libraryRepositoryProvider);
    final existing = await repository.findEpisodeByPath(draft.videoPath);
    if (existing != null) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).libraryImportSkipped),
          ),
        );
      }
      return;
    }
    final now = DateTime.now();
    final id = const Uuid().v4();
    final number =
        draft.number ??
        (_episodes.isEmpty
            ? 1.0
            : (_episodes.last.number ?? _episodes.length) + 1);
    await repository.upsertEpisode(
      Episode(
        id: id,
        showId: show.id,
        number: number,
        title: draft.title,
        videoPath: draft.videoPath,
        duration: draft.duration,
        addedAt: now,
        updatedAt: now,
      ),
    );
    try {
      final thumbnail = await ref
          .read(episodeThumbnailServiceProvider)
          .generate(
            episodeId: id,
            videoPath: draft.videoPath,
            duration: draft.duration,
          );
      if (thumbnail != null) {
        await repository.updateEpisodeThumbnail(id, thumbnail);
      }
    } on Object {
      // Thumbnail generation is optional; the episode is already saved.
    }
    if (draft.subtitlePath != null) {
      await repository.upsertTrack(
        SubtitleTrack(
          id: const Uuid().v4(),
          episodeId: id,
          format: _format(draft.subtitlePath!),
          path: draft.subtitlePath!,
          isPrimary: true,
          createdAt: now,
        ),
      );
    }
    await _load();
  }

  Future<void> _play(Episode episode) async {
    final tracks = _tracks[episode.id] ?? const [];
    final primary =
        tracks.where((track) => track.isPrimary).firstOrNull ??
        tracks.firstOrNull;
    final show = _show;
    if (show == null) {
      return;
    }
    await context.push(
      '/player/spike',
      extra: LibraryPlayback(
        episodeId: episode.id,
        videoPath: episode.videoPath,
        subtitlePath: primary?.path,
        title: episode.title,
        showTitle: show.title,
        number: episode.number,
        startPosition: episode.finished ? Duration.zero : episode.lastPosition,
      ),
    );
    if (mounted) {
      await _load();
    }
  }

  Future<void> _generateSubtitles(Episode episode) async {
    final l10n = AppLocalizations.of(context);
    final prefs = await ref.read(preferencesRepositoryProvider).load();
    final service = ref.read(asrSubtitleServiceProvider);
    final availability = await service.availability(
      executable: prefs.asrWhisperExecutable,
      modelPath: prefs.asrWhisperModelPath,
    );
    if (!mounted) {
      return;
    }
    if (!availability.available) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.asrNotInstalledTitle),
          content: SizedBox(
            width: 520,
            child: Text(l10n.asrNotInstalledBody(availability.label)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonClose),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                unawaited(context.push('/settings'));
              },
              child: Text(l10n.asrOpenSettings),
            ),
          ],
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.asrConfirmTitle),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(availability.label),
              const SizedBox(height: 8),
              Text(l10n.asrConfirmBody),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.asrGenerate),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final outcome = await showDialog<_AsrOutcome>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _AsrGenerationDialog(
        l10n: l10n,
        run: (cancellation, onProgress) => service.generateForEpisode(
          episodeId: episode.id,
          executable: prefs.asrWhisperExecutable,
          modelPath: prefs.asrWhisperModelPath,
          cancellation: cancellation,
          onProgress: onProgress,
        ),
      ),
    );
    if (!mounted || outcome == null) {
      return;
    }
    if (outcome.track != null) {
      final segments = outcome.track!.metadata['segments'];
      _snack(l10n.asrDone(segments is int ? segments : 0));
      await _load();
    } else if (outcome.cancelled) {
      _snack(l10n.asrCancelled);
    } else if (outcome.error != null) {
      _snack(l10n.asrFailed('${outcome.error}'));
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _relink(Episode episode) async {
    const typeGroup = XTypeGroup(
      label: 'Video',
      extensions: ['mkv', 'mp4', 'webm', 'avi', 'm4v', 'mov'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) {
      return;
    }
    await ref
        .read(libraryRepositoryProvider)
        .updateEpisodePath(episode.id, file.path);
    await _load();
  }

  Future<void> _removeEpisode(Episode episode) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.libraryRemoveEpisode),
        content: Text('${l10n.libraryEpisodes} ${episode.number ?? ''}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(libraryRepositoryProvider).deleteEpisode(episode.id);
      await _load();
    }
  }

  Future<void> _resetProgress(Episode episode) async {
    await ref
        .read(libraryRepositoryProvider)
        .updateProgress(
          episodeId: episode.id,
          position: Duration.zero,
          watched: Duration.zero,
          finished: false,
        );
    await _load();
  }

  Future<void> _deleteShow() async {
    final show = _show;
    if (show == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.libraryDeleteShow),
        content: Text(l10n.libraryDeleteShowConfirm(show.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(libraryRepositoryProvider).deleteShow(show.id);
      if (mounted) {
        context.pop();
      }
    }
  }

  Future<void> _editShow() async {
    final show = _show;
    if (show == null) {
      return;
    }
    final title = TextEditingController(text: show.title);
    final native = TextEditingController(text: show.titleNative ?? '');
    final romaji = TextEditingController(text: show.titleRomaji ?? '');
    final year = TextEditingController(text: show.seasonYear?.toString() ?? '');
    final episodes = TextEditingController(
      text: show.totalEpisodes?.toString() ?? '',
    );
    final storedCoverUrl = switch (show.metadata['coverUrl']) {
      final String value => value,
      _ => '',
    };
    final cover = TextEditingController(text: storedCoverUrl);
    final l10n = AppLocalizations.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.libraryEditShow),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: InputDecoration(
                  labelText: l10n.libraryEditTitle,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: native,
                decoration: InputDecoration(
                  labelText: l10n.libraryEditNative,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: romaji,
                decoration: InputDecoration(
                  labelText: l10n.libraryEditRomaji,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: year,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.libraryEditYear,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: episodes,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.libraryEditEpisodes,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShowCover(show: show, width: 60, height: 84),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: cover,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        labelText: l10n.libraryEditCoverUrl,
                        hintText: l10n.libraryEditCoverHint,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    final newTitle = title.text.trim();
    final newNative = native.text.trim();
    final newRomaji = romaji.text.trim();
    final newYear = int.tryParse(year.text.trim());
    final newEpisodes = int.tryParse(episodes.text.trim());
    final coverUrl = cover.text.trim();
    title.dispose();
    native.dispose();
    romaji.dispose();
    year.dispose();
    episodes.dispose();
    cover.dispose();
    if (saved != true || newTitle.isEmpty) {
      return;
    }
    var coverPath = show.coverPath;
    var metadata = show.metadata;
    if (coverUrl.isNotEmpty) {
      final hasCover = coverPath != null && File(coverPath).existsSync();
      final urlChanged = coverUrl != storedCoverUrl;
      if (urlChanged || !hasCover) {
        final cached = await ref
            .read(coverCacheProvider)
            .cacheUrl(show.id, coverUrl);
        if (cached != null) {
          coverPath = cached;
          metadata = {...show.metadata, 'coverUrl': coverUrl};
        } else if (mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(content: Text(l10n.libraryCoverFetchFailed)),
          );
        }
      } else {
        metadata = {...show.metadata, 'coverUrl': coverUrl};
      }
    }
    await ref
        .read(libraryRepositoryProvider)
        .upsertShow(
          show.copyWith(
            title: newTitle,
            titleNative: newNative.isEmpty ? null : newNative,
            titleRomaji: newRomaji.isEmpty ? null : newRomaji,
            seasonYear: newYear,
            totalEpisodes: newEpisodes,
            coverPath: coverPath,
            metadata: metadata,
          ),
        );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final show = _show;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (show == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.navLibrary)),
        body: Center(child: Text(l10n.libraryNoShows)),
      );
    }
    final missing = _episodes
        .where((episode) => !File(episode.videoPath).existsSync())
        .length;
    final compactActions = MediaQuery.sizeOf(context).width < 820;

    return BannerScaffold(
      appBar: AppBar(
        title: Text(show.title),
        actions: [
          IconButton(
            onPressed: _episodes.isEmpty || _generatingThumbnails
                ? null
                : _generateAllThumbnails,
            tooltip: l10n.libraryGenerateThumbnails,
            icon: _generatingThumbnails
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.photo_library_outlined),
          ),
          IconButton(
            onPressed: _editShow,
            tooltip: l10n.libraryEditShow,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _deleteShow,
            tooltip: l10n.libraryDeleteShow,
            icon: const Icon(Icons.delete_outline),
            color: colors.coral,
          ),
          if (compactActions)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                onPressed: _addEpisode,
                tooltip: l10n.libraryAddEpisode,
                icon: const Icon(Icons.add),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: _addEpisode,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.libraryAddEpisode),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShowCover(show: show, width: 150, height: 210),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              show.title,
                              style: theme.textTheme.headlineMedium,
                            ),
                            if (show.titleNative != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                show.titleNative!,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontFamily: 'NotoSansJP',
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (show.seasonYear != null)
                                  _Chip(label: '${show.seasonYear}'),
                                if (show.format != null)
                                  _Chip(label: show.format!),
                                if (show.status != null)
                                  _Chip(label: show.status!),
                                for (final genre in show.genres)
                                  _Chip(label: genre),
                              ],
                            ),
                            if (show.description != null &&
                                show.description!.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(
                                show.description!,
                                maxLines: 5,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.textMuted,
                                  height: 1.45,
                                ),
                              ),
                            ],
                            if (missing > 0) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.coral.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(
                                    AndilloRadii.md,
                                  ),
                                ),
                                child: Text(
                                  '${l10n.libraryMissing}: $missing',
                                  style: TextStyle(color: colors.coral),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.libraryEpisodes,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_episodes.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(AndilloRadii.lg),
                        border: Border.all(color: colors.border),
                      ),
                      child: Center(
                        child: Text(
                          l10n.libraryNoEpisodes,
                          style: TextStyle(color: colors.textMuted),
                        ),
                      ),
                    )
                  else
                    for (final episode in _episodes)
                      _EpisodeRow(
                        episode: episode,
                        tracks: _tracks[episode.id] ?? const [],
                        l10n: l10n,
                        onPlay: () => _play(episode),
                        onRelink: () => _relink(episode),
                        onRemove: () => _removeEpisode(episode),
                        onReset: () => _resetProgress(episode),
                        onThumbnail: () => _generateThumbnail(episode),
                        onGenerateSubtitles: () => _generateSubtitles(episode),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static SubtitleFormat _format(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.srt')) {
      return SubtitleFormat.srt;
    }
    if (lower.endsWith('.vtt')) {
      return SubtitleFormat.vtt;
    }
    return SubtitleFormat.ass;
  }
}

class _EpisodeRow extends StatelessWidget {
  const _EpisodeRow({
    required this.episode,
    required this.tracks,
    required this.l10n,
    required this.onPlay,
    required this.onRelink,
    required this.onRemove,
    required this.onReset,
    required this.onThumbnail,
    required this.onGenerateSubtitles,
  });

  final Episode episode;
  final List<SubtitleTrack> tracks;
  final AppLocalizations l10n;
  final VoidCallback onPlay;
  final VoidCallback onRelink;
  final VoidCallback onRemove;
  final VoidCallback onReset;
  final VoidCallback onThumbnail;
  final VoidCallback onGenerateSubtitles;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final missing = !File(episode.videoPath).existsSync();
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(
          color: missing ? colors.coral.withValues(alpha: 0.4) : colors.border,
        ),
      ),
      child: Row(
        children: [
          _EpisodeThumbnail(episode: episode),
          const SizedBox(width: 10),
          SizedBox(
            width: 42,
            child: Text(
              episode.number == null
                  ? '—'
                  : episode.number == episode.number!.roundToDouble()
                  ? '${episode.number!.toInt()}'.padLeft(2, '0')
                  : episode.number!.toStringAsFixed(1),
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.primary,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  episode.title ?? 'Episode ${episode.number ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (missing)
                      Text(
                        l10n.libraryMissing,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.coral,
                        ),
                      )
                    else if (episode.duration != null)
                      Text(
                        _duration(episode.duration!),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.textFaint,
                        ),
                      ),
                    Icon(
                      tracks.isEmpty ? Icons.subtitles_off : Icons.subtitles,
                      size: 14,
                      color: tracks.isEmpty ? colors.textFaint : colors.primary,
                    ),
                    Text(
                      tracks.isEmpty
                          ? l10n.libraryNoSubs
                          : l10n.librarySubtitles,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.textFaint,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (episode.progress > 0)
            SizedBox(
              width: 80,
              child: LinearProgressIndicator(
                value: episode.progress,
                minHeight: 4,
              ),
            ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: missing ? onRelink : onPlay,
            tooltip: missing ? l10n.libraryRelink : l10n.libraryPlay,
            icon: Icon(missing ? Icons.folder_open : Icons.play_arrow),
            color: missing ? colors.coral : colors.primary,
          ),
          PopupMenuButton<String>(
            tooltip: l10n.commonMoreActions,
            onSelected: (value) {
              switch (value) {
                case 'relink':
                  onRelink();
                case 'reset':
                  onReset();
                case 'thumbnail':
                  onThumbnail();
                case 'asr':
                  onGenerateSubtitles();
                case 'remove':
                  onRemove();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'relink', child: Text(l10n.libraryRelink)),
              PopupMenuItem(
                value: 'reset',
                child: Text(l10n.libraryResetProgress),
              ),
              PopupMenuItem(
                value: 'thumbnail',
                child: Text(l10n.libraryGenerateThumbnail),
              ),
              PopupMenuItem(
                value: 'asr',
                child: Text(l10n.libraryGenerateSubtitles),
              ),
              PopupMenuItem(
                value: 'remove',
                child: Text(l10n.libraryRemoveEpisode),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _duration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colors.surfaceHi,
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: colors.textMuted),
      ),
    );
  }
}

class _EpisodeThumbnail extends StatelessWidget {
  const _EpisodeThumbnail({required this.episode});

  final Episode episode;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final path = episode.thumbnailPath;
    final file = path == null ? null : File(path);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AndilloRadii.sm),
      child: SizedBox(
        width: 96,
        height: 54,
        child: file != null && file.existsSync()
            ? Image.file(file, fit: BoxFit.cover)
            : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.surfaceAlt, colors.surfaceHi],
                  ),
                ),
                child: Icon(
                  Icons.image_outlined,
                  color: colors.textFaint.withValues(alpha: 0.7),
                ),
              ),
      ),
    );
  }
}

class _AsrOutcome {
  const _AsrOutcome({this.track, this.error, this.cancelled = false});

  final SubtitleTrack? track;
  final Object? error;
  final bool cancelled;
}

class _AsrGenerationDialog extends StatefulWidget {
  const _AsrGenerationDialog({required this.l10n, required this.run});

  final AppLocalizations l10n;
  final Future<SubtitleTrack> Function(
    AsrCancellation cancellation,
    void Function(AsrProgress progress) onProgress,
  )
  run;

  @override
  State<_AsrGenerationDialog> createState() => _AsrGenerationDialogState();
}

class _AsrGenerationDialogState extends State<_AsrGenerationDialog> {
  final _cancellation = AsrCancellation();
  AsrProgress? _progress;
  var _cancelling = false;

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    try {
      final track = await widget.run(_cancellation, (progress) {
        if (mounted) {
          setState(() => _progress = progress);
        }
      });
      if (mounted) {
        Navigator.of(context).pop(_AsrOutcome(track: track));
      }
    } on AsrCancelledException {
      if (mounted) {
        Navigator.of(context).pop(const _AsrOutcome(cancelled: true));
      }
    } on Object catch (error) {
      if (mounted) {
        Navigator.of(context).pop(_AsrOutcome(error: error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return AlertDialog(
      title: Text(widget.l10n.asrGenerating),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Text(progress?.message ?? widget.l10n.asrGenerating),
            const SizedBox(height: 6),
            Text(
              widget.l10n.asrConfirmBody,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _cancelling
              ? null
              : () {
                  setState(() => _cancelling = true);
                  _cancellation.cancel();
                },
          child: Text(widget.l10n.commonCancel),
        ),
      ],
    );
  }
}
