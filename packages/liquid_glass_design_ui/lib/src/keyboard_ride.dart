import 'dart:math' as math;

// Measured on Apple's.
/// A value on a critically damped spring of .22 s: the place and width of what comes and goes over the keyboard.
class GlideSpring {
  /// Where it is, how fast it goes and where it goes to.
  double x = 0, v = 0, goal = 0;

  static const _speed = 2 * math.pi / .22;

  /// Whether it is at rest where it goes to.
  bool get still => x == goal && v == 0;

  /// Puts it at [value], at rest.
  void put(double value) {
    x = goal = value;
    v = 0;
  }

  /// Moves it on by [dt] seconds; within [near] of its goal and nearly still, it is there.
  void step(double dt, double near) {
    if (still) return;
    final d = x - goal, c = v + _speed * d, e = math.exp(-_speed * dt);
    x = goal + (d + c * dt) * e;
    v = (v - _speed * c * dt) * e;
    if ((x - goal).abs() < near && v.abs() < 20 * near) put(goal);
  }
}

/// How far what rides on the keyboard lies over the foot of the screen, in points. Where the keyboard moves by itself it follows it from one
/// frame to the next; where it leaps (a browser's, an older Android's) it goes there on a [GlideSpring]. Used by a toolbar's search and by
/// the row of buttons over the keyboard.
class KeyboardRide {
  final _spring = GlideSpring();

  /// A keyboard that goes further than this from one frame to the next doesn't move by itself.
  static const leap = 150.0;

  /// How far over the foot it lies now.
  double get x => _spring.x;

  /// How far over the foot it goes to.
  double get goal => _spring.goal;

  /// Whether it is at rest.
  bool get still => _spring.still;

  /// Takes the keyboard's height [to] now; at once where nothing [moves].
  void follow(double to, {bool moves = true}) {
    if (!moves || (_spring.still && (to - _spring.x).abs() <= leap)) {
      _spring.put(to);
    } else {
      _spring.goal = to;
    }
  }

  /// Moves it on by [dt] seconds.
  void step(double dt) => _spring.step(dt, .05);
}
