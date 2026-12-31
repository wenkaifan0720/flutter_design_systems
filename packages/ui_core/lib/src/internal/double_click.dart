import 'dart:async';

import 'package:flutter/gestures.dart';

/// Tells the second click of a double click by the mouse, without holding back
/// the first.
class DoubleClick {
  Object? _clicked;
  Timer? _timer;

  /// Whether the click on [target] is the second one of a double click.
  bool isSecond(Object target, {required bool mouse}) {
    final second = mouse && _clicked == target;
    cancel();
    if (mouse && !second) {
      _clicked = target;
      _timer = Timer(kDoubleTapTimeout, () => _clicked = null);
    }
    return second;
  }

  /// Forgets the first click.
  void cancel() {
    _clicked = null;
    _timer?.cancel();
  }
}
