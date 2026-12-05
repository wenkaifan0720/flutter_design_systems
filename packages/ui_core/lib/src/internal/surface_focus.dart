/// How an anchored surface was opened (the keyboard, a pointer, or neither:
/// a screen reader or the app), which decides where its focus starts, and
/// what an open surface shares with the menu rows inside it: its own focus,
/// whether the pointer or the keyboard moved last, and its key events while
/// no row has the focus. Inside ui_core; not exported.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// What opened a surface.
enum RawOpenedBy {
  /// A key: focus starts on the first item.
  keys,

  /// A pointer (a press, a right click, a long press, a hover): focus
  /// starts on the surface itself and no item is highlighted; Down goes to
  /// the first, Up to the last.
  pointer,

  /// Neither: a screen reader's tap, or the app. Focus starts on the first
  /// item, as for the keyboard: a screen reader follows focus.
  other,
}

/// What opened a surface now: a pointer pressed on its anchor ([pressed]),
/// else a key held, else a pointer resting on the anchor ([hovered]: on the
/// web with semantics on, a click arrives as a semantics tap with no press,
/// and a mouse has moved over the anchor first), else neither.
RawOpenedBy rawOpenedBy({required bool pressed, required bool hovered}) {
  if (pressed) return RawOpenedBy.pointer;
  if (HardwareKeyboard.instance.logicalKeysPressed.isNotEmpty) {
    return RawOpenedBy.keys;
  }
  return hovered ? RawOpenedBy.pointer : RawOpenedBy.other;
}

/// The key of an anchored overlay whose anchor is a region, not a control
/// (a context menu's): focus goes back where it was when its surface
/// closes, never to the region's first control.
class RawRegionAnchorKey extends ValueKey<String> {
  /// Marks an overlay's anchor as a region; all instances are equal.
  const RawRegionAnchorKey() : super('region anchor');
}

/// What an open surface shares with the rows inside it.
class RawSurfaceFocus extends InheritedWidget {
  /// Shares [focusSurface], [byPointer], [onKey] and [openedBy] with
  /// [child].
  const RawSurfaceFocus({
    super.key,
    required this.focusSurface,
    required this.byPointer,
    required this.onKey,
    required this.openedBy,
    required super.child,
  });

  /// What opened the surface.
  final RawOpenedBy openedBy;

  /// Gives the focus to the surface itself: no row highlighted, keyboard
  /// focus still on the surface.
  final VoidCallback focusSurface;

  /// Whether the pointer moved last in the surface (else the keyboard). A
  /// list that takes keyboard focus below the surface (a select's) sets it
  /// false as it does.
  final ValueNotifier<bool> byPointer;

  /// Where a row-less surface's key events go: a menu's typed letters register
  /// here, since a key on the surface itself never passes the rows' own
  /// handlers below it.
  final ValueNotifier<FocusOnKeyEventCallback?> onKey;

  /// The nearest surface's, or null outside one.
  static RawSurfaceFocus? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RawSurfaceFocus>();

  @override
  bool updateShouldNotify(RawSurfaceFocus oldWidget) =>
      focusSurface != oldWidget.focusSurface ||
      byPointer != oldWidget.byPointer ||
      onKey != oldWidget.onKey ||
      openedBy != oldWidget.openedBy;
}
