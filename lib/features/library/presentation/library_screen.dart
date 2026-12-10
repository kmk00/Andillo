import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/library/data/library_import.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/data/youtube_service.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/add_show_dialog.dart';
import 'package:andillo/features/library/presentation/import_folder_dialog.dart';
import 'package:andillo/features/library/presentation/show_cover.dart';
import 'package:andillo/features/library/presentation/youtube_import_dialog.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _LibraryFilter { all, watching, finished, notStarted }

enum _LibrarySort { recent, title, year, progress }

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  static const tileTextKey = ValueKey<String>('library-show-tile-text');

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _search = TextEditingController();
  List<LibraryShowSummary> _summaries = const [];
  var _loading = true;
  _LibraryFilter _filter = _LibraryFilter.all;
  _LibrarySort _sort = _LibrarySort.recent;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final summaries = await ref.read(libraryRepositoryProvider).getSummaries();
    if (mounted) {
      setState(() {
        _summaries = summaries;
        _loading = false;
      });
    }
  }

  Future<void> _openShow(String id) async {
    await context.push('/library/$id');
    if (mounted) {
      await _load();
    }
  }

  Future<void> _addShow() async {
    final show = await showDialog<Show>(
      context: context,
      builder: (context) => const AddShowDialog(),
    );
    if (show != null) {
      await _load();
      if (mounted) {
        unawaited(context.push('/library/${show.id}'));
      }
    }
  }

  Future<void> _importFolder() async {
    final result = await showDialog<ImportResult>(
      context: context,
      builder: (context) => const ImportFolderDialog(),
    );
    if (result != null) {
      await _load();
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.libraryImportDone}: '
              '${l10n.libraryImportShows} ${result.showsCreated}, '
              '${l10n.libraryImportEpisodes} ${result.episodesImported}, '
              '${l10n.libraryImportSubtitles} ${result.subtitlesLinked}'
              '${result.skipped == 0 ? '' : ', ${l10n.libraryImportSkipped} ${result.skipped}'}',
            ),
          ),
        );
      }
    }
  }

  Future<void> _importYoutube() async {
    final result = await showDialog<YoutubeImportResult>(
      context: context,
      builder: (context) => const YoutubeImportDialog(),
    );
    if (result != null) {
      await _load();
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.youtubeImportedTitle} · ${result.show.title}',
            ),
          ),
        );
      }
    }
  }

  List<LibraryShowSummary> get _visible {
    final query = _search.text.trim().toLowerCase();
    final filtered =
        _summaries.where((summary) {
          final show = summary.show;
          if (query.isNotEmpty &&
              !show.title.toLowerCase().contains(query) &&
              !(show.titleRomaji?.toLowerCase().contains(query) ?? false) &&
              !(show.titleNative?.toLowerCase().contains(query) ?? false)) {
            return false;
          }
          return switch (_filter) {
            _LibraryFilter.all => true,
            _LibraryFilter.watching =>
              summary.progress > 0 && summary.progress < 1,
            _LibraryFilter.finished => summary.progress >= 1,
            _LibraryFilter.notStarted => summary.progress <= 0,
          };
        }).toList()..sort((a, b) {
          return switch (_sort) {
            _LibrarySort.recent => b.show.updatedAt.compareTo(a.show.updatedAt),
            _LibrarySort.title => a.show.title.toLowerCase().compareTo(
              b.show.title.toLowerCase(),
            ),
            _LibrarySort.year => (b.show.seasonYear ?? 0).compareTo(
              a.show.seasonYear ?? 0,
            ),
            _LibrarySort.progress => b.progress.compareTo(a.progress),
          };
        });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final visible = _visible;
    final compactActions = MediaQuery.sizeOf(context).width < 1000;

    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.navLibrary),
        actions: [
          const HomeButton(),
          if (compactActions) ...[
            IconButton(
              onPressed: _importYoutube,
              tooltip: l10n.youtubeSearchTitle,
              icon: const Icon(Icons.smart_display_outlined),
            ),
            IconButton(
              onPressed: _importFolder,
              tooltip: l10n.libraryImportFolder,
              icon: const Icon(Icons.folder_open_outlined),
            ),
            IconButton(
              onPressed: _addShow,
              tooltip: l10n.libraryAddShow,
              icon: const Icon(Icons.add),
            ),
            const SizedBox(width: 8),
          ] else ...[
            TextButton.icon(
              onPressed: _importYoutube,
              icon: const Icon(Icons.smart_display_outlined, size: 18),
              label: Text(l10n.youtubeSearchTitle),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: _importFolder,
              icon: const Icon(Icons.folder_open_outlined, size: 18),
              label: Text(l10n.libraryImportFolder),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: _addShow,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.libraryAddShow),
              ),
            ),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final searchField = TextField(
                              controller: _search,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search, size: 20),
                                hintText: l10n.librarySearch,
                                border: const OutlineInputBorder(),
                                isDense: true,
                              ),
                            );
                            final filterMenu = DropdownButton<_LibraryFilter>(
                              value: _filter,
                              items: [
                                DropdownMenuItem(
                                  value: _LibraryFilter.all,
                                  child: Text(l10n.libraryAll),
                                ),
                                DropdownMenuItem(
                                  value: _LibraryFilter.watching,
                                  child: Text(l10n.libraryWatching),
                                ),
                                DropdownMenuItem(
                                  value: _LibraryFilter.finished,
                                  child: Text(l10n.libraryFinished),
                                ),
                                DropdownMenuItem(
                                  value: _LibraryFilter.notStarted,
                                  child: Text(l10n.libraryNotStarted),
                                ),
                              ],
                              onChanged: (value) => setState(
                                () => _filter = value ?? _LibraryFilter.all,
                              ),
                            );
                            final sortMenu = DropdownButton<_LibrarySort>(
                              value: _sort,
                              items: [
                                DropdownMenuItem(
                                  value: _LibrarySort.recent,
                                  child: Text(l10n.librarySort),
                                ),
                                DropdownMenuItem(
                                  value: _LibrarySort.title,
                                  child: Text(l10n.libraryEditTitle),
                                ),
                                DropdownMenuItem(
                                  value: _LibrarySort.year,
                                  child: Text(l10n.libraryYear),
                                ),
                                DropdownMenuItem(
                                  value: _LibrarySort.progress,
                                  child: Text(l10n.libraryContinue),
                                ),
                              ],
                              onChanged: (value) => setState(
                                () => _sort = value ?? _LibrarySort.recent,
                              ),
                            );
                            if (constraints.maxWidth < 720) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  searchField,
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 6,
                                    children: [filterMenu, sortMenu],
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: searchField),
                                const SizedBox(width: 10),
                                filterMenu,
                                const SizedBox(width: 10),
                                sortMenu,
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        if (visible.isEmpty)
                          _EmptyLibrary(
                            title: _summaries.isEmpty
                                ? l10n.libraryNoShows
                                : l10n.libraryNoResults,
                            body: _summaries.isEmpty
                                ? l10n.libraryNoShowsBody
                                : null,
                            onAdd: _addShow,
                            onImport: _importFolder,
                            onYoutube: _importYoutube,
                            l10n: l10n,
                          )
                        else
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = (constraints.maxWidth / 210)
                                  .floor()
                                  .clamp(1, 8);
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: visible.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      mainAxisSpacing: 14,
                                      crossAxisSpacing: 14,
                                      childAspectRatio: 0.62,
                                    ),
                                itemBuilder: (context, index) {
                                  final summary = visible[index];
                                  return _ShowTile(
                                    summary: summary,
                                    onTap: () => _openShow(summary.show.id),
                                  );
                                },
                              );
                            },
                          ),
                        if (theme.textTheme.bodySmall != null)
                          const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ShowTile extends StatelessWidget {
  const _ShowTile({required this.summary, required this.onTap});

  final LibraryShowSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AndilloRadii.md);
    return Semantics(
      button: true,
      label: summary.show.title,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ShowCover(show: summary.show),
                    if (summary.progress > 0)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(AndilloRadii.md),
                            bottomRight: Radius.circular(AndilloRadii.md),
                          ),
                          child: LinearProgressIndicator(
                            value: summary.progress,
                            minHeight: 5,
                            backgroundColor: Colors.black45,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                key: LibraryScreen.tileTextKey,
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.show.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.text,
                      ),
                    ),
                    Text(
                      '${summary.watchedCount}/${summary.episodeCount} · '
                      '${summary.show.seasonYear ?? ''}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.textFaint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({
    required this.title,
    required this.onAdd,
    required this.onImport,
    required this.onYoutube,
    required this.l10n,
    this.body,
  });

  final String title;
  final String? body;
  final VoidCallback onAdd;
  final VoidCallback onImport;
  final VoidCallback onYoutube;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(34),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.video_library_outlined, size: 52, color: colors.primary),
          const SizedBox(height: 12),
          Text(title, style: theme.textTheme.titleLarge),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(l10n.libraryAddShow),
              ),
              OutlinedButton.icon(
                onPressed: onImport,
                icon: const Icon(Icons.folder_open),
                label: Text(l10n.libraryImportFolder),
              ),
              OutlinedButton.icon(
                onPressed: onYoutube,
                icon: const Icon(Icons.smart_display_outlined),
                label: Text(l10n.youtubeSearchTitle),
              ),
              if (body != null)
                TextButton.icon(
                  onPressed: () => context.push('/onboarding'),
                  icon: const Icon(Icons.rocket_launch_outlined),
                  label: Text(l10n.librarySetupAction),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
