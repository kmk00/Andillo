import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

enum HoverVariant { widgetSpan, richText }

class HoverSpikeScreen extends StatefulWidget {
  const HoverSpikeScreen({super.key});

  @override
  State<HoverSpikeScreen> createState() => _HoverSpikeScreenState();
}

class _HoverSpikeScreenState extends State<HoverSpikeScreen> {
  static const _tokens = [
    _SpikeToken('昨日', 'きのう', ['yesterday', 'the day before']),
    _SpikeToken('は', null, ['topic particle']),
    _SpikeToken('友達', 'ともだち', ['friend', 'companion']),
    _SpikeToken('と', null, ['and / with']),
    _SpikeToken('新しい', 'あたらしい', ['new', 'fresh']),
    _SpikeToken('映画', 'えいが', ['movie', 'film']),
    _SpikeToken('を', null, ['object particle']),
    _SpikeToken('見', 'み', ['to see', 'to watch']),
    _SpikeToken('ました', null, ['polite past']),
    _SpikeToken('。', null, ['sentence end']),
  ];

  final List<GlobalKey> _tokenKeys = List<GlobalKey>.generate(
    _tokens.length,
    (_) => GlobalKey(),
  );
  final GlobalKey _richTextKey = GlobalKey();
  final _hoverLatencies = <double>[];

  HoverVariant _variant = HoverVariant.widgetSpan;
  _SpikeToken? _hovered;
  OverlayEntry? _popup;
  Stopwatch? _hoverWatch;
  double _lastLatency = 0;
  double _avgBuildMs = 0;
  double _avgRasterMs = 0;
  DateTime _lastFrameStat = DateTime.now();

  double get _avgHoverLatency {
    if (_hoverLatencies.isEmpty) {
      return 0;
    }
    return _hoverLatencies.reduce((a, b) => a + b) / _hoverLatencies.length;
  }

  double get _maxHoverLatency {
    if (_hoverLatencies.isEmpty) {
      return 0;
    }
    return _hoverLatencies.reduce((a, b) => a > b ? a : b);
  }

  double get _approxFps {
    final total = _avgBuildMs + _avgRasterMs;
    return total > 0 ? 1000 / total : 0;
  }

  List<_TokenRange> get _ranges {
    final ranges = <_TokenRange>[];
    var offset = 0;
    for (final token in _tokens) {
      final start = offset;
      offset += token.text.length;
      ranges.add(_TokenRange(start, offset));
    }
    return ranges;
  }

  @override
  void initState() {
    super.initState();
    if (Platform.environment['ANDILLO_HOVER_VARIANT'] == 'rich') {
      _variant = HoverVariant.richText;
    }
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Platform.environment['ANDILLO_HOVER_DEMO'] == '1') {
        Future<void>.delayed(
          const Duration(milliseconds: 2500),
          _showDemoPopup,
        );
      }
    });
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!mounted || timings.isEmpty) {
      return;
    }
    final now = DateTime.now();
    if (now.difference(_lastFrameStat) < const Duration(milliseconds: 300)) {
      return;
    }
    _lastFrameStat = now;
    final timing = timings.last;
    final build = timing.buildDuration.inMicroseconds / 1000;
    final raster = timing.rasterDuration.inMicroseconds / 1000;
    setState(() {
      _avgBuildMs = _avgBuildMs == 0 ? build : _avgBuildMs * 0.8 + build * 0.2;
      _avgRasterMs = _avgRasterMs == 0
          ? raster
          : _avgRasterMs * 0.8 + raster * 0.2;
    });
  }

  void _onHover(_SpikeToken token, Rect tokenRect) {
    if (_hovered == token) {
      return;
    }
    _hoverWatch?.stop();
    final watch = Stopwatch()..start();
    _hoverWatch = watch;
    setState(() => _hovered = token);
    _showPopup(token, tokenRect);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hoverWatch != watch || _hovered != token) {
        return;
      }
      watch.stop();
      setState(() {
        _lastLatency = watch.elapsedMicroseconds / 1000;
        _hoverLatencies.add(_lastLatency);
        if (_hoverLatencies.length > 20) {
          _hoverLatencies.removeAt(0);
        }
      });
    });
  }

  void _hidePopup() {
    _hoverWatch?.stop();
    _hoverWatch = null;
    _popup?.remove();
    _popup = null;
    if (mounted && _hovered != null) {
      setState(() => _hovered = null);
    }
  }

  void _showPopup(_SpikeToken token, Rect tokenRect) {
    _popup?.remove();
    final size = MediaQuery.sizeOf(context);
    const popupWidth = 330.0;
    final left = tokenRect.left.clamp(16.0, size.width - popupWidth - 16);
    var top = tokenRect.bottom + 8;
    if (top + 240 > size.height) {
      top = tokenRect.top - 248;
    }
    top = top.clamp(16.0, size.height - 16);

    _popup = OverlayEntry(
      builder: (context) => Positioned(
        left: left,
        top: top,
        child: _DictionaryPopup(token: token),
      ),
    );
    Overlay.of(context).insert(_popup!);
  }

  void _showDemoPopup() {
    if (!mounted) {
      return;
    }
    const index = 5;
    if (_variant == HoverVariant.widgetSpan) {
      final box = _tokenKeys[index].currentContext?.findRenderObject();
      if (box is RenderBox) {
        _onHover(_tokens[index], box.localToGlobal(Offset.zero) & box.size);
      }
      return;
    }

    final render = _richTextKey.currentContext?.findRenderObject();
    if (render is RenderParagraph) {
      final range = _ranges[index];
      final boxes = render.getBoxesForSelection(
        TextSelection(baseOffset: range.start, extentOffset: range.end),
      );
      if (boxes.isNotEmpty) {
        final box = boxes.first;
        final rect = Rect.fromLTRB(box.left, box.top, box.right, box.bottom);
        _onHover(
          _tokens[index],
          render.localToGlobal(rect.topLeft) & rect.size,
        );
      }
    }
  }

  void _resetStats() {
    setState(() {
      _hoverLatencies.clear();
      _lastLatency = 0;
      _avgBuildMs = 0;
      _avgRasterMs = 0;
    });
  }

  void _setVariant(HoverVariant variant) {
    _hidePopup();
    setState(() {
      _variant = variant;
      _hoverLatencies.clear();
      _lastLatency = 0;
    });
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    _hoverWatch?.stop();
    _popup?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.hoverSpikeTitle),
        actions: [
          IconButton(
            tooltip: l10n.hoverSpikeReset,
            onPressed: _resetStats,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AndilloSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<HoverVariant>(
                    segments: [
                      ButtonSegment(
                        value: HoverVariant.widgetSpan,
                        label: Text(l10n.hoverSpikeVariantWidget),
                      ),
                      ButtonSegment(
                        value: HoverVariant.richText,
                        label: Text(l10n.hoverSpikeVariantRich),
                      ),
                    ],
                    selected: {_variant},
                    onSelectionChanged: (selection) {
                      _setVariant(selection.first);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AndilloSpacing.md),
            Text(
              l10n.hoverSpikeHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: AndilloSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AndilloSpacing.xl),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AndilloRadii.xl),
                border: Border.all(color: colors.border),
              ),
              child: _variant == HoverVariant.widgetSpan
                  ? _buildWidgetSpanText(context)
                  : _buildRichText(context),
            ),
            const SizedBox(height: AndilloSpacing.md),
            Text(
              l10n.hoverSpikeDummyNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textFaint,
              ),
            ),
            const SizedBox(height: AndilloSpacing.md),
            _TokenDebugPanel(
              token: _hovered,
              range: _hovered == null
                  ? null
                  : _ranges[_tokens.indexOf(_hovered!)],
              variant: _variant,
            ),
            const Spacer(),
            _StatsPanel(
              l10n: l10n,
              lastLatency: _lastLatency,
              averageLatency: _avgHoverLatency,
              maxLatency: _maxHoverLatency,
              samples: _hoverLatencies.length,
              buildMs: _avgBuildMs,
              rasterMs: _avgRasterMs,
              fps: _approxFps,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWidgetSpanText(BuildContext context) {
    final colors = context.andillo;
    final baseStyle = TextStyle(
      fontFamily: 'NotoSansJP',
      fontSize: 30,
      height: 1.7,
      color: colors.text,
    );

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          for (var index = 0; index < _tokens.length; index++)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: _HoverToken(
                key: _tokenKeys[index],
                token: _tokens[index],
                selected: _hovered == _tokens[index],
                baseStyle: baseStyle,
                onHover: (rect) => _onHover(_tokens[index], rect),
                onExit: _hidePopup,
              ),
            ),
        ],
      ),
      textAlign: TextAlign.start,
    );
  }

  Widget _buildRichText(BuildContext context) {
    final colors = context.andillo;
    final baseStyle = TextStyle(
      fontFamily: 'NotoSansJP',
      fontSize: 30,
      height: 1.7,
      color: colors.text,
    );

    return MouseRegion(
      onHover: (event) {
        final render = _richTextKey.currentContext?.findRenderObject();
        if (render is! RenderParagraph) {
          return;
        }
        final local = render.globalToLocal(event.position);
        final position = render.getPositionForOffset(local);
        final index = _tokenIndexAt(position.offset);
        if (index == null) {
          _hidePopup();
          return;
        }
        final range = _ranges[index];
        final boxes = render.getBoxesForSelection(
          TextSelection(baseOffset: range.start, extentOffset: range.end),
        );
        if (boxes.isEmpty) {
          return;
        }
        final box = boxes.first;
        final rect = Rect.fromLTRB(box.left, box.top, box.right, box.bottom);
        _onHover(
          _tokens[index],
          render.localToGlobal(rect.topLeft) & rect.size,
        );
      },
      onExit: (_) => _hidePopup(),
      child: RichText(
        key: _richTextKey,
        textDirection: TextDirection.ltr,
        text: TextSpan(
          style: baseStyle,
          children: [
            for (final token in _tokens)
              TextSpan(
                text: token.text,
                style: _hovered == token
                    ? baseStyle.copyWith(
                        backgroundColor: colors.primary.withValues(alpha: 0.18),
                      )
                    : baseStyle,
              ),
          ],
        ),
      ),
    );
  }

  int? _tokenIndexAt(int offset) {
    final ranges = _ranges;
    for (var index = 0; index < ranges.length; index++) {
      final range = ranges[index];
      if (offset >= range.start && offset < range.end) {
        return index;
      }
    }
    return null;
  }
}

class _TokenRange {
  const _TokenRange(this.start, this.end);

  final int start;
  final int end;
}

class _SpikeToken {
  const _SpikeToken(this.text, this.reading, this.meanings);

  final String text;
  final String? reading;
  final List<String> meanings;
}

class _HoverToken extends StatelessWidget {
  const _HoverToken({
    required this.token,
    required this.selected,
    required this.baseStyle,
    required this.onHover,
    required this.onExit,
    super.key,
  });

  final _SpikeToken token;
  final bool selected;
  final TextStyle baseStyle;
  final ValueChanged<Rect> onHover;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        final box = context.findRenderObject();
        if (box is RenderBox) {
          onHover(box.localToGlobal(Offset.zero) & box.size);
        }
      },
      onExit: (_) => onExit(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        decoration: selected
            ? BoxDecoration(
                color: colors.primary.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(4),
              )
            : null,
        child: token.reading == null
            ? Text(token.text, style: baseStyle)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    token.reading!,
                    style: TextStyle(
                      fontFamily: 'NotoSansJP',
                      fontSize: 11,
                      height: 1,
                      color: colors.primarySoft,
                    ),
                  ),
                  Text(token.text, style: baseStyle.copyWith(height: 1.15)),
                ],
              ),
      ),
    );
  }
}

class _DictionaryPopup extends StatelessWidget {
  const _DictionaryPopup({required this.token});

  final _SpikeToken token;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Material(
      elevation: 16,
      color: colors.surfaceHi,
      borderRadius: BorderRadius.circular(AndilloRadii.lg),
      child: Container(
        width: 330,
        padding: const EdgeInsets.all(AndilloSpacing.lg),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AndilloRadii.lg),
          border: Border.all(color: colors.primary.withValues(alpha: 0.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  token.text,
                  style: const TextStyle(
                    fontFamily: 'NotoSansJP',
                    fontSize: 26,
                    color: Color(0xFFF3FFF4),
                  ),
                ),
                const SizedBox(width: 10),
                if (token.reading != null)
                  Text(
                    token.reading!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'NotoSansJP',
                      color: colors.primarySoft,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AndilloSpacing.sm),
            for (var index = 0; index < token.meanings.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${index + 1}. ${token.meanings[index]}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.text,
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              'dummy entry · jmdict-like',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TokenDebugPanel extends StatelessWidget {
  const _TokenDebugPanel({
    required this.token,
    required this.range,
    required this.variant,
  });

  final _SpikeToken? token;
  final _TokenRange? range;
  final HoverVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final token = this.token;
    final range = this.range;
    final details = token == null || range == null
        ? 'Hover a token to inspect its bounds and match.'
        : 'surface: ${token.text}  ·  start: ${range.start}  ·  '
              'end: ${range.end}  ·  matched form: ${token.text}  ·  '
              'headword: ${token.text}  ·  widget: '
              '${variant == HoverVariant.widgetSpan ? 'WidgetSpan' : 'RichText'}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AndilloSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        details,
        style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
      ),
    );
  }
}

class _StatsPanel extends StatelessWidget {
  const _StatsPanel({
    required this.l10n,
    required this.lastLatency,
    required this.averageLatency,
    required this.maxLatency,
    required this.samples,
    required this.buildMs,
    required this.rasterMs,
    required this.fps,
  });

  final AppLocalizations l10n;
  final double lastLatency;
  final double averageLatency;
  final double maxLatency;
  final int samples;
  final double buildMs;
  final double rasterMs;
  final double fps;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;

    return Container(
      padding: const EdgeInsets.all(AndilloSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatBlock(
              label: l10n.hoverSpikeHoverLatency,
              value:
                  'last ${lastLatency.toStringAsFixed(1)} ms · '
                  'avg ${averageLatency.toStringAsFixed(1)} ms · '
                  'max ${maxLatency.toStringAsFixed(1)} ms · '
                  'n=$samples',
            ),
          ),
          const SizedBox(width: AndilloSpacing.lg),
          Expanded(
            child: _StatBlock(
              label: l10n.hoverSpikeFrameStats,
              value:
                  'build ${buildMs.toStringAsFixed(1)} ms · '
                  'raster ${rasterMs.toStringAsFixed(1)} ms · '
                  '~${fps.toStringAsFixed(0)} fps',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.primary,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }
}
