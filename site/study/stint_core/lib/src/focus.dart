import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:flutter/widgets.dart';

/// Lets focus go from the key that just saved the task.
///
/// Call it after a save made from the Save key succeeds. The save leaves the
/// draft clean, and a clean draft disables the key. On the web, with semantics
/// on (as for a screen reader), the browser focuses a key's node as it is
/// pressed, and
/// Flutter moves focus off a node that can no longer hold it to the node
/// focused before it, as often as not the Assignee or Project combobox,
/// which opens its list again on that focus. A browser lets focus go from a
/// button it disables; so does this, before the key is disabled.
///
/// Focus stays where it is in a text field, and when the save came from
/// the keyboard shortcut (Ctrl or ⌘ held): then the key never had it.
void releaseSaveFocus() {
  final focus = FocusManager.instance.primaryFocus;
  final keys = HardwareKeyboard.instance;
  if (focus == null || keys.isControlPressed || keys.isMetaPressed) return;
  if (stintTypes) return;
  focus.unfocus();
}

/// Whether a text field has the keyboard.
bool get stintTypes {
  final at = FocusManager.instance.primaryFocus?.context;
  return at != null &&
      (at.widget is EditableText ||
          at.findAncestorWidgetOfExactType<EditableText>() != null);
}

/// One node for a pressable row or button that a look reads in words of its own
/// ([label], [value]) rather than its tile's: the words, the press
/// ([onTap], the tile's own), whether its menu is open ([expanded]) and the
/// keyboard's focus on the tile inside, which the node reports as its own so
/// that a screen reader follows Tab onto the row.
///
/// A bare `Semantics(excludeSemantics: true)` round the tile keeps the
/// words but drops the tile's press and focus with the rest: Tab still
/// stops on the row, and a screen reader hears nothing there.
class StintRowSemantics extends StatefulWidget {
  /// A row read as [label] and [value] that [onTap] presses.
  const StintRowSemantics({
    super.key,
    required this.label,
    this.value,
    this.expanded,
    required this.onTap,
    required this.child,
  });

  /// What the row is.
  final String label;

  /// What it holds, if anything.
  final String? value;

  /// Whether the menu that it opens is open. Null for one that opens none.
  final bool? expanded;

  /// What a press does: the tile's own press.
  final VoidCallback onTap;

  /// The tile, which takes the focus.
  final Widget child;

  @override
  State<StintRowSemantics> createState() => _StintRowSemanticsState();
}

class _StintRowSemanticsState extends State<StintRowSemantics> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    focusable: true,
    focused: _focused,
    label: widget.label,
    value: widget.value,
    expanded: widget.expanded,
    onTap: widget.onTap,
    excludeSemantics: true,
    // Hears the tile's focus and takes none: the tile stays the stop.
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (on) => setState(() => _focused = on),
      child: widget.child,
    ),
  );
}
