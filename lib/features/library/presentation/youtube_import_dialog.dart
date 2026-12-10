import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/yt_dlp_locator.dart';
import 'package:andillo/features/library/data/asr_subtitle_service.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/data/youtube_service.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/domain/youtube_models.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/shared/widgets/asr_generation_dialog.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class YoutubeImportDialog extends ConsumerStatefulWidget {
  const YoutubeImportDialog({super.key});

  @override
  ConsumerState<YoutubeImportDialog> createState() =>
      _YoutubeImportDialogState();
}

class _YoutubeImportDialogState extends ConsumerState<YoutubeImportDialog> {
  final _query = TextEditingController();
  final _url = TextEditingController();
  final _binary = TextEditingController(
    text: Platform.environment['ANDILLO_YTDLP'] ?? '',
  );

  List<YoutubeVideo> _results = const [];
  var _searched = false;
  var _japaneseOnly = true;
  var _searching = false;
  var _importing = false;
  var _generatingSubtitles = false;
  var _subtitlesGenerated = false;
  String? _error;
  String? _status;
  double? _progress;
  YoutubeCancellation? _cancellation;
  YoutubeImportResult? _imported;

  @override
  void dispose() {
    _query.dispose();
    _url.dispose();
    _binary.dispose();
    super.dispose();
  }

  String? get _executable {
    final value = _binary.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _pickBinary() async {
    final file = await openFile();
    if (file != null && mounted) {
      setState(() => _binary.text = file.path);
    }
  }

  Future<void> _search() async {
    final query = _query.text.trim();
    if (query.isEmpty || _searching || _importing) {
      return;
    }
    final cancellation = YoutubeCancellation();
    setState(() {
      _searching = true;
      _searched = true;
      _error = null;
      _status = null;
      _results = const [];
      _cancellation = cancellation;
    });
    try {
      final videos = await ref
          .read(youtubeServiceProvider)
          .search(
            query,
            japaneseOnly: _japaneseOnly,
            executable: _executable,
            cancellation: cancellation,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _results = videos;
        _searching = false;
        _cancellation = null;
      });
    } on YoutubeCancelledException {
      if (mounted) {
        setState(() {
          _searching = false;
          _cancellation = null;
        });
      }
    } on YtDlpNotFound catch (error) {
      if (mounted) {
        setState(() {
          _searching = false;
          _cancellation = null;
          _error = AppLocalizations.of(context)
              .youtubeNotInstalledBody(error.message);
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _searching = false;
          _cancellation = null;
          _error = AppLocalizations.of(context).youtubeSearchFailed('$error');
        });
      }
    }
  }

  Future<void> _importVideo(YoutubeVideo video) async {
    if (_importing) {
      return;
    }
    final cancellation = YoutubeCancellation();
    final l10n = AppLocalizations.of(context);
    setState(() {
      _importing = true;
      _error = null;
      _status = l10n.youtubeDownloading;
      _progress = 0;
      _cancellation = cancellation;
    });
    try {
      final result = await ref
          .read(youtubeServiceProvider)
          .importVideo(
            video: video,
            repository: ref.read(libraryRepositoryProvider),
            executable: _executable,
            cancellation: cancellation,
            onProgress: (progress) {
              if (!mounted) {
                return;
              }
              setState(() {
                _progress = progress.fraction;
                _status = _progressLabel(l10n, progress);
              });
            },
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _importing = false;
        _cancellation = null;
        _progress = 1;
        _status = null;
        _imported = result;
      });
    } on YoutubeCancelledException {
      if (mounted) {
        setState(() {
          _importing = false;
          _cancellation = null;
          _progress = null;
          _status = l10n.youtubeImportCancelled;
        });
      }
    } on YtDlpNotFound catch (error) {
      if (mounted) {
        setState(() {
          _importing = false;
          _cancellation = null;
          _progress = null;
          _status = null;
          _error = l10n.youtubeNotInstalledBody(error.message);
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _importing = false;
          _cancellation = null;
          _progress = null;
          _status = null;
          _error = l10n.youtubeImportFailed('$error');
        });
      }
    }
  }

  Future<void> _importUrl() async {
    final url = _url.text.trim();
    if (url.isEmpty || _importing || _searching) {
      return;
    }
    final cancellation = YoutubeCancellation();
    final l10n = AppLocalizations.of(context);
    setState(() {
      _importing = true;
      _error = null;
      _status = l10n.youtubeUrlLookup;
      _progress = null;
      _cancellation = cancellation;
    });
    try {
      final service = ref.read(youtubeServiceProvider);
      final video = await service.resolveUrl(
        url,
        executable: _executable,
        cancellation: cancellation,
      );
      if (!mounted) {
        return;
      }
      setState(() => _status = l10n.youtubeDownloading);
      final result = await service.importVideo(
        video: video,
        repository: ref.read(libraryRepositoryProvider),
        executable: _executable,
        cancellation: cancellation,
        onProgress: (progress) {
          if (!mounted) {
            return;
          }
          setState(() {
            _progress = progress.fraction;
            _status = _progressLabel(l10n, progress);
          });
        },
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _importing = false;
        _cancellation = null;
        _progress = 1;
        _status = null;
        _imported = result;
      });
    } on YoutubeCancelledException {
      if (mounted) {
        setState(() {
          _importing = false;
          _cancellation = null;
          _progress = null;
          _status = l10n.youtubeImportCancelled;
        });
      }
    } on YtDlpNotFound catch (error) {
      if (mounted) {
        setState(() {
          _importing = false;
          _cancellation = null;
          _progress = null;
          _status = null;
          _error = l10n.youtubeNotInstalledBody(error.message);
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _importing = false;
          _cancellation = null;
          _progress = null;
          _status = null;
          _error = '${l10n.youtubeInvalidUrlTitle}: $error';
        });
      }
    }
  }

  Future<void> _generateSubtitles(YoutubeImportResult result) async {
    if (_generatingSubtitles) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    setState(() => _generatingSubtitles = true);
    try {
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
                  unawaited(context.push('/settings?section=subtitles'));
                },
                child: Text(l10n.asrOpenSettings),
              ),
            ],
          ),
        );
        return;
      }
      final outcome = await showDialog<AsrOutcome<SubtitleTrack>>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AsrGenerationDialog<SubtitleTrack>(
          l10n: l10n,
          run: (cancellation, onProgress) => service.generateForEpisode(
            episodeId: result.episode.id,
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
      if (outcome.value != null) {
        final segments = outcome.value!.metadata['segments'];
        setState(() {
          _subtitlesGenerated = true;
          _status = l10n.asrDone(segments is int ? segments : 0);
        });
      } else if (outcome.cancelled) {
        setState(() => _status = l10n.asrCancelled);
      } else if (outcome.error != null) {
        setState(() => _error = l10n.asrFailed('${outcome.error}'));
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = l10n.asrFailed('$error'));
      }
    } finally {
      if (mounted) {
        setState(() => _generatingSubtitles = false);
      }
    }
  }

  static String _progressLabel(
    AppLocalizations l10n,
    YoutubeImportProgress progress,
  ) {
    final fraction = progress.fraction;
    if (fraction != null) {
      return l10n.youtubeDownloadPercent('${(fraction * 100).round()}');
    }
    return switch (progress.stage) {
      YoutubeImportStage.preparing => l10n.youtubeDownloading,
      YoutubeImportStage.downloading => l10n.youtubeDownloading,
      YoutubeImportStage.processing => l10n.youtubeProcessing,
      YoutubeImportStage.registering => l10n.youtubeRegistering,
      YoutubeImportStage.done => l10n.youtubeImportedTitle,
    };
  }

  void _close() {
    Navigator.of(context).pop(_imported);
  }

  void _reset() {
    setState(() {
      _imported = null;
      _error = null;
      _status = null;
      _progress = null;
      _subtitlesGenerated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.andillo;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880, maxHeight: 840),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.smart_display_outlined, color: colors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.youtubeImportTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: _importing ? null : _close,
                    tooltip: l10n.commonClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _binary,
                      decoration: InputDecoration(
                        labelText: l10n.youtubeBinaryPath,
                        hintText: l10n.youtubeBinaryHint,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _importing ? null : _pickBinary,
                    icon: const Icon(Icons.folder_open, size: 18),
                    label: Text(l10n.youtubeChooseBinary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _query,
                      enabled: !_searching && !_importing,
                      onSubmitted: (_) => _search(),
                      decoration: InputDecoration(
                        labelText: l10n.youtubeSearchTitle,
                        hintText: l10n.youtubeSearchHint,
                        border: const OutlineInputBorder(),
                        isDense: true,
                        prefixIcon: const Icon(Icons.search, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _searching || _importing ? null : _search,
                    icon: const Icon(Icons.search, size: 18),
                    label: Text(l10n.youtubeSearchAction),
                  ),
                ],
              ),
              CheckboxListTile(
                value: _japaneseOnly,
                onChanged: _searching || _importing
                    ? null
                    : (value) => setState(() => _japaneseOnly = value ?? true),
                title: Text(l10n.youtubeJapaneseOnly),
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
              if (_searching || _importing) ...[
                Row(
                  children: [
                    Expanded(child: LinearProgressIndicator(value: _progress)),
                    const SizedBox(width: 10),
                    Text(
                      _status ??
                          (_searching
                              ? l10n.youtubeSearching
                              : l10n.youtubeImporting),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _cancellation?.cancel(),
                      child: Text(l10n.commonCancel),
                    ),
                  ],
                ),
              ] else if (_status != null) ...[
                Text(
                  _status!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.coral,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: _imported != null
                    ? _SuccessView(
                        result: _imported!,
                        l10n: l10n,
                        generating: _generatingSubtitles,
                        generated: _subtitlesGenerated,
                        onGenerate: () => _generateSubtitles(_imported!),
                        onAnother: _reset,
                        onDone: _close,
                      )
                    : _resultsView(l10n, theme, colors),
              ),
              if (_imported == null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _url,
                        enabled: !_importing && !_searching,
                        onSubmitted: (_) => _importUrl(),
                        decoration: InputDecoration(
                          labelText: l10n.youtubePasteUrl,
                          hintText: l10n.youtubeUrlHint,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _importing || _searching ? null : _importUrl,
                      icon: const Icon(Icons.link, size: 18),
                      label: Text(l10n.youtubeImportUrl),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultsView(
    AppLocalizations l10n,
    ThemeData theme,
    AndilloColors colors,
  ) {
    if (_searching) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 10),
            Text(l10n.youtubeSearching),
          ],
        ),
      );
    }
    if (_results.isEmpty) {
      return Center(
        child: Text(
          _searched
              ? (_japaneseOnly
                    ? l10n.youtubeNoJapaneseResults
                    : l10n.youtubeNoResults)
              : l10n.youtubeSearchHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.textFaint),
        ),
      );
    }
    return ListView.separated(
      itemCount: _results.length,
      separatorBuilder: (context, index) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final video = _results[index];
        return _ResultTile(
          video: video,
          l10n: l10n,
          importing: _importing,
          onImport: () => _importVideo(video),
        );
      },
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.video,
    required this.l10n,
    required this.importing,
    required this.onImport,
  });

  final YoutubeVideo video;
  final AppLocalizations l10n;
  final bool importing;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: _Thumbnail(url: video.thumbnailUrl),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      video.channel ?? l10n.youtubeUnknownChannel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    if (video.duration != null)
                      Text(
                        _duration(video.duration!),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.textFaint,
                        ),
                      ),
                    if (video.isJapanese)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.youtubeJapaneseBadge,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: importing ? null : onImport,
            child: Text(l10n.youtubeImport),
          ),
        ],
      ),
    );
  }

  static String _duration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    final two = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:$two';
    }
    return '$minutes:$two';
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final fallback = Container(
      width: 128,
      height: 72,
      color: colors.surfaceAlt,
      child: Icon(Icons.smart_display_outlined, color: colors.textFaint),
    );
    final value = url;
    if (value == null || value.trim().isEmpty) {
      return fallback;
    }
    return Image.network(
      value,
      width: 128,
      height: 72,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => fallback,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return SizedBox(
          width: 128,
          height: 72,
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                value: progress.expectedTotalBytes == null
                    ? null
                    : progress.cumulativeBytesLoaded /
                          progress.expectedTotalBytes!,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({
    required this.result,
    required this.l10n,
    required this.generating,
    required this.generated,
    required this.onGenerate,
    required this.onAnother,
    required this.onDone,
  });

  final YoutubeImportResult result;
  final AppLocalizations l10n;
  final bool generating;
  final bool generated;
  final VoidCallback onGenerate;
  final VoidCallback onAnother;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.check_circle_outline, color: colors.primary, size: 48),
          const SizedBox(height: 8),
          Text(
            l10n.youtubeImportedTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.youtubeImportedBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AndilloRadii.md),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.show.title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  result.episode.title ?? result.episode.videoPath,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (result.captionsImported)
            Text(
              l10n.youtubeCaptionsImported,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.primary,
              ),
            )
          else ...[
            Text(
              l10n.youtubeCaptionsMissing,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: generating || generated ? null : onGenerate,
                icon: generating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.subtitles, size: 18),
                label: Text(l10n.youtubeGenerateSubtitles),
              ),
            ),
            if (generated)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.youtubeSubtitlesReady,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onAnother,
                child: Text(l10n.youtubeImportAnother),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: onDone, child: Text(l10n.youtubeDone)),
            ],
          ),
        ],
      ),
    );
  }
}
