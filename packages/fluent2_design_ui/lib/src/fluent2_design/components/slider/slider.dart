import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/sizes.dart';
import '../../parts/key_focus.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';

/// The size of a slider.
enum Fluent2SliderSize {
  /// 24 tall, with a thumb of 16.
  small,

  /// 32 tall, with a thumb of 20.
  medium,
}

/// A line with a thumb that the user drags to choose a number between [min] and
/// [max]. For an exact number, use a number field.
///
/// With `axis: Axis.vertical` it stands upright, with [max] at the top. Give it
/// its height with a [SizedBox].
///
/// ```dart
/// Fluent2Slider(semanticLabel: 'Volume', value: volume, onChanged: (v) => setState(() => volume = v))
/// ```
class Fluent2Slider extends StatefulWidget {
  /// A slider with [value].
  const Fluent2Slider({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.min = 0,
    this.max = 100,
    this.step,
    this.axis = Axis.horizontal,
    this.size = Fluent2SliderSize.medium,
    this.valueLabel,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
    this.mouseCursor,
  }) : assert(step == null || step > 0, 'a positive step'),
       assert(max > min, 'a slider spans a range');

  /// Its style, over [Fluent2ThemeData.sliderTheme].
  ///
  /// Doesn't use `textStyle`, `side`, `shape`, `borderRadius`, `corners` and
  /// `iconSize`.
  final Fluent2Style? style;

  /// The current value.
  final double value;

  /// Called with the new value while the thumb moves; null disables it.
  final ValueChanged<double>? onChanged;

  /// Called with the value when the thumb is released.
  final ValueChanged<double>? onChangeEnd;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The value at the start; of a vertical slider at the bottom.
  final double min;

  /// The value at the end; of a vertical slider at the top.
  final double max;

  /// The distance between two values it can take; null allows every value.
  final double? step;

  /// The direction of the line.
  final Axis axis;

  /// The size.
  final Fluent2SliderSize size;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Writes the value as text for a screen reader; the plain number when null.
  final String Function(double value)? valueLabel;

  /// The mouse cursor. A [WidgetStateMouseCursor] can differ while it is
  /// dragged or disabled.
  final MouseCursor? mouseCursor;

  @override
  State<Fluent2Slider> createState() => _Fluent2SliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 100))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(
        EnumProperty<Fluent2SliderSize>(
          'size',
          size,
          defaultValue: Fluent2SliderSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<String Function(double value)?>.has(
          'valueLabel',
          valueLabel,
        ),
      );
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _Fluent2SliderState extends State<Fluent2Slider> {
  bool _over = false;
  bool _down = false;
  // The last value of the drag, which can end before the app has shown it.
  late double _last = widget.value;

  // One cursor from the slider's state, as ui_core's RawRangeSlider: the
  // given one at the state; else the arrow while off, grabbing while dragged
  // (over the thumb and the track alike: a quick hand is past the thumb
  // before a frame brings it), a grab over the thumb, a click elsewhere.
  MouseCursor _cursor({required bool thumb}) {
    final enabled = widget.onChanged != null;
    final given = widget.mouseCursor;
    if (given != null) {
      return WidgetStateProperty.resolveAs<MouseCursor>(given, {
        if (!enabled) WidgetState.disabled,
        if (enabled && _down) WidgetState.dragged,
      });
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_down) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  bool get _live => widget.onChanged != null;

  // Where the largest value is.
  AxisDirection get _toward => widget.axis == Axis.vertical
      ? AxisDirection.up
      : textDirectionToAxisDirection(Directionality.of(context));

  double get _thumb => widget.size == Fluent2SliderSize.small
      ? 16
      : fluent2OnWindows(context.fluent2Theme)
      ? Fluent2WinMetrics.sliderThumb
      : 20;

  double get _inner => widget.size == Fluent2SliderSize.small ? 5 : 6;

  // Where the painters put the thumb's box along a slider of [length] at
  // [progress], from its left or its top: the rail spans the length less the
  // thumb, and Fluent's thumb (not WinUI's) keeps its inner radius inside the
  // rail's ends.
  double _thumbStart(double length, double progress) {
    final run = math.max(0.0, length - _thumb);
    var at = progress * run;
    if (!fluent2OnWindows(context.fluent2Theme)) {
      at = at.clamp(_inner, math.max(_inner, run - _inner));
    }
    return axisDirectionIsReversed(_toward) ? run - at : at;
  }

  double _snap(double v) {
    final step = widget.step;
    var out = v.clamp(widget.min, widget.max).toDouble();
    if (step != null && step > 0) {
      out = widget.min + ((out - widget.min) / step).round() * step;
      out = out.clamp(widget.min, widget.max).toDouble();
    }
    return out;
  }

  void _set(double v) {
    final next = _last = _snap(v);
    if (next != widget.value) widget.onChanged?.call(next);
  }

  // The value at [local] of a slider of [size].
  void _at(Offset local, Size size) {
    final upright = widget.axis == Axis.vertical;
    final length = upright ? size.height : size.width;
    final rail = math.max(1.0, length - _thumb);
    final from = upright ? local.dy : local.dx;
    var p = ((from - _thumb / 2) / rail).clamp(0.0, 1.0);
    if (axisDirectionIsReversed(_toward)) p = 1 - p;
    _set(widget.min + p * (widget.max - widget.min));
  }

  double get _nudge => widget.step ?? (widget.max - widget.min) / 100;

  String _say(double v) =>
      widget.valueLabel?.call(v) ??
      RawWidgetsLocalizations.of(context)
          .formatDecimal((v * 10).roundToDouble() / 10);

  void _end() {
    if (_down) setState(() => _down = false);
    widget.onChangeEnd?.call(_last);
  }

  /// The slider on Windows.
  Widget _winRail(
    BuildContext context,
    Fluent2ThemeData t,
    Fluent2StyleOf look,
    double progress,
    int marks,
    bool live,
  ) {
    final w = Fluent2WinColors.of(t);
    final a = Fluent2WinAccent.of(t);
    final small = widget.size == Fluent2SliderSize.small;
    final press = !live
        ? Fluent2Press.disabled
        : _down
        ? Fluent2Press.pressed
        : _over
        ? Fluent2Press.hover
        : Fluent2Press.rest;
    final scale = switch (press) {
      Fluent2Press.rest => Fluent2WinMetrics.sliderInnerRest,
      Fluent2Press.pressed => Fluent2WinMetrics.sliderInnerPressed,
      _ => Fluent2WinMetrics.sliderInnerHover,
    };
    final fill =
        look.backgroundColor ??
        press.pick(
          a.fill,
          a.fillSecondary,
          a.fillTertiary,
          w.accentFillColorDisabled,
        );
    final rim = Fluent2WinElevationBorderPainter.of(
      t,
      Fluent2WinElevationBorder.control,
      BorderRadius.zero,
    );
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: scale),
      duration: !Fluent2Motion.on(context)
          ? Duration.zero
          : press == Fluent2Press.rest
          ? Fluent2WinMetrics.fast
          : Fluent2WinMetrics.normal,
      curve: Fluent2WinMetrics.fastOutSlowIn,
      builder: (context, s, _) => CustomPaint(
        painter: _WinSliderPainter(
          progress: progress,
          thumb: _thumb,
          inner: (small ? _thumb * 2 / 3 : Fluent2WinMetrics.sliderInner) * s,
          rail: small ? 2 : Fluent2WinMetrics.sliderTrack,
          marks: marks,
          toward: _toward,
          railInk:
              look.foregroundColor ??
              (live
                  ? w.controlStrongFillColorDefault
                  : w.controlStrongFillColorDisabled),
          fill: fill,
          cut: w.controlFillColorInputActive,
          outer: w.controlSolidFillColorDefault,
          edge: look.sideColor ?? rim.edge,
          lip: look.sideColor ?? rim.lip,
          lipBottom: rim.bottom,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final live = _live;
    final small = widget.size == Fluent2SliderSize.small;
    final span = widget.max - widget.min;
    final p = ((widget.value - widget.min) / span).clamp(0.0, 1.0);
    final up = _snap(widget.value + _nudge);
    final down = _snap(widget.value - _nudge);
    final keys = <LogicalKeyboardKey, VoidCallback>{
      LogicalKeyboardKey.arrowRight: () => _set(widget.value + _nudge),
      LogicalKeyboardKey.arrowUp: () => _set(widget.value + _nudge),
      LogicalKeyboardKey.arrowLeft: () => _set(widget.value - _nudge),
      LogicalKeyboardKey.arrowDown: () => _set(widget.value - _nudge),
      LogicalKeyboardKey.pageUp: () => _set(widget.value + span / 10),
      LogicalKeyboardKey.pageDown: () => _set(widget.value - span / 10),
      LogicalKeyboardKey.home: () => _set(widget.min),
      LogicalKeyboardKey.end: () => _set(widget.max),
    };
    final step = widget.step;
    final marks = step == null || step <= 0 ? 0 : (span / step).round();
    final look = Fluent2StyleOf([
      widget.style,
      t.sliderTheme,
    ], fluent2States(enabled: live, hovered: _over, pressed: _down));
    // The target stands outside the slider's node, so the node is the
    // target's size and the rail's taps and drags are the slider's own.
    final room = look.padding(Directionality.of(context));
    final thickness = Fluent2Layout.controlExtent(context, small ? 24 : 32);
    final upright = widget.axis == Axis.vertical;
    return RawTapTargetPadding(
      minSize: fluent2TapArea(Fluent2Layout.minTapTargetOf(context), look),
      child: Semantics(
        container: true,
        slider: true,
        enabled: live,
        // Whether it takes the focus, and holds it, is said by its focus
        // widget beneath, in this node.
        label: widget.semanticLabel,
        value: _say(widget.value),
        increasedValue: live ? _say(up) : null,
        decreasedValue: live ? _say(down) : null,
        onIncrease: live ? () => _set(up) : null,
        onDecrease: live ? () => _set(down) : null,
        child: RawArrowKeyControl(
          child: Fluent2KeyFocus(
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            enabled: live,
            keys: live ? keys : const {},
            radius: t.radiusMedium,
            ringInsets: upright
                ? EdgeInsets.all(t.spacing.xxs)
                : EdgeInsets.symmetric(
                    horizontal: t.spacing.xs,
                    vertical: t.spacing.xxs,
                  ),
            child: MouseRegion(
              cursor: _cursor(thumb: false),
              onEnter: live ? (_) => setState(() => _over = true) : null,
              onExit: live ? (_) => setState(() => _over = false) : null,
              child: LayoutBuilder(
                builder: (context, box) {
                  // A style's sizes, as a Material button's, on the whole
                  // slider; its padding stands round the rail.
                  final most = upright ? box.maxHeight : box.maxWidth;
                  final length = most.isFinite ? most : 240.0;
                  final face = fluent2IndicatorSize(
                    look,
                    upright ? Size(thickness, length) : Size(length, thickness),
                  );
                  final inner = (room ?? EdgeInsets.zero).deflateSize(face);
                  void at(Offset local) =>
                      _at(room == null ? local : local - room.topLeft, inner);
                  void start(DragStartDetails d) {
                    setState(() => _down = true);
                    at(d.localPosition);
                  }

                  final rail = fluent2OnWindows(t)
                      ? _winRail(context, t, look, p, marks, live)
                      : CustomPaint(
                          painter: _SliderPainter(
                            progress: p,
                            thumb: _thumb,
                            inner: _inner,
                            rail: small ? 2 : 4,
                            marks: marks,
                            toward: _toward,
                            // The slider theme's colours over Fluent's, in its
                            // states: `fill` (the filled rail and the thumb's
                            // core), `foreground` (the rest of the rail),
                            // `edge` (the thumb's rim).
                            railInk:
                                look.foregroundColor ??
                                (live
                                    ? t.colors.neutralStrokeAccessible
                                    // Fluent's disabled rail, as a step over
                                    // the ground.
                                    : fluent2Step(
                                        t,
                                        t.colors.neutralStrokeDisabled,
                                      )),
                            fill:
                                look.backgroundColor ??
                                (!live
                                    ? t.colors.neutralForegroundDisabled
                                    : _down
                                    ? t.colors.compoundBrandBackgroundPressed
                                    : _over
                                    ? t.colors.compoundBrandBackgroundHover
                                    : t.colors.compoundBrandBackground),
                            ground: t.colors.neutralBackground1,
                            edge:
                                look.sideColor ??
                                (live
                                    ? t.colors.neutralStroke1
                                    : t.colors.neutralForegroundDisabled),
                          ),
                        );
                  // The thumb grabs: a region over it, where the painter puts
                  // it.
                  Widget withThumb(Widget rail) {
                    final from = _thumbStart(
                      upright ? inner.height : inner.width,
                      p,
                    );
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        rail,
                        Positioned(
                          left: upright ? 0 : from,
                          right: upright ? 0 : null,
                          width: upright ? null : _thumb,
                          top: upright ? from : 0,
                          bottom: upright ? null : 0,
                          height: upright ? _thumb : null,
                          child: MouseRegion(cursor: _cursor(thumb: true)),
                        ),
                      ],
                    );
                  }

                  return RawDragEscape<double>(
                    value: widget.value,
                    onEscape: live
                        ? (before) => widget.onChanged!(_last = before)
                        : null,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: live
                          ? (d) {
                              setState(() => _down = true);
                              at(d.localPosition);
                            }
                          : null,
                      onTapUp: live ? (_) => _end() : null,
                      onTapCancel: live
                          ? () => setState(() => _down = false)
                          : null,
                      onHorizontalDragStart: live && !upright ? start : null,
                      onHorizontalDragUpdate: live && !upright
                          ? (d) => at(d.localPosition)
                          : null,
                      onHorizontalDragEnd: live && !upright
                          ? (_) => _end()
                          : null,
                      onVerticalDragStart: live && upright ? start : null,
                      onVerticalDragUpdate: live && upright
                          ? (d) => at(d.localPosition)
                          : null,
                      onVerticalDragEnd: live && upright ? (_) => _end() : null,
                      dragStartBehavior: DragStartBehavior.down,
                      // The rail stands in its whole target (the floor where an
                      // app raises it past the slider).
                      child: SizedBox(
                        width: face.width,
                        height: face.height,
                        child: room == null
                            ? withThumb(rail)
                            : Padding(padding: room, child: withThumb(rail)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Paints a slider that lies along the top of [size], turned to run up where
// [toward] is up.
void _paintToward(
  AxisDirection toward,
  Canvas canvas,
  Size size,
  void Function(Canvas canvas, Size size) paint,
) {
  if (toward != AxisDirection.up) return paint(canvas, size);
  canvas
    ..save()
    ..translate(0, size.height)
    ..rotate(-math.pi / 2);
  paint(canvas, size.flipped);
  canvas.restore();
}

class _SliderPainter extends CustomPainter {
  const _SliderPainter({
    required this.progress,
    required this.thumb,
    required this.inner,
    required this.rail,
    required this.marks,
    required this.toward,
    required this.railInk,
    required this.fill,
    required this.ground,
    required this.edge,
  });

  final double progress;
  final double thumb;
  final double inner;
  final double rail;
  final int marks;
  final AxisDirection toward;
  final Color railInk;
  final Color fill;
  final Color ground;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) =>
      _paintToward(toward, canvas, size, _paint);

  void _paint(Canvas canvas, Size size) {
    final rtl = toward == AxisDirection.left;
    // The rail spans the width less the thumb, centred; the thumb's
    // centre keeps its inner radius inside the rail's ends.
    final left = thumb / 2;
    final width = math.max(0.0, size.width - thumb);
    final cy = size.height / 2;
    final railRect = Rect.fromLTWH(left, cy - rail / 2, width, rail);
    // The rail's round ends.
    final r = Radius.circular(rail / 2);
    final at = progress * width;
    canvas.drawRRect(
      RRect.fromRectAndRadius(railRect, r),
      Paint()..color = railInk,
    );
    final filled = rtl
        ? Rect.fromLTRB(
            railRect.right - at,
            railRect.top,
            railRect.right,
            railRect.bottom,
          )
        : Rect.fromLTRB(
            railRect.left,
            railRect.top,
            railRect.left + at,
            railRect.bottom,
          );
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(railRect, r));
    canvas.drawRect(filled, Paint()..color = fill);
    // The steps: a 1 cut of the surface at each step's end.
    if (marks > 1) {
      final cut = Paint()..color = ground;
      for (var i = 1; i < marks; i++) {
        final x = railRect.left + width * i / marks;
        canvas.drawRect(Rect.fromLTWH(x - 1, railRect.top, 1, rail), cut);
      }
    }
    canvas.restore();
    final clamped = at.clamp(inner, math.max(inner, width - inner));
    final cx = rtl ? railRect.right - clamped : railRect.left + clamped;
    final centre = Offset(cx, cy);
    canvas.drawCircle(centre, thumb / 2, Paint()..color = ground);
    canvas.drawCircle(centre, thumb / 2 - thumb * 0.2, Paint()..color = fill);
    canvas.drawCircle(
      centre,
      thumb / 2 - thumb * 0.025,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = thumb * 0.05
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.progress != progress ||
      old.thumb != thumb ||
      old.rail != rail ||
      old.marks != marks ||
      old.toward != toward ||
      old.railInk != railInk ||
      old.fill != fill ||
      old.ground != ground ||
      old.edge != edge;
}

class _WinSliderPainter extends CustomPainter {
  const _WinSliderPainter({
    required this.progress,
    required this.thumb,
    required this.inner,
    required this.rail,
    required this.marks,
    required this.toward,
    required this.railInk,
    required this.fill,
    required this.cut,
    required this.outer,
    required this.edge,
    required this.lip,
    required this.lipBottom,
  });

  final double progress;
  final double thumb;
  final double inner;
  final double rail;
  final int marks;
  final AxisDirection toward;
  final Color railInk;
  final Color fill;
  final Color cut;
  final Color outer;
  final Color edge;
  final Color lip;
  final bool lipBottom;

  @override
  void paint(Canvas canvas, Size size) =>
      _paintToward(toward, canvas, size, _paint);

  void _paint(Canvas canvas, Size size) {
    final rtl = toward == AxisDirection.left;
    final left = thumb / 2;
    final width = math.max(0.0, size.width - thumb);
    final cy = size.height / 2;
    final railRect = Rect.fromLTWH(left, cy - rail / 2, width, rail);
    final r = Radius.circular(rail / 2);
    final at = progress * width;
    canvas.drawRRect(
      RRect.fromRectAndRadius(railRect, r),
      Paint()..color = railInk,
    );
    final filled = rtl
        ? Rect.fromLTRB(
            railRect.right - at,
            railRect.top,
            railRect.right,
            railRect.bottom,
          )
        : Rect.fromLTRB(
            railRect.left,
            railRect.top,
            railRect.left + at,
            railRect.bottom,
          );
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(railRect, r));
    canvas.drawRect(filled, Paint()..color = fill);
    if (marks > 1) {
      final paint = Paint()..color = cut;
      for (var i = 1; i < marks; i++) {
        final x = railRect.left + width * i / marks;
        canvas.drawRect(Rect.fromLTWH(x - 0.5, railRect.top, 1, rail), paint);
      }
    }
    canvas.restore();
    final cx = rtl ? railRect.right - at : railRect.left + at;
    final centre = Offset(cx, cy);
    final box = Rect.fromCircle(center: centre, radius: thumb / 2);
    final upright = toward == AxisDirection.up;
    canvas.drawCircle(centre, thumb / 2, Paint()..color = outer);
    final h = box.height;
    final a = math.min(1.0, 1 / h);
    final b = math.min(1.0, 3 / h);
    canvas.drawCircle(
      centre,
      thumb / 2 - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          // The light comes from the top of the screen.
          begin: upright ? Alignment.centerRight : Alignment.topCenter,
          end: upright ? Alignment.centerLeft : Alignment.bottomCenter,
          colors: lipBottom ? [edge, edge, lip, lip] : [lip, lip, edge, edge],
          stops: lipBottom ? [0, 1 - b, 1 - a, 1] : [0, a, b, 1],
        ).createShader(box),
    );
    canvas.drawCircle(centre, inner / 2, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_WinSliderPainter old) =>
      old.progress != progress ||
      old.thumb != thumb ||
      old.inner != inner ||
      old.rail != rail ||
      old.marks != marks ||
      old.toward != toward ||
      old.railInk != railInk ||
      old.fill != fill ||
      old.cut != cut ||
      old.outer != outer ||
      old.edge != edge ||
      old.lip != lip ||
      old.lipBottom != lipBottom;
}
