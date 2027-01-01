/// Scrolls a control into view. Not exported.
library;

import 'dart:async' show unawaited;

import 'package:flutter/widgets.dart';

/// Scrolls the scroll views round [context] the least way that shows all of it.
///
/// For a control that an arrow key gives the focus to: Flutter scrolls only to one
/// that Tab goes to.
void scrollLeast(BuildContext context) {
  // Each policy moves only when its own edge is out of view.
  for (final policy in const [
    ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    ScrollPositionAlignmentPolicy.keepVisibleAtStart,
  ]) {
    unawaited(Scrollable.ensureVisible(context, alignmentPolicy: policy));
  }
}

/// Round the controls of a strip that scrolls to them with a movement of its own,
/// so that an arrow key doesn't scroll there at once.
class ScrollsByItself extends InheritedWidget {
  /// The strip in [child].
  const ScrollsByItself({super.key, required super.child});

  /// Whether [context] is in such a strip.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ScrollsByItself>() != null;

  @override
  bool updateShouldNotify(ScrollsByItself oldWidget) => false;
}
