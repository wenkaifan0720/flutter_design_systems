/// Motion: a design system's motion tokens ([RawMotion]: a spring, a duration
/// on a curve, or none), the one mapping from a spring token (damping ratio ζ,
/// stiffness k) to Flutter's physics, the motion policy (the reader's Reduce
/// Motion and an app's [RawMotionScope]), and controller helpers.
///
/// A design system's theme holds its tokens as [RawMotion] values, a part's
/// `RawStyle.motion` overrides its own, and [RawMotion.drive] runs one on a
/// controller under the mode in force ([RawMotionScope.of]). Springs stay the
/// parts' own motion: (ζ, k) pairs, Material's from Compose's
/// `ExpressiveMotionTokens` / `StandardMotionTokens`, run through [rawSpring],
/// [RawMotionPolicy] and [RawSpringDrive.springTo].
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart' show SpringSimulation, Tolerance;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/widgets.dart';

/// Whether motion is reduced at [context]: the reader asked for it (Android's
/// Remove animations or the web's prefers-reduced-motion
/// ([MediaQuery.disableAnimationsOf]), or iOS's Reduce Motion (dart:ui's
/// `AccessibilityFeatures.reduceMotion`, which MediaQuery does not carry)),
/// or an app's [RawMotionScope] asks for reduced motion or none
/// ([RawMotionScope.of] is not [RawMotionMode.full]).
///
/// [context] builds again when any of them changes. A change of iOS's comes
/// as a build, not as `didChangeDependencies`, so a State reads it in
/// `build` or as it acts, not once in `didChangeDependencies`.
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

/// How much a part moves: as its design, reduced, or not at all.
///
/// {@category Motion & haptics}
enum RawMotionMode {
  /// Every motion as its token says.
  full,

  /// Reduced, as a reader's Reduce Motion asks: a spatial spring is
  /// critically damped (nothing overshoots), a timed one keeps its time on a
  /// curve that does not overshoot, an effects motion (a fade, a colour)
  /// ends within 150 ms; parts that hold still under Reduce Motion (a
  /// carousel, a page transition) hold still.
  reduced,

  /// None: every spring and timing lands at its end at once.
  off,
}

/// The motion an app asks for below it: [RawMotionMode.off] turns every
/// part's motion off (a test's screenshots, a kiosk, an app's own setting),
/// [RawMotionMode.reduced] reduces it as a reader's Reduce Motion does.
///
/// The reader's own setting still holds: [of] gives the stricter of the
/// two, so a scope of [RawMotionMode.full] never undoes a reader's Reduce
/// Motion. A scope inside another replaces it for its subtree, as a theme
/// does.
///
/// ```dart
/// const RawMotionScope(mode: RawMotionMode.off, child: Text('App'))
/// ```
///
/// {@category Motion & haptics}
class RawMotionScope extends InheritedTheme {
  /// Asks for [mode] below it.
  const RawMotionScope({super.key, required this.mode, required super.child});

  /// The motion the app asks for.
  final RawMotionMode mode;

  /// The motion in force at [context]: the stricter of the nearest scope's
  /// [mode] ([RawMotionMode.full] without one) and the reader's Reduce
  /// Motion ([RawMotionMode.reduced] when they asked for it). [context]
  /// builds again when either changes.
  static RawMotionMode of(BuildContext context) => _stricter(
    context.dependOnInheritedWidgetOfExactType<RawMotionScope>()?.mode ??
        RawMotionMode.full,
    _readerReducesMotion(context) ? RawMotionMode.reduced : RawMotionMode.full,
  );

  /// The stricter of [a] and [b]: off over reduced over full.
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
// that read it is built again when it changes.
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
    // Mid-build an element may be marked only under the one building.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _rebuild());
    } else {
      _rebuild();
    }
  }

  void _rebuild() {
    _readers.removeWhere(_gone);
    for (final reader in _readers) {
      reader.target?.markNeedsBuild();
    }
  }
}

/// The Flutter spring for the token (ζ = [dampingRatio], k = [stiffness]):
/// `SpringDescription.withDampingRatio(mass: 1, stiffness: k, ratio: ζ)`,
/// so damping = 2ζ√k. Compose's `spring(dampingRatio, stiffness)` is
/// written against unit mass, so the two run the same curve.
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

/// The motion policy: which spring a component actually runs, under the
/// mode in force ([RawMotionScope.of]).
///
/// Under reduced motion ([RawMotionMode.reduced]) every SPATIAL
/// spring — one that moves, resizes or reshapes something — is critically
/// damped: ζ = 1 at the token's stiffness, so nothing overshoots or
/// bounces and it still arrives on the token's timescale. EFFECTS springs
/// (opacity, colour) become a short fade: critically damped at no less than
/// [reducedEffectsStiffness], so a fade or a colour change settles within
/// 150 ms and nothing lingers, without being cut to an instant change (an
/// instant change reads as a flash). A token already faster keeps its
/// stiffness. With motion off ([RawMotionMode.off]) both give a spring that
/// lands at once: [rawSpringSimulation] (and so [RawSpringDrive.springTo])
/// starts it at its target, and Flutter's own physics on it lands within a
/// frame.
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
  /// The policy for [mode].
  const RawMotionPolicy({this.mode = RawMotionMode.full});

  /// The policy in force at [context] ([RawMotionScope.of]: an app's scope
  /// and the reader's Reduce Motion, the stricter); [context] builds again
  /// when either changes.
  factory RawMotionPolicy.of(BuildContext context) =>
      RawMotionPolicy(mode: RawMotionScope.of(context));

  /// How much the parts move.
  final RawMotionMode mode;

  /// Whether motion is reduced or off: [mode] is not [RawMotionMode.full].
  bool get reduceMotion => mode != RawMotionMode.full;

  /// The spring a spatial token (ζ, k) runs under this policy: the token's
  /// own, critically damped (ζ = 1, same k) under reduced motion, or one that
  /// lands at once with motion off.
  SpringDescription spatial({
    required double dampingRatio,
    required double stiffness,
  }) => switch (mode) {
    RawMotionMode.full => rawSpring(
      dampingRatio: dampingRatio,
      stiffness: stiffness,
    ),
    RawMotionMode.reduced => rawSpring(dampingRatio: 1, stiffness: stiffness),
    RawMotionMode.off => _landing,
  };

  /// The least stiffness an effects spring runs at under reduced motion:
  /// critically damped at k = 3800 (Material's fastest effects token), a
  /// spring settles within [rawSpringTolerance] in 150 ms.
  static const double reducedEffectsStiffness = 3800;

  /// The spring an effects token (ζ, k) runs under this policy: the token's
  /// own, under reduced motion a short fade, critically damped (ζ = 1) at k
  /// or [reducedEffectsStiffness], whichever is stiffer, or one that lands at
  /// once with motion off.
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

  /// The spring a part that runs on a spring (one a drag, a fling or a new
  /// target turns mid-way, keeping its speed) runs [motion] on under this
  /// policy; [effects]: the motion is an effect (opacity, colour), not a
  /// move.
  ///
  /// A spring token runs as [spatial] (or, for an effect, [effects]) gives
  /// it. A timed token runs as the critically damped spring that settles
  /// within [rawSpringTolerance] in its duration, under this policy too; its
  /// curve and its way back are a timed part's own ([RawMotion.drive]).
  /// [RawMotion.none], a zero duration, or [RawMotionMode.off] lands at
  /// once.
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

  // ω₀t at which a critically damped spring let go from rest is within
  // 0.001 of its target: (1 + x)e^(−x) = 0.001.
  static const double _criticalSettling = 9.2334;

  @override
  bool operator ==(Object other) =>
      other is RawMotionPolicy && other.mode == mode;

  @override
  int get hashCode => mode.hashCode;
}

// The spring of no motion ([RawMotionMode.off]): [rawSpringSimulation] on it
// starts at its target; Flutter's own physics, critically damped at this
// stiffness, land within a frame.
const SpringDescription _landing = SpringDescription(
  mass: 1,
  stiffness: 1e12,
  damping: 2e6,
);

/// When a spring-driven controller counts as settled, in the controller's
/// own units (a 0–1 progress, or dp for a position):
///
/// - distance 0.001 — within a thousandth of the target: under a pixel for
///   any travel up to 1000 dp on a progress controller;
/// - velocity 0.1 units/s — above ω₀ × 0.001 for every Material spring
///   (ω₀ = √k ≤ 62 rad/s at k = 3800), so once a spring's swing is inside
///   the distance bound the velocity bound already holds; it exists so an
///   underdamped spring crossing the target at speed is not taken as
///   settled.
///
/// On settling the controller lands exactly on the target
/// ([SpringSimulation]'s `snapToEnd`).
///
/// {@category Motion & haptics}
const Tolerance rawSpringTolerance = Tolerance(velocity: 0.1);

/// The simulation of [spring] from [from] to [to], starting at [velocity]
/// units per second, that settles at [tolerance] and lands exactly on [to].
/// The spring [RawMotionPolicy] gives with motion off starts at [to], at
/// rest: it has landed.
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

/// Runs an [AnimationController] on a spring instead of a duration.
///
/// {@category Motion & haptics}
extension RawSpringDrive on AnimationController {
  /// Drives the controller from its current value to [target] on
  /// [spring] (`animateWith(SpringSimulation)`), settling at [tolerance]
  /// ([rawSpringTolerance]) exactly on [target]. [velocity] defaults to the
  /// controller's own, so a spring retargeted mid-flight keeps its
  /// momentum.
  ///
  /// Use an unbounded controller (`AnimationController.unbounded`) for an
  /// underdamped spring: a bounded one clamps the overshoot at its bounds.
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

/// A motion token: how a part moves from one state to the next. A spring
/// ([RawMotion.spring]: a damping ratio and a stiffness), a duration on a
/// curve ([RawMotion.timed]), or none ([RawMotion.none], which lands at
/// once).
///
/// A design system's theme holds its tokens as these; a part's
/// `RawStyle.motion` overrides its own; [drive] runs one on a controller under
/// the mode in force ([RawMotionScope.of]).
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

  /// A spring token: damping ratio ζ ([RawSpringMotion.dampingRatio]) and
  /// stiffness k ([RawSpringMotion.stiffness]), as [rawSpring] maps them.
  const factory RawMotion.spring({
    required double dampingRatio,
    required double stiffness,
  }) = RawSpringMotion;

  /// A timed token: [duration] for a whole travel on [curve], and
  /// [reverseDuration] / [reverseCurve] back (null: the same), as Flutter's
  /// `AnimationStyle` holds them.
  const factory RawMotion.timed({
    required Duration duration,
    Curve curve,
    Duration? reverseDuration,
    Curve? reverseCurve,
  }) = RawTimedMotion;

  /// No motion: the part lands at its end at once.
  static const RawMotion none = RawNoMotion._();

  /// Flutter's [AnimationStyle] as a token: `AnimationStyle.noAnimation` (a
  /// zero duration) is [none]; any other a timed token, its duration 200 ms
  /// and its curve [Curves.easeInOut] where the style leaves them unset.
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

  /// Runs [controller] from where it is to [target] on this token under
  /// [mode]; [effects]: the motion is an effect (opacity, colour), not a
  /// move.
  ///
  /// A spring runs as [RawMotionPolicy] gives it for [mode], keeping the
  /// controller's velocity. A timed token takes its duration for a whole
  /// travel across the controller's range and its share for part of one
  /// (as `AnimationController.animateTo` does); reduced, a move keeps its
  /// time on a curve that does not overshoot ([Curves.easeInOut] in place of
  /// one that does) and an effect ends within 150 ms. [none], or [mode]
  /// [RawMotionMode.off], sets the controller to [target] at once. A travel
  /// down runs as `animateBack` does, so the controller ends dismissed at
  /// its lower bound. A controller at rest on [target] stays there, its
  /// status as it was.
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
      case RawTimedMotion(
        :final duration,
        :final curve,
        :final reverseDuration,
        :final reverseCurve,
      ):
        var time = back ? reverseDuration ?? duration : duration;
        // Back, the curve runs as a CurvedAnimation's reverse curve does.
        var shape = back ? (reverseCurve ?? curve).flipped : curve;
        if (mode == RawMotionMode.reduced) {
          if (effects) {
            time = time < _reducedEffects ? time : _reducedEffects;
          } else if (_overshoots(shape)) {
            shape = Curves.easeInOut;
          }
        }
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

  static const Duration _reducedEffects = Duration(milliseconds: 150);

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

  /// Between [a] and [b], for a theme that lerps: two springs blend their
  /// damping ratio and stiffness, two timed tokens their durations (their
  /// curves step at half way); any other pair steps at half way. A value a
  /// curve would take to 0 or under (past either end) stays at the smaller
  /// of the two.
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
      ),
      _ => t < .5 ? a : b,
    };
  }

  /// The time a part that animates by time (an `AnimatedContainer`, an
  /// `AnimatedOpacity`, a transition's duration) runs [motion] for under
  /// [mode]; [effects]: the motion is an effect (opacity, colour), not a
  /// move. With [curveOf], such a part moves as [drive] moves a controller
  /// through a whole travel.
  ///
  /// A timed token gives its duration (reduced, an effect's is at most
  /// 150 ms). A spring gives its settling time: how long [drive] runs it
  /// from rest across a whole travel, under the spring [RawMotionPolicy]
  /// gives for [mode], until it is within [rawSpringTolerance] of its end
  /// (to a millisecond; at most a minute). [none], or [mode]
  /// [RawMotionMode.off], is [Duration.zero].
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

  /// The curve a part that animates by time runs [motion] on, for
  /// [durationOf]'s time under [mode] ([effects]: an effect, not a move).
  ///
  /// A timed token gives its curve (reduced, a move whose curve overshoots
  /// runs on [Curves.easeInOut]). A spring gives its own path from rest to
  /// its end, overshoot and all, as [drive] runs it, so a part that animates
  /// by time moves as one driven by the spring would. [none], or [mode]
  /// [RawMotionMode.off], gives [Curves.linear]: the part lands at once.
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

/// A spring token ([RawMotion.spring]): ζ and k, run through [rawSpring].
///
/// {@category Motion & haptics}
final class RawSpringMotion extends RawMotion {
  /// The spring of ζ = [dampingRatio], k = [stiffness].
  const RawSpringMotion({required this.dampingRatio, required this.stiffness})
    : assert(dampingRatio > 0 && stiffness > 0);

  /// The damping ratio ζ: 1 critically damped, under 1 overshooting.
  final double dampingRatio;

  /// The stiffness k, at unit mass.
  final double stiffness;

  /// The Flutter spring ([rawSpring]).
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

/// A timed token ([RawMotion.timed]): a duration on a curve.
///
/// {@category Motion & haptics}
final class RawTimedMotion extends RawMotion {
  /// [duration] for a whole travel on [curve]; back on [reverseDuration] and
  /// [reverseCurve] (null: the same).
  const RawTimedMotion({
    required this.duration,
    this.curve = Curves.easeInOut,
    this.reverseDuration,
    this.reverseCurve,
  });

  /// How long a whole travel takes.
  final Duration duration;

  /// The curve it runs on.
  final Curve curve;

  /// How long a whole travel back takes; null: [duration].
  final Duration? reverseDuration;

  /// The curve back, as a `CurvedAnimation`'s reverse curve; null: [curve].
  final Curve? reverseCurve;

  /// As Flutter's [AnimationStyle], for a widget that takes one.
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
      other.reverseCurve == reverseCurve;

  @override
  int get hashCode =>
      Object.hash(duration, curve, reverseDuration, reverseCurve);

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
      );
  }
}

/// No motion ([RawMotion.none]): a part lands at its end at once.
///
/// {@category Motion & haptics}
final class RawNoMotion extends RawMotion {
  const RawNoMotion._();
}
