import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:andillo/core/media/player_video_config.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/features/mining/presentation/mining_labels.dart';
import 'package:andillo/features/review/data/review_repository.dart';
import 'package:andillo/features/review/presentation/card_metadata_header.dart';
import 'package:andillo/features/word_notes/presentation/word_notes_section.dart';
import 'package:andillo/shared/widgets/card_definitions_view.dart';
import 'package:andillo/shared/widgets/glass_surface.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class ReviewCardView extends StatelessWidget {
  const ReviewCardView({
    required this.item,
    required this.revealed,
    required this.store,
    this.autoPlayAudio = true,
    super.key,
  });

  final ReviewItem item;
  final bool revealed;
  final MediaStore store;

  /// Whether a listening card may start playing its prompt automatically.
  final bool autoPlayAudio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final cardType = CardType.fromValue(item.card.cardType);
    final note = item.note;
    final definitions = item.definitions;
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
    final isListening = cardType == CardType.listening;
    final isCloze = cardType == CardType.cloze && !revealed;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 820),
      child: GlassSurface(
        padding: const EdgeInsets.all(22),
        radius: AndilloRadii.xl,
        borderColor: colors.primary.withValues(alpha: 0.3),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardMetadataHeader(
                cardType: cardType,
                typeLabel: cardTypeLabel(l10n, cardType),
                state: item.card.state,
                tags: item.tags,
              ),
              const SizedBox(height: 14),
              ReviewMedia(
                item: item,
                store: store,
                showVideo: !isListening,
                audioOnly: isListening,
                autoPlay: autoPlayAudio,
                pauseOnReveal: isListening && revealed,
              ),
              if (isListening && !revealed) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.headphones, size: 16, color: colors.textMuted),
                    const SizedBox(width: 8),
                    Text(
                      l10n.reviewListeningHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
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
                  hoverEnabled: revealed,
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
                  CardDefinitionsView(definitions: definitions),
                if (revealed) ...[
                  const SizedBox(height: 10),
                  WordNotesSection(
                    expression: note.expression,
                    reading: note.reading,
                    dictionarySource: definitions.isEmpty
                        ? null
                        : definitions.first.source,
                    compact: true,
                  ),
                ],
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
      ),
    );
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
    this.autoPlay = true,
    this.audioOnly = false,
    this.pauseOnReveal = false,
    super.key,
  });

  final ReviewItem item;
  final MediaStore store;
  final bool showVideo;

  /// Starts playback as soon as the asset is ready.
  final bool autoPlay;

  /// Hides the video surface and presents a compact listening player.
  final bool audioOnly;

  /// Pauses (but keeps replayable) when the answer is revealed.
  final bool pauseOnReveal;

  @override
  State<ReviewMedia> createState() => _ReviewMediaState();
}

class _ReviewMediaState extends State<ReviewMedia> {
  Player? _player;
  VideoController? _controller;
  StreamSubscription<bool>? _playingSubscription;
  StreamSubscription<bool>? _completedSubscription;
  var _playing = false;
  var _ready = false;
  var _loading = true;
  var _missing = false;
  String? _source;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final video = widget.item.media['video'];
    final audio = widget.item.media['sentence_audio'];
    // Listening cards may not have a dedicated sentence audio asset; fall back
    // to the audio track of the video clip instead of showing a dead button.
    final asset = widget.showVideo ? (video ?? audio) : (audio ?? video);
    if (asset == null) {
      _markMissing();
      return;
    }
    final file = widget.store.fileFor(asset);
    if (!file.existsSync()) {
      _markMissing();
      return;
    }
    final player = Player();
    _player = player;
    if (video != null && widget.showVideo) {
      _controller = createAppVideoController(player);
    }
    _playingSubscription = player.stream.playing.listen((playing) {
      if (mounted) {
        setState(() => _playing = playing);
      }
    });
    _completedSubscription = player.stream.completed.listen((completed) {
      if (completed) {
        // Make replay start from the beginning after a clip ends.
        unawaited(player.seek(Duration.zero));
      }
    });
    await configureAppVideoPlayer(player);
    await player.open(
      Media(Uri.file(file.path).toString()),
      play: widget.autoPlay,
    );
    if (mounted) {
      setState(() {
        _loading = false;
        _ready = true;
        _source = asset.relativePath;
      });
    }
  }

  void _markMissing() {
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
      _missing = true;
    });
  }

  @override
  void didUpdateWidget(covariant ReviewMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldId = oldWidget.item.card.id;
    if (oldId != widget.item.card.id) {
      _loading = true;
      _missing = false;
      unawaited(_disposePlayer());
      unawaited(_open());
      return;
    }
    if (widget.pauseOnReveal && !oldWidget.pauseOnReveal) {
      unawaited(_player?.pause());
    }
  }

  Future<void> _disposePlayer() async {
    final player = _player;
    _player = null;
    _controller = null;
    _ready = false;
    _source = null;
    unawaited(_playingSubscription?.cancel());
    _playingSubscription = null;
    unawaited(_completedSubscription?.cancel());
    _completedSubscription = null;
    await player?.dispose();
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
    if (_loading) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surfaceAlt.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AndilloRadii.lg),
        ),
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
        ),
      );
    }
    if (_missing || _source == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surfaceAlt.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AndilloRadii.lg),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.volume_off, color: colors.textMuted),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                widget.audioOnly ? l10n.reviewNoAudio : l10n.reviewNoMedia,
                style: TextStyle(color: colors.textMuted),
              ),
            ),
          ],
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
            tooltip: _playing ? l10n.playerPause : l10n.playerPlay,
            onPressed: _toggle,
            icon: Icon(_playing ? Icons.pause_circle : Icons.play_circle),
            iconSize: 34,
            color: colors.primary,
          ),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceAlt.withValues(
          alpha: widget.audioOnly ? 0.6 : 0.4,
        ),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
      ),
      child: Row(
        children: [
          IconButton.filled(
            tooltip: _playing ? l10n.playerPause : l10n.playerPlay,
            onPressed: _ready ? _toggle : null,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
            iconSize: widget.audioOnly ? 28 : 22,
          ),
          const SizedBox(width: 10),
          Icon(
            Icons.graphic_eq,
            color: _playing ? colors.primary : colors.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _ready
                  ? (_playing ? l10n.reviewAudioPlaying : l10n.miningAudio)
                  : l10n.reviewNoMedia,
              style: TextStyle(color: colors.textMuted),
            ),
          ),
          if (widget.audioOnly)
            TextButton.icon(
              onPressed: _ready ? _toggle : null,
              icon: const Icon(Icons.replay, size: 16),
              label: Text(l10n.playerPlay),
            ),
        ],
      ),
    );
  }
}
