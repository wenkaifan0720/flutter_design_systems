/// Buttons that are never focused themselves, and say so. A calendar's days
/// are: its grid holds the focus and lights the keyboard's day. Flutter's
/// `Focus` under an `ExcludeFocus` still says it can be focused (it reads
/// whether it can before it has a parent), and on the web the engine makes
/// each node that says so a Tab stop of the browser's. Flutter's own Tab
/// order never visits them, but the browser's does wherever Flutter leaves
/// Tab to it (past the last stop of the view, or in a surface that does not
/// loop): the page's focus lands on a day, nothing is focused in Flutter, and
/// nothing shows. Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

/// Marks the buttons below as ones that take no focus, so they leave focus
/// out of what they say to assistive technology.
class RawNoFocusSemantics extends InheritedWidget {
  /// Marks the buttons in [child].
  const RawNoFocusSemantics({super.key, required super.child});

  /// Whether a button here takes no focus.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RawNoFocusSemantics>() != null;

  @override
  bool updateShouldNotify(RawNoFocusSemantics oldWidget) => false;
}
