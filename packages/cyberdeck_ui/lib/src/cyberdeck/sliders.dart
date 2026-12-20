/// Cyberdeck's sliders and meters: [CyberdeckSlider], a tick ruler with a
/// bar for a thumb, and [CyberdeckProgressBar], a run of segments that fill
/// with the fill text colour.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'label.dart';
import 'theme.dart';

// The width a finger reaches the thumb by.
const double _reach = 40;

String _plain(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

/// A slider: a ruler, its centre line ticked every tenth, filled from its
/// start to the value with a 4 px bar of the fill text colour, the value held by a
/// 10 by 26 bar. Drag it, tap the ruler, or use the arrows once it has the
/// focus, which fills the thumb's corners with pips. Reads
/// [CyberdeckThemeData.sliderStyle] (`fill` for the bar and the thumb,
/// `edge` for the ruler).
///
/// ```dart
/// CyberdeckSlider(value: pace, min: 5, max: 60, divisions: 11, semanticLabel: 'Pages a day', onChanged: (v) => setState(() => pace = v))
/// ```
class CyberdeckSlider extends StatefulWidget {
  /// A slider at [value].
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

  /// Where the thumb is.
  final double value;

  /// Called as it moves; null turns the slider off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps it moves in; null for any value.
  final int? divisions;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// The value as a screen reader says it.
  final String Function(double value)? valueText;

  /// The value as it shows over the thumb while the thumb is held (dragged
  /// or pressed), as Material's `Slider.label`: a plate of the fill text colour,
  /// any widget, set in the read-out surface. Null shows none. A screen reader
  /// hears [valueText] instead.
  ///
  /// ```dart
  /// CyberdeckSlider(value: goal, min: 1, max: 52, divisions: 51, label: Text('${goal.round()} books'), onChanged: (v) => setState(() => goal = v))
  /// ```
  final Widget? label;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [CyberdeckThemeData.sliderStyle]: `fill` for the
  /// run and the thumb, `edge` or `side` for the track, `minimumSize`
  /// height (the control height, 44 at least, by default), `textStyle` for
  /// the value plate.
  ///
  /// `padding` doesn't apply: the track runs half the thumb's reach in from
  /// each end, so the thumb meets both.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

  /// The cursor over the track and the thumb; a [WidgetStateMouseCursor]
  /// resolves per state (disabled, dragged), as material_ui's `Slider`
  /// resolves its own. Null: a click over the track, a grab over the
  /// thumb, grabbing over both while it is dragged and the basic arrow
  /// while it is off, as ui_core's `RawRangeSlider`.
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
            void drag(double dx) => widget.onChanged?.call(_at(dx, width, rtl));
            final x =
                _reach / 2 + (rtl ? 1 - fraction : fraction) * (width - _reach);
            return MouseRegion(
              cursor: _cursor(thumb: false),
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
                        widget.onChangeEnd?.call(widget.value);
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
                          semanticFormatterCallback: widget.valueText ?? _plain,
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

/// A progress bar: a run of 6 px segments 2 px apart, 8 high, the done part
/// in the fill text colour. A screen reader hears it as a percentage. Reads
/// [CyberdeckThemeData.progressStyle] (`fill` for the done segments,
/// `edge` for the rest).
///
/// ```dart
/// CyberdeckProgressBar(value: 0.62, semanticLabel: 'Read')
/// ```
class CyberdeckProgressBar extends StatelessWidget {
  /// A bar [value] done, from 0 to 1.
  const CyberdeckProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.color,
    this.style,
  });

  /// How much is done, from 0 to 1.
  final double value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// The done segments' text colour, in place of the fill text colour (a status's).
  final Color? color;

  /// Overrides, over [CyberdeckThemeData.progressStyle]: `fill` for the
  /// done segments, `edge` for the rest, `side` for the frame,
  /// `minimumSize` height.
  ///
  /// Reads only `fill`, `edge`, `side`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final v = value.clamp(0.0, 1.0);
    final night = c.brightness == Brightness.dark;
    return Semantics(
      label: semanticLabel,
      value: '${(v * 100).round()}%',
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

/// A two-thumb range slider built on ui_core's [RawRangeSlider] with twin
/// hollow-to-solid diamond thumbs on Cyberdeck's tick ruler. Reads
/// [CyberdeckThemeData.sliderStyle].
///
/// ```dart
/// CyberdeckRangeSlider(values: const RawRangeValues(0.2, 0.8), onChanged: (_) {})
/// ```
class CyberdeckRangeSlider extends StatelessWidget {
  /// A range slider holding [values].
  const CyberdeckRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.startLabel,
    this.endLabel,
    this.style,
  });

  /// Current start and end values.
  final RawRangeValues values;

  /// Called as either thumb moves; null disables the range slider.
  final ValueChanged<RawRangeValues>? onChanged;

  /// Minimum bound.
  final double min;

  /// Maximum bound.
  final double max;

  /// Optional discrete step count.
  final int? divisions;

  /// Semantic label for the start thumb.
  final String? startLabel;

  /// Semantic label for the end thumb.
  final String? endLabel;

  /// Overrides, over [CyberdeckThemeData.sliderStyle]: `fill` for the
  /// run and the thumbs, `edge` or `side` for the track, `minimumSize`
  /// height (44 by default).
  ///
  /// Reads only `fill`, `edge`, `side`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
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

/// A 4-point chamfered diamond rating control built on ui_core's [RawRating].
///
/// ```dart
/// CyberdeckRating(value: 4, onChanged: (_) {})
/// ```
class CyberdeckRating extends StatelessWidget {
  /// A rating control showing [value] out of [itemCount].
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

  /// Current rating value.
  final double value;

  /// Called when the rating changes; null disables interaction.
  final ValueChanged<double>? onChanged;

  /// Total number of diamond marks.
  final int itemCount;

  /// Whether half-step ratings are allowed.
  final bool allowHalf;

  /// Whether the control is display-only.
  final bool readOnly;

  /// What a screen reader calls the rating.
  ///
  /// Null: the reader's word for it ([RawWidgetsLocalizations.ratingLabel]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.ratingStyle]: `fill` for the
  /// marks given, `edge` or `side` for their outline, `minimumSize` for a
  /// mark (24 square by default).
  ///
  /// Reads only `fill`, `edge`, `side`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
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

/// A segmented threshold gauge / meter with mono numeric readout and optional
/// warning/danger thresholds. Reads [CyberdeckThemeData.progressStyle].
///
/// It reads "more is worse", as storage does: the gauge turns to the warning
/// text colour at [warningAt] (0.7) and the danger text colour at [dangerAt] (0.9). For a goal
/// where more is better use [CyberdeckProgressBar], or keep the meter in the
/// fill text colour with thresholds past 1 (`warningAt: 2, dangerAt: 2`).
///
/// ```dart
/// const CyberdeckMeter(label: Text('Storage'), value: 0.72, valueText: '72%')
/// ```
class CyberdeckMeter extends StatelessWidget {
  /// A meter measuring normalized [value] (`0` to `1`).
  const CyberdeckMeter({
    super.key,
    required this.value,
    this.label,
    this.valueText,
    this.warningAt = 0.7,
    this.dangerAt = 0.9,
    this.style,
  });

  /// Current meter level from 0 to 1.
  final double value;

  /// Optional label above the bar: a [Text] is set in condensed capitals;
  /// any other widget is laid out as given.
  final Widget? label;

  /// Optional right-aligned mono readout; defaults to percentage.
  final String? valueText;

  /// Threshold above which the gauge turns to [CyberdeckColors.warning].
  final double warningAt;

  /// Threshold above which the gauge turns to [CyberdeckColors.danger].
  final double dangerAt;

  /// Overrides, over [CyberdeckThemeData.meterStyle] and
  /// [CyberdeckThemeData.progressStyle]: the bar's slots as
  /// [CyberdeckProgressBar.style], `foreground` for the label, `textStyle`
  /// for the read-out.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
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
    final readout = valueText ?? '${(v * 100).round()}%';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null || valueText != null) ...[
          // The readout stands at the end of the label's line, or under it
          // where the two don't fit beside each other.
          Wrap(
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
          ),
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
}
