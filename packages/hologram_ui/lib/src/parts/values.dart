import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'light_paint.dart';
import 'localizations.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// The two ends of a range.
///
/// {@category Parts}
typedef HologramRangeValues = RawRangeValues;

/// A slider with two knobs, to choose a range.
///
/// The knobs can't cross. A tap on the track moves the closer one, and the
/// arrow keys move the one with the focus.
///
/// ```dart
/// HologramRangeSlider(values: hours, max: 24, divisions: 24, startLabel: 'From', endLabel: 'To', onChanged: (v) => setState(() => hours = v))
/// ```
///
/// {@category Parts}
class HologramRangeSlider extends StatefulWidget {
  /// A slider with these [values].
  const HologramRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.onChangeStart,
    this.onChangeEnd,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.style,
  }) : assert(min < max);

  /// The two values.
  final HologramRangeValues values;

  /// Called with the new values while a knob moves; null disables it.
  final ValueChanged<HologramRangeValues>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps; null allows any value.
  final int? divisions;

  /// The smallest distance between the two values.
  final double minGap;

  /// Called when a drag starts.
  final ValueChanged<HologramRangeValues>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<HologramRangeValues>? onChangeEnd;

  /// The name of the lower knob for a screen reader.
  final String? startLabel;

  /// The name of the upper knob for a screen reader.
  final String? endLabel;

  /// What a screen reader says for a value.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [HologramThemeData.rangeSliderStyle].
  ///
  /// Uses `sideColor` for the track and the knobs, and `mouseCursor`.
  final RawStyle? style;

  @override
  State<HologramRangeSlider> createState() => _HologramRangeSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HologramRangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1));
  }
}

class _HologramRangeSliderState extends State<HologramRangeSlider> {
  static const _knob = 20.0;

  // The knob a pointer is down nearest: it lights at the touch, before a
  // drag or the tap's end moves it.
  int? _held;

  void _down(PointerDownEvent event, double width) {
    if (widget.onChanged == null) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final span = math.max(1.0, width - _knob);
    double x(double v) {
      final f = (v - widget.min) / (widget.max - widget.min);
      return _knob / 2 + span * (rtl ? 1 - f : f);
    }

    final dx = event.localPosition.dx;
    final a = (dx - x(widget.values.start)).abs();
    final b = (dx - x(widget.values.end)).abs();
    setState(() => _held = a <= b ? 0 : 1);
  }

  void _up([PointerEvent? _]) {
    if (_held != null) setState(() => _held = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [
      widget.style,
      theme.rangeSliderStyle,
    ], build);
    if (own != null) return own;
    final layers = [widget.style, theme.rangeSliderStyle];
    const knob = _knob;
    return SizedBox(
      height: 40,
      child: LayoutBuilder(
        builder: (context, box) => Listener(
          onPointerDown: (e) => _down(e, box.maxWidth),
          onPointerUp: _up,
          onPointerCancel: _up,
          child: RawRangeSlider(
            values: widget.values,
            onChanged: widget.onChanged,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            minGap: widget.minGap,
            onChangeStart: widget.onChangeStart,
            onChangeEnd: widget.onChangeEnd,
            startLabel: widget.startLabel,
            endLabel: widget.endLabel,
            semanticFormatterCallback: widget.semanticFormatterCallback,
            // Off, it defers to what is under it: RawRangeSlider's thumbs
            // would show a state cursor unresolved, the click cursor.
            mouseCursor: widget.onChanged == null
                ? MouseCursor.defer
                : hologramCursor(layers),
            // As tall as the row, the knob centred in it: RawRangeSlider
            // lays its row as tall as a thumb, so a thumb shorter than the
            // row would stand at its top, above the track.
            thumbSize: const Size(knob, 40),
            trackBuilder: (context, track) {
              final look = RawStyleOf(layers, const {});
              final rtl = Directionality.of(context) == TextDirection.rtl;
              final quiet = {if (!track.enabled) WidgetState.disabled};
              return LayoutBuilder(
                // RawRangeSlider already sets the track in by half a
                // thumb: its ends are the knobs' ends of travel.
                builder: (context, box) => hologramTrack(
                  width: box.maxWidth,
                  inset: 0,
                  knobs: [track.start, track.end],
                  litFrom: track.start,
                  litTo: track.end,
                  states: quiet,
                  rtl: rtl,
                  color: look.sideColor,
                  effects: look.effects,
                  knob: knob,
                ),
              );
            },
            thumbBuilder: (context, index, states) {
              final look = RawStyleOf(layers, states);
              return Center(
                child: HologramSurface(
                  kind: HologramSurfaceKind.knob,
                  states: {
                    ...states,
                    if (states.contains(WidgetState.dragged) || index == _held)
                      WidgetState.pressed,
                    if (!states.contains(WidgetState.disabled))
                      WidgetState.selected,
                  },
                  color: look.sideColor,
                  effects: look.effects,
                  radius: knob / 2,
                  child: const SizedBox.square(dimension: knob),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// A five-pointed star in [box], its top point up.
Path _star(Rect box) {
  final c = box.center;
  final outer = box.shortestSide / 2;
  final inner = outer * 0.48;
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final r = i.isEven ? outer : inner;
    final a = -math.pi / 2 + i * math.pi / 5;
    final p = c + Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// A rating with stars.
///
/// Tap, drag or use the arrow keys to change it. With [allowHalf] there are
/// half stars. With [readOnly] it only shows a value, such as an average of
/// 3.7.
///
/// ```dart
/// HologramRating(value: stars, onChanged: (v) => setState(() => stars = v), semanticLabel: 'Your rating')
/// ```
///
/// {@category Parts}
class HologramRating extends StatelessWidget {
  /// A rating of [value] out of [count] stars.
  const HologramRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 28,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The number of stars, from 0 to [count].
  final double value;

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The most stars.
  final int count;

  /// Whether half stars can be chosen.
  final bool allowHalf;

  /// Whether it only shows a value.
  final bool readOnly;

  /// The size of a star. The tap target is at least 40 wide.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.ratingStyle].
  ///
  /// Uses `sideColor` for the filled stars and `iconColor` for the outline of
  /// the others.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.ratingStyle], build);
    if (own != null) return own;
    final c = theme.colors;
    final layers = [style, theme.ratingStyle];
    final interactive = !readOnly && onChanged != null;
    // The star the beam stands under: the last one lit.
    final marked = value <= 0 ? 0 : (value.ceil() - 1).clamp(0, count - 1);
    final box = interactive ? math.max(40.0, size + 8) : size + 4;
    return RawRating(
      value: value,
      onChanged: onChanged,
      itemCount: count,
      allowHalf: allowHalf,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: interactive
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      layoutBuilder: (context, items) =>
          Row(mainAxisSize: MainAxisSize.min, children: items),
      itemBuilder: (context, item) {
        final look = RawStyleOf(layers, item.states);
        final off = item.states.contains(WidgetState.disabled);
        final held = item.states.contains(WidgetState.pressed);
        final keys =
            item.states.contains(WidgetState.focused) && item.index == marked;
        final gold = off
            ? c.inkFaint
            : (look.sideColor ?? c.toneLight(HologramTone.warning));
        final rim = off ? c.inkFaint : (look.iconColor ?? c.inkMuted);
        final rtl = Directionality.of(context) == TextDirection.rtl;
        return SizedBox(
          width: box,
          height: box,
          child: HologramLightPaint(
            painter: (canvas, rect, pen) {
              final at = Rect.fromCenter(
                center: rect.center - Offset(0, keys ? 2 : 0),
                width: size,
                height: size,
              );
              final star = _star(at.deflate(1));
              final farY = at.top;
              final emitterY = at.bottom;
              // The unlit star: its outline, faint; under a finger the
              // light gathers on it at the touch, before the value moves.
              pen.line(
                canvas,
                star,
                held ? gold : rim,
                width: held ? 1.5 : 1.25,
                strength: held ? 1 : 0.7,
                hot: held,
              );
              final f = item.fill.clamp(0.0, 1.0);
              // The star under a press burns at once, out of the pointer's
              // paler preview: held is the value about to be set.
              final preview = item.isPreview && !held;
              if (f > 0) {
                canvas.save();
                // The lit part of a star, from the reading start.
                final w = at.width * f;
                canvas.clipRect(
                  rtl
                      ? Rect.fromLTRB(
                          at.right - w,
                          rect.top,
                          at.right,
                          rect.bottom,
                        )
                      : Rect.fromLTRB(
                          at.left,
                          rect.top,
                          at.left + w,
                          rect.bottom,
                        ),
                );
                pen.plane(
                  canvas,
                  star,
                  gold,
                  emitterY: emitterY,
                  farY: farY,
                  fill: theme.isDark
                      ? (preview ? 0.2 : 0.4)
                      : (preview ? 0.4 : 0.6),
                  body: preview ? 0.35 : (held ? 1 : 0.85),
                  bloom: preview ? 0.4 : (held ? 1.3 : 0.9),
                );
                pen.line(
                  canvas,
                  star,
                  gold,
                  width: 1.5,
                  strength: preview ? 0.7 : 1,
                  hot: held,
                );
                canvas.restore();
              }
              if (keys) {
                // The keys hold it: its emitter beam lights under it.
                final y = at.bottom + 4;
                pen.emitter(
                  canvas,
                  Offset(at.left + 3, y),
                  Offset(at.right - 3, y),
                  c.light,
                  lit: true,
                );
              }
            },
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count));
  }
}

/// A measured value in a known range, such as the used space of a disk.
///
/// With [low], [high] and [optimum] it is green when the value is good, amber
/// when it is less good, and red when it is bad. [HologramMeter.parts] shows
/// what a whole is made of.
///
/// ```dart
/// HologramMeter(value: 0.82, high: 0.8, optimum: 0.2, semanticLabel: 'Disk used')
/// ```
///
/// {@category Parts}
class HologramMeter extends StatelessWidget {
  /// A meter for a [value] between [min] and [max].
  const HologramMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.height = 12,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : assert(min < max),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = true,
       onActivePartChanged = null;

  /// A meter for the [parts] of a whole, such as what fills a disk, with a line
  /// for each below it.
  ///
  /// The pointer, a tap or the arrow keys highlight one.
  ///
  /// ```dart
  /// HologramMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], semanticLabel: 'Storage', total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB')
  /// ```
  const HologramMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.height = 16,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null,
       semanticValue = null;

  /// The parts, in order, for [HologramMeter.parts]; null for a single value.
  final List<RawMeterPart>? parts;

  /// The whole; null uses the sum of the [parts], and so does a smaller number.
  final double? total;

  /// The name for the rest of [total], such as "Free", which can be highlighted
  /// then too. Null leaves the rest without a name.
  final String? freeLabel;

  /// The text for the value of one of the [parts], such as "84.2 GB"; null
  /// shows the number.
  final String Function(double value)? formatValue;

  /// Whether each of the [parts] has a line below the bar with its name and
  /// value.
  final bool legend;

  /// Called with the index of the highlighted part, with the number of [parts]
  /// for the rest, or with null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value.
  final double value;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// Values below this are low.
  final double? low;

  /// Values above this are high.
  final double? high;

  /// The best value; null uses the middle of the range.
  final double? optimum;

  /// The height.
  final double height;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader says for the value; null uses the percentage.
  final String? semanticValue;

  /// Its style, over [HologramThemeData.meterStyle].
  ///
  /// Uses `sideColor` for the filled bar instead of green, amber or red.
  /// [HologramMeter.parts] doesn't use it.
  final RawStyle? style;

  int _band(double v) {
    final lo = low, hi = high;
    if (lo != null && v < lo) return 0;
    if (hi != null && v > hi) return 2;
    return 1;
  }

  /// The status of the value: success, warning or danger, or null without [low]
  /// and [high].
  HologramTone? get tone {
    if (low == null && high == null) return null;
    final best = optimum ?? (min + max) / 2;
    return switch ((_band(best) - _band(value)).abs()) {
      0 => HologramTone.success,
      1 => HologramTone.warning,
      _ => HologramTone.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.meterStyle], build);
    if (own != null) return own;
    if (parts != null) return _PartsMeter(this);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.meterStyle], const {});
    final ink = look.sideColor ?? c.toneLight(tone);
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawValueSemantics(
      container: true,
      label: semanticLabel,
      value:
          semanticValue ??
          RawWidgetsLocalizations.of(context).formatPercent(fraction),
      child: ExcludeSemantics(
        child: LimitedBox(
          maxWidth: 160,
          child: SizedBox(
            height: height,
            child: HologramLightPaint(
              painter: (canvas, rect, pen) {
                // A cell for each place of a count of a few (8 seats: 8
                // cells), else tenths; fewer where cells would be narrower
                // than the meter is tall. 3 px apart.
                const gap = 3.0;
                final places = max - min;
                final whole =
                    places == places.roundToDouble() &&
                    places >= 2 &&
                    places <= 20;
                int fits(int n) =>
                    (rect.width - gap * (n - 1)) / n >= rect.height ? n : 0;
                final n = [
                  if (whole) places.round(),
                  10,
                  5,
                ].map(fits).firstWhere((n) => n > 0, orElse: () => 4);
                final each = (rect.width - gap * (n - 1)) / n;
                final lit = (n * fraction).round();
                for (var i = 0; i < n; i++) {
                  final x = rtl
                      ? rect.right - (i + 1) * each - i * gap
                      : rect.left + i * (each + gap);
                  final cell = Path()
                    ..addRRect(
                      RRect.fromRectAndRadius(
                        Rect.fromLTWH(x, rect.top, each, rect.height),
                        const Radius.circular(2),
                      ),
                    );
                  final on = i < lit;
                  pen.plane(
                    canvas,
                    cell,
                    on ? ink : c.light,
                    emitterY: rect.bottom,
                    farY: rect.top,
                    fill: on
                        ? (theme.isDark ? 0.45 : 0.6)
                        : (theme.isDark ? 0.06 : 0.35),
                    body: on ? 0.9 : 0,
                    edge: on ? 1 : 0.4,
                    bloom: on ? 0.8 : 0,
                  );
                }
              },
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
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(ObjectFlagProperty.has('formatValue', formatValue))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(ObjectFlagProperty.has('onActivePartChanged', onActivePartChanged))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(DoubleProperty('optimum', optimum))
      ..add(DoubleProperty('height', height))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final HologramMeter meter;

  static const double _gap = 3;

  @override
  Widget build(BuildContext context) => RawPartsMeter(
    parts: meter.parts!,
    total: meter.total,
    freeLabel: meter.freeLabel,
    formatValue: meter.formatValue,
    onActivePartChanged: meter.onActivePartChanged,
    semanticLabel: meter.semanticLabel ?? '',
    motion: HologramTheme.of(context).motion.travel,
    builder: (context, details) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RawPartsMeterBar(
          child: Padding(
            // A little more to point at than the bar itself.
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SizedBox(
              height: meter.height,
              child: _bar(context, details),
            ),
          ),
        ),
        if (meter.legend) ...[
          const SizedBox(height: 4),
          _legend(context, details),
        ],
      ],
    ),
  );

  List<Color> _lights(BuildContext context, RawPartsMeterDetails details) {
    final lights = hologramSeriesColors(
      HologramTheme.of(context).colors,
      count: details.parts.length,
    );
    return [
      for (final (i, part) in details.parts.indexed) part.color ?? lights[i],
    ];
  }

  // One cell of the meter: lit in [light], or the unlit plane.
  static void _cell(
    Canvas canvas,
    HologramPen pen,
    Rect cell, {
    Color? light,
    double strength = 1,
  }) {
    if (cell.width <= 0) return;
    final dark = pen.theme.isDark;
    final on = light != null;
    pen.plane(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(cell, const Radius.circular(2))),
      light ?? pen.theme.colors.light,
      emitterY: cell.bottom,
      farY: cell.top,
      fill: on ? (dark ? 0.45 : 0.6) * strength : (dark ? 0.06 : 0.35),
      body: on ? 0.9 * strength : 0,
      edge: on ? strength : 0.4,
      bloom: on ? 0.8 * strength : 0,
    );
  }

  Widget _bar(BuildContext context, RawPartsMeterDetails details) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final lights = _lights(context, details);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: details.active == null ? 0 : 1),
      duration: RawMotion.durationOf(
        HologramTheme.of(context).motion.state,
        mode: RawMotionScope.of(context),
      ),
      builder: (context, picked, _) => HologramLightPaint(
        painter: (canvas, rect, pen) {
          Rect run(double from, double to) => rtl
              ? Rect.fromLTRB(
                  rect.right - to,
                  rect.top,
                  rect.right - from,
                  rect.bottom,
                )
              : Rect.fromLTRB(
                  rect.left + from,
                  rect.top,
                  rect.left + to,
                  rect.bottom,
                );
          var from = 0.0;
          for (final (i, part) in details.parts.indexed) {
            if (part.share <= 0) continue;
            // The least still shows its colour.
            final end = math.min(
              rect.width,
              math.max(from + 6, (part.start + part.share) * rect.width),
            );
            final last = end >= rect.width - 1;
            _cell(
              canvas,
              pen,
              run(from, last ? rect.width : end - _gap),
              light: lights[i],
              strength: details.active == i ? 1 : 1 - 0.62 * picked,
            );
            from = end;
          }
          if (rect.width - from > 1) _cell(canvas, pen, run(from, rect.width));
        },
      ),
    );
  }

  Widget _legend(BuildContext context, RawPartsMeterDetails details) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final lights = _lights(context, details);
    final all = [...details.parts, ?details.free];
    final mark = hologramGlyphSize(context, 11);
    Widget row(int i) {
      final picked = details.active == i;
      return RawPartsMeterItem(
        index: i,
        child: HologramSurface(
          kind: HologramSurfaceKind.quiet,
          states: {
            if (picked) WidgetState.hovered,
            if (picked && details.states.contains(WidgetState.focused))
              WidgetState.focused,
          },
          radius: hologramCorner(theme, 8),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                36,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: mark,
                    child: HologramLightPaint(
                      painter: (canvas, rect, pen) => _cell(
                        canvas,
                        pen,
                        rect,
                        // What is free is unlit, as on the bar.
                        light: i == details.parts.length ? null : lights[i],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text(
                          all[i].label,
                          style: theme.textTheme.body.copyWith(color: c.ink),
                        ),
                        Text(
                          all[i].valueText,
                          style: theme.textTheme.body.copyWith(
                            color: c.inkMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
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

    return LayoutBuilder(
      builder: (context, box) {
        // The rows reach past the bar at both sides, so that their marks and
        // values stand in line with its ends.
        const gap = 4.0, past = 10.0;
        final wide = box.maxWidth + 2 * past;
        final two = wide >= scaler.scale(202) * 2 + gap;
        final across = two ? (wide - gap) / 2 : wide;
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: gap,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: across, child: row(i)),
            ],
          ),
        );
      },
    );
  }
}

/// Moves a [HologramCarousel] from code.
///
/// {@category Parts}
typedef HologramCarouselController = RawCarouselController;

/// Slides to swipe through, one at a time.
///
/// Below them are buttons for the previous and the next slide and a dot for
/// each. With [autoplayInterval] they change by themselves, with a button to
/// pause.
///
/// ```dart
/// HologramCarousel(itemCount: shots.length, itemBuilder: (context, i) => Image(image: shots[i]))
/// ```
///
/// {@category Parts}
class HologramCarousel extends StatelessWidget {
  /// A carousel with [itemCount] slides.
  const HologramCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.initialPage = 0,
    this.aspectRatio = 16 / 9,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.playLabel = 'Play',
    this.pauseLabel = 'Pause',
    this.style,
  });

  /// The number of slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Moves it from code.
  final HologramCarouselController? controller;

  /// The index of the first slide to show.
  final int initialPage;

  /// The width of the slides divided by their height.
  final double aspectRatio;

  /// Whether the first slide follows the last one.
  final bool loop;

  /// How long each slide stays before the next one comes; null doesn't change
  /// them.
  final Duration? autoplayInterval;

  /// Called with the index of the new slide.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons and dots are shown.
  final bool showControls;

  /// The name of the button that starts it, for a screen reader. Left at
  /// "Play", it uses [HologramLocalizations.playLabel].
  final String playLabel;

  /// The name of the button that pauses it, for a screen reader. Left at
  /// "Pause", it uses [HologramLocalizations.pauseLabel].
  final String pauseLabel;

  /// Its style, over [HologramThemeData.carouselStyle].
  ///
  /// Uses `sideColor` for the frame, and `borderRadius`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.carouselStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final radius = hologramRadiusOf(look, theme.panelRadius);
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      controller: controller,
      initialPage: initialPage,
      loop: loop,
      autoplayInterval: autoplayInterval,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      motion: theme.motion.travel,
      layoutBuilder: (context, viewport, controls) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HologramSurface(
            kind: HologramSurfaceKind.plane,
            states: {if (controls.focused) WidgetState.focused},
            color: look.sideColor,
            effects: look.effects,
            radius: radius,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: AspectRatio(
                aspectRatio: aspectRatio,
                // Inset past the frame's corners, the viewport's own square
                // cut keeps the slides inside the frame's shape.
                child: viewport,
              ),
            ),
          ),
          if (showControls) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                HologramIconButton(
                  icon: HologramTheme.glyph(context, RawGlyph.chevronStart),
                  semanticLabel: words.previousPageTooltip,
                  onPressed: controls.previous,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      for (var i = 0; i < controls.count; i++)
                        _Pip(
                          on: i == controls.page,
                          // The words count from 0: "Slide 1 of 3" first.
                          label: words.carouselSlideLabel(i, controls.count),
                          onPressed: () => controls.goToPage(i),
                          effects: look.effects,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                HologramIconButton(
                  icon: HologramTheme.glyph(context, RawGlyph.chevronEnd),
                  semanticLabel: words.nextPageTooltip,
                  onPressed: controls.next,
                ),
                if (controls.togglePlay case final toggle?) ...[
                  const SizedBox(width: 4),
                  HologramIconButton(
                    icon: _PlayGlyph(playing: controls.playing, color: c.ink),
                    semanticLabel: controls.playing
                        ? (pauseLabel == 'Pause'
                              ? HologramLocalizations.of(context).pauseLabel
                              : pauseLabel)
                        : (playLabel == 'Play'
                              ? HologramLocalizations.of(context).playLabel
                              : playLabel),
                    onPressed: toggle,
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('itemCount', itemCount));
  }
}

// A slide's pip: a small mark of light, lit while its slide shows, in a
// finger's room (40 square).
class _Pip extends StatelessWidget {
  const _Pip({
    required this.on,
    required this.label,
    required this.onPressed,
    this.effects,
  });

  final bool on;
  final HologramEffects? effects;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    selected: on,
    mouseCursor: SystemMouseCursors.click,
    builder: (context, states, _) {
      // Too small to show a state by its light alone, a pip under a
      // pointer or the keyboard's focus draws out longer.
      final held = states.contains(WidgetState.pressed);
      final hot =
          held ||
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused);
      return SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: HologramSurface(
            kind: HologramSurfaceKind.indicator,
            // Held, a pip lights as the current one does, a little
            // short of its length: the slide moves on the release.
            states: {...states, if (on || held) WidgetState.selected},
            effects: effects,
            radius: 3,
            child: SizedBox(
              // Hot, a pip draws longer, but short of the current
              // slide's: only one ever reads as current.
              width: on ? 16 : (held ? 13 : (hot ? 11 : 8)),
              height: 6,
            ),
          ),
        ),
      );
    },
  );
}

// Play or pause, drawn in light.
class _PlayGlyph extends StatelessWidget {
  const _PlayGlyph({required this.playing, required this.color});

  final bool playing;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = IconTheme.of(context).size ?? 20;
    return SizedBox.square(
      dimension: size,
      child: HologramLightPaint(
        painter: (canvas, rect, pen) {
          final r = rect.deflate(size * 0.22);
          if (playing) {
            for (final x in [
              r.left + r.width * 0.25,
              r.right - r.width * 0.25,
            ]) {
              pen.line(
                canvas,
                Path()
                  ..moveTo(x, r.top)
                  ..lineTo(x, r.bottom),
                color,
                width: 2,
                cap: StrokeCap.round,
              );
            }
          } else {
            pen.line(
              canvas,
              Path()
                ..moveTo(r.left + r.width * 0.15, r.top)
                ..lineTo(r.right, r.center.dy)
                ..lineTo(r.left + r.width * 0.15, r.bottom)
                ..close(),
              color,
              width: 1.75,
            );
          }
        },
      ),
    );
  }
}
