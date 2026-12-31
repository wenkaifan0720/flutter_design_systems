/// What a RawNavigationItem gives the button in it. Not exported.
library;

import 'package:flutter/widgets.dart';

import '../navigation_group.dart' show RawNavigationItemDetails;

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
