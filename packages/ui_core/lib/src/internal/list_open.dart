/// Tells the text field of a list whether the list is open. Inside ui_core; not
/// exported.
library;

import 'package:flutter/widgets.dart';

/// Tells the text field of a `RawCombobox` or a `RawTagInput` whether its list
/// is open, for a screen reader.
class ListOpen extends InheritedWidget {
  /// Tells the text field in [child] whether the list is [open].
  const ListOpen({super.key, required this.open, required super.child});

  /// Whether the list is open.
  final bool open;

  /// Whether the list of the text field at [context] is open now.
  static bool isOpen(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ListOpen>()?.open ?? false;

  /// Whether the list of the text field at [context] is open; null when it has
  /// none, or when a [Semantics] round the field says it already: said twice, it
  /// would split the field in two for a screen reader.
  static bool? unsaid(BuildContext context) {
    final open = context.dependOnInheritedWidgetOfExactType<ListOpen>()?.open;
    if (open == null) return null;
    var said = false;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      said = widget is Semantics && widget.properties.expanded != null;
      return !said && widget is! ListOpen;
    });
    return said ? null : open;
  }

  @override
  bool updateShouldNotify(ListOpen oldWidget) => open != oldWidget.open;
}
