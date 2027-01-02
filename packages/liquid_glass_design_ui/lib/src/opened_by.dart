import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Hears where the mouse is and whether a finger is down, while something holds it.
///
/// On the web a click on a control comes as a tap of the screen reader's where the page has a tree for one: only the place of the mouse tells
/// the two apart.
abstract final class MouseHeard {
  static final _at = <int, Offset>{};
  static final _fingers = <int>{};
  static int _holds = 0;

  /// Whether a finger or a pen is on the screen. It still is as what it drags learns that it is let go.
  static bool get finger => _fingers.isNotEmpty;

  /// Starts to hear it; [release] for each.
  static void hold() {
    if (_holds++ == 0) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_hear);
    }
  }

  /// Hears it no longer.
  static void release() {
    if (--_holds > 0) return;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_hear);
    _at.clear();
    _fingers.clear();
  }

  static void _hear(PointerEvent e) {
    switch ((e.kind, e)) {
      case (PointerDeviceKind.mouse, PointerRemovedEvent()):
        _at.remove(e.device);
      case (PointerDeviceKind.mouse, _):
        _at[e.device] = e.position;
      case (PointerDeviceKind.trackpad, _):
        break;
      case (_, PointerDownEvent()):
        _fingers.add(e.pointer);
      case (_, PointerUpEvent() || PointerCancelEvent()):
        _fingers.remove(e.pointer);
    }
  }

  static bool _isOver(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox &&
        box.attached &&
        box.hasSize &&
        _at.values.any((at) => box.size.contains(box.globalToLocal(at)));
  }
}

/// Whether a key or a screen reader opens what [asker] asks for now, rather than a press on it: the keyboard then starts on the first row.
bool openedByKeys(BuildContext asker) =>
    HardwareKeyboard.instance.logicalKeysPressed.isNotEmpty ||
    MediaQuery.accessibleNavigationOf(asker) && !MouseHeard._isOver(asker);

/// Whether a mouse clicked on what [asker] is, though it came as a screen reader's tap: it lies there, and no key is down.
bool clicked(BuildContext asker) =>
    HardwareKeyboard.instance.logicalKeysPressed.isEmpty &&
    MouseHeard._isOver(asker);
