/// Sketch's sliders.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/spring.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'theme.dart';

/// Writes a value in the user's language, for a screen reader.
String Function(double value) _plain(BuildContext context) {
  final words = RawWidgetsLocalizations.of(context);
  return (v) =>
      words.formatDecimal(v, fractionDigits: v == v.roundToDouble() ? 0 : 1);
}

/// A slider to choose a value from [min] to [max]. The arrow keys move it too.
///
/// ```dart
/// SketchSlider(value: goal, min: 5, max: 60, divisions: 11, onChanged: (v) => setState(() => goal = v), semanticLabel: 'Daily goal')
/// ```
///
/// {@category Forms}
class SketchSlider extends StatefulWidget {
  /// A slider at [value].
  const SketchSlider({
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
  }) : assert(min < max, 'min is less than max');

  /// The value.
  final double value;

  /// Called as the value changes; null disables the slider.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// How many steps it has, each with a mark; null moves freely.
  final int? divisions;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Writes the value for a screen reader, such as "20 minutes"; null reads the number.
  final String Function(double value)? valueText;

  /// Called when a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [SketchThemeData.sliderStyle]. `backgroundColor` is for the knob and the line up to it,
  /// and `sideColor` for the rest of the line. The outline, `shadows`, the size and `overlayColor` are for the knob, in
  /// each state.
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `side`, `padding`, `textStyle`, `iconSize`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  State<SketchSlider> createState() => _SketchSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _SketchSliderState extends State<SketchSlider> {
  static const double _reach = 40;
  bool _dragging = false;
  // The last value of the drag, which can end before the app has shown it.
  late double _last = widget.value;

  // One cursor from the slider's state, as ui_core's RawRangeSlider: the
  // style's at the state; else the arrow while off, grabbing while dragged
  // (over the thumb and the track alike: a quick hand is past the thumb
  // before a frame brings it), a grab over the thumb, a click elsewhere.
  MouseCursor _cursor(MouseCursor? given, {required bool thumb}) {
    final enabled = widget.onChanged != null;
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
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.sliderStyle], const {});
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = widget.onChanged != null;
    final span = widget.max - widget.min;
    final fraction = ((widget.value - widget.min) / span).clamp(0.0, 1.0);
    final ink = enabled
        ? (layered.backgroundColor ?? c.accent)
        : c.disabledText;
    // Never under the 40 dp floor to a finger or a screen reader.
    final height = theme.controlHeight < 40 ? 40.0 : theme.controlHeight;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth.isFinite ? box.maxWidth : 240.0;
        void drag(double dx) =>
            widget.onChanged?.call(_last = _at(dx, width, rtl));
        return MouseRegion(
          cursor: _cursor(
            sketchCursor([widget.style, theme.sliderStyle]),
            thumb: false,
          ),
          child: RawDragEscape<double>(
            value: widget.value,
            onEscape: enabled
                ? (before) => widget.onChanged!(_last = before)
                : null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // The thumb's handle is the slider to a screen reader.
              excludeFromSemantics: true,
              dragStartBehavior: DragStartBehavior.down,
              onTapDown: enabled ? (d) => drag(d.localPosition.dx) : null,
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
                height: height,
                child: SketchSpringValue(
                  value: fraction,
                  spring: _dragging
                      ? SketchMotion.of(context).pressSpring
                      : sketchSpring(layered) ??
                            SketchMotion.of(context).stateSpring,
                  builder: (context, f, _) {
                    final x = _reach / 2 + (rtl ? 1 - f : f) * (width - _reach);
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _LinePainter(
                              fraction: f.clamp(0.0, 1.0),
                              line: enabled
                                  ? (layered.sideColor ?? c.pencil)
                                  : c.disabledLine,
                              ink: ink,
                              rtl: rtl,
                              inset: _reach / 2,
                              ticks:
                                  widget.divisions != null &&
                                      widget.divisions! <= 20
                                  ? widget.divisions!
                                  : 0,
                              seed: sketchSeed(widget.semanticLabel),
                              roughness: theme.effects.line,
                            ),
                          ),
                        ),
                        Positioned(
                          left: x - _reach / 2,
                          top: 0,
                          width: _reach,
                          height: height,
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
                            mouseCursor: _cursor(
                              sketchCursor([widget.style, theme.sliderStyle]),
                              thumb: true,
                            ),
                            semanticLabel: widget.semanticLabel,
                            semanticFormatterCallback:
                                widget.valueText ?? _plain(context),
                            focusNode: widget.focusNode,
                            autofocus: widget.autofocus,
                            minimumSize: Size(_reach, height),
                            builder: (context, states) {
                              final thumb = RawStyleOf([
                                widget.style,
                                theme.sliderStyle,
                              ], states);
                              final face = sketchControlSize(
                                thumb,
                                Size.square(
                                  SketchMetrics.of(context).sliderThumb,
                                ),
                              );
                              return Center(
                                child: SketchStateLayer(
                                  color: !enabled
                                      ? null
                                      : thumb.overlayColor?.resolve(states) ??
                                            (_dragging ||
                                                    states.contains(
                                                      WidgetState.pressed,
                                                    )
                                                ? c.pressOverlay
                                                : states.contains(
                                                    WidgetState.hovered,
                                                  )
                                                ? c.hoverOverlay
                                                : null),
                                  child: SizedBox.fromSize(
                                    size: face,
                                    child: SketchFrame(
                                      seed: sketchSeed(
                                        'thumb${widget.semanticLabel}',
                                      ),
                                      decoration: sketchOutline(
                                        theme,
                                        thumb,
                                        SketchDecoration(
                                          round: true,
                                          fill: enabled ? ink : c.disabledFill,
                                          edge: ink,
                                          focus:
                                              states.contains(
                                                WidgetState.focused,
                                              )
                                              ? c.onAccent
                                              : null,
                                          stroke: theme.stroke,
                                        ),
                                        corners: const RawCorners.all(
                                          RawCorner.full,
                                        ),
                                        size: face,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// The line, the stretch chosen drawn over the same line in thick ink, and
// the steps marked under it.
class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.fraction,
    this.from = 0,
    required this.line,
    required this.ink,
    required this.rtl,
    required this.inset,
    required this.ticks,
    required this.seed,
    required this.roughness,
  });

  final double fraction;
  final double from;
  final Color line;
  final Color ink;
  final bool rtl;
  final double inset;
  final int ticks;
  final int seed;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final start = Offset(rtl ? size.width - inset : inset, y);
    final end = Offset(rtl ? inset : size.width - inset, y);
    final path = Path();
    SketchPencil.stroke(
      path,
      SketchRandom(seed),
      start,
      end,
      1.6 * roughness,
      0,
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      path,
      pen
        ..color = line
        ..strokeWidth = 1.3,
    );
    if (ticks > 0) {
      final w = end.dx - start.dx;
      for (var i = 0; i <= ticks; i++) {
        final x = start.dx + w * i / ticks;
        final tick = Path();
        SketchPencil.stroke(
          tick,
          SketchRandom(seed + 0x7469 + i),
          Offset(x, y + 5),
          Offset(x, y + 9),
          0.5 * roughness,
          0,
        );
        canvas.drawPath(
          tick,
          pen
            ..color = line
            ..strokeWidth = 1,
        );
      }
    }
    if (fraction > from) {
      canvas.drawPath(
        from <= 0
            ? SketchPencil.drawn(path, fraction)
            : _part(path, from, fraction),
        pen
          ..color = ink
          ..strokeWidth = 3,
      );
    }
  }

  static Path _part(Path path, double a, double b) {
    final out = Path();
    for (final m in path.computeMetrics()) {
      out.addPath(m.extractPath(m.length * a, m.length * b), Offset.zero);
    }
    return out;
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.fraction != fraction ||
      old.from != from ||
      old.line != line ||
      old.ink != ink ||
      old.rtl != rtl ||
      old.inset != inset ||
      old.ticks != ticks ||
      old.seed != seed ||
      old.roughness != roughness;
}

/// The two values of a [SketchRangeSlider].
///
/// {@category Forms}
typedef SketchRangeValues = RawRangeValues;

/// A slider with two knobs, for a range. A press on the line moves the nearer knob, and the arrow keys move the one
/// with the focus.
///
/// ```dart
/// SketchRangeSlider(values: const RawRangeValues(20, 45), min: 5, max: 60, onChanged: setSpan)
/// ```
///
/// {@category Forms}
class SketchRangeSlider extends StatelessWidget {
  /// A range slider at [values].
  const SketchRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.startLabel,
    this.endLabel,
    this.valueText,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  }) : assert(min < max, 'min is less than max');

  /// The two values.
  final SketchRangeValues values;

  /// Called when a knob moves; null disables the slider.
  final ValueChanged<SketchRangeValues>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// How many steps it has; null moves freely.
  final int? divisions;

  /// The smallest distance between the two values.
  final double minGap;

  /// The name of the lower knob for a screen reader; null says "Minimum" in the user's language.
  final String? startLabel;

  /// The name of the upper knob for a screen reader; null says "Maximum" in the user's language.
  final String? endLabel;

  /// Writes a value for a screen reader; null reads the number.
  final String Function(double value)? valueText;

  /// Called with the values when a drag begins, not for a press or a key.
  final ValueChanged<RawRangeValues>? onChangeStart;

  /// Called with the values when a drag ends, not for a press or a key.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// The style; it overrides [SketchThemeData.sliderStyle]. `backgroundColor` is for the knobs and the line between
  /// them, and `sideColor` for the rest of the line. The outline, `shadows`, the size and `overlayColor` are for the
  /// knobs, in each state.
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `side`, `padding`, `textStyle`, `iconSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sliderStyle], const {});
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = onChanged != null;
    final ink = enabled
        ? (layered.backgroundColor ?? c.accent)
        : c.disabledText;
    final height = theme.controlHeight < 40 ? 40.0 : theme.controlHeight;
    return RawRangeSlider(
      values: values,
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      minGap: minGap,
      step: divisions == null ? (max - min) / 100 : null,
      startLabel: startLabel,
      endLabel: endLabel,
      semanticFormatterCallback: valueText ?? _plain(context),
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      thumbSize: Size(40, height),
      trackBuilder: (context, track) => SizedBox(
        height: 20,
        child: CustomPaint(
          painter: _LinePainter(
            fraction: track.end,
            from: track.start,
            line: enabled ? (layered.sideColor ?? c.pencil) : c.disabledLine,
            ink: ink,
            rtl: rtl,
            inset: 0,
            ticks: divisions != null && divisions! <= 20 ? divisions! : 0,
            seed: sketchSeed(startLabel ?? 'range'),
            roughness: theme.effects.line,
          ),
        ),
      ),
      thumbBuilder: (context, index, states) {
        final thumb = RawStyleOf([style, theme.sliderStyle], states);
        final face = sketchControlSize(
          thumb,
          Size.square(SketchMetrics.of(context).sliderThumb),
        );
        final shown = Center(
          child: SketchStateLayer(
            color: !enabled
                ? null
                : thumb.overlayColor?.resolve(states) ??
                      (states.contains(WidgetState.pressed)
                          ? c.pressOverlay
                          : states.contains(WidgetState.hovered)
                          ? c.hoverOverlay
                          : null),
            child: SizedBox.fromSize(
              size: face,
              child: SketchFrame(
                seed: sketchSeed('range-thumb$index'),
                decoration: sketchOutline(
                  theme,
                  thumb,
                  SketchDecoration(
                    round: true,
                    fill: enabled ? ink : c.disabledFill,
                    edge: ink,
                    focus: states.contains(WidgetState.focused)
                        ? c.onAccent
                        : null,
                    stroke: theme.stroke,
                  ),
                  corners: const RawCorners.all(RawCorner.full),
                  size: face,
                ),
              ),
            ),
          ),
        );
        final cursor = sketchCursor([style, theme.sliderStyle]);
        return cursor == null || !enabled
            ? shown
            : MouseRegion(cursor: cursor, child: shown);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', values.start))
      ..add(DoubleProperty('end', values.end))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}
