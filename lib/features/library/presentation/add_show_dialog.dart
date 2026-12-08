import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/anilist_models.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class AddShowDialog extends ConsumerStatefulWidget {
  const AddShowDialog({super.key});

  @override
  ConsumerState<AddShowDialog> createState() => _AddShowDialogState();
}

class _AddShowDialogState extends ConsumerState<AddShowDialog> {
  final _search = TextEditingController();
  final _manualTitle = TextEditingController();
  final _manualNative = TextEditingController();
  final _manualRomaji = TextEditingController();
  final _manualYear = TextEditingController();
  final _manualEpisodes = TextEditingController();
  var _tab = 0;
  var _loading = false;
  String? _error;
  List<AniListMedia> _results = const [];

  @override
  void dispose() {
    _search.dispose();
    _manualTitle.dispose();
    _manualNative.dispose();
    _manualRomaji.dispose();
    _manualYear.dispose();
    _manualEpisodes.dispose();
    super.dispose();
  }

  Future<void> _searchAniList() async {
    final query = _search.text.trim();
    if (query.isEmpty) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await ref.read(anilistClientProvider).search(query);
      if (mounted) {
        setState(() {
          _results = results;
          _loading = false;
        });
      }
    } on AniListFailure catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _error = '$error';
          _loading = false;
        });
      }
    }
  }

  Future<void> _pick(AniListMedia media) async {
    setState(() => _loading = true);
    final existing = await ref
        .read(libraryRepositoryProvider)
        .findShowByAniListId(media.id);
    if (existing != null) {
      if (mounted) {
        Navigator.of(context).pop(existing);
      }
      return;
    }
    final cover = await ref
        .read(coverCacheProvider)
        .cache(media.id, media.coverUrl ?? '');
    final now = DateTime.now();
    final show = Show(
      id: const Uuid().v4(),
      title: media.title,
      titleRomaji: media.romaji,
      titleNative: media.native,
      anilistId: media.id,
      coverPath: cover,
      description: media.description,
      genres: media.genres,
      totalEpisodes: media.episodes,
      seasonYear: media.seasonYear,
      format: media.format,
      status: media.status,
      metadata: {
        'anilist': {
          'id': media.id,
          'banner': media.bannerUrl,
          'cover': media.coverUrl,
        },
      },
      createdAt: now,
      updatedAt: now,
    );
    await ref.read(libraryRepositoryProvider).upsertShow(show);
    if (mounted) {
      Navigator.of(context).pop(show);
    }
  }

  Future<void> _saveManual() async {
    final title = _manualTitle.text.trim();
    if (title.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).miningRequired);
      return;
    }
    final now = DateTime.now();
    final show = Show(
      id: const Uuid().v4(),
      title: title,
      titleNative: _manualNative.text.trim().isEmpty
          ? null
          : _manualNative.text.trim(),
      titleRomaji: _manualRomaji.text.trim().isEmpty
          ? null
          : _manualRomaji.text.trim(),
      totalEpisodes: int.tryParse(_manualEpisodes.text.trim()),
      seasonYear: int.tryParse(_manualYear.text.trim()),
      createdAt: now,
      updatedAt: now,
    );
    await ref.read(libraryRepositoryProvider).upsertShow(show);
    if (mounted) {
      Navigator.of(context).pop(show);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.libraryAddShow, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(
                    value: 0,
                    icon: const Icon(Icons.travel_explore, size: 18),
                    label: Text(l10n.librarySearchAniList),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: const Icon(Icons.edit_note, size: 18),
                    label: Text(l10n.libraryManual),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (value) =>
                    setState(() => _tab = value.first),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _tab == 0
                    ? _buildSearch(l10n, colors)
                    : _buildManual(l10n),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: colors.coral)),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                  if (_tab == 1) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _loading ? null : _saveManual,
                      child: Text(l10n.libraryAdd),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearch(AppLocalizations l10n, AndilloColors colors) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _search,
                onSubmitted: (_) => _searchAniList(),
                decoration: InputDecoration(
                  hintText: l10n.librarySearchHint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: _loading ? null : _searchAniList,
              icon: const Icon(Icons.search, size: 18),
              label: Text(l10n.librarySearchAniList),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _results.isEmpty
              ? Center(
                  child: Text(
                    l10n.libraryNoResults,
                    style: TextStyle(color: colors.textMuted),
                  ),
                )
              : ListView.separated(
                  itemCount: _results.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final media = _results[index];
                    return _MediaResult(
                      media: media,
                      onTap: () => _pick(media),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildManual(AppLocalizations l10n) {
    return ListView(
      children: [
        TextField(
          controller: _manualTitle,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.libraryEditTitle,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _manualNative,
                decoration: InputDecoration(
                  labelText: l10n.libraryEditNative,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _manualRomaji,
                decoration: InputDecoration(
                  labelText: l10n.libraryEditRomaji,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _manualYear,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.libraryEditYear,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _manualEpisodes,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.libraryEditEpisodes,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MediaResult extends StatelessWidget {
  const _MediaResult({required this.media, required this.onTap});

  final AniListMedia media;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AndilloRadii.md),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AndilloRadii.sm),
                child: SizedBox(
                  width: 54,
                  height: 76,
                  child: media.coverUrl == null
                      ? ColoredBox(color: colors.surfaceAlt)
                      : Image.network(
                          media.coverUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              ColoredBox(color: colors.surfaceAlt),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(media.title, style: theme.textTheme.titleSmall),
                    Text(
                      media.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    if (media.description?.isNotEmpty ?? false)
                      Text(
                        media.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textFaint,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
