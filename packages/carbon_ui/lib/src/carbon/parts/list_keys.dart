/// Which row of a field's list the keyboard is on.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawComboboxField;

/// Decides whether a combobox or a field for tags marks a row for the keyboard.
/// In an empty field it marks none until an arrow key is pressed, so that Enter
/// doesn't choose something by accident.
class CarbonListKeys {
  bool _moved = false;
  TextEditingController? _text;

  /// Whether the row is marked. [hasValue] is whether the field has a value.
  bool isShown({required bool hasValue}) =>
      hasValue || _moved || (_text?.text.isNotEmpty ?? false);

  /// The text line of [field] from [builder], with what Enter does in it.
  /// [onMoved] is called when the first row gets marked.
  Widget line(
    RawComboboxField field, {
    required bool hasValue,
    required VoidCallback onMoved,
    required Widget Function(VoidCallback submit) builder,
  }) {
    _text = field.controller;
    if (!field.isOpen) _moved = false;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, event) {
        final down = event.logicalKey == LogicalKeyboardKey.arrowDown;
        if (event is KeyUpEvent ||
            !down && event.logicalKey != LogicalKeyboardKey.arrowUp ||
            !field.isOpen ||
            isShown(hasValue: hasValue)) {
          return KeyEventResult.ignored;
        }
        _moved = true;
        onMoved();
        if (!down) return KeyEventResult.ignored;
        // The list's own place is on the first row from the start.
        Actions.maybeInvoke(
          node.context!,
          const AutocompleteFirstOptionIntent(),
        );
        return KeyEventResult.handled;
      },
      child: builder(() {
        if (!field.isOpen || isShown(hasValue: hasValue)) field.submit();
      }),
    );
  }
}
