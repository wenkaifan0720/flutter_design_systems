/// A menu that is a page route of its own.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/opener_focus.dart';

/// Lets Tab leave a menu that you show with a route of your own.
///
/// Tab closes the menu, and the menus it was opened from, and goes on to the
/// control after the button that opened it. Shift+Tab goes back to that button.
/// The menus of a `RawPopover` do this already.
///
/// ```dart
/// class PlannerMenuRoute<T> extends PopupRoute<T> with RawMenuRoute<T> {
///   PlannerMenuRoute(this.menu);
///
///   final Widget menu;
///
///   @override
///   Color? get barrierColor => null;
///
///   @override
///   bool get barrierDismissible => true;
///
///   @override
///   String get barrierLabel => 'Close the menu';
///
///   @override
///   Duration get transitionDuration => const Duration(milliseconds: 120);
///
///   @override
///   Widget buildPage(
///     BuildContext context,
///     Animation<double> animation,
///     Animation<double> secondaryAnimation,
///   ) => Center(child: menu);
/// }
/// ```
///
/// {@category Menus & popovers}
mixin RawMenuRoute<T> on PopupRoute<T> {
  /// Whether Tab closes it. Where it doesn't, Tab moves on inside the route.
  bool get tabCloses => true;

  @override
  void install() {
    super.install();
    FocusManager.instance.addEarlyKeyEventHandler(_key);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_key);
    super.dispose();
  }

  KeyEventResult _key(KeyEvent event) {
    if (!tabCloses ||
        !isCurrent ||
        event is KeyUpEvent ||
        event.logicalKey != LogicalKeyboardKey.tab) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final back = keys.isShiftPressed;
    navigator!.popUntil(
      (route) => route is! RawMenuRoute<Object?> || !route.tabCloses,
    );
    // A frame later, once who opened it had the time to give the focus back.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _goOn(back: back))
      ..scheduleFrame();
    return KeyEventResult.handled;
  }

  static void _goOn({required bool back}) {
    var focus = FocusManager.instance.primaryFocus;
    // Opened with a finger or a mouse, which leave the focus where it was.
    if (focus is FocusScopeNode && focus.focusedChild == null) {
      focus = RawOpenerFocus.lastPressed(focus)?..requestFocus();
    }
    if (!back) focus?.nextFocus();
  }
}
