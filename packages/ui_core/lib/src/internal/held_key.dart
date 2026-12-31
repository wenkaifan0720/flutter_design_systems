/// Tells the press of a key from its repeats while it is held. Inside ui_core;
/// not exported.
library;

import 'package:flutter/services.dart';

/// Tells whether a key was already down before a widget opened, so that holding
/// Enter to open a menu doesn't also press its first item.
class RawHeldKey {
  static final Set<LogicalKeyboardKey> _presses = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.gameButtonA,
  };

  // The key that is only still down, in the event that is dealt with now.
  static LogicalKeyboardKey? _repeating;

  static bool _hear(KeyEvent event) {
    _repeating = event is KeyRepeatEvent && _presses.contains(event.logicalKey)
        ? event.logicalKey
        : null;
    return false;
  }

  /// Hears the keys from now on, before what has the focus does. A control that
  /// asks for [repeats] calls it first; once is enough, more does no harm.
  static void listen() => HardwareKeyboard.instance
    ..removeHandler(_hear)
    ..addHandler(_hear);

  /// Whether what is asked for now comes from Enter, Space or another key that
  /// presses buttons, and that key is only still down.
  static bool get repeats =>
      _repeating != null &&
      HardwareKeyboard.instance.logicalKeysPressed.contains(_repeating);

  final Set<LogicalKeyboardKey> _down = {};

  /// Call this when the widget opens.
  void reset() => _down.clear();

  /// Whether [event] is the repeat of a key that was already down. Call it for
  /// every event.
  bool isFromBefore(KeyEvent event) {
    final key = event.logicalKey;
    if (!_presses.contains(key)) return false;
    switch (event) {
      case KeyDownEvent():
        _down.add(key);
      case KeyUpEvent():
        _down.remove(key);
      case KeyRepeatEvent():
        return !_down.contains(key);
    }
    return false;
  }
}
