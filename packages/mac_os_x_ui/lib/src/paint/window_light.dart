import 'package:flutter/widgets.dart';

/// Tells what is drawn below it whether the user works in its window. In one
/// behind another everything loses its blue.
class MacOsXWindowLight extends InheritedWidget {
  /// Tells [child] whether its window [isActive].
  const MacOsXWindowLight({
    super.key,
    required this.isActive,
    required super.child,
  });

  /// Whether it is the one the user works in.
  final bool isActive;

  /// Whether the window round [context] is active; true without one.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<MacOsXWindowLight>()
          ?.isActive ??
      true;

  @override
  bool updateShouldNotify(MacOsXWindowLight oldWidget) =>
      isActive != oldWidget.isActive;
}
