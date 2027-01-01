import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'change.dart' show clearTurnsDark;
import 'faint.dart';
import 'glass.dart';
import 'laws.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';

/// A one-time code as plain glass boxes, one character each, over one input: a paste or the platform's autofill fills them all.
///
/// The box that takes the next character has the focus ring and a caret while the field has the focus. When [verified], a tick shows
/// beside the boxes. A wrong code is shown only by the boxes emptying and [errorText] below them: give [errorText] and the boxes empty; it goes
/// once a character is typed again. Nothing hops or flows between the boxes.
///
/// ```dart
/// GlassOtpField(
///   onCompleted: (code) => setState(() => error = code == sent ? null : 'That code is not right'),
///   verified: done,
///   errorText: error,
/// )
/// ```
class GlassOtpField extends StatefulWidget {
  /// Creates a field of [length] boxes.
  const GlassOtpField({
    super.key,
    this.controller,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.verified = false,
    this.verifiedLabel,
    this.errorText,
    this.enabled = true,
    this.obscureText = false,
    this.autofocus = false,
    this.focusNode,
    this.semanticLabel,
    this.kind = GlassKind.regular,
    this.brightness,
  });

  /// Holds the code, when the app does; it disposes it.
  final RawOtpController? controller;

  /// How many boxes, when there is no [controller].
  final int length;

  /// Called with the code as it changes.
  final ValueChanged<String>? onChanged;

  /// Called once each time every box is filled.
  final ValueChanged<String>? onCompleted;

  /// Whether the code was found right: a tick shows beside the boxes.
  final bool verified;

  /// What a screen reader hears as the tick comes; null: "Done" in the app's language.
  final String? verifiedLabel;

  /// Why the code was wrong; the boxes empty when it is given, and it shows below them until a character is typed.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the characters are hidden (a PIN).
  final bool obscureText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What a screen reader calls it; null: "one-time code" in the app's language.
  final String? semanticLabel;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassOtpField> createState() => _GlassOtpFieldState();
}

class _GlassOtpFieldState extends State<GlassOtpField>
    with SingleTickerProviderStateMixin {
  RawOtpController? _own;
  RawOtpController get _code =>
      widget.controller ?? (_own ??= RawOtpController(length: widget.length));
  FocusNode? _ownFocus;
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'GlassOtpField'));

  void _focusMoved() => setState(() {});

  // The caret blinks as a text field's does: on for half a second, off for half. Out of sight it stands still.
  late final _blink = RawLoop(
    vsync: this,
    time: const Duration(seconds: 1),
    steps: 2,
  );

  // The message of a wrong code stays until a character is typed.
  bool _told = false;

  @override
  void initState() {
    super.initState();
    _told = widget.errorText != null;
    if (_told) _code.clear();
    _code.addListener(_typed);
    _focus.addListener(_focusMoved);
  }

  @override
  void didUpdateWidget(GlassOtpField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_focusMoved);
      _focus.addListener(_focusMoved);
    }
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_typed);
      _code.addListener(_typed);
    }
    if (widget.errorText != null && widget.errorText != old.errorText) {
      _told = true;
      _code.clear();
    } else if (widget.errorText == null) {
      _told = false;
    }
  }

  String _last = '';

  void _typed() {
    final now = _code.value;
    if (now.length > _last.length && _told) setState(() => _told = false);
    _last = now;
    // A key shows the caret at once, and it blinks on from there.
    if (_blink.isRunning) _blink.restart();
  }

  @override
  void dispose() {
    _code.removeListener(_typed);
    _focus.removeListener(_focusMoved);
    _own?.dispose();
    _ownFocus?.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark =
        (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
        Brightness.dark;
    final shade = clearTurnsDark(context, widget.kind);
    final ink = dark || shade
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF000000),
        calm = Moves.of(context) != Moves.all,
        n = _code.length;
    // It blinks only while the field has the focus, and not at all under Reduce Motion.
    if (calm || !_focus.hasFocus) {
      _blink.stop();
    } else if (!_blink.isRunning) {
      _blink.restart();
    }
    final sizes = Sizes.of(context),
        scale =
            MediaQuery.textScalerOf(context).scale(1) *
            sizes.body /
            Sizes.touch.body,
        wrong = _told && widget.errorText != null;
    return LayoutBuilder(
      builder: (context, room) {
        // Boxes as large as the text asks, as far as there is room: the tick's place beside them and the gaps come first.
        final gap = 8.0,
            middle = n == 6 ? 8.0 : 0.0,
            wide = room.maxWidth.isFinite
                ? room.maxWidth - 2 * 46
                : double.infinity;
        final double w = math.max(
              math.min(
                44 * math.min(scale, 1.7),
                (wide - gap * (n - 1) - middle) / n,
              ),
              24.0,
            ),
            h = w * 52 / 44;
        final shape = GlassShape.rounded(12 * w / 44);
        Widget box(BuildContext context, RawOtpSlot slot) {
          final caret =
              slot.active && slot.focused && !slot.filled && !widget.verified;
          return Ring(
            shown: slot.active && slot.focused && !widget.verified,
            shape: shape,
            child: SizedBox(
              width: w,
              height: h,
              child: Glass(
                kind: widget.kind,
                brightness: widget.brightness,
                shape: shape,
                child: Center(
                  child: slot.filled
                      ? Text(
                          slot.obscured ? '•' : slot.character,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: w * 24 / 44,
                            height: 1,
                            leadingDistribution: TextLeadingDistribution.even,
                            fontWeight: FontWeight.w600,
                            color: ink,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            decoration: TextDecoration.none,
                          ),
                        )
                      : caret
                      ? _Blink(
                          blink: calm ? null : _blink,
                          child: Container(
                            width: 2,
                            height: w * 28 / 44,
                            decoration: BoxDecoration(
                              color: GlassScope.accentOf(context),
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          );
        }

        // The frame tells a screen reader of the error, and the field that it is invalid, and why.
        Widget framed(Widget field) => RawInputDecorator(
          errorText: wrong ? widget.errorText : null,
          enabled: widget.enabled,
          builder: (context, parts) => parts.control,
          child: field,
        );
        return Faint(
          off: !widget.enabled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  framed(
                    RawOtpField(
                      controller: _code,
                      focusNode: _focus,
                      autofocus: widget.autofocus,
                      enabled: widget.enabled,
                      isError: wrong,
                      obscureText: widget.obscureText,
                      semanticLabel: widget.semanticLabel,
                      onChanged: widget.onChanged,
                      onCompleted: widget.onCompleted,
                      slotBuilder: box,
                      layoutBuilder: (context, slots) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < slots.length; i++) ...[
                            if (i > 0)
                              SizedBox(width: gap + (i * 2 == n ? middle : 0)),
                            slots[i],
                          ],
                        ],
                      ),
                    ),
                  ),
                  // The tick, beside the code as it is read, left to right.
                  Positioned(
                    left: n * w + gap * (n - 1) + middle + 10,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: widget.verified ? 1 : 0,
                        duration: calm
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        child: Center(
                          child: _Tick(
                            size: math.min(w * 26 / 44, 34),
                            dark: dark || shade,
                            label: widget.verified
                                ? widget.verifiedLabel ??
                                      RawWidgetsLocalizations.of(context)
                                          .doneButtonLabel
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // A wrong code says so in words, and nothing else moves: the line for them is kept while there are none.
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ExcludeSemantics(
                  child: wrong
                      ? Text(
                          widget.errorText!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: sizes.words,
                            color: ink,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.none,
                          ),
                        )
                      : Text(' ', style: TextStyle(fontSize: sizes.words)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// A tick in a green that holds on light and dark glass.
class _Tick extends StatelessWidget {
  const _Tick({required this.size, required this.dark, required this.label});

  final double size;
  final bool dark;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: label != null,
    label: label,
    child: CustomPaint(
      size: Size.square(size),
      painter: _TickPainter(
        dark ? const Color(0xFF3CD160) : const Color(0xFF1E9E3E),
      ),
    ),
  );
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width,
        path = Path()
          ..moveTo(.2 * s, .53 * s)
          ..lineTo(.42 * s, .74 * s)
          ..lineTo(.82 * s, .28 * s);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .12 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.color != color;
}

// The caret: drawn on the first step of [blink] and left out on the second; always while [blink] stands still, or without one.
class _Blink extends SingleChildRenderObjectWidget {
  const _Blink({required this.blink, required super.child});

  final RawLoop? blink;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBlink(blink);

  @override
  void updateRenderObject(BuildContext context, _RenderBlink box) =>
      box.blink = blink;
}

class _RenderBlink extends RenderProxyBox {
  _RenderBlink(this._blink);

  RawLoop? _blink;

  set blink(RawLoop? to) {
    if (to == _blink) return;
    if (attached) {
      _blink?.removeListener(markNeedsPaint);
      to?.addListener(markNeedsPaint);
    }
    _blink = to;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _blink?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _blink?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final blink = _blink;
    if (blink == null || !blink.isRunning || blink.step == 0) {
      super.paint(context, offset);
    }
  }
}
