/// Gives the focus to the button that opened a menu, a dialog or a sheet when
/// Escape closes it, also when a finger or a mouse pressed that button and left
/// the focus where it was. Inside ui_core; not exported.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'quiet_focus.dart';

/// Remembers which button was pressed last on each page.
abstract final class RawOpenerFocus {
  // The button pressed last in each focus scope: a page's, a dialog's.
  static final Expando<FocusNode> _pressed = Expando<FocusNode>(
    'RawOpenerFocus',
  );

  // Where the focus was as Escape was pressed: the node and all round it. Empty
  // once the focus was given back, and after any other input.
  static Set<FocusNode> _escaped = const {};

  /// Remembers that the button with [node] was pressed.
  static void press(FocusNode node) {
    final scope = node.enclosingScope;
    if (scope == null || !node.canRequestFocus || node.skipTraversal) return;
    _pressed[scope] = node;
  }

  /// The button on [page] that was pressed last, if it is still there and takes
  /// the focus.
  static FocusNode? lastPressed(FocusScopeNode page) {
    final node = _pressed[page];
    return node != null &&
            node.context?.mounted == true &&
            node.canRequestFocus &&
            identical(node.enclosingScope, page)
        ? node
        : null;
  }

  /// Hears a key, before the widget with the focus does.
  static void key(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final from = event.logicalKey == LogicalKeyboardKey.escape
        ? FocusManager.instance.primaryFocus
        : null;
    _escaped = from == null ? const {} : {from, ...from.ancestors};
  }

  /// Hears a press.
  static void pointer() => _escaped = const {};

  /// Hears that the focus moved. From something over a page back to the page
  /// itself, with nothing in it chosen: Escape closed what the last pressed
  /// button there had opened.
  static void focusMoved() {
    final page = FocusManager.instance.primaryFocus;
    if (_escaped.isEmpty ||
        page is! FocusScopeNode ||
        page.focusedChild != null ||
        _escaped.contains(page)) {
      return;
    }
    final node = lastPressed(page);
    if (node == null) return;
    _escaped = const {};
    RawQuietFocus.restore(node);
  }
}
