// Marks the controls under a RawToolbar: a roving group among them (a
// segmented button in a toolbar) hands an arrow past its ends on to the
// toolbar instead of going round.
import 'package:flutter/widgets.dart';

/// Marks the controls a RawToolbar holds.
class ToolbarScope extends InheritedWidget {
  /// Marks [child] as inside a toolbar.
  const ToolbarScope({super.key, required super.child});

  /// Whether a RawToolbar holds [context].
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ToolbarScope>() != null;

  @override
  bool updateShouldNotify(ToolbarScope oldWidget) => false;
}
