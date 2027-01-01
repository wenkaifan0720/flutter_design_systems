/// Motion: springs and timed animations as values ([RawMotion]), and how Reduce
/// Motion changes them.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart' show SpringSimulation, Tolerance;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/widgets.dart';

/// Whether motion is reduced or switched off: by the user's own setting (Reduce
/// Motion, Remove animations or the browser's prefers-reduced-motion) or by a
/// [RawMotionScope].
///
/// [context] is rebuilt when that changes.
///
/// ```dart
/// rawReduceMotionOf(context)
///     ? Duration.zero
///     : const Duration(milliseconds: 200)
/// ```
///
/// {@category Motion & haptics}
bool rawReduceMotionOf(BuildContext context) =>
    RawMotionScope.of(context) != RawMotionMode.full;

// Whether the reader asked for reduced motion: the platform's settings alone.
bool _readerReducesMotion(BuildContext context) {
  // Both read, so [context] hears either change.
  final disabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final reduced = _PlatformReduceMotion.of(context);
  return disabled || reduced;
}

/// How much things move.
///
/// {@category Motion & haptics}
enum RawMotionMode {
  /// Everything moves as designed.
  full,

  /// As the user's Reduce Motion asks: nothing overshoots, and fades and colour
  /// changes end within 100 ms.
  reduced,

  /// Everything changes at once.
  off,
}

/// Sets how much the widgets below it move: [RawMotionMode.off] for screenshots
/// in a test, for example.
///
/// It can't give back motion that the user has reduced in their settings: [of]
/// takes the stricter of the two. A scope inside another replaces it.
///
/// ```dart
/// const RawMotionScope(mode: RawMotionMode.off, child: Text('App'))
/// ```
///
/// {@category Motion & haptics}
class RawMotionScope extends InheritedTheme {
  /// Sets [mode] for [child].
  const RawMotionScope({super.key, required this.mode, required super.child});

  /// How much the widgets below move.
  final RawMotionMode mode;

  /// How much to move at [context]: the nearest scope's [mode] or the user's
  /// Reduce Motion, whichever is stricter. [context] is rebuilt when either
  /// changes.
  static RawMotionMode of(BuildContext context) => _stricter(
    context.dependOnInheritedWidgetOfExactType<RawMotionScope>()?.mode ??
        RawMotionMode.full,
    _readerReducesMotion(context) ? RawMotionMode.reduced : RawMotionMode.full,
  );

  /// The stricter of [a] and [b].
  static RawMotionMode _stricter(RawMotionMode a, RawMotionMode b) =>
      a.index >= b.index ? a : b;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RawMotionScope(mode: mode, child: child);

  @override
  bool updateShouldNotify(RawMotionScope oldWidget) => mode != oldWidget.mode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<RawMotionMode>('mode', mode));
  }
}

// iOS's Reduce Motion: MediaQuery's data has no field for it, so MediaQuery
// tells no one when it alone changes. Read from the platform; each context
// that read it is told when it changes, as an inherited widget tells it.
final class _PlatformReduceMotion with WidgetsBindingObserver {
  _PlatformReduceMotion._() : _value = _read() {
    WidgetsBinding.instance.addObserver(this);
  }

  static _PlatformReduceMotion? _instance;

  static bool of(BuildContext context) {
    final watcher = _instance ??= _PlatformReduceMotion._();
    if (context is Element) watcher._add(context);
    return _read();
  }

  static bool _read() => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .reduceMotion;

  bool _value;
  // Whether the next frame tells its readers.
  bool _due = false;
  final List<WeakReference<Element>> _readers = [];
  final Expando<bool> _reading = Expando();
  int _pruneAt = 64;

  void _add(Element element) {
    if (_reading[element] ?? false) return;
    _reading[element] = true;
    if (_readers.length >= _pruneAt) {
      _readers.removeWhere(_gone);
      _pruneAt = _readers.length < 32 ? 64 : _readers.length * 2;
    }
    _readers.add(WeakReference(element));
  }

  static bool _gone(WeakReference<Element> reader) =>
      !(reader.target?.mounted ?? false);

  @override
  void didChangeAccessibilityFeatures() {
    final value = _read();
    if (value == _value) return;
    _value = value;
    _readers.removeWhere(_gone);
    if (_due || _readers.isEmpty) return;
    _due = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) => _tell());
  }

  // Before the frame builds, in a build scope: only there may an element be
  // told that what it depends on has changed. The scope would build what is
  // marked at once, too early for a part that asks which phase the frame is in;
  // left by a throw, it only marks, and the frame builds them with all else.
  void _tell() {
    _due = false;
    final binding = WidgetsBinding.instance;
    final root = binding.rootElement;
    if (root == null) return;
    try {
      binding.buildOwner!.buildScope(root, () {
        _readers.removeWhere(_gone);
        for (final reader in _readers) {
          reader.target?.didChangeDependencies();
        }
        throw const _Marked();
      });
    } on _Marked {
      return;
    }
  }
}

class _Marked implements Exception {
  const _Marked();
}

/// Flutter's spring for a damping ratio and a stiffness, with a mass of 1. The
/// numbers mean the same as in Compose's `spring(dampingRatio, stiffness)`.
///
/// {@category Motion & haptics}
SpringDescription rawSpring({
  required double dampingRatio,
  required double stiffness,
}) => SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: stiffness,
  ratio: dampingRatio,
);

/// Changes springs to follow a [RawMotionMode].
///
/// Under [RawMotionMode.reduced] a spring that moves something ([spatial]) no
/// longer overshoots and takes no longer than before, and one that fades
/// something or changes its colour ([effects]) ends within 100 ms. Under
/// [RawMotionMode.off] both end at once.
///
/// ```dart
/// controller.springTo(
///   1,
///   RawMotionPolicy.of(context).spatial(dampingRatio: 0.6, stiffness: 800),
/// )
/// ```
///
/// {@category Motion & haptics}
@immutable
class RawMotionPolicy {
  /// The rules for [mode].
  const RawMotionPolicy({this.mode = RawMotionMode.full});

  /// The rules at [context], from [RawMotionScope.of]. [context] is rebuilt
  /// when they change.
  factory RawMotionPolicy.of(BuildContext context) =>
      RawMotionPolicy(mode: RawMotionScope.of(context));

  /// How much things move.
  final RawMotionMode mode;

  /// Whether motion is reduced or off.
  bool get reduceMotion => mode != RawMotionMode.full;

  /// The spring for something that moves, changes size or changes shape.
  /// Reduced, it doesn't overshoot.
  SpringDescription spatial({
    required double dampingRatio,
    required double stiffness,
  }) => switch (mode) {
    RawMotionMode.full => rawSpring(
      dampingRatio: dampingRatio,
      stiffness: stiffness,
    ),
    RawMotionMode.reduced => rawSpring(
      dampingRatio: 1,
      stiffness: _calmStiffness(dampingRatio, stiffness),
    ),
    RawMotionMode.off => _landing,
  };

  // The stiffness at which a critically damped spring settles no later than the
  // spring of [dampingRatio] and [stiffness]. One that swings a little is
  // within its tolerance sooner than one that creeps up to its end.
  static double _calmStiffness(double dampingRatio, double stiffness) {
    if (dampingRatio >= 1) return stiffness;
    final token = (dampingRatio, stiffness);
    if (_calm[token] case final known?) return known;
    Duration settling(double ratio, double k) =>
        _SpringCurve(rawSpring(dampingRatio: ratio, stiffness: k)).settling;
    final own = settling(dampingRatio, stiffness);
    var k = stiffness;
    if (settling(1, k) > own) {
      final omega = _criticalSettling / (own.inMicroseconds / 1e6);
      k = math.max(k, omega * omega);
      // A very stiff one is held by its speed at the end, not by its place.
      while (settling(1, k) > own && k < stiffness * 16) {
        k *= 1.02;
      }
    }
    if (_calm.length >= 256) _calm.clear();
    return _calm[token] = k;
  }

  static final Map<(double, double), double> _calm = {};

  /// The least stiffness of an [effects] spring under reduced motion; with it a
  /// fade ends within 100 ms.
  static const double reducedEffectsStiffness = 8600;

  /// The spring for a fade or a colour change. Reduced, it ends within 100 ms.
  SpringDescription effects({
    required double dampingRatio,
    required double stiffness,
  }) => switch (mode) {
    RawMotionMode.full => rawSpring(
      dampingRatio: dampingRatio,
      stiffness: stiffness,
    ),
    RawMotionMode.reduced => rawSpring(
      dampingRatio: 1,
      stiffness: math.max(stiffness, reducedEffectsStiffness),
    ),
    RawMotionMode.off => _landing,
  };

  /// The spring that runs [motion]; [effects] for a fade or a colour change.
  ///
  /// A [RawTimedMotion] becomes a spring that ends within its duration, without
  /// its curve. [RawMotion.none] and a duration of zero end at once.
  SpringDescription springOf(RawMotion motion, {bool effects = false}) {
    final double dampingRatio;
    final double stiffness;
    switch (motion) {
      case RawNoMotion():
        return _landing;
      case RawSpringMotion(dampingRatio: final zeta, stiffness: final k):
        dampingRatio = zeta;
        stiffness = k;
      case RawTimedMotion(:final duration):
        if (duration <= Duration.zero) return _landing;
        final omega = _criticalSettling / (duration.inMicroseconds / 1e6);
        dampingRatio = 1;
        stiffness = omega * omega;
    }
    return effects
        ? this.effects(dampingRatio: dampingRatio, stiffness: stiffness)
        : spatial(dampingRatio: dampingRatio, stiffness: stiffness);
  }

  /// The simulation that opens or closes something with [motion], from [from]
  /// to [to], where 0 is closed and 1 is open. [velocity] is the speed at the
  /// start, per second.
  ///
  /// It runs on the spring of [springOf]. Only a [RawTimedMotion.exact] motion
  /// that goes the whole way from a standstill keeps its own time and curve.
  Simulation simulationOf(
    RawMotion motion, {
    required double from,
    required double to,
    double velocity = 0,
    bool effects = false,
  }) {
    if (motion is RawTimedMotion &&
        motion.exact &&
        mode != RawMotionMode.off &&
        velocity == 0 &&
        (to - from).abs() > 0.999) {
      final (time, shape) = motion._way(
        back: to < from,
        mode: mode,
        effects: effects,
      );
      if (time > Duration.zero) {
        return _CurveSimulation(
          from: from,
          to: to,
          seconds: time.inMicroseconds / Duration.microsecondsPerSecond,
          curve: shape,
        );
      }
    }
    return rawSpringSimulation(
      springOf(motion, effects: effects),
      from: from,
      to: to,
      velocity: velocity,
    );
  }

  // ω₀t at which a critically damped spring let go from rest is within
  // 0.001 of its target: (1 + x)e^(−x) = 0.001.
  static const double _criticalSettling = 9.2334;

  @override
  bool operator ==(Object other) =>
      other is RawMotionPolicy && other.mode == mode;

  @override
  int get hashCode => mode.hashCode;
}

// A timed token's way from [from] to [to], as [RawMotion.drive] runs it.
class _CurveSimulation extends Simulation {
  _CurveSimulation({
    required this.from,
    required this.to,
    required this.seconds,
    required this.curve,
  });

  final double from;
  final double to;
  final double seconds;
  final Curve curve;

  @override
  double x(double time) =>
      from + (to - from) * curve.transform((time / seconds).clamp(0.0, 1.0));

  // Its speed, for the spring that takes over: over half a millisecond on
  // either side.
  @override
  double dx(double time) {
    final before = math.max(0.0, time - 0.0005);
    final after = math.min(seconds, time + 0.0005);
    return after <= before ? 0 : (x(after) - x(before)) / (after - before);
  }

  @override
  bool isDone(double time) => time >= seconds;
}

// The spring of no motion ([RawMotionMode.off]): [rawSpringSimulation] on it
// starts at its target; Flutter's own physics, critically damped at this
// stiffness, land within a frame.
const SpringDescription _landing = SpringDescription(
  mass: 1,
  stiffness: 1e12,
  damping: 2e6,
);

/// When a spring counts as finished: within 0.001 of its target and slower than
/// 0.1 a second, in the controller's own units.
///
/// {@category Motion & haptics}
const Tolerance rawSpringTolerance = Tolerance(velocity: 0.1);

/// The simulation of [spring] from [from] to [to], starting at [velocity] units
/// a second. It ends exactly at [to].
///
/// {@category Motion & haptics}
SpringSimulation rawSpringSimulation(
  SpringDescription spring, {
  required double from,
  required double to,
  double velocity = 0,
  Tolerance tolerance = rawSpringTolerance,
}) => identical(spring, _landing)
    ? SpringSimulation(spring, to, to, 0, tolerance: tolerance, snapToEnd: true)
    : SpringSimulation(
        spring,
        from,
        to,
        velocity,
        tolerance: tolerance,
        snapToEnd: true,
      );

/// Runs an [AnimationController] on a spring.
///
/// {@category Motion & haptics}
extension RawSpringDrive on AnimationController {
  /// Moves the controller to [target] on [spring], ending exactly there.
  /// [velocity] defaults to the controller's own, so it keeps its speed when
  /// the target changes on the way.
  ///
  /// Use `AnimationController.unbounded` for a spring that overshoots; another
  /// controller cuts it off at its bounds.
  TickerFuture springTo(
    double target,
    SpringDescription spring, {
    double? velocity,
    Tolerance tolerance = rawSpringTolerance,
  }) => animateWith(
    rawSpringSimulation(
      spring,
      from: value,
      to: target,
      velocity: velocity ?? this.velocity,
      tolerance: tolerance,
    ),
  );
}

/// How a component moves from one state to the next: on a spring
/// ([RawMotion.spring]), for a time on a curve ([RawMotion.timed]) or at once
/// ([RawMotion.none]).
///
/// ```dart
/// const press = RawMotion.spring(dampingRatio: 0.8, stiffness: 1400);
/// const fade = RawMotion.timed(duration: Duration(milliseconds: 150));
/// final fromFlutter = RawMotion.fromAnimationStyle(
///   AnimationStyle.noAnimation,
/// );
/// ```
///
/// {@category Motion & haptics}
@immutable
sealed class RawMotion with Diagnosticable {
  const RawMotion();

  /// A spring with a damping ratio and a stiffness.
  const factory RawMotion.spring({
    required double dampingRatio,
    required double stiffness,
  }) = RawSpringMotion;

  /// A motion of [duration] on [curve]; [reverseDuration] and [reverseCurve]
  /// are for the way back, the same when null.
  ///
  /// Dialogs, popovers, sheets and toasts use a spring of that duration in its
  /// place, unless [exact] is true.
  const factory RawMotion.timed({
    required Duration duration,
    Curve curve,
    Duration? reverseDuration,
    Curve? reverseCurve,
    bool exact,
  }) = RawTimedMotion;

  /// No motion: it changes at once.
  static const RawMotion none = RawNoMotion._();

  /// A motion from Flutter's [AnimationStyle]. A duration that is null is 200
  /// ms and a curve that is null is [Curves.easeInOut]; a duration of zero is
  /// [none].
  factory RawMotion.fromAnimationStyle(AnimationStyle style) {
    final duration = style.duration;
    if (duration == Duration.zero) return none;
    return RawTimedMotion(
      duration: duration ?? const Duration(milliseconds: 200),
      curve: style.curve ?? Curves.easeInOut,
      reverseDuration: style.reverseDuration,
      reverseCurve: style.reverseCurve,
    );
  }

  /// Moves [controller] to [target]. Set [effects] for a fade or a colour
  /// change.
  ///
  /// A spring keeps the controller's speed. A timed motion takes its whole
  /// duration for the controller's whole range and less for a shorter way.
  /// Under [RawMotionMode.reduced] a curve that overshoots becomes
  /// [Curves.easeInOut] and an effect ends within 100 ms.
  TickerFuture drive(
    AnimationController controller,
    double target, {
    RawMotionMode mode = RawMotionMode.full,
    bool effects = false,
  }) {
    final from = controller.value;
    final back = target < from;
    if (mode == RawMotionMode.off ||
        (target == from && !controller.isAnimating)) {
      return _land(controller, target);
    }
    switch (this) {
      case RawNoMotion():
        return _land(controller, target);
      case final RawSpringMotion spring:
        final simulation = rawSpringSimulation(
          _springUnder(spring, mode, effects),
          from: from,
          to: target,
          velocity: controller.velocity,
        );
        return back
            ? controller.animateBackWith(simulation)
            : controller.animateWith(simulation);
      case final RawTimedMotion timed:
        final (time, shape) = timed._way(
          back: back,
          mode: mode,
          effects: effects,
        );
        final range = controller.upperBound - controller.lowerBound;
        final share = range.isFinite && range > 0
            ? (target - from).abs() / range
            : 1.0;
        final travel = time * share;
        if (travel == Duration.zero) return _land(controller, target);
        return back
            ? controller.animateBack(target, duration: travel, curve: shape)
            : controller.animateTo(target, duration: travel, curve: shape);
    }
  }

  static const Duration _reducedEffects = Duration(milliseconds: 100);

  static TickerFuture _land(AnimationController controller, double target) {
    controller.value = target;
    return TickerFuture.complete();
  }

  // Whether [curve] leaves 0 to 1 anywhere (a back or elastic curve).
  static bool _overshoots(Curve curve) {
    for (var i = 1; i < 64; i++) {
      final y = curve.transform(i / 64);
      if (y < 0 || y > 1) return true;
    }
    return false;
  }

  /// A motion between [a] and [b]. Two springs or two durations blend; anything
  /// else, curves too, switches halfway.
  static RawMotion? lerp(RawMotion? a, RawMotion? b, double t) {
    if (identical(a, b)) return a;
    double between(double x, double y) {
      final v = lerpDouble(x, y, t)!;
      return v > 0 ? v : math.min(x, y);
    }

    Duration time(Duration x, Duration y) {
      final v = lerpDouble(x.inMicroseconds, y.inMicroseconds, t)!.round();
      return Duration(microseconds: math.max(0, v));
    }

    return switch ((a, b)) {
      (final RawSpringMotion a, final RawSpringMotion b) => RawSpringMotion(
        dampingRatio: between(a.dampingRatio, b.dampingRatio),
        stiffness: between(a.stiffness, b.stiffness),
      ),
      (final RawTimedMotion a, final RawTimedMotion b) => RawTimedMotion(
        duration: time(a.duration, b.duration),
        curve: t < .5 ? a.curve : b.curve,
        reverseDuration: a.reverseDuration == null && b.reverseDuration == null
            ? null
            : time(
                a.reverseDuration ?? a.duration,
                b.reverseDuration ?? b.duration,
              ),
        reverseCurve: t < .5 ? a.reverseCurve : b.reverseCurve,
        exact: t < .5 ? a.exact : b.exact,
      ),
      _ => t < .5 ? a : b,
    };
  }

  /// How long [motion] takes, for widgets that animate by time, such as
  /// `AnimatedContainer`. Use it together with [curveOf], and set [effects] for
  /// a fade or a colour change.
  ///
  /// A spring's duration is the time until it has come to rest, a minute at
  /// most.
  ///
  /// ```dart
  /// AnimatedOpacity(
  ///   opacity: .5,
  ///   duration: RawMotion.durationOf(
  ///     fade,
  ///     mode: RawMotionScope.of(context),
  ///     effects: true,
  ///   ),
  ///   curve: RawMotion.curveOf(
  ///     fade,
  ///     mode: RawMotionScope.of(context),
  ///     effects: true,
  ///   ),
  ///   child: const Text('Saved'),
  /// )
  /// ```
  static Duration durationOf(
    RawMotion motion, {
    RawMotionMode mode = RawMotionMode.full,
    bool effects = false,
  }) {
    if (mode == RawMotionMode.off) return Duration.zero;
    return switch (motion) {
      RawNoMotion() => Duration.zero,
      final RawSpringMotion spring => _SpringCurve(
        _springUnder(spring, mode, effects),
      ).settling,
      RawTimedMotion(:final duration) =>
        mode == RawMotionMode.reduced && effects && duration > _reducedEffects
            ? _reducedEffects
            : duration,
    };
  }

  /// The curve of [motion], for widgets that animate by time. Use it together
  /// with [durationOf].
  ///
  /// A spring's curve follows its path, including the overshoot. Under
  /// [RawMotionMode.reduced] a curve that overshoots becomes
  /// [Curves.easeInOut]. With no motion it is [Curves.linear].
  ///
  /// ```dart
  /// AnimatedContainer(
  ///   duration: RawMotion.durationOf(press),
  ///   curve: RawMotion.curveOf(press),
  ///   width: 320,
  ///   child: const Text('Panel'),
  /// )
  /// ```
  static Curve curveOf(
    RawMotion motion, {
    RawMotionMode mode = RawMotionMode.full,
    bool effects = false,
  }) {
    if (mode == RawMotionMode.off) return Curves.linear;
    return switch (motion) {
      RawNoMotion() => Curves.linear,
      final RawSpringMotion spring => _SpringCurve(
        _springUnder(spring, mode, effects),
      ),
      RawTimedMotion(:final curve) =>
        mode == RawMotionMode.reduced && !effects && _overshoots(curve)
            ? Curves.easeInOut
            : curve,
    };
  }

  // The spring [motion] runs as under [mode]: [RawMotionPolicy]'s.
  static SpringDescription _springUnder(
    RawSpringMotion motion,
    RawMotionMode mode,
    bool effects,
  ) {
    final policy = RawMotionPolicy(mode: mode);
    return effects
        ? policy.effects(
            dampingRatio: motion.dampingRatio,
            stiffness: motion.stiffness,
          )
        : policy.spatial(
            dampingRatio: motion.dampingRatio,
            stiffness: motion.stiffness,
          );
  }
}

// A spring's path from rest at 0 to 1 as [RawMotion.drive] runs it, over
// its settling time: what [RawMotion.curveOf] gives for a spring.
@immutable
class _SpringCurve extends Curve {
  _SpringCurve(this.spring)
    : _path = rawSpringSimulation(spring, from: 0, to: 1);

  final SpringDescription spring;
  final SpringSimulation _path;

  // How long the path takes to settle within rawSpringTolerance: a
  // millisecond at a time, to a minute at most.
  late final Duration settling = () {
    var ms = 0;
    while (ms < 60000 && !_path.isDone(ms / 1000)) {
      ms++;
    }
    return Duration(milliseconds: ms);
  }();

  @override
  double transformInternal(double t) =>
      _path.x(t * settling.inMicroseconds / 1e6);

  @override
  bool operator ==(Object other) =>
      other is _SpringCurve &&
      other.spring.mass == spring.mass &&
      other.spring.stiffness == spring.stiffness &&
      other.spring.damping == spring.damping;

  @override
  int get hashCode =>
      Object.hash(spring.mass, spring.stiffness, spring.damping);

  @override
  String toString() =>
      'spring (mass ${spring.mass}, stiffness ${spring.stiffness}, damping '
      '${spring.damping})';
}

/// A motion on a spring ([RawMotion.spring]).
///
/// {@category Motion & haptics}
final class RawSpringMotion extends RawMotion {
  /// A spring with [dampingRatio] and [stiffness].
  const RawSpringMotion({required this.dampingRatio, required this.stiffness})
    : assert(dampingRatio > 0 && stiffness > 0);

  /// The damping ratio: 1 doesn't overshoot, less than 1 does.
  final double dampingRatio;

  /// The stiffness, for a mass of 1; higher is faster.
  final double stiffness;

  /// Flutter's spring for it.
  SpringDescription get spring =>
      rawSpring(dampingRatio: dampingRatio, stiffness: stiffness);

  @override
  bool operator ==(Object other) =>
      other is RawSpringMotion &&
      other.dampingRatio == dampingRatio &&
      other.stiffness == stiffness;

  @override
  int get hashCode => Object.hash(dampingRatio, stiffness);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('dampingRatio', dampingRatio))
      ..add(DoubleProperty('stiffness', stiffness));
  }
}

/// A motion with a duration and a curve ([RawMotion.timed]).
///
/// {@category Motion & haptics}
final class RawTimedMotion extends RawMotion {
  /// A motion of [duration] on [curve]; the way back is the same unless you set
  /// [reverseDuration] or [reverseCurve].
  const RawTimedMotion({
    required this.duration,
    this.curve = Curves.easeInOut,
    this.reverseDuration,
    this.reverseCurve,
    this.exact = false,
  });

  /// How long it takes.
  final Duration duration;

  /// Its curve.
  final Curve curve;

  /// How long the way back takes; null uses [duration].
  final Duration? reverseDuration;

  /// The curve of the way back, as a `CurvedAnimation`'s reverse curve; null
  /// uses [curve].
  final Curve? reverseCurve;

  /// Whether dialogs, popovers, menus, sheets and toasts open and close with
  /// exactly this duration and curve. When false, they use a spring that takes
  /// [duration].
  ///
  /// A movement that is caught by a finger or sent elsewhere on its way goes on
  /// with the spring.
  final bool exact;

  // The time and the curve of a whole travel, there or [back], under [mode].
  (Duration, Curve) _way({
    required bool back,
    required RawMotionMode mode,
    required bool effects,
  }) {
    var time = back ? reverseDuration ?? duration : duration;
    // Back, the curve runs as a CurvedAnimation's reverse curve does.
    var shape = back ? (reverseCurve ?? curve).flipped : curve;
    if (mode == RawMotionMode.reduced) {
      if (effects) {
        time = time < RawMotion._reducedEffects
            ? time
            : RawMotion._reducedEffects;
      } else if (RawMotion._overshoots(shape)) {
        shape = Curves.easeInOut;
      }
    }
    return (time, shape);
  }

  /// As Flutter's [AnimationStyle].
  AnimationStyle get style => AnimationStyle(
    duration: duration,
    curve: curve,
    reverseDuration: reverseDuration,
    reverseCurve: reverseCurve,
  );

  @override
  bool operator ==(Object other) =>
      other is RawTimedMotion &&
      other.duration == duration &&
      other.curve == curve &&
      other.reverseDuration == reverseDuration &&
      other.reverseCurve == reverseCurve &&
      other.exact == exact;

  @override
  int get hashCode =>
      Object.hash(duration, curve, reverseDuration, reverseCurve, exact);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(DiagnosticsProperty<Curve>('curve', curve))
      ..add(
        DiagnosticsProperty<Duration>(
          'reverseDuration',
          reverseDuration,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Curve>(
          'reverseCurve',
          reverseCurve,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('exact', value: exact, ifTrue: 'exact'));
  }
}

/// No motion ([RawMotion.none]).
///
/// {@category Motion & haptics}
final class RawNoMotion extends RawMotion {
  const RawNoMotion._();
}
