import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

// A value that follows its goal through two smoothing steps and, where it has one, a spring. Times in seconds.
class _Track {
  _Track(this.x) : _goal = x, _eased = x;

  double x, _goal, _eased;
  double _v = 0, _easedV = 0, _wait = 0;
  double Function()? _next;
  double _rate = 1, _stiff = 0, _damp = 1;

  /// Heads for [goal] after [wait]: smoothed at [rate], then, when given, through a spring of [stiff] and [damp].
  void go(
    double goal, {
    required double wait,
    required double rate,
    double stiff = 0,
    double damp = 1,
  }) {
    _wait = wait;
    _next = () {
      _rate = rate;
      _stiff = stiff;
      _damp = damp;
      // The new way starts from where the value is, at the speed it has.
      _eased = x;
      _easedV = stiff == 0 ? _v : 0;
      return goal;
    };
  }

  /// Pushes it away from rest once; it swings back by itself.
  void push(
    double strength, {
    required double wait,
    required double rate,
    required double stiff,
    required double damp,
  }) {
    _wait = wait;
    _next = () {
      _rate = rate;
      _stiff = stiff;
      _damp = damp;
      _easedV = strength * rate * rate;
      return 0;
    };
  }

  // The longest step, in seconds, the springs are worked out in.
  static const _unit = .001;

  /// Puts it at [value], to stay there.
  void put(double value) {
    x = _goal = _eased = value;
    _v = _easedV = 0;
    _next = null;
  }

  /// Moves on by [dt]; whether it is still moving.
  bool step(double dt) {
    final next = _next;
    if (next != null && (_wait -= dt) <= 0) {
      _goal = next();
      _next = null;
      dt = -_wait;
    } else if (next != null && _still) {
      return true;
    }
    if (_still) return false;
    for (var left = dt; left > 1e-9; left -= _unit) {
      final h = math.min(left, _unit);
      _easedV += (_rate * _rate * (_goal - _eased) - 2 * _rate * _easedV) * h;
      _eased += _easedV * h;
      if (_stiff == 0) {
        x = _eased;
        _v = _easedV;
      } else {
        _v += (_stiff * _stiff * (_eased - x) - 2 * _damp * _stiff * _v) * h;
        x += _v * h;
      }
    }
    if (_still) {
      x = _eased = _goal;
      _v = _easedV = 0;
    }
    return _next != null || !_still;
  }

  bool get _still =>
      (_goal - x).abs() < 5e-4 &&
      (_goal - _eased).abs() < 5e-4 &&
      _v.abs() < 5e-3 &&
      _easedV.abs() < 5e-3;
}

/// How far a pane of glass is there while it comes and goes.
///
/// By itself glass fades. In a group it comes out of a neighbour and goes back into it, and both swell and lean over meanwhile.
/// `doc/provenance.md` says where the numbers come from.
class GlassPresence extends ChangeNotifier {
  /// Starts out there, or not.
  GlassPresence(TickerProvider vsync, {required bool shown})
    : _shown = shown,
      _fade = _Track(shown ? 1 : 0),
      _far = _Track(shown ? 1 : 0),
      _close = _Track(shown ? 1 : 0),
      _clear = _Track(shown ? 1 : 0),
      _way = _Track(shown ? 1 : 0),
      _size = _Track(shown ? 1 : 0),
      _reach = _Track(1) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final _Track _fade, _far, _close, _clear, _way, _size, _reach;
  final _Track _wide = _Track(0),
      _high = _Track(0),
      _lean = _Track(0),
      _soft = _Track(0);
  bool _shown;

  /// The neighbour it comes out of or goes into. There may be none.
  Object? get host => _host;
  Object? _host;

  /// Whether [host] has been chosen for this change.
  bool get placed => _placed;
  bool _placed = true;

  /// Chooses [host], as its group does when the change begins.
  void place(Object? host) {
    _host = host;
    _placed = true;
    if (host != null) _reach.put(1);
  }

  /// Whether it is there, or on its way.
  bool get shown => _shown;

  /// Whether it is neither fully there nor gone.
  bool get changing => _ticker.isActive;

  /// Whether nothing of it is left.
  bool get gone => !_shown && !changing;

  /// How opaque it is, 0 to 1.
  double get fade => _fade.x.clamp(0.0, 1.0);

  /// How opaque it is in a group when no neighbour is near enough, 0 to 1.
  double get far => _far.x.clamp(0.0, 1.0);

  /// How much larger it is than its own size in a group when no neighbour is near enough, as a share of its sides up to 80 points.
  double get over => .21 * (1 - _close.x);

  /// How much of the group's spacing it reaches over when no neighbour is near enough, 0 to 1.
  double get reach => _reach.x.clamp(0.0, 1.0);

  /// How clear what lies on it is in a group, 0 to 1.
  double get clear => _clear.x.clamp(0.0, 1.0);

  /// How blurred what lies on its neighbour is meanwhile, in points.
  double get soft => 8 * math.max(_soft.x, 0);

  /// How far it has come from its neighbour to its own place. It swings past 1 a little.
  double get way => _way.x;

  /// How much of its size it has, above the fifth that it starts with. It swings past 1 a little.
  double get size => _size.x;

  /// How much wider and higher it and its neighbour are, as shares of its sides up to 80 points.
  double get wide => _wide.x;

  /// See [wide].
  double get high => _high.x;

  /// How far both lean over to its side, as a share of the way between their middles.
  double get lean => _lean.x;

  /// The side it and its neighbour grow from in this change, 0, .5 or 1 along each axis, as its group chose it when the change began:
  /// glass that moves across the middle of the group meanwhile keeps growing from the same side. Null until chosen.
  Offset? side;

  /// Comes or goes, at once if [still].
  void go({required bool shown, bool still = false}) {
    if (shown == _shown) return;
    _shown = shown;
    // Turned back on its way, it goes back the way it came, to or from the same neighbour.
    final back = changing && _host != null && !still;
    if (!back) {
      _host = null;
      side = null;
    }
    if (still) {
      for (final t in [_fade, _far, _close, _clear, _way, _size]) {
        t.put(shown ? 1 : 0);
      }
      _reach.put(1);
      for (final t in [_wide, _high, _lean, _soft]) {
        t.put(0);
      }
      _ticker.stop();
      _placed = true;
      return notifyListeners();
    }
    _placed = back;
    if (!back) _reach.put(0);
    // Turned back, it turns at once, at the speed it has.
    final soon = back ? 0.0 : 1.0;
    if (shown) {
      _reach.go(1, wait: .62, rate: 14);
      _fade.go(1, wait: 0, rate: 13.06);
      _far.go(1, wait: .1045, rate: 11.7);
      _close.go(1, wait: .0065, rate: 12.3);
      _clear.go(1, wait: .19, rate: 21);
      _way.go(1, wait: soon * .0962, rate: 28.87, stiff: 12.96, damp: .677);
      _size.go(1, wait: soon * .1629, rate: 97.1, stiff: 13.37, damp: .689);
      _lean.push(
        .0319,
        wait: soon * .0404,
        rate: 21.6,
        stiff: 11.53,
        damp: .813,
      );
    } else {
      _fade.go(0, wait: 0, rate: 13.41);
      _far.go(0, wait: .026, rate: 29.2);
      _close.go(0, wait: .015, rate: 12.3);
      _clear.go(0, wait: .03, rate: 17);
      _way.go(0, wait: soon * .026, rate: 17.35);
      _size.go(0, wait: soon * .0257, rate: 20.57);
    }
    _wide.push(.037, wait: .0156, rate: 28.87, stiff: 13.35, damp: .404);
    _high.push(.034, wait: .0182, rate: 30.9, stiff: 14.49, damp: .465);
    _soft.push(.2214, wait: 0, rate: 12.04, stiff: 16.1, damp: .505);
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
    notifyListeners();
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    var busy = false;
    for (final t in [
      _fade,
      _far,
      _close,
      _clear,
      _way,
      _size,
      _reach,
      _wide,
      _high,
      _lean,
      _soft,
    ]) {
      busy = t.step(dt) || busy;
    }
    if (!busy) {
      _ticker.stop();
      _host = null;
      _placed = true;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
