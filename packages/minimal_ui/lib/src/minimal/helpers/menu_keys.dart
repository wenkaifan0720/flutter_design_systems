import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The keys that open a menu, beside the letters that open a select.
final Set<LogicalKeyboardKey> _openingKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.space,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowUp,
};

/// Whether the menu that opens now was opened from the keyboard.
bool minimalOpenedByKeys() => HardwareKeyboard.instance.logicalKeysPressed.any(
  (key) => _openingKeys.contains(key) || key.keyLabel.length == 1,
);

/// [child] with the arrow down key calling [open]; null adds nothing.
Widget minimalOpensOnDown({
  required VoidCallback? open,
  required Widget child,
}) {
  if (open == null) return child;
  return Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: (node, event) {
      if (event is! KeyDownEvent ||
          event.logicalKey != LogicalKeyboardKey.arrowDown) {
        return KeyEventResult.ignored;
      }
      open();
      return KeyEventResult.handled;
    },
    child: child,
  );
}

/// Hides the focus ring of the controls in [child], where the row around them
/// shows the focus.
class MinimalPaintsFocus extends InheritedWidget {
  /// [child] without focus rings.
  const MinimalPaintsFocus({super.key, required super.child});

  /// Whether [context] is inside one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MinimalPaintsFocus>() != null;

  @override
  bool updateShouldNotify(MinimalPaintsFocus oldWidget) => false;
}
