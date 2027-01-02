import 'dart:async' show Timer;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'rows.dart' show OpenedRows;
import 'sizes.dart' show macSizesAt;

/// How long after it begins to come an alert, a question or a popover takes no tap that answers it or closes it: on an iPhone and an iPad as
/// long as Apple's. With a Mac's sizes, where that isn't measured, the time of a double tap.
Duration settlesIn(BuildContext context) =>
    macSizesAt(context) ? kDoubleTapTimeout : const Duration(milliseconds: 460);

/// Takes every press that comes down [when] what has just opened can't be read yet, and does nothing with it: it neither chooses a row nobody
/// has seen nor closes what is on its way. One that stays down and goes on to a row of [rows] chooses that.
class TooSoon extends SingleChildRenderObjectWidget {
  /// Takes the presses on [child].
  const TooSoon({super.key, required this.when, this.rows, super.child});

  /// Whether it is too soon, asked as a press comes down.
  final ValueGetter<bool> when;

  /// The rows on what opens, of a menu.
  final OpenedRows? rows;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTooSoon(when, rows);

  @override
  void updateRenderObject(BuildContext context, _RenderTooSoon renderObject) =>
      renderObject
        ..when = when
        ..rows = rows;
}

class _RenderTooSoon extends RenderProxyBox {
  _RenderTooSoon(this.when, this.rows);

  ValueGetter<bool> when;
  OpenedRows? rows;
  int? _finger;
  Offset _from = Offset.zero;
  bool _slides = false;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!when()) return super.hitTest(result, position: position);
    if (!size.contains(position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    // The others pass here too, on their way to what they have hit.
    if (event is PointerDownEvent &&
        when() &&
        _finger == null &&
        event.buttons == kPrimaryButton) {
      _finger = event.pointer;
      _from = event.position;
      _slides = false;
    }
    if (event.pointer != _finger) return;
    switch (event) {
      case PointerMoveEvent(:final position):
        _slides = _slides || (position - _from).distance > 10;
        if (_slides) rows?.point(position);
      case PointerUpEvent(:final position):
        _finger = null;
        if (_slides) rows?.choose(position);
      case PointerCancelEvent():
        _finger = null;
        rows?.leave();
    }
  }
}

/// For something that opens under a finger. The second tap of a double tap was meant for what opened it: it closes nothing and answers nothing.
mixin JustOpened<T extends StatefulWidget> on State<T> {
  Timer? _second;

  /// How long a tap may be that second one.
  Duration get waits => kDoubleTapTimeout;

  /// Whether a tap may be that second one.
  bool get justOpened => _second != null;

  /// It opens. The time starts with its first picture, however long that takes.
  void opens() {
    void wait() {
      _second?.cancel();
      _second = Timer(waits, () => _second = null);
    }

    wait();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => mounted ? wait() : null,
    );
  }

  @override
  void dispose() {
    _second?.cancel();
    super.dispose();
  }
}

/// A question's answers: none is given before the question has come, nor by the second tap of the double tap that [open]ed it.
class AskedJustNow extends StatefulWidget {
  /// Guards the answers on [child].
  const AskedJustNow({
    super.key,
    this.open = true,
    required this.waits,
    required this.child,
  });

  /// Whether the question is there.
  final bool open;

  /// For how long, such as [settlesIn].
  final Duration waits;

  /// The answers.
  final Widget child;

  @override
  State<AskedJustNow> createState() => _AskedJustNowState();
}

class _AskedJustNowState extends State<AskedJustNow> with JustOpened {
  @override
  Duration get waits => widget.waits;

  @override
  void initState() {
    super.initState();
    if (widget.open) opens();
  }

  @override
  void didUpdateWidget(AskedJustNow old) {
    super.didUpdateWidget(old);
    if (widget.open && !old.open) opens();
  }

  @override
  Widget build(BuildContext context) =>
      TooSoon(when: () => justOpened, child: widget.child);
}
