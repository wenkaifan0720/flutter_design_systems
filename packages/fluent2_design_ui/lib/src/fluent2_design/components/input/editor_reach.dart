import 'package:flutter/widgets.dart';

/// Focuses the first text editor under [context] and puts its caret where
/// [position] is nearest its words, as a tap on Flutter's TextField's
/// decoration does: a field's frame, its label and the lines under it reach
/// the editor they stand round. Not exported.
void fluent2ReachEditor(BuildContext context, Offset position) {
  EditableTextState? editor;
  void visit(Element e) {
    if (editor != null) return;
    if (e is StatefulElement && e.state is EditableTextState) {
      editor = e.state as EditableTextState;
      return;
    }
    e.visitChildElements(visit);
  }

  (context as Element).visitChildElements(visit);
  final found = editor;
  if (found == null ||
      !found.mounted ||
      !found.widget.focusNode.canRequestFocus) {
    return;
  }
  found.requestKeyboard();
  found.renderEditable.selectPositionAt(
    from: position,
    cause: SelectionChangedCause.tap,
  );
}
