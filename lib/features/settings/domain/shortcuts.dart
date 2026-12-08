import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum ShortcutAction {
  reveal('reveal', 'Show answer'),
  again('again', 'Again'),
  hard('hard', 'Hard'),
  good('good', 'Good'),
  easy('easy', 'Easy'),
  undo('undo', 'Undo');

  ShortcutAction(this.value, this.label);

  final String value;
  final String label;

  static ShortcutAction fromValue(String value) {
    return ShortcutAction.values.firstWhere(
      (action) => action.value == value,
      orElse: () => ShortcutAction.reveal,
    );
  }
}

class ShortcutMap {
  const ShortcutMap(this.bindings);

  factory ShortcutMap.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return defaults;
    }
    final bindings = Map<ShortcutAction, String>.from(defaults.bindings);
    for (final entry in json.entries) {
      if (entry.value is String) {
        bindings[ShortcutAction.fromValue(entry.key)] = entry.value as String;
      }
    }
    return ShortcutMap(bindings);
  }

  final Map<ShortcutAction, String> bindings;

  static const defaults = ShortcutMap({
    ShortcutAction.reveal: 'space',
    ShortcutAction.again: '1',
    ShortcutAction.hard: '2',
    ShortcutAction.good: '3',
    ShortcutAction.easy: '4',
    ShortcutAction.undo: 'ctrl+z',
  });

  String binding(ShortcutAction action) =>
      bindings[action] ?? defaults.bindings[action]!;

  ShortcutMap withBinding(ShortcutAction action, String binding) {
    final next = Map<ShortcutAction, String>.from(bindings);
    next[action] = binding;
    return ShortcutMap(next);
  }

  ShortcutAction? conflict(String binding, {ShortcutAction? ignore}) {
    final clean = binding.toLowerCase();
    for (final entry in bindings.entries) {
      if (entry.key == ignore) {
        continue;
      }
      if (entry.value.toLowerCase() == clean) {
        return entry.key;
      }
    }
    return null;
  }

  Map<String, String> toJson() => {
    for (final entry in bindings.entries) entry.key.value: entry.value,
  };

  SingleActivator activator(ShortcutAction action) {
    return activatorFor(binding(action));
  }

  static SingleActivator activatorFor(String binding) {
    final parts = binding.toLowerCase().split('+');
    final key = parts.last;
    final control = parts.contains('ctrl') || parts.contains('control');
    final shift = parts.contains('shift');
    final alt = parts.contains('alt');
    return SingleActivator(_key(key), control: control, shift: shift, alt: alt);
  }

  static LogicalKeyboardKey _key(String value) {
    if (value == 'space') {
      return LogicalKeyboardKey.space;
    }
    if (RegExp(r'^[0-9]$').hasMatch(value)) {
      return switch (value) {
        '0' => LogicalKeyboardKey.digit0,
        '1' => LogicalKeyboardKey.digit1,
        '2' => LogicalKeyboardKey.digit2,
        '3' => LogicalKeyboardKey.digit3,
        '4' => LogicalKeyboardKey.digit4,
        '5' => LogicalKeyboardKey.digit5,
        '6' => LogicalKeyboardKey.digit6,
        '7' => LogicalKeyboardKey.digit7,
        '8' => LogicalKeyboardKey.digit8,
        _ => LogicalKeyboardKey.digit9,
      };
    }
    if (RegExp(r'^[a-z]$').hasMatch(value)) {
      return switch (value) {
        'a' => LogicalKeyboardKey.keyA,
        'b' => LogicalKeyboardKey.keyB,
        'c' => LogicalKeyboardKey.keyC,
        'd' => LogicalKeyboardKey.keyD,
        'e' => LogicalKeyboardKey.keyE,
        'f' => LogicalKeyboardKey.keyF,
        'g' => LogicalKeyboardKey.keyG,
        'h' => LogicalKeyboardKey.keyH,
        'i' => LogicalKeyboardKey.keyI,
        'j' => LogicalKeyboardKey.keyJ,
        'k' => LogicalKeyboardKey.keyK,
        'l' => LogicalKeyboardKey.keyL,
        'm' => LogicalKeyboardKey.keyM,
        'n' => LogicalKeyboardKey.keyN,
        'o' => LogicalKeyboardKey.keyO,
        'p' => LogicalKeyboardKey.keyP,
        'q' => LogicalKeyboardKey.keyQ,
        'r' => LogicalKeyboardKey.keyR,
        's' => LogicalKeyboardKey.keyS,
        't' => LogicalKeyboardKey.keyT,
        'u' => LogicalKeyboardKey.keyU,
        'v' => LogicalKeyboardKey.keyV,
        'w' => LogicalKeyboardKey.keyW,
        'x' => LogicalKeyboardKey.keyX,
        'y' => LogicalKeyboardKey.keyY,
        _ => LogicalKeyboardKey.keyZ,
      };
    }
    return switch (value) {
      'enter' => LogicalKeyboardKey.enter,
      'escape' => LogicalKeyboardKey.escape,
      'tab' => LogicalKeyboardKey.tab,
      'arrowup' => LogicalKeyboardKey.arrowUp,
      'arrowdown' => LogicalKeyboardKey.arrowDown,
      'arrowleft' => LogicalKeyboardKey.arrowLeft,
      'arrowright' => LogicalKeyboardKey.arrowRight,
      _ => LogicalKeyboardKey.space,
    };
  }

  static String capture(KeyEvent event) {
    final key = event.logicalKey.keyLabel.isEmpty
        ? event.logicalKey.debugName ?? ''
        : event.logicalKey.keyLabel;
    final buffer = StringBuffer();
    if (HardwareKeyboard.instance.isControlPressed) {
      buffer.write('ctrl+');
    }
    if (HardwareKeyboard.instance.isShiftPressed) {
      buffer.write('shift+');
    }
    if (HardwareKeyboard.instance.isAltPressed) {
      buffer.write('alt+');
    }
    buffer.write(key.toLowerCase());
    return buffer.toString();
  }
}
