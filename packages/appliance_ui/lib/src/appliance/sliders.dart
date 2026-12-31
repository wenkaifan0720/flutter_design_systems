/// Controls to set an amount: [ApplianceSlider], [ApplianceRangeSlider],
/// [ApplianceKnob] and [ApplianceRating].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'finish.dart';
import 'material.dart';
import 'shared/backlight.dart';
import 'shared/control_light.dart';
import 'shared/slot.dart';
import 'shared/spring_value.dart';
import 'theme.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawRangeValues;

/// The width that a finger can press at the knob of a slider.
double _capReachOf(BuildContext context) =>
    RawTapTargets.of(context).touch.width;

/// The size of the knob of a slider.
const Size _capSize = Size(20, 30);

/// Draws the slot of a slider, with a light up to the value.
class _SlotPainter extends CustomPainter {
  _SlotPainter({
    required this.colors,
    required this.start,
    required this.end,
    required this.enabled,
    required this.rtl,
    this.ticks = 0,
  });

  final ApplianceColors colors;
  final double start;
  final double end;
  final bool enabled;
  final bool rtl;
  final int ticks;

  @override
  void paint(Canvas canvas, Size size) {
    const h = 6.0;
    final y = size.height / 2;
    final slot = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, y - h / 2, size.width, h),
      const Radius.circular(h / 2),
    );
    canvas
      ..drawRRect(
        slot.shift(const Offset(0, 1)),
        Paint()..color = colors.seamLight,
      )
      ..drawRRect(slot, Paint()..color = colors.slot);
    // The rounded end of the two-pixel light sits two pixels into the
    // six-pixel slot, just as it does along the top and bottom.
    final endRadius = math.min(h / 2, size.width / 2);
    double at(double f) => ((rtl ? 1 - f : f) * size.width).clamp(
      endRadius,
      size.width - endRadius,
    );
    final a = at(start);
    final b = at(end);
    canvas.drawLine(
      Offset(math.min(a, b), y),
      Offset(math.max(a, b), y),
      Paint()
        ..color = enabled ? colors.signal : colors.textDisabled
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    if (ticks > 0) {
      final tick = Paint()
        ..color = enabled ? colors.textMuted : colors.textDisabled
        ..strokeWidth = 1;
      for (var i = 0; i <= ticks; i++) {
        final x = size.width * i / ticks;
        canvas.drawLine(Offset(x, y + 9), Offset(x, y + 13), tick);
      }
    }
  }

  @override
  bool shouldRepaint(_SlotPainter old) =>
      old.colors != colors ||
      old.start != start ||
      old.end != end ||
      old.enabled != enabled ||
      old.rtl != rtl ||
      old.ticks != ticks;
}

/// The knob of a slider.
class _Cap extends StatelessWidget {
  const _Cap({
    required this.enabled,
    required this.focused,
    required this.held,
    this.hovered = false,
    this.style,
  });

  final bool enabled;
  final bool focused;
  final bool held;
  final bool hovered;
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style, theme.sliderStyle],
      {
        if (!enabled) WidgetState.disabled,
        if (focused) WidgetState.focused,
        if (hovered) WidgetState.hovered,
        if (held) WidgetState.pressed,
      },
    );
    final face = layered.on(
      ApplianceSurfaceDecoration.key(
        c,
        radius: ApplianceSpacing.tight,
      ).copyWith(
        lift: !enabled ? 0.35 : (held ? 0.6 : 1),
        foreground: enabled
            ? Color.lerp(c.text, c.signal, focused ? 0.85 : 0)
            : c.textDisabled,
        // The cap the keys are on lights its rim, as a key's does: its
        // index line alone is too thin a light to find.
        focus: c.focus.withValues(
          alpha: enabled && focused
              ? applianceControlLight(const {WidgetState.focused})
              : 0,
        ),
      ),
      colors: c,
    );
    // The cap's moulded size and form, unless an app gives its own.
    return SizedBox.fromSize(
      size: layered.sizeOf(_capSize),
      child: AnimatedApplianceSurface(
        decoration: face,
        child: Center(
          child: Container(width: 2, height: 14, color: face.foreground),
        ),
      ),
    );
  }
}

/// A value for a screen reader, in the user's digits.
String Function(double value) _plain(BuildContext context) {
  final words = RawWidgetsLocalizations.of(context);
  return (v) =>
      words.formatDecimal(v, fractionDigits: v == v.roundToDouble() ? 0 : 1);
}

/// A slider. With [divisions] it has steps, with lines below. The arrow keys
/// move it by a step or a hundredth of the way, and Home and End to its ends.
///
/// It doesn't show its value: for that, put it in an [ApplianceField] with the
/// value as its `helperText`, and give a screen reader the same with
/// [semanticFormatterCallback].
///
/// ```dart
/// ApplianceSlider(value: 0.4, onChanged: (v) {}, semanticLabel: 'Volume')
/// ```
class ApplianceSlider extends StatefulWidget {
  /// A slider from [min] to [max], at [value].
  const ApplianceSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.mouseCursor,
  }) : assert(min < max, 'min is less than max');

  /// The value.
  final double value;

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps; null has none.
  final int? divisions;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Writes the value for a screen reader, as "40%"; null reads the number.
  final String Function(double value)? semanticFormatterCallback;

  /// Called when the user begins to drag.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user ends to drag.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The style of the knob, over [ApplianceThemeData.sliderStyle].
  ///
  /// Doesn't use `padding` and `textStyle`.
  final ApplianceStyle? style;

  /// The mouse cursor, which can differ by state with a
  /// [WidgetStateMouseCursor]. Null uses a hand that grabs over the knob, and a
  /// pointing hand over the slot.
  final MouseCursor? mouseCursor;

  @override
  State<ApplianceSlider> createState() => _ApplianceSliderState();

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
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _ApplianceSliderState extends State<ApplianceSlider> {
  bool _dragging = false;
  // The last value of the drag, which can end before the app has shown it.
  late double _last = widget.value;
  bool _hovered = false;

  // One cursor from the slider's state, as ui_core's RawRangeSlider: the
  // given one at the state; else the arrow while off, grabbing while dragged
  // (over the cap and the track alike: a quick hand is past the cap
  // before a frame brings it), a grab over the cap, a click elsewhere.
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

  double _at(double dx, double width, bool rtl, double reach) {
    final usable = width - reach;
    var f = usable <= 0 ? 0.0 : (dx - reach / 2) / usable;
    f = f.clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    return _snap(widget.min + f * (widget.max - widget.min));
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = widget.onChanged != null;
    final span = widget.max - widget.min;
    final fraction = ((widget.value - widget.min) / span).clamp(0.0, 1.0);
    final reach = _capReachOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth.isFinite ? box.maxWidth : 240.0;
        void drag(double dx) =>
            widget.onChanged?.call(_last = _at(dx, width, rtl, reach));
        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          cursor: _cursor(thumb: false),
          child: RawDragEscape<double>(
            value: widget.value,
            onEscape: enabled
                ? (before) => widget.onChanged!(_last = before)
                : null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // The cap's handle is the slider to a screen reader (its steps
              // up and down); the slot's drag would add a second.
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
                height: theme.controlHeight,
                child: ApplianceSpringValue(
                  value: fraction,
                  spring: _dragging
                      ? applianceSpringOf(
                          ApplianceTheme.of(context).motion.press,
                        )
                      : applianceSpringOf(
                          ApplianceTheme.of(context).motion.snap,
                        ),
                  builder: (context, f, _) {
                    final x = reach / 2 + (rtl ? 1 - f : f) * (width - reach);
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: reach / 2,
                          right: reach / 2,
                          top: 0,
                          bottom: 0,
                          child: CustomPaint(
                            painter: _SlotPainter(
                              colors: c,
                              start: 0,
                              end: f,
                              enabled: enabled,
                              rtl: rtl,
                              ticks:
                                  widget.divisions != null &&
                                      widget.divisions! <= 20
                                  ? widget.divisions!
                                  : 0,
                            ),
                          ),
                        ),
                        Positioned(
                          left: x - reach / 2,
                          top: 0,
                          width: reach,
                          height: theme.controlHeight,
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
                                widget.semanticFormatterCallback ??
                                _plain(context),
                            focusNode: widget.focusNode,
                            autofocus: widget.autofocus,
                            minimumSize: Size(reach, theme.controlHeight),
                            builder: (context, states) => Center(
                              child: _Cap(
                                enabled: !states.contains(WidgetState.disabled),
                                focused: states.contains(WidgetState.focused),
                                hovered: _hovered,
                                held:
                                    _dragging ||
                                    states.contains(WidgetState.pressed),
                                style: widget.style,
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
          ),
        );
      },
    );
  }
}

/// A slider with two knobs, for a range, as from one price to another. Each has
/// the keyboard focus on its own, and they can't pass each other.
///
/// ```dart
/// ApplianceRangeSlider(values: const RawRangeValues(20, 60), max: 100, onChanged: (range) {})
/// ```
class ApplianceRangeSlider extends StatelessWidget {
  /// A slider from [min] to [max] with the range [values].
  const ApplianceRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  });

  /// The range.
  final RawRangeValues values;

  /// Called with the new range; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps; null has none.
  final int? divisions;

  /// The least distance between the two values.
  final double minGap;

  /// The name of the lower knob for a screen reader.
  final String? startLabel;

  /// The name of the upper knob for a screen reader.
  final String? endLabel;

  /// Writes a value for a screen reader, as with its currency; null reads the
  /// number.
  final String Function(double value)? semanticFormatterCallback;

  /// Called when the user begins to drag.
  final ValueChanged<RawRangeValues>? onChangeStart;

  /// Called when the user ends to drag.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// The style of the knobs, over [ApplianceThemeData.sliderStyle].
  ///
  /// Doesn't use `padding` and `textStyle`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: theme.controlHeight,
      child: RawRangeSlider(
        values: values,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        minGap: minGap,
        startLabel: startLabel,
        endLabel: endLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        thumbSize: Size(_capReachOf(context), theme.controlHeight),
        trackBuilder: (context, track) => SizedBox(
          height: theme.controlHeight,
          child: CustomPaint(
            painter: _SlotPainter(
              colors: theme.colors,
              // From the track's start edge; the slot mirrors them.
              start: track.start,
              end: track.end,
              enabled: track.enabled,
              rtl: rtl,
              ticks: divisions != null && divisions! <= 20 ? divisions! : 0,
            ),
          ),
        ),
        thumbBuilder: (context, index, states) => Center(
          child: _Cap(
            enabled: !states.contains(WidgetState.disabled),
            focused: states.contains(WidgetState.focused),
            held:
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.dragged),
            style: style,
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
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// An option of an [ApplianceKnob].
@immutable
class ApplianceKnobOption<T> {
  /// An option for [value] with [label].
  const ApplianceKnobOption({required this.value, required this.label});

  /// The value it stands for.
  final T value;

  /// The label beside the knob: a [Text] or any widget.
  final Widget label;
}

/// The part of the circle that the options take.
const double _sweep = math.pi * 1.5;

/// Draws the knob, with its mark in the accent colour.
class _KnobPainter extends CustomPainter {
  _KnobPainter({
    required this.colors,
    required this.angle,
    required this.enabled,
    required this.focused,
    required this.knob,
  });

  final ApplianceColors colors;
  final double angle;
  final bool enabled;
  final bool focused;
  final ApplianceKnobStyle knob;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ring = Rect.fromCircle(center: c, radius: r);
    paintSoftShadow(
      canvas,
      RRect.fromRectXY(
        Rect.fromCircle(center: c.translate(0, 2), radius: r),
        r,
        r,
      ),
      color: colors.shade.withValues(alpha: 0.18),
      sigma: 2,
    );
    final smooth = knob.form == ApplianceKnobForm.smooth;
    if (!smooth) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.metalLight, colors.metalDark],
          ).createShader(ring),
      );
      // Knurled: 48 fine ridges; fluted: 16 broad grooves.
      final fluted = knob.form == ApplianceKnobForm.fluted;
      final ridges = fluted ? 16 : 48;
      final knurl = Paint()
        ..color = colors.shade.withValues(alpha: fluted ? 0.18 : 0.22)
        ..strokeWidth = fluted ? 3 : 1
        ..strokeCap = fluted ? StrokeCap.round : StrokeCap.butt;
      for (var i = 0; i < ridges; i++) {
        final a = i * math.pi * 2 / ridges;
        final d = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(c + d * (r - 5), c + d * (r - 1), knurl);
      }
    }
    // A smooth knob is all cap.
    final cap = smooth ? r : r - 7;
    canvas.drawCircle(
      c,
      cap,
      Paint()
        ..shader = RawLinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.keyTop, colors.keyBottom],
        ).createShader(Rect.fromCircle(center: c, radius: cap)),
    );
    canvas.drawCircle(
      c,
      cap,
      Paint()
        ..color = colors.highlight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final d = Offset(math.sin(angle), -math.cos(angle));
    final mark = Paint()
      ..color = enabled ? colors.signal : colors.textDisabled
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    switch (knob.mark) {
      case ApplianceKnobMark.line:
        canvas.drawLine(c + d * (cap * 0.35), c + d * (cap - 4), mark);
      case ApplianceKnobMark.dot:
        canvas.drawCircle(c + d * (cap - 7), 3, mark);
    }
    if (focused) {
      // The knob's lamp light leaks softly from under its ring onto the
      // panel round it; the ring itself is left as it is.
      // The lamp's own light, warmed through the plastic.
      final light = applianceFocusLight(
        colors.focus,
        smooth ? colors.keyTop : colors.metalLight,
        bottom: smooth ? colors.keyBottom : colors.metalDark,
      );
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(ring.inflate(24))
            ..addOval(ring),
        );
      paintApplianceLeak(
        canvas,
        RRect.fromRectAndRadius(ring, Radius.circular(r)),
        light,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.colors != colors ||
      old.angle != angle ||
      old.enabled != enabled ||
      old.focused != focused ||
      old.knob != knob;
}

/// A knob that turns to one of several options, whose labels stand round it, as
/// for the modes of an oven. [ApplianceThemeData.knob] sets how it looks.
///
/// Drag round it, press a label or use the arrow keys. A screen reader reads it
/// as a slider with the labels as its values.
///
/// ```dart
/// ApplianceKnob<String>(options: const [ApplianceKnobOption(value: 'bake', label: Text('Bake')), ApplianceKnobOption(value: 'grill', label: Text('Grill'))], value: 'bake', onChanged: (mode) {}, semanticLabel: 'Mode')
/// ```
class ApplianceKnob<T> extends StatefulWidget {
  /// A knob with [options], of which the one for [value] is chosen.
  const ApplianceKnob({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.diameter = 72,
    this.focusNode,
    this.style,
  }) : assert(options.length > 1, 'a knob has two detents or more');

  /// The options, in the order of the clock.
  final List<ApplianceKnobOption<T>> options;

  /// The value of the chosen option.
  final T value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The diameter of the knob, without the labels.
  final double diameter;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [ApplianceThemeData.sliderStyle]; `foregroundColor` is for
  /// the chosen label.
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ApplianceStyle? style;

  @override
  State<ApplianceKnob<T>> createState() => _ApplianceKnobState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _ApplianceKnobState<T> extends State<ApplianceKnob<T>> {
  // Whether a drag turns the dial: grabbing over the dial and its words
  // until it lets go, as ui_core's RawRangeSlider holds grabbing.
  bool _turning = false;

  // The legend a press is held on: it prints as the chosen one does until
  // the press lets go, when the dial turns to it.
  int? _held;

  void _hold(int? i) {
    if (_held != i) setState(() => _held = i);
  }

  void _turn(bool on) {
    if (_turning != on) setState(() => _turning = on);
  }

  int get _index {
    final i = widget.options.indexWhere((o) => o.value == widget.value);
    return i < 0 ? 0 : i;
  }

  double _angleOf(int i) =>
      -_sweep / 2 + _sweep * i / (widget.options.length - 1);

  void _go(int i) {
    final n = i.clamp(0, widget.options.length - 1);
    if (n != _index) widget.onChanged?.call(widget.options[n].value);
  }

  void _turnTo(Offset local, Offset centre) {
    final v = local - centre;
    if (v.distance < 4) return;
    final a = math.atan2(v.dx, -v.dy);
    var best = 0;
    for (var i = 1; i < widget.options.length; i++) {
      if ((_angleOf(i) - a).abs() < (_angleOf(best) - a).abs()) best = i;
    }
    _go(best);
  }

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      widget.style,
      ApplianceTheme.of(context).sliderStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final d = look.squareOf(widget.diameter);
    const labelWidth = 72.0;
    // Each word is a key a finger's reach high, reaching away from the dial
    // (its words on the dial's side), on an orbit that keeps it off the
    // dial's box.
    const words = 24.0;
    const reach = ApplianceMetrics.controlHeight;
    final orbit = d / 2 + 34;
    final side = 2 * orbit + labelWidth;
    final centre = Offset(side / 2, side / 2);
    return SizedBox.square(
      dimension: side,
      child: Stack(
        children: [
          for (final (i, o) in widget.options.indexed)
            Positioned(
              left: centre.dx + math.sin(_angleOf(i)) * orbit - labelWidth / 2,
              top:
                  centre.dy -
                  math.cos(_angleOf(i)) * orbit -
                  (math.cos(_angleOf(i)) > 0 ? reach - words / 2 : words / 2),
              width: labelWidth,
              height: reach,
              child: MouseRegion(
                cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: enabled ? (_) => _hold(i) : null,
                  onTapUp: enabled ? (_) => _hold(null) : null,
                  onTapCancel: enabled ? () => _hold(null) : null,
                  onTap: enabled ? () => _go(i) : null,
                  child: Align(
                    alignment: math.cos(_angleOf(i)) > 0
                        ? Alignment.bottomCenter
                        : Alignment.topCenter,
                    child: SizedBox(
                      height: words,
                      child: Center(
                        child: applianceSlot(
                          o.label,
                          look
                              .text(theme.textTheme.secondary)
                              .copyWith(
                                color: !enabled
                                    ? c.textDisabled
                                    : i == _index || i == _held
                                    ? look.foregroundColor ?? c.text
                                    : c.textMuted,
                                fontWeight: i == _index || i == _held
                                    ? FontWeight.w600
                                    : null,
                              ),
                          (words, style) => Text(
                            words,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: style,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: centre.dx - d / 2,
            top: centre.dy - d / 2,
            width: d,
            height: d,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanDown: enabled
                  ? (e) => _turnTo(e.localPosition, Offset(d / 2, d / 2))
                  : null,
              onPanStart: enabled ? (_) => _turn(true) : null,
              onPanUpdate: enabled
                  ? (e) => _turnTo(e.localPosition, Offset(d / 2, d / 2))
                  : null,
              onPanEnd: enabled ? (_) => _turn(false) : null,
              onPanCancel: enabled ? () => _turn(false) : null,
              child: RawValueHandle(
                value: _index.toDouble(),
                dragging: _turning,
                onChanged: enabled ? (v) => _go(v.round()) : null,
                max: widget.options.length - 1.0,
                divisions: widget.options.length - 1,
                axis: Axis.vertical,
                semanticLabel: widget.semanticLabel,
                semanticFormatterCallback: (v) =>
                    applianceTextOf(widget.options[v.round()].label) ??
                    '${widget.options[v.round()].value}',
                focusNode: widget.focusNode,
                minimumSize: Size.square(d),
                builder: (context, states) => ApplianceSpringValue(
                  value: _angleOf(_index),
                  spring: applianceSpringOf(
                    ApplianceTheme.of(context).motion.snap,
                  ),
                  builder: (context, angle, _) => CustomPaint(
                    size: Size.square(d),
                    painter: _KnobPainter(
                      colors: c,
                      angle: angle,
                      enabled: enabled,
                      focused: states.contains(WidgetState.focused),
                      knob: theme.knob,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // While the dial turns, grabbing over its words too; letting the
          // pointer through, deferring at rest.
          Positioned.fill(
            child: MouseRegion(
              opaque: false,
              cursor: _turning
                  ? SystemMouseCursors.grabbing
                  : MouseCursor.defer,
            ),
          ),
        ],
      ),
    );
  }
}

/// A star.
Path _star(Offset c, double r) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final rr = i.isEven ? r : r * 0.45;
    final p = c + Offset(math.cos(a), math.sin(a)) * rr;
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.lit,
    required this.colors,
    required this.ink,
    this.rtl = false,
  });

  final double lit;
  final ApplianceColors colors;
  final Color ink;

  /// Whether a star that is lit in part is lit from the right.
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final star = _star(size.center(Offset.zero), size.shortestSide * 0.46);
    canvas
      ..drawPath(star, Paint()..color = colors.lampOff)
      ..save()
      ..clipRect(
        rtl
            ? Rect.fromLTRB(size.width * (1 - lit), 0, size.width, size.height)
            : Rect.fromLTWH(0, 0, size.width * lit, size.height),
      )
      ..drawPath(star, Paint()..color = ink)
      ..restore();
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.lit != lit ||
      old.colors != colors ||
      old.ink != ink ||
      old.rtl != rtl;
}

/// A rating with stars. The arrow keys change it, Home sets none, End sets all
/// and a digit sets that number.
///
/// With a null [onChanged] it only shows the rating, also with a part of a
/// star, as for an average.
///
/// ```dart
/// ApplianceRating(value: 4, onChanged: (stars) {})
/// ```
class ApplianceRating extends StatefulWidget {
  /// A rating of [value] of [count] stars.
  const ApplianceRating({
    super.key,
    required this.value,
    this.onChanged,
    this.count = 5,
    this.semanticLabel,
    this.size = 24,
    this.style,
  });

  /// The number of stars; one that only shows can have a part of a star.
  final double value;

  /// Called with the number of stars the user chose; null only shows the
  /// rating.
  final ValueChanged<double>? onChanged;

  /// The number of all stars.
  final int count;

  /// The name for a screen reader; null says "Rating" in the user's language.
  final String? semanticLabel;

  /// The size of a star.
  final double size;

  /// Its style, over [ApplianceThemeData.sliderStyle]; `foregroundColor` is for
  /// the stars.
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceRating> createState() => _ApplianceRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count));
  }
}

class _ApplianceRatingState extends State<ApplianceRating> {
  final FocusNode _focus = FocusNode(debugLabel: 'ApplianceRating');
  // The focus shows for the keyboard only: a tap or a click that focuses it
  // lights nothing.
  bool _ring = false;
  // Made with the part, not at its first focus: it hears which input came
  // last from then on, the key that brings the focus too.
  late final RawFocusShown _shown;

  void _focusChanged() => _shown.onFocusChange(_focus.hasFocus);

  @override
  void initState() {
    super.initState();
    _shown = RawFocusShown((on) {
      if (mounted && on != _ring) setState(() => _ring = on);
    });
    _focus.addListener(_focusChanged);
  }

  @override
  void dispose() {
    _shown.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      widget.style,
      ApplianceTheme.of(context).sliderStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final rating = RawRating(
      value: widget.value.clamp(0, widget.count).toDouble(),
      onChanged: enabled ? (v) => widget.onChanged!(v.roundToDouble()) : null,
      readOnly: !enabled,
      itemCount: widget.count,
      semanticLabel: widget.semanticLabel,
      focusNode: _focus,
      itemBuilder: (context, item) => Padding(
        // The padding is the star's reach.
        padding:
            look.padding(Directionality.of(context)) ??
            EdgeInsets.all(
              enabled ? ApplianceSpacing.medium : ApplianceSpacing.hair,
            ),
        child: CustomPaint(
          size: Size.square(look.squareOf(widget.size)),
          painter: _StarPainter(
            rtl: Directionality.of(context) == TextDirection.rtl,
            lit: item.fill,
            colors: c,
            // A preview under the pointer lights brighter.
            ink:
                look.foregroundColor ??
                (item.isPreview ? c.signalTop : c.signal),
          ),
        ),
      ),
    );
    if (!enabled) return rating;
    // The stars are printed: a lamp lights beside them while the keys are
    // on them, no line round.
    return ApplianceBacklit(
      lit: _ring,
      form: ApplianceBacklitForm.lamp,
      child: rating,
    );
  }
}
