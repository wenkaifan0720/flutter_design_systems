import 'package:flutter/widgets.dart';

/// What a text field draws round its entry, drawn by the entry inside its
/// text field (in RawTextField's builder): the label, the frame and the help
/// are then the text field's, so a tap or a long press anywhere on them
/// reaches it and places the caret as a tap on the words does, as on
/// Material's text field. Not exported: the look's own fields place it.
class LacquerTextFieldFrame extends InheritedWidget {
  /// [frame] drawn round the entry focused by [focusNode] under [child].
  const LacquerTextFieldFrame({
    super.key,
    required this.focusNode,
    required this.frame,
    required super.child,
  });

  /// The entry's focus: only the entry on this node draws [frame].
  final FocusNode focusNode;

  /// The field round the entry's text.
  final Widget Function(Widget editable) frame;

  /// The frame round the entry on [node], if a field placed one.
  static Widget Function(Widget editable)? of(
    BuildContext context,
    FocusNode? node,
  ) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<LacquerTextFieldFrame>();
    return scope != null && node != null && scope.focusNode == node
        ? scope.frame
        : null;
  }

  @override
  bool updateShouldNotify(LacquerTextFieldFrame oldWidget) =>
      frame != oldWidget.frame || focusNode != oldWidget.focusNode;
}
