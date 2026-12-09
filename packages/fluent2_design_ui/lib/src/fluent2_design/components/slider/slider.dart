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

/// A slider's size, Fluent's `size`: [medium] a 20 thumb on a 4 rail, 32
/// tall; [small] a 16 thumb on a 2 rail, 24 tall; either 48 tall under a
/// finger.
enum Fluent2SliderSize {
  /// The small size.
  small,

  /// The medium size.
  medium,
}

/// Fluent 2's Slider: a value between [min] and [max] along a rail (4,
/// its corners 8) in the accessible stroke, filled in the brand
/// (`compoundBrandBackground`) up to the thumb: a 20 disc of the surface
/// with its 1 `neutralStroke1` edge round a 12 brand disc (the brand
/// ring). With [step] the value snaps and the rail is cut at each step. A
/// drag or a tap on the rail moves it, as do the arrow keys (a step, or a
/// hundredth), Page Up and Down (a tenth), Home and End; [onChanged] gets
/// each value and [onChangeEnd] the one let go at. Read as a slider named
/// [semanticLabel] saying [valueLabel]'s words (the value by default). Null
/// [onChanged] draws it disabled.
///
/// ```dart
/// Fluent2Slider(semanticLabel: 'Volume', value: volume, onChanged: (v) => setState(() => volume = v))
/// ```
class Fluent2Slider extends StatefulWidget {
  /// A slider at [value] between [min] and [max].
  const Fluent2Slider({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.min = 0,
    this.max = 100,
    this.step,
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

  /// This slider's own look, slot by slot, over its component theme
  /// ([Fluent2ThemeData.sliderTheme]): the slots its doc names. `textStyle`
  /// doesn't apply: a slider draws no words.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `tapTargetSize`.
  final Fluent2Style? style;

  /// The value the thumb stands at.
  final double value;

  /// Called with the value as the thumb moves; null puts it out of use.
  final ValueChanged<double>? onChanged;

  /// Called with the value when the thumb is let go.
  final ValueChanged<double>? onChangeEnd;

  /// The spoken name.
  final String semanticLabel;

  /// The value at the track's start.
  final double min;

  /// The value at the track's end.
  final double max;

  /// The step it snaps to; null is continuous.
  final double? step;

  /// Fluent's `size`: the track's and thumb's size.
  final Fluent2SliderSize size;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// The spoken value; null says the number.
  final String Function(double value)? valueLabel;

  /// The cursor over the rail and the thumb; a [WidgetStateMouseCursor]
  /// resolves per state (disabled, dragged), as material_ui's `Slider`
  /// resolves its own. Null: a click over the rail, a grab over the
  /// thumb, grabbing over both while it is dragged and the basic arrow
  /// while it is off, as ui_core's `RawRangeSlider`.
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

  double get _thumb => widget.size == Fluent2SliderSize.small
      ? 16
      : fluent2OnWindows(context.fluent2Theme)
      ? Fluent2WinMetrics.sliderThumb
      : 20;

  double get _inner => widget.size == Fluent2SliderSize.small ? 5 : 6;

  // Where the painters put the thumb's box along a rail [width] wide at
  // [progress]: the rail spans the width less the thumb, and Fluent's thumb
  // (not WinUI's) keeps its inner radius inside the rail's ends.
  double _thumbLeft(double width, double progress) {
    final run = math.max(0.0, width - _thumb);
    var at = progress * run;
    if (!fluent2OnWindows(context.fluent2Theme)) {
      at = at.clamp(_inner, math.max(_inner, run - _inner));
    }
    return Directionality.of(context) == TextDirection.rtl ? run - at : at;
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
    final next = _snap(v);
    if (next != widget.value) widget.onChanged?.call(next);
  }

  void _at(Offset local, double width) {
    final rail = math.max(1.0, width - _thumb);
    var p = ((local.dx - _thumb / 2) / rail).clamp(0.0, 1.0);
    if (Directionality.of(context) == TextDirection.rtl) p = 1 - p;
    _set(widget.min + p * (widget.max - widget.min));
  }

  double get _nudge => widget.step ?? (widget.max - widget.min) / 100;

  String _say(double v) =>
      widget.valueLabel?.call(v) ??
      (v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1));

  void _end() {
    if (_down) setState(() => _down = false);
    widget.onChangeEnd?.call(widget.value);
  }

  /// WinUI's Slider (`Slider_themeresources.xaml`): the 4 track in
  /// `ControlStrongFillColorDefault` and its value in the accent, the 18
  /// thumb (`ControlSolidFillColorDefault` in `ControlElevationBorderBrush`)
  /// round its 12 accent dot, scaled 0.86 at rest (over 167 ms), 1.167 under
  /// the pointer and 0.71 pressed (250 ms), on
  /// `ControlFastOutSlowInKeySpline`; the steps cut in
  /// `ControlFillColorInputActive` (`SliderInlineTickBarFill`).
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
          rtl: Directionality.of(context) == TextDirection.rtl,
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
    final ownHeight = Fluent2Layout.controlExtent(context, small ? 24 : 32);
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
        child: Fluent2KeyFocus(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          enabled: live,
          keys: live ? keys : const {},
          radius: t.radiusMedium,
          ringInsets: EdgeInsets.symmetric(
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
                final face = fluent2IndicatorSize(
                  look,
                  Size(box.maxWidth.isFinite ? box.maxWidth : 240.0, ownHeight),
                );
                final width = face.width;
                final inner = room == null ? width : width - room.horizontal;
                void at(Offset local) => _at(
                  room == null ? local : local - Offset(room.left, 0),
                  inner,
                );
                final rail = fluent2OnWindows(t)
                    ? _winRail(context, t, look, p, marks, live)
                    : CustomPaint(
                        painter: _SliderPainter(
                          progress: p,
                          thumb: _thumb,
                          inner: _inner,
                          rail: small ? 2 : 4,
                          marks: marks,
                          rtl: Directionality.of(context) == TextDirection.rtl,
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
                Widget withThumb(Widget rail) => Stack(
                  fit: StackFit.expand,
                  children: [
                    rail,
                    Positioned(
                      left: _thumbLeft(inner, p),
                      width: _thumb,
                      top: 0,
                      bottom: 0,
                      child: MouseRegion(cursor: _cursor(thumb: true)),
                    ),
                  ],
                );
                return GestureDetector(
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
                  onHorizontalDragStart: live
                      ? (d) {
                          setState(() => _down = true);
                          at(d.localPosition);
                        }
                      : null,
                  onHorizontalDragUpdate: live
                      ? (d) => at(d.localPosition)
                      : null,
                  onHorizontalDragEnd: live ? (_) => _end() : null,
                  dragStartBehavior: DragStartBehavior.down,
                  // The rail stands in its whole target (the floor where an
                  // app raises it past the slider).
                  child: SizedBox(
                    width: width,
                    height: face.height,
                    child: room == null
                        ? withThumb(rail)
                        : Padding(padding: room, child: withThumb(rail)),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SliderPainter extends CustomPainter {
  const _SliderPainter({
    required this.progress,
    required this.thumb,
    required this.inner,
    required this.rail,
    required this.marks,
    required this.rtl,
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
  final bool rtl;
  final Color railInk;
  final Color fill;
  final Color ground;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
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
      old.rtl != rtl ||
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
    required this.rtl,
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
  final bool rtl;
  final Color railInk;
  final Color fill;
  final Color cut;
  final Color outer;
  final Color edge;
  final Color lip;
  final bool lipBottom;

  @override
  void paint(Canvas canvas, Size size) {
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
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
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
      old.rtl != rtl ||
      old.railInk != railInk ||
      old.fill != fill ||
      old.cut != cut ||
      old.outer != outer ||
      old.edge != edge ||
      old.lip != lip ||
      old.lipBottom != lipBottom;
}
