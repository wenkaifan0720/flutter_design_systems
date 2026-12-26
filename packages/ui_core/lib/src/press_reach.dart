import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kTouchSlop;
import 'package:flutter/widgets.dart';

/// How far a press may slide off a `RawButton` before it is let go, and whether
/// it is pressed again when the pointer comes back.
///
/// [fallback], what a part gets when no design system says otherwise, is
/// Flutter's own: the press is let go once the pointer is [kTouchSlop] from
/// where it came down, and it is not pressed again ([RawPressReach.fromDown]).
/// A design system whose platform keeps a press longer declares its reach with
/// a [RawPressReachScope] round the app, as iOS's buttons keep a press until the
/// finger is some 70 points past their edge; a part that is let go otherwise,
/// such as a row let go at its own edge, sets its own on `RawButton.reach`.
///
/// In a scroll view that can take the pointer the press is let go where the
/// scroll view takes it (its drag's slop, from MediaQuery's gestureSettings),
/// whatever the reach, so the page's drag still wins; and a pull that takes the
/// pointer from the button, as a sheet's does, lets the press go when it takes
/// it. A long press keeps its own slop.
///
/// ```dart
/// RawPressReachScope(reach: const RawPressReach.beyondEdge(70), child: app)
/// ```
///
/// {@category Controls}
@immutable
class RawPressReach with Diagnosticable {
  /// Lets the press go once the pointer is [distance] from where it came
  /// down; it is not pressed again when it comes back.
  const RawPressReach.fromDown(this.distance)
    : assert(distance >= 0, 'a reach is not negative'),
      pointer = distance,
      fromEdge = false;

  /// Lets the press go once a finger or a pen is more than [distance] outside
  /// the box that takes the part's taps, and a mouse or a trackpad more than
  /// [pointer] (0: as soon as it leaves the box, as a desktop's controls track
  /// the mouse); presses it again when the pointer comes back within. Let go
  /// within, it acts; beyond, it does nothing.
  ///
  /// Counted from the box that takes the taps, not from the shape drawn on
  /// it, where the two differ: a small control whose taps are taken on a
  /// larger box round it reaches as far past that box.
  const RawPressReach.beyondEdge(this.distance, {this.pointer = 0})
    : assert(distance >= 0 && pointer >= 0, 'a reach is not negative'),
      fromEdge = true;

  /// The reach when no design system declares its own: let go [kTouchSlop]
  /// from where the press came down, as Flutter's tap is.
  static const RawPressReach fallback = RawPressReach.fromDown(kTouchSlop);

  /// How far the pointer may go: from where it came down, or past the box's
  /// edge when [fromEdge].
  final double distance;

  /// How far a mouse or a trackpad may go past the box's edge, when
  /// [fromEdge]; else [distance].
  final double pointer;

  /// Whether the reach is counted from the edge of the part's box, and the
  /// press comes back with the pointer, rather than from where it came down.
  final bool fromEdge;

  /// How far a pointer of [kind] may go.
  double distanceFor(PointerDeviceKind kind) =>
      fromEdge &&
          (kind == PointerDeviceKind.mouse ||
              kind == PointerDeviceKind.trackpad)
      ? pointer
      : distance;

  /// The reach in effect at [context]: the nearest [RawPressReachScope]'s,
  /// else [fallback].
  static RawPressReach of(BuildContext context) => maybeOf(context) ?? fallback;

  /// The nearest [RawPressReachScope]'s reach, or null when there is none.
  static RawPressReach? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawPressReachScope>()?.reach;

  @override
  bool operator ==(Object other) =>
      other is RawPressReach &&
      other.distance == distance &&
      other.pointer == pointer &&
      other.fromEdge == fromEdge;

  @override
  int get hashCode => Object.hash(distance, pointer, fromEdge);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('distance', distance))
      ..add(DoubleProperty('pointer', pointer, defaultValue: distance))
      ..add(FlagProperty('fromEdge', value: fromEdge, ifTrue: 'from edge'));
  }
}

/// Declares the [reach] of the presses under it, as a theme does;
/// [RawPressReach.of] reads it.
///
/// ```dart
/// const RawPressReachScope(
///   reach: RawPressReach.beyondEdge(70),
///   child: Text('App'),
/// )
/// ```
///
/// {@category Controls}
class RawPressReachScope extends InheritedTheme {
  /// Declares [reach] for [child].
  const RawPressReachScope({
    super.key,
    required this.reach,
    required super.child,
  });

  /// The reach of the presses under it.
  final RawPressReach reach;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RawPressReachScope(reach: reach, child: child);

  @override
  bool updateShouldNotify(RawPressReachScope oldWidget) =>
      reach != oldWidget.reach;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RawPressReach>('reach', reach));
  }
}
