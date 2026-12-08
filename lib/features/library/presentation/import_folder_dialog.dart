import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/library/data/episode_thumbnail_service.dart';
import 'package:andillo/features/library/data/library_import.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ImportFolderDialog extends ConsumerStatefulWidget {
  const ImportFolderDialog({super.key});

  @override
  ConsumerState<ImportFolderDialog> createState() => _ImportFolderDialogState();
}

class _ImportFolderDialogState extends ConsumerState<ImportFolderDialog> {
  LibraryScanResult? _scan;
  final _selected = <String>{};
  var _scanning = false;
  var _importing = false;
  String? _error;
  String? _folder;

  Future<void> _pickFolder() async {
    final path = await getDirectoryPath();
    if (path == null || !mounted) {
      return;
    }
    setState(() {
      _folder = path;
      _scanning = true;
      _error = null;
      _selected.clear();
    });
    try {
      final scan = await const LibraryScanner().scan(Directory(path));
      if (!mounted) {
        return;
      }
      setState(() {
        _scan = scan;
        _scanning = false;
        _selected.addAll(scan.groups.map((group) => group.showName));
        if (scan.errors.isNotEmpty) {
          _error = scan.errors.join('\n');
        }
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _scanning = false;
          _error = '$error';
        });
      }
    }
  }

  Future<void> _import() async {
    final scan = _scan;
    if (scan == null) {
      return;
    }
    setState(() => _importing = true);
    final service = LibraryImportService(ref.read(libraryRepositoryProvider));
    var shows = 0;
    var episodes = 0;
    var subtitles = 0;
    var skipped = 0;
    try {
      EpisodeThumbnailService? thumbnails;
      try {
        thumbnails = ref.read(episodeThumbnailServiceProvider);
      } on Object {
        thumbnails = null;
      }
      final repository = ref.read(libraryRepositoryProvider);
      for (final group in scan.groups) {
        if (!_selected.contains(group.showName)) {
          continue;
        }
        final result = await service.importGroup(group);
        shows += result.showsCreated;
        episodes += result.episodesImported;
        subtitles += result.subtitlesLinked;
        skipped += result.skipped;
        if (thumbnails != null) {
          for (final episode in result.episodes) {
            final path = await thumbnails.generate(
              episodeId: episode.id,
              videoPath: episode.videoPath,
              duration: episode.duration,
            );
            if (path != null) {
              await repository.updateEpisodeThumbnail(episode.id, path);
            }
          }
        }
      }
      if (mounted) {
        Navigator.of(context).pop(
          ImportResult(
            showsCreated: shows,
            episodesImported: episodes,
            subtitlesLinked: subtitles,
            skipped: skipped,
          ),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _importing = false;
          _error = '$error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final scan = _scan;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.libraryImportFolderTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                _folder ?? l10n.librarySelectFolder,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: _scanning || _importing ? null : _pickFolder,
                    icon: const Icon(Icons.folder_open, size: 18),
                    label: Text(l10n.librarySelectFolder),
                  ),
                  const SizedBox(width: 10),
                  if (_scanning) ...[
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(l10n.libraryScanning),
                  ] else if (scan != null)
                    Text(
                      '${l10n.libraryImportShows}: ${scan.groups.length} · '
                      '${l10n.libraryImportEpisodes}: '
                      '${scan.groups.fold<int>(0, (sum, group) => sum + group.episodes.length)}',
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: scan == null
                    ? Center(
                        child: Text(
                          l10n.libraryImportPreview,
                          style: TextStyle(color: colors.textFaint),
                        ),
                      )
                    : ListView.separated(
                        itemCount: scan.groups.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final group = scan.groups[index];
                          final selected = _selected.contains(group.showName);
                          final subtitles = group.episodes.fold<int>(
                            0,
                            (sum, episode) => sum + episode.subtitles.length,
                          );
                          return CheckboxListTile(
                            value: selected,
                            onChanged: _importing
                                ? null
                                : (checked) => setState(() {
                                    if (checked ?? false) {
                                      _selected.add(group.showName);
                                    } else {
                                      _selected.remove(group.showName);
                                    }
                                  }),
                            title: Text(group.showName),
                            subtitle: Text(
                              '${l10n.libraryImportEpisodes}: ${group.episodes.length} · '
                              '${l10n.libraryImportSubtitles}: $subtitles',
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                          );
                        },
                      ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.coral),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _importing
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: scan == null || _selected.isEmpty || _importing
                        ? null
                        : _import,
                    child: _importing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.libraryImport),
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
