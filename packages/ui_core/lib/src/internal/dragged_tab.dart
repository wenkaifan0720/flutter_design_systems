/// What makes a thing that can be dragged a tab. Inside ui_core; not exported.
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Makes the `RawDraggable` in [child] a tab of a row: a screen reader calls it
/// one, Space selects it, and Alt+Enter takes it.
class DraggedTab extends InheritedWidget {
  /// A tab with the state it has in its row.
  const DraggedTab({
    super.key,
    required this.selected,
    required this.enabled,
    required this.canMove,
    required this.startsDrag,
    required this.actions,
    this.mouseCursor,
    required super.child,
  });

  /// Whether it is the selected one.
  final bool selected;

  /// Whether it can be selected.
  final bool enabled;

  /// Whether it can be dragged at all.
  final bool canMove;

  /// Whether a pointer that goes down here drags it. On its close button it
  /// doesn't.
  final bool Function(PointerDownEvent event) startsDrag;

  /// What else a screen reader can do with it.
  final Map<CustomSemanticsAction, VoidCallback> actions;

  /// The cursor over it; null uses the click cursor.
  final MouseCursor? mouseCursor;

  /// How far beside its row a tab that is dragged still has its place there.
  static const double reach = 24;

  /// The tab round [context]; null without one.
  static DraggedTab? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DraggedTab>();

  @override
  bool updateShouldNotify(DraggedTab old) =>
      selected != old.selected ||
      enabled != old.enabled ||
      canMove != old.canMove ||
      actions.length != old.actions.length ||
      mouseCursor != old.mouseCursor;
}
