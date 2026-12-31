/// Something that is done while a finger holds a control.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show LongPressGestureRecognizer;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Tells when [child] is held and let go, for something that goes on as long as
/// a finger is down, such as a voice message that is recorded.
///
/// Put it round a button. A short press is still the button's own: let that do
/// the same in another way, such as start on one press and stop on the next.
/// Whoever uses the keyboard or a screen reader can't hold anything, and has
/// only that way.
///
/// While it is held, [onHoldUpdate] tells how far the finger has moved, so that
/// sliding away can cancel. Escape cancels too. A page that scrolls under the
/// finger before [delay] is over scrolls, and nothing is held.
///
/// ```dart
/// RawHoldRegion(
///   onHoldStart: record,
///   onHoldEnd: send,
///   onHoldCancel: discard,
///   child: RawButton(
///     semanticLabel: 'Record',
///     onPressed: toggleRecording,
///     builder: face,
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawHoldRegion extends StatefulWidget {
  /// Tells when [child] is held.
  const RawHoldRegion({
    super.key,
    required this.onHoldStart,
    this.onHoldUpdate,
    required this.onHoldEnd,
    required this.onHoldCancel,
    this.delay = const Duration(milliseconds: 150),
    this.enabled = true,
    required this.child,
  });

  /// Called once the finger has been down for [delay].
  final VoidCallback onHoldStart;

  /// Called as the finger moves, with the distance from where it went down. Its
  /// `dx` counts towards the end of the line, so that it is the same in a
  /// language that is read from right to left.
  final ValueChanged<Offset>? onHoldUpdate;

  /// Called when the finger is lifted.
  final VoidCallback onHoldEnd;

  /// Called in place of [onHoldEnd] when the hold is broken off: by Escape, by
  /// the system, which takes the finger away for a call, or because [enabled]
  /// has become false.
  final VoidCallback onHoldCancel;

  /// How long the finger is down before it counts as held. A shorter press is
  /// the control's own.
  final Duration delay;

  /// Whether it can be held.
  final bool enabled;

  /// The control.
  final Widget child;

  @override
  State<RawHoldRegion> createState() => _RawHoldRegionState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onHoldStart', onHoldStart))
      ..add(
        ObjectFlagProperty<ValueChanged<Offset>>.has(
          'onHoldUpdate',
          onHoldUpdate,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onHoldEnd', onHoldEnd))
      ..add(ObjectFlagProperty<VoidCallback>.has('onHoldCancel', onHoldCancel))
      ..add(DiagnosticsProperty<Duration>('delay', delay))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _RawHoldRegionState extends State<RawHoldRegion> {
  bool _held = false;

  @override
  void didUpdateWidget(RawHoldRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled || !_held) return;
    _letGo();
    // Whoever hears of it may rebuild, which a build doesn't allow.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onHoldCancel();
    });
  }

  @override
  void dispose() {
    _letGo();
    super.dispose();
  }

  bool _letGo() {
    if (!_held) return false;
    _held = false;
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    return true;
  }

  void _start() {
    _held = true;
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
    widget.onHoldStart();
  }

  void _move(Offset by) {
    if (!_held) return;
    widget.onHoldUpdate?.call(
      Directionality.of(context) == TextDirection.rtl
          ? Offset(-by.dx, by.dy)
          : by,
    );
  }

  void _end() {
    if (_letGo()) widget.onHoldEnd();
  }

  void _cancel() {
    if (_letGo()) widget.onHoldCancel();
  }

  // Before the focus hears of it, so that Escape doesn't close the sheet too.
  KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _cancel();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Listener(
    // A long press that has begun doesn't tell when the system takes it away.
    onPointerCancel: (_) => _cancel(),
    child: RawGestureDetector(
      // Whoever hears the page can't hold: the control's own press is for them.
      excludeFromSemantics: true,
      gestures: {
        if (widget.enabled)
          _HoldRecognizer:
              GestureRecognizerFactoryWithHandlers<_HoldRecognizer>(
                () => _HoldRecognizer(debugOwner: this),
                (recognizer) => recognizer
                  ..wait = widget.delay
                  ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
                  ..onLongPressStart = ((_) => _start())
                  ..onLongPressMoveUpdate = ((details) =>
                      _move(details.localOffsetFromOrigin))
                  ..onLongPressEnd = ((_) => _end()),
              ),
      },
      child: widget.child,
    ),
  );
}

// A long press whose time can change while it lives.
class _HoldRecognizer extends LongPressGestureRecognizer {
  _HoldRecognizer({super.debugOwner});

  Duration wait = Duration.zero;

  @override
  Duration get deadline => wait;
}
