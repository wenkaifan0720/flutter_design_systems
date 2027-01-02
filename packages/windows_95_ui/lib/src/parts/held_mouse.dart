import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A row of a menu or a list that a mouse chooses when it is let go over it: the
/// [MetaData.metaData] round the row.
class Win95HeldRow {
  /// A row that [choose] chooses; null for one that is switched off.
  const Win95HeldRow(this.choose);

  /// Chooses the row.
  final VoidCallback? choose;
}

/// Opens a menu or a list as the mouse is pressed. Held, the mouse can go on to a
/// row and chooses it when it is let go there. A finger opens it with a tap.
class Win95HeldMouse extends StatefulWidget {
  /// Opens and closes a menu with [toggle].
  const Win95HeldMouse({
    super.key,
    required this.isOpen,
    required this.toggle,
    this.isList = false,
    required this.builder,
  });

  /// Whether it is open.
  final bool isOpen;

  /// Opens or closes it, with the place of the mouse on the button; without one
  /// for a finger and the keys. Null when it can't.
  final void Function([Offset? place])? toggle;

  /// Whether it is a list, which stays open when the mouse is let go beside it.
  final bool isList;

  /// Builds the button. Its press calls the `toggle` that it gets.
  final Widget Function(BuildContext context, VoidCallback? toggle) builder;

  @override
  State<Win95HeldMouse> createState() => _Win95HeldMouseState();
}

class _Win95HeldMouseState extends State<Win95HeldMouse> {
  // The press that opened or closed it.
  PointerDownEvent? _press;

  RenderBox get _box => context.findRenderObject()! as RenderBox;

  List<HitTestTarget> _under(PointerEvent event) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, event.position, event.viewId);
    return [for (final entry in result.path) entry.target];
  }

  void _down(PointerDownEvent event) {
    final toggle = widget.toggle;
    if (toggle == null ||
        event.kind != PointerDeviceKind.mouse ||
        event.buttons != kPrimaryButton) {
      return;
    }
    // A button that is switched off opens nothing.
    for (final target in _under(event)) {
      if (target == _box) break;
      if (target is RenderSemanticsAnnotations &&
          target.properties.enabled == false) {
        return;
      }
    }
    _press = event;
    toggle(event.localPosition);
  }

  void _up(PointerUpEvent event) {
    final press = _press;
    if (press == null) return;
    // After the button itself has heard that the press is over.
    scheduleMicrotask(() => _press = null);
    if (!widget.isOpen ||
        (event.position - press.position).distance < kPrecisePointerPanSlop) {
      return;
    }
    for (final target in _under(event)) {
      if (target case RenderMetaData(metaData: final Win95HeldRow row)) {
        row.choose?.call();
        return;
      }
    }
    if (widget.isList) return;
    final box = _box;
    if (!box.size.contains(box.globalToLocal(event.position))) {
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
