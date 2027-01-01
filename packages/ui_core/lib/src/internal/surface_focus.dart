/// How a surface was opened, and what it shares with the menu items in it.
/// Inside ui_core; not exported.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'submenu_way.dart';

/// What opened a surface.
enum RawOpenedBy {
  /// A key. The first item gets the focus.
  keys,

  /// A pointer. The surface gets the focus, and no item is highlighted.
  pointer,

  /// A screen reader or the app. The first item gets the focus.
  other,
}

/// What opens a surface now: a press on its anchor, a key, a pointer over the
/// anchor, or something else.
RawOpenedBy rawOpenedBy({required bool pressed, required bool hovered}) {
  if (pressed) return RawOpenedBy.pointer;
  if (HardwareKeyboard.instance.logicalKeysPressed.isNotEmpty) {
    return RawOpenedBy.keys;
  }
  return hovered ? RawOpenedBy.pointer : RawOpenedBy.other;
}

/// The key of an overlay whose anchor is an area, not a control. When it
/// closes, the focus goes back to where it was, and not to the first control in
/// the area.
class RawRegionAnchorKey extends ValueKey<String> {
  /// Marks the anchor as an area. All of these keys are equal.
  const RawRegionAnchorKey() : super('region anchor');
}

/// What an open surface shares with the menu items in it.
class RawSurfaceFocus extends InheritedWidget {
  /// Shares its fields with [child].
  const RawSurfaceFocus({
    super.key,
    required this.focusSurface,
    required this.byPointer,
    required this.onKey,
    required this.openedBy,
    this.submenuWay,
    required super.child,
  });

  /// What opened the surface.
  final RawOpenedBy openedBy;

  /// Focuses the surface itself, with no item highlighted.
  final VoidCallback focusSurface;

  /// Whether the pointer moved last, not the keyboard.
  final ValueNotifier<bool> byPointer;

  /// Handles a key pressed while the surface itself has the focus, such as to
  /// find an item by its first letters.
  final ValueNotifier<FocusOnKeyEventCallback?> onKey;

  /// The pointer's way into an open submenu of this surface; null where there
  /// are none.
  final RawSubmenuWay? submenuWay;

  /// The nearest surface, or null.
  static RawSurfaceFocus? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RawSurfaceFocus>();

  @override
  bool updateShouldNotify(RawSurfaceFocus oldWidget) =>
      focusSurface != oldWidget.focusSurface ||
      byPointer != oldWidget.byPointer ||
      onKey != oldWidget.onKey ||
      submenuWay != oldWidget.submenuWay ||
      openedBy != oldWidget.openedBy;
}

/// The states of a menu item when only one is highlighted: the [current] item
/// is hovered or focused, the others neither.
Set<WidgetState> rawMenuRowStates(
  Set<WidgetState> states, {
  required bool current,
  required bool byPointer,
}) {
  final out = {...states}
    ..remove(WidgetState.hovered)
    ..remove(WidgetState.focused);
  if (current) {
    if (byPointer) {
      out.add(WidgetState.hovered);
    } else if (states.contains(WidgetState.focused)) {
      out.add(WidgetState.focused);
    }
  }
  return out;
}
