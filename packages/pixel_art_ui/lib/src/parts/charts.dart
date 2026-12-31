import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/fonts.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';
import 'part_inks.dart';
import 'sliders.dart';

/// Which touches and clicks pick a point of a chart.
///
/// {@category Data display}
typedef PixelChartInteraction = RawChartInteraction;

/// How a chart writes its values, such as with a unit or with decimals.
///
/// {@category Data display}
typedef PixelChartValueFormat = RawChartValueFormat;

/// A point in a chart, as the index of its series and its own.
///
/// {@category Data display}
typedef PixelChartPoint = RawChartPointRef;

/// Whether a number went up, went down or stayed the same.
///
/// {@category Data display}
typedef PixelStatTrend = RawStatTrend;

/// A series of a chart: a name and a value for each label.
///
/// {@category Data display}
@immutable
class PixelChartSeries {
  /// A series called [label], with [values].
  const PixelChartSeries(this.label, this.values, {this.ramp});

  /// The name, below the chart and beside a picked value.
  final String label;

  /// The values, one for each label; null leaves a gap.
  final List<double?> values;

  /// The colours; when null, the next ones of the theme.
  final PixelRamp? ramp;
}

/// A series of a [PixelScatterChart]: a name and its points.
///
/// {@category Data display}
@immutable
class PixelScatterSeries {
  /// A series called [label], with [points].
  const PixelScatterSeries(this.label, this.points, {this.ramp});

  /// The name, below the chart and beside a picked point.
  final String label;

  /// The points, each with an x and a y.
  final List<(double x, double y)> points;

  /// The colours; when null, the next ones of the theme.
  final PixelRamp? ramp;
}

/// A slice of a [PixelDonutChart].
///
/// {@category Data display}
@immutable
class PixelChartSlice {
  /// A slice labelled [label], worth [value].
  const PixelChartSlice(this.label, this.value, {this.ramp});

  /// The label.
  final String label;

  /// The value. The slice is as large as its share of all values.
  final double value;

  /// The colours; when null, the next ones of the theme.
  final PixelRamp? ramp;
}

/// The colours for the series of a chart, in order. Not exported.
List<PixelRamp> pixelSeriesRamps(PixelColors c) => [
  c.fill,
  c.success,
  c.warning,
  c.info,
  c.danger,
];

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// The first of [ramp]'s face, shade and light that is easy to see on [ground];
/// [fallback] when none is.
Color _markInk(PixelRamp ramp, Color ground, Color fallback) =>
    _markInks([ramp], ground, fallback).single;

/// For each of [ramps] the first of its face, shade and light that is easy to
/// see on [ground] and unlike those before it, or else the first that is easy to
/// see; [fallback] when none is.
List<Color> _markInks(List<PixelRamp> ramps, Color ground, Color fallback) {
  final inks = <Color>[];
  for (final ramp in ramps) {
    final seen = [
      for (final colour in [ramp.face, ramp.shade, ramp.light])
        if (_contrast(colour, ground) >= 3) colour,
    ];
    inks.add(
      seen.firstWhere(
        (colour) => !inks.any((other) => pixelInksAlike(colour, other)),
        orElse: () => seen.firstOrNull ?? fallback,
      ),
    );
  }
  return inks;
}

Size _measure(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    maxLines: 1,
  )..layout();
  final size = painter.size;
  painter.dispose();
  return size;
}

Widget _words(
  String text,
  TextStyle style, {
  AlignmentGeometry alignment = Alignment.center,
}) => Align(
  alignment: alignment,
  child: PixelText(
    text,
    style: style,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.visible,
  ),
);

/// Calls [plot] for every art pixel of a line from one point to another.
void _line(int x0, int y0, int x1, int y1, void Function(int x, int y) plot) {
  final dx = (x1 - x0).abs();
  final dy = -(y1 - y0).abs();
  final sx = x0 < x1 ? 1 : -1;
  final sy = y0 < y1 ? 1 : -1;
  var error = dx + dy;
  var x = x0;
  var y = y0;
  while (true) {
    plot(x, y);
    if (x == x1 && y == y1) return;
    final twice = 2 * error;
    if (twice >= dy) {
      error += dy;
      x += sx;
    }
    if (twice <= dx) {
      error += dx;
      y += sy;
    }
  }
}

/// Draws a box pixel by pixel. [at] gives the colour of each, or null for none.
void _pixels(
  PixelCanvas canvas,
  int width,
  int height,
  Color? Function(int x, int y) at,
) {
  for (var y = 0; y < height; y++) {
    Color? run;
    var start = 0;
    for (var x = 0; x <= width; x++) {
      final colour = x < width ? at(x, y) : null;
      if (colour != run) {
        if (run != null) canvas.rect(start, y, x - start, 1, run);
        run = colour;
        start = x;
      }
    }
  }
}

/// The box of a chart: as wide as the space it has, and [height] art pixels
/// high.
Widget _chartBox(BuildContext context, int height, Widget child) {
  final grid = PixelGrid.of(context);
  return LayoutBuilder(
    builder: (context, constraints) {
      final bounded = constraints.maxWidth.isFinite;
      return Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: bounded ? null : 1,
        heightFactor: 1,
        child: SizedBox(
          width: bounded
              ? grid.floorExtent(constraints.maxWidth)
              : grid.art(160),
          // A shorter box takes the height too, in whole art pixels.
          height: math.min(
            grid.art(height),
            grid.floorExtent(constraints.maxHeight),
          ),
          child: child,
        ),
      );
    },
  );
}

/// The marks for points, one for each series, so that a series can be told from
/// another without its colour.
final List<PixelBitmap> _points = [
  PixelBitmap(const ['###', '###', '###']),
  PixelBitmap(const ['#####', '#...#', '#...#', '#...#', '#####']),
  PixelBitmap(const ['..#..', '..#..', '#####', '..#..', '..#..']),
  PixelBitmap(const ['#...#', '.#.#.', '..#..', '.#.#.', '#...#']),
  PixelBitmap(const ['..#..', '.###.', '#####', '.###.', '..#..']),
];

/// How dense the dots of an area are, one value for each series.
const List<int> _areaLevels = [5, 10, 2, 13];

void _point(PixelCanvas canvas, int series, int x, int y, Color ink) {
  final mark = _points[series % _points.length];
  canvas.bitmap(mark, x - mark.width ~/ 2, y - mark.height ~/ 2, ink);
}

/// The mark before a name in a legend.
class _Key {
  /// A square in [colour].
  _Key.swatch(Color colour, Color edge)
    : size = (5, 5),
      painter = ((canvas) => canvas
        ..rect(0, 0, 5, 5, edge)
        ..rect(1, 1, 3, 3, colour));

  /// A larger square in [colour] at [level], for things of one ink.
  _Key.dithered(Color colour, Color ground, Color edge, int level)
    : size = (7, 7),
      painter = ((canvas) {
        canvas
          ..rect(0, 0, 7, 7, edge)
          ..rect(1, 1, 5, 5, ground);
        pixelPartInk(canvas, 1, 1, 5, 5, colour, level);
      });

  /// Squares in [colours] on [ground], dithered where some are alike.
  static List<_Key> squares(List<Color> colours, Color ground, Color edge) {
    final levels = pixelPartLevels(colours);
    final whole = levels.every((level) => level == 16);
    return [
      for (final (i, colour) in colours.indexed)
        whole
            ? _Key.swatch(colour, edge)
            : _Key.dithered(colour, ground, edge, levels[i]),
    ];
  }

  /// The mark for the points of series [index].
  _Key.point(int index, Color ink)
    : size = (5, 5),
      painter = ((canvas) => _point(canvas, index, 2, 2, ink));

  /// The dots of the area of series [index].
  _Key.area(int index, Color ink, Color ground, Color edge)
    : size = (10, 7),
      painter = ((canvas) => canvas
        ..rect(0, 0, 10, 7, edge)
        ..rect(1, 1, 8, 5, ground)
        ..dither(1, 1, 8, 5, ink, _areaLevels[index % _areaLevels.length]));

  final (int, int) size;
  final PixelPainterCallback painter;
}

class _Legend extends StatelessWidget {
  const _Legend(this.entries, this.style);

  final List<(String label, _Key key)> entries;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return Wrap(
      // Wider than a word space at any text size, so a name of two words
      // stays one entry.
      spacing: math.max(
        grid.art(6),
        grid.ceilExtent(1.5 * (style.fontSize ?? 0)),
      ),
      runSpacing: grid.art(2),
      children: [
        for (final (label, key) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelPaint(size: key.size, painter: key.painter),
              const PixelGapX(2),
              Flexible(child: PixelText(label, style: style)),
            ],
          ),
      ],
    );
  }
}

/// The panel with the values of a picked point.
class _Readout extends StatelessWidget {
  const _Readout(this.title, this.lines, this.style);

  final String title;
  final List<(String label, Color? colour)> lines;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    return IgnorePointer(
      child: PixelPaint(
        painter: (canvas) => canvas
          ..rect(0, 0, canvas.width, canvas.height, c.edge)
          ..rect(1, 1, canvas.width - 2, canvas.height - 2, c.surface.face),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: grid.art(3),
            vertical: grid.art(2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty)
                PixelText(title, style: style.copyWith(color: c.text)),
              for (final (label, colour) in lines)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (colour != null) ...[
                      PixelPaint(
                        size: (3, 3),
                        painter: (canvas) => canvas.rect(0, 0, 3, 3, colour),
                      ),
                      const PixelGapX(2),
                    ],
                    Flexible(
                      child: PixelText(
                        label,
                        style: style.copyWith(color: c.text),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Mark { line, area, bar, scatter }

class _Plot extends StatelessWidget {
  const _Plot({
    required this.mark,
    required this.series,
    required this.ramps,
    required this.semanticLabel,
    required this.height,
    this.labels,
    this.horizontal = false,
    this.interaction = RawChartInteraction.tapAndDrag,
    this.valueFormat,
    this.formatX,
    this.semanticSummary,
    this.emptyLabel,
    this.onActivePointChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  final _Mark mark;
  final List<RawChartSeries> series;
  final List<PixelRamp?> ramps;
  final String semanticLabel;
  final int height;
  final List<String>? labels;
  final bool horizontal;
  final RawChartInteraction interaction;
  final RawChartValueFormat? valueFormat;
  final String Function(double value)? formatX;
  final String? semanticSummary;
  final String? emptyLabel;
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;
  final FocusNode? focusNode;
  final bool autofocus;
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final l = RawWidgetsLocalizations.of(context);
    final look = PixelStyleOf([style, theme.chartStyle], const {});
    final axis = look
        .text(theme.textTheme.caption)
        .copyWith(color: look.words(c.textMuted));
    final ground = c.well.face;
    final defaults = pixelSeriesRamps(c);
    final colours = [
      for (var i = 0; i < series.length; i++)
        ramps[i] ?? defaults[i % defaults.length],
    ];
    final inks = _markInks(colours, ground, c.text);
    final levels = pixelPartLevels([for (final ramp in colours) ramp.face]);
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);

    if (series.every((s) => s.points.every((p) => p.y == null))) {
      final words = emptyLabel ?? l.noResultsLabel;
      return Semantics(
        container: true,
        label: [semanticLabel, words].join(l.listSeparator),
        child: ExcludeSemantics(
          child: _chartBox(
            context,
            height,
            PixelPaint(
              painter: (canvas) => canvas.well(
                colors: c,
                effects: look.relief(theme.relief),
                corner: PixelCorners.small,
              ),
              child: Center(child: PixelText(words, style: axis)),
            ),
          ),
        ),
      );
    }

    final names = labels;
    final count = names?.length ?? 0;
    final lineArt = grid.ceil(
      _measure(
        context,
        RawWidgetsLocalizations.of(context).formatDecimal(0),
        axis,
      ).height,
    );
    final line = grid.art(lineArt);
    // Bars as rows: their names stand in a column at the reading start.
    final nameArt = horizontal && names != null
        ? math.min(
            // Seven ems at most, whatever the text size.
            grid.ceil(7 * (axis.fontSize ?? 0)),
            names.fold<int>(
              0,
              (w, s) =>
                  math.max(w, grid.ceil(_measure(context, s, axis).width)),
            ),
          )
        : 0;
    final padding = horizontal
        ? EdgeInsetsDirectional.only(
            start: grid.art(3 + nameArt + 3),
            top: grid.art(4),
            end: grid.art(10),
            bottom: grid.art(3 + lineArt + 3),
          )
        : EdgeInsetsDirectional.only(
            start: grid.art(3),
            top: grid.art(3 + (lineArt + 1) ~/ 2),
            end: grid.art(7),
            bottom: grid.art(3 + lineArt + 3),
          );
    // Bars as rows grow to keep every name: a row is never thinner than its
    // words.
    final tall = horizontal && names != null
        ? math.max(height, count * (lineArt + 2) + 4 + 3 + lineArt + 3)
        : height;
    final direction = Directionality.of(context);

    final chart = RawChart(
      semanticLabel: semanticLabel,
      semanticSummary: semanticSummary,
      series: series,
      xAxis: mark == _Mark.bar ? RawChartXAxis.band : RawChartXAxis.linear,
      categories: mark == _Mark.bar ? names : null,
      direction: horizontal ? Axis.vertical : Axis.horizontal,
      picking: mark == _Mark.scatter
          ? RawChartPicking.nearest
          : RawChartPicking.alongX,
      interaction: interaction,
      formatX: names == null
          ? formatX
          : (x) {
              final i = x.round();
              return i >= 0 && i < count ? names[i] : '';
            },
      valueFormat: valueFormat,
      tickCount: 4,
      yLabelGutter: horizontal
          ? null
          : (ticks) => grid.ceilExtent(
              RawScaleTick.widestLabel(
                    ticks,
                    style: axis,
                    textDirection: direction,
                  ) +
                  grid.art(3),
            ),
      padding: padding,
      focusNode: focusNode,
      autofocus: autofocus,
      onActivePointChanged: onActivePointChanged,
      motion: theme.motion.travel(4),
      builder: (context, d) {
        int a(double v) => (v / u).round();
        final rtl = d.textDirection == TextDirection.rtl;
        final plot = d.plotArea;
        final pl = a(plot.left);
        final pt = a(plot.top);
        final pr = a(plot.right);
        final pb = a(plot.bottom);
        final active = d.active;
        final zero = a(d.y.map(0.0.clamp(d.y.min, d.y.max)));
        bool picked(int si, int i) =>
            active != null &&
            active.index == i &&
            (active.series == si || mark == _Mark.line || mark == _Mark.area);

        void paint(PixelCanvas canvas) {
          canvas.well(
            colors: c,
            effects: look.relief(theme.relief),
            corner: PixelCorners.small,
          );
          void across(int x, int y, int w, Color colour) {
            for (var i = 0; i < w; i += 2) {
              canvas.rect(x + i, y, 1, 1, colour);
            }
          }

          void down(int x, int y, int h, Color colour) {
            for (var i = 0; i < h; i += 2) {
              canvas.rect(x, y + i, 1, 1, colour);
            }
          }

          // The scale's rules, dotted; the floor, solid.
          for (final tick in d.yTicks) {
            final p = a(tick.position);
            if (p == zero) continue;
            if (horizontal) {
              down(p, pt, pb - pt, c.textFaint);
            } else {
              across(pl, p, pr - pl, c.textFaint);
            }
          }
          if (horizontal) {
            canvas.rect(zero, pt, 1, pb - pt, c.textMuted);
          } else {
            canvas.rect(pl, zero, pr - pl, 1, c.textMuted);
          }

          if (mark == _Mark.bar) {
            final band = d.x as RawBandScale;
            final n = d.series.length;
            final room = math.max(n, a(band.bandwidth.abs()));
            final each = ((room - (n - 1)) ~/ n).clamp(1, 12);
            final group = each * n + (n - 1);
            // A block: the series colour inside the theme's outline, its
            // four corners square. It is dithered at a [level] under 16.
            void block(
              int x,
              int y,
              int w,
              int h,
              Color face,
              Color ink,
              int level,
            ) {
              if (w > 2 && h > 2) {
                canvas
                  ..rect(x, y, w, h, c.edge)
                  ..rect(x + 1, y + 1, w - 2, h - 2, ground);
                pixelPartInk(canvas, x + 1, y + 1, w - 2, h - 2, face, level);
              } else {
                canvas.rect(x, y, w, h, ink);
              }
            }

            for (final (si, s) in d.series.indexed) {
              for (final (i, p) in s.points.indexed) {
                final v = p.y;
                if (v == null) continue;
                final slot = rtl && !horizontal ? n - 1 - si : si;
                final at = a(d.x.map(p.x)) - group ~/ 2 + slot * (each + 1);
                final lit = picked(si, i);
                final face = lit ? c.focus : colours[si].face;
                final ink = lit ? c.focus : inks[si];
                final level = lit ? 16 : levels[si];
                final end = a(d.y.map(v));
                if (end == zero) {
                  // Nothing: a stub on the floor, a pixel of the colour.
                  if (horizontal) {
                    canvas.rect(rtl ? zero - 1 : zero + 1, at, 1, each, ink);
                  } else {
                    canvas.rect(at, zero - 1, each, 1, ink);
                  }
                  continue;
                }
                final from = end < zero ? end : zero + 1;
                final length = (end - zero).abs();
                if (horizontal) {
                  block(from, at, length, each, face, ink, level);
                } else {
                  block(at, from, each, length, face, ink, level);
                }
              }
            }
            return;
          }

          final cursor = d.activePosition;
          if (cursor != null && mark != _Mark.scatter) {
            down(a(cursor.dx), pt, pb - pt, c.textMuted);
          }
          for (final (si, s) in d.series.indexed) {
            final ink = inks[si];
            final points = [
              for (final p in s.points)
                p.y == null ? null : (a(d.x.map(p.x)), a(d.y.map(p.y!))),
            ];
            if (mark != _Mark.scatter) {
              final tops = <int, int>{};
              for (var i = 1; i < points.length; i++) {
                final from = points[i - 1];
                final to = points[i];
                if (from == null || to == null) continue;
                _line(from.$1, from.$2, to.$1, to.$2, (x, y) {
                  canvas.rect(x, y, 1, 1, ink);
                  final top = tops[x];
                  if (top == null || y < top) tops[x] = y;
                });
              }
              if (mark == _Mark.area) {
                // Under the line, a dither of its colour down to the floor.
                tops.forEach((x, y) {
                  if (zero - y - 1 > 0) {
                    canvas.dither(
                      x,
                      y + 1,
                      1,
                      zero - y - 1,
                      ink,
                      _areaLevels[si % _areaLevels.length],
                    );
                  }
                });
              }
            }
            final spaced =
                points.length < 2 || (pr - pl) / (points.length - 1) >= 6;
            for (final (i, p) in points.indexed) {
              if (p == null) continue;
              if (picked(si, i)) {
                canvas
                  ..rect(p.$1 - 2, p.$2 - 2, 5, 5, c.edge)
                  ..rect(p.$1 - 1, p.$2 - 1, 3, 3, c.focus);
              } else if (mark == _Mark.scatter ||
                  (mark == _Mark.line && spaced)) {
                _point(canvas, si, p.$1, p.$2, ink);
              }
            }
          }
        }

        Widget at(double left, double top, double width, Widget child) =>
            Positioned(
              left: grid.art(a(left)),
              top: grid.art(a(top)),
              width: width,
              height: line,
              child: child,
            );
        final children = <Widget>[
          Positioned.fill(
            child: PixelPaint(painter: paint, child: const SizedBox.expand()),
          ),
        ];
        // The value scale's figures.
        final widest = d.yTicks.fold<double>(
          0,
          (w, t) => math.max(w, _measure(context, t.label, axis).width),
        );
        // Figures that would run into each other step aside: every second,
        // every third.
        final gap = d.yTicks.length < 2
            ? double.infinity
            : (d.yTicks[1].position - d.yTicks[0].position).abs();
        if (horizontal) {
          final cell = grid.ceilExtent(widest);
          final each = math.max(1, ((cell + grid.art(2)) / gap).ceil());
          for (final (i, tick) in d.yTicks.indexed) {
            if (i % each != 0) continue;
            children.add(
              at(
                (tick.position - cell / 2).clamp(
                  grid.art(3),
                  math.max(grid.art(3), d.size.width - cell - grid.art(3)),
                ),
                plot.bottom + grid.art(2),
                cell,
                _words(tick.label, axis),
              ),
            );
          }
          if (names != null) {
            final every = math.max(
              1,
              (line / math.max(1, (d.x as RawBandScale).step.abs())).ceil(),
            );
            for (var i = 0; i < count; i += every) {
              children.add(
                at(
                  rtl ? d.size.width - grid.art(3 + nameArt) : grid.art(3),
                  d.x.map(i.toDouble()) - line / 2,
                  grid.art(nameArt),
                  _words(
                    names[i],
                    axis,
                    alignment: AlignmentDirectional.centerEnd,
                  ),
                ),
              );
            }
          }
        } else {
          final gutter =
              (rtl ? d.size.width - plot.right : plot.left) - grid.art(5);
          final each = math.max(1, (line / gap).ceil());
          for (final (i, tick) in d.yTicks.indexed) {
            if (i % each != 0) continue;
            children.add(
              at(
                rtl ? plot.right + grid.art(2) : grid.art(3),
                tick.position - line / 2,
                math.max(0, gutter),
                _words(
                  tick.label,
                  axis,
                  alignment: AlignmentDirectional.centerEnd,
                ),
              ),
            );
          }
          final entries = names != null
              ? [
                  for (var i = 0; i < count; i++)
                    (names[i], d.x.map(i.toDouble())),
                ]
              : [for (final tick in d.xTicks) (tick.label, tick.position)];
          final cell = grid.ceilExtent(
            entries.fold<double>(
              0,
              (w, e) => math.max(w, _measure(context, e.$1, axis).width),
            ),
          );
          // Every label that fits.
          final every = names == null
              ? math.max(
                  1,
                  ((cell + grid.art(3)) /
                          math.max(
                            entries.length > 1
                                ? (entries[1].$2 - entries[0].$2).abs()
                                : plot.width,
                            1,
                          ))
                      .ceil(),
                )
              : math.max(
                  1,
                  (count * (cell + grid.art(6)) / math.max(plot.width, 1))
                      .ceil(),
                );
          // A label that would touch the one before it is left out.
          double? lastLeft;
          double? lastRight;
          for (var i = 0; i < entries.length; i += every) {
            final width = grid.ceilExtent(
              _measure(context, entries[i].$1, axis).width,
            );
            final double left =
                // Clear of the figures' gutter, so a name never runs under
                // the floor's own figure.
                grid
                    .art(grid.round(entries[i].$2 - width / 2))
                    .clamp(
                      rtl ? grid.art(3) : plot.left,
                      math.max(
                        rtl ? grid.art(3) : plot.left,
                        rtl
                            ? plot.right - width
                            : d.size.width - width - grid.art(3),
                      ),
                    )
                    .toDouble();
            if (lastLeft != null &&
                lastRight != null &&
                left < lastRight + grid.art(3) &&
                left + width > lastLeft - grid.art(3)) {
              continue;
            }
            lastLeft = left;
            lastRight = left + width;
            children.add(
              at(
                left,
                plot.bottom + grid.art(2),
                width,
                _words(entries[i].$1, axis),
              ),
            );
          }
        }
        // The picked point's readout, on the far side of the plot from it.
        final where = d.activePosition;
        if (active != null && where != null) {
          final String title;
          final List<(String, Color?)> lines;
          if (mark == _Mark.scatter) {
            final p = d.series[active.series].points[active.index];
            title = d.series[active.series].label;
            lines = [
              (
                [
                  formatX?.call(p.x) ?? l.formatDecimal(p.x),
                  written(p.y ?? 0),
                ].join(l.listSeparator),
                inks[active.series],
              ),
            ];
          } else {
            final one = d.series.length == 1;
            title = names != null && active.index < count
                ? names[active.index]
                : '';
            lines = [
              for (final (si, s) in d.series.indexed)
                if (active.index < s.points.length &&
                    s.points[active.index].y != null &&
                    (mark != _Mark.bar || one || si == active.series))
                  (
                    one
                        ? written(s.points[active.index].y!)
                        : [
                            s.label,
                            written(s.points[active.index].y!),
                          ].join(' '),
                    one ? null : inks[si],
                  ),
            ];
          }
          final onLeft = where.dx < plot.center.dx;
          children.add(
            Positioned(
              top: grid.art(pt),
              left: onLeft ? null : grid.art(pl + 1),
              right: onLeft ? d.size.width - grid.art(pr - 1) : null,
              child: _Readout(title, lines, axis),
            ),
          );
        }
        return PixelFocusMark(
          shown: d.states.contains(WidgetState.focused),
          child: Stack(clipBehavior: Clip.none, children: children),
        );
      },
    );

    return RawChartBounds(
      plotHeight: grid.art(tall),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(child: _chartBox(context, tall, chart)),
          if (series.length > 1) ...[
            const PixelGapY(3),
            _Legend([
              for (final (i, s) in series.indexed)
                (
                  s.label,
                  switch (mark) {
                    _Mark.bar => _Key.squares(inks, ground, c.edge)[i],
                    _Mark.area => _Key.area(i, inks[i], ground, c.edge),
                    _Mark.line || _Mark.scatter => _Key.point(i, inks[i]),
                  },
                ),
            ], axis),
          ],
        ],
      ),
    );
  }
}

abstract class _SeriesChart extends StatelessWidget {
  const _SeriesChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    this.height = 80,
    this.valueFormat,
    this.semanticSummary,
    this.interaction = PixelChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.onActivePointChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The labels along the axis, one for each value.
  final List<String> labels;

  /// The series. With more than one, their names are below the chart.
  final List<PixelChartSeries> series;

  /// The name for a screen reader, such as "Hours per day".
  final String semanticLabel;

  /// The height in art pixels, with the labels but without the names of the
  /// series. Horizontal bars that need more space make it higher.
  final int height;

  /// How values are written, such as with a unit; null writes only the number.
  final PixelChartValueFormat? valueFormat;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Which touches and clicks pick a point.
  ///
  /// Use [PixelChartInteraction.tapOnly] in a list that scrolls, and
  /// [PixelChartInteraction.hoverOnly] on a card that can be pressed.
  final PixelChartInteraction interaction;

  /// Shown when there are no values; "No results" in the app's language when
  /// null.
  final String? emptyLabel;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<PixelChartPoint?>? onActivePointChanged;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PixelThemeData.chartStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, for the text, and `slots`.
  final PixelStyle? style;

  _Mark get _mark;

  bool get _horizontal => false;

  @override
  Widget build(BuildContext context) => _Plot(
    mark: _mark,
    labels: labels,
    horizontal: _horizontal,
    series: [
      for (final s in series)
        RawChartSeries(
          label: s.label,
          points: [
            for (final (i, v) in s.values.take(labels.length).indexed)
              RawChartPoint(i.toDouble(), v),
          ],
        ),
    ],
    ramps: [for (final s in series) s.ramp],
    semanticLabel: semanticLabel,
    semanticSummary: semanticSummary,
    height: height,
    valueFormat: valueFormat,
    interaction: interaction,
    emptyLabel: emptyLabel,
    onActivePointChanged: onActivePointChanged,
    focusNode: focusNode,
    autofocus: autofocus,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(IntProperty('height', height, defaultValue: 80));
  }
}

/// A line chart.
///
/// A pointer, a finger or the arrow keys show the values of a point.
///
/// ```dart
/// PixelLineChart(semanticLabel: 'Words by week', labels: const ['W1', 'W2', 'W3'], series: const [PixelChartSeries('Words', [1200, 1800, 1500])])
/// ```
///
/// {@category Data display}
class PixelLineChart extends _SeriesChart {
  /// A line chart of [series] over [labels].
  const PixelLineChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    super.height,
    super.valueFormat,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  @override
  _Mark get _mark => _Mark.line;
}

/// A line chart with the area below each line filled, for amounts.
///
/// ```dart
/// PixelAreaChart(semanticLabel: 'Visits by day', labels: const ['Mon', 'Tue', 'Wed'], series: const [PixelChartSeries('Visits', [40, 65, 52])])
/// ```
///
/// {@category Data display}
class PixelAreaChart extends _SeriesChart {
  /// An area chart of [series] over [labels].
  const PixelAreaChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    super.height,
    super.valueFormat,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  @override
  _Mark get _mark => _Mark.area;
}

/// A bar chart, with [horizontal] bars for many categories or long names.
///
/// ```dart
/// PixelBarChart(semanticLabel: 'Hours by day', labels: const ['Mon', 'Tue', 'Wed'], series: const [PixelChartSeries('Hours', [4, 6.5, 0])])
/// ```
///
/// {@category Data display}
class PixelBarChart extends _SeriesChart {
  /// A bar chart of [series] over [labels].
  const PixelBarChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    this.horizontal = false,
    super.height,
    super.valueFormat,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  /// Whether the bars are horizontal.
  final bool horizontal;

  @override
  _Mark get _mark => _Mark.bar;

  @override
  bool get _horizontal => horizontal;
}

/// A chart of points with two numbers each, such as weight and height.
///
/// ```dart
/// PixelScatterChart(semanticLabel: 'Height by age', series: const [PixelScatterSeries('Trees', [(2, 1.5), (5, 4.2), (9, 6.8)])])
/// ```
///
/// {@category Data display}
class PixelScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const PixelScatterChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.height = 80,
    this.valueFormat,
    this.formatX,
    this.semanticSummary,
    this.interaction = PixelChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.onActivePointChanged,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The series. With more than one, their names are below the chart.
  final List<PixelScatterSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height in art pixels, with the labels but without the names of the
  /// series.
  final int height;

  /// How `y` values are written, such as with a unit; null writes only the
  /// number.
  final PixelChartValueFormat? valueFormat;

  /// Writes a value of x; when null, a number in the app's language.
  final String Function(double value)? formatX;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Which touches and clicks pick a point.
  final PixelChartInteraction interaction;

  /// Shown when there are no points; "No results" in the app's language when
  /// null.
  final String? emptyLabel;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<PixelChartPoint?>? onActivePointChanged;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PixelThemeData.chartStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, for the text, and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) => _Plot(
    mark: _Mark.scatter,
    series: [
      for (final s in series)
        RawChartSeries(
          label: s.label,
          points: [for (final (x, y) in s.points) RawChartPoint(x, y)],
        ),
    ],
    ramps: [for (final s in series) s.ramp],
    semanticLabel: semanticLabel,
    semanticSummary: semanticSummary,
    height: height,
    valueFormat: valueFormat,
    formatX: formatX,
    interaction: interaction,
    emptyLabel: emptyLabel,
    onActivePointChanged: onActivePointChanged,
    focusNode: focusNode,
    autofocus: autofocus,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length));
  }
}

/// Draws [values] as a line in [ink], with a square at the last one.
class _Spark extends StatelessWidget {
  const _Spark(this.values, this.ink, this.width, this.height);

  final List<double> values;
  final Color ink;
  final int width;
  final int height;

  @override
  Widget build(BuildContext context) => PixelPaint(
    size: (width, height),
    painter: (canvas) {
      final n = values.length;
      if (n == 0) return;
      final least = values.reduce(math.min);
      final most = values.reduce(math.max);
      final span = most - least;
      // A pixel of room round the line, for the last point's square.
      (int, int) at(int i) {
        final x = n == 1 ? width ~/ 2 : 1 + (i * (width - 3) / (n - 1)).round();
        final y = span == 0
            ? height ~/ 2
            : height - 2 - ((values[i] - least) / span * (height - 3)).round();
        return (canvas.rtl ? width - 1 - x : x, y);
      }

      for (var i = 1; i < n; i++) {
        final from = at(i - 1);
        final to = at(i);
        _line(
          from.$1,
          from.$2,
          to.$1,
          to.$2,
          (x, y) => canvas.rect(x, y, 1, 1, ink),
        );
      }
      final last = at(n - 1);
      canvas.rect(last.$1 - 1, last.$2 - 1, 3, 3, ink);
    },
  );
}

/// A small line chart without axes and names, beside a number or in a table.
///
/// ```dart
/// const PixelSparkline(values: [3, 5, 4, 8, 7], semanticLabel: 'Up over five days')
/// ```
///
/// {@category Data display}
class PixelSparkline extends StatelessWidget {
  /// A line through [values], [width] by [height] art pixels large.
  const PixelSparkline({
    super.key,
    required this.values,
    this.width = 40,
    this.height = 12,
    this.semanticLabel,
    this.style,
  });

  /// The values, with the oldest first.
  final List<double> values;

  /// The width in art pixels.
  final int width;

  /// The height in art pixels.
  final int height;

  /// The name for a screen reader; null when a text beside it says the same.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor` and `slots`, for the colour of the line.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.chartStyle], const {});
    final spark = _Spark(
      values,
      _markInk(look.ramp(c.fill), c.background, c.text),
      width,
      height,
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: spark)
        : Semantics(container: true, image: true, label: label, child: spark);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('values', values.length));
  }
}

/// How many steps smaller text in [style] can become; 1 when its typeface isn't
/// one of Pixel's.
int _stepsOf(BuildContext context, TextStyle style) {
  final face = PixelFace.ofFamily(style.fontFamily);
  final size = style.fontSize;
  return face == null || size == null
      ? 1
      : math.max(1, (size / (face.em * PixelGrid.of(context).unit)).round());
}

/// How [figure] fits into the middle of a ring, [room] art pixels wide; null
/// when it doesn't.
///
/// [height] is the height it takes, and [wraps] says whether it needs more than
/// one line.
({double height, bool wraps})? _ringFigure(
  BuildContext context,
  int room,
  String figure,
  TextStyle style,
) {
  final across = PixelGrid.of(context).art(room);
  final line = _measure(context, figure, style);
  final size = style.fontSize;
  final steps = _stepsOf(context, style);
  for (var k = steps; k >= 1; k--) {
    if (line.width * k / steps <= across + 1e-6) {
      return (height: line.height * k / steps, wraps: false);
    }
  }
  final words = TextPainter(
    text: TextSpan(
      text: figure,
      style: size == null ? style : style.copyWith(fontSize: size / steps),
    ),
    textDirection: Directionality.of(context),
    textWidthBasis: TextWidthBasis.longestLine,
  )..layout(maxWidth: across);
  final block = Size(words.width, words.height);
  final whole = words.minIntrinsicWidth <= across + 1e-6;
  words.dispose();
  // The lines' corners stay within the circle the middle is cut from.
  final radius = across / 1.6;
  final reach = Offset(block.width / 2, block.height / 2).distance;
  return whole && reach <= radius ? (height: block.height, wraps: true) : null;
}

/// The middle of a ring: [figure], with [label] below it when there is space.
Widget _ringWords(
  BuildContext context,
  int room,
  String figure,
  TextStyle figureStyle,
  String? label,
  TextStyle labelStyle,
) {
  final grid = PixelGrid.of(context);
  final block =
      _ringFigure(context, room, figure, figureStyle)?.height ??
      double.infinity;
  final fits =
      label != null &&
      block + _measure(context, label, labelStyle).height <= grid.art(room) &&
      _measure(context, label, labelStyle).width <= grid.art(room);
  return Center(
    child: SizedBox(
      width: grid.art(room),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PixelText(
            figure,
            fit: true,
            style: figureStyle,
            textAlign: TextAlign.center,
          ),
          if (fits) PixelText(label, style: labelStyle, maxLines: 1),
        ],
      ),
    ),
  );
}

/// The colour of one pixel of a ring: [edge] on its outlines, the colour from
/// [inside] between them, and null outside.
Color? _ringAt(
  int x,
  int y, {
  required double cx,
  required double cy,
  required double outer,
  required double inner,
  required Color edge,
  required Color? Function(double dx, double dy) inside,
}) {
  final dx = x + 0.5 - cx;
  final dy = y + 0.5 - cy;
  final r = math.sqrt(dx * dx + dy * dy);
  if (r > outer || r < inner) return null;
  if (r > outer - 1 || r < inner + 1) return edge;
  return inside(dx, dy);
}

/// A chart that shows the shares of a whole as a ring, with the total in the
/// middle.
///
/// A pointer, a finger or the arrow keys show the name and the share of a slice
/// there instead.
///
/// ```dart
/// PixelDonutChart(semanticLabel: 'Notes by folder', slices: const [PixelChartSlice('Work', 14), PixelChartSlice('Home', 9)])
/// ```
///
/// {@category Data display}
class PixelDonutChart extends StatelessWidget {
  /// A chart with [slices], [size] art pixels wide.
  const PixelDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 64,
    this.centerLabel,
    this.valueFormat,
    this.semanticSummary,
    this.interaction = PixelChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.legend = true,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The slices, in order. Start with the largest unless another order says
  /// more.
  final List<PixelChartSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width in art pixels.
  final int size;

  /// The label under the total in the middle.
  final String? centerLabel;

  /// How a value is written; as a plain number when null.
  final PixelChartValueFormat? valueFormat;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Which touches and clicks pick a slice.
  final PixelChartInteraction interaction;

  /// Shown when there are no values; "No results" in the app's language when
  /// null.
  final String? emptyLabel;

  /// Whether the names and values of the slices are below the ring.
  final bool legend;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PixelThemeData.chartStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, for the text, but not for the
  /// number in the middle.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final l = RawWidgetsLocalizations.of(context);
    final look = PixelStyleOf([style, theme.chartStyle], const {});
    final small = look
        .text(theme.textTheme.caption)
        .copyWith(color: look.words(c.textMuted));
    final figure = theme.textTheme.label.copyWith(color: c.text);
    final total = slices.fold<double>(
      0,
      (sum, s) => sum + math.max(0, s.value),
    );
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);
    final defaults = pixelSeriesRamps(c);
    final faces = [
      for (final (i, s) in slices.indexed)
        s.ramp?.face ??
            (i < defaults.length
                ? defaults[i].face
                : defaults[i % defaults.length].shade),
    ];
    final levels = pixelPartLevels(faces);
    final keys = _Key.squares(faces, c.well.face, c.edge);

    final Widget ring;
    if (slices.isEmpty || total <= 0) {
      final words = emptyLabel ?? l.noResultsLabel;
      ring = Semantics(
        container: true,
        label: [semanticLabel, words].join(l.listSeparator),
        child: ExcludeSemantics(
          child: PixelPaint(
            size: (size, size),
            painter: (canvas) => _pixels(
              canvas,
              size,
              size,
              (x, y) => _ringAt(
                x,
                y,
                cx: size / 2,
                cy: size / 2,
                outer: size / 2,
                inner: (size / 2 * 0.58).roundToDouble(),
                edge: c.edge,
                inside: (_, _) => c.well.face,
              ),
            ),
            child: Center(child: PixelText(words, style: small)),
          ),
        ),
      );
    } else {
      ring = SizedBox.square(
        dimension: grid.art(size),
        child: RawPieChart(
          semanticLabel: semanticLabel,
          semanticSummary: semanticSummary,
          slices: [
            for (final s in slices)
              RawPieSlice(label: s.label, value: math.max(0, s.value)),
          ],
          holeRadius: 0.58,
          valueFormat: valueFormat,
          interaction: interaction,
          focusNode: focusNode,
          autofocus: autofocus,
          motion: theme.motion.travel(4),
          builder: (context, d) {
            final active = d.active;
            final under = active == null ? centerLabel : slices[active].label;
            const turn = 2 * math.pi;
            void paint(PixelCanvas canvas) => _pixels(
              canvas,
              canvas.width,
              canvas.height,
              (x, y) => _ringAt(
                x,
                y,
                cx: d.centre.dx / u,
                cy: d.centre.dy / u,
                outer: (d.radius / u).floorToDouble(),
                inner: (d.holeRadius / u).roundToDouble(),
                edge: c.edge,
                inside: (dx, dy) {
                  // Between two shares, a pixel of the edge.
                  if (d.slices.length > 1) {
                    for (final s in d.slices) {
                      final bx = math.cos(s.startAngle);
                      final by = math.sin(s.startAngle);
                      if (dx * bx + dy * by > 0 &&
                          (dx * by - dy * bx).abs() < 0.5) {
                        return c.edge;
                      }
                    }
                  }
                  final angle = math.atan2(dy, dx);
                  for (final (i, s) in d.slices.indexed) {
                    final along = s.sweepAngle >= 0
                        ? (angle - s.startAngle) % turn
                        : (s.startAngle - angle) % turn;
                    if (along <= s.sweepAngle.abs()) {
                      if (i == active) return c.focus;
                      final inked = pixelPartInked(
                        (dx + d.centre.dx / u).floor(),
                        (dy + d.centre.dy / u).floor(),
                        levels[i],
                      );
                      return inked ? faces[i] : c.well.face;
                    }
                  }
                  return null;
                },
              ),
            );
            return PixelFocusMark(
              shown: d.states.contains(WidgetState.focused),
              child: PixelPaint(
                painter: paint,
                child: _ringWords(
                  context,
                  (size * 0.58 * 0.85).floor(),
                  active == null
                      ? written(total)
                      : l.formatPercent(d.slices[active].share),
                  figure,
                  under,
                  small,
                ),
              ),
            );
          },
        ),
      );
    }
    return RawChartBounds(
      minWidth: grid.art(size),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ring,
          if (legend && slices.isNotEmpty && total > 0) ...[
            const PixelGapY(3),
            _Legend([
              for (final (i, s) in slices.indexed)
                ([s.label, written(s.value)].join(' '), keys[i]),
            ], small),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('slices', slices.length))
      ..add(IntProperty('size', size, defaultValue: 64));
  }
}

/// A value on an arc, such as a speed.
///
/// With [low] or [high] the colour shows whether the value is good.
///
/// ```dart
/// PixelGauge(value: 72, max: 100, label: 'CPU', semanticLabel: 'Processor load')
/// ```
///
/// {@category Data display}
class PixelGauge extends StatelessWidget {
  /// A gauge for [value], [size] art pixels wide.
  const PixelGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.size = 56,
    this.label,
    this.valueFormat,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  });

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

  /// The width in art pixels.
  final int size;

  /// The label under the value.
  final String? label;

  /// How the value is written, such as with a unit.
  final PixelChartValueFormat? valueFormat;

  /// What it measures, for a screen reader.
  final String? semanticLabel;

  /// What a screen reader reads as the value; null uses the text that is shown.
  final String? semanticValue;

  /// Its style, over [PixelThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor` and `slots` for the arc, and `foregroundColor`
  /// and `textStyle` for the value.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.chartStyle], const {});
    final under = label;
    return RawChartBounds(
      minWidth: PixelGrid.of(context).art(size),
      child: RawGauge(
        value: value,
        min: min,
        max: max,
        low: low,
        high: high,
        optimum: optimum,
        valueFormat: valueFormat,
        semanticLabel: semanticLabel,
        semanticValue: semanticValue,
        builder: (context, d) {
          final ramp = look.ramp(
            PixelMeter(
              value: d.value,
              min: d.min,
              max: d.max,
              low: d.low,
              high: d.high,
              optimum: d.optimum,
            ).rampOf(c),
          );
          const turn = 2 * math.pi;
          final outer = size / 2;
          final inner = outer - (size < 40 ? 5 : 7);
          final whole = d.sweepAngle.abs();
          final lit = (d.valueAngle - d.startAngle).abs();
          final room = (inner * 1.6).floor();
          final figure = look
              .text(theme.textTheme.label)
              .copyWith(color: look.words(c.text));
          final caption = theme.textTheme.caption.copyWith(color: c.textMuted);
          final block = _ringFigure(context, room, d.valueLabel, figure);
          // A figure too long for the ring's middle stands whole under it,
          // and so does the label of one that takes the middle's lines.
          final inside = block != null;
          final lines = block?.wraps ?? true;
          final below = lines ? under : null;
          final ring = PixelPaint(
            size: (size, size),
            painter: (canvas) => _pixels(canvas, size, size, (x, y) {
              final dx = x + 0.5 - outer;
              final dy = y + 0.5 - outer;
              final r = math.sqrt(dx * dx + dy * dy);
              if (r > outer || r < inner) return null;
              final angle = math.atan2(dy, dx);
              final along = d.sweepAngle >= 0
                  ? (angle - d.startAngle) % turn
                  : (d.startAngle - angle) % turn;
              if (along > whole) return null;
              if (r > outer - 1 ||
                  r < inner + 1 ||
                  along * r < 1 ||
                  (whole - along) * r < 1) {
                return c.well.edge;
              }
              return along <= lit ? ramp.face : c.well.face;
            }),
            child: inside
                ? _ringWords(
                    context,
                    room,
                    d.valueLabel,
                    figure,
                    lines ? null : under,
                    caption,
                  )
                : null,
          );
          if (inside && below == null) return ring;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ring,
              const PixelGapY(2),
              if (!inside)
                PixelText(
                  d.valueLabel,
                  fit: true,
                  style: figure,
                  textAlign: TextAlign.center,
                ),
              if (below != null)
                PixelText(below, style: caption, textAlign: TextAlign.center),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0));
  }
}

/// A chart that shows each value of a table as a colour, such as hours by days.
///
/// A pointer, a finger or the arrow keys show one value.
///
/// ```dart
/// PixelHeatmap(semanticLabel: 'Commits', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['9', '10', '11'], values: const [[1, 0, 4], [2, 6, null]])
/// ```
///
/// {@category Data display}
class PixelHeatmap extends StatelessWidget {
  /// A chart of [values].
  const PixelHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.cell = 9,
    this.ramp,
    this.valueFormat,
    this.semanticSummary,
    this.showLegend = true,
    this.interaction = PixelChartInteraction.tapAndDrag,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The values, a list for each row; null for a missing one.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns.
  final List<String> columnLabels;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The value of the lightest cell; null uses the lowest value.
  final double? min;

  /// The value of the strongest colour; the highest value when null.
  final double? max;

  /// The size of a cell in art pixels. It is smaller when not all of them fit.
  final int cell;

  /// The colours; the theme's main colour when null.
  final PixelRamp? ramp;

  /// How a value is written; as a plain number when null.
  final PixelChartValueFormat? valueFormat;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Whether the colours are explained under the chart.
  final bool showLegend;

  /// Which touches and clicks pick a cell.
  final PixelChartInteraction interaction;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [PixelThemeData.chartStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, for the text.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The names' room is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _heatmap(context),
  );

  Widget _heatmap(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final l = RawWidgetsLocalizations.of(context);
    final look = PixelStyleOf([style, theme.chartStyle], const {});
    final axis = look
        .text(theme.textTheme.caption)
        .copyWith(color: look.words(c.textMuted));
    final lineArt = grid.ceil(
      _measure(
        context,
        RawWidgetsLocalizations.of(context).formatDecimal(0),
        axis,
      ).height,
    );
    final line = grid.art(lineArt);
    final nameArt =
        rowLabels.fold<int>(
          0,
          (w, s) => math.max(w, grid.ceil(_measure(context, s, axis).width)),
        ) +
        3;
    final columns = math.max(
      1,
      values.fold<int>(0, (n, row) => math.max(n, row.length)),
    );
    final track = Color.lerp(c.background, c.textMuted, 0.25)!;
    final ink = _markInk(ramp ?? c.fill, track, c.text);
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);
    // The scale's two ends, for the key; none without a value.
    final known = [for (final row in values) ...row.nonNulls];
    final least = min ?? (known.isEmpty ? null : known.reduce(math.min));
    final most = max ?? (known.isEmpty ? null : known.reduce(math.max));
    // The key in art pixels: its two values, two pixels off five steps.
    final (from, to) = showLegend && least != null && most != null
        ? (written(least), written(most))
        : ('', '');
    final fromArt = grid.ceil(_measure(context, from, axis).width);
    final toArt = grid.ceil(_measure(context, to, axis).width);
    const stepArt = 8;
    final keyArt = fromArt + 2 + 5 * stepArt + 1 + toArt;

    return RawChartBounds(
      minWidth: grid.art(nameArt + 3 * columns),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final room = constraints.maxWidth.isFinite
              ? grid.floor(constraints.maxWidth) - nameArt
              : cell * columns;
          final side = math.max(3, math.min(cell, room ~/ columns));
          // One even step of columns is named, as close as the widest name
          // allows. A name the room ends before is left out; the last one
          // may stand past the last column. Where not even the first has
          // room, the names step down a whole pixel size.
          var head = axis;
          var everyColumn = 1;
          var named = const <int>[];
          var past = 0;
          final steps = _stepsOf(context, axis);
          for (
            var k = steps;
            k >= 1 && named.isEmpty && columnLabels.isNotEmpty;
            k--
          ) {
            head = k == steps
                ? axis
                : axis.copyWith(fontSize: axis.fontSize! * k / steps);
            int wide(int column) =>
                grid.ceil(_measure(context, columnLabels[column], head).width);
            final count = math.min(columns, columnLabels.length);
            final widest = [
              for (var column = 0; column < count; column++) wide(column),
            ].fold(0, math.max);
            everyColumn = math.max(1, ((widest + 2) / side).ceil());
            named = [
              for (var column = 0; column < count; column += everyColumn)
                if (!constraints.maxWidth.isFinite ||
                    column * side + wide(column) <= room)
                  column,
            ];
            if (named.isNotEmpty) {
              past = math.max(
                0,
                named.last * side + wide(named.last) - side * columns,
              );
            }
          }
          return Align(
            alignment: AlignmentDirectional.topStart,
            widthFactor: 1,
            heightFactor: 1,
            child: SizedBox(
              width: grid.art(nameArt + side * columns + past),
              child: RawHeatmap(
                values: values,
                rowLabels: rowLabels,
                columnLabels: columnLabels,
                semanticLabel: semanticLabel,
                semanticSummary: semanticSummary,
                min: min,
                max: max,
                valueFormat: valueFormat,
                interaction: interaction,
                focusNode: focusNode,
                autofocus: autofocus,
                padding: EdgeInsetsDirectional.only(
                  start: grid.art(nameArt),
                  end: grid.art(past),
                  top: grid.art(lineArt + 1),
                  bottom: grid.art(lineArt + 2),
                ),
                builder: (context, d) {
                  int a(double v) => (v / u).round();
                  final rtl = d.textDirection == TextDirection.rtl;
                  final active = d.active;
                  void paint(PixelCanvas canvas) {
                    for (var row = 0; row < d.rows; row++) {
                      for (var column = 0; column < d.columns; column++) {
                        final at = RawHeatmapCell(row, column);
                        final v = d.valueAt(at);
                        if (v == null) continue;
                        final rect = d.cellRect(at);
                        final x = a(rect.left);
                        final y = a(rect.top);
                        final w = a(rect.right) - x - 1;
                        final h = a(rect.bottom) - y - 1;
                        if (at == active) {
                          canvas
                            ..rect(x - 1, y - 1, w + 2, h + 2, c.edge)
                            ..rect(x, y, w, h, c.focus);
                          continue;
                        }
                        final step = (d.fractionOf(v) * 4).round();
                        canvas.rect(x, y, w, h, step == 4 ? ink : track);
                        if (step > 0 && step < 4) {
                          canvas.dither(x, y, w, h, ink, step * 4);
                        }
                      }
                    }
                  }

                  final cellWidth = grid.art(side);
                  final everyRow = math.max(1, (line / cellWidth).ceil());
                  final value = active == null ? null : d.valueAt(active);
                  final reading = active == null || value == null
                      ? null
                      : [
                          if (active.row < rowLabels.length)
                            rowLabels[active.row],
                          if (active.column < columnLabels.length)
                            columnLabels[active.column],
                          written(value),
                        ].join(l.listSeparator);
                  // The reading stands under the cells, or under the rows'
                  // names too where it needs their room.
                  final readingArt = reading == null
                      ? 0
                      : grid.ceil(_measure(context, reading, axis).width);
                  final readingStart =
                      grid.art(nameArt + readingArt) <= constraints.maxWidth
                      ? grid.art(nameArt)
                      : 0.0;
                  // The key ends with the cells, or runs on past them in a
                  // small grid; a reading that needs its room takes it.
                  final gridEnd = nameArt + side * columns - 1;
                  final keyStart = math.max(0, gridEnd - keyArt);
                  final keyShown =
                      from.isNotEmpty &&
                      (reading == null ||
                          a(readingStart) + readingArt + 4 <= keyStart) &&
                      grid.art(keyStart + keyArt) <= constraints.maxWidth;
                  void paintKey(PixelCanvas canvas) {
                    for (var step = 0; step < 5; step++) {
                      final x = step * stepArt;
                      const w = stepArt - 1;
                      final level = rtl ? 4 - step : step;
                      canvas.rect(x, 0, w, w, level == 4 ? ink : track);
                      if (level > 0 && level < 4) {
                        canvas.dither(x, 0, w, w, ink, level * 4);
                      }
                    }
                  }

                  return PixelFocusMark(
                    shown: d.states.contains(WidgetState.focused),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: PixelPaint(
                            painter: paint,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        for (final column in named)
                          Positioned(
                            left: grid.art(
                              a(
                                d.cellRect(RawHeatmapCell(0, column)).left -
                                    (rtl ? cellWidth * (everyColumn - 1) : 0),
                              ),
                            ),
                            top: 0,
                            width: cellWidth * everyColumn,
                            height: line,
                            child: _words(
                              columnLabels[column],
                              head,
                              alignment: everyColumn == 1
                                  ? Alignment.center
                                  : AlignmentDirectional.centerStart,
                            ),
                          ),
                        for (
                          var row = 0;
                          row < math.min(d.rows, rowLabels.length);
                          row += everyRow
                        )
                          PositionedDirectional(
                            start: 0,
                            top: grid.art(
                              a(
                                d.cellRect(RawHeatmapCell(row, 0)).center.dy -
                                    line / 2,
                              ),
                            ),
                            width: grid.art(nameArt - 3),
                            height: line,
                            child: _words(
                              rowLabels[row],
                              axis,
                              alignment: AlignmentDirectional.centerEnd,
                            ),
                          ),
                        if (keyShown)
                          PositionedDirectional(
                            start: grid.art(keyStart),
                            bottom: 0,
                            height: line,
                            child: ExcludeSemantics(
                              child: Row(
                                children: [
                                  _words(from, axis),
                                  SizedBox(width: grid.art(2)),
                                  SizedBox(
                                    width: grid.art(5 * stepArt - 1),
                                    height: grid.art(stepArt - 1),
                                    child: PixelPaint(painter: paintKey),
                                  ),
                                  SizedBox(width: grid.art(2)),
                                  _words(to, axis),
                                ],
                              ),
                            ),
                          ),
                        if (reading != null)
                          PositionedDirectional(
                            start: readingStart,
                            bottom: 0,
                            width: constraints.maxWidth.isFinite
                                ? constraints.maxWidth - readingStart
                                : null,
                            height: line,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: PixelText(
                                reading,
                                fit: true,
                                style: axis.copyWith(color: c.text),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('rows', values.length))
      ..add(IntProperty('cell', cell, defaultValue: 9))
      ..add(
        FlagProperty('showLegend', value: showLegend, ifFalse: 'no legend'),
      );
  }
}

/// Shows the numbers of the [PixelStat]s in it in one size, that of the number
/// that has to be smallest.
///
/// Put it around stats that stand side by side. Without it each number takes the
/// largest size that fits its own tile.
///
/// ```dart
/// const PixelStatGroup(
///   child: Row(
///     children: [
///       Expanded(child: PixelStat(label: 'Revenue', value: r'$12,400')),
///       Expanded(child: PixelStat(label: 'Refunds', value: r'$310')),
///     ],
///   ),
/// )
/// ```
///
/// {@category Data display}
class PixelStatGroup extends StatelessWidget {
  /// Shows the numbers of the stats in [child] in one size.
  const PixelStatGroup({super.key, required this.child});

  /// The stats, such as a [Row] of them.
  final Widget child;

  @override
  Widget build(BuildContext context) => PixelFitGroup(child: child);
}

/// A number with a label, as on a dashboard. It can also show its change and a
/// small chart.
///
/// A number that is too wide is shown smaller. Put stats that stand side by side
/// in a [PixelStatGroup], so that their numbers have one size.
///
/// ```dart
/// const PixelStat(label: 'Revenue', value: r'$12,400', change: '8%', trend: PixelStatTrend.up, comparison: 'vs last week')
/// ```
///
/// {@category Data display}
class PixelStat extends StatelessWidget {
  /// The number [value] with [label].
  const PixelStat({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.footnote,
    this.history,
    this.historySummary,
    this.style,
  });

  /// The label.
  final String label;

  /// The number as text.
  final String value;

  /// How much it changed, without a sign. It needs a [trend], which gives the
  /// sign and the arrow.
  final String? change;

  /// Whether it went up, went down or stayed the same.
  final PixelStatTrend? trend;

  /// Whether more is good; false for costs or errors. It sets the colour of the
  /// [change].
  final bool increaseIsPositive;

  /// What the [change] is compared with, such as "than last week".
  final String? comparison;

  /// A note below it.
  final String? footnote;

  /// The earlier values, with the oldest first, for a small chart.
  final List<double>? history;

  /// A sentence about the [history], for a screen reader.
  final String? historySummary;

  /// Its style, over [PixelThemeData.statStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `corners`, `padding` and
  /// `slots`, and `foregroundColor` and `textStyle` for the number.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.statStyle], const {});
    final ramp = look.ramp(c.surface);
    final small = theme.textTheme.caption.copyWith(color: c.textMuted);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 6, top: 5, right: 6, bottom: 6);
    return RawStat(
      label: label,
      value: value,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      footnote: footnote,
      history: history,
      historySummary: historySummary,
      builder: (context, d) {
        final tone = switch (d.sentiment) {
          RawStatSentiment.positive => c.success,
          RawStatSentiment.negative => c.danger,
          RawStatSentiment.neutral => null,
        };
        final toneInk = tone == null
            ? c.textMuted
            : _markInk(tone, ramp.face, c.text);
        final moved = d.signedChange ?? d.change;
        final versus = d.comparison;
        final note = d.footnote;
        return PixelPaint(
          painter: (canvas) => canvas.window(
            colors: c,
            effects: look.relief(theme.relief),
            ramp: ramp,
            corner: look.cornerSteps(
              PixelCorners.medium,
              height: canvas.height,
            ),
            raised: false,
            edge: look.sideColor,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              room.left * u,
              room.top * u,
              room.right * u,
              room.bottom * u,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // At the size of the tile's other words: a long one wraps.
                PixelText(d.label, style: small),
                const PixelGapY(2),
                // The figure fits by whole pixel sizes, so ui_core's own
                // fractional fit stays off.
                RawStatValue(
                  child: PixelText(
                    d.value,
                    fit: true,
                    style: look
                        .text(theme.textTheme.headline)
                        .copyWith(color: look.words(c.text)),
                  ),
                ),
                if (moved != null) ...[
                  const PixelGapY(2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      pixelFirstLine(
                        context,
                        small,
                        PixelIcon(switch (d.trend) {
                          RawStatTrend.up => PixelIcons.sortAscending,
                          RawStatTrend.down => PixelIcons.sortDescending,
                          _ => PixelIcons.remove,
                        }, color: toneInk),
                      ),
                      const PixelGapX(2),
                      Flexible(
                        child: PixelText.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: moved,
                                style: TextStyle(color: toneInk),
                              ),
                              if (versus != null) TextSpan(text: ' $versus'),
                            ],
                          ),
                          style: small,
                        ),
                      ),
                    ],
                  ),
                ] else if (versus != null) ...[
                  const PixelGapY(2),
                  PixelText(versus, style: small),
                ],
                if (d.history.length > 1) ...[
                  const PixelGapY(3),
                  _Spark(
                    d.history,
                    tone == null
                        ? _markInk(c.fill, ramp.face, c.text)
                        : toneInk,
                    40,
                    10,
                  ),
                ],
                if (note != null) ...[
                  const PixelGapY(2),
                  PixelText(note, style: small),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(StringProperty('change', change, defaultValue: null));
  }
}
