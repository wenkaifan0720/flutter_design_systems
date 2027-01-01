/// Which menus and popovers are open inside a widget. Inside ui_core; not
/// exported.
library;

import 'package:flutter/widgets.dart';

/// Hears of every popover that opens and closes inside [child], also of one in
/// another popover. What hides by itself stays for as long as one is open.
class OpenSurfaces extends InheritedWidget {
  /// Calls [onChanged] with the popover.
  const OpenSurfaces({
    super.key,
    required this.onChanged,
    required super.child,
  });

  /// Called as a popover opens, and as it closes or goes with its button.
  final void Function(Object popover, {required bool isOpen}) onChanged;

  /// What hears of the popovers at [context].
  static OpenSurfaces? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<OpenSurfaces>();

  @override
  bool updateShouldNotify(OpenSurfaces oldWidget) => false;
}
