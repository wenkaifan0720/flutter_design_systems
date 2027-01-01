import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

/// Drags to the side with two fingers on a trackpad in a browser, or with a
/// wheel that tilts. A browser sends them as scrolling; elsewhere two fingers
/// are a pan, which a drag recognizer hears by itself.
///
/// Scrolling has no end of its own, and on a Mac it runs on for about a second
/// after the fingers have lifted, always slower. So a drag ends when it only
/// gets slower, or when nothing has come for a moment, and what runs on after
/// that moves nothing.
class WheelDrag {
  /// Calls [onStart], [onUpdate] with the way in pixels, and [onEnd] with the
  /// speed in pixels a second.
  WheelDrag({
    required this.canStart,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
  });

  /// Whether a drag this way, less than 0 to the left, moves something.
  final bool Function(double way) canStart;

  /// The fingers have set off to the side.
  final VoidCallback onStart;

  /// They went on by so many pixels.
  final ValueChanged<double> onUpdate;

  /// They let go, at so many pixels a second.
  final ValueChanged<double> onEnd;

  static const _moment = Duration(milliseconds: 100);

  // How often in a row it has to get slower.
  static const _slower = 6;

  _Run _run = _Run.none;
  Timer? _over;
  Duration _since = Duration.zero;
  double _last = 0, _fastest = 0, _speed = 0;
  int _falls = 0;

  /// Hears [event], and keeps it from the list and from the browser, which
  /// would go a page back, while it drags.
  void handle(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final way = _way(event);
    // Aslant by half a right angle counts as to the side, as on an iPad, but
    // doesn't take what already scrolls.
    final dx = way.dx.abs(), dy = way.dy.abs();
    final aside = dx > dy || dx == dy && dx > 0 && _run != _Run.scrolls;
    switch (_run) {
      case _Run.none || _Run.scrolls:
        if (!aside || !canStart(-way.dx)) {
          // It began as scrolling and stays that until it has stopped.
          if (way.dy != 0) _is(_Run.scrolls);
          return;
        }
        if (_run == _Run.scrolls && way.dx.abs() < 4) return;
      case _Run.drags || _Run.runsOn:
    }
    GestureBinding.instance.pointerSignalResolver.register(event, _move);
  }

  // Shift turns a wheel to the side. A Mac does it by itself.
  static Offset _way(PointerScrollEvent event) {
    final way = event.scrollDelta;
    return way.dx == 0 && HardwareKeyboard.instance.isShiftPressed
        ? Offset(way.dy, 0)
        : way;
  }

  void _is(_Run run) {
    _run = run;
    _over?.cancel();
    _over = Timer(_moment, _stopped);
  }

  void _move(PointerSignalEvent event) {
    final way = -_way(event as PointerScrollEvent).dx,
        fast = way.abs(),
        time = (event.timeStamp - _since).inMicroseconds / 1e6;
    event.respond(allowPlatformDefault: false);
    _since = event.timeStamp;
    if (_run == _Run.runsOn) {
      final again =
          fast > 2 && (way.sign != _last.sign || fast > _last.abs() * 1.3 + 2);
      if (!again || !canStart(way)) {
        _last = way;
        return _is(_Run.runsOn);
      }
    }
    if (_run != _Run.drags) {
      _falls = 0;
      _last = _fastest = _speed = 0;
      onStart();
    }
    _is(_Run.drags);
    onUpdate(way);
    _speed = time > 0 && time < .1 ? way / time : 0;
    _falls = way.sign == _last.sign && fast <= _last.abs() ? _falls + 1 : 0;
    _fastest = _falls == 0 ? fast : math.max(_fastest, fast);
    _last = way;
    if (_falls >= _slower && fast < _fastest * .85) {
      _is(_Run.runsOn);
      onEnd(_speed);
    }
  }

  void _stopped() {
    final drags = _run == _Run.drags;
    _run = _Run.none;
    if (drags) onEnd(0);
  }

  /// Ends it without a word.
  void dispose() => _over?.cancel();
}

enum _Run {
  none,
  scrolls,
  drags,
  // The fingers have lifted.
  runsOn,
}
