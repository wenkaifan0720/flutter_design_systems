/// Inside the visible box of a button that has words of its own, where a tap
/// target is no node: the button drops the box's words that repeat its name,
/// and it can't look into a node.
library;

import 'package:flutter/widgets.dart';

/// Marks [child], a named button's visible box, whose words all merge into
/// the button's one node.
class FaceScope extends InheritedWidget {
  /// [child], in a named button.
  const FaceScope({super.key, required super.child});

  /// Whether [context] is in one.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FaceScope>() != null;

  @override
  bool updateShouldNotify(FaceScope oldWidget) => false;
}
