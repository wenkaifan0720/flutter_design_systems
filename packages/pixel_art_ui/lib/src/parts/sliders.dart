import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'charts.dart' show pixelSeriesRamps;
import 'part_inks.dart';
import 'common.dart';
import 'focus.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A range's two ends.
///
/// {@category Forms}
typedef PixelRangeValues = RawRangeValues;

/// A slider with two thumbs, to choose a range.
///
/// ```dart
/// PixelRangeSlider(
///   values: price,
///   max: 100,
///   divisions: 20,
///   startLabel: 'Lowest price',
///   endLabel: 'Highest price',
///   onChanged: (v) => setState(() => price = v),
/// )
/// ```
///
/// {@category Forms}
class PixelRangeSlider extends StatelessWidget {
  /// A range slider at [values].
  const PixelRangeSlider({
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

  /// The start and the end of the range.
  final PixelRangeValues values;

  /// Called with the new values while a thumb moves; null disables it.
  final ValueChanged<PixelRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; when null, any value can be chosen.
  final int? divisions;

  /// The least distance between the two values.
  final double minGap;

  /// Called with the range when the user starts to change it.
  final ValueChanged<PixelRangeValues>? onChangeStart;

  /// Called with the range when the user is done.
  final ValueChanged<PixelRangeValues>? onChangeEnd;

  /// The name of the first thumb for a screen reader; in the app's language
  /// when null.
  final String? startLabel;

  /// The name of the second thumb for a screen reader; in the app's language
  /// when null.
  final String? endLabel;

  /// Writes a value for a screen reader, such as with a unit.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [PixelThemeData.sliderStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.sliderStyle];
    final relief = PixelStyleOf(layers, const {}).relief(theme.relief);
    return SizedBox(
      height: grid.art(14),
      child: RawRangeSlider(
        values: values,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        minGap: minGap,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        startLabel: startLabel,
        endLabel: endLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        thumbSize: Size(grid.art(10), grid.art(14)),
        trackBuilder: (context, track) => PixelPaint(
          painter: (canvas) {
            final off = !track.enabled;
            final ty = (canvas.height - 5) ~/ 2;
            // Half a thumb at each end.
            const inset = 5;
            canvas.well(
              colors: c,
              effects: relief,
              corner: PixelCorners.small,
              y: ty,
              h: 5,
              disabled: off,
            );
            final span = canvas.width - 2 * inset;
            final from = inset + (span * track.start).round();
            final to = inset + (span * track.end).round();
            if (!off && to > from) {
              final fill = PixelStyleOf(layers, const {}).ramp(c.fill);
              canvas.startRect(from, ty + 1, to - from, 3, fill.face);
              if (relief.bevels) {
                canvas.startRect(from, ty + 1, to - from, 1, fill.light);
              }
            } else if (to > from) {
              // Off: the span still shows, in a denser dither.
              canvas.dither(
                canvas.rtl ? canvas.width - to : from,
                ty + 1,
                to - from,
                3,
                c.textFaint,
                8,
              );
            }
            final marks = divisions != null && divisions! <= 12
                ? divisions!
                : 4;
            for (var i = 0; i <= marks; i++) {
              canvas.rect(
                inset + (span * i / marks).round(),
                canvas.height - 1,
                1,
                1,
                c.textFaint,
              );
            }
          },
        ),
        thumbBuilder: (context, index, states) {
          final off = states.contains(WidgetState.disabled);
          final held =
              states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.dragged);
          final hovered = states.contains(WidgetState.hovered);
          final look = PixelStyleOf(layers, states);
          return PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            insets: const EdgeInsets.only(top: 2, bottom: 2),
            child: PixelPaint(
              size: (10, 14),
              painter: (canvas) {
                final t = PixelShape.box(10, 10, PixelCorners.large);
                final r = c.surface;
                final face = off
                    ? c.well.face
                    : held
                    ? r.shade
                    : hovered
                    ? Color.lerp(r.light, r.face, 0.5)!
                    : (c.isDark ? const Color(0xFFF4F4FF) : r.light);
                canvas.shape(t, face, dy: 2);
                if (look.relief(theme.relief).bevels && !off) {
                  final (light, shade) = t.erode().bevel(rtl: canvas.rtl);
                  canvas
                    ..runs(light, const Color(0xFFFFFFFF), dy: 2)
                    ..runs(
                      shade,
                      c.isDark ? const Color(0xFFB8BCE0) : c.well.band,
                      dy: 2,
                    );
                }
                canvas.runs(
                  t.outline(),
                  off ? c.textFaint : look.outline(c.well.edge),
                  dy: 2,
                );
                if (held) {
                  canvas.shape(
                    PixelShape.box(2, 2),
                    look.ramp(c.fill).face,
                    dx: 4,
                    dy: 6,
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PixelRangeValues>('values', values))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}

const _starRows = [
  '.....#.....',
  '.....#.....',
  '....###....',
  '....###....',
  '###########',
  '.#########.',
  '..#######..',
  '..#######..',
  '.####.####.',
  '.###...###.',
  '.#.......#.',
];

bool _starAt(int x, int y) =>
    y >= 0 && y < 11 && x >= 0 && x < 11 && _starRows[y][x] == '#';

// The star's first [columns] columns: all of it, or its edge alone.
PixelBitmap _star(int columns, {required bool edge}) => PixelBitmap([
  for (var y = 0; y < 11; y++)
    [
      for (var x = 0; x < 11; x++)
        x < columns &&
                _starAt(x, y) &&
                (!edge ||
                    !(_starAt(x - 1, y) &&
                        _starAt(x + 1, y) &&
                        _starAt(x, y - 1) &&
                        _starAt(x, y + 1)))
            ? '#'
            : '.',
    ].join(),
]);

final List<PixelBitmap> _starFaces = [
  for (var n = 0; n <= 11; n++) _star(n, edge: false),
];
final List<PixelBitmap> _starEdges = [
  for (var n = 0; n <= 11; n++) _star(n, edge: true),
];

/// A rating with stars, to choose or only to show.
///
/// A press, a drag or the arrow keys set it.
///
/// ```dart
/// PixelRating(value: stars, onChanged: (v) => setState(() => stars = v), semanticLabel: 'Your rating')
/// ```
///
/// {@category Forms}
class PixelRating extends StatelessWidget {
  /// A rating of [value] out of [count] stars.
  const PixelRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The number of filled stars. A part of a star is shown too, such as for an
  /// average.
  final double value;

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The number of all stars.
  final int count;

  /// Whether half stars can be given.
  final bool allowHalf;

  /// Whether it only shows [value].
  final bool readOnly;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PixelThemeData.ratingStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.ratingStyle];
    // The star the brackets sit on: the last one filled.
    final marked = value <= 0 ? 0 : (value.ceil() - 1).clamp(0, count - 1);
    return RawRating(
      value: value,
      onChanged: onChanged,
      itemCount: count,
      allowHalf: allowHalf,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: readOnly || onChanged == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      layoutBuilder: (context, items) =>
          Row(mainAxisSize: MainAxisSize.min, children: items),
      itemBuilder: (context, item) {
        final look = PixelStyleOf(layers, item.states);
        final ramp = look.ramp(c.warning);
        final off = item.states.contains(WidgetState.disabled);
        final held = item.states.contains(WidgetState.pressed);
        final lit = (11 * item.fill).round().clamp(0, 11);
        return PixelFocusMark(
          shown:
              item.states.contains(WidgetState.focused) && item.index == marked,
          gap: 0,
          child: PixelPaint(
            size: (13, 13),
            painter: (canvas) {
              final y = held ? 2 : 1;
              final rtl = canvas.rtl;
              canvas
                ..bitmap(_starFaces[11], 1, y, c.well.face, mirror: rtl)
                ..bitmap(
                  _starEdges[11],
                  1,
                  y,
                  off ? c.textFaint : look.outline(c.textMuted),
                  mirror: rtl,
                );
              if (lit > 0) {
                final face = off
                    ? (c.isDark
                          ? Color.lerp(c.textFaint, c.background, 0.5)!
                          : c.textFaint)
                    : (item.isPreview ? ramp.light : ramp.face);
                canvas
                  ..bitmap(_starFaces[lit], 1, y, face, mirror: rtl)
                  ..bitmap(
                    _starEdges[lit],
                    1,
                    y,
                    // In dark mode a status ramp's edge is as dark as the page:
                    // the star keeps the outline of an unlit one.
                    off
                        ? (c.isDark ? c.textFaint : c.textMuted)
                        : (c.isDark ? look.outline(c.textMuted) : ramp.edge),
                    mirror: rtl,
                  );
                if (look.relief(theme.relief).bevels && !off && lit >= 6) {
                  canvas.rect(rtl ? 7 : 5, y + 3, 1, 2, ramp.light);
                }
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

/// A value in a known range, such as the space used on a disk. With [low] or
/// [high] its colour shows whether the value is good.
///
/// For the progress of a task, use a `PixelProgressBar`.
///
/// ```dart
/// PixelMeter(value: 0.82, high: 0.8, optimum: 0.2, semanticLabel: 'Disk used')
/// ```
///
/// {@category Feedback}
class PixelMeter extends StatelessWidget {
  /// A meter at [value] between [min] and [max].
  const PixelMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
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

  /// A meter of several [parts], each in its own colour, with a name and an
  /// amount below. Pointing at a part, tapping it or using the arrow keys
  /// highlights it.
  ///
  /// ```dart
  /// PixelMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const PixelMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null,
       semanticValue = null;

  /// The parts; null for a meter with one [value].
  final List<RawMeterPart>? parts;

  /// The value of the whole. When it is null or less than the sum of the
  /// [parts], the sum is the whole.
  final double? total;

  /// The label for what is left of [total], such as "Free"; null for none.
  final String? freeLabel;

  /// Writes one of the values in [parts], such as with a unit; as a plain
  /// number when null.
  final String Function(double value)? formatValue;

  /// Whether the names and values of [parts] are listed below the bar.
  final bool legend;

  /// Called with the index of the picked part, which is the length of [parts]
  /// for what is left, and with null when none is picked.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value; outside [min] and [max] it is shown at the end.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Below this the value is low; null for no such limit.
  final double? low;

  /// Above this the value is high; null for no such limit.
  final double? high;

  /// The best value. It decides whether low or high is good; the middle when
  /// null.
  final double? optimum;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value for a screen reader; when null, a percentage of the scale.
  final String? semanticValue;

  /// Its style, over [PixelThemeData.meterStyle].
  ///
  /// Uses only `backgroundColor`, `minimumSize` and `slots`.
  final PixelStyle? style;

  int _band(double v) {
    final lo = low, hi = high;
    if (lo != null && v < lo) return 0;
    if (hi != null && v > hi) return 2;
    return 1;
  }

  /// The colours for the value; those of [PixelColors.fill] without [low] and
  /// [high].
  PixelRamp rampOf(PixelColors colors) {
    if (low == null && high == null) return colors.fill;
    final best = optimum ?? (min + max) / 2;
    return switch ((_band(best) - _band(value)).abs()) {
      0 => colors.success,
      1 => colors.warning,
      _ => colors.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.meterStyle], const {});
    final ramp = look.ramp(rampOf(c));
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return Semantics(
      container: true,
      label: semanticLabel,
      value:
          semanticValue ??
          RawWidgetsLocalizations.of(context).formatPercent(fraction),
      child: PixelPaint(
        minSize: look.artMinimumSize(grid) ?? (27, 9),
        painter: (canvas) {
          canvas.well(
            colors: c,
            effects: look.relief(theme.relief),
            corner: PixelCorners.small,
          );
          // Blocks three wide, a pixel apart, a pixel inside the well.
          final room = canvas.width - 4;
          final blocks = (room + 1) ~/ 4;
          final lit = (blocks * fraction).round();
          final x0 = 2 + (room - (blocks * 4 - 1)) ~/ 2;
          for (var i = 0; i < blocks; i++) {
            final x = x0 + i * 4;
            if (i < lit) {
              canvas.startRect(x, 2, 3, canvas.height - 4, ramp.face);
              if (look.relief(theme.relief).bevels) {
                canvas.startRect(x, 2, 3, 1, ramp.light);
              }
            } else {
              canvas.startRect(x, 2, 3, canvas.height - 4, _unlit(c));
            }
          }
        },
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
      ..add(DoubleProperty('total', total, defaultValue: null));
  }
}

// A block that is out.
Color _unlit(PixelColors c) => Color.lerp(c.well.face, c.textMuted, 0.28)!;

// A part's ramp: shaded from its own colour, else its place's as a chart's.
PixelRamp _rampOf(PixelColors c, RawPartsMeterDetails details, int i) {
  final ramps = pixelSeriesRamps(c);
  final usual = ramps[i % ramps.length];
  final own = details.parts[i].color;
  return own == null
      ? usual
      : PixelRamp.shaded(own, onFace: usual.onFace, edge: usual.edge);
}

// How dense the blocks of each part are drawn.
List<int> _levelsOf(PixelColors c, RawPartsMeterDetails details) =>
    pixelPartLevels([
      for (var i = 0; i < details.parts.length; i++)
        _rampOf(c, details, i).face,
    ]);

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final PixelMeter meter;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([meter.style, theme.meterStyle], const {});
    final relief = look.relief(theme.relief);
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: theme.motion.travel(3),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: PixelFocusMark(
              shown: details.states.contains(WidgetState.focused),
              child: PixelPaint(
                minSize: look.artMinimumSize(grid) ?? (30, 13),
                painter: (canvas) => _paint(canvas, c, relief, details),
              ),
            ),
          ),
          if (meter.legend) ...[const PixelGapY(3), _legend(context, details)],
        ],
      ),
    );
  }

  // Blocks three wide, a pixel apart, as a meter's; the least part has one.
  void _paint(
    PixelCanvas canvas,
    PixelColors c,
    PixelRelief relief,
    RawPartsMeterDetails details,
  ) {
    canvas.well(colors: c, effects: relief, corner: PixelCorners.small);
    final room = canvas.width - 4;
    final blocks = (room + 1) ~/ 4;
    final x0 = 2 + (room - (blocks * 4 - 1)) ~/ 2;
    final active = details.active;
    final levels = _levelsOf(c, details);
    // The part of each block; what no part has is free.
    final of = List<int>.filled(blocks, details.parts.length);
    var from = 0;
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final to = math.min(
        blocks,
        math.max(from + 1, ((part.start + part.share) * blocks).round()),
      );
      of.fillRange(from, to, i);
      from = to;
    }
    for (final (block, i) in of.indexed) {
      final x = x0 + block * 4;
      final free = i == details.parts.length;
      final lit = free ? active == i : active == null || active == i;
      final ramp = free ? null : _rampOf(c, details, i);
      if (lit && ramp != null && levels[i] < 16) {
        // Its ink in a dither, a whole line at its head and foot, so that a
        // block keeps its shape.
        final at = canvas.rtl ? canvas.width - x - 3 : x;
        pixelPartInk(canvas, at, 2, 3, canvas.height - 4, ramp.face, levels[i]);
        canvas
          ..startRect(x, 2, 3, 1, ramp.face)
          ..startRect(x, canvas.height - 3, 3, 1, ramp.face);
        continue;
      }
      canvas.startRect(
        x,
        2,
        3,
        canvas.height - 4,
        !lit ? _unlit(c) : (ramp?.face ?? c.textMuted),
      );
      if (lit && ramp != null && relief.bevels) {
        canvas
          ..startRect(x, 2, 3, 1, ramp.light)
          ..startRect(x, canvas.height - 3, 3, 1, ramp.shade);
      }
      // A part that is out keeps a line of its colour at its foot.
      if (!lit && ramp != null) {
        canvas.startRect(x, canvas.height - 4, 3, 2, ramp.face);
      }
    }
  }

  Widget _legend(BuildContext context, RawPartsMeterDetails details) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final all = [...details.parts, ?details.free];
    final levels = _levelsOf(c, details);
    Widget row(int i) {
      final free = i == details.parts.length;
      final picked = details.active == i;
      final ink = free ? _unlit(c) : _rampOf(c, details, i).face;
      return RawPartsMeterItem(
        index: i,
        child: PixelPaint(
          minSize: (0, 16),
          painter: (canvas) {
            if (!picked) return;
            canvas.shape(
              PixelShape.box(canvas.width, canvas.height, PixelCorners.small),
              c.isDark
                  ? Color.lerp(c.surface.face, c.surface.light, .5)!
                  : c.well.shade,
            );
          },
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: RawTapTargets.of(context).sizeOn().height,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: grid.art(4),
                vertical: grid.art(2),
              ),
              child: Row(
                children: [
                  PixelPaint(
                    size: (7, 7),
                    painter: (canvas) {
                      canvas
                        ..rect(0, 0, 7, 7, c.edge)
                        ..rect(1, 1, 5, 5, c.well.face);
                      pixelPartInk(
                        canvas,
                        1,
                        1,
                        5,
                        5,
                        ink,
                        free ? 16 : levels[i],
                      );
                    },
                  ),
                  const PixelGapX(4),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: grid.art(4),
                      children: [
                        PixelText(
                          all[i].label,
                          style: theme.textTheme.body.copyWith(color: c.text),
                        ),
                        PixelText(
                          all[i].valueText,
                          style: theme.textTheme.body.copyWith(
                            color: picked ? c.text : c.textMuted,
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
        // The rows reach past the track at both sides, so that their marks and
        // values stand in line with its ends.
        const gap = 4, past = 4;
        final wide = grid.floor(box.maxWidth) + 2 * past;
        final two =
            wide >= (100 * PixelTheme.textScaleOf(context)).round() * 2 + gap;
        final across = two ? (wide - gap) ~/ 2 : wide;
        return OverflowBox(
          maxWidth: grid.art(wide),
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: grid.art(gap),
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: grid.art(across), child: row(i)),
            ],
          ),
        );
      },
    );
  }
}
