import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Scrolls a field on by itself while a finger holds a knob of its marked words, or the cursor, past an edge of it: through a long text in one pull. Flutter's field goes on only as the finger moves, and then by as far as the finger is past the edge, at each
/// tremble again. For the state of a field.
///
/// Measured on iOS 27.2: an area goes on from .12 s after the finger is past its edge, at 180 points a second and 3 times as fast each second, no
/// matter how far past it is; a line of words by a letter each .075 s.
mixin PulledPast<T extends StatefulWidget> on State<T> {
  /// What the one field in it scrolls by.
  ScrollController get scroll => _scroll;

  late final _scroll = _Held(() => _moved);
  late final Ticker _ticker = Ticker(_goOn);
  EditableTextState? _field;
  int? _pointer;
  bool _moved = false;
  Offset _at = Offset.zero;
  // From the finger to the middle of the line it pulls: a knob is held under its line, or over it.
  Offset _grip = Offset.zero;
  TextSelection _before = const TextSelection.collapsed(offset: -1);
  Duration _last = Duration.zero;
  int _way = 0;

  @override
  void initState() {
    super.initState();
    // Of every pointer: the knobs lie over the page, outside the field.
    GestureBinding.instance.pointerRouter.addGlobalRoute(_heard);
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_heard);
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _heard(PointerEvent event) {
    switch (event) {
      // A mouse that marks words past an edge has its own way in ui_core.
      case PointerDownEvent(:final kind)
          when _pointer == null && kind != PointerDeviceKind.mouse:
        // The field with the keyboard, if it is this one.
        final field = primaryFocus?.context
            ?.findAncestorStateOfType<EditableTextState>();
        if (field == null || field.widget.scrollController != _scroll) return;
        _field = field;
        _pointer = event.pointer;
        _moved = false;
        _at = event.position;
        _before = field.textEditingValue.selection;
        _grip = _gripOf(field.renderEditable);
      case PointerMoveEvent() when event.pointer == _pointer:
        _moved = true;
        _at = event.position;
        _look();
      case PointerUpEvent() || PointerCancelEvent()
          when event.pointer == _pointer:
        _pointer = null;
        _moved = false;
        _rest();
    }
  }

  Offset _gripOf(RenderEditable words) {
    if (!_before.isValid) return Offset.zero;
    final finger = words.globalToLocal(_at);
    for (final end in [_before.extent, _before.base]) {
      final grip = words.getLocalRectForCaret(end).center - finger;
      if (grip.dx.abs() < 24 && grip.dy.abs() < 40) return grip;
    }
    return Offset.zero;
  }

  void _rest() {
    _way = 0;
    _last = Duration.zero;
    _ticker.stop();
  }

  // Where the finger has the words, in the field.
  Offset _place(RenderEditable words) => words.globalToLocal(_at) + _grip;

  // Past the end it is 1, past the start -1.
  int _past(RenderEditable words) {
    final place = _place(words), size = words.size;
    final (at, long) = _scroll.position.axis == Axis.vertical
        ? (place.dy, size.height)
        : (place.dx, size.width);
    return at > long + 1
        ? 1
        : at < -1
        ? -1
        : 0;
  }

  bool get _ended => _way > 0
      ? _scroll.position.pixels >= _scroll.position.maxScrollExtent
      : _scroll.position.pixels <= _scroll.position.minScrollExtent;

  void _look() {
    final field = _field;
    if (field == null || !field.mounted || !_scroll.hasClients) return;
    final now = field.textEditingValue.selection;
    // Only a finger that pulls words, and not one that scrolls them.
    final way = now.isValid && now != _before ? _past(field.renderEditable) : 0;
    if (way == _way) return;
    _rest();
    _way = way;
    if (way != 0 && !_ended) _ticker.start();
  }

  void _goOn(Duration since) {
    final field = _field;
    if (field == null || !field.mounted || !_scroll.hasClients) return _rest();
    final words = field.renderEditable, place = _scroll.position;
    final step = (since - _last).inMicroseconds / 1e6,
        time = since.inMicroseconds / 1e6 - .12;
    _last = since;
    final area = place.axis == Axis.vertical;
    final speed = !area
        ? 8 * (field.widget.style.fontSize ?? 17)
        : time < 0
        ? 0
        : 180 * math.exp(1.1 * time);
    place.jumpTo(
      (place.pixels + _way * speed * step).clamp(
        place.minScrollExtent,
        place.maxScrollExtent,
      ),
    );
    final size = words.size, half = words.preferredLineHeight / 2;
    final at = _place(words);
    // At the edge: the last line that shows, or the last letter.
    final to = words
        .getPositionForPoint(
          words.localToGlobal(
            area
                ? Offset(
                    at.dx,
                    at.dy.clamp(
                      math.min(half, size.height / 2),
                      math.max(size.height - half, size.height / 2),
                    ),
                  )
                : Offset(at.dx.clamp(0, size.width), size.height / 2),
          ),
        )
        .offset;
    final value = field.textEditingValue, now = value.selection;
    // The end that was pulled moves on, and the other stays.
    final next = now.isCollapsed
        ? TextSelection.collapsed(offset: to)
        : now.extentOffset == _before.extentOffset &&
              now.baseOffset != _before.baseOffset
        ? now.copyWith(baseOffset: to)
        : now.copyWith(extentOffset: to);
    if (next != now && (now.isCollapsed || !next.isCollapsed)) {
      field.userUpdateTextEditingValue(
        value.copyWith(selection: next),
        SelectionChangedCause.drag,
      );
    }
    if (_ended) _ticker.stop();
  }
}

// While a finger pulls the words the field's own jumps to where it is are left out.
class _Held extends ScrollController {
  _Held(this._pulled);

  final bool Function() _pulled;

  @override
  void jumpTo(double value) {
    if (!_pulled()) super.jumpTo(value);
  }
}
