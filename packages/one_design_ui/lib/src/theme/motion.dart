import 'package:flutter/animation.dart';
import 'package:ui_core/ui_core.dart';

/// How One UI's components move: their springs, curves and durations, for a
/// component of your own.
///
/// ```dart
/// AnimatedSize(
///   duration: RawMotion.durationOf(
///     OneMotion.fold,
///     mode: RawMotionScope.of(context),
///   ),
///   curve: RawMotion.curveOf(OneMotion.fold),
///   child: details,
/// )
/// ```
///
/// {@category Theme}
abstract final class OneMotion {
  /// The curve of everything that moves.
  static const Curve curve = Cubic(0.22, 0.25, 0, 1);

  // As a way back is given: read from its end.
  static const Curve _back = Cubic(1, 0, 0.78, 0.75);

  // What is quick from the start and long in coming to rest.
  static const Curve _out = Cubic(0.17, 0.17, 0.2, 1);

  /// The knob of a switch that moves.
  static const knob = RawMotion.timed(
    duration: Duration(milliseconds: 240),
    curve: _out,
    reverseCurve: Cubic(0.8, 0, 0.83, 0.83),
  );

  /// The circle around a knob that is held.
  static const grow = RawMotion.spring(dampingRatio: 1, stiffness: 900);

  /// A colour that changes with a state.
  static const color = RawMotion.spring(dampingRatio: 1, stiffness: 2200);

  /// The start of a press.
  static const pressIn = RawMotion.spring(dampingRatio: 1, stiffness: 2600);

  /// The end of a press, and hovering.
  static const pressOut = RawMotion.spring(dampingRatio: 1, stiffness: 300);

  /// A button that gets its size back after a press.
  static const comesBack = RawMotion.spring(dampingRatio: 1, stiffness: 1200);

  /// A menu, a popover or a command palette.
  static const pop = RawMotion.timed(
    duration: Duration(milliseconds: 230),
    reverseDuration: Duration(milliseconds: 140),
    curve: _out,
    reverseCurve: Curves.linear,
    exact: true,
  );

  /// A dialog, and what dims the page behind it.
  static const dialog = RawMotion.timed(
    duration: Duration(milliseconds: 290),
    curve: Curves.linear,
    exact: true,
  );

  /// The curve of the dialog itself.
  static const Curve dialogCurve = Cubic(0.33, 1, 0.68, 1);

  /// A sheet, and the sidebar.
  static const sheet = RawMotion.timed(
    duration: Duration(milliseconds: 350),
    curve: curve,
    reverseCurve: _back,
  );

  /// The background of what is chosen, which moves to another item.
  static const pill = RawMotion.timed(
    duration: Duration(milliseconds: 200),
    curve: curve,
    reverseCurve: _back,
  );

  /// Something that folds.
  static const fold = RawMotion.timed(
    duration: Duration(milliseconds: 300),
    curve: curve,
    reverseCurve: _back,
  );

  /// A toast.
  static const fade = RawMotion.timed(
    duration: Duration(milliseconds: 400),
    reverseDuration: Duration(milliseconds: 250),
    curve: Curves.linear,
  );

  /// A check mark that is drawn.
  static const tick = RawMotion.timed(
    duration: Duration(milliseconds: 290),
    reverseDuration: Duration(milliseconds: 200),
    curve: curve,
    reverseCurve: _back,
  );

  /// A page that opens above another.
  static const page = Duration(milliseconds: 370);

  /// The same page when it closes.
  static const pageBack = Duration(milliseconds: 340);

  /// The curve with which it closes.
  static const Curve pageBackCurve = Cubic(0.25, 0.05, 0.1, 1);

  /// A page that fades in, as a search does.
  static const pageFade = Duration(milliseconds: 150);
}

/// The duration and the curve of [motion] in [mode], for an animation that
/// needs them.
({Duration duration, Curve curve}) oneTimed(
  RawMotion motion,
  RawMotionMode mode, {
  bool effects = false,
}) => (
  duration: RawMotion.durationOf(motion, mode: mode, effects: effects),
  curve: RawMotion.curveOf(motion, mode: mode, effects: effects),
);
