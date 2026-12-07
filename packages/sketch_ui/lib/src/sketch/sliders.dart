/// Sketch's slider: a pencil line with the part chosen drawn over it in
/// thick colour, a round inked thumb riding it.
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

String _plain(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

/// A slider: a pencil line from the least value to the most, the stretch
/// up to the value drawn over it in thick colour, a round inked thumb on it.
/// Focus after a key: the hatched patch round the thumb. The arrows step
/// it; with [divisions] it snaps, and the steps are marked on the line.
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

  /// Where the thumb is.
  final double value;

  /// Called as it moves; null turns the slider off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps the line has; smooth when null.
  final int? divisions;

  /// Its name, for a screen reader.
  final String? semanticLabel;

  /// The value as text, for a screen reader ("20 minutes").
  final String Function(double value)? valueText;

  /// Called as a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called as it ends.
  final ValueChanged<double>? onChangeEnd;

  /// The thumb's focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [SketchThemeData.sliderStyle]: [RawStyle.backgroundColor] the
  /// colour of the stretch chosen and the thumb, [RawStyle.sideColor] the line; for each thumb's
  /// state, its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]; round of its own), [RawStyle.shadows], its size
  /// ([RawStyle.fixedSize], [RawStyle.minimumSize], [RawStyle.maximumSize])
  /// and the overlay round it ([RawStyle.overlayColor]); the pointer over it
  /// ([RawStyle.mouseCursor], at the state: disabled, dragged; else a click
  /// over the track, a grab over the thumb, grabbing over both while it is
  /// dragged, as ui_core's `RawRangeSlider`). The spring the
  /// thumb follows a key on ([RawStyle.motion]).
  ///
  /// Reads only `fill`, `edge`, `overlay`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `mouseCursor`, `shadows` and
  /// `motion`.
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
        void drag(double dx) => widget.onChanged?.call(_at(dx, width, rtl));
        return MouseRegion(
          cursor: _cursor(
            sketchCursor([widget.style, theme.sliderStyle]),
            thumb: false,
          ),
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
                    widget.onChangeEnd?.call(widget.value);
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
                          semanticFormatterCallback: widget.valueText ?? _plain,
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
                                            states.contains(WidgetState.focused)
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

/// A range slider's two values, the lower first.
///
/// {@category Forms}
typedef SketchRangeValues = RawRangeValues;

/// A range slider: the pencil line, the stretch between its two values in
/// thick colour, a round inked thumb at each end. Each thumb is a slider of
/// its own to the keys and a screen reader ("Minimum", "Maximum" in the
/// app's text, or [startLabel] and [endLabel]); a press on the line moves
/// the nearer thumb.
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

  /// Called as a thumb moves; null turns it off.
  final ValueChanged<SketchRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps the line has; smooth when null.
  final int? divisions;

  /// The least space kept between the two values.
  final double minGap;

  /// The lower thumb's name for a screen reader.
  final String? startLabel;

  /// The upper thumb's name.
  final String? endLabel;

  /// A value as text, for a screen reader.
  final String Function(double value)? valueText;

  /// Called as a drag starts.
  final ValueChanged<RawRangeValues>? onChangeStart;

  /// Called as it ends.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// Overrides, over [SketchThemeData.sliderStyle]: [RawStyle.backgroundColor] the
  /// colour of the stretch and the thumbs, [RawStyle.sideColor] the line; for each thumb's
  /// state, its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]; round of its own), [RawStyle.shadows], its size
  /// ([RawStyle.fixedSize], [RawStyle.minimumSize], [RawStyle.maximumSize])
  /// and the overlay round it ([RawStyle.overlayColor]); the pointer over it
  /// ([RawStyle.mouseCursor]).
  ///
  /// Reads only `fill`, `edge`, `overlay`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `mouseCursor` and `shadows`.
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
      semanticFormatterCallback: valueText ?? _plain,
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
