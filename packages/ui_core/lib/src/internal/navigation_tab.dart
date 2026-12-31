/// What a RawNavigationItem gives the button in it. Not exported.
library;

import 'package:flutter/widgets.dart';

import '../navigation_group.dart' show RawNavigationItemDetails;

/// Marks the navigation of a RawAdaptiveShell, which has its destinations' keys
/// and tabs from the shell.
class ShellNavigation extends InheritedWidget {
  /// The navigation in [child].
  const ShellNavigation({super.key, required super.child});

  /// Whether [context] is in the navigation of a shell.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellNavigation>() != null;

  @override
  bool updateShouldNotify(ShellNavigation oldWidget) => false;
}

/// Tells the first button below it that it is a destination of a navigation.
class NavigationTab extends InheritedWidget {
  /// The destination [details] for the button in [child]; null for none.
  const NavigationTab({super.key, required this.details, required super.child});

  /// The destination.
  final RawNavigationItemDetails? details;

  /// The destination that a button at [context] is.
  static RawNavigationItemDetails? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NavigationTab>()?.details;

  @override
  bool updateShouldNotify(NavigationTab oldWidget) =>
      details != oldWidget.details;
}
