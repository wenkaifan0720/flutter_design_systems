import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// Finds moments in which nobody is doing anything, for work that would be felt otherwise.
class Lull {
  /// Starts to listen. [dispose] ends it.
  Lull() {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    HardwareKeyboard.instance.addHandler(_key);
  }

  // Ours, in ms: it looks every 50; a lull is 400 with nobody doing anything, and frames still being drawn hold it off for 3000 at most.
  static const _step = 50, _still = 400, _moving = 3000;

  final _held = <int>{};

  // How long ago somebody last did something, in ms.
  var _quiet = _still;

  void _pointer(PointerEvent event) {
    switch (event) {
      case PointerHoverEvent() ||
          PointerEnterEvent() ||
          PointerExitEvent() ||
          PointerAddedEvent() ||
          PointerRemovedEvent():
        return;
      case PointerDownEvent() || PointerPanZoomStartEvent():
        _held.add(event.pointer);
      case PointerUpEvent() || PointerCancelEvent() || PointerPanZoomEndEvent():
        _held.remove(event.pointer);
      default:
    }
    _quiet = 0;
  }

  bool _key(KeyEvent event) {
    _quiet = 0;
    return false;
  }

  /// Comes back once nothing has been pressed, scrolled or typed for a moment and what that set in motion has come to rest. Where something
  /// never rests, such as a spinner, it doesn't wait for that longer than three seconds.
  Future<void> next() async {
    do {
      await Future<void>.delayed(const Duration(milliseconds: _step));
      _quiet += _step;
    } while (_held.isNotEmpty ||
        _quiet < _still ||
        (_quiet < _moving && SchedulerBinding.instance.hasScheduledFrame));
  }

  /// Stops listening.
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    HardwareKeyboard.instance.removeHandler(_key);
  }
}
