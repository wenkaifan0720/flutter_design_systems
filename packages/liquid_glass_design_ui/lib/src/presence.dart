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

  /// Heads for [goal] after [wait]: smoothed at [rate] (not at all where that is infinite), then, when given, through a spring of [stiff] and
  /// [damp].
  /// It keeps [keep] of the speed it has.
  void go(
    double goal, {
    required double wait,
    required double rate,
    double stiff = 0,
    double damp = 1,
    double keep = 1,
  }) {
    _wait = wait;
    _next = () {
      _rate = rate;
      _stiff = stiff;
      _damp = damp;
      _v *= keep;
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
      if (_rate.isInfinite) {
        _eased = _goal;
      } else {
        _easedV += (_rate * _rate * (_goal - _eased) - 2 * _rate * _easedV) * h;
        _eased += _easedV * h;
      }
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

  /// Whether it is at rest, as far as anyone can see.
  bool get settled =>
      _next == null && (_goal - x).abs() < 3e-3 && _v.abs() < 3e-2;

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
      _farLight = _Track(shown ? 1 : 0),
      _farWords = _Track(shown ? 1 : 0),
      _farSharp = _Track(shown ? 1 : 0),
      _close = _Track(shown ? 1 : 0),
      _clear = _Track(shown ? 1 : 0),
      _way = _Track(shown ? 1 : 0),
      _size = _Track(shown ? 1 : 0),
      _hand = _Track(shown ? 1 : 0),
      _reach = _Track(1) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final _Track _fade,
      _far,
      _farLight,
      _farWords,
      _farSharp,
      _close,
      _clear,
      _way,
      _size,
      _hand,
      _reach;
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

  /// Chooses [host], as its group does when the change begins; with [hand], it turns into [host] or out of it ([handed]). With [cross], glass
  /// that goes fades out in the time glass that comes fades in, as it does where rigid glass turns into other glass.
  void place(Object? host, {bool hand = false, bool cross = false}) {
    _host = host;
    _placed = true;
    if (host != null) _reach.put(1);
    if (cross && !_shown) {
      _far.go(0, wait: _frame, rate: _frostIn);
      _farLight.go(0, wait: _lightIn.$1, rate: _lightIn.$2);
      _farWords.go(0, wait: _wordsIn.$1, rate: _wordsIn.$2);
      _farSharp.go(0, wait: _sharpIn.$1, rate: _sharpIn.$2);
    }
    if (!hand || _handed) return;
    _handed = true;
    _hand.put(_shown ? 0 : 1);
    _turn(start: true);
  }

  /// Whether it turns into its [host] or out of it, as glass does that comes out of glass that goes meanwhile ([Glass.from]).
  bool get handed => _handed;
  bool _handed = false;

  /// How far glass that turns into other glass has come from the box of that one to its own, 0 to 1. It swings past a little.
  double get hand => _hand.x;

  // Glass that turns into other glass moves as SwiftUI's bouncy spring does, from the frame after the change as Apple's (turned back, at once, with half the speed it had), and what lies on the one it was is blurred away by 150 ms
  // while what lies on the one it becomes comes from 100 ms and is sharp by 280, as with two views of one glass effect ID.
  void _turn({bool start = false}) {
    start = start || _hand.settled;
    _hand.go(
      _shown ? 1 : 0,
      wait: start ? 1 / 60 : 0,
      rate: double.infinity,
      stiff: 12.566,
      damp: .7,
      keep: start ? 1 : .5,
    );
    _shown
        ? _clear.go(1, wait: .1, rate: 26.3)
        : _clear.go(0, wait: 0, rate: 31.6);
  }

  /// Whether it is there, or on its way.
  bool get shown => _shown;

  /// Whether it is neither fully there nor gone.
  bool get changing => _ticker.isActive;

  /// Whether nothing of it is left.
  bool get gone => !_shown && !changing;

  /// How opaque it is, 0 to 1.
  double get fade => _fade.x.clamp(0.0, 1.0);

  /// How much of the page it frosts in a group when no neighbour is near enough, 0 to 1: its glass is drawn that opaque, though without
  /// all its light ([farLight]). Coming it frosts the page before it lights up, going it loses its light first, as Apple's does.
  double get far => _far.x.clamp(0.0, 1.0);

  /// How much of its own light it has meanwhile, 0 to 1: its tone, its rim, the shade inside it and its shadow.
  double get farLight => _farLight.x.clamp(0.0, 1.0);

  /// How strong what lies on it is meanwhile, 0 to 1: it comes and goes with the frost, as Apple's does.
  double get farWords => _farWords.x.clamp(0.0, 1.0);

  /// How sharp what lies on it is meanwhile, 0 to 1: coming it is sharp last, going it blurs first.
  double get farSharp => _farSharp.x.clamp(0.0, 1.0);

  /// How much larger it is than its own size in a group when no neighbour is near enough, as a share of its sides up to 80 points.
  double get over => .21 * (1 - _close.x);

  /// How much of the group's spacing it reaches over when no neighbour is near enough, 0 to 1.
  double get reach => _reach.x.clamp(0.0, 1.0);

  /// How clear what lies on it is in a group, 0 to 1.
  double get clear => _clear.x.clamp(0.0, 1.0);

  /// How blurred what lies on its neighbour is meanwhile, in points.
  double get soft => 8 * math.max(_soft.x, 0);

  /// How large what lies on it is beside its own size, and the point that stays where it is meanwhile, from its middle.
  ({double scale, Offset about}) get sign => (scale: 1, about: Offset.zero);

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

  /// Whether it comes to rest at once ([GlassSteady]): then it and its neighbour swell round their middles, and rigid glass not at all.
  bool get steady => _steady;
  bool _steady = false;

  /// The side it and its neighbour grow from in this change, 0, .5 or 1 along each axis, as its group chose it when the change began:
  /// glass that moves across the middle of the group meanwhile keeps growing from the same side. Null until chosen.
  Offset? side;

  // How glass out of reach of other glass comes, in a group, from the frame after the change: its frost (waits, rates), then its light;
  // what lies on it comes with the frost, blurred, and is sharp last. Going, all set off on the frame after the change: what lies on it
  // blurs first and fades with the frost, and the light is gone before the frost.
  static const _frame = 1 / 60, _frostIn = 11.7, _frostOut = 15.5;
  static const _lightIn = (.05, 12.0), _lightOut = 22.0;
  static const _wordsIn = (_frame, 15.0), _wordsOut = (.05, 11.0);
  static const _sharpIn = (_frame, 11.0), _sharpOut = 18.0;

  /// Comes or goes, at once if [still]; [steady] where it comes to rest at once ([GlassSteady]).
  void go({required bool shown, bool still = false, bool steady = false}) {
    if (shown == _shown) return;
    _shown = shown;
    _steady = steady;
    // Turned back on its way, it goes back the way it came, to or from the same neighbour; glass that turns into other glass and is all
    // there, or all gone, starts afresh even while the last of its motion dies away.
    final back =
        changing &&
        _host != null &&
        !still &&
        (!_handed || fade > .01 && fade < .99);
    if (!back) {
      _host = null;
      side = null;
      _handed = false;
    }
    if (still) {
      for (final t in [
        _fade,
        _far,
        _farLight,
        _farWords,
        _farSharp,
        _close,
        _clear,
        _way,
        _size,
        _hand,
      ]) {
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
      _far.go(1, wait: _frame, rate: _frostIn);
      _farLight.go(1, wait: _lightIn.$1, rate: _lightIn.$2);
      _farWords.go(1, wait: _wordsIn.$1, rate: _wordsIn.$2);
      _farSharp.go(1, wait: _sharpIn.$1, rate: _sharpIn.$2);
      _close.go(1, wait: .0065, rate: 12.3);
      _clear.go(1, wait: .19, rate: 21);
      _way.go(1, wait: soon * .0962, rate: 28.87, stiff: 12.96, damp: .677);
      _size.go(1, wait: soon * .1629, rate: 97.1, stiff: 13.37, damp: .689);
      if (!steady) {
        _lean.push(
          .0319,
          wait: soon * .0404,
          rate: 21.6,
          stiff: 11.53,
          damp: .813,
        );
      }
    } else {
      _fade.go(0, wait: 0, rate: 13.41);
      _far.go(0, wait: _frame, rate: _frostOut);
      _farLight.go(0, wait: _frame, rate: _lightOut);
      _farWords.go(0, wait: _wordsOut.$1, rate: _wordsOut.$2);
      _farSharp.go(0, wait: _frame, rate: _sharpOut);
      _close.go(0, wait: .015, rate: 12.3);
      _clear.go(0, wait: .03, rate: 17);
      _way.go(0, wait: soon * .026, rate: 17.35);
      _size.go(0, wait: soon * .0257, rate: 20.57);
    }
    if (steady) {
      // Both swell by at most a twenty-eighth of their sides, once, and never swing back past them; neither leans.
      _wide.push(.0094, wait: .0156, rate: 28.87, stiff: 13.35, damp: 1);
      _high.push(.0094, wait: .0156, rate: 28.87, stiff: 13.35, damp: 1);
    } else {
      _wide.push(.037, wait: .0156, rate: 28.87, stiff: 13.35, damp: .404);
      _high.push(.034, wait: .0182, rate: 30.9, stiff: 14.49, damp: .465);
    }
    _soft.push(.2214, wait: 0, rate: 12.04, stiff: 16.1, damp: .505);
    // Turned back, glass that turns into other glass turns back at the speed it has.
    if (_handed) _turn();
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
      _farLight,
      _farWords,
      _farSharp,
      _close,
      _clear,
      _way,
      _size,
      _hand,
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
      _handed = false;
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

/// How far a pane of glass is one with the other glass of its union ([Glass.union]) while it joins it or parts from it.
///
/// Joining, its own glass goes at once and the union's springs over to it, swelling meanwhile; parting, the union's springs back and its own
/// grows again where it is, from a fifth of its size, as Apple's glassEffectUnion does. `doc/provenance.md` says where the numbers come from.
class GlassUnite extends ChangeNotifier {
  /// Starts out in no union.
  GlassUnite(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final _Track _joined = _Track(0),
      _swell = _Track(0),
      _grow = _Track(1),
      _own = _Track(1);
  Object? _key;
  bool _parting = false;

  /// The union it is in, or the one it parts from while it does.
  Object? get key => _key;

  /// Whether it parts from [key].
  bool get parting => _parting;

  /// How far it is one with the rest of its union, 0 to 1. It swings past a little.
  double get joined => _joined.x;

  /// How much larger the union's glass is meanwhile, as a share of its sides up to 80 points.
  double get swell => _swell.x;

  /// How much of its size its own glass has while it parts, above the fifth that it starts with. It swings past 1 a little.
  double get grow => _grow.x;

  /// How much of its own tint its glass has while it parts: it starts in the tint of the union's glass.
  double get own => _own.x;

  /// Whether it is on its way.
  bool get changing => _ticker.isActive;

  // Apple's union, filmed: the move goes as a spring from about the second frame, a little past; the swell is the one
  // glass has where it comes out of other glass ([GlassPresence.wide]). With less motion it glides there without the swell, and glass that parts
  // is all there at once.
  static const _join = (wait: .021, stiff: 12.91, damp: .703),
      _part = (wait: .018, stiff: 12.76, damp: .691),
      _calm = (wait: .027, stiff: 13.87, damp: 1.047);

  /// Goes from union [from] to union [to], either of which may be none; at once if [still], without a swell if [calm].
  void go({
    required Object? from,
    required Object? to,
    bool calm = false,
    bool still = false,
  }) {
    if (from == to) return;
    final parting = to == null;
    // Turned back, it goes back from where it is, at the speed it has; into another union it comes afresh.
    final back = changing && _key == (to ?? from);
    if (!back) _joined.put(parting ? 1 : 0);
    _key = to ?? from;
    _parting = parting;
    if (still) {
      _joined.put(parting ? 0 : 1);
      _swell.put(0);
      _grow.put(1);
      _own.put(1);
      _ticker.stop();
      if (parting) _key = null;
      _parting = false;
      return notifyListeners();
    }
    final way = calm ? _calm : (parting ? _part : _join);
    _joined.go(
      parting ? 0 : 1,
      wait: way.wait,
      rate: double.infinity,
      stiff: way.stiff,
      damp: way.damp,
    );
    if (!calm) {
      parting
          ? _swell.push(
              .0322,
              wait: .0155,
              rate: 36.27,
              stiff: 13.13,
              damp: .302,
            )
          : _swell.push(
              .0375,
              wait: .0183,
              rate: 26.71,
              stiff: 14.92,
              damp: .455,
            );
    }
    // Its own glass, given up while it joined, grows again from a fifth.
    if (parting && !calm) {
      _grow
        ..put(0)
        ..go(1, wait: 0, rate: 64.41, stiff: 16.81, damp: .498);
    } else {
      _grow.put(1);
    }
    // And it turns from the union's tint to its own on the spring of the frame's way, as Apple's does.
    if (parting) {
      _own
        ..put(0)
        ..go(1, wait: 0, rate: double.infinity, stiff: 12.05, damp: .766);
    } else {
      _own.put(1);
    }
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
    for (final t in [_joined, _swell, _grow, _own]) {
      busy = t.step(dt) || busy;
    }
    if (!busy) {
      _ticker.stop();
      if (_parting) _key = null;
      _parting = false;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
