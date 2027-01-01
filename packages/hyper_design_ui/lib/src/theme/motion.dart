import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:ui_core/ui_core.dart';

/// How the parts of HyperOS move: their springs and durations, for a component
/// of your own.
///
/// ```dart
/// AnimatedSize(
///   duration: RawMotion.durationOf(
///     HyperMotion.fold,
///     mode: RawMotionScope.of(context),
///   ),
///   curve: RawMotion.curveOf(HyperMotion.fold),
///   child: details,
/// )
/// ```
///
/// {@category Theme}
abstract final class HyperMotion {
  /// The knob of a switch that moves.
  static const knob = RawMotion.spring(dampingRatio: 0.6, stiffness: 330);

  /// A knob that grows under a finger.
  static const grow = RawMotion.spring(dampingRatio: 0.6, stiffness: 987);

  /// A colour that changes with a state.
  static const color = RawMotion.spring(dampingRatio: 0.99, stiffness: 438.6);

  /// The start of a press.
  static const pressIn = RawMotion.spring(dampingRatio: 0.99, stiffness: 1755);

  /// The end of a press.
  static const pressOut = RawMotion.spring(dampingRatio: 0.99, stiffness: 439);

  /// The light on glass that goes out after a press.
  static const lightOut = RawMotion.spring(dampingRatio: 1, stiffness: 120);

  /// The start of hovering.
  static const hoverIn = RawMotion.spring(dampingRatio: 1, stiffness: 110);

  /// The end of hovering.
  static const hoverOut = RawMotion.spring(dampingRatio: 0.96, stiffness: 987);

  /// A card that gets smaller under a finger.
  static const sink = RawMotion.spring(dampingRatio: 0.8, stiffness: 600);

  /// A card that tilts.
  static const tilt = RawMotion.spring(dampingRatio: 0.6, stiffness: 400);

  /// A popover or a toast.
  static const pop = RawMotion.timed(
    duration: Duration(milliseconds: 480),
    reverseDuration: Duration(milliseconds: 150),
    curve: HyperSpringCurve(0.82, 362.5, 0.48),
    reverseCurve: Cubic(0.32, 0, 0.67, 0),
  );

  /// A menu that opens.
  static const menu = RawMotion.spring(dampingRatio: 0.86, stiffness: 273);

  /// A menu that closes.
  static const menuOut = RawMotion.spring(dampingRatio: 0.86, stiffness: 160);

  /// The pages of two destinations that move sideways.
  static const places = RawMotion.spring(dampingRatio: 0.92, stiffness: 341);

  /// A dialog that opens on a phone.
  static const dialog = RawMotion.spring(dampingRatio: 0.82, stiffness: 438.6);

  /// A dialog that opens on a wide window.
  static const wide = RawMotion.spring(dampingRatio: 0.8, stiffness: 438.6);

  /// A dialog that closes.
  static const dialogOut = RawMotion.spring(dampingRatio: 1, stiffness: 900);

  /// A sheet that opens.
  static const sheet = RawMotion.spring(dampingRatio: 0.9, stiffness: 273.4);

  /// A sheet that closes.
  static const sheetOut = RawMotion.spring(dampingRatio: 1, stiffness: 600);

  /// The background of what is chosen, which moves to another item.
  static const pill = RawMotion.spring(dampingRatio: 0.82, stiffness: 362.5);

  /// Something that folds, and the sidebar.
  static const fold = RawMotion.spring(dampingRatio: 1, stiffness: 322);

  /// The small title that appears.
  static const titleIn = RawMotion.spring(dampingRatio: 1, stiffness: 438.6);

  /// The small title that goes away.
  static const titleOut = RawMotion.spring(dampingRatio: 1, stiffness: 1755);

  /// A check mark that is drawn.
  static const tick = RawMotion.timed(
    duration: Duration(milliseconds: 300),
    reverseDuration: Duration(milliseconds: 150),
    curve: Cubic(0.4, 0, 0.2, 1),
  );
}

/// The duration and the curve of [motion] in [mode], for an animation that
/// needs them.
({Duration duration, Curve curve}) hyperTimed(
  RawMotion motion,
  RawMotionMode mode, {
  bool effects = false,
}) => (
  duration: RawMotion.durationOf(motion, mode: mode, effects: effects),
  curve: RawMotion.curveOf(motion, mode: mode, effects: effects),
);

/// A spring as a curve.
class HyperSpringCurve extends Curve {
  /// The spring with [damping] and [stiffness] for [seconds].
  const HyperSpringCurve(this.damping, this.stiffness, this.seconds);

  /// How soon it comes to rest; below 1 it goes beyond its end first.
  final double damping;

  /// How strong it is.
  final double stiffness;

  /// How long it lasts.
  final double seconds;

  @override
  double transformInternal(double t) {
    final w = math.sqrt(stiffness), x = t * seconds;
    if (damping >= 1) return 1 - math.exp(-w * x) * (1 + w * x);
    final d = math.sqrt(1 - damping * damping);
    return 1 -
        math.exp(-damping * w * x) *
            (math.cos(w * d * x) + damping / d * math.sin(w * d * x));
  }
}
