/// Which row of tabs something belongs to. Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

/// Says that what is in [child] belongs together: a row of tabs and what it shows,
/// where these have no widget of their own round both.
///
/// A shortcut of a row, such as Ctrl+W, goes to the one with the same [home] then.
class StripHome extends InheritedWidget {
  /// Puts [child] in [home].
  const StripHome({super.key, required this.home, required super.child});

  /// What is the same round both.
  final Object home;

  // It is looked for as a key is pressed.
  @override
  bool updateShouldNotify(StripHome oldWidget) => false;
}
