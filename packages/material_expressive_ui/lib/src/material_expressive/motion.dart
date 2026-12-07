/// Spring motion specifications and animated widgets for the Expressive theme.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/motion/baked_motion.dart';
import 'internal/tokens/keys.g.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawMotionPolicy,
        RawSpringDrive,
        rawSpringSimulation,
        rawSpringTolerance;

export 'internal/tokens/keys.g.dart' show ExpressiveMotionKey;

/// A spring's pace: Compose's fast, default and slow.
enum ExpressiveMotionSpeed {
  /// Small components and quick feedback: a press, a toggle, a check.
  fast,

  /// Compose's `default`: most transitions.
  normal,

  /// Large surfaces and long travel: a sheet, a full-screen change.
  slow,
}

/// The motion of one theme, or of one place in the tree ([of]).
@immutable
class ExpressiveMotion with Diagnosticable {
  /// A motion of the given [scheme], in [mode]: full, reduced or off.
  const ExpressiveMotion({
    required this.scheme,
    this.mode = RawMotionMode.full,
  });

  /// The motion in force at [context]: the theme's scheme, Standard inside
  /// an [ExpressiveStandardMotion], reduced when the platform asks
  /// animations to be disabled, and as an app's `RawMotionScope` asks
  /// (`RawMotionMode.off`: every spring lands at once). What every
  /// component reads.
  factory ExpressiveMotion.of(BuildContext context) {
    final scheme = context.expressiveTheme.motion.scheme;
    return ExpressiveMotion(
      // A theme with no motion keeps none inside a Standard subtree.
      scheme:
          scheme != ExpressiveMotionScheme.none &&
              ExpressiveStandardMotion.pinnedAt(context)
          ? ExpressiveMotionScheme.standard
          : scheme,
      mode: RawMotionScope.of(context),
    );
  }

  /// The scheme the springs come from.
  final ExpressiveMotionScheme scheme;

  /// How much the springs move: in full, or not at all. Reduced (Reduce
  /// Motion) runs as off, every spring landing at once, as Compose's do when
  /// the platform turns animations off ([policy]).
  final RawMotionMode mode;

  /// Whether motion is reduced or off: parts that hold still under Reduce
  /// Motion (a carousel's autoplay, a splash) hold still.
  bool get reduceMotion => mode != RawMotionMode.full;

  /// This motion with [scheme] or [mode] replaced.
  ///
  /// ```dart
  /// context.expressiveTheme.motion.copyWith(scheme: ExpressiveMotionScheme.standard)
  /// ```
  ExpressiveMotion copyWith({
    ExpressiveMotionScheme? scheme,
    RawMotionMode? mode,
  }) =>
      ExpressiveMotion(scheme: scheme ?? this.scheme, mode: mode ?? this.mode);

  /// [a] until halfway, then [b]: a scheme is a set of springs, not a
  /// value between two others, so a theme's lerp switches it.
  static ExpressiveMotion lerp(
    ExpressiveMotion a,
    ExpressiveMotion b,
    double t,
  ) => t < .5 ? a : b;

  /// Expressive's policy this motion runs under: Reduce Motion cuts, as
  /// Compose does (the platform's animator scale at 0 lands every animation
  /// at once), so [RawMotionMode.reduced] runs as [RawMotionMode.off]
  /// rather than as Expressive's critically damped springs.
  RawMotionPolicy get policy => RawMotionPolicy(
    mode: mode == RawMotionMode.full ? RawMotionMode.full : RawMotionMode.off,
  );

  /// The scheme's token for [key], as generated, before Reduce Motion: a
  /// spring of damping ratio ζ and stiffness k (unit mass).
  RawSpringMotion tokenOf(ExpressiveMotionKey key) {
    final token = expressiveSpringTokenOf(scheme, key);
    return RawSpringMotion(
      dampingRatio: token.dampingRatio,
      stiffness: token.stiffness,
    );
  }

  /// Whether [key] moves, resizes or reshapes (spatial) rather than fades or
  /// recolours (effects).
  static bool isSpatial(ExpressiveMotionKey key) => expressiveIsSpatialKey(key);

  /// The spring [key] runs here: the scheme's token through [policy] (under
  /// Reduce Motion one that lands at once).
  SpringDescription spring(ExpressiveMotionKey key) {
    final token = expressiveSpringTokenOf(scheme, key);
    return expressiveIsSpatialKey(key)
        ? policy.spatial(
            dampingRatio: token.dampingRatio,
            stiffness: token.stiffness,
          )
        : policy.effects(
            dampingRatio: token.dampingRatio,
            stiffness: token.stiffness,
          );
  }

  /// The spatial spring at [speed].
  SpringDescription spatial([
    ExpressiveMotionSpeed speed = ExpressiveMotionSpeed.normal,
  ]) => spring(switch (speed) {
    ExpressiveMotionSpeed.fast => ExpressiveMotionKey.fastSpatial,
    ExpressiveMotionSpeed.normal => ExpressiveMotionKey.defaultSpatial,
    ExpressiveMotionSpeed.slow => ExpressiveMotionKey.slowSpatial,
  });

  /// The effects spring at [speed].
  SpringDescription effects([
    ExpressiveMotionSpeed speed = ExpressiveMotionSpeed.normal,
  ]) => spring(switch (speed) {
    ExpressiveMotionSpeed.fast => ExpressiveMotionKey.fastEffects,
    ExpressiveMotionSpeed.normal => ExpressiveMotionKey.defaultEffects,
    ExpressiveMotionSpeed.slow => ExpressiveMotionKey.slowEffects,
  });

  /// Compose's `fastSpatialSpec`.
  SpringDescription get fastSpatial => spring(ExpressiveMotionKey.fastSpatial);

  /// Compose's `defaultSpatialSpec`.
  SpringDescription get defaultSpatial =>
      spring(ExpressiveMotionKey.defaultSpatial);

  /// Compose's `slowSpatialSpec`.
  SpringDescription get slowSpatial => spring(ExpressiveMotionKey.slowSpatial);

  /// Compose's `fastEffectsSpec`.
  SpringDescription get fastEffects => spring(ExpressiveMotionKey.fastEffects);

  /// Compose's `defaultEffectsSpec`.
  SpringDescription get defaultEffects =>
      spring(ExpressiveMotionKey.defaultEffects);

  /// Compose's `slowEffectsSpec`.
  SpringDescription get slowEffects => spring(ExpressiveMotionKey.slowEffects);

  @override
  bool operator ==(Object other) =>
      other is ExpressiveMotion && other.scheme == scheme && other.mode == mode;

  @override
  int get hashCode => Object.hash(scheme, mode);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ExpressiveMotionScheme>('scheme', scheme))
      ..add(
        EnumProperty<RawMotionMode>(
          'mode',
          mode,
          defaultValue: RawMotionMode.full,
        ),
      );
  }
}

/// `context.expressiveMotion`: [ExpressiveMotion.of].
extension ExpressiveMotionContext on BuildContext {
  /// The motion in force here ([ExpressiveMotion.of]).
  ExpressiveMotion get expressiveMotion => ExpressiveMotion.of(this);
}

/// Pins everything below it to the Standard scheme: an Expressive app's
/// dense data, a settings list, a table. The swap goes one way:
/// nothing pins Expressive, so a Standard app never bounces. It follows its
/// subtree into overlays and routes that capture themes.
class ExpressiveStandardMotion extends InheritedTheme {
  /// A scope pinning [child] to the Standard scheme.
  const ExpressiveStandardMotion({required super.child, super.key});

  /// Whether [context] is inside an [ExpressiveStandardMotion].
  static bool pinnedAt(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExpressiveStandardMotion>() !=
      null;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ExpressiveStandardMotion(child: child);

  @override
  bool updateShouldNotify(ExpressiveStandardMotion oldWidget) => false;
}

/// Linear interpolation of [T] at `t` (which a spatial spring carries past
/// 1 when it overshoots).
typedef ExpressiveLerp<T> = T Function(T a, T b, double t);

/// A number that springs to each new [value] on the spring [motion] names,
/// in the value's own units: a retarget mid-flight keeps its momentum, and
/// an underdamped spring overshoots [value] before it settles exactly on it.
class ExpressiveSpringValue extends StatefulWidget {
  /// A number that springs to [value] on [motion], built by [builder].
  const ExpressiveSpringValue({
    required this.value,
    required this.motion,
    required this.builder,
    this.token,
    this.child,
    super.key,
  });

  /// The value to spring to. The first build shows it without motion.
  final double value;

  /// The spring, read at [ExpressiveMotion.of] when [value] changes.
  final ExpressiveMotionKey motion;

  /// The motion that runs in place of [motion]'s spring, when given: a
  /// part's style `motion` (a spring, a duration on a curve, or
  /// `RawMotion.none`). The mode in force (`RawMotionScope.of`) still
  /// holds, [motion] saying whether it is an effect or a move.
  final RawMotion? token;

  /// Builds the subtree at the current value.
  final ValueWidgetBuilder<double> builder;

  /// Passed through to [builder] unchanged.
  final Widget? child;

  @override
  State<ExpressiveSpringValue> createState() => _ExpressiveSpringValueState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(EnumProperty<ExpressiveMotionKey>('motion', motion))
      ..add(DiagnosticsProperty<RawMotion>('token', token, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueWidgetBuilder<double>>.has('builder', builder),
      );
  }
}

class _ExpressiveSpringValueState extends State<ExpressiveSpringValue>
    with SingleTickerProviderStateMixin {
  // An unchanged surface needs no ticker or animation element. Keep the
  // builder at one stable position when its first animation starts.
  AnimationController? _controller;

  void _tick() => setState(() {});

  @override
  void didUpdateWidget(ExpressiveSpringValue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      final controller = _controller ??= AnimationController.unbounded(
        vsync: this,
        value: oldWidget.value,
      )..addListener(_tick);
      final token = widget.token;
      if (token != null) {
        token.drive(
          controller,
          widget.value,
          mode: ExpressiveMotion.of(context).policy.mode,
          effects: !ExpressiveMotion.isSpatial(widget.motion),
        );
      } else {
        controller.springTo(
          widget.value,
          ExpressiveMotion.of(context).spring(widget.motion),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _controller?.value ?? widget.value, widget.child);
}

/// A value of any lerpable type that springs to each new [value] on the
/// spring [motion] names: the spring runs the progress from the value shown
/// when [value] changed to the new one, through [lerp] (so an underdamped
/// spring carries the lerp past the target before it settles exactly on
/// it). A retarget starts the new leg from where the value is, at rest.
class ExpressiveSpringTween<T> extends StatefulWidget {
  /// A value that springs to [value] on [motion], interpolated by [lerp] and built by [builder].
  const ExpressiveSpringTween({
    required this.value,
    required this.motion,
    required this.lerp,
    required this.builder,
    this.token,
    this.child,
    super.key,
  });

  /// The value to spring to. The first build shows it without motion.
  final T value;

  /// The spring, read at [ExpressiveMotion.of] when [value] changes.
  final ExpressiveMotionKey motion;

  /// The motion that runs in place of [motion]'s spring, when given: a
  /// part's style `motion` (a spring, a duration on a curve, or
  /// `RawMotion.none`). The mode in force (`RawMotionScope.of`) still
  /// holds, [motion] saying whether it is an effect or a move.
  final RawMotion? token;

  /// How [T] interpolates.
  final ExpressiveLerp<T> lerp;

  /// Builds the subtree at the current value.
  final ValueWidgetBuilder<T> builder;

  /// Passed through to [builder] unchanged.
  final Widget? child;

  @override
  State<ExpressiveSpringTween<T>> createState() =>
      _ExpressiveSpringTweenState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(EnumProperty<ExpressiveMotionKey>('motion', motion))
      ..add(DiagnosticsProperty<RawMotion>('token', token, defaultValue: null))
      ..add(ObjectFlagProperty<ExpressiveLerp<T>>.has('lerp', lerp))
      ..add(ObjectFlagProperty<ValueWidgetBuilder<T>>.has('builder', builder));
  }
}

class _ExpressiveSpringTweenState<T> extends State<ExpressiveSpringTween<T>>
    with SingleTickerProviderStateMixin {
  AnimationController? _progress;
  late T _from = widget.value;
  late T _to = widget.value;

  T get _current =>
      _progress == null ? _to : widget.lerp(_from, _to, _progress!.value);

  void _tick() => setState(() {});

  @override
  void didUpdateWidget(ExpressiveSpringTween<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _to) {
      _from = _current;
      _to = widget.value;
      final progress = _progress ??= AnimationController.unbounded(
        vsync: this,
        value: 1,
      )..addListener(_tick);
      progress.value = 0;
      final token = widget.token;
      if (token != null) {
        token.drive(
          progress,
          1,
          mode: ExpressiveMotion.of(context).policy.mode,
          effects: !ExpressiveMotion.isSpatial(widget.motion),
        );
      } else {
        progress.springTo(
          1,
          ExpressiveMotion.of(context).spring(widget.motion),
          velocity: 0,
        );
      }
    }
  }

  @override
  void dispose() {
    _progress?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _current, widget.child);
}

Color _lerpColor(Color a, Color b, double t) => Color.lerp(a, b, t)!;

Size _lerpSize(Size a, Size b, double t) => Size.lerp(a, b, t)!;

ShapeBorder _lerpShape(ShapeBorder a, ShapeBorder b, double t) =>
    ShapeBorder.lerp(a, b, t)!;

/// A colour that springs to each new [value] (an effects key, usually).
class ExpressiveSpringColor extends ExpressiveSpringTween<Color> {
  /// A colour that springs to [value] on [motion], built by [builder].
  const ExpressiveSpringColor({
    required super.value,
    required super.motion,
    required super.builder,
    super.token,
    super.child,
    super.key,
  }) : super(lerp: _lerpColor);
}

/// A size that springs to each new [value] (a spatial key, usually).
class ExpressiveSpringSize extends ExpressiveSpringTween<Size> {
  /// A size that springs to [value] on [motion], built by [builder].
  const ExpressiveSpringSize({
    required super.value,
    required super.motion,
    required super.builder,
    super.token,
    super.child,
    super.key,
  }) : super(lerp: _lerpSize);
}

/// A shape that springs to each new [value] through [ShapeBorder.lerp] (a
/// spatial key, usually: a press or selection morph). A shape morph between
/// library polygons is `shape.dart`'s; this one reshapes corners.
class ExpressiveSpringShape extends ExpressiveSpringTween<ShapeBorder> {
  /// A shape that springs to [value] on [motion], built by [builder].
  const ExpressiveSpringShape({
    required super.value,
    required super.motion,
    required super.builder,
    super.token,
    super.child,
    super.key,
  }) : super(lerp: _lerpShape);
}
