import 'package:flutter/widgets.dart';

import 'window.dart';

/// What the controls in a window know about it.
class MacOs9WindowScope extends InheritedWidget {
  /// Tells [child] about its window.
  const MacOs9WindowScope({
    super.key,
    required this.isActive,
    this.hasGrowBox = false,
    this.hasInfo = false,
    required super.child,
  });

  /// Whether it is the window the user works in.
  final bool isActive;

  /// Whether its lower corner is cut off for the box that changes its size. A
  /// scroll bar ends above it.
  final bool hasGrowBox;

  /// Whether the line above the content ends a [MacOs9Window.info]. The head of a
  /// list joins it.
  final bool hasInfo;

  /// Whether the window round [context] is active; true without one.
  static bool isActiveOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<MacOs9WindowScope>()
          ?.isActive ??
      true;

  /// Whether a scroll bar at [context] leaves room for the box that changes the
  /// size of the window.
  static bool hasGrowBoxOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<MacOs9WindowScope>()
          ?.hasGrowBox ??
      false;

  /// Whether a list at [context] joins the line of a [MacOs9Window.info].
  static bool hasInfoOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<MacOs9WindowScope>()
          ?.hasInfo ??
      false;

  /// Tells [child], which ends before the corner of the window, that it leaves no
  /// room for the box there.
  static Widget inner(BuildContext context, {required Widget child}) =>
      MacOs9WindowScope(isActive: isActiveOf(context), child: child);

  @override
  bool updateShouldNotify(MacOs9WindowScope oldWidget) =>
      isActive != oldWidget.isActive ||
      hasGrowBox != oldWidget.hasGrowBox ||
      hasInfo != oldWidget.hasInfo;
}

/// The states that a control at [context] shows: in a window at the back it looks
/// switched off.
Set<WidgetState> macOs9Shown(BuildContext context, Set<WidgetState> states) =>
    MacOs9WindowScope.isActiveOf(context)
    ? states
    : {
        ...states.difference(const {
          WidgetState.pressed,
          WidgetState.hovered,
          WidgetState.focused,
          WidgetState.dragged,
        }),
        WidgetState.disabled,
      };
