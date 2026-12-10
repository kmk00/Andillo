import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/jlpt/data/jlpt_stats_service.dart';
import 'package:andillo/features/jlpt/domain/jlpt_exam_models.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:andillo/features/jlpt/presentation/jlpt_exam_screen.dart';
import 'package:andillo/features/jlpt/presentation/jlpt_exam_setup_dialog.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class JlptScreen extends ConsumerStatefulWidget {
  const JlptScreen({required this.showId, this.initialEpisodeId, super.key});

  final String showId;
  final String? initialEpisodeId;

  @override
  ConsumerState<JlptScreen> createState() => _JlptScreenState();
}

class _JlptScreenState extends ConsumerState<JlptScreen> {
  Show? _show;
  List<Episode> _episodes = const [];
  JlptScopeType _scope = JlptScopeType.show;
  String? _episodeId;
  JlptScopeStats? _stats;
  List<JlptWordStats> _words = const [];
  var _loading = true;
  var _refreshing = false;
  var _noSubtitles = false;
  String? _error;
  int _progressDone = 0;
  int _progressTotal = 0;
  String _progressLabel = '';

  _LevelFilter _levelFilter = _LevelFilter.all;
  bool? _knownFilter;
  final _search = TextEditingController();
  var _query = '';

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      setState(() => _query = _search.text.trim().toLowerCase());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final library = ref.read(libraryRepositoryProvider);
    final show = await library.getShow(widget.showId);
    final episodes = show == null
        ? const <Episode>[]
        : await library.getEpisodes(show.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _show = show;
      _episodes = episodes;
      if (widget.initialEpisodeId != null &&
          episodes.any((episode) => episode.id == widget.initialEpisodeId)) {
        _scope = JlptScopeType.episode;
        _episodeId = widget.initialEpisodeId;
      } else if (episodes.isNotEmpty) {
        _episodeId = episodes.first.id;
      }
    });
    await _analyze();
  }

  Future<void> _analyze({bool refresh = false}) async {
    setState(() {
      _loading = !refresh;
      _refreshing = refresh;
      _error = null;
      _noSubtitles = false;
      _progressDone = 0;
      _progressTotal = 0;
      _progressLabel = '';
    });
    try {
      final service = await ref.read(jlptStatsServiceProvider.future);
      final stats = _scope == JlptScopeType.show
          ? await service.analyzeShow(
              widget.showId,
              refresh: refresh,
              onProgress: _onProgress,
            )
          : await service.analyzeEpisode(
              _episodeId!,
              refresh: refresh,
              onProgress: _onProgress,
            );
      final words = await service.loadWords(
        scopeType: _scope,
        scopeId: _scope == JlptScopeType.show ? widget.showId : _episodeId!,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _stats = stats;
        _words = words;
        _loading = false;
        _refreshing = false;
      });
    } on JlptNoSubtitlesException {
      if (mounted) {
        setState(() {
          _noSubtitles = true;
          _loading = false;
          _refreshing = false;
          _stats = null;
          _words = const [];
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _error = '$error';
          _loading = false;
          _refreshing = false;
        });
      }
    }
  }

  void _onProgress(int done, int total, String label) {
    if (!mounted) {
      return;
    }
    setState(() {
      _progressDone = done;
      _progressTotal = total;
      _progressLabel = label;
    });
  }

  void _changeScope(JlptScopeType scope) {
    if (_scope == scope) {
      return;
    }
    setState(() {
      _scope = scope;
      _stats = null;
      _words = const [];
    });
    unawaited(_analyze());
  }

  Future<void> _selectEpisode(String? id) async {
    if (id == null || id == _episodeId) {
      return;
    }
    setState(() {
      _episodeId = id;
      _stats = null;
      _words = const [];
    });
    await _analyze();
  }

  Future<void> _startExam() async {
    final stats = _stats;
    final rounded = stats == null ? 3 : stats.difficultyScore.round();
    final clamped = rounded < 1 ? 1 : (rounded > 5 ? 5 : rounded);
    final level = JlptLevel.fromDifficulty(clamped) ?? JlptLevel.n3;
    final scopeId = _scope == JlptScopeType.show ? widget.showId : _episodeId;
    if (scopeId == null) {
      return;
    }
    final config = await showDialog<JlptExamConfig>(
      context: context,
      builder: (context) => JlptExamSetupDialog(
        scopeType: _scope,
        scopeId: scopeId,
        initialLevel: level,
      ),
    );
    if (config == null || !mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => JlptExamScreen(config: config),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final words = _filteredWords;
    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.jlptTitle),
        actions: [
          IconButton(
            onPressed: _loading || _refreshing
                ? null
                : () => _analyze(refresh: true),
            tooltip: l10n.jlptRefresh,
            icon: const Icon(Icons.refresh),
          ),
          const HomeButton(),
        ],
      ),
      body: _loading
          ? _loadingView(l10n, colors, theme)
          : _error != null
          ? _messageView(l10n.jlptErrorTitle, _error!, l10n, colors, theme)
          : _noSubtitles
          ? _messageView(
              l10n.jlptNoSubtitlesTitle,
              l10n.jlptNoSubtitlesBody,
              l10n,
              colors,
              theme,
              script: _scope == JlptScopeType.episode && _episodeId != null,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(22),
              itemCount: 1 + words.length,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      child: _header(l10n, colors, theme),
                    ),
                  );
                }
                final word = words[index - 1];
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1040),
                    child: _wordTile(word, l10n, colors, theme),
                  ),
                );
              },
            ),
    );
  }

  Widget _loadingView(
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    final progress = _progressTotal == 0
        ? null
        : _progressDone / _progressTotal;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.school_outlined, size: 48, color: colors.primary),
              const SizedBox(height: 12),
              Text(l10n.jlptAnalyzingTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                _progressLabel.isEmpty
                    ? l10n.jlptAnalyzingPreparing
                    : l10n.jlptAnalyzing(_progressLabel),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(value: progress, minHeight: 6),
              if (_progressTotal > 0) ...[
                const SizedBox(height: 6),
                Text(
                  '$_progressDone / $_progressTotal',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textFaint,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _messageView(
    String title,
    String body,
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme, {
    bool script = false,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.subtitles_off, size: 48, color: colors.primary),
              const SizedBox(height: 12),
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: () => _analyze(refresh: true),
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.jlptRefresh),
                  ),
                  if (script)
                    OutlinedButton.icon(
                      onPressed: () => context.push(
                        '/library/${widget.showId}/episode/$_episodeId/script',
                      ),
                      icon: const Icon(Icons.article_outlined),
                      label: Text(l10n.libraryScript),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(AppLocalizations l10n, AndilloColors colors, ThemeData theme) {
    final stats = _stats;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _show?.title ?? '',
                    style: theme.textTheme.headlineSmall,
                  ),
                  Text(
                    l10n.jlptSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<JlptScopeType>(
              segments: [
                ButtonSegment(
                  value: JlptScopeType.show,
                  label: Text(l10n.jlptShow),
                  icon: const Icon(Icons.tv_outlined),
                ),
                ButtonSegment(
                  value: JlptScopeType.episode,
                  label: Text(l10n.jlptEpisode),
                  icon: const Icon(Icons.movie_outlined),
                  enabled: _episodes.isNotEmpty,
                ),
              ],
              selected: {_scope},
              onSelectionChanged: (selection) => _changeScope(selection.first),
            ),
            if (_scope == JlptScopeType.episode)
              DropdownButton<String>(
                value: _episodeId,
                items: [
                  for (final episode in _episodes)
                    DropdownMenuItem(
                      value: episode.id,
                      child: Text(_episodeLabel(l10n, episode)),
                    ),
                ],
                onChanged: _selectEpisode,
              ),
            if (_refreshing)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (stats != null) ...[
          _difficultyCard(stats, l10n, colors, theme),
          const SizedBox(height: 14),
          _levelsCard(stats, l10n, colors, theme),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _startExam,
                  icon: const Icon(Icons.quiz_outlined),
                  label: Text(l10n.jlptGenerateExam),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(l10n.jlptWordsTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          _filters(l10n, colors),
          const SizedBox(height: 8),
          if (_words.isEmpty)
            Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                l10n.jlptNoWords,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textMuted),
              ),
            ),
        ],
      ],
    );
  }

  Widget _difficultyCard(
    JlptScopeStats stats,
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AndilloRadii.xl),
        border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 18,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                stats.difficultyScore.toStringAsFixed(1),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '/ 5.0',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.textFaint,
                ),
              ),
              Chip(
                label: Text(_difficultyLabel(l10n, stats.difficultyLabel)),
                backgroundColor: colors.primary.withValues(alpha: 0.12),
                labelStyle: TextStyle(color: colors.primary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.jlptKnownCoverage(stats.knownUnique, stats.totalUnique),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(AndilloRadii.pill),
            child: LinearProgressIndicator(
              value: stats.knownCoverage,
              minHeight: 7,
              backgroundColor: colors.surfaceAlt,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _metric(
                l10n.jlptUniqueWords,
                '${stats.totalUnique}',
                colors,
                theme,
              ),
              _metric(
                l10n.jlptOccurrences,
                '${stats.totalOccurrences}',
                colors,
                theme,
              ),
              _metric(
                l10n.jlptEpisodesAnalyzed,
                '${stats.episodeCount}',
                colors,
                theme,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _levelsCard(
    JlptScopeStats stats,
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    final rows = [...JlptLevel.values, null];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AndilloRadii.xl),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.jlptLevelBreakdown, style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          for (final level in rows)
            _levelRow(
              stats.breakdown(level),
              stats.totalUnique,
              l10n,
              colors,
              theme,
            ),
        ],
      ),
    );
  }

  Widget _levelRow(
    JlptLevelBreakdown breakdown,
    int total,
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    final level = breakdown.level;
    final color = level == null ? colors.textFaint : _levelColor(level, colors);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 46,
            child: Text(
              level?.label ?? l10n.jlptUnclassifiedShort,
              style: theme.textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AndilloRadii.pill),
                  child: LinearProgressIndicator(
                    value: breakdown.coverage,
                    minHeight: 7,
                    backgroundColor: colors.surfaceAlt,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${l10n.jlptKnownCount(breakdown.knownWords, breakdown.uniqueWords)} · '
                  '${l10n.jlptShare((breakdown.shareOf(total) * 100).round())}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${(breakdown.coverage * 100).round()}%',
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filters(AppLocalizations l10n, AndilloColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final filter in _LevelFilter.values)
              ChoiceChip(
                label: Text(
                  filter == _LevelFilter.all
                      ? l10n.jlptFilterAll
                      : filter == _LevelFilter.unclassified
                      ? l10n.jlptUnclassified
                      : filter.level!.label,
                ),
                selected: _levelFilter == filter,
                onSelected: (_) => setState(() => _levelFilter = filter),
              ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(l10n.jlptFilterKnown),
              selected: _knownFilter == true,
              onSelected: (_) => setState(
                () => _knownFilter = _knownFilter == true ? null : true,
              ),
            ),
            ChoiceChip(
              label: Text(l10n.jlptFilterUnknown),
              selected: _knownFilter == false,
              onSelected: (_) => setState(
                () => _knownFilter = _knownFilter == false ? null : false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _search,
          decoration: InputDecoration(
            hintText: l10n.jlptSearchHint,
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _wordTile(
    JlptWordStats word,
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    final level = word.level;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(
            word.known ? Icons.check_circle_outline : Icons.circle_outlined,
            size: 18,
            color: word.known ? colors.primary : colors.textFaint,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        word.expression,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontFamily: 'NotoSansJP',
                          color: word.known
                              ? colors.textMuted
                              : colors.primarySoft,
                        ),
                      ),
                    ),
                    if (word.reading != null &&
                        word.reading != word.expression) ...[
                      const SizedBox(width: 8),
                      Text(
                        word.reading!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.textFaint,
                        ),
                      ),
                    ],
                  ],
                ),
                if (word.exampleSentence != null)
                  Text(
                    word.exampleSentence!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontFamily: 'NotoSansJP',
                      color: colors.textFaint,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color:
                  (level == null
                          ? colors.textFaint
                          : _levelColor(level, colors))
                      .withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AndilloRadii.pill),
            ),
            child: Text(
              level?.label ?? l10n.jlptUnclassifiedShort,
              style: theme.textTheme.labelSmall?.copyWith(
                color: level == null
                    ? colors.textFaint
                    : _levelColor(level, colors),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '×${word.occurrences}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  List<JlptWordStats> get _filteredWords {
    final filtered = _words
        .where((word) {
          final levelMatch = switch (_levelFilter) {
            _LevelFilter.all => true,
            _LevelFilter.unclassified => word.level == null,
            final filter => word.level == filter.level,
          };
          if (!levelMatch) {
            return false;
          }
          if (_knownFilter != null && word.known != _knownFilter) {
            return false;
          }
          if (_query.isNotEmpty) {
            final expression = word.expression.toLowerCase();
            final reading = word.reading?.toLowerCase() ?? '';
            if (!expression.contains(_query) && !reading.contains(_query)) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: true);
    final sorted = filtered
      ..sort((a, b) => b.occurrences.compareTo(a.occurrences));
    return sorted.take(500).toList(growable: false);
  }

  String _episodeLabel(AppLocalizations l10n, Episode episode) {
    final number = episode.number;
    final base = number == null
        ? l10n.libraryEpisodes
        : l10n.playerEpisodeLabel(
            number == number.roundToDouble()
                ? '${number.toInt()}'
                : number.toStringAsFixed(1),
          );
    final title = episode.title;
    return title == null || title.isEmpty ? base : '$base · $title';
  }

  static String _difficultyLabel(
    AppLocalizations l10n,
    JlptDifficultyLabel label,
  ) {
    return switch (label) {
      JlptDifficultyLabel.beginner => l10n.jlptDifficultyBeginner,
      JlptDifficultyLabel.easy => l10n.jlptDifficultyEasy,
      JlptDifficultyLabel.moderate => l10n.jlptDifficultyModerate,
      JlptDifficultyLabel.hard => l10n.jlptDifficultyHard,
      JlptDifficultyLabel.expert => l10n.jlptDifficultyExpert,
    };
  }

  static Color _levelColor(JlptLevel level, AndilloColors colors) {
    return switch (level) {
      JlptLevel.n5 => colors.sky,
      JlptLevel.n4 => colors.primary,
      JlptLevel.n3 => colors.amber,
      JlptLevel.n2 => colors.coral,
      JlptLevel.n1 => colors.textMuted,
    };
  }

  static Widget _metric(
    String label,
    String value,
    AndilloColors colors,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceAlt.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
      ),
      child: Text(
        '$label: $value',
        style: theme.textTheme.labelSmall?.copyWith(color: colors.textMuted),
      ),
    );
  }
}

enum _LevelFilter {
  all(null),
  n5(JlptLevel.n5),
  n4(JlptLevel.n4),
  n3(JlptLevel.n3),
  n2(JlptLevel.n2),
  n1(JlptLevel.n1),
  unclassified(null);

  _LevelFilter(this.level);
  final JlptLevel? level;
}
