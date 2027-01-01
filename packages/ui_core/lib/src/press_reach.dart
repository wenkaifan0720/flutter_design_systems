import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kTouchSlop;
import 'package:flutter/widgets.dart';

/// How far a pointer may slide away from a `RawButton`, or a button of a
/// `RawNumberField`, before the press is dropped, and whether the press comes
/// back with the pointer.
///
/// The default, [fallback], drops it [kTouchSlop] from where it began, as
/// Flutter does. Use [RawPressReach.beyondEdge] with a [RawPressReachScope]
/// round the app for buttons that behave as on iOS. In a scroll view, a scroll
/// always ends the press.
///
/// ```dart
/// RawPressReachScope(reach: const RawPressReach.beyondEdge(70), child: app)
/// ```
///
/// {@category Controls}
@immutable
class RawPressReach with Diagnosticable {
  /// Drops the press when the pointer is [distance] from where it went down. It
  /// doesn't come back.
  const RawPressReach.fromDown(this.distance)
    : assert(distance >= 0, 'a reach is not negative'),
      pointer = distance,
      fromEdge = false;

  /// Drops the press when a finger or pen is more than [distance] outside the
  /// tap target, or a mouse or trackpad more than [pointer]. It comes back when
  /// the pointer does.
  const RawPressReach.beyondEdge(this.distance, {this.pointer = 0})
    : assert(distance >= 0 && pointer >= 0, 'a reach is not negative'),
      fromEdge = true;

  /// Flutter's own reach: [kTouchSlop] from where the pointer went down.
  static const RawPressReach fallback = RawPressReach.fromDown(kTouchSlop);

  /// How far the pointer may go: from where it went down, or past the edge when
  /// [fromEdge].
  final double distance;

  /// How far a mouse or trackpad may go past the edge when [fromEdge];
  /// otherwise the same as [distance].
  final double pointer;

  /// Whether the distance counts from the edge of the tap target, not from
  /// where the pointer went down.
  final bool fromEdge;

  /// How far a pointer of [kind] may go.
  double distanceFor(PointerDeviceKind kind) =>
      fromEdge &&
          (kind == PointerDeviceKind.mouse ||
              kind == PointerDeviceKind.trackpad)
      ? pointer
      : distance;

  /// The reach at [context]: the nearest [RawPressReachScope]'s, or [fallback].
  static RawPressReach of(BuildContext context) => maybeOf(context) ?? fallback;

  /// The nearest [RawPressReachScope]'s reach; null without one.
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

/// Sets the [reach] of the buttons below it.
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
  /// Sets [reach] for [child].
  const RawPressReachScope({
    super.key,
    required this.reach,
    required super.child,
  });

  /// The reach of the buttons below it.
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
