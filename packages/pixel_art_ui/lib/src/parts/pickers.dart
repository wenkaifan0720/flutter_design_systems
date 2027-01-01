import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';

/// A column of a [PixelWheelPicker].
///
/// {@category Forms}
typedef PixelWheelColumn = RawPickerColumn;

// A line of [style]'s words and [room] art pixels above and under it, at
// least [least]: a wheel's row, a ruler's figures.
int _lineArt(BuildContext context, TextStyle style, int room, int least) {
  final grid = PixelGrid.of(context);
  final line = TextPainter(
    text: TextSpan(
      text: RawWidgetsLocalizations.of(context).formatFigure(0),
      style: style,
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final art = math.max(least, grid.ceil(line.height) + 2 * room);
  line.dispose();
  return art;
}

/// Columns of values that turn when they are dragged, such as hours and
/// minutes.
///
/// The up and down arrow keys turn them too.
///
/// ```dart
/// PixelWheelPicker(columns: [PixelWheelColumn(itemCount: 24, itemLabel: (i) => '$i', semanticLabel: 'Hour')], selection: const [9], onChanged: (s) => setState(() => at = s))
/// ```
///
/// {@category Forms}
class PixelWheelPicker extends StatelessWidget {
  /// A picker with [columns] at [selection].
  const PixelWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.style,
  });

  /// The columns.
  final List<PixelWheelColumn> columns;

  /// The index of the chosen value in each column.
  final List<int> selection;

  /// Called with the new indexes; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many values of a column show at once.
  final int visibleItemCount;

  /// Its style, over [PixelThemeData.wheelPickerStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `overlayColor`, `textStyle`, `minimumSize` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.wheelPickerStyle];
    final rest = PixelStyleOf(layers, const {});
    final words = rest.text(theme.textTheme.body);
    final row = _lineArt(
      context,
      words,
      3,
      rest.artMinimumSize(grid)?.$2 ?? 16,
    );
    final extent = grid.art(row);
    final enabled = onChanged != null;
    return PixelPaint(
      painter: (canvas) {
        canvas.well(
          colors: c,
          effects: rest.relief(theme.relief),
          disabled: !enabled,
          fill: enabled ? rest.backgroundColor : null,
          edge: rest.sideColor,
        );
      },
      child: Padding(
        padding: EdgeInsets.all(grid.art(2)),
        child: Stack(
          children: [
            RawPicker(
              motion: theme.motion.travel(1),
              columns: (_) => columns,
              selection: selection,
              onChanged: onChanged,
              itemExtent: extent,
              visibleItemCount: visibleItemCount,
              // Flat rows, as a pixel screen scrolls a list.
              diameterRatio: 1000,
              perspective: 0.000001,
              squeeze: 1,
              semanticLabel: semanticLabel,
              itemBuilder: (context, item) => pixelLabel(
                Text(item.label),
                style: words,
                color: !enabled || !item.enabled
                    ? c.textFaint
                    : item.selected
                    ? rest.words(c.text)
                    : c.textMuted,
                alignment: AlignmentDirectional.center,
              ),
              columnBuilder: (context, details, wheel) {
                final look = PixelStyleOf(layers, details.states);
                final lit =
                    look.overlayColor?.resolve(details.states) ?? c.selection;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Center(
                        child: SizedBox(
                          width: double.infinity,
                          height: extent,
                          child: PixelFocusMark(
                            shown: details.states.contains(WidgetState.focused),
                            child: PixelPaint(
                              painter: (canvas) {
                                if (!enabled) return;
                                final w = canvas.width, h = canvas.height;
                                canvas
                                  ..rect(1, 0, w - 2, h, lit)
                                  ..rect(1, 0, 1, h, c.fill.face)
                                  ..rect(w - 2, 0, 1, h, c.fill.face);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    wheel,
                  ],
                );
              },
              layoutBuilder: (context, wheels) =>
                  Row(children: [for (final w in wheels) Expanded(child: w)]),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<int>('selection', selection));
  }
}

/// A colour picker: an area for saturation and brightness, a slider for the hue
/// and one for the opacity, and the colour with its hex code.
///
/// ```dart
/// PixelColorPicker(value: ink, onChanged: (c) => setState(() => ink = c))
/// ```
///
/// {@category Forms}
class PixelColorPicker extends StatefulWidget {
  /// A picker at [value].
  const PixelColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the new colour, also while dragging.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can be chosen too.
  final bool showAlpha;

  /// Its style, over [PixelThemeData.colorPickerStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `textStyle` and `minimumSize`.
  final PixelStyle? style;

  @override
  State<PixelColorPicker> createState() => _PixelColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('value', value));
  }
}

class _PixelColorPickerState extends State<PixelColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_moved);
  bool _syncing = false;

  void _moved() {
    if (_syncing) return;
    final next = _controller.color;
    if (next != widget.value) widget.onChanged(next);
    setState(() {});
  }

  @override
  void didUpdateWidget(PixelColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.color) {
      _syncing = true;
      _controller.value = HSVColor.fromColor(widget.value);
      _syncing = false;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_moved)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [widget.style, theme.colorPickerStyle];
    final rest = PixelStyleOf(layers, const {});
    final frame = rest.sideColor ?? c.well.edge;
    final tile = math.max(1, rest.artMinimumSize(grid)?.$1 ?? 6);
    Color checker(int x, int y) =>
        (x ~/ 2 + y ~/ 2).isEven ? c.well.face : c.well.band;
    // Where [length] is cut into whole tiles about [tile] wide: no sliver at
    // its end.
    List<int> cuts(int length) {
      final n = math.max(1, (length / tile).round());
      return [for (var i = 0; i <= n; i++) (i * length / n).round()];
    }

    // A framed strip of [cell]-wide tiles: [at] the colour at 0 to 1 along
    // it (over the checker where it is clear).
    Widget strip(Color Function(double t) at) => SizedBox(
      height: grid.art(10),
      child: PixelPaint(
        painter: (canvas) {
          final w = canvas.width, h = canvas.height;
          final inner = w - 2;
          final xs = cuts(inner);
          for (var i = 0; i + 1 < xs.length; i++) {
            final x = xs[i];
            final span = xs[i + 1] - x;
            final t = ((x + span / 2) / inner).clamp(0.0, 1.0);
            final ink = at(canvas.rtl ? 1 - t : t);
            for (var y = 1; y < h - 1; y += 2) {
              for (var dx = 0; dx < span; dx += 2) {
                canvas.rect(
                  1 + x + dx,
                  y,
                  math.min(2, span - dx),
                  math.min(2, h - 1 - y),
                  Color.alphaBlend(ink, checker(x + dx, y)),
                );
              }
            }
          }
          canvas.runs(PixelShape.box(w, h).outline(), frame);
        },
      ),
    );

    Widget ring(Set<WidgetState> states, Color fill) => Center(
      child: PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        child: SizedBox.square(
          dimension: grid.art(9),
          child: PixelPaint(
            painter: (canvas) {
              final round = PixelShape.box(9, 9, PixelCorners.circle(9));
              canvas
                ..shape(round, c.text)
                ..shape(round.inset(1), c.background)
                ..shape(round.inset(2), fill.withValues(alpha: 1));
            },
          ),
        ),
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: grid.art(160)),
      child: RawColorPicker(
        controller: _controller,
        showAlpha: widget.showAlpha,
        areaHeight: grid.art(90),
        areaBuilder: (context, area) => PixelPaint(
          painter: (canvas) {
            final w = canvas.width, h = canvas.height;
            final iw = w - 2, ih = h - 2;
            final xs = cuts(iw), ys = cuts(ih);
            for (var j = 0; j + 1 < ys.length; j++) {
              final y = ys[j], tall = ys[j + 1] - y;
              final v = 1 - (y + tall / 2) / ih;
              for (var i = 0; i + 1 < xs.length; i++) {
                final x = xs[i], wide = xs[i + 1] - x;
                final s = (x + wide / 2) / iw;
                canvas.rect(
                  1 + (canvas.rtl ? iw - x - wide : x),
                  1 + y,
                  wide,
                  tall,
                  HSVColor.fromAHSV(
                    1,
                    area.color.hue,
                    s.clamp(0, 1),
                    v.clamp(0, 1),
                  ).toColor(),
                );
              }
            }
            canvas.runs(PixelShape.box(w, h).outline(), frame);
          },
        ),
        areaThumbBuilder: (context, area) =>
            ring(area.states, area.color.toColor()),
        trackBuilder: (context, channel, color) => strip(
          (t) => channel == RawColorChannel.hue
              ? HSVColor.fromAHSV(1, t * 360, 1, 1).toColor()
              : color.withAlpha(t).toColor(),
        ),
        thumbBuilder: (context, states) => ring(states, _controller.color),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, part) in parts.indexed) ...[
              if (i > 0) const PixelGapY(4),
              part,
            ],
            const PixelGapY(6),
            Row(
              children: [
                SizedBox.square(
                  dimension: grid.art(14),
                  child: PixelPaint(
                    painter: (canvas) {
                      final w = canvas.width, h = canvas.height;
                      final ink = _controller.color;
                      for (var y = 1; y < h - 1; y += 2) {
                        for (var x = 1; x < w - 1; x += 2) {
                          canvas.rect(
                            x,
                            y,
                            math.min(2, w - 1 - x),
                            math.min(2, h - 1 - y),
                            Color.alphaBlend(ink, checker(x, y)),
                          );
                        }
                      }
                      canvas.runs(PixelShape.box(w, h).outline(), frame);
                    },
                  ),
                ),
                const PixelGapX(4),
                pixelLabel(
                  Text(_controller.hex),
                  style: rest.text(theme.textTheme.body),
                  color: rest.words(c.text),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A ruler to drag, for choosing a number such as a weight.
///
/// The arrow keys move it by [step].
///
/// ```dart
/// PixelRulerPicker(value: kg, min: 30, max: 200, semanticLabel: 'Weight', onChanged: (v) => setState(() => kg = v))
/// ```
///
/// {@category Forms}
class PixelRulerPicker extends StatelessWidget {
  /// A ruler at [value].
  const PixelRulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.majorEvery = 10,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  });

  /// The value, between [min] and [max].
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// How much one step changes the value.
  final double step;

  /// How many steps are between two long marks. The long marks have numbers,
  /// unless these would be too close.
  final int majorEvery;

  /// Writes a value, such as "62.5 kg", also for a screen reader; the number
  /// when null.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// Its style, over [PixelThemeData.rulerPickerStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `overlayColor`, `textStyle` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.rulerPickerStyle];
    final enabled = onChanged != null;
    final caption = theme.textTheme.caption;
    final figures = _lineArt(context, caption, 0, 8);
    final scaleArt = 4 + 10 + 2 + figures + 3;
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) => format?.call(v, words) ?? words.formatFigure(v);
    // A number's width in whole art pixels, the room to the next with it.
    int wide(String number) {
      final line = TextPainter(
        text: TextSpan(text: number, style: caption),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      final art = grid.ceil(line.width) + 4;
      line.dispose();
      return art;
    }

    // A number at every so many long ticks, so the widest of the first four
    // and the last keeps clear of the next.
    final widest = [
      for (var i = 0; i < 4; i++)
        wide(written(math.min(max, min + i * majorEvery * step))),
      wide(written(max)),
    ].reduce(math.max);
    final every = (widest / (4 * majorEvery)).ceil();
    bool numbered(RawRulerTickDetails tick) =>
        tick.isMajor &&
        ((tick.value - min) / (step * majorEvery)).round() % every == 0;
    // Half the scale's length, as laid out: a number its ends would cut is
    // left out.
    var room = double.infinity;
    bool whole(RawRulerTickDetails tick) =>
        tick.distance.abs() + grid.art(wide(tick.label)) / 2 <= room;
    return RawRulerPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      majorEvery: majorEvery,
      spacing: grid.art(4),
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      tickBuilder: (context, tick) {
        final ink = !enabled
            ? c.textFaint
            : PixelStyleOf(layers, const {}).glyph(c.textMuted);
        return SizedBox(
          height: grid.art(scaleArt),
          child: Column(
            children: [
              const PixelGapY(4),
              SizedBox(
                width: grid.art(1),
                height: grid.art(tick.isMajor ? 10 : 5),
                child: PixelPaint(
                  painter: (canvas) => canvas.rect(0, 0, 1, canvas.height, ink),
                ),
              ),
              if (numbered(tick) && whole(tick)) ...[
                const PixelGapY(2),
                // A number wider than its tick's slot stands past it whole.
                OverflowBox(
                  maxWidth: double.infinity,
                  fit: OverflowBoxFit.deferToChild,
                  child: pixelLabel(
                    Text(tick.label),
                    style: caption,
                    color: enabled ? c.textMuted : c.textFaint,
                    alignment: AlignmentDirectional.center,
                  ),
                ),
              ],
            ],
          ),
        );
      },
      builder: (context, details, scale) {
        final look = PixelStyleOf(layers, details.states);
        final pointer =
            look.overlayColor?.resolve(details.states) ?? c.fill.face;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            pixelLabel(
              Text(details.label),
              style: look.text(theme.textTheme.title),
              color: enabled ? look.words(c.text) : c.textFaint,
              alignment: AlignmentDirectional.center,
            ),
            const PixelGapY(3),
            PixelFocusMark(
              shown: details.states.contains(WidgetState.focused),
              child: PixelPaint(
                painter: (canvas) => canvas.well(
                  colors: c,
                  effects: look.relief(theme.relief),
                  hovered: details.states.contains(WidgetState.hovered),
                  disabled: !enabled,
                  error: details.states.contains(WidgetState.error),
                  fill: enabled ? look.backgroundColor : null,
                  edge: look.sideColor,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: grid.art(2)),
                  child: SizedBox(
                    height: grid.art(scaleArt),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: LayoutBuilder(
                            builder: (context, box) {
                              room = box.maxWidth / 2;
                              return scale;
                            },
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: PixelPaint(
                              painter: (canvas) {
                                if (!enabled) return;
                                final w = canvas.width;
                                // The notch: a step pyramid pointing down,
                                // and its line to the scale.
                                final mid = w ~/ 2;
                                canvas
                                  ..rect(mid - 2, 0, 5, 1, pointer)
                                  ..rect(mid - 1, 1, 3, 1, pointer)
                                  ..rect(mid, 2, 1, 12, pointer);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A dial to turn, for choosing a number such as a temperature.
///
/// The arrow keys move it by [step].
///
/// ```dart
/// PixelDialPicker(value: heat, min: 10, max: 30, step: 0.5, semanticLabel: 'Temperature', onChanged: (v) => setState(() => heat = v))
/// ```
///
/// {@category Forms}
class PixelDialPicker extends StatelessWidget {
  /// A dial at [value].
  const PixelDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.tickCount = 5,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  });

  /// The value, between [min] and [max].
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// How much one step changes the value.
  final double step;

  /// How many marks are around the dial, with both ends.
  final int tickCount;

  /// Writes a value, such as "21.5°", also for a screen reader; the number when
  /// null.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// Its style, over [PixelThemeData.dialPickerStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `overlayColor`, `textStyle`, `minimumSize` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.dialPickerStyle];
    final enabled = onChanged != null;
    final size = PixelStyleOf(layers, const {}).artMinimumSize(grid)?.$1 ?? 64;
    // The raw dial's box is the square alone, at the start of the room it
    // is given: a press is read round the knob's middle.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(
        dimension: grid.art(size),
        child: RawDialPicker(
          value: value,
          onChanged: onChanged,
          min: min,
          max: max,
          step: step,
          tickCount: tickCount,
          format: format,
          semanticLabel: semanticLabel,
          onChangeStart: onChangeStart,
          onChangeEnd: onChangeEnd,
          builder: (context, dial) {
            final look = PixelStyleOf(layers, dial.states);
            final ramp = look.ramp(c.surface);
            final lit = look.overlayColor?.resolve(dial.states) ?? c.fill.face;
            final pressed =
                dial.states.contains(WidgetState.dragged) ||
                dial.states.contains(WidgetState.pressed);
            // The dial's box is the dial alone: a press is read round its middle.
            return PixelFocusMark(
              shown: dial.states.contains(WidgetState.focused),
              child: SizedBox.square(
                dimension: grid.art(size),
                child: PixelPaint(
                  painter: (canvas) {
                    final d = canvas.width;
                    final mid = (d - 1) / 2;
                    // The track: one art pixel a step round the arc, lit up
                    // to the value.
                    final r = d / 2 - 2;
                    final seen = <(int, int)>{};
                    final around = (dial.sweepAngle.abs() * r * 2).ceil();
                    for (var i = 0; i <= around; i++) {
                      final a = dial.startAngle + dial.sweepAngle * i / around;
                      final x = (mid + r * math.cos(a)).round();
                      final y = (mid + r * math.sin(a)).round();
                      if (!seen.add((x, y))) continue;
                      final on =
                          enabled &&
                          (dial.sweepAngle >= 0
                              ? a <= dial.valueAngle + 1e-9
                              : a >= dial.valueAngle - 1e-9);
                      canvas.rect(x, y, 1, 1, on ? lit : c.textFaint);
                    }
                    // The ticks: a notch outside the track at each.
                    for (final tick in dial.ticks) {
                      final a = dial.angleOf(tick.value);
                      final x = (mid + (r + 2) * math.cos(a)).round();
                      final y = (mid + (r + 2) * math.sin(a)).round();
                      canvas.rect(x, y, 1, 1, c.textMuted);
                    }
                    // The knob: a round key, lit from the top start.
                    final k = (d * 0.62).round() | 1;
                    final o = (d - k) ~/ 2;
                    final knob = PixelShape.box(k, k, PixelCorners.circle(k));
                    canvas.shape(
                      knob,
                      !enabled
                          ? c.well.face
                          : pressed
                          ? ramp.shade
                          : dial.states.contains(WidgetState.hovered)
                          ? Color.lerp(ramp.face, ramp.light, 0.5)!
                          : ramp.face,
                      dx: o,
                      dy: o,
                    );
                    if (enabled &&
                        look.relief(theme.relief).bevels &&
                        !pressed) {
                      final (light, shade) = knob.erode().bevel(
                        rtl: canvas.rtl,
                      );
                      canvas
                        ..runs(light, ramp.light, dx: o, dy: o)
                        ..runs(shade, ramp.shade, dx: o, dy: o);
                    }
                    canvas.runs(
                      knob.outline(),
                      enabled ? ramp.edge : c.textFaint,
                      dx: o,
                      dy: o,
                    );
                    // The nib: a line of pixels out from the knob's rim, at
                    // the value. Inside the rim it would lie on the words.
                    final a = dial.valueAngle;
                    final inner = k / 2 + 1, outer = k / 2 + 4;
                    for (var t = inner; t <= outer; t += 0.5) {
                      canvas.rect(
                        (mid + t * math.cos(a) - 0.5).round(),
                        (mid + t * math.sin(a) - 0.5).round(),
                        2,
                        2,
                        enabled ? lit : c.textFaint,
                      );
                    }
                  },
                  // The value, in the knob's middle: it steps down to stay
                  // inside the rim, then takes a line a word.
                  child: Center(
                    child: SizedBox(
                      width: grid.art((size * 0.62 * 0.86).floor()),
                      child: PixelText(
                        dial.label,
                        fit: true,
                        textAlign: TextAlign.center,
                        style: look
                            .text(theme.textTheme.title)
                            .copyWith(
                              color: enabled ? look.words(c.text) : c.textFaint,
                            ),
                      ),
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
