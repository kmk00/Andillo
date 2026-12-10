import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/dictionary/yomitan_importer.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  List<DictionarySource>? _sources;
  bool _loading = true;
  bool _importing = false;
  bool _cancelRequested = false;
  double _progress = 0;
  String _progressMessage = '';
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSources());
  }

  Future<void> _loadSources({bool refreshService = false}) async {
    if (refreshService) {
      final service = await ref.read(dictionaryServiceProvider.future);
      await service.refresh();
    }
    final repository = ref.read(dictionaryRepositoryProvider);
    final sources = await repository.getSources();
    if (!mounted) {
      return;
    }
    setState(() {
      _sources = sources;
      _loading = false;
    });
  }

  Future<void> _pickAndImport() async {
    const typeGroup = XTypeGroup(
      label: 'Yomitan dictionary',
      extensions: ['zip'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null || !mounted) {
      return;
    }
    await _import(file.path);
  }

  Future<void> _import(String path) async {
    setState(() {
      _importing = true;
      _cancelRequested = false;
      _progress = 0;
      _progressMessage = '';
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    try {
      final databasePath = ref.read(databaseFilePathProvider);
      final source = databasePath == null
          ? await YomitanImporter(ref.read(appDatabaseProvider)).importZip(
              File(path),
              onProgress: _onImportProgress,
              isCancelled: () => _cancelRequested,
            )
          : await YomitanImporter.importInBackground(
              databasePath: databasePath,
              zipPath: path,
              onProgress: _onImportProgress,
              isCancelled: () => _cancelRequested,
            );
      final service = await ref.read(dictionaryServiceProvider.future);
      await service.refresh();
      await _loadSources();
      if (!mounted) {
        return;
      }
      setState(() => _importing = false);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(l10n.dictionaryImportSuccess(source.name))),
      );
    } on DictionaryImportCancelled {
      await _loadSources(refreshService: true);
      if (mounted) {
        setState(() => _importing = false);
      }
    } on Object catch (error) {
      await _loadSources(refreshService: true);
      if (!mounted) {
        return;
      }
      setState(() {
        _importing = false;
        _error = '$error';
      });
    }
  }

  void _onImportProgress(double progress, String message) {
    if (!mounted) {
      return;
    }
    setState(() {
      _progress = progress;
      _progressMessage = message;
    });
  }

  Future<void> _toggleSource(
    DictionarySource source, {
    required bool enabled,
  }) async {
    await ref
        .read(dictionaryRepositoryProvider)
        .setEnabled(source.id, enabled: enabled);
    await _loadSources(refreshService: true);
  }

  Future<void> _moveSource(DictionarySource source, int delta) async {
    await ref
        .read(dictionaryRepositoryProvider)
        .moveSource(source.id, delta: delta);
    await _loadSources(refreshService: true);
  }

  Future<void> _deleteSource(DictionarySource source) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.dictionaryDeleteConfirmTitle),
        content: Text(l10n.dictionaryDeleteConfirmBody(source.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.dictionaryCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.dictionaryDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(dictionaryRepositoryProvider).deleteSource(source.id);
    await _loadSources(refreshService: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final sources = _sources ?? const <DictionarySource>[];
    final compactActions = MediaQuery.sizeOf(context).width < 760;

    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.dictionaryTitle),
        actions: [
          const HomeButton(),
          if (compactActions)
            IconButton(
              onPressed: _importing ? null : _pickAndImport,
              tooltip: l10n.dictionaryImport,
              icon: const Icon(Icons.file_upload_outlined),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: _importing ? null : _pickAndImport,
                icon: const Icon(Icons.file_upload_outlined, size: 18),
                label: Text(
                  _importing ? l10n.dictionaryImporting : l10n.dictionaryImport,
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    _ErrorBanner(
                      title: l10n.dictionaryImportFailed,
                      message: _error!,
                      onDismiss: () => setState(() => _error = null),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_importing) ...[
                    _ImportProgress(
                      progress: _progress,
                      message: _progressMessage,
                      l10n: l10n,
                      onCancel: () => setState(() => _cancelRequested = true),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _PreviewCard(
                    l10n: l10n,
                    query: _query,
                    onQuery: (value) {
                      setState(() => _query = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.dictionarySources,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${sources.length}',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: colors.textFaint),
                      ),
                      Text(
                        l10n.dictionaryImportHint,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.textFaint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (sources.isEmpty)
                    _EmptySources(l10n: l10n)
                  else
                    for (var index = 0; index < sources.length; index++) ...[
                      _SourceCard(
                        source: sources[index],
                        first: index == 0,
                        last: index == sources.length - 1,
                        l10n: l10n,
                        onEnabled: (enabled) =>
                            _toggleSource(sources[index], enabled: enabled),
                        onMoveUp: () => _moveSource(sources[index], -1),
                        onMoveDown: () => _moveSource(sources[index], 1),
                        onDelete: () => _deleteSource(sources[index]),
                      ),
                      if (index != sources.length - 1)
                        const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.l10n,
    required this.query,
    required this.onQuery,
  });

  final AppLocalizations l10n;
  final String query;
  final ValueChanged<String> onQuery;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    const sample = '昨日は友達と新しい映画を見ました。';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(AndilloRadii.xl),
        border: Border.all(color: colors.primary.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.08),
            blurRadius: 24,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(Icons.ads_click_outlined, color: colors.primary, size: 18),
              Text(
                l10n.dictionaryPreview,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.primary,
                ),
              ),
              Text(
                l10n.dictionaryKnownHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textFaint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DictionaryHoverText(
            text: sample,
            textAlign: TextAlign.center,
            onAddToDeck: (match) => _openComposer(context, match, sample),
            style: const TextStyle(
              fontFamily: 'NotoSansJP',
              fontSize: 26,
              height: 1.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: onQuery,
            style: const TextStyle(fontFamily: 'NotoSansJP', fontSize: 18),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, size: 20),
              hintText: l10n.dictionarySearchHint,
              labelText: l10n.dictionarySearch,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          if (query.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            _LookupResult(query: query.trim(), l10n: l10n),
          ],
        ],
      ),
    );
  }
}

class _LookupResult extends ConsumerStatefulWidget {
  const _LookupResult({required this.query, required this.l10n});

  final String query;
  final AppLocalizations l10n;

  @override
  ConsumerState<_LookupResult> createState() => _LookupResultState();
}

class _LookupResultState extends ConsumerState<_LookupResult> {
  Future<AnnotatedLine>? _future;
  DictionaryService? _service;

  @override
  void didUpdateWidget(covariant _LookupResult oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      _future = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(dictionaryServiceProvider).value;
    if (service == null) {
      return const SizedBox.shrink();
    }
    if (_service != service) {
      _service = service;
      _future = null;
    }
    _future ??= service.annotate(widget.query);
    return FutureBuilder<AnnotatedLine>(
      future: _future,
      builder: (context, snapshot) {
        final line = snapshot.data;
        if (line == null) {
          return const SizedBox(
            height: 28,
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final hasMatch = line.tokens.any((token) => token.match != null);
        if (!hasMatch) {
          return Text(
            widget.l10n.dictionaryResultsEmpty(widget.query),
            style: TextStyle(
              color: context.andillo.textMuted,
              fontStyle: FontStyle.italic,
            ),
          );
        }
        return DictionaryHoverText(
          text: widget.query,
          onAddToDeck: (match) => _openComposer(context, match, widget.query),
          style: const TextStyle(
            fontFamily: 'NotoSansJP',
            fontSize: 22,
            height: 1.5,
            color: Colors.white,
          ),
        );
      },
    );
  }
}

void _openComposer(
  BuildContext context,
  DictionaryMatch match,
  String sentence,
) {
  final definitions = [
    for (final entry in match.entries)
      MiningDefinition(
        source: entry.sourceName,
        expression: entry.expression,
        reading: entry.reading,
        definitions: [glossaryPlainText(entry.definitions)],
        glossaryJson: entry.glossaryJson,
        nodes: entry.definitions,
      ),
  ];
  unawaited(
    context.push(
      '/mining/compose',
      extra: MiningDraft(
        expression: match.matchedForm,
        reading: match.reading,
        sentence: sentence,
        definitions: definitions,
        origin: MiningOrigin.dictionary,
      ),
    ),
  );
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.source,
    required this.first,
    required this.last,
    required this.l10n,
    required this.onEnabled,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDelete,
  });

  final DictionarySource source;
  final bool first;
  final bool last;
  final AppLocalizations l10n;
  final ValueChanged<bool> onEnabled;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final imported = DateFormat.yMMMd(
      Localizations.localeOf(context).languageCode,
    ).format(source.importedAt);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(
          color: source.enabled
              ? colors.primary.withValues(alpha: 0.32)
              : colors.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AndilloRadii.md),
              border: Border.all(color: colors.primary.withValues(alpha: 0.24)),
            ),
            child: Icon(Icons.menu_book_outlined, color: colors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        source.name,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.text,
                        ),
                      ),
                    ),
                    if (source.revision != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        source.revision!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.textFaint,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  runSpacing: 2,
                  children: [
                    Text(
                      l10n.dictionaryTerms(source.termCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    Text(
                      l10n.dictionaryKanjiCount(source.kanjiCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    Text(
                      l10n.dictionaryImportedAt(imported),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textFaint,
                      ),
                    ),
                    Text(
                      l10n.dictionaryPriorityValue(source.priority),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textFaint,
                      ),
                    ),
                  ],
                ),
                if (source.description != null &&
                    source.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    source.description!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
                if (source.attribution != null &&
                    source.attribution!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    source.attribution!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textFaint,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.dictionaryPriorityUp,
                    onPressed: first ? null : onMoveUp,
                    icon: const Icon(Icons.arrow_upward, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: l10n.dictionaryPriorityDown,
                    onPressed: last ? null : onMoveDown,
                    icon: const Icon(Icons.arrow_downward, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: l10n.dictionaryDelete,
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    color: colors.coral,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.dictionaryEnabled,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Switch(value: source.enabled, onChanged: onEnabled),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImportProgress extends StatelessWidget {
  const _ImportProgress({
    required this.progress,
    required this.message,
    required this.l10n,
    required this.onCancel,
  });

  final double progress;
  final String message;
  final AppLocalizations l10n;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Text(l10n.dictionaryImportProgress),
              const Spacer(),
              if (message.isNotEmpty)
                Text(
                  message,
                  style: TextStyle(color: colors.textFaint, fontSize: 12),
                ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onCancel,
                child: Text(l10n.dictionaryCancel),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: progress.clamp(0, 1)),
        ],
      ),
    );
  }
}

class _EmptySources extends StatelessWidget {
  const _EmptySources({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.library_books_outlined, size: 44, color: colors.primary),
          const SizedBox(height: 10),
          Text(l10n.dictionaryNoSources, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            l10n.dictionaryNoSourcesBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.title,
    required this.message,
    required this.onDismiss,
  });

  final String title;
  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      decoration: BoxDecoration(
        color: colors.coral.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(color: colors.coral.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.coral),
          const SizedBox(width: 10),
          Expanded(child: Text('$title: $message')),
          IconButton(
            tooltip: AppLocalizations.of(context).dictionaryClose,
            onPressed: onDismiss,
            icon: const Icon(Icons.close),
            color: colors.textMuted,
          ),
        ],
      ),
    );
  }
}
