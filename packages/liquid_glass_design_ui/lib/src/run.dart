import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawMotionMode, RawMotionScope;

import 'motion.dart';

/// A spring that takes about [ms] milliseconds and swings past its place by [bounce].
SpringDescription spring(int ms, double bounce) =>
    SpringDescription.withDurationAndBounce(
      duration: Duration(milliseconds: ms),
      bounce: bounce,
    );

/// Brings [portal] to the top of its overlay, over what opened before it, as soon as that is allowed.
void raise(OverlayPortalController portal, State state) =>
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state.mounted) portal.show();
    });

/// A value on a spring.
class Run {
  /// A share of something, or with [points] a place or a length on the screen.
  Run({this.points = false});

  /// Whether it is counted in points: then it is there once less than a hundredth of one is left, which nobody sees.
  final bool points;

  /// Where it is.
  double x = 0;

  /// How fast it moves, in its unit a second.
  double v = 0;

  // How far all of its way has been moved since it set off.
  double _off = 0;
  double _goal = 0, _t = 0;
  SpringSimulation? _run;

  /// Puts it somewhere at once, to stay there.
  void put(double to) {
    x = _goal = to;
    v = _off = 0;
    _run = null;
  }

  /// Moves all of its way by [by], where it is and where it is heading.
  void shift(double by) {
    x += by;
    _goal += by;
    _off += by;
  }

  /// Heads for [goal] with [speed] shares of the way per second, or with the speed it has, plus [push].
  void go(
    double goal,
    SpringDescription spring,
    double? speed, {
    double push = 0,
  }) {
    _goal = goal;
    _t = _off = 0;
    _run = SpringSimulation(
      spring,
      x,
      goal,
      (speed == null ? v : speed * (goal - x)) + push,
      tolerance: points
          ? Tolerance(
              distance: .01,
              velocity: .01 * math.sqrt(spring.stiffness / spring.mass),
            )
          : const Tolerance(distance: 1e-3, velocity: 1e-2),
    );
  }

  /// Puts it where it was heading.
  void end() => put(_goal);

  /// Goes on for [dt] seconds. Whether it moved.
  bool step(double dt) {
    final run = _run;
    if (run == null) return false;
    _t += dt;
    if (run.isDone(_t)) {
      end();
    } else {
      x = run.x(_t) + _off;
      v = run.dx(_t);
    }
    return true;
  }
}

/// How much may move, as the one who uses the device has it.
enum Moves {
  /// Everything.
  all,

  /// Nothing grows, stretches, swings or rises: things fade in their place or go straight to it. So it is with Reduce Motion on iOS and macOS,
  /// in a browser that is asked for less motion, and under a [RawMotionScope] of [RawMotionMode.reduced].
  calm,

  /// Nothing: everything is at once as it will be. So it is on Android without animations and under a [RawMotionScope] of [RawMotionMode.off].
  none;

  /// What is asked for around [context]: by the one who uses the device or by the app's [RawMotionScope], whichever asks for less.
  static Moves of(BuildContext context) {
    // ui_core's scope weighs the two and builds [context] again when either changes. Where the device asks, Reduce Motion (dart:ui's, which
    // MediaQuery does not carry before Flutter 3.50; a browser asked for less motion sets it too) calms, and Android's no animations stills.
    final mode = RawMotionScope.of(context);
    if (mode != RawMotionMode.reduced) {
      return mode == RawMotionMode.full ? all : none;
    }
    final reduced = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .reduceMotion;
    return !reduced && (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
        ? none
        : calm;
  }

  /// How glass that answers a finger by [touch] does that now: still with its light.
  GlassTouch? touch(GlassTouch? touch) =>
      this == all || touch == null ? touch : stillTouch(touch);
}

/// How much there is of something that fades, 0 to 1.
class Fade {
  /// Starts with all of it or nothing.
  Fade({required bool shown}) : _x = shown ? 1 : 0;

  /// How much there is now.
  double get x => _x;
  double _x;

  double _from = 0, _to = 0, _t = 0, _time = 0;
  Curve? _curve;

  /// Shows all of it or nothing, at once.
  void put({required bool shown}) {
    _x = shown ? 1 : 0;
    _curve = null;
  }

  /// Is as much there as [other] is, and stays so.
  void take(Fade other) {
    _x = other._x;
    _curve = null;
  }

  /// Comes or goes from how it is now: after [wait] seconds, in [time] seconds by [curve].
  void go({
    required bool shown,
    double wait = 0,
    required double time,
    required Curve curve,
  }) {
    _from = _x;
    _to = shown ? 1 : 0;
    _t = -wait;
    _time = time;
    _curve = curve;
  }

  /// Goes on for [dt] seconds. Whether it isn't done.
  bool step(double dt) {
    final curve = _curve;
    if (curve == null) return false;
    _t += dt;
    if (_t >= _time) {
      _x = _to;
      _curve = null;
      return false;
    }
    if (_t > 0) _x = _from + (_to - _from) * curve.transform(_t / _time);
    return true;
  }
}

/// Builds with a value that goes to [to] by itself.
///
/// It takes its time also where the system cuts animations short, as a browser does that is asked for less motion: what it drives only fades.
class Eased extends StatefulWidget {
  /// Creates it.
  const Eased({
    super.key,
    required this.to,
    required this.seconds,
    required this.curve,
    required this.builder,
    this.child,
  });

  /// Where it goes.
  final double to;

  /// How long that takes; with 0 it is there at once.
  final double seconds;

  /// How it goes.
  final Curve curve;

  /// Builds with the value now.
  final ValueWidgetBuilder<double> builder;

  /// What [builder] gets again and again.
  final Widget? child;

  @override
  State<Eased> createState() => _EasedState();
}

class _EasedState extends State<Eased> with SingleTickerProviderStateMixin {
  // There from the first change on. Most never change, and each ticker listens to its route: a page of many rows would have thousands of
  // them, and each one that leaves looks through all the others.
  AnimationController? _time;
  late double _from = widget.to;

  double _at(Eased widget) => switch (_time) {
    final time? =>
      _from + (widget.to - _from) * widget.curve.transform(time.value),
    null => widget.to,
  };

  @override
  void didUpdateWidget(Eased old) {
    super.didUpdateWidget(old);
    if (widget.to == old.to) return;
    _from = _at(old);
    if (widget.seconds == 0) {
      _time?.value = 1;
      return;
    }
    final time = _time ??= AnimationController(
      vsync: this,
      animationBehavior: AnimationBehavior.preserve,
    );
    time
      ..duration = Duration(microseconds: (widget.seconds * 1e6).round())
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _time?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _time ?? kAlwaysCompleteAnimation,
    builder: (context, child) => widget.builder(context, _at(widget), child),
    child: widget.child,
  );
}

/// A critically damped spring over the whole of a transition, ending exactly at 1.
class CriticalSpring extends Curve {
  /// Creates it.
  const CriticalSpring(this.rate);

  /// The spring's rate times the transition's length.
  final double rate;

  @override
  double transformInternal(double t) =>
      (1 - (1 + rate * t) * math.exp(-rate * t)) /
      (1 - (1 + rate) * math.exp(-rate));
}
