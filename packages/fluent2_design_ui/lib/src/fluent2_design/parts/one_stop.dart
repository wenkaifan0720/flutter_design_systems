/// Marks a tag that the keyboard reaches as one control.
library;

import 'package:flutter/widgets.dart';

/// Tells the tags in [child] that the keyboard doesn't stop at their remove
/// button, as Delete on the tag does the same.
class Fluent2OneStop extends InheritedWidget {
  /// Marks the tags in [child].
  const Fluent2OneStop({super.key, required super.child});

  /// Whether [context] is in such a tag.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2OneStop>() != null;

  @override
  bool updateShouldNotify(Fluent2OneStop oldWidget) => false;
}
