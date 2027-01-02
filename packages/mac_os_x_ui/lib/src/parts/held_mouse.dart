import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A row of a menu that a mouse chooses when it is let go over it: the
/// [MetaData.metaData] round the row.
class MacOsXHeldRow {
  /// A row that [choose] chooses; null for one that is switched off.
  const MacOsXHeldRow(this.choose);

  /// Chooses the row.
  final VoidCallback? choose;
}

List<HitTestTarget> _under(PointerEvent event) {
  final result = HitTestResult();
  WidgetsBinding.instance.hitTestInView(result, event.position, event.viewId);
  return [for (final entry in result.path) entry.target];
}

MacOsXHeldRow? _rowAt(PointerEvent event) {
  for (final target in _under(event)) {
    if (target case RenderMetaData(metaData: final MacOsXHeldRow row)) {
      return row;
    }
  }
  return null;
}

/// Opens the menu of [child] with [controller] as the right mouse button is
/// pressed, or the left one with Control. Held, the mouse can go on to a row and
/// chooses it when it is let go there.
class MacOsXHeldContext extends StatefulWidget {
  /// Opens a menu over [child].
  const MacOsXHeldContext({
    super.key,
    required this.controller,
    required this.child,
  });

  /// The controller of the menu.
  final MenuController controller;

  /// What the menu is for.
  final Widget child;

  @override
  State<MacOsXHeldContext> createState() => _MacOsXHeldContextState();
}

class _MacOsXHeldContextState extends State<MacOsXHeldContext> {
  // The press that the innermost menu under it has taken.
  static int? _taken;

  PointerDownEvent? _press;

  void _down(PointerDownEvent event) {
    final isSecond =
        event.buttons == kSecondaryButton ||
        event.buttons == kPrimaryButton &&
            defaultTargetPlatform == TargetPlatform.macOS &&
            HardwareKeyboard.instance.isControlPressed;
    if (event.kind != PointerDeviceKind.mouse ||
        !isSecond ||
        _taken == event.pointer) {
      return;
    }
    _taken = event.pointer;
    _press = event;
    widget.controller.open(position: event.localPosition);
  }

  void _up(PointerUpEvent event) {
    final press = _press;
    _press = null;
    if (press == null || !widget.controller.isOpen) return;
    if ((event.position - press.position).distance < kPrecisePointerPanSlop) {
      return;
    }
    if (_rowAt(event)?.choose case final choose?) return choose();
    widget.controller.close();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: _down,
    onPointerUp: _up,
    onPointerCancel: (_) => _press = null,
    child: widget.child,
  );
}

/// Opens a menu as the mouse is pressed. The mouse can go on to a row while it is
/// held, and chooses the row when it is let go there. Let go at once, the menu
/// stays open. A finger opens it with a tap.
class MacOsXHeldMouse extends StatefulWidget {
  /// Opens and closes a menu with [toggle].
  const MacOsXHeldMouse({
    super.key,
    required this.isOpen,
    required this.toggle,
    required this.builder,
  });

  /// Whether the menu is open.
  final bool isOpen;

  /// Opens or closes the menu; null when it can't.
  final VoidCallback? toggle;

  /// Builds the button. Its press calls the `toggle` that it gets.
  final Widget Function(BuildContext context, VoidCallback? toggle) builder;

  @override
  State<MacOsXHeldMouse> createState() => _MacOsXHeldMouseState();
}

class _MacOsXHeldMouseState extends State<MacOsXHeldMouse> {
  // A press that is as short as this only opens the menu.
  static const Duration _short = Duration(milliseconds: 300);

  // The press that opened or closed the menu.
  PointerDownEvent? _press;

  void _down(PointerDownEvent event) {
    if (event.kind != PointerDeviceKind.mouse ||
        event.buttons != kPrimaryButton ||
        widget.toggle == null) {
      return;
    }
    // A button that is switched off opens nothing.
    final box = context.findRenderObject();
    for (final target in _under(event)) {
      if (target == box) break;
      if (target is RenderSemanticsAnnotations &&
          target.properties.enabled == false) {
        return;
      }
    }
    _press = event;
    widget.toggle!();
  }

  void _up(PointerUpEvent event) {
    final press = _press;
    if (press == null) return;
    // After the button itself has heard that the press is over.
    scheduleMicrotask(() => _press = null);
    final stays =
        event.timeStamp - press.timeStamp < _short &&
        (event.position - press.position).distance < kPrecisePointerPanSlop;
    if (!widget.isOpen || stays) return;
    if (_rowAt(event)?.choose case final choose?) return choose();
    // Let go anywhere else but on its button, the menu closes.
    final box = context.findRenderObject()! as RenderBox;
    if (!(Offset.zero & box.size).contains(box.globalToLocal(event.position))) {
      widget.toggle?.call();
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerUp: _up,
    onPointerCancel: (_) => _press = null,
    child: widget.builder(
      context,
      widget.toggle == null
          ? null
          : () {
              if (_press == null) widget.toggle?.call();
            },
    ),
  );
}
