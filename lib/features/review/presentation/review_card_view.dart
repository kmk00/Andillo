import 'dart:async';
import 'dart:convert';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mining/presentation/mining_labels.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class ReviewCardView extends StatelessWidget {
  const ReviewCardView({
    required this.item,
    required this.revealed,
    required this.store,
    super.key,
  });

  final ReviewItem item;
  final bool revealed;
  final MediaStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final cardType = CardType.fromValue(item.card.cardType);
    final note = item.note;
    final definitions = _definitions(note.definitionJson);
    final markdownConfig = MarkdownConfig.darkConfig.copy(
      configs: [
        PConfig(
          textStyle:
              (theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14))
                  .copyWith(color: colors.text, height: 1.45),
        ),
      ],
    );

    final showSentence =
        revealed ||
        (cardType != CardType.listening &&
            cardType != CardType.wordRecognition);
    final showMedia = cardType != CardType.listening || revealed;
    final isCloze = cardType == CardType.cloze && !revealed;

    return Container(
      constraints: const BoxConstraints(maxWidth: 820),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AndilloRadii.xl),
        border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Pill(
                  label: cardTypeLabel(l10n, cardType),
                  color: colors.primary,
                ),
                const SizedBox(width: 8),
                if (item.card.state != 'new')
                  _Pill(label: item.card.state, color: colors.textMuted),
                const Spacer(),
                if (item.tags.isNotEmpty)
                  Flexible(
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      alignment: WrapAlignment.end,
                      children: [
                        for (final tag in item.tags.take(4))
                          _Pill(label: tag, color: colors.sky),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (showMedia)
              ReviewMedia(
                item: item,
                store: store,
                showVideo: cardType != CardType.listening,
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surfaceAlt.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AndilloRadii.lg),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.headphones, color: colors.primary),
                    const SizedBox(width: 10),
                    Text(l10n.reviewListeningHint),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            if (cardType == CardType.wordRecognition && !revealed)
              Center(
                child: Column(
                  children: [
                    Text(
                      note.expression,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontFamily: 'NotoSansJP',
                        color: colors.primarySoft,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      note.sentence,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontFamily: 'NotoSansJP',
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              )
            else if (showSentence)
              DictionaryHoverText(
                text: isCloze
                    ? note.sentence.replaceFirst(note.expression, '［…］')
                    : note.sentence,
                textAlign: TextAlign.center,
                highlightExpression:
                    isCloze || cardType == CardType.wordRecognition
                    ? null
                    : note.expression,
                style: TextStyle(
                  fontFamily: 'NotoSansJP',
                  fontSize: cardType == CardType.listening ? 24 : 30,
                  height: 1.55,
                  color: colors.text,
                ),
              ),
            if (revealed) ...[
              const SizedBox(height: 18),
              Divider(color: colors.border),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              note.expression,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontFamily: 'NotoSansJP',
                                color: colors.primarySoft,
                              ),
                            ),
                            if (note.reading != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                note.reading!,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (note.translation != null &&
                            note.translation!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            note.translation!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (item.media['image'] != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AndilloRadii.md),
                        child: Image.file(
                          store.fileFor(item.media['image']!),
                          width: 220,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox.shrink(),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (definitions.isNotEmpty)
                MarkdownBlock(
                  data: _definitionsMarkdown(definitions),
                  config: markdownConfig,
                  selectable: false,
                ),
              if (note.notes != null && note.notes!.isNotEmpty) ...[
                const SizedBox(height: 4),
                MarkdownBlock(
                  data: note.notes!,
                  config: markdownConfig,
                  selectable: false,
                ),
                const SizedBox(height: 8),
              ],
              if (note.sourceTitle != null ||
                  note.sourceEpisodeLabel != null ||
                  note.sourceTimestampMs != null)
                Text(
                  [
                    l10n.reviewSource,
                    if (note.sourceTitle != null) note.sourceTitle!,
                    if (note.sourceEpisodeLabel != null)
                      note.sourceEpisodeLabel!,
                    if (note.sourceTimestampMs != null)
                      _timestamp(note.sourceTimestampMs!),
                  ].join(' · '),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textFaint,
                  ),
                ),
              const SizedBox(height: 6),
            ],
          ],
        ),
      ),
    );
  }

  static String _definitionsMarkdown(List<MiningDefinition> definitions) {
    final buffer = StringBuffer();
    for (final definition in definitions) {
      if (definition.source.trim().isNotEmpty) {
        buffer
          ..writeln('**${_escapeMarkdown(definition.source)}**')
          ..writeln();
      }
      final items = <String>[];
      for (final entry in definition.definitions) {
        items.addAll(_definitionSegments(entry));
      }
      for (final item in items) {
        buffer.writeln('- ${_escapeMarkdown(item)}');
      }
      buffer.writeln();
    }
    return buffer.toString().trim();
  }

  /// Splits Yomitan-style definitions on numbered senses such as `[1]`, `[2]`
  /// so they render as separate bullet points instead of one long paragraph.
  static List<String> _definitionSegments(String value) {
    final clean = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) {
      return const [];
    }
    return clean
        .split(RegExp(r'(?=\[\d+\])'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
  }

  static String _escapeMarkdown(String value) {
    return value.replaceAllMapped(
      RegExp(r'([\\`*_{}\[\]()#+\-.!|>~])'),
      (match) => '\\${match[1]}',
    );
  }

  static List<MiningDefinition> _definitions(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(MiningDefinition.fromJson)
            .toList(growable: false);
      }
    } on FormatException {
      // Ignore malformed snapshots.
    }
    return const [];
  }

  static String _timestamp(int ms) {
    final seconds = ms ~/ 1000;
    final minutes = seconds ~/ 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${(seconds % 60).toString().padLeft(2, '0')}';
  }
}

class ReviewMedia extends StatefulWidget {
  const ReviewMedia({
    required this.item,
    required this.store,
    required this.showVideo,
    super.key,
  });

  final ReviewItem item;
  final MediaStore store;
  final bool showVideo;

  @override
  State<ReviewMedia> createState() => _ReviewMediaState();
}

class _ReviewMediaState extends State<ReviewMedia> {
  Player? _player;
  VideoController? _controller;
  StreamSubscription<bool>? _playingSubscription;
  var _playing = false;
  var _ready = false;
  String? _source;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final video = widget.item.media['video'];
    final audio = widget.item.media['sentence_audio'];
    final asset = widget.showVideo ? (video ?? audio) : audio;
    if (asset == null) {
      return;
    }
    final file = widget.store.fileFor(asset);
    if (!file.existsSync()) {
      return;
    }
    final player = Player();
    _player = player;
    if (video != null && widget.showVideo) {
      _controller = VideoController(player);
    }
    _playingSubscription = player.stream.playing.listen((playing) {
      if (mounted) {
        setState(() => _playing = playing);
      }
    });
    await player.open(Media(Uri.file(file.path).toString()));
    await player.play();
    if (mounted) {
      setState(() {
        _ready = true;
        _source = asset.relativePath;
      });
    }
  }

  @override
  void didUpdateWidget(covariant ReviewMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldId = oldWidget.item.card.id;
    if (oldId != widget.item.card.id) {
      unawaited(_disposePlayer());
      unawaited(_open());
    }
  }

  Future<void> _disposePlayer() async {
    await _playingSubscription?.cancel();
    _playingSubscription = null;
    await _player?.dispose();
    _player = null;
    _controller = null;
    _ready = false;
    _source = null;
  }

  Future<void> _toggle() async {
    final player = _player;
    if (player == null) {
      return;
    }
    await player.playOrPause();
  }

  @override
  void dispose() {
    unawaited(_disposePlayer());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final l10n = AppLocalizations.of(context);
    if (widget.item.media.isEmpty || _source == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surfaceAlt.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AndilloRadii.lg),
        ),
        child: Center(
          child: Text(
            l10n.reviewNoMedia,
            style: TextStyle(color: colors.textMuted),
          ),
        ),
      );
    }
    if (_controller != null && widget.showVideo) {
      return Column(
        children: [
          SizedBox(
            height: 280,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AndilloRadii.lg),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Video(controller: _controller!, controls: null),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          IconButton(
            onPressed: _toggle,
            icon: Icon(_playing ? Icons.pause_circle : Icons.play_circle),
            iconSize: 34,
            color: colors.primary,
          ),
        ],
      );
    }
    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: _ready ? _toggle : null,
          icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
        ),
        const SizedBox(width: 10),
        Icon(Icons.graphic_eq, color: colors.primary),
        const SizedBox(width: 8),
        Text(
          _ready ? l10n.miningAudio : l10n.reviewNoMedia,
          style: TextStyle(color: colors.textMuted),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
