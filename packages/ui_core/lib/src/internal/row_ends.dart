// Home and End in a list of rows.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'key_owner.dart';
import 'page_of_rows.dart';

/// Lets Home and End move the focus from a row of the list in [child] to its
/// first and its last row. Not in a text field, whose keys they are, and not on
/// a Mac or an iPad, where they scroll.
class RowEnds extends StatelessWidget {
  /// Hears Home and End for the list in [child].
  const RowEnds({super.key, required this.toEnd, required this.child});

  /// Moves the focus to the first row, or to the last one. Returns false if no
  /// row can have it.
  final bool Function({required bool last}) toEnd;

  /// The list.
  final Widget child;

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    final last = key == LogicalKeyboardKey.end;
    if (event is KeyUpEvent ||
        !last && key != LogicalKeyboardKey.home ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        isShortcutHeld ||
        HardwareKeyboard.instance.isShiftPressed ||
        isTextFocused) {
      return KeyEventResult.ignored;
    }
    return toEnd(last: last) ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: _key,
    child: child,
  );
}

/// Gives the focus to the first control of the row in [area] and scrolls the
/// row into view. Returns false if it has none.
bool focusRow(FocusNode area) {
  final controls = area.traversalDescendants;
  final row = area.context;
  if (controls.isEmpty || row == null) return false;
  controls.first.requestFocus();
  showRow(row);
  return true;
}
