/// Tells a tooltip in the cell of a grid when to show. Inside ui_core; not
/// exported.
library;

import 'package:flutter/widgets.dart';

/// A cell with something wrong, which a tooltip in it explains. The cell itself has
/// no focus, and a screen reader hears the words from the cell.
class CellReason extends InheritedWidget {
  /// Shows the tooltip in [child] while people are at the cell.
  const CellReason({super.key, required this.isAt, required super.child});

  /// Whether the keyboard is in the cell, or a finger has chosen it.
  final bool isAt;

  /// Whether people are at the cell round [context]; null outside of one. It
  /// rebuilds when that changes.
  static bool? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CellReason>()?.isAt;

  @override
  bool updateShouldNotify(CellReason oldWidget) => isAt != oldWidget.isAt;
}
