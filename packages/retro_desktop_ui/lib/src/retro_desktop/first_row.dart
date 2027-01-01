// Inside the package only: which row has no line above it.
import 'package:flutter/widgets.dart';

/// Tells a row that it needs no line above it.
class RetroDesktopFirstRow extends InheritedWidget {
  /// Leaves out the line above the row in [child].
  const RetroDesktopFirstRow({required super.child, super.key});

  /// Whether the row at [context] is such a one.
  static bool here(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RetroDesktopFirstRow>() != null;

  @override
  bool updateShouldNotify(RetroDesktopFirstRow old) => false;
}
