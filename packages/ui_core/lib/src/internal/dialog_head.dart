/// Where the head of a dialog stands while what it holds changes its height.
/// Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

/// Lets what a dialog holds ask for its head to stay where it is, as a wizard
/// does, whose steps are of different heights.
class DialogHead extends InheritedWidget {
  /// Calls [onKeep] for the dialog round [child].
  const DialogHead({super.key, required this.onKeep, required super.child});

  /// The head is to stay where the dialog opened; only its lower edge moves, as
  /// long as there is room below.
  final VoidCallback onKeep;

  /// Asks the dialog round [context], if there is one.
  static void keep(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DialogHead>()?.onKeep();

  @override
  bool updateShouldNotify(DialogHead oldWidget) => false;
}
