import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'bar.dart' show inGlassBar;
import 'run.dart' show Moves;
import 'sizes.dart';
import 'style.dart' show GlassFeel;

/// How glass answers a finger. Each number is a share of the full answer: 0 leaves it out, 1 answers as Apple's glass does.
@immutable
class GlassTouch {
  /// Answers as a button does.
  const GlassTouch({this.growth = 1, this.stretch = 1, this.light = 1})
    : _mouse = _Mouse.own;

  /// Answers as a bar does that has controls on it. A mouse presses it as a finger does.
  const GlassTouch.bar({this.growth = 1, this.stretch = 1.1, this.light = .85})
    : _mouse = _Mouse.asFinger;

  const GlassTouch._({
    this.growth = 0,
    this.stretch = 0,
    this.light = 1,
    required _Mouse mouse,
  }) : _mouse = mouse;

  /// How much the glass, with what is on it, grows under a finger.
  final double growth;

  /// How far it stretches after a finger that pulls at it.
  final double stretch;

  /// How brightly it lights up around the finger.
  final double light;

  // What a mouse gets on a desktop.
  final _Mouse _mouse;

  @override
  bool operator ==(Object other) =>
      other is GlassTouch &&
      other.growth == growth &&
      other.stretch == stretch &&
      other.light == light &&
      other._mouse == _mouse;

  @override
  int get hashCode => Object.hash(growth, stretch, light, _mouse);
}

// An answer of its own, all of it or only that it grows, the one to a finger, or none.
enum _Mouse { own, grows, asFinger, none }

/// A button's answer to a finger, and none to a mouse on a desktop: an alert's, where only the button pressed changes, and a field's.
const fingerTouch = GlassTouch._(growth: 1, stretch: 1, mouse: _Mouse.none);

/// Answers a finger as a bar does, and a mouse on a desktop by growing a little, without light: a row of segments, whose lens shows the press.
const segmentsTouch = GlassTouch._(
  growth: 1,
  stretch: 1.1,
  light: .85,
  mouse: _Mouse.grows,
);

/// Answers nothing more, but keeps the light the last finger has put on the glass, until it is taken away again.
const afterglow = GlassTouch._(light: 0, mouse: _Mouse.none);

/// [touch] with its light alone: the glass keeps its size and its place.
GlassTouch stillTouch(GlassTouch touch) =>
    GlassTouch._(light: touch.light, mouse: touch._mouse);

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

  /// The same without any light.
  GlassPose get unlit =>
      GlassPose(scaleX: scaleX, scaleY: scaleY, shift: shift, through: through);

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

/// The answer to a mouse on a Mac, measured there on glass of 30 to 107 points: a little larger at once, never pulled out of shape. Where the
/// glass [glows] it lights up; elsewhere it only loses the pointer's shade, see [GlassMotion.shade].
class MouseLaws extends TouchLaws {
  /// Works out the numbers.
  MouseLaws(super.size, {required this.glows});

  /// Whether it lights up: dark glass does, and a dye in a bar.
  final bool glows;

  @override
  double get growth => 2.6;

  @override
  double pull(double scale) => 0;

  /// Growing in a bar. Elsewhere, and for a row of segments, it is there in the first frame.
  @override
  SpringDescription get press => TouchLaws._spring(200, .35);

  @override
  SpringDescription get release => TouchLaws._spring(205, .31);

  @override
  double get lift => glows ? 13 / 255 : 0;

  @override
  double get light => glows ? .152 : 0;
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
  /// Works out the numbers. An [opaque] sheet keeps its size and its shape.
  SheetTouchLaws(super.size, {this.opaque = 0});

  /// How much of its glass is covered, from 0 to 1.
  final double opaque;

  @override
  double get growth => (1 - opaque) * super.growth;

  @override
  bool get goes => true;

  @override
  double pull(double scale) => (1 - opaque) * 4.5e-5;

  @override
  double get inside => 1;

  @override
  double get hurry => (1 - opaque) * 9.4e-6;
}

/// Says that something opens.
class OpenSignal extends ChangeNotifier {
  /// Says so.
  void speak() => notifyListeners();
}

/// Tells the glass inside it that something has opened out of it, or that it goes itself: the light of the press on it goes out.
class Opener extends InheritedWidget {
  /// Tells it whenever [opened] says so.
  const Opener({
    super.key,
    required this.opened,
    this.atOnce = false,
    required super.child,
  });

  /// Speaks up when something opens.
  final Listenable opened;

  /// Whether the light is out in the next frame. Otherwise it goes out as fast as it came.
  final bool atOnce;

  /// The one around [context], if any.
  static Opener? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Opener>();

  @override
  bool updateShouldNotify(Opener old) =>
      old.opened != opened || old.atOnce != atOnce;
}

class _Value {
  double x = 0, v = 0, _goal = 0;
  SpringSimulation? _run;
  double _t = 0;

  bool get still => _run == null;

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

/// Glass in it comes to rest at once, where everything may move: a press goes back without passing its size, and glass that comes out of
/// other glass or goes back into it swells that one a little, once and round its middle (rigid glass not at all), as a [GlassFab]'s does.
@internal
class GlassSteady extends InheritedWidget {
  /// Steadies the glass in [child].
  const GlassSteady({super.key, required super.child});

  /// Whether the glass around [context] comes to rest at once.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassSteady>() != null &&
      Moves.of(context) == Moves.all;

  @override
  bool updateShouldNotify(GlassSteady oldWidget) => false;
}

// [spring] as stiff, without its bounce: it stops at its goal.
SpringDescription _unbounced(SpringDescription spring) => SpringDescription(
  mass: spring.mass,
  stiffness: spring.stiffness,
  damping: 2 * math.sqrt(spring.mass * spring.stiffness),
);

/// Moves one pane of glass under a finger.
class GlassMotion extends ChangeNotifier {
  /// Runs on [vsync], by [laws], or as a button does.
  GlassMotion(TickerProvider vsync, [this.laws]) {
    _ticker = vsync.createTicker(_tick);
  }

  /// Goes on from where [other] is, on [vsync] and by the same laws whatever size the glass gets. It goes back to rest, but keeps its light
  /// until [fade].
  factory GlassMotion.after(GlassMotion other, TickerProvider vsync) {
    final laws = other._laws, next = GlassMotion(vsync, (_) => laws);
    next
      ..feel = other.feel
      .._size = other._size
      .._answered = other._answered
      .._laws = laws
      ..anchor = other.anchor
      .._signX = other._signX
      .._signY = other._signY;
    for (final (to, from, goal) in [
      (next._grown, other._grown, 0.0),
      (next._pullX, other._pullX, 0.0),
      (next._pullY, other._pullY, 0.0),
    ]) {
      to
        ..x = from.x
        ..v = from.v
        ..go(goal, laws.release);
    }
    next._lightX.put(other._lightX.x);
    next._lightY.put(other._lightY.x);
    if (other._lit._run != null || other._lit.x > 0) {
      next._lit
        ..x = other._lit.x
        ..go(1, TouchLaws.lightIn);
      next._raised
        ..x = other._raised.x
        ..go(1, TouchLaws.liftIn);
      next._glowing = true;
    }
    next._start();
    return next;
  }

  /// The light goes out as when a finger leaves.
  void fade() {
    if (!_glowing) return;
    _glowing = false;
    _lit.go(0, TouchLaws.lightOut);
    _raised.go(0, TouchLaws.lightOut);
    _shine(_size.center(Offset.zero), _laws.release);
    _start();
  }

  /// The answer for glass of one size, whatever presses it. Null is a button's, which tells a mouse from a finger.
  final TouchLaws Function(Size size)? laws;

  /// The motion of the glass around [context], if it answers a press.
  static GlassMotion? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassMotionScope>()?.motion;

  /// The page's feel: the pane grows and stretches as far as it says, with Apple's springs and never further than Apple's (see [GlassFeel]).
  GlassFeel feel = GlassFeel.standard;

  double get _grows => math.min(feel.growth, 1);
  double get _gives => math.min(feel.stickiness, 1);

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  GlassTouch? _touch;

  // What it answered by last: glass that stops answering, as a field that takes the keyboard, runs out by it.
  GlassTouch _answered = const GlassTouch(growth: 0);
  Size _size = Size.zero;
  late TouchLaws _laws = _lawsNow();
  bool _desktop = false, _bar = false, _steady = false;
  bool? _glows; // a mouse's press, and whether the glass lights up under it
  bool _off = false; // it has slid off the glass
  bool _glowing = false; // see [afterglow]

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
  bool _atOnce = false;

  TouchLaws _lawsNow() => switch (_glows) {
    final glows? => MouseLaws(_size, glows: glows),
    null => (laws ?? TouchLaws.new)(_size),
  };

  /// Lets go when the list around [context], if there is one, moves: it has taken the finger over. Its light goes out when something opens.
  void watch(BuildContext context) {
    _desktop = GlassSizes.isDesktopOf(context);
    _bar = inGlassBar(context);
    _steady = GlassSteady.of(context);
    final opener = Opener.of(context);
    _atOnce = opener?.atOnce ?? false;
    if (!identical(opener?.opened, _opener)) {
      _opener?.removeListener(_opened);
      _opener = opener?.opened?..addListener(_opened);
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

  void _opened() {
    if (!_atOnce) return quiet();
    darken();
    _start();
  }

  /// The light around the finger goes out as fast as it came, as something has opened under it. What is left of its answer runs out as usual.
  void quiet() {
    if (_lit.x == 0 && _lit._goal == 0) return;
    _lit.go(0, TouchLaws.lightIn);
    _start();
  }

  /// Whether nothing touches it and it has come to rest.
  bool get idle => _idle;

  /// What the glass looks like now.
  GlassPose get pose => _pose;
  GlassPose _pose = GlassPose.rest;

  /// Sets what is moved, and how much. Null stops answering; what is under way runs out.
  void set(GlassTouch? touch, Size size) {
    final glows = touch == afterglow;
    if (glows) touch = null;
    _touch = touch;
    if (touch != null) _answered = touch;
    if (size != _size) {
      _size = size;
      _laws = _lawsNow();
    }
    if (_idle) _pose = _now;
    if (touch == null) release();
    if (glows == _glowing) return;
    if (!glows) {
      _glowing = false;
      darken();
      _start();
    } else if (_lit._run != null) {
      _glowing = true;
      _lit.go(1, TouchLaws.lightIn);
      _raised.go(1, TouchLaws.liftIn);
      _start();
    }
  }

  /// A finger came down at [at], in points from the glass's corner, or a pointer of another [kind]: a mouse has an answer of its own, or none,
  /// where the parts have a Mac's sizes. The glass is [dark] or not, [dyed] or not, and [filmed] or not: a thin film's colours show in its
  /// light along the rim (see [GlassOptics.rimFilm]), so that it lights up under a mouse as dark glass does, in the light too.
  void press(
    int pointer,
    Offset at, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
    bool dark = false,
    bool dyed = false,
    bool filmed = false,
  }) {
    if (_pointer != null || _touch == null || _size.isEmpty) return;
    final by = _desktop && isMouse(kind) ? _touch!._mouse : _Mouse.asFinger;
    // Glass that has opened, as a popover's, stays as it is too.
    if (by == _Mouse.none || by != _Mouse.asFinger && laws != null) return;
    _glows = switch (by) {
      _Mouse.own => dark || filmed || dyed && _bar,
      _Mouse.grows => false,
      _ => null,
    };
    _laws = _lawsNow();
    _off = false;
    _pointer = pointer;
    _from = _at = at;
    _carried = _was = Offset.zero;
    _rush = 0;
    if (_glows == null) {
      _grown.go(1, _laws.press);
      _lit.go(1, TouchLaws.lightIn);
      _raised.go(1, TouchLaws.liftIn);
    } else {
      _bar && by == _Mouse.own ? _grown.go(1, _laws.press) : _grown.put(1);
      _lit.put(1);
      _raised.put(1);
    }
    _away.go(0, TouchLaws.lightIn);
    _shine(at, null);
    _start();
  }

  /// Its laws have changed under the finger.
  void renew() {
    if (_glows != null) return;
    _laws = _lawsNow();
    if (_pointer case final pointer?) move(pointer, _at);
  }

  /// The finger moved to [at].
  void move(int pointer, Offset at) {
    if (pointer != _pointer) return;
    _at = at;
    _off = !(Offset.zero & _size).contains(at);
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
    // Steadied ([GlassSteady]), it goes back without passing its size.
    final back = _steady ? _unbounced(_laws.release) : _laws.release;
    for (final v in [_grown, _pullX, _pullY]) {
      v.go(0, back, keepSpeed: false);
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

  /// The pointer's shade on the glass, of which there is [over] while nothing is pressed: how much of it, and how much of that gives way round
  /// the finger. A mouse's press brings all of it, until it slides off the glass. Glass that doesn't light up loses it where it is pressed, and
  /// all over once it is let go, until the light would be gone.
  ({double share, double gap}) shade(double over) {
    final lit = _lit.x.clamp(0.0, 1.0);
    return switch (_glows) {
      null => (share: over, gap: 0),
      final glows when _pointer != null => (
        share: _off ? 0 : 1,
        gap: glows ? 0 : lit,
      ),
      true => (share: over + (1 - over) * lit, gap: 0),
      false => (share: over * (1 - lit), gap: 0),
    };
  }

  /// The scale when fully grown.
  double get _full =>
      1 + _laws.growth * (_touch?.growth ?? 0) * _grows / _size.longestSide;

  // Pulled by d to x. Inside the glass the finger pulls less.
  double _pulled(double d, double x, double side, double full) {
    final a = d.abs(),
        outside = ((x - side / 2).abs() - side / 2 * full).clamp(0, a);
    return d.sign *
        _laws.pull(full) *
        (_touch?.stretch ?? 0) *
        _gives *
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
          (_laws.hurry *
                  (_touch?.stretch ?? 0) *
                  _gives *
                  (_led.dy - _was.dy) /
                  dt -
              _rush) *
          (1 - math.exp(-dt / .105));
      _was = _led;
      if (_rush.abs() > 2e-5) {
        busy = true;
        _pullY.go(_endY + _rush, _laws.follow);
      }
    }
    for (final v in [_grown, _pullX, _pullY, _lit, _raised, _away]) {
      busy = v.step(dt) || busy;
    }
    // Once the light is out, nobody sees where it goes.
    final out = _lit.still && _lit.x == 0 && _raised.still && _raised.x == 0;
    for (final v in [_lightX, _lightY]) {
      out ? v.put(v._goal) : busy = v.step(dt) || busy;
    }
    _idle = !busy && _pointer == null && !_glowing;
    _pose = _now;
    if (!busy) _ticker.stop();
    notifyListeners();
  }

  bool _idle = true;

  // From how far everything is. A finger takes over from the pointer.
  GlassPose get _now {
    if (_idle || _size.isEmpty) return GlassPose.rest;
    final touch = _answered, grown = _grown.x;
    final s =
            1 +
            _laws.growth * touch.growth * _grows / _size.longestSide * grown,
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
    _opener?.removeListener(_opened);
    _ticker.dispose();
    super.dispose();
  }
}

/// Hands the [motion] of a piece of glass to what is on it.
class GlassMotionScope extends InheritedWidget {
  /// For [child].
  const GlassMotionScope({
    super.key,
    required this.motion,
    required super.child,
  });

  /// Null while the glass doesn't answer.
  final GlassMotion? motion;

  @override
  bool updateShouldNotify(GlassMotionScope old) => old.motion != motion;
}
