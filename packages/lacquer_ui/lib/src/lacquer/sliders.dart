/// Lacquer's slider and progress bar: the slider a slim brass line with a
/// polished bar up to its stepped brass thumb; the progress bar a channel of
/// sunk lacquer strung with brass, a polished brass fill.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'paint.dart';
import 'spring_value.dart';
import 'states.dart';
import 'theme.dart';

/// A slider: a stepped brass thumb (a Deco lozenge, an ebony eye at its
/// heart) riding a slim brass line, a polished bar up to it. Drag the knob or tap the band; the arrows step it. Keyboard
/// focus inlays two ebony lines on the thumb's surface.
///
/// ```dart
/// LacquerSlider(value: size, min: 12, max: 24, divisions: 6, semanticLabel: 'Text size', onChanged: (v) => setState(() => size = v))
/// ```
class LacquerSlider extends StatefulWidget {
  /// A slider at [value].
  const LacquerSlider({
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
    this.style,
    this.mouseCursor,
  }) : assert(min < max);

  /// Where the knob is.
  final double value;

  /// Called as it moves; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps; smooth when null.
  final int? divisions;

  /// Its name, for a screen reader.
  final String? semanticLabel;

  /// The value as text, for a screen reader.
  final String Function(double value)? valueText;

  /// Called as a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called as it ends.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Overrides, over [LacquerThemeData.sliderStyle]: `fill` the polished
  /// bar up to the knob, `edge` the line still to go and its stops,
  /// `foreground` the turned knob's metal.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final LacquerStyle? style;

  /// The cursor over the track and the thumb; a [WidgetStateMouseCursor]
  /// resolves per state (disabled, dragged), as material_ui's `Slider`
  /// resolves its own. Null: a click over the track, a grab over the
  /// thumb, grabbing over both while it is dragged and the basic arrow
  /// while it is off, as ui_core's `RawRangeSlider`.
  final MouseCursor? mouseCursor;

  @override
  State<LacquerSlider> createState() => _LacquerSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value));
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _LacquerSliderState extends State<LacquerSlider> {
  bool _dragging = false;
  static const double _reach = 40;
  static const double _height = 44;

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
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final rtl = dir == TextDirection.rtl;
    final enabled = widget.onChanged != null;
    final layered = RawStyleOf(
      [widget.style, theme.sliderStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final paints = _SliderPaints.of(c, layered);
    final span = widget.max - widget.min;
    final fraction = ((widget.value - widget.min) / span).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, box) {
        // The track's box: the row's width (240 unbounded) by 44, or the
        // style's size.
        final size = lacquerSizeOf(
          layered,
          Size(box.maxWidth.isFinite ? box.maxWidth : 240.0, _height),
        );
        final width = size.width;
        void drag(double dx) => widget.onChanged?.call(_at(dx, width, rtl));
        return MouseRegion(
          cursor: _cursor(thumb: false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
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
              height: size.height,
              child: LacquerSpringValue(
                value: fraction,
                spring: _dragging
                    ? LacquerMotion.of(context).pressSpring
                    : LacquerMotion.of(context).toggleSpring,
                builder: (context, f, _) {
                  final x = _reach / 2 + (rtl ? 1 - f : f) * (width - _reach);
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _BandPainter(
                            colors: paints.bar,
                            line: paints.line,
                            f: f,
                            enabled: enabled,
                            rtl: rtl,
                            inset:
                                _reach / 2 -
                                LacquerTheme.of(context).metrics.knob / 2,
                            trim: LacquerTheme.of(context).trim,
                          ),
                        ),
                      ),
                      Positioned(
                        left: x - _reach / 2,
                        top: (size.height - _height) / 2,
                        width: _reach,
                        height: _height,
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
                          semanticFormatterCallback: widget.valueText,
                          focusNode: widget.focusNode,
                          minimumSize: const Size(_reach, _height),
                          builder: (context, states) => LacquerStateSprings(
                            states: states,
                            builder: (context, v, _) => CustomPaint(
                              painter: _KnobPainter(
                                colors: paints.knob,
                                v: v,
                                enabled: enabled,
                                direction: dir,
                                knob: LacquerTheme.of(context).metrics.knob,
                              ),
                            ),
                          ),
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

// A slider's colours under its style: the bar's, the line's and the knob's.
class _SliderPaints {
  const _SliderPaints(this.bar, this.line, this.knob);

  factory _SliderPaints.of(LacquerColors c, RawStyleOf layered) {
    final fill = layered.backgroundColor, knob = layered.foregroundColor;
    return _SliderPaints(
      fill == null ? c : c.copyWith(metal: fill),
      layered.sideColor ?? c.metal,
      knob == null ? c : c.copyWith(metal: knob),
    );
  }

  final LacquerColors bar;
  final Color line;
  final LacquerColors knob;
}

class _BandPainter extends CustomPainter {
  const _BandPainter({
    required this.line,
    required this.colors,
    required this.f,
    required this.enabled,
    required this.rtl,
    required this.inset,
    required this.trim,
  });

  final LacquerColors colors;
  final Color line;
  final double f;
  final bool enabled;
  final bool rtl;
  final double inset;
  final LacquerTrim trim;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final cy = size.height / 2;
    final left = inset, right = size.width - inset;
    final brass = enabled ? line : c.textDisabled;
    // The way still to go: one brass line, by day as by night.
    canvas.drawRect(
      Rect.fromLTRB(left, cy - 0.5, right, cy + 0.5),
      Paint()..color = brass,
    );
    // Its trim: a lozenge end-stop at each end; rich, beads strung along
    // the way at even steps from its middle.
    final pin = Paint()..color = brass;
    if (trim.pins) {
      for (final x in [left - 4, right + 4]) {
        canvas.drawPath(
          lacquerLozengePath(Offset(x, cy), const Size(5, 7)),
          pin,
        );
      }
    }
    if (trim.pins && trim.secondLine) {
      final mid = (left + right) / 2;
      for (var d = 0.0; mid + d < right - 4; d += 12) {
        canvas.drawCircle(Offset(mid + d, cy), 1.2, pin);
        if (d > 0) canvas.drawCircle(Offset(mid - d, cy), 1.2, pin);
      }
    }
    final w = (right - left) * f;
    if (w <= 0) return;
    // Brass up to the thumb: a polished bar three lines thick.
    final fill = rtl
        ? Rect.fromLTRB(right - w, cy - 1.5, right, cy + 1.5)
        : Rect.fromLTRB(left, cy - 1.5, left + w, cy + 1.5);
    if (enabled) {
      lacquerPaintBrass(canvas, Path()..addRect(fill), c);
    } else {
      canvas.drawRect(fill, Paint()..color = c.textDisabled);
    }
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.colors != colors ||
      old.line != line ||
      old.f != f ||
      old.enabled != enabled ||
      old.rtl != rtl ||
      old.trim != trim ||
      old.inset != inset;
}

class _KnobPainter extends CustomPainter {
  const _KnobPainter({
    required this.colors,
    required this.v,
    required this.enabled,
    required this.direction,
    required this.knob,
  });

  final LacquerColors colors;
  final LacquerStateValues v;
  final bool enabled;
  final TextDirection direction;

  /// The theme's [LacquerMetrics.knob].
  final double knob;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset(0, v.press));
    final r = knob / 2;
    lacquerPaintTurnedThumb(
      canvas,
      centre,
      r * (1 + 0.06 * v.hover),
      colors,
      off: enabled ? 0 : 1,
    );
    // Keyboard focus: the end lines inlaid in ebony on the knob's face,
    // either side of its pin, inside its turned rings.
    if (enabled) {
      lacquerPaintEndLines(
        canvas,
        Rect.fromCenter(center: centre, width: 9, height: 7),
        colors.ebony,
        v.focus,
        inset: 0,
        reach: 1,
      );
    }
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.colors != colors ||
      old.v.hover != v.hover ||
      old.v.press != v.press ||
      old.v.focus != v.focus ||
      old.enabled != enabled ||
      old.knob != knob ||
      old.direction != direction;
}

/// A range's two ends.
typedef LacquerRangeValues = RawRangeValues;

/// A range slider: two stepped brass thumbs on one slim brass line, a
/// polished bar between them. They never cross; a press on the band moves
/// the nearer. The arrows step the thumb the keys are on.
///
/// ```dart
/// LacquerRangeSlider(values: const LacquerRangeValues(120, 300), min: 0, max: 600, divisions: 12, onChanged: setPages)
/// ```
class LacquerRangeSlider extends StatelessWidget {
  /// A range slider over [values].
  const LacquerRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.onChangeStart,
    this.onChangeEnd,
    this.valueText,
    this.startLabel,
    this.endLabel,
    this.style,
  }) : assert(min < max);

  /// The range's two ends.
  final LacquerRangeValues values;

  /// Called with the new range as a thumb moves; null turns it off.
  final ValueChanged<LacquerRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps; smooth when null.
  final int? divisions;

  /// How near the two ends may come.
  final double minGap;

  /// Called as a drag starts.
  final ValueChanged<LacquerRangeValues>? onChangeStart;

  /// Called as it ends.
  final ValueChanged<LacquerRangeValues>? onChangeEnd;

  /// How a screen reader says each end; by default a whole percentage of
  /// the range.
  final String Function(double value)? valueText;

  /// The lower thumb's name to a screen reader; null: the text's own.
  final String? startLabel;

  /// The upper thumb's name to a screen reader.
  final String? endLabel;

  /// Overrides, over [LacquerThemeData.sliderStyle]: `fill` the polished
  /// bar between the thumbs, `edge` the line beside it and its stops,
  /// `foreground` the turned thumbs' metal.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final layered = RawStyleOf(
      [style, theme.sliderStyle],
      {if (onChanged == null) WidgetState.disabled},
    );
    final paints = _SliderPaints.of(theme.colors, layered);
    final dir = Directionality.of(context);
    return lacquerSized(
      layered,
      RawRangeSlider(
        values: values,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        minGap: minGap,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        semanticFormatterCallback: valueText,
        startLabel: startLabel,
        endLabel: endLabel,
        // A thumb's reach, as the single slider's: the thumbs stop with their
        // edges on the column's, so a range lines up with the fields above.
        thumbSize: const Size(40, 44),
        trackBuilder: (context, track) => SizedBox(
          height: 44,
          child: CustomPaint(
            painter: _RangeBandPainter(
              colors: paints.bar,
              line: paints.line,
              start: track.start,
              end: track.end,
              enabled: track.enabled,
              rtl: dir == TextDirection.rtl,
              trim: theme.trim,
            ),
          ),
        ),
        thumbBuilder: (context, index, states) => LacquerStateSprings(
          states: states,
          builder: (context, v, _) => CustomPaint(
            painter: _KnobPainter(
              colors: paints.knob,
              v: v,
              enabled: onChanged != null,
              direction: dir,
              knob: LacquerTheme.of(context).metrics.knob,
            ),
          ),
        ),
      ),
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

class _RangeBandPainter extends CustomPainter {
  const _RangeBandPainter({
    required this.line,
    required this.colors,
    required this.start,
    required this.end,
    required this.enabled,
    required this.rtl,
    required this.trim,
  });

  final LacquerColors colors;
  final Color line;
  final double start;
  final double end;
  final bool enabled;
  final bool rtl;
  final LacquerTrim trim;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final cy = size.height / 2;
    final brass = enabled ? line : c.textDisabled;
    canvas.drawRect(
      Rect.fromLTRB(0, cy - 0.5, size.width, cy + 0.5),
      Paint()..color = brass,
    );
    if (trim.pins) {
      final pin = Paint()..color = brass;
      for (final x in [-4.0, size.width + 4]) {
        canvas.drawPath(
          lacquerLozengePath(Offset(x, cy), const Size(5, 7)),
          pin,
        );
      }
    }
    double x(double f) => (rtl ? 1 - f : f) * size.width;
    final a = x(start), b = x(end);
    final bar = Rect.fromLTRB(a < b ? a : b, cy - 1.5, a < b ? b : a, cy + 1.5);
    if (bar.width <= 0) return;
    if (enabled) {
      lacquerPaintBrass(canvas, Path()..addRect(bar), c);
    } else {
      canvas.drawRect(bar, Paint()..color = c.textDisabled);
    }
  }

  @override
  bool shouldRepaint(_RangeBandPainter old) =>
      old.colors != colors ||
      old.line != line ||
      old.start != start ||
      old.end != end ||
      old.enabled != enabled ||
      old.rtl != rtl ||
      old.trim != trim;
}

/// A progress bar: a channel of sunk lacquer strung with brass along both
/// edges, a polished brass bar growing along it. With no [value] a short bar travels it.
///
/// ```dart
/// const LacquerProgressBar(value: 0.62, semanticLabel: 'Page 188 of 304')
/// ```
class LacquerProgressBar extends StatefulWidget {
  /// A progress bar at [value] (0 to 1); null: it waits.
  const LacquerProgressBar({
    super.key,
    this.value,
    this.semanticLabel,
    this.style,
  });

  /// How far along, 0 to 1; null while unknown.
  final double? value;

  /// What it measures, for a screen reader.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.progressStyle]: `fill` the polished
  /// bar, `edge` the strings along the channel and its caps.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final LacquerStyle? style;

  /// Its height.
  static const double height = 9;

  @override
  State<LacquerProgressBar> createState() => _LacquerProgressBarState();
}

class _LacquerProgressBarState extends State<LacquerProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wait = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.value == null) _wait.repeat();
  }

  @override
  void didUpdateWidget(LacquerProgressBar old) {
    super.didUpdateWidget(old);
    if (widget.value == null && !_wait.isAnimating) _wait.repeat();
    if (widget.value != null && _wait.isAnimating) _wait.stop();
  }

  @override
  void dispose() {
    _wait.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final value = widget.value;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([widget.style, theme.progressStyle], const {});
    final paints = _SliderPaints.of(theme.colors, layered);
    // The channel: the row's width by its height, or the style's size.
    final box = lacquerSizeOf(
      layered,
      const Size(double.infinity, LacquerProgressBar.height),
    );
    return Semantics(
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: SizedBox(
        height: box.height,
        width: box.width,
        child: value == null
            ? AnimatedBuilder(
                animation: _wait,
                builder: (context, _) => CustomPaint(
                  painter: _ChannelBar(
                    paints.bar,
                    _wait.value,
                    dir,
                    theme.trim,
                    line: paints.line,
                    travelling: true,
                  ),
                ),
              )
            : LacquerSpringValue(
                value: value.clamp(0.0, 1.0),
                spring: LacquerMotion.of(context).panelSpring,
                builder: (context, f, _) => CustomPaint(
                  painter: _ChannelBar(
                    paints.bar,
                    f,
                    dir,
                    theme.trim,
                    line: paints.line,
                  ),
                ),
              ),
      ),
    );
  }
}

class _ChannelBar extends CustomPainter {
  const _ChannelBar(
    this.colors,
    this.f,
    this.direction,
    this.trim, {
    required this.line,
    this.travelling = false,
  });

  final LacquerColors colors;
  final double f;
  final TextDirection direction;
  final LacquerTrim trim;
  final Color line;
  final bool travelling;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = c.sunk);
    // Brass stringing along both edges of the channel.
    final string = Paint()..color = line;
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, size.width, 1), string)
      ..drawRect(Rect.fromLTWH(0, size.height - 1, size.width, 1), string);
    final ltr = direction == TextDirection.ltr;
    Rect bar;
    if (travelling) {
      final w = size.width * 0.28;
      final x = -w + (size.width + w) * f;
      bar = Rect.fromLTWH(
        ltr ? x : size.width - x - w,
        0,
        w,
        size.height,
      ).intersect(rect);
    } else {
      final w = size.width * f;
      bar = ltr
          ? Rect.fromLTWH(0, 0, w, size.height)
          : Rect.fromLTWH(size.width - w, 0, w, size.height);
    }
    if (bar.width > 0) {
      lacquerPaintBrass(
        canvas,
        Path()
          ..addRRect(RRect.fromRectAndRadius(bar, const Radius.circular(1))),
        c,
      );
    }
    // Its trim: brass caps closing the channel at both ends; rich, a second
    // cap three in.
    final caps = [
      if (trim.ticks) ...[0.0, size.width - 1],
    ];
    if (trim.ticks && trim.secondLine) caps.addAll([3, size.width - 4]);
    for (final x in caps) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 1, size.height), string);
    }
  }

  @override
  bool shouldRepaint(_ChannelBar old) =>
      old.colors != colors ||
      old.line != line ||
      old.f != f ||
      old.direction != direction ||
      old.trim != trim ||
      old.travelling != travelling;
}
