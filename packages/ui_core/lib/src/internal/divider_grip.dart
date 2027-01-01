/// The grip of a divider between two areas. Not exported.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../drag_escape.dart';
import '../value_handle.dart';
import 'drags.dart' show controlDragDevices;
import 'key_owner.dart';
import 'web_views.dart';

/// Moves a divider by a drag, the arrow keys or a screen reader. Escape puts it
/// back where the drag began.
///
/// It fills the area in which it can be grabbed, with the divider in the middle.
class DividerGrip extends StatefulWidget {
  /// A grip at [value].
  const DividerGrip({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.run,
    required this.axis,
    required this.thickness,
    required this.step,
    required this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    required this.onDrag,
    required this.onStep,
    required this.onEnter,
    required this.onDoubleClick,
    required this.onDragging,
    required this.builder,
  });

  /// The share of the area before it, between [min] and [max].
  final double value, min, max;

  /// How long both areas are together.
  final double run;

  /// The axis along which the areas are.
  final Axis axis;

  /// How thick the divider is.
  final double thickness;

  /// How much an arrow key changes [value].
  final double step;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The focus node; null makes one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called with the new value while it is dragged, and as Escape takes it back.
  final ValueChanged<double> onDrag;

  /// Called with the new value from the keyboard or a screen reader.
  final ValueChanged<double> onStep;

  /// Called for Enter and for a double click with a mouse.
  final VoidCallback onEnter, onDoubleClick;

  /// Called as a drag starts and ends.
  final ValueChanged<bool> onDragging;

  /// Builds the divider.
  final Widget Function(
    BuildContext context,
    Set<WidgetState> states,
    Axis axis,
  )
  builder;

  /// The mouse cursor over a divider along [axis].
  static MouseCursor cursorOf(Axis axis) => axis == Axis.horizontal
      ? SystemMouseCursors.resizeLeftRight
      : SystemMouseCursors.resizeUpDown;

  @override
  State<DividerGrip> createState() => _DividerGripState();
}

class _DividerGripState extends State<DividerGrip> {
  bool _dragging = false;
  // Where the pointer went down along the run, and how long the first area is
  // by it, past a limit too: the divider waits there for the pointer.
  double _pressed = 0;
  double _reach = 0;
  // The last value given out: more than one pointer event may come in a frame.
  double _sent = 0;

  // Where a mouse pressed the divider, and the click before.
  Offset? _down;
  PointerUpEvent? _click;

  void _pointerDown(PointerDownEvent event) => _down =
      event.kind != PointerDeviceKind.touch && event.buttons == kPrimaryButton
      ? event.position
      : null;

  // Whether [event] ends a double click. A finger's taps are none: two short
  // pulls would put the divider back.
  bool _isDoubleClick(PointerUpEvent event) {
    final (down, before) = (_down, _click);
    _down = _click = null;
    if (down == null ||
        (event.position - down).distance > kPrecisePointerPanSlop) {
      return false;
    }
    if (before != null &&
        event.timeStamp - before.timeStamp < kDoubleTapTimeout &&
        (event.position - before.position).distance <= kDoubleTapTouchSlop) {
      return true;
    }
    _click = event;
    return false;
  }

  double _along(Offset at) {
    if (widget.axis == Axis.vertical) return at.dy;
    return Directionality.of(context) == TextDirection.rtl ? -at.dx : at.dx;
  }

  void _dragDown(DragDownDetails details) =>
      _pressed = _along(details.localPosition);

  void _start(DragStartDetails details) {
    // A mouse has moved a little by now. A finger has by more, which would be a
    // jump.
    _sent = widget.value;
    _reach = widget.value * widget.run;
    if (details.kind == PointerDeviceKind.mouse) {
      _reach += _along(details.localPosition) - _pressed;
    }
    _setDragging(true);
  }

  void _drag(DragUpdateDetails details) {
    if (widget.run <= 0) return;
    _reach += _along(details.delta);
    _send((_reach / widget.run).clamp(widget.min, widget.max));
  }

  void _send(double value) {
    if (value == _sent) return;
    _sent = value;
    widget.onDrag(value);
  }

  void _end([DragEndDetails? _]) => _setDragging(false);

  void _setDragging(bool value) {
    if (value != _dragging) value ? WebViews.hold() : WebViews.release();
    setState(() => _dragging = value);
    widget.onDragging(value);
  }

  @override
  void dispose() {
    if (_dragging) WebViews.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRow = widget.axis == Axis.horizontal;
    return RawDragEscape<double>(
      value: widget.value,
      onEscape: (before) {
        if (_dragging) _send(before);
      },
      child: GestureDetector(
        supportedDevices: controlDragDevices,
        behavior: HitTestBehavior.opaque,
        onHorizontalDragDown: isRow ? _dragDown : null,
        onHorizontalDragStart: isRow ? _start : null,
        onHorizontalDragUpdate: isRow ? _drag : null,
        onHorizontalDragEnd: isRow ? _end : null,
        onHorizontalDragCancel: isRow ? _end : null,
        onVerticalDragDown: isRow ? null : _dragDown,
        onVerticalDragStart: isRow ? null : _start,
        onVerticalDragUpdate: isRow ? null : _drag,
        onVerticalDragEnd: isRow ? null : _end,
        onVerticalDragCancel: isRow ? null : _end,
        // Not a recognizer: with a second one a drag would start later.
        child: Listener(
          onPointerDown: _pointerDown,
          onPointerUp: (event) {
            if (_isDoubleClick(event)) widget.onDoubleClick();
          },
          child: RawValueHandle(
            value: widget.value,
            min: widget.min,
            max: widget.max,
            step: widget.step,
            axis: widget.axis,
            growsToward: VerticalDirection.down,
            dragging: _dragging,
            minimumSize: Size.zero,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            mouseCursor: DividerGrip.cursorOf(widget.axis),
            semanticLabel: widget.semanticLabel,
            onChanged: widget.onStep,
            onKeyEvent: (node, event) {
              if (event is! KeyDownEvent ||
                  event.logicalKey != LogicalKeyboardKey.enter ||
                  isShortcutHeld) {
                return KeyEventResult.ignored;
              }
              widget.onEnter();
              return KeyEventResult.handled;
            },
            builder: (context, states) => SizedBox.expand(
              child: Center(
                child: SizedBox(
                  width: isRow ? widget.thickness : null,
                  height: isRow ? null : widget.thickness,
                  child: widget.builder(context, states, widget.axis),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
