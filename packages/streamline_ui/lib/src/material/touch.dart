// The live state a Streamline part paints from. Internal.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// The mouse pointer over a part, for the lamp's reflection: where it is,
/// exactly, and how far the reflection has faded in (0..1: in within 80 ms,
/// out within 150 ms; at once with Reduce Motion). A mouse only: a finger
/// gives the press. It ticks only while fading.
class Touch extends ChangeNotifier {
  /// The pointer over a part ticking on [vsync].
  Touch(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;

  /// The pointer, in the part's coordinates.
  Offset pos = Offset.zero;

  /// How far the reflection has faded in.
  double hover = 0;

  /// Reduce Motion: the reflection comes and goes at once.
  bool still = false;

  /// The part this one lies on (a window under its key): while the pointer is
  /// over this one, that one shows no reflection, so there is only ever one.
  Touch? behind;

  bool _inside = false;
  int _covers = 0;
  Duration? _last;

  bool get _shown => _inside && _covers == 0;

  void _cover(int by) {
    _covers += by;
    if (_inside) _kick();
  }

  /// The pointer came over the part.
  void enter(PointerEvent e) {
    if (e.kind != PointerDeviceKind.mouse) return;
    aim(e.localPosition);
  }

  /// The pointer moved over the part.
  void move(PointerEvent e) {
    if (!_inside) return;
    aim(e.localPosition);
  }

  /// The pointer left the part.
  void exit(PointerEvent e) => leave();

  /// The reflection at [local], in the part's coordinates: a mouse is over
  /// the part, or over the control round it.
  void aim(Offset local) {
    pos = local;
    if (_inside) {
      notifyListeners();
      return;
    }
    _inside = true;
    behind?._cover(1);
    _kick();
  }

  /// The mouse has left the part and the control round it.
  void leave() {
    if (!_inside) return;
    _inside = false;
    behind?._cover(-1);
    _kick();
  }

  void _kick() {
    if (still) {
      _ticker.stop();
      hover = _shown ? 1 : 0;
      notifyListeners();
      return;
    }
    if (!_ticker.isActive) {
      _last = null;
      _ticker.start();
    }
  }

  void _tick(Duration now) {
    final dt = _last == null ? 1 / 60 : (now - _last!).inMicroseconds / 1e6;
    _last = now;
    hover = _shown
        ? math.min(1.0, hover + dt / 0.08)
        : math.max(0.0, hover - dt / 0.15);
    if (hover == (_shown ? 1.0 : 0.0)) _ticker.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    if (_inside) behind?._cover(-1);
    _ticker.dispose();
    super.dispose();
  }
}

/// A part's state as its painter reads it: each 0..1, animated.
@immutable
class PV {
  /// A state with the given values.
  const PV({
    this.press = 0,
    this.focus = 0,
    this.on = 0,
    this.enabled = true,
    this.touch,
  });

  /// Pressed in, by a pointer or a key.
  final double press;

  /// The keyboard focus is on it: the lamp behind is lit.
  final double focus;

  /// Latched, chosen or switched on.
  final double on;

  /// Whether it takes input.
  final bool enabled;

  /// The mouse pointer over it, for its reflection; null where it has none.
  final Touch? touch;

  /// At rest: nothing pressed, focused or on.
  static const rest = PV();
}
