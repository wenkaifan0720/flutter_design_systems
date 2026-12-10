/// Cyberdeck's data charts built on ui_core's [RawChart] and [RawPieChart]:
/// [CyberdeckLineChart], [CyberdeckBarChart], [CyberdeckAreaChart],
/// [CyberdeckDonutChart], and [CyberdeckSparkline].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'label.dart';
import 'theme.dart';

List<Color> _seriesPalette(CyberdeckColors c) => [
  c.brightness == Brightness.dark ? c.fill : c.fillEdge,
  c.lineText,
  c.mark,
  c.info,
  c.success,
];

/// A crisp polygonal line chart on ui_core's [RawChart] with diamond point
/// markers and ruled grid lines.
///
/// ```dart
/// const CyberdeckLineChart(semanticLabel: 'Books read', series: [RawChartSeries(label: '2026', points: [RawChartPoint(0, 2), RawChartPoint(1, 5)])])
/// ```
class CyberdeckLineChart extends StatelessWidget {
  /// A line chart plotting [series].
  const CyberdeckLineChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.height = 180,
    this.categories,
    this.style,
  });

  /// Series to plot.
  final List<RawChartSeries> series;

  /// Screen-reader summary label.
  final String semanticLabel;

  /// Chart canvas height in logical pixels.
  final double height;

  /// Optional category labels along the x-axis.
  final List<String>? categories;

  /// Overrides, over [CyberdeckThemeData.chartStyle] and
  /// [CyberdeckThemeData.cardStyle]: the frame's `fill`, `edge` or `side`,
  /// `shape`, `corners` and `padding`; the axis words' `foreground` and
  /// `textStyle`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) => _DeckCartesianChart(
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    categories: categories,
    mode: _ChartMode.line,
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

/// A flat bar chart on ui_core's [RawChart] using Cyberdeck's palette text colours.
///
/// ```dart
/// const CyberdeckBarChart(semanticLabel: 'Pages per month', series: [RawChartSeries(label: 'Pages', points: [RawChartPoint(0, 120), RawChartPoint(1, 240)])])
/// ```
class CyberdeckBarChart extends StatelessWidget {
  /// A bar chart plotting [series].
  const CyberdeckBarChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.height = 180,
    this.categories,
    this.style,
  });

  /// Series to plot.
  final List<RawChartSeries> series;

  /// Screen-reader summary label.
  final String semanticLabel;

  /// Chart canvas height in logical pixels.
  final double height;

  /// Optional category labels along the x-axis.
  final List<String>? categories;

  /// Overrides, over [CyberdeckThemeData.chartStyle] and
  /// [CyberdeckThemeData.cardStyle]: the frame's `fill`, `edge` or `side`,
  /// `shape`, `corners` and `padding`; the axis words' `foreground` and
  /// `textStyle`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) => _DeckCartesianChart(
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    categories: categories,
    mode: _ChartMode.bar,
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

/// A flat filled area chart on ui_core's [RawChart].
///
/// ```dart
/// const CyberdeckAreaChart(semanticLabel: 'Reading pace', series: [RawChartSeries(label: 'Hours', points: [RawChartPoint(0, 3), RawChartPoint(1, 6)])])
/// ```
class CyberdeckAreaChart extends StatelessWidget {
  /// An area chart plotting [series].
  const CyberdeckAreaChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.height = 180,
    this.categories,
    this.style,
  });

  /// Series to plot.
  final List<RawChartSeries> series;

  /// Screen-reader summary label.
  final String semanticLabel;

  /// Chart canvas height in logical pixels.
  final double height;

  /// Optional category labels along the x-axis.
  final List<String>? categories;

  /// Overrides, over [CyberdeckThemeData.chartStyle] and
  /// [CyberdeckThemeData.cardStyle]: the frame's `fill`, `edge` or `side`,
  /// `shape`, `corners` and `padding`; the axis words' `foreground` and
  /// `textStyle`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) => _DeckCartesianChart(
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    categories: categories,
    mode: _ChartMode.area,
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

/// A compact inline telemetry sparkline on ui_core's [RawChart].
///
/// ```dart
/// const CyberdeckSparkline(semanticLabel: 'Weekly activity', values: [2, 5, 3, 7, 6])
/// ```
class CyberdeckSparkline extends StatelessWidget {
  /// A sparkline plotting [values].
  const CyberdeckSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width = 120,
    this.height = 36,
    this.color,
    this.style,
  });

  /// Sequential numeric values.
  final List<double> values;

  /// Screen-reader summary label.
  final String semanticLabel;

  /// Width in logical pixels.
  final double width;

  /// Height in logical pixels.
  final double height;

  /// Optional stroke color override.
  final Color? color;

  /// Overrides, over [CyberdeckThemeData.chartStyle]: `foreground` for the
  /// line (under [color]), `side` width for its stroke, `padding`.
  ///
  /// Reads only `foreground`, `side`, `padding`, `minimumSize`, `maximumSize`
  /// and `fixedSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.chartStyle], const {});
    final ink =
        color ??
        layered.foregroundColor ??
        (c.brightness == Brightness.dark ? c.fill : c.fillEdge);
    final series = [
      RawChartSeries(
        label: semanticLabel,
        points: [
          for (var i = 0; i < values.length; i++)
            RawChartPoint(i.toDouble(), values[i]),
        ],
      ),
    ];
    return cyberdeckSized(
      layered,
      SizedBox(
        width: width,
        height: height,
        child: RawChart(
          series: series,
          semanticLabel: semanticLabel,
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(CyberdeckSpacing.tight),
          builder: (context, details) => CustomPaint(
            size: details.size,
            painter: _SparklinePainter(
              details: details,
              color: ink,
              stroke: layered.side?.width,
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

/// A flat segmented donut chart on ui_core's [RawPieChart] with a crisp mono
/// center total and palette text colours.
///
/// ```dart
/// const CyberdeckDonutChart(semanticLabel: 'Shelf breakdown', slices: [RawPieSlice(label: 'Finished', value: 12), RawPieSlice(label: 'Reading', value: 5)])
/// ```
class CyberdeckDonutChart extends StatelessWidget {
  /// A donut chart displaying [slices].
  const CyberdeckDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 160,
    this.holeRadius = 0.56,
    this.centerLabel,
    this.showLegend = true,
    this.style,
  });

  /// Data slices.
  final List<RawPieSlice> slices;

  /// Screen-reader summary label.
  final String semanticLabel;

  /// Outer chart square dimension.
  final double size;

  /// Inner hole radius fraction (`0` for solid pie, `0.56` default donut).
  final double holeRadius;

  /// Optional center read-out, any widget, set in the read-out surface;
  /// defaults to the total value.
  final Widget? centerLabel;

  /// Whether to show the slice legend alongside the donut.
  final bool showLegend;

  /// Overrides, over [CyberdeckThemeData.chartStyle]: `fill` for the
  /// donut's background, `edge` for the slices' seams, `foreground` and
  /// `textStyle` for the read-outs, `padding`.
  ///
  /// `side`, `shape`, `borderRadius` and `corners` don't apply: a donut is a
  /// ring of arcs, its legend's keys the look's own.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.chartStyle], const {});
    final inks = _seriesPalette(c);
    final total = slices.fold<double>(0, (sum, s) => sum + s.value);
    final Widget readout =
        centerLabel ??
        Text(
          total == total.roundToDouble()
              ? total.round().toString()
              : total.toStringAsFixed(1),
        );
    final words = cyberdeckTextOf(
      theme.textTheme.mono.copyWith(
        fontWeight: FontWeight.w700,
        color: layered.foregroundColor ?? c.text,
      ),
      layered.textStyle,
    );
    final donut = SizedBox.square(
      dimension: size,
      child: RawPieChart(
        slices: slices,
        semanticLabel: semanticLabel,
        holeRadius: holeRadius,
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.all(CyberdeckSpacing.small),
        builder: (context, details) {
          final active = details.active;
          final Widget label = active != null && active < details.slices.length
              ? Text(details.slices[active].label.toUpperCase())
              : readout;
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: details.size,
                painter: _DonutPainter(
                  details: details,
                  inks: inks,
                  ground: layered.backgroundColor ?? c.surface,
                  edge: layered.sideColor ?? c.edge,
                ),
              ),
              if (holeRadius > 0.35)
                cyberdeckText(context, label, style: words),
            ],
          );
        },
      ),
    );
    if (!showLegend) return donut;
    return cyberdeckSized(
      layered,
      Wrap(
        spacing: CyberdeckSpacing.regular,
        runSpacing: CyberdeckSpacing.small,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          donut,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, slice) in slices.indexed)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i + 1 < slices.length ? CyberdeckSpacing.tight : 0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: inks[i % inks.length],
                          border: Border.all(color: c.edge),
                        ),
                      ),
                      const SizedBox(width: CyberdeckSpacing.small),
                      Text(
                        '${slice.label.toUpperCase()}  '
                        '${slice.value == slice.value.roundToDouble() ? slice.value.round() : slice.value.toStringAsFixed(1)}',
                        style: cyberdeckTextOf(
                          theme.textTheme.mono.copyWith(
                            fontSize: 12,
                            color: layered.foregroundColor ?? c.text,
                          ),
                          layered.textStyle,
                        ),
                      ),
                    ],
                  ),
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
      ..add(IntProperty('slices', slices.length));
  }
}

enum _ChartMode { line, bar, area }

class _DeckCartesianChart extends StatelessWidget {
  const _DeckCartesianChart({
    required this.series,
    required this.semanticLabel,
    required this.height,
    required this.categories,
    required this.mode,
    this.style,
  });

  final List<RawChartSeries> series;
  final String semanticLabel;
  final double height;
  final List<String>? categories;
  final _ChartMode mode;
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.chartStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final inks = _seriesPalette(c);
    return cyberdeckSized(
      layered,
      DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? c.surface,
          shape: border.copyWith(
            side:
                layered.side ??
                BorderSide(
                  color: layered.sideColor ?? c.rule,
                  width: theme.stroke,
                ),
          ),
        ),
        child: SizedBox(
          height: height,
          child: RawChart(
            series: series,
            semanticLabel: semanticLabel,
            xAxis: categories != null
                ? RawChartXAxis.band
                : RawChartXAxis.linear,
            categories: categories,
            // The value axis stands at the reading start: on the right in a
            // right-to-left app, where the x scale runs from the right too.
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsetsDirectional.fromSTEB(
                  44,
                  CyberdeckSpacing.regular,
                  CyberdeckSpacing.regular,
                  28,
                ),
            builder: (context, details) => CustomPaint(
              size: details.size,
              painter: _CartesianPainter(
                details: details,
                inks: inks,
                // The first series a column of the fill text colour, edged
                // in the colour that holds it on paper; the reading picked
                // in the focus block's colour.
                body: c.fill,
                bodyEdge: c.fillEdge,
                picked: c.focus,
                capitals: theme.textTheme.lettering.capitals,
                ruleColor: c.rule,
                axisColor: c.edge,
                labelStyle: cyberdeckTextOf(
                  theme.textTheme.mono.copyWith(
                    fontSize: 11,
                    color: layered.foregroundColor ?? c.textMuted,
                  ),
                  layered.textStyle,
                ),
                categories: categories,
                mode: mode,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartesianPainter extends CustomPainter {
  const _CartesianPainter({
    required this.details,
    required this.inks,
    required this.body,
    required this.bodyEdge,
    required this.picked,
    required this.capitals,
    required this.ruleColor,
    required this.axisColor,
    required this.labelStyle,
    required this.categories,
    required this.mode,
  });

  final RawChartDetails details;
  final List<Color> inks;
  final Color body;
  final Color bodyEdge;
  final Color picked;

  /// Whether the category names are set in capitals, as the theme's
  /// lettering sets its labels (a script without capitals keeps its
  /// letters).
  final bool capitals;
  final Color ruleColor;
  final Color axisColor;
  final TextStyle labelStyle;
  final List<String>? categories;
  final _ChartMode mode;

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset anchor, {
    bool rightAlign = false,
    bool centerX = false,
    bool centerY = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: capitals ? text.toUpperCase() : text,
        style: labelStyle,
      ),
      textDirection: details.textDirection,
      maxLines: 1,
    )..layout();
    try {
      final dx = rightAlign
          ? anchor.dx - tp.width
          : (centerX ? anchor.dx - tp.width / 2 : anchor.dx);
      final dy = centerY ? anchor.dy - tp.height / 2 : anchor.dy;
      tp.paint(canvas, Offset(dx, dy));
    } finally {
      tp.dispose();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final area = details.plotArea;
    if (area.isEmpty) return;
    final gridPaint = Paint()
      ..color = ruleColor
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1.5;
    // The value axis and its labels at the reading start, as RawChart puts
    // the x scale's start there: Monday on the right in Arabic.
    final rtl = details.textDirection == TextDirection.rtl;
    final axisX = rtl ? area.right : area.left;

    for (final tick in details.yTicks) {
      final y = details.y.map(tick.value);
      // The HUD's rules dashed, under the solid axes.
      for (var x = area.left; x < area.right; x += 10) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 6, area.right), y),
          gridPaint,
        );
      }
      _drawLabel(
        canvas,
        tick.label,
        Offset(rtl ? area.right + 6 : area.left - 6, y),
        rightAlign: !rtl,
        centerY: true,
      );
    }
    canvas.drawLine(
      Offset(area.left, area.bottom),
      Offset(area.right, area.bottom),
      axisPaint,
    );
    canvas.drawLine(
      Offset(axisX, area.top),
      Offset(axisX, area.bottom),
      axisPaint,
    );
    // The plot's far corners bracketed, as the deck frames a readout.
    const arm = 8.0;
    final farX = rtl ? area.left : area.right;
    final inward = rtl ? arm : -arm;
    canvas
      ..drawLine(
        Offset(farX, area.top),
        Offset(farX + inward, area.top),
        axisPaint,
      )
      ..drawLine(
        Offset(farX, area.top),
        Offset(farX, area.top + arm),
        axisPaint,
      )
      ..drawLine(
        Offset(axisX, area.top),
        Offset(axisX - inward, area.top),
        axisPaint,
      )
      ..drawLine(
        Offset(farX, area.bottom),
        Offset(farX, area.bottom - arm),
        axisPaint,
      );

    if (mode == _ChartMode.bar) {
      final sCount = math.max(1, details.series.length);
      final pCount = details.series.isEmpty
          ? 1
          : math.max(1, details.series.first.points.length);
      final slotW = area.width / pCount;
      final barW = ((slotW * 0.62) / sCount).clamp(4.0, 40.0);
      // The first point's slot at the reading start.
      double slotCentre(int i) =>
          rtl ? area.right - slotW * (i + 0.5) : area.left + slotW * (i + 0.5);
      for (var i = 0; i < pCount; i++) {
        final cx = slotCentre(i);
        final cat = categories != null && i < categories!.length
            ? categories![i]
            : (i < details.xTicks.length
                  ? details.xTicks[i].label
                  : '${i + 1}');
        _drawLabel(canvas, cat, Offset(cx, area.bottom + 6), centerX: true);
      }
      final active = details.active;
      final edge = Paint()
        ..color = bodyEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      for (var s = 0; s < details.series.length; s++) {
        final pts = details.series[s].points;
        for (var i = 0; i < pts.length; i++) {
          final yVal = pts[i].y;
          if (yVal == null) continue;
          final cx = slotCentre(i);
          // Nought a stub on the base line, told from a reading missing.
          final top = math.min(details.y.map(yVal), area.bottom - 2);
          final lit = active?.series == s && active?.index == i;
          final paint = Paint()
            ..color = lit
                ? picked
                : s == 0
                ? body
                : inks[s % inks.length];
          // A slot's series run from its reading start too.
          final Rect bar;
          if (rtl) {
            final right = cx + (barW * sCount) / 2 - s * barW;
            bar = Rect.fromLTRB(right - barW + 2, top, right, area.bottom);
          } else {
            final left = cx - (barW * sCount) / 2 + s * barW;
            bar = Rect.fromLTRB(left, top, left + barW - 2, area.bottom);
          }
          canvas.drawRect(bar, paint);
          if (s == 0 && !lit) canvas.drawRect(bar.deflate(0.75), edge);
        }
      }
      return;
    }

    // Inset line/area points by 8 px from the Y-axis and right border so
    // diamond markers never overlap the vertical axis stroke.
    const xPad = 8.0;
    final usableW = math.max(1.0, area.width - xPad * 2);
    double mapX(double x) {
      final frac = area.width <= 0
          ? 0.0
          : ((details.x.map(x) - area.left) / area.width).clamp(0.0, 1.0);
      return area.left + xPad + frac * usableW;
    }

    if (categories != null && categories!.isNotEmpty) {
      for (var i = 0; i < categories!.length; i++) {
        final cx = mapX(i.toDouble());
        _drawLabel(
          canvas,
          categories![i],
          Offset(cx, area.bottom + 6),
          centerX: true,
        );
      }
    } else {
      for (final tick in details.xTicks) {
        _drawLabel(
          canvas,
          tick.label,
          Offset(mapX(tick.value), area.bottom + 6),
          centerX: true,
        );
      }
    }

    for (var s = 0; s < details.series.length; s++) {
      final color = inks[s % inks.length];
      final pts = details.series[s].points;
      final path = Path();
      final fillPath = Path();
      Offset? first;
      Offset? last;
      for (final p in pts) {
        if (p.y == null) continue;
        final pos = Offset(mapX(p.x), details.y.map(p.y!));
        if (first == null) {
          first = pos;
          path.moveTo(pos.dx, pos.dy);
          fillPath.moveTo(pos.dx, area.bottom);
          fillPath.lineTo(pos.dx, pos.dy);
        } else {
          path.lineTo(pos.dx, pos.dy);
          fillPath.lineTo(pos.dx, pos.dy);
        }
        last = pos;
      }
      if (first != null && last != null && mode == _ChartMode.area) {
        fillPath
          ..lineTo(last.dx, area.bottom)
          ..close();
        canvas.drawPath(
          fillPath,
          Paint()..color = color.withValues(alpha: 0.22),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      final marker = Paint()..color = color;
      for (var i = 0; i < pts.length; i++) {
        if (pts[i].y == null) continue;
        final pos = Offset(mapX(pts[i].x), details.y.map(pts[i].y!));
        final active =
            details.active?.series == s && details.active?.index == i;
        paintCyberdeckDiamond(
          canvas,
          pos,
          active ? 5.0 : 3.2,
          active ? (Paint()..color = picked) : marker,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CartesianPainter old) =>
      old.details != details ||
      old.mode != mode ||
      old.body != body ||
      old.bodyEdge != bodyEdge ||
      old.picked != picked ||
      old.capitals != capitals;
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.details,
    required this.color,
    this.stroke,
  });

  final RawChartDetails details;
  final Color color;
  final double? stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (details.series.isEmpty) return;
    final pts = details.series.first.points;
    final path = Path();
    var started = false;
    Offset? last;
    for (final p in pts) {
      if (p.y == null) continue;
      final pos = Offset(details.x.map(p.x), details.y.map(p.y!));
      if (!started) {
        path.moveTo(pos.dx, pos.dy);
        started = true;
      } else {
        path.lineTo(pos.dx, pos.dy);
      }
      last = pos;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke ?? 1.75,
    );
    if (last != null) {
      paintCyberdeckDiamond(canvas, last, 3.0, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.details != details || old.color != color || old.stroke != stroke;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.details,
    required this.inks,
    required this.ground,
    required this.edge,
  });

  final RawPieChartDetails details;
  final List<Color> inks;
  final Color ground;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Rect.fromCircle(
      center: details.centre,
      radius: details.radius,
    );
    final gapPaint = Paint()
      ..color = ground
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    for (var i = 0; i < details.slices.length; i++) {
      final s = details.slices[i];
      final paint = Paint()..color = inks[i % inks.length];
      canvas.drawArc(outer, s.startAngle, s.sweepAngle, true, paint);
      canvas.drawArc(outer, s.startAngle, s.sweepAngle, true, gapPaint);
    }
    if (details.holeRadius > 0) {
      canvas.drawCircle(
        details.centre,
        details.holeRadius,
        Paint()..color = ground,
      );
      canvas.drawCircle(
        details.centre,
        details.holeRadius,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.details != details;
}
