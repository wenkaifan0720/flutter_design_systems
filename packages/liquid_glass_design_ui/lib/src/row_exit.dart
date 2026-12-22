import 'package:flutter/widgets.dart';

/// Tells a list section how one of its rows goes. A row deleted with a destructive swipe action is not faded as it goes: the rows after it
/// slide over it as it stands, a little quicker than after a tap, and the red action stays whole until it is covered.
class RowExit extends InheritedWidget {
  /// Puts [exit] round [child].
  const RowExit({super.key, required this.exit, required super.child});

  /// Where the row's way out is noted.
  final RowExitNote exit;

  /// Notes that the row round [context] goes by a destructive swipe action, when it is a row of a list section.
  static void swiped(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RowExit>()?.exit.swiped = true;

  @override
  bool updateShouldNotify(RowExit oldWidget) => false;
}

/// A row's way out of its section.
class RowExitNote {
  /// Whether it goes by a destructive swipe action.
  bool swiped = false;
}
