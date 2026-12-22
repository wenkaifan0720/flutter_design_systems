import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// How glass answers a finger. Each number is a share of the full answer: 0 leaves it out, 1 is the measured amount.
@immutable
class GlassTouch {
  /// Answers as a button does.
  const GlassTouch({
    this.growth = 1,
    this.stretch = 1,
    this.light = 1,
    @Deprecated(_evenly) this.lingers = true,
  });

  /// Answers as a bar does that has controls on it.
  const GlassTouch.bar({
    this.growth = 1,
    this.stretch = 1.1,
    this.light = .85,
    @Deprecated(_evenly) this.lingers = false,
  });

  static const _evenly = 'It does nothing: the light comes and goes evenly.';

  /// How much the glass, with what is on it, grows under a finger.
  final double growth;

  /// How far it stretches after a finger that pulls at it.
  final double stretch;

  /// How brightly it lights up around the finger.
  final double light;

  /// Whether it stayed bright for a moment after the finger had left.
  @Deprecated(_evenly)
  final bool lingers;

  @override
  bool operator ==(Object other) =>
      other is GlassTouch &&
      other.growth == growth &&
      other.stretch == stretch &&
      other.light == light;

  @override
  int get hashCode => Object.hash(growth, stretch, light);
}

/// Where a touched pane is and how it is lit, at one moment.
@immutable
class GlassPose {
  /// Creates a pose.
  const GlassPose({
    this.scaleX = 1,
    this.scaleY = 1,
    this.shift = Offset.zero,
    this.lift = 0,
    this.light = 0,
    this.spread = 1,
    this.finger = Offset.zero,
    this.through = 0,
  });

  /// Untouched.
  static const rest = GlassPose();

  /// Its size against its size at rest.
  final double scaleX, scaleY;

  /// How far its middle has moved, in points.
  final Offset shift;

  /// Brightness added all over, 0 to 1.
  final double lift;

  /// How far it turns white at [finger]; the light falls off over [spread] points.
  final double light, spread;

  /// Where the light is, in points of the resting glass from its middle.
  final Offset finger;

  /// How much of the page shows through as it is, 0 to 1.
  final double through;

  /// Both scales as one.
  double get scale => math.sqrt(scaleX * scaleY);

  /// Everything a drawing of it depends on.
  List<Object?> get key => [
    scaleX,
    scaleY,
    shift,
    lift,
    light,
    spread,
    finger,
    through,
  ];
}

/// How a piece of glass on its way out of another one differs from glass at rest of its size.
///
/// It is [stretch] times longer than its outline and as much flatter, [lift] brighter, and lit by [light] at [finger] from its middle. A part
/// of the page, [through], shows as it is. It scatters and throws shadow like glass with a short side of [thick].
typedef GlassDrop = ({
  double stretch,
  double lift,
  double light,
  Offset finger,
  double through,
  double thick,
});

/// The measured answer to a finger for glass of one size, in points and seconds.
class TouchLaws {
  /// Works out the numbers.
  TouchLaws(Size size) : _long = size.longestSide, _short = size.shortestSide;

  final double _long, _short;

  /// Short glass grows by the same amount whatever its height, and swings more.
  bool get _small => _long < 118;

  /// How much longer the longer side gets.
  double get growth =>
      _small ? 16 : 16 - 12 * ((_short - 44) / 116).clamp(0.0, 1.0);

  /// How much it stretches for every point the finger is outside, when already enlarged by [scale].
  double pull(double scale) => _small
      ? 5e-4 / (scale * scale)
      : math.max(.0067 / (_short * scale), 4.5e-5);

  static SpringDescription _spring(int ms, double bounce) =>
      SpringDescription.withDurationAndBounce(
        duration: Duration(milliseconds: ms),
        bounce: bounce,
      );

  /// Growing under the finger.
  SpringDescription get press => switch (_short) {
    _ when _small => _spring(248, .346),
    <= 72 => _spring(297, .349),
    <= 110 => _spring(307, .374),
    < 160 => _spring(285, .365),
    _ => _spring(260, .237),
  };

  /// Going back.
  SpringDescription get release => switch (_short) {
    _ when _small => _spring(397, .624),
    <= 110 => _spring(357, .403),
    < 160 => _spring(373, .473),
    _ => _spring(369, .43),
  };

  /// Following a finger that pulls.
  SpringDescription get follow => _spring(222, .319);

  /// How much of the way inside the glass counts as outside.
  double get inside => .22;

  /// How much further it goes for every point in a second the finger moves up or down.
  double get hurry => 0;

  /// Whether it goes where the finger goes, and is pulled out of shape only by that.
  bool get goes => false;

  /// Whether it gets flatter as it swings back past its place, or longer again.
  bool get flattens => false;

  /// The light coming and going.
  static final lightIn = _spring(89, 0), lightOut = _spring(455, 0);

  /// The brightness added all over while a finger is on the glass.
  double get lift => _short < 157 ? 13 / 255 : 0;

  /// It coming, at most 2 levels of 255 in a frame, so that nobody sees a step. It goes with the light.
  static final liftIn = _spring(350, 0);

  /// How white the light is.
  double get light =>
      _small ? .394 : .121 - .038 * ((_short - 48) / 112).clamp(0.0, 1.0);

  /// How far it reaches.
  double get spread => math.min(.854 * _short, 91);

  /// Past this many points from where it came down, the finger only lights the glass by [farLight], over [farSpread].
  static const far = 50.0;

  /// See [far]: shares of [light] and [spread].
  static const farLight = .503, farSpread = 2.135;
}

/// The answer of glass that has opened: it keeps its size, and all its brightness is around the finger.
class OpenTouchLaws extends TouchLaws {
  /// Works out the numbers.
  OpenTouchLaws(super.size);

  @override
  double get growth => 0;

  @override
  double get lift => 0;

  @override
  double get light => .2;

  @override
  double pull(double scale) => 1.7e-4;

  @override
  SpringDescription get follow => TouchLaws._spring(307, .56);

  @override
  SpringDescription get release => TouchLaws._spring(598, .49);

  @override
  double get inside => .18;

  @override
  double get hurry => 2.88e-5;

  @override
  bool get flattens => true;
}

/// The answer of a sheet, which goes where the finger goes: the way itself is not part of it, only how the glass gives.
class SheetTouchLaws extends TouchLaws {
  /// Works out the numbers.
  SheetTouchLaws(super.size);

  @override
  bool get goes => true;

  @override
  double pull(double scale) => 4.5e-5;

  @override
  double get inside => 1;

  @override
  double get hurry => 9.4e-6;
}

/// Says that something opens.
class OpenSignal extends ChangeNotifier {
  /// Says so.
  void speak() => notifyListeners();
}

/// Tells the glass inside it that something has opened out of it.
class Opener extends InheritedWidget {
  /// Tells it whenever [opened] says so.
  const Opener({super.key, required this.opened, required super.child});

  /// Speaks up when something opens.
  final Listenable opened;

  /// The one around [context], if any.
  static Listenable? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Opener>()?.opened;

  @override
  bool updateShouldNotify(Opener old) => old.opened != opened;
}

class _Value {
  double x = 0, v = 0, _goal = 0;
  SpringSimulation? _run;
  double _t = 0;

  void go(double to, SpringDescription spring, {bool keepSpeed = true}) {
    _goal = to;
    if (_run == null && x == to) return;
    _run = SpringSimulation(
      spring,
      x,
      to,
      keepSpeed ? v : 0,
      tolerance: const Tolerance(distance: 5e-4, velocity: 5e-3),
    );
    _t = 0;
  }

  void put(double to) {
    x = _goal = to;
    v = 0;
    _run = null;
  }

  bool step(double dt) {
    final run = _run;
    if (run == null) return false;
    _t += dt;
    if (run.isDone(_t)) {
      x = _goal;
      v = 0;
      _run = null;
    } else {
      x = run.x(_t);
      v = run.dx(_t);
    }
    return true;
  }
}

/// Moves one pane of glass under a finger.
class GlassMotion extends ChangeNotifier {
  /// Runs on [vsync], by [laws].
  GlassMotion(TickerProvider vsync, [this.laws = TouchLaws.new]) {
    _ticker = vsync.createTicker(_tick);
  }

  /// The answer for glass of one size.
  final TouchLaws Function(Size size) laws;

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  GlassTouch? _touch;

  // What it answered by last: glass that stops answering, as a field that takes the keyboard, runs out by it.
  GlassTouch _answered = const GlassTouch(growth: 0);
  Size _size = Size.zero;
  late TouchLaws _laws = laws(Size.zero);

  final _grown = _Value(),
      _pullX = _Value(),
      _pullY = _Value(),
      _lit = _Value(),
      _raised = _Value(),
      _away = _Value(),
      _lightX = _Value(),
      _lightY = _Value();
  int? _pointer;
  Offset _from = Offset.zero, _at = Offset.zero, _was = Offset.zero;
  double _rush = 0, _endX = 0, _endY = 0, _signX = 1, _signY = 1;

  ScrollPosition? _list;
  Listenable? _opener;

  /// Lets go when the list around [context], if there is one, moves: it has taken the finger over. Its light goes out when something opens.
  void watch(BuildContext context) {
    final opener = Opener.of(context);
    if (!identical(opener, _opener)) {
      _opener?.removeListener(quiet);
      _opener = opener?..addListener(quiet);
    }
    final list = Scrollable.maybeOf(context)?.position;
    if (identical(list, _list)) return;
    _list?.removeListener(release);
    _list = list?..addListener(release);
  }

  /// What stays in its place when the glass is pulled out of shape: its middle, or the corner it has come out of.
  Alignment anchor = Alignment.center;

  /// How far the finger has carried the glass along since it came down. Its light stays under the finger.
  Offset get carried => _carried;
  Offset _carried = Offset.zero;
  set carried(Offset value) {
    if (value == _carried) return;
    _carried = value;
    if (_pointer case final pointer? when _laws.goes) move(pointer, _at);
  }

  // What the finger has done to the glass: pulled at it, or carried it along.
  Offset get _led => _laws.goes ? _carried : _at - _from;

  /// The light goes out at once.
  void darken() {
    _lit.put(0);
    _raised.put(0);
  }

  /// The light around the finger goes out at once, as something has opened under it. What is left of its answer runs out as usual.
  void quiet() => _lit.put(0);

  /// What the glass looks like now.
  GlassPose get pose => _pose;
  GlassPose _pose = GlassPose.rest;

  /// Sets what is moved, and how much. Null stops answering; what is under way runs out.
  void set(GlassTouch? touch, Size size) {
    if (size != _size) _laws = laws(size);
    _touch = touch;
    if (touch != null) _answered = touch;
    _size = size;
    if (_idle) _pose = _now;
    if (touch == null) release();
  }

  /// A finger came down at [at], in points from the glass's corner.
  void press(int pointer, Offset at) {
    if (_pointer != null || _touch == null || _size.isEmpty) return;
    _pointer = pointer;
    _from = _at = at;
    _carried = _was = Offset.zero;
    _rush = 0;
    _grown.go(1, _laws.press);
    _lit.go(1, TouchLaws.lightIn);
    _raised.go(1, TouchLaws.liftIn);
    _away.go(0, TouchLaws.lightIn);
    _shine(at, null);
    _start();
  }

  /// The finger moved to [at].
  void move(int pointer, Offset at) {
    if (pointer != _pointer) return;
    _at = at;
    final full = _full, d = _led;
    _endX = _pulled(d.dx, at.dx, _size.width, full);
    _endY = _pulled(d.dy, at.dy, _size.height, full);
    if (_endX != 0) _signX = _endX.sign;
    if (_endY != 0) _signY = _endY.sign;
    _pullX.go(_endX, _laws.follow);
    _pullY.go(_endY + _rush, _laws.follow);
    final away = !_laws.goes && d.distance / full > TouchLaws.far ? 1.0 : 0.0;
    if (away != _away._goal) _away.go(away, TouchLaws.lightOut);
    _shine(at - carried, _laws.follow);
    _start();
  }

  /// The finger left, or something else took it over.
  void release([int? pointer]) {
    if (_pointer == null || pointer != null && pointer != _pointer) return;
    _pointer = null;
    for (final v in [_grown, _pullX, _pullY]) {
      v.go(0, _laws.release, keepSpeed: false);
    }
    _lit.go(0, TouchLaws.lightOut);
    _raised.go(0, TouchLaws.lightOut);
    _shine(_size.center(Offset.zero), _laws.release);
    _start();
  }

  // The light comes down where the finger does, then runs after it but never off the glass, and goes out in the middle.
  void _shine(Offset at, SpringDescription? spring) {
    final w = _size.width / 2,
        h = _size.height / 2,
        x = (at.dx - w).clamp(-w, w),
        y = (at.dy - h).clamp(-h, h);
    spring == null ? _lightX.put(x) : _lightX.go(x, spring);
    spring == null ? _lightY.put(y) : _lightY.go(y, spring);
  }

  /// The scale when fully grown.
  double get _full =>
      1 + _laws.growth * (_touch?.growth ?? 0) / _size.longestSide;

  // Pulled by d to x. Inside the glass the finger pulls less.
  double _pulled(double d, double x, double side, double full) {
    final a = d.abs(),
        outside = ((x - side / 2).abs() - side / 2 * full).clamp(0, a);
    return d.sign *
        _laws.pull(full) *
        (_touch?.stretch ?? 0) *
        (outside + _laws.inside * (a - outside));
  }

  void _start() {
    _idle = false;
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    var busy = false;
    if (_pointer != null && dt > 0 && _laws.hurry > 0) {
      _rush +=
          (_laws.hurry * (_touch?.stretch ?? 0) * (_led.dy - _was.dy) / dt -
              _rush) *
          (1 - math.exp(-dt / .105));
      _was = _led;
      if (_rush.abs() > 2e-5) {
        busy = true;
        _pullY.go(_endY + _rush, _laws.follow);
      }
    }
    for (final v in [
      _grown,
      _pullX,
      _pullY,
      _lit,
      _raised,
      _away,
      _lightX,
      _lightY,
    ]) {
      busy = v.step(dt) || busy;
    }
    _idle = !busy && _pointer == null;
    _pose = _now;
    if (!busy) _ticker.stop();
    notifyListeners();
  }

  bool _idle = true;

  // From how far everything is. A finger takes over from the pointer.
  GlassPose get _now {
    if (_idle || _size.isEmpty) return GlassPose.rest;
    final touch = _answered, grown = _grown.x;
    final s = 1 + _laws.growth * touch.growth / _size.longestSide * grown,
        flat = _laws.flattens,
        ex = flat ? _pullX.x * _signX : _pullX.x.abs(),
        ey = flat ? _pullY.x * _signY : _pullY.x.abs(),
        w = _size.width,
        h = _size.height;
    final sx = s * (1 + ex) / (1 + ey),
        sy = s * (1 + ey) / (1 + ex),
        far = _away.x;
    final lit =
        _laws.light *
        _lit.x *
        touch.light *
        (1 + (TouchLaws.farLight - 1) * far);
    return GlassPose(
      scaleX: sx,
      scaleY: sy,
      shift: Offset(
        _pullX.x * w * s - anchor.x * (sx - 1) * w / 2,
        _pullY.x * h * s - anchor.y * (sy - 1) * h / 2,
      ),
      lift: math.max(_laws.lift * _raised.x * touch.light, 0),
      light: lit,
      spread: _laws.spread * (1 + (TouchLaws.farSpread - 1) * far),
      finger: Offset(_lightX.x, _lightY.x),
    );
  }

  @override
  void dispose() {
    _list?.removeListener(release);
    _opener?.removeListener(quiet);
    _ticker.dispose();
    super.dispose();
  }
}
