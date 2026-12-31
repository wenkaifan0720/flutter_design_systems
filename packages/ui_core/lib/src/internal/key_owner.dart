// Whose a key press is: a control leaves a shortcut to the app and the browser,
// and a text field inside it its own keys.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Whether Control, Command or Alt is held, so that a key is part of a shortcut
/// and not for the control. AltGr, which types characters, doesn't count.
bool get isShortcutHeld {
  final keys = HardwareKeyboard.instance;
  final altGr =
      keys.isLogicalKeyPressed(LogicalKeyboardKey.altGraph) ||
      (defaultTargetPlatform == TargetPlatform.windows &&
          keys.isLogicalKeyPressed(LogicalKeyboardKey.altRight) &&
          keys.isControlPressed);
  if (altGr) return false;
  return keys.isControlPressed || keys.isMetaPressed || keys.isAltPressed;
}

/// Whether [event] presses the key that opens a context menu: the Menu key, or
/// Shift with F10.
bool opensContextMenu(KeyEvent event) {
  if (event is! KeyDownEvent) return false;
  if (event.logicalKey == LogicalKeyboardKey.contextMenu) return true;
  final keys = HardwareKeyboard.instance;
  return event.logicalKey == LogicalKeyboardKey.f10 &&
      keys.isShiftPressed &&
      !keys.isControlPressed &&
      !keys.isAltPressed &&
      !keys.isMetaPressed;
}

/// Whether a text field has the focus.
bool get isTextFocused =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>() !=
    null;
