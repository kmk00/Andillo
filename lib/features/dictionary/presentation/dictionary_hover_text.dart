import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/features/dictionary/presentation/dictionary_popup.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Japanese text annotated with dictionary lookups.
///
/// Every matched surface is a [WidgetSpan]; hovering or clicking it opens a
/// dictionary popup in the root overlay. Known words are dimmed and can be
/// toggled from the popup.
class DictionaryHoverText extends ConsumerStatefulWidget {
  const DictionaryHoverText({
    required this.text,
    this.style,
    this.textAlign = TextAlign.start,
    this.showFurigana = true,
    this.demo = false,
    this.onAddToDeck,
    this.onAskAi,
    this.onShiftSecondaryTap,
    this.onPopupOpened,
    this.highlightExpression,
    this.hoverEnabled = true,
    this.requireShift = false,
    this.tapEnabled = true,
    this.showLookupStyle = true,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final bool showFurigana;
  final bool demo;
  final ValueChanged<DictionaryMatch>? onAddToDeck;
  final ValueChanged<DictionaryMatch>? onAskAi;

  /// Runs the current AI action for a token when Shift + right-click is used,
  /// without opening the dictionary popup first.
  final ValueChanged<DictionaryMatch>? onShiftSecondaryTap;

  /// Called after the lookup popup is inserted into the overlay. Useful for
  /// optional playback auto-pause; it is never called when the popup fails to
  /// open.
  final VoidCallback? onPopupOpened;
  final String? highlightExpression;

  /// When false, hovering, tapping, or Shift-hovering a token does not open
  /// the popup.
  final bool hoverEnabled;

  /// When true, the user must hold Shift while hovering to open the popup.
  final bool requireShift;

  /// When false, tapping a token does not open the popup and the tap falls
  /// through to ancestor buttons. Hover lookups still work.
  final bool tapEnabled;

  /// When false, dictionary lookup styling (dimmed known words, dotted
  /// underline on unknown words) is disabled while hover/tap lookups keep
  /// working. Used by quiz texts and answer options.
  final bool showLookupStyle;

  @override
  ConsumerState<DictionaryHoverText> createState() =>
      _DictionaryHoverTextState();
}

class _DictionaryHoverTextState extends ConsumerState<DictionaryHoverText> {
  Future<AnnotatedLine>? _annotation;
  DictionaryService? _service;
  final _tokenKeys = <int, GlobalKey>{};
  final _hideTimers = <Timer>[];
  OverlayEntry? _entry;
  DictionaryMatch? _activeMatch;
  bool _pinned = false;
  bool _refreshAfterClose = false;
  var _demoShown = false;
  AnnotatedLine? _lastLine;
  var _lastMatchedIndex = -1;
  int? _hoveredIndex;
  BuildContext? _hoveredContext;
  Timer? _popupHoverTimer;
  bool _popupHovered = false;
  int _entryGeneration = 0;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
    if (widget.demo || Platform.environment['ANDILLO_DICT_DEMO'] == '1') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowDemo());
    }
  }

  @override
  void didUpdateWidget(covariant DictionaryHoverText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _invalidateAnnotation();
      _closePopup(refresh: false);
    }
    if (oldWidget.hoverEnabled && !widget.hoverEnabled) {
      _hoveredIndex = null;
      _hoveredContext = null;
      _closePopup(refresh: false);
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
    _popupHoverTimer?.cancel();
    for (final timer in _hideTimers) {
      timer.cancel();
    }
    _removeEntry();
    super.dispose();
  }

  /// Drops the annotation and every token key.
  ///
  /// Token keys are positional, so a changed line must never reuse a
  /// [BuildContext] from the previous line: that context can point at a
  /// different token (or be unmounted) and anchor the popup to the wrong word.
  void _invalidateAnnotation() {
    _annotation = null;
    _tokenKeys.clear();
    _lastLine = null;
    _lastMatchedIndex = -1;
    _hoveredIndex = null;
    _hoveredContext = null;
    _cancelHide();
  }

  Future<AnnotatedLine> _annotate(DictionaryService service) {
    final existing = _annotation;
    if (existing != null) {
      return existing;
    }
    final future = service.annotate(widget.text);
    _annotation = future;
    return future;
  }

  void _maybeShowDemo() {
    if (!mounted || _demoShown) {
      return;
    }
    _demoShown = true;
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) {
        return;
      }
      final service = _service;
      if (service == null) {
        _maybeShowDemoLater();
        return;
      }
      final token = _lastMatchedIndex >= 0
          ? _lastLine?.tokens[_lastMatchedIndex]
          : null;
      final key = _tokenKeys[_lastMatchedIndex]?.currentContext;
      if (token == null || token.match == null || key == null) {
        _maybeShowDemoLater();
        return;
      }
      if (!mounted || !key.mounted) {
        return;
      }
      _openPopup(token.match!, key);
    });
  }

  void _maybeShowDemoLater() {
    _demoShown = false;
    Future<void>.delayed(const Duration(milliseconds: 600), _maybeShowDemo);
  }

  bool _onHardwareKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) {
      return false;
    }
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.shiftLeft &&
        key != LogicalKeyboardKey.shiftRight) {
      return false;
    }
    if (!widget.hoverEnabled || !widget.requireShift) {
      return false;
    }
    final index = _hoveredIndex;
    final tokenContext = _hoveredContext;
    final token = index == null ? null : _lastLine?.tokens[index];
    final match = token?.match;
    if (match == null || tokenContext == null || !tokenContext.mounted) {
      return false;
    }
    if (_pinned || _activeMatch == match) {
      return false;
    }
    // Shift was pressed after the pointer already entered the token. The
    // MouseRegion onEnter callback already ran without Shift, so open the
    // lookup here as if the pointer entered while Shift was held.
    _cancelHide();
    _openPopup(match, tokenContext);
    return false;
  }

  void _onTokenEnter(
    int index,
    AnnotatedToken token,
    BuildContext tokenContext,
  ) {
    final hadHover = _hoveredIndex == index;
    _hoveredIndex = index;
    _hoveredContext = tokenContext;
    if (token.match == null || !widget.hoverEnabled) {
      return;
    }
    if (widget.requireShift && !hadHover) {
      setState(() {});
    }
    if (widget.requireShift && !HardwareKeyboard.instance.isShiftPressed) {
      return;
    }
    _cancelHide();
    if (_pinned) {
      return;
    }
    _openPopup(token.match!, tokenContext);
  }

  void _onTokenExit(int index, AnnotatedToken token) {
    if (_hoveredIndex == index) {
      _hoveredIndex = null;
      _hoveredContext = null;
      if (widget.requireShift) {
        setState(() {});
      }
    }
    if (_pinned || _activeMatch != token.match) {
      return;
    }
    _scheduleHide();
  }

  void _onTokenTap(AnnotatedToken token, BuildContext tokenContext) {
    if (!widget.hoverEnabled || !widget.tapEnabled) {
      return;
    }
    final match = token.match;
    if (match == null) {
      return;
    }
    if (_activeMatch == match && _pinned) {
      _closePopup();
      return;
    }
    _openPopup(match, tokenContext, pinned: true);
  }

  void _onTokenSecondaryTap(AnnotatedToken token) {
    final callback = widget.onShiftSecondaryTap;
    final match = token.match;
    if (callback == null || match == null) {
      return;
    }
    if (!HardwareKeyboard.instance.isShiftPressed) {
      return;
    }
    _closePopup(refresh: false);
    callback(match);
  }

  void _openPopup(
    DictionaryMatch match,
    BuildContext tokenContext, {
    bool pinned = false,
  }) {
    _cancelHide();
    final box = tokenContext.findRenderObject();
    if (box is! RenderBox || !box.hasSize) {
      return;
    }
    final overlay = Overlay.of(context, rootOverlay: true);
    final screen = MediaQuery.sizeOf(overlay.context);
    final position = box.localToGlobal(Offset.zero);
    final maxHeight = math.min<double>(560, screen.height - 24);
    const width = 390.0;
    const gap = 14.0;
    final tokenRight = position.dx + box.size.width;
    final tokenCenterY = position.dy + box.size.height / 2;
    final spaceRight = screen.width - tokenRight - gap - 8;
    final spaceLeft = position.dx - gap - 8;

    double left;
    double top;
    double popupHeight;
    if (spaceRight >= width) {
      // Side placement keeps the card off the pointer path and away from the
      // neighbouring tokens that the cursor has to cross.
      popupHeight = math.min(maxHeight, screen.height - 16);
      left = tokenRight + gap;
      top = tokenCenterY - popupHeight / 2;
    } else if (spaceLeft >= width) {
      popupHeight = math.min(maxHeight, screen.height - 16);
      left = position.dx - width - gap;
      top = tokenCenterY - popupHeight / 2;
    } else {
      left = (position.dx + box.size.width / 2 - width / 2)
          .clamp(8.0, math.max(8.0, screen.width - width - 8))
          .toDouble();
      final spaceAbove = position.dy - 20;
      final spaceBelow = screen.height - (position.dy + box.size.height) - 20;
      final showAbove = spaceAbove >= spaceBelow || spaceBelow < 220;
      final available = math.max<double>(
        220,
        showAbove ? spaceAbove : spaceBelow,
      );
      popupHeight = math.min(maxHeight, available);
      top = showAbove
          ? position.dy - popupHeight - gap
          : position.dy + box.size.height + gap;
    }
    left = left.clamp(8.0, math.max(8.0, screen.width - width - 8)).toDouble();
    top = top
        .clamp(8.0, math.max(8.0, screen.height - popupHeight - 8))
        .toDouble();

    _removeEntry();
    _activeMatch = match;
    _pinned = pinned;
    final generation = ++_entryGeneration;
    _entry = OverlayEntry(
      builder: (overlayContext) {
        final service = _service;
        if (service == null) {
          return const SizedBox.shrink();
        }
        return Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              width: width,
              child: Focus(
                autofocus: true,
                onKeyEvent: (node, event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.escape) {
                    _closePopup();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: MouseRegion(
                  onEnter: (_) => _onPopupEnter(generation),
                  onExit: (_) => _onPopupExit(generation),
                  child: DictionaryPopup(
                    match: match,
                    service: service,
                    maxHeight: popupHeight,
                    onClose: _closePopup,
                    onKnownChanged: () {
                      _refreshAfterClose = true;
                    },
                    onAddToDeck: widget.onAddToDeck == null
                        ? null
                        : () {
                            final match = _activeMatch;
                            _closePopup(refresh: false);
                            if (match != null) {
                              widget.onAddToDeck!(match);
                            }
                          },
                    onAskAi: widget.onAskAi == null
                        ? null
                        : () {
                            final match = _activeMatch;
                            _closePopup(refresh: false);
                            if (match != null) {
                              widget.onAskAi!(match);
                            }
                          },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    overlay.insert(_entry!);
    widget.onPopupOpened?.call();
    setState(() {});
  }

  void _onPopupEnter(int generation) {
    if (generation != _entryGeneration) {
      return;
    }
    _popupHovered = true;
    _popupHoverTimer?.cancel();
    // Do not cancel a pending hide immediately: a pointer that merely grazes
    // the popup on its way to the next token must not keep the old word alive.
    _popupHoverTimer = Timer(const Duration(milliseconds: 120), () {
      if (mounted && _popupHovered && generation == _entryGeneration) {
        _cancelHide();
      }
    });
  }

  void _onPopupExit(int generation) {
    if (generation != _entryGeneration) {
      return;
    }
    _popupHovered = false;
    _popupHoverTimer?.cancel();
    _popupHoverTimer = null;
    _scheduleHide();
  }

  void _scheduleHide() {
    if (_pinned) {
      return;
    }
    _cancelHide();
    _hideTimers.add(
      Timer(const Duration(milliseconds: 180), () {
        if (mounted && !_pinned) {
          _closePopup();
        }
      }),
    );
  }

  void _cancelHide() {
    for (final timer in _hideTimers) {
      timer.cancel();
    }
    _hideTimers.clear();
  }

  void _closePopup({bool refresh = true}) {
    _cancelHide();
    _removeEntry();
    _activeMatch = null;
    _pinned = false;
    if (refresh && _refreshAfterClose) {
      _refreshAfterClose = false;
      _invalidateAnnotation();
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _removeEntry() {
    _entryGeneration++;
    _popupHoverTimer?.cancel();
    _popupHoverTimer = null;
    _popupHovered = false;
    _entry?.remove();
    _entry = null;
  }

  @override
  Widget build(BuildContext context) {
    final asyncService = ref.watch(dictionaryServiceProvider);
    final service = asyncService.value;
    if (service == null) {
      return Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
      );
    }
    if (_service != service) {
      _service = service;
      _invalidateAnnotation();
      _demoShown = false;
    }

    return FutureBuilder<AnnotatedLine>(
      future: _annotate(service),
      builder: (context, snapshot) {
        final line = snapshot.data;
        if (line == null) {
          _lastLine = null;
          return Text(
            widget.text,
            style: widget.style,
            textAlign: widget.textAlign,
          );
        }
        _lastLine = line;
        if (widget.demo) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _maybeShowDemo();
            }
          });
        }
        return _buildLine(context, line);
      },
    );
  }

  Widget _buildLine(BuildContext context, AnnotatedLine line) {
    final spans = <InlineSpan>[];
    _lastMatchedIndex = -1;
    for (var index = 0; index < line.tokens.length; index++) {
      final token = line.tokens[index];
      final match = token.match;
      if (match == null) {
        spans.add(TextSpan(text: token.text));
        continue;
      }
      if (_lastMatchedIndex == -1) {
        _lastMatchedIndex = index;
      }
      final key = _tokenKeys.putIfAbsent(index, GlobalKey.new);
      final colors = context.andillo;
      final baseStyle = widget.style ?? DefaultTextStyle.of(context).style;
      final highlighted =
          widget.highlightExpression != null &&
          (match.matchedForm == widget.highlightExpression ||
              token.text == widget.highlightExpression);
      final tokenStyle = widget.showLookupStyle
          ? baseStyle.copyWith(
              color: highlighted
                  ? colors.primarySoft
                  : token.isKnown
                  ? (baseStyle.color ?? Colors.white).withValues(alpha: 0.55)
                  : baseStyle.color,
              fontWeight: highlighted ? FontWeight.w700 : baseStyle.fontWeight,
              backgroundColor: highlighted
                  ? colors.primary.withValues(alpha: 0.18)
                  : null,
              decoration: token.isKnown
                  ? TextDecoration.none
                  : TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationColor: baseStyle.color?.withValues(alpha: 0.45),
            )
          : baseStyle.copyWith(
              color: highlighted ? colors.primarySoft : baseStyle.color,
              fontWeight: highlighted ? FontWeight.w700 : baseStyle.fontWeight,
              backgroundColor: highlighted
                  ? colors.primary.withValues(alpha: 0.18)
                  : baseStyle.backgroundColor,
            );

      final hasFurigana = _shouldShowFurigana(token);
      final showHoverHighlight =
          widget.requireShift &&
          _hoveredIndex == index &&
          (_activeMatch == match || HardwareKeyboard.instance.isShiftPressed);
      final child = Builder(
        key: key,
        builder: (tokenContext) {
          final text = Text(token.text, style: tokenStyle);
          final content = hasFurigana
              ? _withFurigana(token, text, tokenStyle)
              : text;
          final tokenContent = showHoverHighlight
              ? Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      left: -2,
                      top: -1,
                      right: -2,
                      bottom: -1,
                      child: DecoratedBox(
                        key: ValueKey('dictionary-token-highlight-$index'),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    content,
                  ],
                )
              : content;
          return MouseRegion(
            cursor: widget.hoverEnabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onEnter: (_) => _onTokenEnter(index, token, tokenContext),
            onExit: (_) => _onTokenExit(index, token),
            child: widget.tapEnabled
                ? GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _onTokenTap(token, tokenContext),
                    onSecondaryTap: () => _onTokenSecondaryTap(token),
                    child: tokenContent,
                  )
                : tokenContent,
          );
        },
      );

      spans.add(
        WidgetSpan(
          alignment: hasFurigana
              ? PlaceholderAlignment.bottom
              : PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: child,
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (_) {
        _closePopup(refresh: false);
        return false;
      },
      child: MouseRegion(
        onExit: (_) => _scheduleHide(),
        child: Text.rich(
          TextSpan(style: widget.style, children: spans),
          textAlign: widget.textAlign,
          softWrap: true,
        ),
      ),
    );
  }

  bool _shouldShowFurigana(AnnotatedToken token) {
    final reading = token.reading;
    return widget.showFurigana &&
        reading != null &&
        reading.isNotEmpty &&
        reading != token.text &&
        token.text == token.match?.matchedForm;
  }

  Widget _withFurigana(AnnotatedToken token, Widget child, TextStyle style) {
    final reading = token.reading!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          reading,
          style: style.copyWith(
            fontSize: (style.fontSize ?? 14) * 0.5,
            height: 1,
            color: style.color?.withValues(alpha: 0.65),
          ),
        ),
        child,
      ],
    );
  }
}
