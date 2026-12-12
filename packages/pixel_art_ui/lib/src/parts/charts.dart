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
import 'sliders.dart';

/// How a chart takes touches and clicks: a tap that picks, a drag that
/// scrubs, or neither (a chart in a list that scrolls, on a card that
/// opens).
///
/// {@category Data display}
typedef PixelChartInteraction = RawChartInteraction;

/// How a chart writes its values: a prefix, a suffix, the decimals.
///
/// {@category Data display}
typedef PixelChartValueFormat = RawChartValueFormat;

/// A point of a chart, by its series and its place in it.
///
/// {@category Data display}
typedef PixelChartPoint = RawChartPointRef;

/// Which way a [PixelStat]'s figure moved.
///
/// {@category Data display}
typedef PixelStatTrend = RawStatTrend;

/// One series of a chart: its name and its values, one for each label (a
/// null value is a gap).
///
/// {@category Data display}
@immutable
class PixelChartSeries {
  /// A series named [label] of [values].
  const PixelChartSeries(this.label, this.values, {this.ramp});

  /// Its name, in the legend and the readout.
  final String label;

  /// Its values, in the labels' order; null, a gap.
  final List<double?> values;

  /// Its colour; the theme's series colours in turn when null.
  final PixelRamp? ramp;
}

/// One series of a [PixelScatterChart]: its name and its points.
///
/// {@category Data display}
@immutable
class PixelScatterSeries {
  /// A series named [label] of [points].
  const PixelScatterSeries(this.label, this.points, {this.ramp});

  /// Its name, in the legend and the readout.
  final String label;

  /// Its points: an x and a y each.
  final List<(double x, double y)> points;

  /// Its colour; the theme's series colours in turn when null.
  final PixelRamp? ramp;
}

/// One share of a [PixelDonutChart].
///
/// {@category Data display}
@immutable
class PixelChartSlice {
  /// A share named [label] of [value].
  const PixelChartSlice(this.label, this.value, {this.ramp});

  /// Its name.
  final String label;

  /// Its size; the chart draws it as a share of the total.
  final double value;

  /// Its colour; the theme's series colours in turn when null.
  final PixelRamp? ramp;
}

List<PixelRamp> _seriesRamps(PixelColors c) => [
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

/// The first of [ramp]'s face, shade and light that stands 3:1 on
/// [ground]; [fallback] when none does. A mark with no outline of its own
/// (a line, a dot) is drawn in it.
Color _markInk(PixelRamp ramp, Color ground, Color fallback) {
  for (final colour in [ramp.face, ramp.shade, ramp.light]) {
    if (_contrast(colour, ground) >= 3) return colour;
  }
  return fallback;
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

/// Every art pixel of the stepped line from one point to another.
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

/// Paints the art pixels of a box, each in the colour [at] gives it (null,
/// none), a run of one colour as one rect.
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

/// A chart's box: as wide as its room in whole art pixels, [height] art
/// pixels tall.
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

class _Legend extends StatelessWidget {
  const _Legend(this.entries, this.style);

  final List<(String label, Color colour)> entries;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    final edge = PixelTheme.of(context).colors.edge;
    return Wrap(
      // Wider than a word space at any text size, so a name of two words
      // stays one entry.
      spacing: math.max(
        grid.art(6),
        grid.ceilExtent(1.5 * (style.fontSize ?? 0)),
      ),
      runSpacing: grid.art(2),
      children: [
        for (final (label, colour) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelPaint(
                size: (5, 5),
                painter: (canvas) => canvas
                  ..rect(0, 0, 5, 5, edge)
                  ..rect(1, 1, 3, 3, colour),
              ),
              const PixelGapX(2),
              Flexible(child: PixelText(label, style: style)),
            ],
          ),
      ],
    );
  }
}

/// The picked point's words, on a small panel over the plot.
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
    final defaults = _seriesRamps(c);
    final colours = [
      for (var i = 0; i < series.length; i++)
        ramps[i] ?? defaults[i % defaults.length],
    ];
    final inks = [for (final ramp in colours) _markInk(ramp, ground, c.text)];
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
                effects: theme.effects,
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
    final lineArt = grid.ceil(_measure(context, '0', axis).height);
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
            effects: theme.effects,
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
            // four corners square.
            void block(int x, int y, int w, int h, Color face, Color ink) {
              if (w > 2 && h > 2) {
                canvas
                  ..rect(x, y, w, h, c.edge)
                  ..rect(x + 1, y + 1, w - 2, h - 2, face);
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
                  block(from, at, length, each, face, ink);
                } else {
                  block(at, from, each, length, face, ink);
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
                    canvas.dither(x, y + 1, 1, zero - y - 1, ink, 5);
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
                canvas.rect(p.$1 - 1, p.$2 - 1, 3, 3, ink);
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
              for (final (i, s) in series.indexed) (s.label, inks[i]),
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

  /// The labels along the foot, one for each value.
  final List<String> labels;

  /// The series; with more than one, a legend stands under the plot.
  final List<PixelChartSeries> series;

  /// What it shows, said first by a screen reader ("Hours by day").
  final String semanticLabel;

  /// Its height in art pixels, the labels included.
  final int height;

  /// How its values are written, with their unit; the reader's numbers
  /// alone when null.
  final PixelChartValueFormat? valueFormat;

  /// The data in a sentence for a screen reader, in place of its own.
  final String? semanticSummary;

  /// What touches and clicks do: [PixelChartInteraction.tapOnly] in a list
  /// that scrolls, [PixelChartInteraction.hoverOnly] on a card that opens.
  final PixelChartInteraction interaction;

  /// What the plot says with nothing to show; "No results" in the reader's
  /// language when null.
  final String? emptyLabel;

  /// Called when the picked point changes; null, none.
  final ValueChanged<PixelChartPoint?>? onActivePointChanged;

  /// Its focus, to move it from outside.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.chartStyle].
  ///
  /// Reads only `foregroundColor` (the scale's words) and `textStyle`.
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

/// A line chart: each series a stepped line across a sunken plot, a square
/// at each point, the scale's rules dotted behind. Arrow keys walk the
/// points; the picked one turns the focus colour and its values show on a
/// small panel.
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

/// An area chart: a [PixelLineChart] with a dither of each series' colour
/// under its line, down to the floor.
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

/// A bar chart: each value a square block of its series' colour inside the
/// theme's outline, standing on the floor; a zero is a pixel-high stub, a
/// missing value nothing. [horizontal] lays the bars as rows, their names
/// at the reading start. The picked bar turns the focus colour.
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

  /// Whether the bars lie as rows, the values running across from the
  /// reading start: for long names, or many of them.
  final bool horizontal;

  @override
  _Mark get _mark => _Mark.bar;

  @override
  bool get _horizontal => horizontal;
}

/// A scatter chart: each point a square of its series' colour on a sunken
/// plot, both scales from the data. A pointer picks the nearest point; the
/// arrow keys walk them.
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

  /// The series; with more than one, a legend stands under the plot.
  final List<PixelScatterSeries> series;

  /// What it shows, said first by a screen reader.
  final String semanticLabel;

  /// Its height in art pixels, the labels included.
  final int height;

  /// How its y values are written, with their unit.
  final PixelChartValueFormat? valueFormat;

  /// How its x values are written, along the foot and for the picked point.
  final String Function(double value)? formatX;

  /// The data in a sentence for a screen reader, in place of its own.
  final String? semanticSummary;

  /// What touches and clicks do.
  final PixelChartInteraction interaction;

  /// What the plot says with nothing to show.
  final String? emptyLabel;

  /// Called when the picked point changes; null, none.
  final ValueChanged<PixelChartPoint?>? onActivePointChanged;

  /// Its focus, to move it from outside.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.chartStyle].
  ///
  /// Reads only `foregroundColor` (the scale's words) and `textStyle`.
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

/// A sparkline's art: [values] as a stepped line in [ink], a square on the
/// last.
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

/// A sparkline: a small stepped line with no scale, for a trend beside a
/// figure. Its last point is a square. It says [semanticLabel], or nothing.
///
/// ```dart
/// const PixelSparkline(values: [3, 5, 4, 8, 7], semanticLabel: 'Up over five days')
/// ```
///
/// {@category Data display}
class PixelSparkline extends StatelessWidget {
  /// A sparkline of [values], [width] by [height] art pixels.
  const PixelSparkline({
    super.key,
    required this.values,
    this.width = 40,
    this.height = 12,
    this.semanticLabel,
    this.style,
  });

  /// Its values, oldest first.
  final List<double> values;

  /// Its width in art pixels.
  final int width;

  /// Its height in art pixels.
  final int height;

  /// What a screen reader says for it; nothing when null.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.chartStyle].
  ///
  /// Reads only `backgroundColor` (the line's colour).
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

/// How many art pixels a font pixel of [style] takes: what its words can step
/// down by. 1 in a font that isn't Pixel's.
int _stepsOf(BuildContext context, TextStyle style) {
  final face = PixelFace.ofFamily(style.fontFamily);
  final size = style.fontSize;
  return face == null || size == null
      ? 1
      : math.max(1, (size / (face.em * PixelGrid.of(context).unit)).round());
}

/// [figure] as a round middle [room] art pixels across holds it: on one line,
/// stepped down to fit, or on the lines its words need at the smallest step.
/// Null when neither stands whole in it: a word wider than the middle, or
/// lines that would run into the ring. [height] is the height it takes,
/// [wraps] whether it takes more than one line.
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

/// A ring's middle: [figure], fitted to [room] art pixels across as
/// [_ringFigure] fits it, over [label] when both fit.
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

/// The colour of one art pixel of a ring about ([cx], [cy]) from [inner]
/// to [outer]: the theme's edge along both rims, [inside] between them,
/// none outside.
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

/// A donut chart: each share a run of a stepped ring in its colour, the
/// shares parted and the ring outlined in the theme's edge, the total (or
/// the picked share) in its middle, the shares listed under it. The picked
/// share turns the focus colour.
///
/// ```dart
/// PixelDonutChart(semanticLabel: 'Notes by folder', slices: const [PixelChartSlice('Work', 14), PixelChartSlice('Home', 9)])
/// ```
///
/// {@category Data display}
class PixelDonutChart extends StatelessWidget {
  /// A donut of [slices], [size] art pixels across.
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

  /// The shares.
  final List<PixelChartSlice> slices;

  /// What it shows, said first by a screen reader.
  final String semanticLabel;

  /// The ring's width in art pixels.
  final int size;

  /// The words under the total in its middle ("Notes").
  final String? centerLabel;

  /// How its values are written, with their unit.
  final PixelChartValueFormat? valueFormat;

  /// The data in a sentence for a screen reader, in place of its own.
  final String? semanticSummary;

  /// What touches and clicks do.
  final PixelChartInteraction interaction;

  /// What its middle says with nothing to show.
  final String? emptyLabel;

  /// Whether the shares are listed under the ring.
  final bool legend;

  /// Its focus, to move it from outside.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.chartStyle].
  ///
  /// Reads only `foregroundColor` (its words) and `textStyle`.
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
    final defaults = _seriesRamps(c);
    final faces = [
      for (final (i, s) in slices.indexed)
        s.ramp?.face ??
            (i < defaults.length
                ? defaults[i].face
                : defaults[i % defaults.length].shade),
    ];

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
                      return i == active ? c.focus : faces[i];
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
                ([s.label, written(s.value)].join(' '), faces[i]),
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

/// A gauge: a reading on a stepped arc, the track sunken and the run up to
/// [value] in the fill colour, its figure in the middle. With [low] and
/// [high] the run takes the colour of how good the value is, as a
/// [PixelMeter]'s does. It mirrors right to left.
///
/// ```dart
/// PixelGauge(value: 72, max: 100, label: 'CPU', semanticLabel: 'Processor load')
/// ```
///
/// {@category Data display}
class PixelGauge extends StatelessWidget {
  /// A gauge at [value] between [min] and [max], [size] art pixels across.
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

  /// The reading.
  final double value;

  /// The least it can be.
  final double min;

  /// The most it can be.
  final double max;

  /// Below this the value is in the low band.
  final double? low;

  /// Above this the value is in the high band.
  final double? high;

  /// The best value: its band is the good one.
  final double? optimum;

  /// Its width and height in art pixels.
  final int size;

  /// The words under its figure ("CPU").
  final String? label;

  /// How its value is written, with its unit.
  final PixelChartValueFormat? valueFormat;

  /// What it measures, for a screen reader.
  final String? semanticLabel;

  /// Its value as said, in place of the written one.
  final String? semanticValue;

  /// Overrides, over [PixelThemeData.chartStyle].
  ///
  /// Reads only `backgroundColor` (the run), `foregroundColor` (its words)
  /// and `textStyle`.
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

/// A heatmap: a grid of square cells, each a step of one colour by its
/// value (an empty track, three dithers, the full colour), a missing value
/// no cell at all. Rows and columns carry their labels; the picked cell
/// turns the focus colour and its value is written under the grid, so
/// colour is never the only way to read it.
///
/// ```dart
/// PixelHeatmap(semanticLabel: 'Commits', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['9', '10', '11'], values: const [[1, 0, 4], [2, 6, null]])
/// ```
///
/// {@category Data display}
class PixelHeatmap extends StatelessWidget {
  /// A heatmap of [values], a row for each of [rowLabels].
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
    this.interaction = PixelChartInteraction.tapAndDrag,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The values, row by row; null, no value.
  final List<List<double?>> values;

  /// The rows' names.
  final List<String> rowLabels;

  /// The columns' names.
  final List<String> columnLabels;

  /// What it shows, said first by a screen reader.
  final String semanticLabel;

  /// The value drawn as the empty track; the least value when null.
  final double? min;

  /// The value drawn in the full colour; the greatest when null.
  final double? max;

  /// A cell's side in art pixels, its one-pixel gap included; smaller when
  /// the room is narrower.
  final int cell;

  /// Its colour; the fill's when null.
  final PixelRamp? ramp;

  /// How its values are written, with their unit.
  final PixelChartValueFormat? valueFormat;

  /// The data in a sentence for a screen reader, in place of its own.
  final String? semanticSummary;

  /// What touches and clicks do.
  final PixelChartInteraction interaction;

  /// Its focus, to move it from outside.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.chartStyle].
  ///
  /// Reads only `foregroundColor` (its words) and `textStyle`.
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
    final lineArt = grid.ceil(_measure(context, '0', axis).height);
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
                  final readingStart =
                      reading == null ||
                          grid.art(nameArt) +
                                  _measure(context, reading, axis).width <=
                              constraints.maxWidth
                      ? grid.art(nameArt)
                      : 0.0;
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
      ..add(IntProperty('cell', cell, defaultValue: 9));
  }
}

/// A stat tile: one figure a dashboard leads with, on a window. Its label
/// above, the figure large (it steps down a whole pixel size at a time to
/// fit a narrow tile, never by a fraction), then how it moved: an arrow and
/// the change in the colour of good or bad news, what it is compared with,
/// and a sparkline of its [history].
///
/// ```dart
/// const PixelStat(label: 'Revenue', value: r'$12,400', change: '8%', trend: PixelStatTrend.up, comparison: 'vs last week')
/// ```
///
/// {@category Data display}
class PixelStat extends StatelessWidget {
  /// A tile reading [value] under [label].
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

  /// What the figure measures.
  final String label;

  /// The figure, as written.
  final String value;

  /// How far it moved ("8%"), with [trend].
  final String? change;

  /// Which way it moved; needed with [change].
  final PixelStatTrend? trend;

  /// Whether a rise is good news; false for costs and errors.
  final bool increaseIsPositive;

  /// What the change is against ("vs last week").
  final String? comparison;

  /// Small print under it.
  final String? footnote;

  /// Its past values, oldest first, drawn as a sparkline.
  final List<double>? history;

  /// The history in words, for a screen reader ("rising for five days").
  final String? historySummary;

  /// Overrides, over [PixelThemeData.statStyle].
  ///
  /// Reads only `backgroundColor`, `sideColor`, `foregroundColor` (the
  /// figure), `textStyle` (the figure), `padding` and `corners`.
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
            effects: theme.effects,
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
