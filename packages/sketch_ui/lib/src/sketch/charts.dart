/// Sketch's line, area, bar and pie charts, and its sparkline.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'collections.dart' show SketchDisclosure;
import 'hatch.dart' show SketchHatchPattern;
import 'parts/chart_inks.dart';
import 'parts/menu.dart' show SketchPanel;
import 'parts/series_fill.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'pencil.dart';
import 'theme.dart';

/// One series of a chart: a label and its points.
///
/// {@category Charts}
typedef SketchChartSeries = RawChartSeries;

/// One point of a series: an x value and a y value, which is null where it is
/// missing.
///
/// {@category Charts}
typedef SketchChartPoint = RawChartPoint;

/// What the x values of a chart are: numbers, times or categories.
///
/// {@category Charts}
typedef SketchChartXAxis = RawChartXAxis;

/// A picked point: the index of its series and its index in it.
///
/// {@category Charts}
typedef SketchChartPointRef = RawChartPointRef;

/// A slice of a [SketchPieChart].
///
/// {@category Charts}
typedef SketchPieSlice = RawPieSlice;

// The axes' words, at the app's text scale.
TextStyle _labelStyle(
  BuildContext context,
  SketchThemeData theme, [
  RawStyleOf? style,
]) => theme.textTheme.bodySmall
    .merge(style?.textStyle)
    .copyWith(
      color: style?.foregroundColor ?? theme.colors.textMuted,
      fontSize: MediaQuery.textScalerOf(context)
          .scale(style?.textStyle?.fontSize ?? 12),
      fontFeatures: const [FontFeature.tabularFigures()],
    );

String _xWords(
  RawWidgetsLocalizations l,
  RawChartXAxis axis,
  double x,
  List<String>? categories,
  String Function(double)? format,
) {
  if (format != null) return format(x);
  switch (axis) {
    case RawChartXAxis.band:
      final i = x.round();
      return categories != null && i >= 0 && i < categories.length
          ? categories[i]
          : l.formatFigure(i + 1.0);
    case RawChartXAxis.time:
      return l.formatFullDate(DateTime.fromMillisecondsSinceEpoch(x.round()));
    case RawChartXAxis.linear:
      // Category names on a numbered axis: a name at each whole x, nothing
      // between.
      final i = x.round();
      if (categories != null) {
        return (x - i).abs() < 1e-6 && i >= 0 && i < categories.length
            ? categories[i]
            : '';
      }
      return l.formatFigure(x);
  }
}

void _text(
  Canvas canvas,
  String words,
  TextStyle style,
  Offset at, {
  required TextDirection direction,
  double alignX = 0,
  double alignY = 0,
}) {
  final painter = TextPainter(
    text: TextSpan(text: words, style: style),
    textDirection: direction,
    maxLines: 1,
  )..layout();
  painter.paint(
    canvas,
    at - Offset(painter.width * alignX, painter.height * alignY),
  );
  painter.dispose();
}

abstract class _AxesPainter extends CustomPainter {
  _AxesPainter({
    required this.details,
    required this.colors,
    required this.labelStyle,
    required this.direction,
    required this.roughness,
    this.axis,
    this.axisWidth = 1.4,
  });

  final RawChartDetails details;
  final SketchColors colors;
  final TextStyle labelStyle;
  final TextDirection direction;
  final double roughness;
  final Color? axis;
  final double axisWidth;

  double get base => details.y.map(
    details.y.min <= 0 && details.y.max >= 0 ? 0 : details.y.min,
  );

  /// Whether it has the keyboard focus.
  bool get focused => details.states.contains(WidgetState.focused);

  /// The point to show as picked: the picked one, or with the keyboard focus
  /// the first one.
  RawChartPointRef? get lit {
    final a = details.active;
    if (a != null || !focused) return a;
    for (final (i, s) in details.series.indexed) {
      for (final (j, p) in s.points.indexed) {
        if (p.y != null) return RawChartPointRef(i, j);
      }
    }
    return null;
  }

  void paintAxes(Canvas canvas) {
    final d = details;
    final plot = d.plotArea;
    final rtl = direction == TextDirection.rtl;
    final grid = Paint()
      ..color = colors.hairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    // A name at each rule, or at every second, third... when their lines
    // would meet.
    final ys = d.yTicks;
    final line = labelStyle.fontSize! * (labelStyle.height ?? 1.3);
    final pitch = ys.length < 2
        ? double.infinity
        : (ys[1].position - ys[0].position).abs();
    final every = pitch <= 0 ? ys.length : math.max(1, (line / pitch).ceil());
    for (final (i, t) in ys.indexed) {
      final p = Path();
      SketchPencil.stroke(
        p,
        SketchRandom(i + 0x6772),
        Offset(plot.left, t.position),
        Offset(plot.right, t.position),
        1.4 * roughness,
        0,
      );
      canvas.drawPath(p, grid);
      if (i % every != 0) continue;
      _text(
        canvas,
        t.label,
        labelStyle,
        Offset(rtl ? plot.right + 8 : plot.left - 8, t.position),
        direction: direction,
        alignX: rtl ? 0 : 1,
        alignY: 0.5,
      );
    }
    final b = Path();
    SketchPencil.stroke(
      b,
      SketchRandom(0x6261),
      Offset(plot.left - 2, base),
      Offset(plot.right + 2, base),
      1.6 * roughness,
      0,
    );
    canvas.drawPath(
      b,
      grid
        ..color = axis ?? colors.pencil
        ..strokeWidth = axisWidth,
    );
    var last = rtl ? double.infinity : -double.infinity;
    // The keys' focus: the pencil zigzag under the words of the point they
    // are on, as under any focused part's text.
    final on = focused ? lit : null;
    final onX = on == null
        ? null
        : d.x.map(d.series[on.series].points[on.index].x);
    for (final t in d.xTicks) {
      final painter = TextPainter(
        text: TextSpan(text: t.label, style: labelStyle),
        textDirection: direction,
        maxLines: 1,
      )..layout();
      final left = t.position - painter.width / 2;
      final right = t.position + painter.width / 2;
      final clear = rtl ? right + 6 <= last : left - 6 >= last;
      final mine = onX != null && (t.position - onX).abs() < 0.5;
      if ((clear || mine) && left >= 0 && right <= d.size.width) {
        painter.paint(canvas, Offset(left, plot.bottom + 8));
        last = rtl ? left : right;
        if (mine) {
          final w = math.max(12.0, painter.width);
          canvas.drawPath(
            SketchPencil.zigzag(
              0x7a69 + on!.index,
              Rect.fromLTWH(
                t.position - w / 2,
                plot.bottom + 8 + painter.height + 1,
                w,
                3.6,
              ),
              direction,
            ),
            Paint()
              ..color = colors.accent
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round,
          );
        }
      }
      painter.dispose();
    }
  }

  @override
  bool shouldRepaint(_AxesPainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.labelStyle != labelStyle ||
      old.direction != direction ||
      old.roughness != roughness ||
      old.axis != axis ||
      old.axisWidth != axisWidth;
}

// The points between one gap and the next.
List<List<RawChartPoint>> _runs(List<RawChartPoint> points) {
  final runs = <List<RawChartPoint>>[[]];
  for (final p in points) {
    if (p.y != null) {
      runs.last.add(p);
    } else if (runs.last.isNotEmpty) {
      runs.add([]);
    }
  }
  return [
    for (final run in runs)
      if (run.isNotEmpty) run,
  ];
}

class _LinePainter extends _AxesPainter {
  _LinePainter({
    required super.details,
    required super.colors,
    required super.labelStyle,
    required super.direction,
    required super.roughness,
    super.axis,
    super.axisWidth,
    required this.palette,
    required this.pattern,
    required this.filled,
  });

  final List<Color> palette;
  final SketchHatchPattern pattern;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final plot = d.plotArea;
    // Rings at the points when they stand apart enough to show them.
    final n = d.series.fold(0, (m, s) => math.max(m, s.points.length));
    final dotted = n > 1 && plot.width / (n - 1) >= 18;
    final lines = [
      for (final s in d.series)
        [
          for (final run in _runs(s.points))
            [for (final p in run) Offset(d.x.map(p.x), d.y.map(p.y!))],
        ],
    ];
    final a = lit;
    final picked = [
      if (a != null)
        for (final (i, s) in d.series.indexed)
          if (a.index < s.points.length)
            if (s.points[a.index] case RawChartPoint(:final x, y: final y?))
              (i, Offset(d.x.map(x), d.y.map(y))),
    ];
    // Each point a small ring drawn by hand on the line.
    final rings = [
      if (dotted)
        for (final (i, runs) in lines.indexed)
          for (final run in runs)
            if (run.length > 1)
              for (final (k, o) in run.indexed)
                if (!picked.contains((i, o)))
                  (
                    i,
                    SketchPencil.disc(
                      0x7069 + i * 131 + k,
                      Rect.fromCircle(center: o, radius: 3.2),
                      wobble: 0.4 * roughness,
                    ),
                  ),
    ];
    // The rings are cut free of the lines, on the page, a card or a colour of the
    // app's own.
    canvas.save();
    clipOut(canvas, Offset.zero & size, [
      for (final (_, ring) in rings) ring,
      for (final (i, at) in picked)
        SketchPencil.disc(
          0x6861 + i,
          Rect.fromCircle(center: at, radius: 6.5),
          wobble: 0.6 * roughness,
        ),
    ]);
    paintAxes(canvas);
    for (final (i, runs) in lines.indexed) {
      final color = palette[i % palette.length];
      final r = SketchRandom(i * 97 + 0x6c6e);
      for (final run in runs) {
        if (filled && run.length > 1) {
          final under = Path()..moveTo(run.first.dx, base);
          for (final o in run) {
            under.lineTo(o.dx, o.dy);
          }
          under
            ..lineTo(run.last.dx, base)
            ..close();
          canvas
            ..save()
            ..clipPath(under);
          sketchSeriesFill(
            canvas,
            Rect.fromLTRB(plot.left, plot.top, plot.right, base),
            i,
            Paint()
              ..color = color.withValues(alpha: 0.45)
              ..strokeWidth = 1,
            pattern: pattern,
            gap: 6,
          );
          canvas.restore();
        }
        final path = Path();
        for (var k = 1; k < run.length; k++) {
          // One bow a segment: a data line reads its points, so it never
          // bends between them.
          SketchPencil.stroke(
            path,
            r,
            run[k - 1],
            run[k],
            math.min(2.6, 0.6 + 0.015 * (run[k] - run[k - 1]).distance) *
                roughness,
            0,
            hand: false,
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round
            ..color = color,
        );
        if (run.length == 1) {
          canvas.drawPath(
            SketchPencil.disc(
              0x646f + i,
              Rect.fromCircle(center: run.first, radius: 3.5),
              wobble: 0.4 * roughness,
            ),
            Paint()..color = color,
          );
        }
      }
    }
    if (a != null) {
      final x = d.x.map(d.series[a.series].points[a.index].x);
      final p = Path();
      SketchPencil.stroke(
        p,
        SketchRandom(0x6163),
        Offset(x, plot.top),
        Offset(x, base),
        1.2 * roughness,
        0,
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = axis ?? colors.pencil
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    canvas.restore();
    for (final (i, ring) in rings) {
      canvas.drawPath(
        ring,
        Paint()
          ..color = palette[i % palette.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    for (final (i, at) in picked) {
      canvas.drawPath(
        SketchPencil.disc(
          0x646f + i,
          Rect.fromCircle(center: at, radius: 4.5),
          wobble: 0.5 * roughness,
        ),
        Paint()..color = palette[i % palette.length],
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      super.shouldRepaint(old) ||
      old.palette != palette ||
      old.pattern != pattern ||
      old.filled != filled;
}

List<({int series, int index, Rect rect})> _bars(
  RawChartDetails d,
  TextDirection direction,
  double base,
) {
  final band = d.x as RawBandScale;
  final n = math.max(1, d.series.length);
  final inner = n > 1 ? 4.0 : 0.0;
  final w = math.min(
    56.0,
    math.max(2.0, (band.bandwidth - inner * (n - 1)) / n),
  );
  final group = w * n + inner * (n - 1);
  final rtl = direction == TextDirection.rtl;
  final bars = <({int series, int index, Rect rect})>[];
  for (final (i, s) in d.series.indexed) {
    for (final (j, p) in s.points.indexed) {
      if (p.y == null) continue;
      final slot = rtl ? n - 1 - i : i;
      final left = band.map(p.x) - group / 2 + slot * (w + inner);
      final top = d.y.map(p.y!);
      bars.add((
        series: i,
        index: j,
        rect: Rect.fromLTRB(
          left,
          math.min(top, base),
          left + w,
          math.max(top, base),
        ),
      ));
    }
  }
  return bars;
}

class _BarPainter extends _AxesPainter {
  _BarPainter({
    required super.details,
    required super.colors,
    required super.labelStyle,
    required super.direction,
    required super.roughness,
    super.axis,
    super.axisWidth,
    required this.palette,
    required this.pattern,
    this.wash,
  });

  final List<Color> palette;
  final SketchHatchPattern pattern;
  final Color? wash;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final band = d.x as RawBandScale;
    final plot = d.plotArea;
    final a = lit;
    if (a != null) {
      final x = band.map(a.index.toDouble());
      final wash = Path();
      SketchPencil.box(
        0x6261 + a.index,
        Rect.fromLTRB(
          x - band.step.abs() / 2 + 2,
          plot.top,
          x + band.step.abs() / 2 - 2,
          plot.bottom,
        ),
        wobble: 1.2 * roughness,
        overshoot: 0,
        fill: wash,
      );
      canvas.drawPath(wash, Paint()..color = this.wash ?? colors.hoverOverlay);
    }
    paintAxes(canvas);
    // The bars stand on the axis as drawn: each runs on under it and is
    // cut along its line, which is drawn again over their feet.
    final axis = Path();
    SketchPencil.stroke(
      axis,
      SketchRandom(0x6261),
      Offset(plot.left - 2, base),
      Offset(plot.right + 2, base),
      1.6 * roughness,
      0,
    );
    final above = Path()
      ..moveTo(plot.left - 2, plot.top - 40)
      ..extendWithPath(axis, Offset.zero)
      ..lineTo(plot.right + 2, plot.top - 40)
      ..close();
    canvas
      ..save()
      ..clipPath(above);
    final dashes = <({int series, int index, Rect rect})>[];
    for (final bar in _bars(d, direction, base)) {
      if (bar.rect.height < 0.5) {
        dashes.add(bar);
        continue;
      }
      final color = palette[bar.series % palette.length];
      final picked = a?.index == bar.index;
      final rect = Rect.fromLTRB(
        bar.rect.left,
        bar.rect.top,
        bar.rect.right,
        bar.rect.bottom + 4,
      );
      // The hatch stays inside the bar's drawn box; its corners cross a
      // little, as a pencil's do.
      final inside = Path();
      final outline = SketchPencil.box(
        bar.series * 1000 + bar.index,
        rect,
        wobble: math.min(1.8, 0.05 * bar.rect.shortestSide) * roughness,
        overshoot: 0.8 * roughness,
        fill: inside,
      );
      canvas
        ..save()
        ..clipPath(inside);
      sketchSeriesFill(
        canvas,
        rect,
        bar.series,
        Paint()
          ..color = color.withValues(alpha: picked ? 0.9 : 0.6)
          ..strokeWidth = picked ? 1.6 : 1.2,
        pattern: pattern,
        gap: 4.5,
      );
      // The picked bar cross-hatched: a second hatch across the first.
      if (picked) {
        sketchSeriesFill(
          canvas,
          rect,
          bar.series,
          Paint()
            ..color = color.withValues(alpha: 0.9)
            ..strokeWidth = 1.2,
          pattern: pattern,
          gap: 4.5,
          over: true,
        );
      }
      canvas
        ..restore()
        ..drawPath(
          outline,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = picked ? 2.2 : 1.6,
        );
    }
    canvas
      ..restore()
      ..drawPath(
        axis,
        Paint()
          ..color = this.axis ?? colors.pencil
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = axisWidth,
      );
    // A zero: a short pencil dash just over the axis, where its bar would
    // stand; a gap (no value) draws nothing.
    for (final z in dashes) {
      final w = z.rect.width * 0.6;
      final at = Offset(z.rect.center.dx, base - 4);
      final dash = Path();
      SketchPencil.stroke(
        dash,
        SketchRandom(z.series * 1000 + z.index + 0x7a),
        at - Offset(w / 2, 0),
        at + Offset(w / 2, 0),
        0.8 * roughness,
        0,
      );
      canvas.drawPath(
        dash,
        Paint()
          ..color = palette[z.series % palette.length]
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = a?.index == z.index ? 2.6 : 2,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      super.shouldRepaint(old) ||
      old.palette != palette ||
      old.pattern != pattern ||
      old.wash != wash;
}

class _ReadoutLayout extends SingleChildLayoutDelegate {
  const _ReadoutLayout(this.at, this.lift);

  final Offset at;
  final double lift;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: math.min(240, constraints.maxWidth));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (at.dx - child.width / 2)
        .clamp(0.0, math.max(0.0, size.width - child.width))
        .toDouble();
    var y = at.dy - lift - child.height;
    if (y < -child.height / 2) y = at.dy + lift;
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_ReadoutLayout old) => old.at != at || old.lift != lift;
}

class _Readout extends StatelessWidget {
  const _Readout({required this.title, required this.rows});

  final String title;
  final List<(Color, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SketchPanel(
          style: RawStyleOf([theme.popoverStyle], const {}),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodySmall.copyWith(color: c.textMuted),
              ),
              for (final (color, label, value) in rows)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 10,
                      child: SketchFrame(
                        seed: color.toARGB32(),
                        decoration: SketchDecoration(fill: color),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: SketchSpacing.small,
                        children: [
                          Text(
                            label,
                            style: theme.textTheme.bodySmall.copyWith(
                              color: c.text,
                            ),
                          ),
                          Text(
                            value,
                            style: theme.textTheme.strong.copyWith(
                              color: c.text,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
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

class _Legend extends StatelessWidget {
  const _Legend({required this.entries, this.style});

  final List<(Color, String)> entries;
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return ExcludeSemantics(
      child: Wrap(
        spacing: SketchSpacing.regular,
        runSpacing: SketchSpacing.tight,
        children: [
          for (final (i, (color, label)) in entries.indexed)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size.square(12),
                  painter: SketchSeriesMark(
                    color,
                    i,
                    theme.effects.hatch.pattern,
                    theme.effects.line,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.bodySmall
                        .merge(style?.textStyle)
                        .copyWith(
                          color: style?.foregroundColor ?? theme.colors.text,
                        ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Cartesian extends StatelessWidget {
  const _Cartesian({
    required this.series,
    required this.semanticLabel,
    required this.xAxis,
    required this.categories,
    required this.formatX,
    required this.formatY,
    required this.height,
    required this.paint,
    this.yIncludesZero = true,
    this.semanticSummary,
    this.onActivePointChanged,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  final bool showTableToggle;
  final String? labelHeader;
  final List<RawChartSeries> series;
  final String semanticLabel;
  final RawChartXAxis xAxis;
  final List<String>? categories;
  final String Function(double)? formatX;
  final String Function(double)? formatY;
  final double height;
  final CustomPainter Function(
    RawChartDetails details,
    SketchThemeData theme,
    List<Color> palette,
    TextDirection direction,
    RawStyleOf style,
  )
  paint;
  final bool yIncludesZero;
  final String? semanticSummary;
  final ValueChanged<SketchChartPointRef?>? onActivePointChanged;
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final rest = RawStyleOf([style, theme.chartStyle], const {});
    final palette = [
      for (var i = 0; i < 6; i++)
        i == 0
            ? rest.iconColor ?? sketchSeriesColor(theme.colors, i)
            : sketchSeriesColor(theme.colors, i),
    ];
    final spring = sketchSpring(rest) ?? SketchMotion.of(context).panelSpring;
    // Room for the axes' words, which grow with the text.
    final grow = MediaQuery.textScalerOf(context).scale(12) / 12;
    final words =
        formatX ??
        (xAxis == RawChartXAxis.linear && categories != null
            ? (double x) => _xWords(l, xAxis, x, categories, null)
            : null);
    final room =
        (rest.padding(direction) ??
                EdgeInsetsDirectional.fromSTEB(
                  8 + 36 * grow,
                  12,
                  12,
                  10 + 18 * grow,
                ))
            .resolve(direction);
    Widget framed(VoidCallback showTable) {
      Widget chart = SizedBox(
        height: height,
        child: RawChart(
          onShowTable: showTable,
          motion: RawMotion.spring(
            dampingRatio: spring.dampingRatio,
            stiffness: spring.stiffness,
          ),
          series: series,
          semanticLabel: semanticLabel,
          semanticSummary: semanticSummary,
          xAxis: xAxis,
          categories: categories,
          formatX: words,
          formatY: formatY,
          yIncludesZero: yIncludesZero,
          onActivePointChanged: onActivePointChanged,
          padding: room,
          // Values wider than the padding's room take what more they need.
          yLabelGutter: (ticks) => math.max(
            0,
            RawScaleTick.widestLabel(
                  ticks,
                  style: _labelStyle(context, theme, rest),
                  textDirection: direction,
                ) +
                8 -
                (direction == TextDirection.rtl ? room.right : room.left),
          ),
          builder: (context, d) {
            final a = d.active;
            final at = d.activePosition;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: d.size,
                  painter: paint(d, theme, palette, direction, rest),
                ),
                if (a != null && at != null)
                  Positioned.fill(
                    child: CustomSingleChildLayout(
                      delegate: _ReadoutLayout(
                        at,
                        d.activeBy == PointerDeviceKind.touch ? 40 : 14,
                      ),
                      child: _Readout(
                        title: _xWords(
                          l,
                          xAxis,
                          d.series[a.series].points[a.index].x,
                          categories,
                          formatX,
                        ),
                        rows: [
                          for (final (i, s) in d.series.indexed)
                            if (a.index < s.points.length &&
                                s.points[a.index].y != null)
                              (
                                palette[i % palette.length],
                                s.label,
                                formatY?.call(s.points[a.index].y!) ??
                                    l.formatFigure(s.points[a.index].y!),
                              ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
      chart = sketchSized(rest, chart);
      if (rest.backgroundColor case final paper?) {
        chart = ColoredBox(color: paper, child: chart);
      }
      if (series.length < 2) return chart;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: chart),
          const SizedBox(height: SketchSpacing.medium),
          _Legend(
            style: rest,
            entries: [
              for (final (i, s) in series.indexed)
                (palette[i % palette.length], s.label),
            ],
          ),
        ],
      );
    }

    return _WithTable(
      height: height,
      toggle: showTableToggle,
      chart: framed,
      table: () => RawChartTable(
        series: series,
        xAxis: xAxis,
        categories: categories,
        formatX: words,
        formatY: formatY,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
    );
  }
}

// The axis line's ink and weight, as a chart's style gives it.
Color? _axisInk(RawStyleOf style) => style.side?.style == BorderStyle.none
    ? const Color(0x00000000)
    : style.side?.color ?? style.sideColor;

/// A line chart. The pointer, a finger or the arrow keys pick a point and show
/// the values there. If there are several series, their names are below the
/// chart.
///
/// ```dart
/// SketchLineChart(semanticLabel: 'Pages a day', series: const [SketchChartSeries(label: 'Pages', points: [SketchChartPoint(0, 12), SketchChartPoint(1, 30)])])
/// ```
///
/// {@category Charts}
class SketchLineChart extends StatelessWidget {
  /// A line chart of [series].
  const SketchLineChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.xAxis = RawChartXAxis.linear,
    this.categories,
    this.formatX,
    this.formatY,
    this.yIncludesZero = false,
    this.height = 220,
    this.semanticSummary,
    this.onActivePointChanged,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The series.
  final List<SketchChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The style; it overrides [SketchThemeData.chartStyle]. `side` is the line
  /// at the bottom, `foregroundColor` and `textStyle` are for the labels, and
  /// `iconColor` is the colour of the first series. `shape`, `borderRadius`,
  /// `corners` and `shadows` do nothing. The panel with the picked values has
  /// [SketchThemeData.popoverStyle].
  ///
  /// Doesn't use `overlayColor`, `iconSize`, `mouseCursor`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final SketchStyle? style;

  /// What the x values are.
  final SketchChartXAxis xAxis;

  /// The names of whole x values, such as days or months.
  final List<String>? categories;

  /// Writes an x value; null writes the category, the date or the number in the
  /// user's language.
  final String Function(double x)? formatX;

  /// Writes a y value; null writes the number in the user's language.
  final String Function(double y)? formatY;

  /// Whether the y scale starts at zero.
  final bool yIncludesZero;

  /// Its height.
  final double height;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<SketchChartPointRef?>? onActivePointChanged;

  bool get _filled => false;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _Cartesian(
    series: series,
    semanticLabel: semanticLabel,
    xAxis: xAxis,
    categories: categories,
    formatX: formatX,
    formatY: formatY,
    height: height,
    yIncludesZero: yIncludesZero,
    semanticSummary: semanticSummary,
    onActivePointChanged: onActivePointChanged,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
    paint: (d, theme, palette, direction, rest) => _LinePainter(
      details: d,
      colors: theme.colors,
      labelStyle: _labelStyle(context, theme, rest),
      direction: direction,
      roughness: theme.effects.line,
      axis: _axisInk(rest),
      axisWidth: rest.side?.width ?? 1.4,
      palette: palette,
      pattern: theme.effects.hatch.pattern,
      filled: _filled,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// An area chart: a line chart with the area below each line filled. The y
/// scale starts at zero.
///
/// ```dart
/// SketchAreaChart(semanticLabel: 'Minutes read', series: const [SketchChartSeries(label: 'Minutes', points: [SketchChartPoint(0, 20), SketchChartPoint(1, 35)])])
/// ```
///
/// {@category Charts}
class SketchAreaChart extends SketchLineChart {
  /// An area chart of [series].
  const SketchAreaChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.xAxis,
    super.categories,
    super.formatX,
    super.formatY,
    super.height,
    super.semanticSummary,
    super.onActivePointChanged,
    super.style,
    super.showTableToggle,
    super.labelHeader,
  }) : super(yIncludesZero: true);

  @override
  bool get _filled => true;
}

/// A bar chart, with the bars of all series side by side in each category. The
/// pointer, a finger or the arrow keys pick a category and show its values.
///
/// ```dart
/// SketchBarChart(semanticLabel: 'Books a month', categories: const ['Sep', 'Oct'], series: const [SketchChartSeries(label: 'Books', points: [SketchChartPoint(0, 3), SketchChartPoint(1, 5)])])
/// ```
///
/// {@category Charts}
class SketchBarChart extends StatelessWidget {
  /// A bar chart of [series] over [categories].
  const SketchBarChart({
    super.key,
    required this.series,
    required this.categories,
    required this.semanticLabel,
    this.formatY,
    this.height = 220,
    this.semanticSummary,
    this.onActivePointChanged,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The style; it overrides [SketchThemeData.chartStyle]. `side` is the line
  /// at the bottom, `foregroundColor` and `textStyle` are for the labels,
  /// `iconColor` is the colour of the first series, and `overlayColor` is
  /// behind the picked category. `shape`, `borderRadius`, `corners` and
  /// `shadows` do nothing. The panel with the picked values has
  /// [SketchThemeData.popoverStyle].
  ///
  /// Doesn't use `iconSize`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// The series. The x value of a point is the index of its category.
  final List<SketchChartSeries> series;

  /// The names of the categories, in order.
  final List<String> categories;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes a value; null writes the number in the user's language.
  final String Function(double y)? formatY;

  /// Its height.
  final double height;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the picked bar, or with null when none is picked any more.
  final ValueChanged<SketchChartPointRef?>? onActivePointChanged;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _Cartesian(
    series: series,
    semanticLabel: semanticLabel,
    xAxis: RawChartXAxis.band,
    categories: categories,
    formatX: null,
    formatY: formatY,
    height: height,
    semanticSummary: semanticSummary,
    onActivePointChanged: onActivePointChanged,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
    paint: (d, theme, palette, direction, rest) => _BarPainter(
      details: d,
      colors: theme.colors,
      labelStyle: _labelStyle(context, theme, rest),
      direction: direction,
      roughness: theme.effects.line,
      axis: _axisInk(rest),
      axisWidth: rest.side?.width ?? 1.4,
      palette: palette,
      pattern: theme.effects.hatch.pattern,
      wash: rest.overlayColor?.resolve(const {WidgetState.hovered}),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// A pie chart, by default with a hole in the middle. The pointer, a finger or
/// the arrow keys pick a slice and show its share in the hole. The names and
/// shares of all slices are below.
///
/// ```dart
/// SketchPieChart(semanticLabel: 'Books by genre', slices: const [SketchPieSlice(label: 'Novels', value: 12), SketchPieSlice(label: 'Poetry', value: 4)])
/// ```
///
/// {@category Charts}
class SketchPieChart extends StatelessWidget {
  /// A pie chart of [slices].
  const SketchPieChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.formatValue,
    this.centerLabel,
    this.centerCaption,
    this.size = 200,
    this.holeRadius = 0.55,
    this.semanticSummary,
    this.onActiveSliceChanged,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(holeRadius >= 0 && holeRadius < 1, 'a hole inside the pie');

  /// The slices.
  final List<SketchPieSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes a value; null writes the number in the user's language.
  final String Function(double value)? formatValue;

  /// The text in the hole while no slice is picked, such as the total; null
  /// shows none.
  final Widget? centerLabel;

  /// A smaller text under [centerLabel].
  final Widget? centerCaption;

  /// The width and height.
  final double size;

  /// The size of the hole, from 0 for none to just under 1.
  final double holeRadius;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the index of the slice that is picked, or with null when none
  /// is.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// The style; it overrides [SketchThemeData.chartStyle]. `iconColor` is the
  /// colour of the first slice, and `foregroundColor` and `textStyle` are for
  /// the text in the hole and the names below. `sideColor`, `side`,
  /// `overlayColor`, `shape`, `borderRadius`, `corners` and `shadows` do
  /// nothing.
  ///
  /// Doesn't use `iconSize`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final rest = RawStyleOf([style, theme.chartStyle], const {});
    final palette = [
      for (var i = 0; i < 6; i++)
        i == 0
            ? rest.iconColor ?? sketchSeriesColor(c, i)
            : sketchSeriesColor(c, i),
    ];
    final spring = sketchSpring(rest) ?? SketchMotion.of(context).panelSpring;
    Widget pieOf(VoidCallback showTable) => SizedBox.square(
      dimension: size,
      child: RawPieChart(
        onShowTable: showTable,
        motion: RawMotion.spring(
          dampingRatio: spring.dampingRatio,
          stiffness: spring.stiffness,
        ),
        slices: slices,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        formatValue: formatValue,
        holeRadius: holeRadius,
        padding:
            rest.padding(Directionality.of(context)) ?? const EdgeInsets.all(8),
        onActiveSliceChanged: onActiveSliceChanged,
        builder: (context, d) {
          final a = d.active;
          final picked = a == null ? null : d.slices[a];
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: d.size,
                painter: _PiePainter(
                  details: d,
                  palette: palette,
                  pattern: theme.effects.hatch.pattern,
                  paper: rest.backgroundColor,
                  pencil: c.pencil,
                  accent: c.accent,
                  roughness: theme.effects.line,
                ),
              ),
              if (holeRadius > 0)
                ExcludeSemantics(
                  child: _InHole(
                    radius: d.holeRadius,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (picked != null || centerLabel != null)
                          sketchSlotText(
                            picked != null
                                ? Text(l.formatPercent(picked.share))
                                : centerLabel!,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: theme.textTheme.figure
                                .copyWith(fontSize: 20)
                                .merge(rest.textStyle)
                                .copyWith(
                                  color: rest.foregroundColor ?? c.text,
                                ),
                          ),
                        if (picked != null || centerCaption != null)
                          sketchSlotText(
                            picked != null
                                ? Text(picked.label)
                                : centerCaption!,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    final total = slices.fold<double>(0, (s, x) => s + x.value);
    return _WithTable(
      toggle: showTableToggle,
      table: () => RawChartTable.slices(
        slices: slices,
        formatValue: formatValue,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          sketchSized(rest, pieOf(showTable)),
          const SizedBox(height: SketchSpacing.medium),
          _Legend(
            style: rest,
            entries: [
              for (final (i, s) in slices.indexed)
                (
                  palette[i % palette.length],
                  '${s.label} · ${l.formatPercent(total == 0 ? 0 : s.value / total)}',
                ),
            ],
          ),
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
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
  }
}

/// The text in the hole of a pie chart, smaller when it wouldn't fit.
class _InHole extends StatelessWidget {
  const _InHole({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The square inside the hole.
    final side = radius * math.sqrt2;
    return SizedBox.square(
      dimension: side,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: side * 1.5),
          child: child,
        ),
      ),
    );
  }
}

/// A chart with its values as a table below. A screen reader's "Show data
/// table" opens it, and with [toggle] so does a section below the chart.
class _WithTable extends StatefulWidget {
  const _WithTable({
    required this.chart,
    required this.table,
    required this.toggle,
    this.height = 0,
  });

  final Widget Function(VoidCallback showTable) chart;
  final Widget Function() table;
  final bool toggle;

  // The height of the plot, which gives way in a short box; 0 for a pie.
  final double height;

  @override
  State<_WithTable> createState() => _WithTableState();
}

class _WithTableState extends State<_WithTable> {
  var _open = false;

  // A disclosure keeps its own open state: a screen reader's request opens a
  // new one, open.
  var _asked = 0;

  @override
  Widget build(BuildContext context) => RawChartBounds(
    plotHeight: widget.height,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: widget.chart(
            () => setState(() {
              if (!_open) _asked++;
              _open = true;
            }),
          ),
        ),
        if (widget.toggle || _open) ...[
          const SizedBox(height: SketchSpacing.medium),
          SketchDisclosure(
            key: ValueKey(_asked),
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            initiallyOpen: _open,
            onOpenChanged: (open) => setState(() => _open = open),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: widget.table(),
            ),
          ),
        ],
      ],
    ),
  );
}

/// A cell of a chart's table.
Widget _tableCell(BuildContext context, RawChartTableCellDetails cell) {
  final theme = SketchTheme.of(context);
  final c = theme.colors;
  final numeric = cell.column > 0;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom: cell.isHeader
            ? BorderSide(color: c.pencil, width: 1.2)
            : BorderSide(color: c.hairline),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SketchSpacing.small,
        vertical: SketchSpacing.small,
      ),
      child: Text(
        cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: cell.isHeader
            ? theme.textTheme.labelSmall.copyWith(color: c.textMuted)
            : theme.textTheme.body.copyWith(
                color: c.text,
                fontFeatures: numeric
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
      ),
    ),
  );
}

class _PiePainter extends CustomPainter {
  const _PiePainter({
    required this.details,
    required this.palette,
    required this.pattern,
    required this.paper,
    required this.pencil,
    required this.accent,
    required this.roughness,
  });

  final RawPieChartDetails details;
  final List<Color> palette;
  final SketchHatchPattern pattern;

  /// The colour behind the lines of a slice; null for none.
  final Color? paper;
  final Color pencil;

  // The keys' focus: a pencil zigzag along the slice they are on.
  final Color accent;
  final double roughness;

  // A slice drawn by hand: its rim wavers a little (one wave round the
  // whole pie, so neighbours meet) and its sides are pencil strokes.
  Path _slice(
    int seed,
    Offset centre,
    double start,
    double sweep,
    double wobble,
  ) {
    final d = details;
    final outer = Rect.fromCircle(center: centre, radius: d.radius);
    if (wobble <= 0) {
      final hole = Rect.fromCircle(center: centre, radius: d.holeRadius);
      if (sweep.abs() > 2 * math.pi - 1e-3) {
        // One share alone: an arc of a whole turn would be empty.
        return Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(outer)
          ..addOval(hole);
      }
      final path = Path()..arcTo(outer, start, sweep, true);
      if (d.holeRadius > 0) {
        path.arcTo(hole, start + sweep, -sweep, false);
      } else {
        path.lineTo(centre.dx, centre.dy);
      }
      return path..close();
    }
    final r = SketchRandom(0x7069);
    final p1 = r.next() * 2 * math.pi;
    final p2 = r.next() * 2 * math.pi;
    Offset on(double at, double base) {
      // The hole wavers in proportion, so it never reads as an egg.
      final rim =
          base +
          wobble *
              (base / d.radius) *
              (0.5 * math.sin(2 * at + p1) +
                  0.3 * math.sin(3 * at + p2) +
                  0.15 * math.sin(7 * at + p1 + p2));
      return centre + Offset(math.cos(at), math.sin(at)) * rim;
    }

    final scrap = Path();
    final path = Path();
    final hole = d.holeRadius;
    final from = hole > 0 ? on(start, hole) : centre;
    path.moveTo(from.dx, from.dy);
    SketchPencil.stroke(
      scrap,
      SketchRandom(seed),
      from,
      on(start, d.radius),
      wobble * 0.6,
      0,
      through: path,
    );
    final steps = math.max(3, (d.radius * sweep.abs() / 6).ceil());
    for (var k = 1; k <= steps; k++) {
      final at = on(start + sweep * k / steps, d.radius);
      path.lineTo(at.dx, at.dy);
    }
    final end = start + sweep;
    final back = hole > 0 ? on(end, hole) : centre;
    SketchPencil.stroke(
      scrap,
      SketchRandom(seed + 1),
      on(end, d.radius),
      back,
      wobble * 0.6,
      0,
      through: path,
    );
    if (hole > 0) {
      final inner = math.max(2, (hole * sweep.abs() / 6).ceil());
      for (var k = 1; k <= inner; k++) {
        final at = on(end - sweep * k / inner, hole);
        path.lineTo(at.dx, at.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final focused = d.states.contains(WidgetState.focused);
    // The slice read out; before the first arrow, the keys' place: the first.
    final lit = d.active ?? (focused && d.slices.isNotEmpty ? 0 : null);
    for (final (i, s) in d.slices.indexed) {
      // Right to left the ring runs the other way round: its sweeps are
      // negative.
      if (s.sweepAngle == 0) continue;
      final out = lit == i ? 6.0 : 0.0;
      final shift = Offset(math.cos(s.midAngle), math.sin(s.midAngle)) * out;
      final centre = d.centre + shift;
      final outer = Rect.fromCircle(center: centre, radius: d.radius);
      final path = _slice(
        0x736c + 2 * i,
        centre,
        s.startAngle,
        s.sweepAngle,
        math.min(2.0, 0.025 * d.radius) * roughness,
      );
      final color = palette[i % palette.length];
      canvas
        ..save()
        ..clipPath(path);
      if (paper case final paper?) {
        canvas.drawRect(outer, Paint()..color = paper);
      }
      sketchSeriesFill(
        canvas,
        outer,
        i,
        Paint()
          ..color = color.withValues(alpha: lit == i ? 0.95 : 0.7)
          ..strokeWidth = 1.4,
        pattern: pattern,
        gap: 4.5,
      );
      canvas
        ..restore()
        ..drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = lit == i ? 2.4 : 1.6,
        );
      if (focused && lit == i) {
        // The pencil zigzag the look draws under a focused part's words,
        // run along the slice's rim, just outside it.
        final zig = Path();
        final steps = math.max(
          4,
          (d.radius * s.sweepAngle.abs() / 3.5).round(),
        );
        final r = SketchRandom(0x7a70 + i);
        for (var k = 0; k <= steps; k++) {
          final at = s.startAngle + s.sweepAngle * k / steps;
          final rim = d.radius + 5 + (k.isOdd ? 4 : 0) + (r.next() - 0.5) * 0.8;
          final p = centre + Offset(math.cos(at), math.sin(at)) * rim;
          k == 0 ? zig.moveTo(p.dx, p.dy) : zig.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(
          zig,
          Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.details != details ||
      old.palette != palette ||
      old.pattern != pattern ||
      old.paper != paper ||
      old.pencil != pencil ||
      old.accent != accent ||
      old.roughness != roughness;
}

/// A small line without labels, to show a trend beside a text or a number. A
/// dot marks the last value, and a screen reader reads that value.
///
/// ```dart
/// SketchSparkline(values: const [12, 30, 18, 26, 40], semanticLabel: 'Pages this week')
/// ```
///
/// {@category Charts}
class SketchSparkline extends StatelessWidget {
  /// A sparkline of [values].
  const SketchSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width,
    this.height = 40,
    this.formatValue,
    this.style,
  });

  /// The values, oldest first.
  final List<double> values;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width; null fills the width, or is 160 in a [Row], which sets no
  /// limit.
  final double? width;

  /// Its height.
  final double height;

  /// Writes a value for a screen reader; null reads the number in the user's
  /// language.
  final String Function(double value)? formatValue;

  /// The style; it overrides [SketchThemeData.chartStyle]. `iconColor` is the
  /// colour of the line, and the width of `side` its thickness. `sideColor`,
  /// `overlayColor`, `foregroundColor`, `textStyle`, `shape`, `borderRadius`,
  /// `corners`, `shadows`, `padding` and `motion` do nothing.
  ///
  /// Doesn't use `iconSize`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final rest = RawStyleOf([style, theme.chartStyle], const {});
    String say(double v) => formatValue?.call(v) ?? l.formatFigure(v);
    Widget line = sketchSized(
      rest,
      LimitedBox(
        maxWidth: width ?? 160,
        child: SizedBox(
          width: width ?? double.infinity,
          height: height,
          child: CustomPaint(
            painter: _SparkPainter(
              values: values,
              color: rest.iconColor ?? c.accent,
              width: rest.side?.width ?? 1.8,
              roughness: theme.effects.line,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
    if (rest.backgroundColor case final paper?) {
      line = ColoredBox(color: paper, child: line);
    }
    return RawValueSemantics(
      label: semanticLabel,
      value: values.isEmpty ? null : say(values.last),
      excludeSemantics: true,
      child: line,
    );
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({
    required this.values,
    required this.color,
    required this.roughness,
    required this.rtl,
    this.width = 1.8,
  });

  final List<double> values;
  final Color color;
  final double roughness;
  final bool rtl;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1 : hi - lo;
    const pad = 4.0;
    Offset at(int i) {
      final f = values.length == 1 ? 0.5 : i / (values.length - 1);
      final x = pad + (rtl ? 1 - f : f) * (size.width - 2 * pad);
      final y =
          size.height - pad - (values[i] - lo) / span * (size.height - 2 * pad);
      return Offset(x, y);
    }

    final path = Path();
    final r = SketchRandom(0x7370);
    for (var i = 1; i < values.length; i++) {
      SketchPencil.stroke(path, r, at(i - 1), at(i), 1.0 * roughness, 0);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        SketchPencil.disc(
          0x6564,
          Rect.fromCircle(center: at(values.length - 1), radius: 3),
          wobble: 0.4 * roughness,
        ),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(old.values, values) ||
      old.color != color ||
      old.roughness != roughness ||
      old.rtl != rtl ||
      old.width != width;
}
