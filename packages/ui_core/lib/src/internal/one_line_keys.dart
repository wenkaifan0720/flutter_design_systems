/// Up, Down, Page Up and Page Down in a text field with one line. Not exported.
library;

import 'package:flutter/widgets.dart';

import 'arrow_sides.dart';

/// Makes Up and Page Up go to the start of the text in [child], and Down and
/// Page Down to its end, with Shift selecting on the way.
///
/// An [EditableText] with one line does the same, but in a debug build it
/// throws where the text doesn't begin at the left edge: centred, at the end,
/// or in right-to-left text.
class OneLineKeys extends StatelessWidget {
  /// Up, Down, Page Up and Page Down for the field in [child].
  const OneLineKeys({super.key, this.enabled = true, required this.child});

  /// Whether the field has one line; when false this changes nothing.
  final bool enabled;

  /// The widget with the [EditableText].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final action = Action<DirectionalCaretMovementIntent>.overridable(
      defaultAction: _ToTextEnd(),
      context: context,
    );
    return Actions(
      actions: {
        if (enabled) ...{
          ExtendSelectionVerticallyToAdjacentLineIntent: action,
          ExtendSelectionVerticallyToAdjacentPageIntent: action,
        },
      },
      child: child,
    );
  }
}

class _ToTextEnd extends ContextAction<DirectionalCaretMovementIntent> {
  @override
  bool get isActionEnabled => callingAction?.isActionEnabled ?? false;

  @override
  bool consumesKey(DirectionalCaretMovementIntent intent) =>
      !isTheBrowsers(intent);

  @override
  void invoke(DirectionalCaretMovementIntent intent, [BuildContext? context]) {
    if (isTheBrowsers(intent)) return;
    final field = context?.findAncestorStateOfType<EditableTextState>();
    if (field == null) {
      callingAction?.invoke(intent);
      return;
    }
    final value = field.textEditingValue;
    if (!value.selection.isValid) return;
    final end = TextPosition(offset: intent.forward ? value.text.length : 0);
    final selection = intent.collapseSelection || !field.widget.selectionEnabled
        ? TextSelection.fromPosition(end)
        : value.selection.extendTo(end);
    field.bringIntoView(end);
    field.userUpdateTextEditingValue(
      value.copyWith(selection: selection),
      SelectionChangedCause.keyboard,
    );
  }
}
