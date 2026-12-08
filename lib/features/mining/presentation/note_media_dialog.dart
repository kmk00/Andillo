import 'dart:async';
import 'dart:convert';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/database/app_database.dart';
import 'package:andillo/core/media/media_job_service.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_repository.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class NoteMediaDialog extends ConsumerStatefulWidget {
  const NoteMediaDialog({required this.note, required this.summary, super.key});

  final NoteRow note;
  final NoteSummary summary;

  @override
  ConsumerState<NoteMediaDialog> createState() => _NoteMediaDialogState();
}

class _NoteMediaDialogState extends ConsumerState<NoteMediaDialog> {
  Map<String, MediaAsset> _media = const {};
  List<MediaJob> _jobs = const [];
  Timer? _poll;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_refresh());
      _poll = Timer.periodic(
        const Duration(milliseconds: 800),
        (_) => unawaited(_refresh()),
      );
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final media = await ref
        .read(mediaRepositoryProvider)
        .mediaForNote(widget.note.id);
    final jobs = await ref
        .read(mediaJobServiceProvider)
        .getJobs(noteId: widget.note.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _media = media;
      _jobs = jobs;
    });
  }

  Map<String, dynamic> get _mediaConfig {
    try {
      final decoded = jsonDecode(widget.note.cardConfigJson);
      if (decoded is Map) {
        final media = decoded['media'];
        if (media is Map) {
          return Map<String, dynamic>.from(media);
        }
      }
    } on FormatException {
      // Ignore malformed config.
    }
    return const {};
  }

  Future<void> _regenerate() async {
    final config = _mediaConfig;
    final sourcePath = config['sourcePath'];
    final endMs = config['sourceEndMs'];
    final startMs = widget.note.sourceTimestampMs;
    if (sourcePath is! String ||
        sourcePath.isEmpty ||
        startMs == null ||
        endMs is! int) {
      return;
    }
    setState(() => _busy = true);
    final jobs = ref.read(mediaJobServiceProvider);
    await jobs.enqueueNote(
      noteId: widget.note.id,
      payload: MediaJobPayload(
        sourcePath: sourcePath,
        startMs: startMs,
        endMs: endMs,
        role: 'sentence_audio',
        audioTrack: config['audioTrack'] is int
            ? config['audioTrack'] as int
            : 0,
        paddingMs: config['paddingMs'] is int
            ? config['paddingMs'] as int
            : 150,
        videoHeight: config['videoHeight'] is int
            ? config['videoHeight'] as int
            : 540,
      ),
      includeVideo: config['video'] as bool? ?? true,
    );
    await _refresh();
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _deleteRole(String role) async {
    setState(() => _busy = true);
    final repository = ref.read(mediaRepositoryProvider);
    await repository.unlink(widget.note.id, role: role);
    await repository.collectGarbage(
      minimumAge: Duration.zero,
      store: ref.read(mediaStoreProvider),
    );
    await _refresh();
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final store = ref.read(mediaStoreProvider);
    final latestByKind = <MediaKind, MediaJob>{};
    for (final job in _jobs) {
      latestByKind.putIfAbsent(job.kind, () => job);
    }

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.note.expression}'
                      '${widget.note.reading == null ? '' : '  ${widget.note.reading}'}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFamily: 'NotoSansJP',
                        color: colors.primarySoft,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.dictionaryClose,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text(
                widget.note.sentence,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFamily: 'NotoSansJP',
                ),
              ),
              if (widget.summary.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final tag in widget.summary.tags)
                      Chip(
                        label: Text(tag),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
              const Divider(height: 24),
              Text(l10n.noteMedia, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Flexible(
                child: _media.isEmpty && _jobs.isEmpty
                    ? Center(
                        child: Text(
                          l10n.noteMediaEmpty,
                          style: TextStyle(color: colors.textMuted),
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          for (final role in const [
                            'sentence_audio',
                            'image',
                            'video',
                          ])
                            _MediaRow(
                              role: role,
                              label: switch (role) {
                                'sentence_audio' => l10n.miningAudio,
                                'image' => l10n.miningImage,
                                _ => l10n.miningVideo,
                              },
                              asset: _media[role],
                              job:
                                  latestByKind[role == 'sentence_audio'
                                      ? MediaKind.audio
                                      : role == 'image'
                                      ? MediaKind.image
                                      : MediaKind.video],
                              store: store,
                              l10n: l10n,
                              busy: _busy,
                              onDelete: () => _deleteRole(role),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (_mediaConfig['sourcePath'] is! String)
                    Expanded(
                      child: Text(
                        l10n.mediaNoSource,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textFaint,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: _busy ? null : _regenerate,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(l10n.mediaRegenerate),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaRow extends StatelessWidget {
  const _MediaRow({
    required this.role,
    required this.label,
    required this.asset,
    required this.job,
    required this.store,
    required this.l10n,
    required this.busy,
    required this.onDelete,
  });

  final String role;
  final String label;
  final MediaAsset? asset;
  final MediaJob? job;
  final MediaStore store;
  final AppLocalizations l10n;
  final bool busy;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final file = asset == null ? null : store.fileFor(asset!);
    final exists = file?.existsSync() ?? false;
    final status = job?.status ?? MediaJobStatus.done;
    final statusLabel = switch (status) {
      MediaJobStatus.pending => l10n.mediaPending,
      MediaJobStatus.running => l10n.mediaRunning,
      MediaJobStatus.done => l10n.mediaDone,
      MediaJobStatus.error => l10n.mediaError,
      MediaJobStatus.cancelled => l10n.mediaCancelled,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surfaceAlt.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          if (role == 'image' && exists && file != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(AndilloRadii.sm),
              child: Image.file(
                file,
                width: 96,
                height: 54,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.broken_image_outlined, color: colors.textFaint),
              ),
            )
          else
            Icon(
              role == 'sentence_audio'
                  ? Icons.graphic_eq
                  : role == 'image'
                  ? Icons.image_outlined
                  : Icons.movie_outlined,
              color: status == MediaJobStatus.done
                  ? colors.primary
                  : colors.textMuted,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label · $statusLabel',
                  style: theme.textTheme.bodyMedium,
                ),
                if (asset != null)
                  Text(
                    exists
                        ? '${_formatBytes(asset!.bytes)}'
                              '${role == 'image' || asset!.durationMs == null ? '' : ' · ${(asset!.durationMs! / 1000).toStringAsFixed(1)}s'}'
                        : l10n.mediaMissing,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: exists ? colors.textFaint : colors.coral,
                    ),
                  ),
                if (job != null && job!.status == MediaJobStatus.running)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: LinearProgressIndicator(value: job!.progress),
                  ),
                if (job != null &&
                    job!.error != null &&
                    job!.status == MediaJobStatus.error)
                  Text(
                    job!.error!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.coral,
                    ),
                  ),
              ],
            ),
          ),
          if (asset != null)
            IconButton(
              tooltip: l10n.mediaDelete,
              onPressed: busy ? null : onDelete,
              icon: const Icon(Icons.delete_outline, size: 18),
              color: colors.coral,
            ),
        ],
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '$bytes B';
  }
}
