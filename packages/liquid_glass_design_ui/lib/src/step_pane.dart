import 'dart:async';
import 'dart:ui' show ClipOp;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'mac_bezel.dart';
import 'squircle.dart';
import 'tones.dart';

// Measured on Apple's stepper: a grey that lets the page through, over a photograph as well as over 242 and black (226 and 18 there): .914 of
// the page and 5 of 255 in the light, .92 and 18 in the dark. With more contrast it is as strong as Apple's over those two.
const _trough = Tones(
  Color(0x163C3C43),
  Color(0x14EBEBF5),
  Color(0x663C3C43),
  Color(0x33EBEBF5),
);
// A half held down: 20 levels darker whatever lies under it, on a white page (238 to 218) as over a photograph, in the dark down to the
// page itself on black (18 to 0). With more contrast it darkens in both: light 169 to 148 on 242, dark 47 to 26 on black (mapped onto our
// stills).
const _held = Tones(
  Color(0x26000000),
  Color(0x14000000),
  Color(0x843C3C43),
  Color(0x1CEBEBF5),
);
const _divider = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);

/// The colours of a stepper's capsule, for parts that draw its halves themselves: its grey, that of a half held down, and the line between
/// the halves.
({Color fill, Color held, Color line}) stepColours(
  double dark,
  double strong,
) => (
  fill: _trough.at(dark, strong),
  held: _held.at(dark, strong),
  line: _divider.at(dark, strong),
);

// Held on a half, a finger steps after half a second and every half second, and from the sixth step on every tenth (Apple's).
const _pace = Duration(milliseconds: 500),
    _fast = Duration(milliseconds: 100),
    _slow = 6;

/// The grey capsule of a stepper: two halves, one that steps up and one that steps down, again and again while it is held.
///
/// Side by side with a line between them, the one that steps up at the line's end, its signs [up] and [down]; [upright], a Mac's: AppKit's
/// stepper, over one another and up on top, with its own arrows, the one of a half that can go no further greyed as AppKit greys it. It is
/// drawn and takes the pointer; the keyboard and a screen reader are its parent's.
class StepPane extends StatefulWidget {
  /// Creates it.
  const StepPane({
    super.key,
    required this.size,
    required this.dark,
    required this.strong,
    this.up,
    this.down,
    required this.onStep,
    this.can = (up: true, down: true),
    this.upright = false,
  }) : assert(upright || (up != null && down != null));

  /// How large it is.
  final Size size;

  /// How dark it is, and how much contrast it has.
  final double dark, strong;

  /// The halves' signs, side by side; upright, a Mac's own arrows.
  final Widget? up, down;

  /// Steps up or down; answers whether it could. Null: it can't be used.
  final bool Function(bool up)? onStep;

  /// Which halves can go further.
  final ({bool up, bool down}) can;

  /// Whether its halves lie over one another, as a Mac's.
  final bool upright;

  @override
  State<StepPane> createState() => _StepPaneState();
}

class _StepPaneState extends State<StepPane> {
  bool? _up; // the half held down
  int _steps = 0; // how many times it has stepped
  Timer? _again;
  _HoldRecognizer? _finger;

  // Under a mouse a Mac's steps as AppKit's: at once as it is pressed, again after half a second, then ten times a second, on whichever half
  // it is held.
  bool get _quick => widget.upright && _finger?.kind == PointerDeviceKind.mouse;

  bool _can(bool up) =>
      widget.onStep != null && (up ? widget.can.up : widget.can.down);

  void _go(bool up) {
    if (!(widget.onStep?.call(up) ?? false)) _stop();
  }

  @override
  void didUpdateWidget(StepPane old) {
    super.didUpdateWidget(old);
    if (widget.onStep == null) _stop();
  }

  void _stop() => _hold(null);

  // The finger is on a half, or on none.
  void _hold(bool? up) {
    if (up == _up) return;
    _again?.cancel();
    _again = null;
    if (up == null || !_quick) _steps = 0;
    if (mounted) setState(() => _up = up);
    if (up == null) return;
    if (_quick) {
      _repeat();
    } else {
      _again = Timer(_pace, _repeat);
    }
  }

  void _repeat() {
    _steps++;
    _go(_up!);
    if (_up == null) return;
    _again = Timer(_steps < (_quick ? 2 : _slow) ? _pace : _fast, _repeat);
  }

  // The finger is at [at]: the half under it is held, one that can go no further aside.
  void _move(Offset at) {
    final size = widget.size;
    final up = widget.upright
        ? at.dy < size.height / 2
        : (at.dx > size.width / 2) !=
              (Directionality.of(context) == TextDirection.rtl);
    _hold((Offset.zero & size).contains(at) && _can(up) ? up : null);
  }

  // Let go on a half that hasn't stepped yet, it steps once.
  void _lift() {
    if (_up case final up? when _steps == 0) _go(up);
  }

  late final _gestures = <Type, GestureRecognizerFactory>{
    _HoldRecognizer: GestureRecognizerFactoryWithHandlers<_HoldRecognizer>(
      () => _HoldRecognizer(debugOwner: this),
      (r) => (_finger = r)
        ..onMove = _move
        ..onLift = _lift
        ..onEnd = _stop,
    ),
  };

  @override
  void dispose() {
    _again?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StepPane(:size, :dark, :strong, :upright) = widget;
    if (upright) return _mac(context);
    Widget half(bool up) => Expanded(
      child: MouseRegion(
        cursor: _can(up) ? SystemMouseCursors.click : MouseCursor.defer,
        // Over one another, the signs stand a little nearer the middle.
        child: Center(child: up ? widget.up : widget.down),
      ),
    );
    return RawGestureDetector(
      excludeFromSemantics: true,
      gestures: widget.onStep == null ? const {} : _gestures,
      child: CustomPaint(
        painter: _PanePainter(
          _trough.at(dark, strong),
          _divider.at(dark, strong),
          _held.at(dark, strong),
          switch (_up) {
            null => null,
            final up =>
              up == (Directionality.of(context) == TextDirection.ltr)
                  ? AxisDirection.right
                  : AxisDirection.left,
          },
        ),
        child: SizedBox.fromSize(
          size: size,
          child: Row(children: [half(false), half(true)]),
        ),
      ),
    );
  }

  // A Mac's: AppKit's stepper, its arrows grey where it can't be used and at a half that can go no further.
  Widget _mac(BuildContext context) {
    final StepPane(:size, :dark, :strong) = widget;
    final off = widget.onStep == null;
    Widget half(bool up) => Expanded(
      child: MouseRegion(
        cursor: _can(up) ? SystemMouseCursors.click : MouseCursor.defer,
        child: MacArrow(
          up: up,
          color: (_can(up) ? macArrowInk : macOffInk).at(dark, strong),
        ),
      ),
    );
    return RawGestureDetector(
      excludeFromSemantics: true,
      gestures: off ? const {} : _gestures,
      child: CustomPaint(
        painter: MacStepPainter(
          dark: dark,
          strong: strong,
          held: _up,
          off: off,
        ),
        child: SizedBox.fromSize(
          size: size,
          child: Column(children: [half(true), half(false)]),
        ),
      ),
    );
  }
}

// A finger on a control of a page that may scroll, as Apple's takes it: at once where nothing else wants it, else once it has rested for a
// moment or is lifted. One that moves on before that scrolls the page.
class _HoldRecognizer extends PrimaryPointerGestureRecognizer {
  _HoldRecognizer({super.debugOwner})
    : super(
        deadline: const Duration(milliseconds: 150),
        postAcceptSlopTolerance: null,
      );

  // The finger is the control's and is there; it lifts; it is gone, lifted or lost to another.
  late ValueSetter<Offset> onMove;
  late VoidCallback onLift, onEnd;

  // What came down last: a finger, a mouse or a pen.
  PointerDeviceKind? kind;

  Offset _at = Offset.zero;
  bool _ours = false;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      event.buttons == kPrimaryButton &&
      state == GestureRecognizerState.ready &&
      super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _at = event.localPosition;
    kind = event.kind;
  }

  @override
  void didExceedDeadline() => resolve(GestureDisposition.accepted);

  @override
  void acceptGesture(int pointer) {
    super.acceptGesture(pointer);
    if (pointer != primaryPointer) return;
    _ours = true;
    onMove(_at);
  }

  @override
  void handlePrimaryPointer(PointerEvent event) {
    _at = event.localPosition;
    if (event is PointerUpEvent) {
      resolve(GestureDisposition.accepted);
      if (_ours) onLift();
    } else if (event is PointerCancelEvent) {
      resolve(GestureDisposition.rejected);
    } else if (_ours) {
      onMove(_at);
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    super.didStopTrackingLastPointer(pointer);
    _ours = false;
    onEnd();
  }

  @override
  String get debugDescription => 'hold';
}

class _PanePainter extends CustomPainter {
  const _PanePainter(this.fill, this.divider, this.held, this.side);

  final Color fill, held;

  // The line between the halves; null for none.
  final Color? divider;

  // Where the half that is held lies.
  final AxisDirection? side;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size,
        pane = RRect.fromRectAndRadius(
          whole,
          Radius.circular(size.shortestSide / 2),
        ),
        side = this.side;
    if (side == null) {
      canvas.drawRRect(pane, Paint()..color = fill);
    } else {
      // The held half takes its own grey in place of the fill.
      final half = switch (side) {
        AxisDirection.up => Rect.fromLTRB(0, 0, size.width, size.height / 2),
        AxisDirection.down => Rect.fromLTRB(
          0,
          size.height / 2,
          size.width,
          size.height,
        ),
        AxisDirection.left => Rect.fromLTRB(0, 0, size.width / 2, size.height),
        AxisDirection.right => Rect.fromLTRB(
          size.width / 2,
          0,
          size.width,
          size.height,
        ),
      };
      canvas
        ..save()
        ..clipRRect(Squircle.edge(pane))
        ..drawRect(half, Paint()..color = held)
        ..clipRect(half, clipOp: ClipOp.difference)
        ..drawRect(whole, Paint()..color = fill)
        ..restore();
    }
    if (divider case final color?) {
      // Apple's line between the halves: three quarters of the height.
      final x = size.width / 2, h = size.height * .375;
      canvas.drawLine(
        Offset(x, size.height / 2 - h),
        Offset(x, size.height / 2 + h),
        Paint()
          ..color = color
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_PanePainter old) =>
      old.fill != fill ||
      old.divider != divider ||
      old.held != held ||
      old.side != side;
}
