/// Line, area, bar and pie charts, and a small line without axes.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'display.dart' show LacquerDisclosure;
import 'paint.dart';
import 'plate.dart' show lacquerText;
import 'theme.dart';

/// A series of a chart, with a name and points.
typedef LacquerChartSeries = RawChartSeries;

/// A point of a series, with `x` and `y`; `y` is null for a missing value.
typedef LacquerChartPoint = RawChartPoint;

/// What the x values of a chart are: numbers, times or categories.
typedef LacquerChartXAxis = RawChartXAxis;

/// A point in a chart, as the index of its series and its own.
typedef LacquerChartPointRef = RawChartPointRef;

/// A slice of a [LacquerPieChart], with a name and a value.
typedef LacquerPieSlice = RawPieSlice;

/// The colour of the series or the slice at [index].
Color lacquerSeriesColor(LacquerColors c, int index) {
  final tones = [c.accent, c.info, c.success, c.danger, c.warning, c.textMuted];
  return RawPalette.seriesColor(tones, index, on: [c.surface], ratio: 3);
}

// The axes' words: 11.5 at the reader's own text size, grown with it.
const double _labelSize = 11.5;

TextStyle _labelStyle(LacquerThemeData theme, TextScaler scaler) =>
    theme.textTheme.secondary.copyWith(
      color: theme.colors.textMuted,
      fontSize: scaler.scale(_labelSize),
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
      // Category names on a numbered axis: a name at each whole x.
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

/// Draws the lines and the labels of the axes.
abstract class _AxesPainter extends CustomPainter {
  _AxesPainter({
    required this.details,
    required this.colors,
    required this.labelStyle,
    required this.direction,
    required this.stroke,
  });

  final RawChartDetails details;
  final LacquerColors colors;
  final TextStyle labelStyle;
  final TextDirection direction;
  final double stroke;

  double get base {
    final d = details;
    return d.y.map(d.y.min <= 0 && d.y.max >= 0 ? 0 : d.y.min);
  }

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

  /// Draws the focus of a bar in [ink]: a line at the start and one at the end
  /// of [r].
  void paintFocus(Canvas canvas, Rect r, Color ink) {
    final brass = Paint()
      ..color = ink
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.butt;
    canvas
      ..drawLine(Offset(r.left + 1, r.top), Offset(r.left + 1, r.bottom), brass)
      ..drawLine(
        Offset(r.right - 1, r.top),
        Offset(r.right - 1, r.bottom),
        brass,
      );
  }

  /// Draws the line that the values stand on.
  void paintBase(Canvas canvas) {
    final plot = details.plotArea;
    final gilt = Paint()
      ..color = colors.metal
      ..strokeWidth = stroke;
    final y = base;
    canvas
      ..drawLine(Offset(plot.left, y), Offset(plot.right, y), gilt)
      ..drawLine(
        Offset(plot.left, y + 2 + stroke),
        Offset(plot.right, y + 2 + stroke),
        gilt,
      );
  }

  void paintAxes(Canvas canvas) {
    final d = details;
    final plot = d.plotArea;
    final rtl = direction == TextDirection.rtl;
    final grid = Paint()
      ..color = colors.line
      ..strokeWidth = stroke;
    for (final t in d.yTicks) {
      canvas.drawLine(
        Offset(plot.left, t.position),
        Offset(plot.right, t.position),
        grid,
      );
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
    // The x labels at a regular step from the first: every one, or every
    // second, third..., the least step at which none touches the next.
    final ticks = d.xTicks;
    final on = lit;
    final picked = on == null
        ? null
        : d.x.map(d.series[on.series].points[on.index].x);
    final painters = [
      for (final t in ticks)
        TextPainter(
          text: TextSpan(
            text: t.label,
            // The picked point's label in the text's own ink.
            style: picked != null && (t.position - picked).abs() < 0.5
                ? labelStyle.copyWith(color: colors.text)
                : labelStyle,
          ),
          textDirection: direction,
          maxLines: 1,
        )..layout(),
    ];
    bool clearAt(int step) {
      for (var i = 0; i + step < ticks.length; i += step) {
        final j = i + step;
        final apart = (ticks[j].position - ticks[i].position).abs();
        if (apart - (painters[i].width + painters[j].width) / 2 < 6) {
          return false;
        }
      }
      return true;
    }

    var step = 1;
    while (step < ticks.length && !clearAt(step)) {
      step++;
    }
    for (var i = 0; i < ticks.length; i += step) {
      final painter = painters[i];
      final left = ticks[i].position - painter.width / 2;
      if (left >= 0 && left + painter.width <= d.size.width) {
        painter.paint(canvas, Offset(left, plot.bottom + 8 + stroke));
      }
    }
    for (final p in painters) {
      p.dispose();
    }
  }

  @override
  bool shouldRepaint(_AxesPainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.labelStyle != labelStyle ||
      old.direction != direction;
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

/// Draws the lines of a chart, and the areas below them.
class _LinePainter extends _AxesPainter {
  _LinePainter({
    required super.details,
    required super.colors,
    required super.labelStyle,
    required super.direction,
    required super.stroke,
    required this.palette,
    required this.filled,
  });

  final List<Color> palette;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final plot = d.plotArea;
    final base = this.base;
    // Each run of points between gaps.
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
    // A lozenge at each point when the points stand apart enough to show
    // them.
    final n = d.series.fold(0, (m, s) => math.max(m, s.points.length));
    final dotted = n > 1 && plot.width / (n - 1) >= 18;
    final dots = {
      for (final runs in lines)
        for (final run in runs)
          if (run.length == 1 || dotted) ...run,
    }..removeAll(picked.map((point) => point.$2));
    // The lozenges are cut free of the lines, on the page, a panel or a colour of
    // the app's own.
    canvas.save();
    clipOut(canvas, Offset.zero & size, [
      for (final o in dots) lacquerLozengePath(o, const Size.square(9)),
      for (final (_, at) in picked)
        lacquerLozengePath(at, const Size.square(13)),
    ]);
    paintAxes(canvas);
    for (final (i, runs) in lines.indexed) {
      final color = palette[i % palette.length];
      for (final run in runs) {
        final path = Path()..moveTo(run.first.dx, run.first.dy);
        for (final o in run.skip(1)) {
          path.lineTo(o.dx, o.dy);
        }
        if (filled && run.length > 1) {
          final wash = Path.from(path)
            ..lineTo(run.last.dx, base)
            ..lineTo(run.first.dx, base)
            ..close();
          // A flat wash of the tone, as a lacquer is laid: no gradient.
          canvas.drawPath(wash, Paint()..color = color.withValues(alpha: 0.18));
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round
            ..color = color,
        );
      }
    }
    paintBase(canvas);
    if (a != null) {
      final x = d.x.map(d.series[a.series].points[a.index].x);
      canvas.drawLine(
        Offset(x, plot.top),
        Offset(x, base),
        Paint()
          ..color = colors.metal.withValues(alpha: 0.7)
          ..strokeWidth = stroke,
      );
      for (final (i, at) in picked) {
        if (focused && i == a.series) {
          // The keys' focus on a point, a small part: a soft wash of
          // polished brass in its own shape under it, never a line round it.
          canvas.drawPath(
            lacquerLozengePath(at, const Size.square(25)),
            Paint()..color = colors.metal.withValues(alpha: 0.38),
          );
        }
      }
    }
    canvas.restore();
    for (final o in dots) {
      canvas.drawPath(
        lacquerLozengePath(o, const Size.square(7)),
        Paint()..color = colors.metal,
      );
    }
    for (final (i, at) in picked) {
      canvas.drawPath(
        lacquerLozengePath(at, const Size.square(9)),
        Paint()..color = palette[i % palette.length],
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      super.shouldRepaint(old) ||
      old.palette != palette ||
      old.filled != filled;
}

List<({int series, int index, Rect rect})> _bars(
  RawChartDetails d,
  TextDirection direction,
) {
  final band = d.x as RawBandScale;
  final base = d.y.map(d.y.min <= 0 && d.y.max >= 0 ? 0 : d.y.min);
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

/// Draws the bars of a chart.
class _BarPainter extends _AxesPainter {
  _BarPainter({
    required super.details,
    required super.colors,
    required super.labelStyle,
    required super.direction,
    required super.stroke,
    required this.palette,
  });

  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final a = lit;
    paintAxes(canvas);
    final gilt = Paint()..color = colors.metal;
    final bars = _bars(d, direction);
    for (final bar in bars) {
      final r = bar.rect;
      final picked = a?.index == bar.index;
      if (r.height < 0.5) {
        // Nothing to stand: a gilt stub on the base; the keys' one with its
        // start and end marked by short brass lines.
        canvas.drawRect(Rect.fromLTWH(r.left, base - 2, r.width, 2), gilt);
        if (picked && focused) {
          paintFocus(
            canvas,
            Rect.fromLTRB(r.left, base - 8, r.right, base),
            colors.metal,
          );
        }
        continue;
      }
      final color = palette[bar.series % palette.length];
      // A block of lacquer, square cut, with a gilt hairline inlaid just
      // inside its edge where it stands tall and wide enough to hold one.
      canvas.drawRect(r, Paint()..color = color);
      if (picked) {
        // Polished: a brass wash over its tone, as the picked share's.
        canvas.drawRect(
          r,
          Paint()..color = colors.metal.withValues(alpha: 0.28),
        );
      }
      // Gilt where it shows on the tone; on a tone as light as the gilt
      // (brass in dark mode), a channel of the ground instead.
      final lum = color.computeLuminance();
      final gold = colors.metal.computeLuminance();
      final shows =
          (math.max(lum, gold) + 0.05) / (math.min(lum, gold) + 0.05) >= 1.6;
      final inlay = Rect.fromLTRB(
        r.left + 3,
        r.top + 5,
        r.right - 3,
        r.bottom - 1,
      );
      final inlaid = inlay.width >= 6 && inlay.height >= 8;
      if (inlaid) {
        canvas.drawRect(
          inlay,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..color = shows
                ? colors.metal.withValues(alpha: picked ? 1 : 0.8)
                : colors.background.withValues(alpha: picked ? 0.7 : 0.45),
        );
      }
      if (picked && focused) {
        // The keys' focus: brass lines inlaid inside the block at its start
        // and end, just within its inlay; never round it.
        paintFocus(
          canvas,
          inlaid
              ? Rect.fromLTRB(
                  inlay.left + 3,
                  inlay.top + 3,
                  inlay.right - 3,
                  inlay.bottom - 3,
                )
              : r.deflate(1),
          shows ? colors.metal : colors.background,
        );
      }
      // Its gilt cap; the picked one stepped, a narrower rule over it.
      canvas.drawRect(Rect.fromLTWH(r.left, r.top, r.width, 2), gilt);
      if (picked) {
        // Its cap stepped with a narrower rule.
        final step = math.min(r.width / 4, 6.0);
        canvas.drawRect(
          Rect.fromLTRB(r.left + step, r.top - 4, r.right - step, r.top - 2),
          gilt,
        );
      }
    }
    paintBase(canvas);
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      super.shouldRepaint(old) || old.palette != palette;
}

class _ReadoutLayout extends SingleChildLayoutDelegate {
  _ReadoutLayout(this.anchor, this.gap);

  final Offset anchor;
  final double gap;

  // As tall as its words: in a short chart it runs past the plot.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (anchor.dx - child.width / 2)
        .clamp(0.0, math.max(0.0, size.width - child.width))
        .toDouble();
    var y = anchor.dy - gap - child.height;
    if (y < 0) y = anchor.dy + gap;
    return Offset(
      x,
      y.clamp(0.0, math.max(0.0, size.height - child.height)).toDouble(),
    );
  }

  @override
  bool shouldRelayout(_ReadoutLayout old) =>
      old.anchor != anchor || old.gap != gap;
}

/// The values of the picked point on a small panel. A screen reader skips it.
class _Readout extends StatelessWidget {
  const _Readout({required this.title, required this.rows, required this.look});

  final String title;
  final List<(Color, String, String)> rows;

  /// The style of the chart, for the outline, the border and the shadows of the
  /// panel.
  final RawStyleOf look;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final text = theme.textTheme.secondary.copyWith(color: c.text);
    final rim =
        look.side ??
        BorderSide(
          color: Color.lerp(c.line, c.metal, 0.45)!,
          width: theme.stroke,
        );
    final shadows = lacquerShadows(look, [
      BoxShadow(
        color: const Color(0xFF000000).withValues(alpha: 0.28),
        blurRadius: 10,
        offset: const Offset(0, 3),
      ),
    ]);
    final outlined =
        look.shape != null || look.borderRadius != null || look.corners != null;
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 220),
        child: DecoratedBox(
          decoration: outlined
              ? RawShapeDecoration(
                  color: c.raised,
                  shape: lacquerShape(
                    theme,
                    RawCorner.none,
                    styleSide: rim,
                    corners: look.corners,
                    shape: look.shape,
                    borderRadius: look.borderRadius,
                  ),
                  shadows: shadows,
                )
              : RawBoxDecoration(
                  color: c.raised,
                  border: rim.style == BorderStyle.none
                      ? null
                      : Border.all(color: rim.color, width: rim.width),
                  boxShadow: shadows,
                ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: LacquerSpacing.medium,
              vertical: LacquerSpacing.small,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.copyWith(fontWeight: FontWeight.w500)),
                for (final (color, label, value) in rows)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomPaint(
                        size: const Size.square(8),
                        painter: _Swatch(color),
                      ),
                      const SizedBox(width: LacquerSpacing.small),
                      Flexible(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: LacquerSpacing.small,
                          children: [
                            Text(
                              label,
                              style: text.copyWith(color: c.textMuted),
                            ),
                            Text(
                              value,
                              style: text.copyWith(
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
      ),
    );
  }
}

class _Swatch extends CustomPainter {
  const _Swatch(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lacquerLozengePath(size.center(Offset.zero), size),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Swatch old) => old.color != color;
}

/// The names of the series, each with its colour.
class _Legend extends StatelessWidget {
  const _Legend({required this.entries, this.ink});

  final List<(Color, String)> entries;
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return ExcludeSemantics(
      child: Wrap(
        spacing: LacquerSpacing.regular,
        runSpacing: LacquerSpacing.tight,
        children: [
          for (final (color, label) in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size.square(9),
                  painter: _Swatch(color),
                ),
                const SizedBox(width: LacquerSpacing.small),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.secondary.copyWith(
                      color: ink ?? theme.colors.textMuted,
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

/// A chart with axes, the values of the picked point, and a legend for two
/// series or more.
class _Cartesian extends StatelessWidget {
  const _Cartesian({
    required this.series,
    required this.semanticLabel,
    required this.xAxis,
    required this.categories,
    required this.formatX,
    required this.formatY,
    required this.height,
    required this.palette,
    required this.paint,
    required this.look,
    this.yIncludesZero = true,
    this.semanticSummary,
    this.onActivePointChanged,
    this.showTableToggle = false,
    this.labelHeader,
  });

  final RawStyleOf look;
  final bool showTableToggle;
  final String? labelHeader;

  final List<RawChartSeries> series;
  final String semanticLabel;
  final RawChartXAxis xAxis;
  final List<String>? categories;
  final String Function(double)? formatX;
  final String Function(double)? formatY;
  final double height;
  final List<Color> palette;
  final CustomPainter Function(
    RawChartDetails details,
    TextStyle labels,
    TextDirection direction,
  )
  paint;
  final bool yIncludesZero;
  final String? semanticSummary;
  final ValueChanged<LacquerChartPointRef?>? onActivePointChanged;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labels = _labelStyle(
      theme,
      scaler,
    ).copyWith(color: look.foregroundColor).merge(look.textStyle);
    // The room for the axes' words grows with them: the y labels' column at
    // the reading start, the x labels' row under the plot.
    final grown = scaler.scale(_labelSize) / _labelSize;
    final box = lacquerSizeOf(look, Size(double.infinity, height));
    final words =
        formatX ??
        (xAxis == RawChartXAxis.linear && categories != null
            ? (double x) => _xWords(l, xAxis, x, categories, null)
            : null);
    final room =
        (look.padding(direction) ??
                EdgeInsetsDirectional.fromSTEB(
                  8 + 36 * grown,
                  12,
                  12,
                  12 + 16 * grown,
                ))
            .resolve(direction);
    Widget chartOf(VoidCallback showTable) => SizedBox(
      width: box.width.isFinite ? box.width : null,
      height: box.height,
      child: RawChart(
        onShowTable: showTable,
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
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
                style: labels,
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
              CustomPaint(size: d.size, painter: paint(d, labels, direction)),
              if (a != null && at != null)
                Positioned.fill(
                  child: CustomSingleChildLayout(
                    delegate: _ReadoutLayout(
                      at,
                      d.activeBy == PointerDeviceKind.touch ? 40 : 14,
                    ),
                    child: _Readout(
                      look: look,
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
    Widget framed(VoidCallback showTable) {
      final chart = chartOf(showTable);
      if (series.length < 2) return chart;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: chart),
          const SizedBox(height: LacquerSpacing.medium),
          _Legend(
            ink: look.foregroundColor,
            entries: [
              for (final (i, s) in series.indexed)
                (palette[i % palette.length], s.label),
            ],
          ),
        ],
      );
    }

    return _WithTable(
      height: box.height,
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

/// A line chart.
///
/// The mouse, a finger or the arrow keys pick a point and show its values.
///
/// ```dart
/// LacquerLineChart(
///   semanticLabel: 'Pages a day',
///   series: const [
///     LacquerChartSeries(
///       label: 'Pages',
///       points: [LacquerChartPoint(0, 12), LacquerChartPoint(1, 30), LacquerChartPoint(2, 18)],
///     ),
///   ],
/// )
/// ```
class LacquerLineChart extends StatelessWidget {
  /// A line for each of the [series].
  const LacquerLineChart({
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
  final List<LacquerChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// What the x values are.
  final LacquerChartXAxis xAxis;

  /// The names of the whole x values, such as days or months.
  final List<String>? categories;

  /// Writes a value of x; when null, a number or a date in the app's language.
  final String Function(double value)? formatX;

  /// Writes a value of y; when null, a number in the app's language.
  final String Function(double value)? formatY;

  /// Whether the y axis always includes 0.
  final bool yIncludesZero;

  /// Its height.
  final double height;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<LacquerChartPointRef?>? onActivePointChanged;

  /// Its style, over [LacquerThemeData.chartStyle].
  ///
  /// Doesn't use `backgroundColor` and `iconSize`. Also uses `sideColor`,
  /// `depth` and `shadows`.
  final LacquerStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _line(context, filled: false);

  Widget _line(BuildContext context, {required bool filled}) {
    final theme = LacquerTheme.of(context);
    final look = RawStyleOf([style, theme.chartStyle], const {});
    final c = theme.colors;
    final inks = look.sideColor == null ? c : c.copyWith(metal: look.sideColor);
    final palette = [
      for (var i = 0; i < series.length; i++) lacquerSeriesColor(c, i),
    ];
    return _Cartesian(
      series: series,
      semanticLabel: semanticLabel,
      semanticSummary: semanticSummary,
      xAxis: xAxis,
      categories: categories,
      formatX: formatX,
      formatY: formatY,
      height: height,
      palette: palette,
      yIncludesZero: yIncludesZero,
      onActivePointChanged: onActivePointChanged,
      look: look,
      showTableToggle: showTableToggle,
      labelHeader: labelHeader,
      paint: (d, labels, direction) => _LinePainter(
        details: d,
        colors: inks,
        labelStyle: labels,
        direction: direction,
        stroke: theme.stroke,
        palette: palette,
        filled: filled,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(EnumProperty<LacquerChartXAxis>('xAxis', xAxis))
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

/// A line chart with the area below each line filled, for amounts.
///
/// ```dart
/// LacquerAreaChart(
///   semanticLabel: 'Minutes read',
///   series: const [
///     LacquerChartSeries(
///       label: 'Minutes',
///       points: [LacquerChartPoint(0, 12), LacquerChartPoint(1, 20), LacquerChartPoint(2, 15)],
///     ),
///   ],
/// )
/// ```
class LacquerAreaChart extends LacquerLineChart {
  /// An area for each of the [series].
  const LacquerAreaChart({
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
  Widget build(BuildContext context) => _line(context, filled: true);
}

/// A bar chart, with a bar for each category and each of the [series].
///
/// The mouse, a finger or the arrow keys pick a category and show its values.
///
/// ```dart
/// LacquerBarChart(
///   semanticLabel: 'Books finished',
///   categories: const ['Sep', 'Oct', 'Nov'],
///   series: const [
///     LacquerChartSeries(
///       label: 'Books',
///       points: [LacquerChartPoint(0, 3), LacquerChartPoint(1, 5), LacquerChartPoint(2, 4)],
///     ),
///   ],
/// )
/// ```
class LacquerBarChart extends StatelessWidget {
  /// A bar for each category and each of the [series].
  const LacquerBarChart({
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

  /// The series. The `x` of each point is the index of its category.
  final List<LacquerChartSeries> series;

  /// The names of the categories, in order.
  final List<String> categories;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes a value; when null, a number in the app's language.
  final String Function(double value)? formatY;

  /// Its height.
  final double height;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Called with the picked bar, or with null when none is picked any more.
  final ValueChanged<LacquerChartPointRef?>? onActivePointChanged;

  /// Its style, over [LacquerThemeData.chartStyle].
  ///
  /// Doesn't use `backgroundColor` and `iconSize`. Also uses `sideColor`,
  /// `depth` and `shadows`.
  final LacquerStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final look = RawStyleOf([style, theme.chartStyle], const {});
    final c = theme.colors;
    final inks = look.sideColor == null ? c : c.copyWith(metal: look.sideColor);
    final palette = [
      for (var i = 0; i < series.length; i++) lacquerSeriesColor(c, i),
    ];
    return _Cartesian(
      series: series,
      semanticLabel: semanticLabel,
      semanticSummary: semanticSummary,
      xAxis: RawChartXAxis.band,
      categories: categories,
      formatX: null,
      formatY: formatY,
      height: height,
      palette: palette,
      onActivePointChanged: onActivePointChanged,
      look: look,
      showTableToggle: showTableToggle,
      labelHeader: labelHeader,
      paint: (d, labels, direction) => _BarPainter(
        details: d,
        colors: inks,
        labelStyle: labels,
        direction: direction,
        stroke: theme.stroke,
        palette: palette,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(IntProperty('categories', categories.length))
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

/// A pie chart with a hole, and a legend below it.
///
/// The mouse, a finger or the arrow keys pick a slice and show its value.
///
/// ```dart
/// LacquerPieChart(
///   semanticLabel: 'Reading by shelf',
///   centerLabel: '42',
///   centerCaption: 'books',
///   slices: const [
///     LacquerPieSlice(label: 'Fiction', value: 24),
///     LacquerPieSlice(label: 'Poetry', value: 10),
///     LacquerPieSlice(label: 'Essays', value: 8),
///   ],
/// )
/// ```
class LacquerPieChart extends StatelessWidget {
  /// A donut of [slices].
  const LacquerPieChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.formatValue,
    this.centerLabel,
    this.centerCaption,
    this.size = 200,
    this.holeRadius = 0.6,
    this.semanticSummary,
    this.onActiveSliceChanged,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(holeRadius >= 0 && holeRadius < 1);

  /// The slices.
  final List<LacquerPieSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes a value; when null, a number in the app's language.
  final String Function(double value)? formatValue;

  /// The text in the middle, such as the total.
  final String? centerLabel;

  /// A smaller text below [centerLabel].
  final String? centerCaption;

  /// The width and height.
  final double size;

  /// The size of the hole, from 0 for none to just under 1.
  final double holeRadius;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Called with the index of the picked slice, or with null when none is
  /// picked any more.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Its style, over [LacquerThemeData.chartStyle].
  ///
  /// Doesn't use `backgroundColor` and `iconSize`. Also uses `sideColor`,
  /// `depth` and `shadows`.
  final LacquerStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final look = RawStyleOf([style, theme.chartStyle], const {});
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final palette = [
      for (var i = 0; i < slices.length; i++) lacquerSeriesColor(c, i),
    ];
    Widget pieOf(VoidCallback showTable) => SizedBox.fromSize(
      size: lacquerSizeOf(look, Size.square(size)),
      child: RawPieChart(
        onShowTable: showTable,
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        slices: slices,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        formatValue: formatValue,
        holeRadius: holeRadius,
        padding:
            look.padding(Directionality.of(context)) ?? const EdgeInsets.all(6),
        onActiveSliceChanged: onActiveSliceChanged,
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: d.size,
                painter: _PiePainter(
                  details: d,
                  palette: palette,
                  metal: look.sideColor ?? c.metal,
                  stroke: theme.stroke,
                ),
              ),
              if (centerLabel != null || centerCaption != null)
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (centerLabel != null)
                            Text(
                              centerLabel!,
                              style: theme.textTheme.title
                                  .copyWith(
                                    color: look.foregroundColor ?? c.text,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  )
                                  .merge(look.textStyle),
                            ),
                          if (centerCaption != null)
                            Text(
                              centerCaption!,
                              style: theme.textTheme.secondary.copyWith(
                                color: look.foregroundColor ?? c.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (a != null && at != null)
                Positioned.fill(
                  child: CustomSingleChildLayout(
                    delegate: _ReadoutLayout(
                      at,
                      d.activeBy == PointerDeviceKind.touch ? 40 : 10,
                    ),
                    child: _Readout(
                      look: look,
                      title: d.slices[a].label,
                      rows: [
                        (
                          palette[a % palette.length],
                          l.formatPercent(d.slices[a].share),
                          formatValue?.call(d.slices[a].value) ??
                              l.formatFigure(d.slices[a].value),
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
    return _WithTable(
      toggle: showTableToggle,
      chart: (showTable) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          pieOf(showTable),
          const SizedBox(height: LacquerSpacing.medium),
          _Legend(
            ink: look.foregroundColor,
            entries: [
              for (final (i, s) in slices.indexed)
                (palette[i % palette.length], s.label),
            ],
          ),
        ],
      ),
      table: () => RawChartTable.slices(
        slices: slices,
        formatValue: formatValue,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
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

  @override
  Widget build(BuildContext context) => RawChartBounds(
    plotHeight: widget.height,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: widget.chart(() => setState(() => _open = true))),
        if (widget.toggle || _open) ...[
          const SizedBox(height: LacquerSpacing.medium),
          LacquerDisclosure(
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            expanded: _open,
            onExpansionChanged: (open) => setState(() => _open = open),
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
  final theme = LacquerTheme.of(context);
  final c = theme.colors;
  final numeric = cell.column > 0;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: cell.isHeader ? c.metal : c.line,
          width: theme.stroke,
        ),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: LacquerSpacing.small,
        vertical: LacquerSpacing.medium,
      ),
      child: lacquerText(
        Text(cell.text),
        caps: cell.isHeader,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: cell.isHeader
            ? theme.textTheme.label.copyWith(color: c.textMuted)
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
    required this.metal,
    required this.stroke,
  });

  final RawPieChartDetails details;
  final List<Color> palette;
  final Color metal;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final focused = d.states.contains(WidgetState.focused);
    // The slice read out; before the first arrow, the keys' place: the first.
    final lit = d.active ?? (focused && d.slices.isNotEmpty ? 0 : null);
    for (final (i, s) in d.slices.indexed) {
      if (s.sweepAngle.abs() < 0.001) continue;
      final push = lit == i ? 5.0 : 0.0;
      final centre = d.centre + Offset.fromDirection(s.midAngle, push);
      final path = d.slicePath(s, out: push);
      canvas
        // Each share parted from the next by a gilt hairline inlaid in a
        // fine channel, which is open down to the ground.
        ..drawPath(
          d.slicePath(s, gap: 3, out: push),
          Paint()..color = palette[i % palette.length],
        )
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..color = metal,
        );
      if (lit == i) {
        // Polished: a brass wash over its tone.
        canvas.drawPath(path, Paint()..color = metal.withValues(alpha: 0.28));
        if (focused) {
          // The keys' focus: slim brass lines inlaid along its start and
          // end edges.
          final inner = d.holeRadius > 0 ? d.holeRadius + 2 : 0.0;
          final brass = Paint()
            ..color = metal
            ..strokeWidth = 2.5;
          for (final angle in [s.startAngle, s.startAngle + s.sweepAngle]) {
            final dir = Offset(math.cos(angle), math.sin(angle));
            canvas.drawLine(
              centre + dir * inner,
              centre + dir * (d.radius - 1),
              brass,
            );
          }
        }
      }
    }
    // A gilt ring round the medallion at the centre.
    if (d.holeRadius > 0) {
      canvas.drawCircle(
        d.centre,
        d.holeRadius - 4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = metal,
      );
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.details != details ||
      old.palette != palette ||
      old.metal != metal ||
      old.stroke != stroke;
}

/// A small line chart without axes, such as beside a number.
///
/// ```dart
/// const LacquerSparkline(values: [3, 5, 4, 8, 6], semanticLabel: 'Pages this week')
/// ```
class LacquerSparkline extends StatelessWidget {
  /// A sparkline of [values].
  const LacquerSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width,
    this.height = 40,
    this.formatValue,
    this.style,
  });

  /// The values, in order.
  final List<double> values;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width; null fills the space.
  final double? width;

  /// The height.
  final double height;

  /// Writes the last value for a screen reader; when null, a number in the
  /// app's language.
  final String Function(double value)? formatValue;

  /// Its style, over [LacquerThemeData.chartStyle].
  ///
  /// Uses only `sideColor`, `minimumSize`, `maximumSize` and `fixedSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.chartStyle], const {});
    final l = RawWidgetsLocalizations.of(context);
    return RawValueSemantics(
      label: semanticLabel,
      value: values.isEmpty
          ? null
          : formatValue?.call(values.last) ?? l.formatFigure(values.last),
      child: ExcludeSemantics(
        child: lacquerSized(
          look,
          SizedBox(
            width: width ?? double.infinity,
            height: height,
            child: CustomPaint(
              painter: _SparkPainter(
                values: values,
                line: look.sideColor ?? lacquerSeriesColor(c, 0),
                direction: Directionality.of(context),
              ),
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('values', values.length));
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({
    required this.values,
    required this.line,
    required this.direction,
  });

  final List<double> values;
  final Color line;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final span = high - low == 0 ? 1 : high - low;
    const inset = 5.0;
    final rtl = direction == TextDirection.rtl;
    Offset at(int i) {
      final t = values.length == 1 ? 1.0 : i / (values.length - 1);
      final x = inset + (size.width - 2 * inset) * (rtl ? 1 - t : t);
      final y =
          size.height -
          inset -
          (size.height - 2 * inset) * ((values[i] - low) / span);
      return Offset(x, y);
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    final end = at(values.length - 1);
    canvas.save();
    // The lozenge is cut free of the line, on whatever the words stand on.
    clipOut(canvas, Offset.zero & size, [
      lacquerLozengePath(end, const Size.square(10)),
    ]);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = line,
    );
    canvas
      ..restore()
      ..drawPath(
        lacquerLozengePath(end, const Size.square(7)),
        Paint()..color = line,
      );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(old.values, values) ||
      old.line != line ||
      old.direction != direction;
}
