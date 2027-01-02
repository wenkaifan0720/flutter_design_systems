import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Opens and closes [node] of [tree] with the keys of a tree, and goes into it
/// and out of it. `go` chooses an item and brings it into view.
KeyEventResult win95TreeKey<T extends Object>(
  BuildContext context,
  RawTreeController<T> tree,
  KeyEvent event,
  T node,
  ValueChanged<T> go,
) {
  final rtl = Directionality.of(context) == TextDirection.rtl;
  final (inward, outward) = rtl
      ? (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight)
      : (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft);
  final key = event.logicalKey;
  final open = tree.isExpanded(node);
  if (key == inward) {
    if (!tree.hasChildren(node)) return KeyEventResult.handled;
    open ? go(tree.childrenOf(node).first) : tree.expand(node);
  } else if (key == outward && open) {
    tree.collapse(node);
  } else if (key == outward || key == LogicalKeyboardKey.backspace) {
    final parent = tree.rows
        .where((row) => row.node == node)
        .firstOrNull
        ?.parent;
    if (parent != null) go(parent);
  } else if (key == LogicalKeyboardKey.numpadAdd || event.character == '+') {
    tree.expand(node);
  } else if (key == LogicalKeyboardKey.numpadSubtract ||
      event.character == '-') {
    tree.collapse(node);
  } else if (key == LogicalKeyboardKey.numpadMultiply ||
      event.character == '*') {
    tree.expandAll(under: node);
  } else {
    return KeyEventResult.ignored;
  }
  return KeyEventResult.handled;
}

/// Makes [next] what is chosen in [tree], and returns whether that changed it.
bool win95TreeSelect<T extends Object>(RawTreeController<T> tree, Set<T> next) {
  final changed = tree.multiSelectionEnabled
      ? {...tree.selected.difference(next), ...next.difference(tree.selected)}
      : next.difference(tree.selected);
  changed.forEach(tree.select);
  return changed.isNotEmpty;
}
