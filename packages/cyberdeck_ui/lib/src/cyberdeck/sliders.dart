/// Sliders and progress: [CyberdeckSlider], [CyberdeckRangeSlider], [CyberdeckProgressBar], [CyberdeckRating] and
/// [CyberdeckMeter].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

import 'cut.dart';
import 'hud_marks.dart';
import 'label.dart';
import 'theme.dart';
import 'touched.dart';

// The width a finger reaches the thumb by.
const double _reach = 40;

/// Writes a value for a screen reader, in the digits of the app's language.
String Function(double value) _plain(BuildContext context) {
  final words = RawWidgetsLocalizations.of(context);
  return (v) =>
      words.formatDecimal(v, fractionDigits: v == v.roundToDouble() ? 0 : 2);
}

/// A slider, for a value between two others, such as the volume.
///
/// ```dart
/// CyberdeckSlider(value: pace, min: 5, max: 60, divisions: 11, semanticLabel: 'Pages a day', onChanged: (v) => setState(() => pace = v))
/// ```
class CyberdeckSlider extends StatefulWidget {
  /// A slider with the value [value].
  const CyberdeckSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticLabel,
    this.valueText,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.label,
    this.mouseCursor,
  }) : assert(min < max, 'min is less than max');

  /// The value, from [min] to [max].
  final double value;

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps there are; null allows every value.
  final int? divisions;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value for a screen reader.
  final String Function(double value)? valueText;

  /// What is shown above the handle while it is dragged, as Material's `Slider.label`; null for nothing.
  ///
  /// ```dart
  /// CyberdeckSlider(value: goal, min: 1, max: 52, divisions: 51, label: Text('${goal.round()} books'), onChanged: (v) => setState(() => goal = v))
  /// ```
  final Widget? label;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [CyberdeckThemeData.sliderStyle]: `backgroundColor` is for the handle and the line up to it,
  /// `sideColor` or `side` for the rest of the line, and `textStyle` for the [label]. The height of `minimumSize` is
  /// that of a button by default. Doesn't use `foregroundColor` and `padding`.
  final CyberdeckStyle? style;

  /// The mouse pointer; a [WidgetStateMouseCursor] can change with the states. Null shows a hand that grabs over the
  /// handle.
  final MouseCursor? mouseCursor;

  @override
  State<CyberdeckSlider> createState() => _CyberdeckSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null));
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _CyberdeckSliderState extends State<CyberdeckSlider> {
  bool _dragging = false;
  // The last value of the drag, which can end before the app has shown it.
  late double _last = widget.value;
  FocusNode? _ownNode;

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
        if (enabled && _dragging) WidgetState.dragged,
      });
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_dragging) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  FocusNode get _node =>
      widget.focusNode ??
      (_ownNode ??= FocusNode(debugLabel: 'CyberdeckSlider'));

  @override
  void didUpdateWidget(CyberdeckSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode == null && widget.focusNode != null) {
      _ownNode?.dispose();
      _ownNode = null;
    }
  }

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  void _takeFocus() {
    if (widget.onChanged == null) return;
    final node = _node;
    if (node.canRequestFocus && !node.hasFocus) node.requestFocus();
  }

  double _snap(double v) {
    final d = widget.divisions;
    final clamped = v.clamp(widget.min, widget.max).toDouble();
    if (d == null) return clamped;
    final step = (widget.max - widget.min) / d;
    return widget.min + ((clamped - widget.min) / step).round() * step;
  }

  double _at(double dx, double width, bool rtl) {
    final usable = width - _reach;
    var f = usable <= 0 ? 0.0 : (dx - _reach / 2) / usable;
    f = f.clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    return _snap(widget.min + f * (widget.max - widget.min));
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final layered = RawStyleOf(
      [widget.style, theme.sliderStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final span = widget.max - widget.min;
    final fraction = ((widget.value - widget.min) / span).clamp(0.0, 1.0);
    final night = c.brightness == Brightness.dark;
    final bar = !enabled
        ? c.edge
        : layered.backgroundColor ?? (night ? c.fill : c.fillEdge);
    final trackLine = cyberdeckStateEdge(layered, enabled ? c.edge : c.rule);
    final sliderHeight = cyberdeckIndicatorSize(
      layered,
      Size(
        0,
        layered.minimumSize?.height ?? math.max(theme.controlHeight, 44.0),
      ),
    ).height;
    // The diamond unless the style gives a shape, a radius or corners.
    final thumbShape =
        layered.shape == null &&
            layered.borderRadius == null &&
            layered.corners == null
        ? null
        : cyberdeckCut(
            theme,
            RawCorner.small,
            corners: layered.corners,
            shape: layered.shape,
            borderRadius: layered.borderRadius,
          ).border;
    return cyberdeckTarget(
      layered,
      cyberdeckSized(
        layered,
        LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth.isFinite ? box.maxWidth : 240.0;
            void drag(double dx) =>
                widget.onChanged?.call(_last = _at(dx, width, rtl));
            final x =
                _reach / 2 + (rtl ? 1 - fraction : fraction) * (width - _reach);
            return MouseRegion(
              cursor: _cursor(thumb: false),
              child: RawDragEscape<double>(
                value: widget.value,
                onEscape: enabled
                    ? (before) => widget.onChanged!(_last = before)
                    : null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  dragStartBehavior: DragStartBehavior.down,
                  onTapDown: enabled
                      ? (d) {
                          _takeFocus();
                          drag(d.localPosition.dx);
                        }
                      : null,
                  onHorizontalDragStart: enabled
                      ? (d) {
                          setState(() => _dragging = true);
                          widget.onChangeStart?.call(widget.value);
                          drag(d.localPosition.dx);
                        }
                      : null,
                  onHorizontalDragUpdate: enabled
                      ? (d) => drag(d.localPosition.dx)
                      : null,
                  onHorizontalDragEnd: enabled
                      ? (_) {
                          setState(() => _dragging = false);
                          widget.onChangeEnd?.call(_last);
                        }
                      : null,
                  child: SizedBox(
                    width: width,
                    height: sliderHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: _reach / 2,
                          right: _reach / 2,
                          top: 0,
                          bottom: 0,
                          child: CustomPaint(
                            painter: _RulerPainter(
                              line: trackLine,
                              lineWidth: layered.side?.width ?? 2,
                              bar: bar,
                              fraction: fraction,
                              rtl: rtl,
                              showTicks: theme.effects.rulerTicks,
                            ),
                          ),
                        ),
                        Positioned(
                          left: x - _reach / 2,
                          top: 0,
                          width: _reach,
                          height: sliderHeight,
                          child: RawValueHandle(
                            value: widget.value
                                .clamp(widget.min, widget.max)
                                .toDouble(),
                            onChanged: widget.onChanged == null
                                ? null
                                : (v) => widget.onChanged!(_snap(v)),
                            min: widget.min,
                            max: widget.max,
                            divisions: widget.divisions,
                            step: widget.divisions == null ? span / 100 : null,
                            dragging: _dragging,
                            mouseCursor: _cursor(thumb: true),
                            semanticLabel: widget.semanticLabel,
                            semanticFormatterCallback:
                                widget.valueText ?? _plain(context),
                            focusNode: _node,
                            autofocus: widget.autofocus,
                            minimumSize: Size(_reach, sliderHeight),
                            builder: (context, states) {
                              final held =
                                  _dragging ||
                                  states.contains(WidgetState.pressed);
                              final thumb = Center(
                                child: _Thumb(
                                  states: states,
                                  held: held,
                                  color: bar,
                                  shape: thumbShape,
                                ),
                              );
                              final label = widget.label;
                              if (label == null || !held || !enabled) {
                                return thumb;
                              }
                              return Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  thumb,
                                  Positioned(
                                    bottom: sliderHeight / 2 + 18,
                                    child: _ValuePlate(
                                      label: label,
                                      color: bar,
                                      style: layered.textStyle,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// The value over a held thumb: a small cut plate of the fill ink.
class _ValuePlate extends StatelessWidget {
  const _ValuePlate({required this.label, required this.color, this.style});

  final Widget label;
  final Color color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: color,
          shape: cyberdeckBorder(theme, RawCorner.small),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CyberdeckSpacing.small,
            vertical: 3,
          ),
          child: cyberdeckText(
            context,
            label,
            maxLines: 1,
            softWrap: false,
            style: cyberdeckTextOf(
              theme.textTheme.mono.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: c.onFill,
              ),
              style,
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.states,
    required this.held,
    required this.color,
    this.shape,
  });

  final Set<WidgetState> states;
  final bool held;
  final Color color;

  // The style's outline; null draws the diamond.
  final OutlinedBorder? shape;

  static const double _size = 22;
  static const _border = RawCornerBorder(
    style: RawCornerStyle.bevel,
    borderRadius: BorderRadius.all(Radius.circular(_size / 2)),
  );
  // Four focus triangles at the 22x22 diamond box corners (legs 7.5):
  // diagonal gap from triangle hypotenuse to diamond edge = (11 - 7.5)/sqrt(2) = 2.48 px,
  // close to the radio's ~2.8 px clearance.
  static const _pipSpec = CyberdeckPipSpec(gap: Offset.zero, legs: 7.5);

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final hovered = states.contains(WidgetState.hovered);
    final disabled = states.contains(WidgetState.disabled);
    final outer = hovered && !held && !disabled
        ? cyberdeckMix(color, c.text, 0.16)
        : color;
    final duration = RawMotion.durationOf(CyberdeckMotion.of(context).state);
    final curve = RawMotion.curveOf(CyberdeckMotion.of(context).state);
    final own = shape;
    return CyberdeckPips(
      shown: states.contains(WidgetState.focused),
      color: c.focus,
      border: own ?? _border,
      spec: own == null ? _pipSpec : const CyberdeckPipSpec.cut(4),
      child: AnimatedScale(
        scale: held ? 24 / _size : 1,
        duration: duration,
        curve: curve,
        child: SizedBox.square(
          dimension: _size,
          child: own != null
              ? DecoratedBox(
                  decoration: ShapeDecoration(color: outer, shape: own),
                )
              : TweenAnimationBuilder<double>(
                  tween: Tween(end: held ? 1.0 : 0.0),
                  duration: duration,
                  curve: curve,
                  builder: (context, t, _) => CustomPaint(
                    painter: _DiamondThumbPainter(
                      outer: outer,
                      core: c.background,
                      solidProgress: t,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _DiamondThumbPainter extends CustomPainter {
  const _DiamondThumbPainter({
    required this.outer,
    required this.core,
    required this.solidProgress,
  });

  final Color outer;
  final Color core;
  final double solidProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    // Outer solid diamond frame
    paintCyberdeckDiamond(canvas, center, r, Paint()..color = outer);
    // Hollow center (6.5 px at rest) closes completely solid while dragged.
    final innerR = 6.5 * (1 - solidProgress);
    if (innerR > 0.25) {
      paintCyberdeckDiamond(canvas, center, innerR, Paint()..color = core);
    }
  }

  @override
  bool shouldRepaint(_DiamondThumbPainter old) =>
      old.outer != outer ||
      old.core != core ||
      old.solidProgress != solidProgress;
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter({
    required this.line,
    required this.lineWidth,
    required this.bar,
    required this.fraction,
    required this.rtl,
    this.showTicks = true,
  });

  final Color line;
  final double lineWidth;
  final Color bar;
  final double fraction;
  final bool rtl;
  final bool showTicks;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final linePaint = Paint()..color = line;
    final barPaint = Paint()..color = bar;
    // Base horizontal rail
    canvas.drawRect(
      Rect.fromLTWH(0, mid - lineWidth / 2, size.width, lineWidth),
      linePaint,
    );
    // Active filled bar
    final w = size.width * fraction;
    final activeStart = rtl ? size.width - w : 0.0;
    final activeEnd = rtl ? size.width : w;
    canvas.drawRect(Rect.fromLTWH(activeStart, mid - 2, w, 4), barPaint);
    if (!showTicks) return;
    // Calibrated vernier ruler ticks standing cleanly clear below the 22x22
    // diamond thumb's bottom focus pips (mid + 11).
    for (var i = 0; i <= 20; i++) {
      final x = (size.width - 1) * i / 20;
      final major = i % 5 == 0;
      final tickH = major ? 6.0 : 3.5;
      final tickW = major ? 1.5 : 1.0;
      final lit = x >= activeStart - 0.5 && x <= activeEnd + 0.5;
      canvas.drawRect(
        Rect.fromLTWH(x - (tickW - 1) / 2, mid + 12.5, tickW, tickH),
        lit ? barPaint : linePaint,
      );
    }
    // End-cap diamonds anchoring min and max
    final leftLit = rtl ? fraction >= 1 : fraction > 0;
    final rightLit = rtl ? fraction > 0 : fraction >= 1;
    paintCyberdeckDiamond(
      canvas,
      Offset(0, mid),
      3.2,
      leftLit ? barPaint : linePaint,
    );
    paintCyberdeckDiamond(
      canvas,
      Offset(size.width, mid),
      3.2,
      rightLit ? barPaint : linePaint,
    );
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old.line != line ||
      old.lineWidth != lineWidth ||
      old.bar != bar ||
      old.fraction != fraction ||
      old.rtl != rtl ||
      old.showTicks != showTicks;
}

/// How much of something is done, such as an upload.
///
/// ```dart
/// CyberdeckProgressBar(value: 0.62, semanticLabel: 'Read')
/// ```
class CyberdeckProgressBar extends StatelessWidget {
  /// A bar for [value], from 0 to 1.
  const CyberdeckProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.color,
    this.style,
  });

  /// How much is done, from 0 to 1.
  final double value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The colour of what is done; null takes that of the style.
  final Color? color;

  /// Its style, over [CyberdeckThemeData.progressStyle]: `backgroundColor` is for what is done, `sideColor` for the
  /// rest and `side` for the frame. Uses only `backgroundColor`, `sideColor`, `side`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final v = value.clamp(0.0, 1.0);
    final night = c.brightness == Brightness.dark;
    return RawProgressSemantics(
      semanticLabel: semanticLabel,
      value: v,
      child: cyberdeckSized(
        layered,
        SizedBox(
          height: cyberdeckIndicatorSize(
            layered,
            Size(
              0,
              layered.minimumSize?.height ??
                  CyberdeckMetrics.progressHeight + 8,
            ),
          ).height,
          width: double.infinity,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: v),
            duration: RawMotion.durationOf(
              CyberdeckMotion.of(context, own: layered.motion).travel,
            ),
            curve: RawMotion.curveOf(
              CyberdeckMotion.of(context, own: layered.motion).travel,
            ),
            builder: (context, t, _) => CustomPaint(
              painter: _SegmentsPainter(
                track: layered.sideColor ?? c.rule,
                frame: layered.side?.color ?? c.edge.withValues(alpha: 0.65),
                done:
                    color ??
                    layered.backgroundColor ??
                    (night ? c.fill : c.fillEdge),
                value: t,
                rtl: Directionality.of(context) == TextDirection.rtl,
                showTicks: theme.effects.rulerTicks,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentsPainter extends CustomPainter {
  const _SegmentsPainter({
    required this.track,
    required this.frame,
    required this.done,
    required this.value,
    required this.rtl,
    this.showTicks = true,
  });

  final Color track;
  final Color frame;
  final Color done;
  final double value;
  final bool rtl;
  final bool showTicks;

  @override
  void paint(Canvas canvas, Size size) {
    const barH = 9.0;
    final padX = showTicks ? 4.0 : 0.0;
    final topY = showTicks ? 0.0 : (size.height - barH) / 2;
    final usable = size.width - padX * 2;
    if (usable <= 8) return;
    final framePaint = Paint()..color = frame;
    if (showTicks) {
      // End-cap vertical brackets framing the gauge channel
      canvas
        ..drawRect(const Rect.fromLTWH(0, 0, 1.5, barH), framePaint)
        ..drawRect(Rect.fromLTWH(size.width - 1.5, 0, 1.5, barH), framePaint);
    }
    // Upright flat rectangular telemetry bars
    const segW = 6.0;
    const step = 8.0;
    final count = ((usable + 2) / step).floor();
    if (count <= 0) return;
    final lit = (count * value).round();
    final off = Paint()..color = track;
    final on = Paint()..color = done;
    for (var i = 0; i < count; i++) {
      final x = rtl ? size.width - padX - segW - i * step : padX + i * step;
      canvas.drawRect(Rect.fromLTWH(x, topY, segW, barH), i < lit ? on : off);
    }
    if (!showTicks) return;
    // Calibrated quarter-scale ruler ticks below the gauge
    const tickY = barH + 2.0;
    canvas.drawRect(
      Rect.fromLTWH(0, tickY, size.width, 1),
      Paint()..color = track,
    );
    for (var q = 0; q <= 4; q++) {
      final tx = (size.width - 1.5) * q / 4;
      canvas.drawRect(
        Rect.fromLTWH(tx, tickY, 1.5, q == 0 || q == 4 ? 4.5 : 3.5),
        framePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_SegmentsPainter old) =>
      old.track != track ||
      old.frame != frame ||
      old.done != done ||
      old.value != value ||
      old.rtl != rtl ||
      old.showTicks != showTicks;
}

/// A slider with two handles, for a range such as a price from and to.
///
/// ```dart
/// CyberdeckRangeSlider(values: const RawRangeValues(0.2, 0.8), onChanged: (_) {})
/// ```
class CyberdeckRangeSlider extends StatelessWidget {
  /// A slider with [values].
  const CyberdeckRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.startLabel,
    this.endLabel,
    this.valueText,
    this.style,
  });

  /// The start and the end of the range.
  final RawRangeValues values;

  /// Called with the new range; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps there are; null allows every value.
  final int? divisions;

  /// The name of the first handle for a screen reader.
  final String? startLabel;

  /// The name of the second handle for a screen reader.
  final String? endLabel;

  /// Writes a value for a screen reader, such as "$20"; null reads how far along the line it is.
  final String Function(double value)? valueText;

  /// Its style, over [CyberdeckThemeData.sliderStyle]: `backgroundColor` is for the handles and the line between them,
  /// `sideColor` or `side` for the rest of the line. The height of `minimumSize` is 44 by default. Uses only
  /// `backgroundColor`, `sideColor`, `side`, `minimumSize`, `maximumSize` and `fixedSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final layered = RawStyleOf(
      [style, theme.sliderStyle],
      {if (onChanged == null) WidgetState.disabled},
    );
    final activeInk = layered.backgroundColor ?? (night ? c.fill : c.fillEdge);
    return cyberdeckSized(
      layered,
      SizedBox(
        height: cyberdeckIndicatorSize(
          layered,
          Size(0, layered.minimumSize?.height ?? 44),
        ).height,
        child: RawRangeSlider(
          values: values,
          onChanged: onChanged,
          min: min,
          max: max,
          divisions: divisions,
          startLabel: startLabel,
          endLabel: endLabel,
          semanticFormatterCallback: valueText,
          trackBuilder: (context, track) => CustomPaint(
            painter: _RangeTrackPainter(
              start: track.start,
              end: track.end,
              active: track.enabled ? activeInk : c.edge,
              inactive: cyberdeckStateEdge(
                layered,
                track.enabled ? c.edge : c.rule,
              ),
              lineWidth: layered.side?.width ?? 2,
              rtl: rtl,
              showTicks: theme.effects.rulerTicks,
            ),
          ),
          thumbBuilder: (context, index, states) {
            final off = states.contains(WidgetState.disabled);
            final pressed = states.contains(WidgetState.pressed);
            final focused = states.contains(WidgetState.focused);
            return Center(
              child: CyberdeckPips(
                shown: focused,
                color: c.focus,
                border: const RawCornerBorder(
                  style: RawCornerStyle.bevel,
                  borderRadius: BorderRadius.all(Radius.circular(11)),
                ),
                spec: const CyberdeckPipSpec(gap: Offset.zero, legs: 7.5),
                child: CustomPaint(
                  size: const Size.square(22),
                  painter: _DiamondThumbPainter(
                    outer: off ? c.edge : activeInk,
                    core: off ? c.disabled : c.surface,
                    solidProgress: pressed ? 1.0 : 0.0,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RangeTrackPainter extends CustomPainter {
  const _RangeTrackPainter({
    required this.start,
    required this.end,
    required this.active,
    required this.inactive,
    required this.lineWidth,
    required this.rtl,
    required this.showTicks,
  });

  final double start;
  final double end;
  final Color active;
  final Color inactive;
  final double lineWidth;
  final bool rtl;
  final bool showTicks;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    const pad = _reach / 2;
    final usable = size.width - _reach;
    if (usable <= 0) return;
    canvas.drawRect(
      Rect.fromLTWH(pad, mid - lineWidth / 2, usable, lineWidth),
      Paint()..color = inactive,
    );
    final x0 = rtl ? pad + usable * (1 - end) : pad + usable * start;
    final x1 = rtl ? pad + usable * (1 - start) : pad + usable * end;
    canvas.drawRect(
      Rect.fromLTRB(x0, mid - 2, x1, mid + 2),
      Paint()..color = active,
    );
    if (!showTicks) return;
    final tickPaint = Paint()
      ..color = inactive.withValues(alpha: inactive.a * 0.7);
    for (var i = 0; i <= 20; i++) {
      final tx = pad + usable * (i / 20);
      final h = i % 5 == 0 ? 5.0 : 3.0;
      canvas.drawRect(Rect.fromLTWH(tx - 0.5, mid + 12.5, 1, h), tickPaint);
    }
  }

  @override
  bool shouldRepaint(_RangeTrackPainter old) =>
      old.start != start ||
      old.end != end ||
      old.active != active ||
      old.inactive != inactive ||
      old.lineWidth != lineWidth ||
      old.rtl != rtl ||
      old.showTicks != showTicks;
}

/// A rating, such as of a film, to give or to read.
///
/// ```dart
/// CyberdeckRating(value: 4, onChanged: (_) {})
/// ```
class CyberdeckRating extends StatelessWidget {
  /// A rating of [value] out of [itemCount].
  const CyberdeckRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.itemCount = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.semanticLabel,
    this.style,
  });

  /// The rating.
  final double value;

  /// Called with the new rating; null disables it.
  final ValueChanged<double>? onChanged;

  /// How many marks there are.
  final int itemCount;

  /// Whether a half is possible.
  final bool allowHalf;

  /// Whether it only shows a rating.
  final bool readOnly;

  /// The name for a screen reader; null takes [RawWidgetsLocalizations.ratingLabel], in the app's language.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.ratingStyle]: `backgroundColor` is for the marks that are given, `sideColor`
  /// or `side` for their outline, and `minimumSize` is the size of a mark, 24 by 24 by default. Uses only
  /// `backgroundColor`, `sideColor`, `side`, `minimumSize`, `maximumSize` and `fixedSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.ratingStyle], const {});
    final fillInk =
        layered.backgroundColor ??
        (c.brightness == Brightness.dark ? c.fill : c.fillEdge);
    final mark = cyberdeckIndicatorSize(
      layered,
      layered.minimumSize ?? const Size.square(24),
    );
    return RawRating(
      value: value,
      onChanged: onChanged,
      itemCount: itemCount,
      allowHalf: allowHalf,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      layoutBuilder: (context, items) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const SizedBox(width: CyberdeckSpacing.tight),
            item,
          ],
        ],
      ),
      itemBuilder: (context, details) {
        final focused = details.states.contains(WidgetState.focused);
        final own = layered.at(details.states);
        final border = cyberdeckBorder(theme, RawCorner.extraSmall);
        return RawTapTargetPadding(
          child: CyberdeckPips(
            shown: focused,
            color: c.focus,
            border: border,
            spec: const CyberdeckPipSpec.cut(4),
            child: SizedBox(
              width: mark.width,
              height: mark.height,
              child: CustomPaint(
                painter: _RatingDiamondPainter(
                  fill: details.fill,
                  fillColor: fillInk,
                  edgeColor: cyberdeckStateEdge(own, c.edge),
                  strokeWidth: own.side?.width ?? 1.5,
                  hasAppRim: own.side != null || own.sideColor != null,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RatingDiamondPainter extends CustomPainter {
  const _RatingDiamondPainter({
    required this.fill,
    required this.fillColor,
    required this.edgeColor,
    required this.strokeWidth,
    required this.hasAppRim,
  });

  final double fill;
  final Color fillColor;
  final Color edgeColor;
  final double strokeWidth;
  final bool hasAppRim;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy) - 2;
    final diamond = Path()
      ..moveTo(cx, cy - r)
      ..lineTo(cx + r, cy)
      ..lineTo(cx, cy + r)
      ..lineTo(cx - r, cy)
      ..close();
    if (fill > 0) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, size.width * fill, size.height));
      canvas.drawPath(diamond, Paint()..color = fillColor);
      canvas.restore();
    }
    canvas.drawPath(
      diamond,
      Paint()
        ..color = fill > 0 && !hasAppRim ? fillColor : edgeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(_RatingDiamondPainter old) =>
      old.fill != fill ||
      old.fillColor != fillColor ||
      old.edgeColor != edgeColor ||
      old.strokeWidth != strokeWidth ||
      old.hasAppRim != hasAppRim;
}

/// How much of something is used, such as a disk. With [CyberdeckMeter.parts] it shows what uses it.
///
/// It changes its colour at [warningAt] and at [dangerAt]. Where more is better, use a [CyberdeckProgressBar].
///
/// ```dart
/// const CyberdeckMeter(label: Text('Storage'), value: 0.72, valueText: '72%')
/// ```
class CyberdeckMeter extends StatelessWidget {
  /// A meter for [value], from 0 to 1.
  const CyberdeckMeter({
    super.key,
    required this.value,
    this.label,
    this.valueText,
    this.warningAt = 0.7,
    this.dangerAt = 0.9,
    this.style,
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A meter with a piece for each of [parts], and their names and values below it. Pointing at one, a tap or the arrow
  /// keys choose it.
  ///
  /// ```dart
  /// CyberdeckMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256)
  /// ```
  const CyberdeckMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required Widget this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueText,
    this.style,
  }) : value = 0,
       warningAt = 1,
       dangerAt = 1;

  /// What the meter is made of, for [CyberdeckMeter.parts].
  final List<RawMeterPart>? parts;

  /// The total. Null, or a smaller number than their sum, takes the sum of [parts].
  final double? total;

  /// The label of what is free, which can then be chosen too; null shows none.
  final String? freeLabel;

  /// Writes a value, for example with a unit; null writes only the number.
  final String Function(double value)? formatValue;

  /// Whether the names and values are shown below it.
  final bool legend;

  /// Called with the index of the chosen one in [parts]; the length of [parts] is for what is free, and null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// How much is used, from 0 to 1.
  final double value;

  /// The label above it. A [Text] is written in capitals.
  final Widget? label;

  /// The value as text; null is a percentage.
  final String? valueText;

  /// The value from which it has the colour [CyberdeckColors.warning].
  final double warningAt;

  /// The value from which it has the colour [CyberdeckColors.danger].
  final double dangerAt;

  /// Its style, over [CyberdeckThemeData.meterStyle] and [CyberdeckThemeData.progressStyle], as
  /// [CyberdeckProgressBar.style]. `foregroundColor` is for the label and `textStyle` for the value. Doesn't use
  /// `shape`, `borderRadius`, `corners` and `padding`. Also uses `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _whole(context) : _several(context, parts!);

  // The label, and the readout at the end of its line, or under it where the two
  // don't fit beside each other.
  Widget _head(BuildContext context, RawStyleOf layered, String? readout) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: CyberdeckSpacing.tight,
      children: [
        if (label case final words?)
          cyberdeckText(
            context,
            words,
            caps: true,
            inherit: false,
            style: cyberdeckLabelStyle(
              context,
              theme.textTheme.caption.copyWith(
                color: layered.foregroundColor ?? c.textMuted,
              ),
            ),
          ),
        if (readout != null)
          Text(
            readout,
            style: cyberdeckTextOf(
              theme.textTheme.mono.copyWith(
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
              layered.textStyle,
            ),
          ),
      ],
    );
  }

  Widget _several(BuildContext context, List<RawMeterPart> parts) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final own = style?.merge(theme.meterStyle) ?? theme.meterStyle;
    final layered = RawStyleOf([own], const {});
    return RawPartsMeter(
      parts: parts,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: cyberdeckSemanticLabelOf(label) ?? '',
      motion: CyberdeckMotion.of(context, own: layered.motion).state,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(context, layered, valueText),
          const SizedBox(height: CyberdeckSpacing.small),
          RawPartsMeterBar(
            child: SizedBox(
              height: cyberdeckIndicatorSize(
                layered,
                Size(0, layered.minimumSize?.height ?? 28),
              ).height,
              child: CustomPaint(
                painter: _PartsPainter(
                  parts: [
                    for (final (i, part) in details.parts.indexed)
                      (part.start, part.share, _inkOf(c, part, i), i),
                  ],
                  active: details.active,
                  track: layered.sideColor ?? c.rule,
                  frame: layered.side?.color ?? c.edge.withValues(alpha: .65),
                  direction: Directionality.of(context),
                  ticks: theme.effects.rulerTicks,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: CyberdeckSpacing.small),
            _PartsLegend(details: details, track: layered.sideColor ?? c.rule),
          ],
        ],
      ),
    );
  }

  Widget _whole(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final own = style?.merge(theme.meterStyle) ?? theme.meterStyle;
    final layered = RawStyleOf([own], const {});
    final v = value.clamp(0.0, 1.0);
    final ink = v >= dangerAt
        ? c.danger
        : v >= warningAt
        ? c.warning
        : (c.brightness == Brightness.dark ? c.fill : c.fillEdge);
    final readout =
        valueText ?? RawWidgetsLocalizations.of(context).formatPercent(v);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null || valueText != null) ...[
          _head(context, layered, readout),
          const SizedBox(height: CyberdeckSpacing.tight),
        ],
        CyberdeckProgressBar(
          value: v,
          color: ink,
          semanticLabel: switch (cyberdeckSemanticLabelOf(label)) {
            final words? => '$words: $readout',
            null => readout,
          },
          style: own,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(StringProperty('valueText', valueText, defaultValue: null))
      ..add(DoubleProperty('warningAt', warningAt, defaultValue: .7))
      ..add(DoubleProperty('dangerAt', dangerAt, defaultValue: .9))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      );
  }
}

// The colour of a meter's part: its own, or the chart's.
Color _inkOf(CyberdeckColors c, RawMeterPartDetails part, int i) =>
    part.color ?? cyberdeckSeriesInks(c, i + 1).last;

// Upright segments along [box] in [color], from the side a line starts at. From the
// sixth part on, where the colours come round again, they are cut in two, so that no
// two parts look alike.
void _paintSegments(
  Canvas canvas,
  Rect box,
  Color color,
  int index,
  TextDirection direction,
) {
  const wide = 6.0;
  const step = 8.0;
  final paint = Paint()..color = color;
  for (var x = 0.0; box.width - x >= 2; x += step) {
    final w = math.min(wide, box.width - x);
    final left = direction == TextDirection.rtl
        ? box.right - x - w
        : box.left + x;
    if (index >= 5) {
      final half = (box.height - 2) / 2;
      canvas
        ..drawRect(Rect.fromLTWH(left, box.top, w, half), paint)
        ..drawRect(Rect.fromLTWH(left, box.bottom - half, w, half), paint);
    } else {
      canvas.drawRect(Rect.fromLTWH(left, box.top, w, box.height), paint);
    }
  }
}

// A meter's parts as segments standing on the progress bar's ruler. With one picked
// the others drop.
class _PartsPainter extends CustomPainter {
  const _PartsPainter({
    required this.parts,
    required this.active,
    required this.track,
    required this.frame,
    required this.direction,
    required this.ticks,
  });

  final List<(double start, double share, Color color, int index)> parts;
  final int? active;
  final Color track;
  final Color frame;
  final TextDirection direction;
  final bool ticks;

  static const double _pad = 4;
  static const double _between = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final foot = ticks ? size.height - 6 : size.height;
    final room = size.width - 2 * _pad;
    if (room <= 8 || foot <= 0) return;
    Rect run(double from, double to, double height) =>
        direction == TextDirection.rtl
        ? Rect.fromLTRB(
            size.width - _pad - to,
            foot - height,
            size.width - _pad - from,
            foot,
          )
        : Rect.fromLTRB(_pad + from, foot - height, _pad + to, foot);
    final low = foot * .35;
    var from = 0.0;
    for (final (start, share, color, i) in parts) {
      if (share <= 0) continue;
      // The gap after a part is taken from it; the smallest keeps a segment.
      final to = math.min(
        math.max(from + 4, (start + share) * room - _between),
        room,
      );
      _paintSegments(
        canvas,
        run(from, to, active == null || active == i ? foot : low),
        color,
        i,
        direction,
      );
      from = to + _between;
    }
    if (from < room) {
      final free = active == parts.length;
      _paintSegments(
        canvas,
        run(from, room, free ? foot : low),
        free ? frame : track,
        0,
        direction,
      );
    }
    final line = Paint()..color = frame;
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, 1.5, foot), line)
      ..drawRect(Rect.fromLTWH(size.width - 1.5, 0, 1.5, foot), line);
    if (!ticks) return;
    canvas.drawRect(
      Rect.fromLTWH(0, foot + 1.5, size.width, 1),
      Paint()..color = track,
    );
    for (var q = 0; q <= 4; q++) {
      canvas.drawRect(
        Rect.fromLTWH(
          (size.width - 1.5) * q / 4,
          foot + 1.5,
          1.5,
          q == 0 || q == 4 ? 4.5 : 3.5,
        ),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_PartsPainter old) =>
      !listEquals(old.parts, parts) ||
      old.active != active ||
      old.track != track ||
      old.frame != frame ||
      old.direction != direction ||
      old.ticks != ticks;
}

// A meter's parts in words: two segments of each colour, its name and its amount.
class _PartsLegend extends StatelessWidget {
  const _PartsLegend({required this.details, required this.track});

  final RawPartsMeterDetails details;
  final Color track;

  @override
  Widget build(BuildContext context) {
    final all = [...details.parts, ?details.free];
    return LayoutBuilder(
      builder: (context, box) {
        // Two to a line where a name and its amount have the room.
        final two = box.maxWidth >= MediaQuery.textScalerOf(context).scale(380);
        final width = two
            ? (box.maxWidth - CyberdeckSpacing.regular) / 2
            : box.maxWidth;
        return Wrap(
          spacing: CyberdeckSpacing.regular,
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(width: width, child: _row(context, i, part)),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int i, RawMeterPartDetails part) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final free = i == details.parts.length;
    final active = details.active == i;
    final scaler = MediaQuery.textScalerOf(context);
    return RawPartsMeterItem(
      index: i,
      // The part picked is marked as a row under the pointer.
      child: ColoredBox(
        color: active
            ? cyberdeckTouchedFill(c, const {
                WidgetState.hovered,
              }, c.surface.withValues(alpha: 0))
            : c.surface.withValues(alpha: 0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: const EdgeInsets.all(CyberdeckSpacing.small),
            child: Row(
              spacing: CyberdeckSpacing.small,
              children: [
                CustomPaint(
                  size: Size(14, scaler.scale(14)),
                  painter: _SwatchPainter(
                    free ? track : _inkOf(c, part, i),
                    free ? 0 : i,
                    Directionality.of(context),
                  ),
                ),
                // The amount goes under its name where both have no room.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: CyberdeckSpacing.small,
                    children: [
                      Text(
                        part.label,
                        style: theme.textTheme.secondary.copyWith(
                          color: c.text,
                        ),
                      ),
                      Text(
                        part.valueText,
                        style: theme.textTheme.mono.copyWith(
                          color: active ? c.text : c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.color, this.index, this.direction);

  final Color color;
  final int index;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) =>
      _paintSegments(canvas, Offset.zero & size, color, index, direction);

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.color != color || old.index != index || old.direction != direction;
}
