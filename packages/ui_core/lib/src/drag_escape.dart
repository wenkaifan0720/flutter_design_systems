/// Escape while a control is dragged.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/cancel_key.dart';

/// Takes back a drag when Escape is pressed, for a slider or a dial of your own.
///
/// It remembers the [value] at the start of a press on [child]. Escape calls
/// [onEscape] with it and then ends the press, so the control's own gestures
/// end as usual, and the pointer moves nothing until it is pressed again. The
/// key does nothing else, so a dialog round the control stays open.
///
/// The sliders, the dial, the colour picker and the split view of ui_core have
/// it.
///
/// ```dart
/// RawDragEscape<double>(
///   value: volume,
///   onEscape: setVolume,
///   child: GestureDetector(onHorizontalDragUpdate: turn, child: dial),
/// )
/// ```
///
/// {@category Forms & fields}
class RawDragEscape<T> extends StatefulWidget {
  /// Listens for Escape while a pointer is down on [child].
  const RawDragEscape({
    super.key,
    required this.value,
    required this.onEscape,
    required this.child,
  });

  /// The value now.
  final T value;

  /// Called with the value at the start of the press, to set it again; null
  /// while the control is disabled.
  final ValueChanged<T>? onEscape;

  /// The control, with its gestures.
  final Widget child;

  @override
  State<RawDragEscape<T>> createState() => _RawDragEscapeState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onEscape', onEscape));
  }
}

class _RawDragEscapeState<T> extends State<RawDragEscape<T>> {
  // The pointer that is down, and the value before it.
  int? _pointer;
  late T _before;
  // The key that took the drag back, until it is let go: held longer, it must
  // not close what is round the control.
  LogicalKeyboardKey? _held;

  void _down(PointerDownEvent event) {
    if (_pointer != null || widget.onEscape == null) return;
    _pointer = event.pointer;
    _before = widget.value;
    _stopListening();
    FocusManager.instance.addEarlyKeyEventHandler(_onKeyEvent);
  }

  void _up(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    if (_held == null) _stopListening();
  }

  void _stopListening() {
    _held = null;
    FocusManager.instance.removeEarlyKeyEventHandler(_onKeyEvent);
  }

  KeyEventResult _onKeyEvent(KeyEvent event) {
    if (_held != null && event.logicalKey == _held) {
      if (event is KeyUpEvent) _stopListening();
      return KeyEventResult.handled;
    }
    final pointer = _pointer;
    if (pointer == null || !pressesCancel(event)) {
      return KeyEventResult.ignored;
    }
    _held = event.logicalKey;
    widget.onEscape?.call(_before);
    GestureBinding.instance.cancelPointer(pointer);
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerUp: _up,
    onPointerCancel: _up,
    child: widget.child,
  );
}
