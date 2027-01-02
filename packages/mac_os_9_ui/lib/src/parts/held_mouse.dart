import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A row of a menu that a mouse chooses when it is let go over it: the
/// [MetaData.metaData] round the row.
class MacOs9HeldRow {
  /// A row that [choose] chooses; null for one that is switched off.
  const MacOs9HeldRow(this.choose);

  /// Chooses the row.
  final VoidCallback? choose;
}

/// Opens a menu as the mouse is pressed. The mouse can go on to a row while it is
/// held, and chooses the row when it is let go there. Let go at once, the menu
/// stays open. A finger opens it with a tap.
class MacOs9HeldMouse extends StatefulWidget {
  /// Opens and closes a menu with [toggle].
  const MacOs9HeldMouse({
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
  State<MacOs9HeldMouse> createState() => _MacOs9HeldMouseState();
}

class _MacOs9HeldMouseState extends State<MacOs9HeldMouse> {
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
    final under = HitTestResult();
    WidgetsBinding.instance.hitTestInView(under, event.position, event.viewId);
    for (final entry in under.path) {
      if (entry.target case RenderMetaData(metaData: final MacOs9HeldRow row)) {
        final choose = row.choose;
        if (choose == null) break;
        return choose();
      }
    }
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
