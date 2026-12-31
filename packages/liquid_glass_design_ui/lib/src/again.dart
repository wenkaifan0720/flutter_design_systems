import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// How long something that is held waits before it acts once more, after it has acted so many [times] in this hold.
///
/// Apple's, by the clock of an app (SwiftUI's repeating button and its stepper, iOS 27.2): .5 s after the touch and every .5 s, after the fifth
/// time, a stepper's sixth ([slow]), every .1 s, and after the twentieth every .05 s.
Duration againAfter(int times, {int slow = 5}) => Duration(
  milliseconds: times < slow
      ? 500
      : times < 20
      ? 100
      : 50,
);

/// Presses a button again and again while a finger, a mouse, Space or Enter holds it, as [againAfter] says.
///
/// The button hands its [press] over, and gives its RawButton [tap], [follow] and [key], with a Listener round it for [down] and [up].
class Again {
  /// Creates it for a button that does [press] now, or nothing while that is null.
  Again(this.press);

  /// What the button does at the moment.
  final VoidCallback? Function() press;

  // How many times it has acted in this hold, the press that a key begins with aside.
  int _times = 0;
  Timer? _next;
  int? _pointer;
  bool _pressed = false;
  LogicalKeyboardKey? _key;
  FocusNode? _node;

  static final _keys = {
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
  };

  // Slid off or taken by a page that scrolls, a button isn't pressed any more. A key that went up elsewhere is no longer down.
  bool get _held => _key == null
      ? _pressed
      : _node!.hasFocus &&
            HardwareKeyboard.instance.logicalKeysPressed.contains(_key);

  void _start() {
    _next?.cancel();
    _times = 0;
    _next = Timer(againAfter(0), _act);
  }

  void _stop() {
    _next?.cancel();
    _next = null;
  }

  void _act() {
    final press = this.press();
    if (!_held || press == null) return _stop();
    _next = Timer(againAfter(++_times), _act);
    press();
  }

  /// What the button does once it is let go, or a screen reader or a key presses it: nothing more if it has acted while it was held.
  void tap() {
    if (_times == 0) press()?.call();
  }

  /// A finger or a mouse comes down on it.
  void down(PointerDownEvent event) {
    if (_pointer != null ||
        event.kind == PointerDeviceKind.mouse &&
            event.buttons != kPrimaryMouseButton) {
      return;
    }
    _pointer = event.pointer;
    _start();
  }

  /// It lifts, or something else takes it.
  void up(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _stop();
    // The button's tap comes with this same event.
    scheduleMicrotask(() {
      if (_pointer == null) _times = 0;
    });
  }

  /// The button's states have changed: slid off it, a finger holds it no more, and back on it, it does as if it had just come down.
  void follow(Set<WidgetState> states) {
    final pressed = states.contains(WidgetState.pressed);
    if (pressed == _pressed) return;
    _pressed = pressed;
    if (_pointer == null) return;
    if (!pressed) {
      _stop();
    } else if (_next == null) {
      _start();
    }
  }

  /// A key goes down or up while the button has the keyboard. The first press is the button's own; the keyboard's repeats are left out.
  KeyEventResult key(FocusNode node, KeyEvent event) {
    if (!_keys.contains(event.logicalKey)) return KeyEventResult.ignored;
    if (event is KeyRepeatEvent) return KeyEventResult.handled;
    if (event is KeyDownEvent) {
      _key = event.logicalKey;
      _node = node;
      _start();
    } else if (event.logicalKey == _key) {
      _key = null;
      _stop();
      _times = 0;
    }
    return KeyEventResult.ignored;
  }

  /// The button is gone.
  void dispose() => _stop();
}
