/// Charts: line, area, bar and pie, and a small line for a row.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'collections.dart' show CarbonDisclosure;
import 'parts/menu.dart' show CarbonPanel;
import 'parts/chart_inks.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'parts/words.dart';
import 'theme.dart';

/// A series of a chart: a name and its points.
///
/// {@category Charts}
typedef CarbonChartSeries = RawChartSeries;

/// A point of a [CarbonChartSeries]. Without a y, it is a gap in the line.
///
/// {@category Charts}
typedef CarbonChartPoint = RawChartPoint;

/// What the x of a chart's points is: a number, a time or the index of a category.
///
/// {@category Charts}
typedef CarbonChartXAxis = RawChartXAxis;

/// A point that is picked: the index of its series and its index there.
///
/// {@category Charts}
typedef CarbonChartPointRef = RawChartPointRef;

/// A slice of a [CarbonPieChart].
///
/// {@category Charts}
typedef CarbonPieSlice = RawPieSlice;

// A series' fill over [rect] (clipped by the caller): its colour from
// Carbon's categorical palette, plain, as Carbon's charts fill a bar, a
// slice and an area (no pattern), at [opacity].
void _seriesFill(Canvas canvas, Rect rect, Color color, {double opacity = 1}) {
  canvas.drawRect(rect, Paint()..color = color.withValues(alpha: opacity));
}

// The axes' words, at the app's text scale.
TextStyle _labelStyle(
  BuildContext context,
  CarbonThemeData theme, [
  RawStyleOf? style,
]) => theme.textTheme.helperText01
    .merge(style?.textStyle)
    .copyWith(
      color: style?.foregroundColor ?? theme.colors.textSecondary,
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

/// The picked point; when none is and the chart has the focus, the first one.
RawChartPointRef? _keysAt(RawChartDetails d) =>
    d.active ??
    (d.states.contains(WidgetState.focused) &&
            d.series.isNotEmpty &&
            d.series.first.points.isNotEmpty
        ? const RawChartPointRef(0, 0)
        : null);

/// Draws the focus border inside [r].
void _focusBox(Canvas canvas, Rect r, Color focus) => canvas.drawRect(
  r.deflate(1),
  Paint()
    ..color = focus
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2,
);

abstract class _AxesPainter extends CustomPainter {
  _AxesPainter({
    required this.details,
    required this.colors,
    required this.labelStyle,
    required this.direction,
    this.axis,
    this.axisWidth = 1,
  });

  final RawChartDetails details;
  final CarbonColors colors;
  final TextStyle labelStyle;
  final TextDirection direction;
  final Color? axis;
  final double axisWidth;

  double get base => details.y.map(
    details.y.min <= 0 && details.y.max >= 0 ? 0 : details.y.min,
  );

  void paintAxes(Canvas canvas) {
    final d = details;
    final plot = d.plotArea;
    final rtl = direction == TextDirection.rtl;
    final grid = Paint()..color = colors.borderSubtle01;
    for (final t in d.yTicks) {
      canvas.drawRect(
        Rect.fromLTWH(plot.left, t.position - 0.5, plot.width, 1),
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
    canvas.drawRect(
      Rect.fromLTRB(
        plot.left,
        base - axisWidth / 2,
        plot.right,
        base + axisWidth / 2,
      ),
      Paint()..color = axis ?? colors.borderStrong01,
    );
    var last = rtl ? double.infinity : -double.infinity;
    for (final t in d.xTicks) {
      final painter = TextPainter(
        text: TextSpan(text: t.label, style: labelStyle),
        textDirection: direction,
        maxLines: 1,
      )..layout();
      final left = t.position - painter.width / 2;
      final right = t.position + painter.width / 2;
      final clear = rtl ? right + 6 <= last : left - 6 >= last;
      if (clear && left >= 0 && right <= d.size.width) {
        painter.paint(canvas, Offset(left, plot.bottom + 8));
        last = rtl ? left : right;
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
      old.axis != axis ||
      old.axisWidth != axisWidth;
}

class _LinePainter extends _AxesPainter {
  _LinePainter({
    required super.details,
    required super.colors,
    required super.labelStyle,
    required super.direction,
    super.axis,
    super.axisWidth,
    required this.palette,
    required this.filled,
  });

  final List<Color> palette;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final plot = d.plotArea;
    final a = _keysAt(d);
    final picked = [
      if (a != null)
        for (final (i, s) in d.series.indexed)
          if (a.index < s.points.length)
            if (s.points[a.index] case RawChartPoint(:final x, y: final y?))
              (i, Offset(d.x.map(x), d.y.map(y))),
    ];
    // A picked point is cut free of the lines, on a page, a tile or a colour of the
    // app's own.
    canvas.save();
    clipOut(canvas, Offset.zero & size, [
      for (final (_, at) in picked)
        Path()..addRect(Rect.fromCenter(center: at, width: 12, height: 12)),
    ]);
    paintAxes(canvas);
    for (final (i, s) in d.series.indexed) {
      final color = palette[i % palette.length];
      final runs = <List<Offset>>[[]];
      for (final p in s.points) {
        if (p.y == null) {
          if (runs.last.isNotEmpty) runs.add([]);
          continue;
        }
        runs.last.add(Offset(d.x.map(p.x), d.y.map(p.y!)));
      }
      for (final run in runs.where((r) => r.isNotEmpty)) {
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
          _seriesFill(
            canvas,
            Rect.fromLTRB(plot.left, plot.top, plot.right, base),
            color,
            opacity: 0.2,
          );
          canvas.restore();
        }
        final path = Path();
        path.moveTo(run.first.dx, run.first.dy);
        for (final o in run.skip(1)) {
          path.lineTo(o.dx, o.dy);
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.miter
            ..strokeCap = StrokeCap.butt
            ..color = color,
        );
        if (run.length == 1) {
          canvas.drawRect(
            Rect.fromCenter(center: run.first, width: 6, height: 6),
            Paint()..color = color,
          );
        }
      }
    }
    if (a != null) {
      final x = d.x.map(d.series[a.series].points[a.index].x);
      canvas.drawRect(
        Rect.fromLTRB(x - 0.5, plot.top, x + 0.5, base),
        Paint()..color = axis ?? colors.borderStrong01,
      );
    }
    canvas.restore();
    for (final (i, at) in picked) {
      canvas.drawRect(
        Rect.fromCenter(center: at, width: 8, height: 8),
        Paint()..color = palette[i % palette.length],
      );
      // The keys' focus round the marker they are on.
      if (i == a!.series && d.states.contains(WidgetState.focused)) {
        _focusBox(
          canvas,
          Rect.fromCenter(center: at, width: 18, height: 18),
          colors.focus,
        );
      }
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
  double base,
) {
  final band = d.x as RawBandScale;
  final n = math.max(1, d.series.length);
  final inner = n > 1 ? 4.0 : 0.0;
  // Carbon Charts' bars stand at most 16 px wide, however wide their band.
  final w = math.min(
    16.0,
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
    super.axis,
    super.axisWidth,
    required this.palette,
    this.wash,
  });

  final List<Color> palette;
  final Color? wash;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final band = d.x as RawBandScale;
    final plot = d.plotArea;
    final a = _keysAt(d);
    Rect? picked;
    if (a != null) {
      final x = band.map(a.index.toDouble());
      picked = Rect.fromLTRB(
        x - band.step.abs() / 2 + 2,
        plot.top,
        x + band.step.abs() / 2 - 2,
        plot.bottom,
      );
      canvas.drawRect(picked, Paint()..color = wash ?? colors.backgroundHover);
    }
    paintAxes(canvas);
    // The bars stand on the axis; the axis is drawn again over their feet.
    for (final bar in _bars(d, direction, base)) {
      if (bar.rect.height < 0.5) continue;
      _seriesFill(canvas, bar.rect, palette[bar.series % palette.length]);
    }
    canvas.drawRect(
      Rect.fromLTRB(
        plot.left,
        base - axisWidth / 2,
        plot.right,
        base + axisWidth / 2,
      ),
      Paint()..color = axis ?? colors.borderStrong01,
    );
    // The keys' focus round the band they are on.
    if (picked != null && d.states.contains(WidgetState.focused)) {
      _focusBox(canvas, picked, colors.focus);
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      super.shouldRepaint(old) || old.palette != palette || old.wash != wash;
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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CarbonPanel(
          style: RawStyleOf([theme.popoverStyle], const {}),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.helperText01.copyWith(
                  color: c.textSecondary,
                ),
              ),
              for (final (color, label, value) in rows)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 10,
                      child: CarbonFrame(
                        decoration: CarbonDecoration(fill: color),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: CarbonSpacing.spacing03,
                        children: [
                          Text(
                            label,
                            style: theme.textTheme.helperText01.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            value,
                            style: theme.textTheme.headingCompact01.copyWith(
                              color: c.textPrimary,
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

class _Swatch extends CustomPainter {
  const _Swatch(this.color, this.series);

  final Color color;
  final int series;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(rect);
    _seriesFill(canvas, rect, color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Swatch old) => old.color != color || old.series != series;
}

class _Legend extends StatelessWidget {
  const _Legend({required this.entries, this.style});

  final List<(Color, String)> entries;
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    return ExcludeSemantics(
      child: Wrap(
        spacing: CarbonSpacing.spacing05,
        runSpacing: CarbonSpacing.spacing02,
        children: [
          for (final (i, (color, label)) in entries.indexed)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size.square(12),
                  painter: _Swatch(color, i),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.helperText01
                        .merge(style?.textStyle)
                        .copyWith(
                          color:
                              style?.foregroundColor ??
                              theme.colors.textPrimary,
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

  final List<RawChartSeries> series;
  final String semanticLabel;
  final RawChartXAxis xAxis;
  final bool showTableToggle;
  final String? labelHeader;
  final List<String>? categories;
  final String Function(double)? formatX;
  final String Function(double)? formatY;
  final double height;
  final CustomPainter Function(
    RawChartDetails details,
    CarbonThemeData theme,
    List<Color> palette,
    TextDirection direction,
    RawStyleOf style,
  )
  paint;
  final bool yIncludesZero;
  final String? semanticSummary;
  final ValueChanged<CarbonChartPointRef?>? onActivePointChanged;
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) => _WithTable(
    height: height,
    toggle: showTableToggle,
    table: () => RawChartTable(
      series: series,
      xAxis: xAxis,
      categories: categories,
      formatX: formatX,
      formatY: formatY,
      xHeader: labelHeader ?? '',
      semanticLabel: semanticLabel,
      cellBuilder: _tableCell,
    ),
    chart: (showTable) => _chart(context, showTable),
  );

  Widget _chart(BuildContext context, VoidCallback showTable) {
    final theme = CarbonTheme.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final rest = RawStyleOf([style, theme.chartStyle], const {});
    final palette = [
      for (var i = 0; i < 6; i++)
        i == 0
            ? rest.iconColor ?? carbonSeriesColor(theme.colors, i)
            : carbonSeriesColor(theme.colors, i),
    ];
    final spring = carbonSpring(rest) ?? CarbonMotion.of(context).panelSpring;
    // Room for the axes' words, which grow with the text.
    final grow = MediaQuery.textScalerOf(context).scale(12) / 12;
    final room =
        (rest.padding(direction) ??
                EdgeInsetsDirectional.fromSTEB(
                  8 + 36 * grow,
                  12,
                  12,
                  10 + 18 * grow,
                ))
            .resolve(direction);
    Widget chart = SizedBox(
      height: height,
      child: RawChart(
        motion: RawMotion.spring(
          dampingRatio: spring.dampingRatio,
          stiffness: spring.stiffness,
        ),
        onShowTable: showTable,
        series: series,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        xAxis: xAxis,
        categories: categories,
        formatX: formatX,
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
          final a = _keysAt(d);
          final at = a == null ? null : d.positionOf(a);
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
    chart = carbonSized(rest, chart);
    if (rest.backgroundColor case final surface?) {
      chart = ColoredBox(color: surface, child: chart);
    }
    if (series.length < 2) return chart;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: chart),
        const SizedBox(height: CarbonSpacing.spacing04),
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
}

// The axis line's ink and weight, as a chart's style gives it.
Color? _axisInk(RawStyleOf style) => style.side?.style == BorderStyle.none
    ? const Color(0x00000000)
    : style.side?.color ?? style.sideColor;

/// A line chart, such as pages per day. More than one series gets a legend; from the seventh on the colours repeat.
///
/// Moving the mouse or a finger over it, or the arrow keys, shows the values at one x.
///
/// ```dart
/// CarbonLineChart(semanticLabel: 'Pages a day', series: const [CarbonChartSeries(label: 'Pages', points: [CarbonChartPoint(0, 12), CarbonChartPoint(1, 30)])])
/// ```
///
/// {@category Charts}
class CarbonLineChart extends StatelessWidget {
  /// A line for each of the [series].
  const CarbonLineChart({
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
  final List<CarbonChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Its style, over [CarbonThemeData.chartStyle]: `side` and `sideColor` are the line of the x axis, `foregroundColor`
  /// and `textStyle` the texts, `iconColor` the first series, `padding` the room around the lines.
  ///
  /// Doesn't use `shape`, `borderRadius`, `corners`, `iconSize`, `shadows` and `overlayColor`. Also uses `motion`.
  final CarbonStyle? style;

  /// What the x of the points is.
  final CarbonChartXAxis xAxis;

  /// The names of the categories, for [RawChartXAxis.band].
  final List<String>? categories;

  /// The text of an x value; null writes it as [xAxis] says.
  final String Function(double x)? formatX;

  /// The text of a y value; null writes the plain number.
  final String Function(double y)? formatY;

  /// Whether the y axis starts at zero; otherwise it fits the values.
  final bool yIncludesZero;

  /// The height of the chart with its labels, but without the legend.
  final double height;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Called with the point that is picked, or with null when none is.
  final ValueChanged<CarbonChartPointRef?>? onActivePointChanged;

  bool get _filled => false;

  /// Whether a button under the chart shows its values as a table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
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
      axis: _axisInk(rest),
      axisWidth: rest.side?.width ?? 1.4,
      palette: palette,
      filled: _filled,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length));
  }
}

/// A [CarbonLineChart] with a light tint under each line, for an amount. Its scale starts at zero.
///
/// ```dart
/// CarbonAreaChart(semanticLabel: 'Minutes read', series: const [CarbonChartSeries(label: 'Minutes', points: [CarbonChartPoint(0, 20), CarbonChartPoint(1, 35)])])
/// ```
///
/// {@category Charts}
class CarbonAreaChart extends CarbonLineChart {
  /// An area for each of the [series].
  const CarbonAreaChart({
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

/// A bar chart. The bars of several series stand side by side in each category, with a legend; from the seventh series
/// on the colours repeat.
///
/// Moving the mouse or a finger over it, or the arrow keys, shows the values of one category.
///
/// ```dart
/// CarbonBarChart(semanticLabel: 'Books a month', categories: const ['Sep', 'Oct'], series: const [CarbonChartSeries(label: 'Books', points: [CarbonChartPoint(0, 3), CarbonChartPoint(1, 5)])])
/// ```
///
/// {@category Charts}
class CarbonBarChart extends StatelessWidget {
  /// A bar for each category and each of the [series].
  const CarbonBarChart({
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

  /// Its style, over [CarbonThemeData.chartStyle], as [CarbonLineChart.style]. `overlayColor` for [WidgetState.hovered]
  /// is behind the picked category.
  ///
  /// Doesn't use `shape`, `borderRadius`, `corners`, `iconSize` and `shadows`. Also uses `motion`.
  final CarbonStyle? style;

  /// The series. The x of a point is the index of its category.
  final List<CarbonChartSeries> series;

  /// The names of the categories.
  final List<String> categories;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The text of a value; null writes the plain number.
  final String Function(double y)? formatY;

  /// The height of the chart with its labels, but without the legend.
  final double height;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Called with the point that is picked, or with null when none is.
  final ValueChanged<CarbonChartPointRef?>? onActivePointChanged;

  /// Whether a button under the chart shows its values as a table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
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
      axis: _axisInk(rest),
      axisWidth: rest.side?.width ?? 1.4,
      palette: palette,
      wash: rest.overlayColor?.resolve(const {WidgetState.hovered}),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
    properties.add(StringProperty('semanticLabel', semanticLabel));
  }
}

/// A pie chart as a ring, with a legend that shows the share of each slice. Keep it to six slices: after that the
/// colours repeat.
///
/// Moving the mouse or a finger over it, or the arrow keys, shows the share of one slice in the middle. A [holeRadius]
/// of 0 makes a full pie, without texts in the middle.
///
/// ```dart
/// CarbonPieChart(semanticLabel: 'Books by genre', slices: const [CarbonPieSlice(label: 'Novels', value: 12), CarbonPieSlice(label: 'Poetry', value: 4)])
/// ```
///
/// {@category Charts}
class CarbonPieChart extends StatelessWidget {
  /// A ring of [slices].
  const CarbonPieChart({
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
  final List<CarbonPieSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The text of a value; null writes the plain number.
  final String Function(double value)? formatValue;

  /// The text in the middle while no slice is picked, such as a total.
  final Widget? centerLabel;

  /// A smaller text under [centerLabel].
  final Widget? centerCaption;

  /// The width and height of the ring.
  final double size;

  /// The size of the hole, from 0 for none to just under 1.
  final double holeRadius;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Called with the index of the slice that is picked, or with null when none is.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Its style, over [CarbonThemeData.chartStyle]: `iconColor` is the first slice, `backgroundColor` the gaps between
  /// the slices, `foregroundColor` and `textStyle` the texts, the size that of the ring.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `motion`.
  final CarbonStyle? style;

  /// Whether a button under the chart shows its values as a table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final rest = RawStyleOf([style, theme.chartStyle], const {});
    final palette = [
      for (var i = 0; i < 6; i++)
        i == 0
            ? rest.iconColor ?? carbonSeriesColor(c, i)
            : carbonSeriesColor(c, i),
    ];
    final spring = carbonSpring(rest) ?? CarbonMotion.of(context).panelSpring;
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
          // The keys' place before their first arrow is the first slice.
          final keys = d.states.contains(WidgetState.focused);
          final a = d.active ?? (keys && d.slices.isNotEmpty ? 0 : null);
          final picked = a == null ? null : d.slices[a];
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: d.size,
                painter: _PiePainter(
                  details: d,
                  palette: palette,
                  surface: rest.backgroundColor,
                  at: a,
                  focus: keys ? c.focus : null,
                ),
              ),
              if (holeRadius > 0)
                SizedBox(
                  width: d.holeRadius * 1.6,
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (picked != null || centerLabel != null)
                          carbonText(
                            picked != null
                                ? Text(l.formatPercent(picked.share))
                                : centerLabel!,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: theme.textTheme.bodyCompact01.tabular
                                .copyWith(fontSize: 20)
                                .merge(rest.textStyle)
                                .copyWith(
                                  color: rest.foregroundColor ?? c.textPrimary,
                                ),
                          ),
                        if (picked != null || centerCaption != null)
                          carbonText(
                            picked != null
                                ? Text(picked.label)
                                : centerCaption!,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.helperText01.copyWith(
                              color: c.textSecondary,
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
          carbonSized(rest, pieOf(showTable)),
          const SizedBox(height: CarbonSpacing.spacing04),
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
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('slices', slices.length));
  }
}

class _PiePainter extends CustomPainter {
  const _PiePainter({
    required this.details,
    required this.palette,
    required this.surface,
    required this.at,
    required this.focus,
  });

  final RawPieChartDetails details;
  final List<Color> palette;

  /// The colour of the gaps between the slices; null leaves them open.
  final Color? surface;

  /// The index of the picked slice.
  final int? at;

  /// The colour of the focus border around the slice at [at]; null for none.
  final Color? focus;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    for (final (i, s) in d.slices.indexed) {
      if (s.sweepAngle <= 0) continue;
      final out = at == i ? 6.0 : 0.0;
      final shift = Offset(math.cos(s.midAngle), math.sin(s.midAngle)) * out;
      final centre = d.centre + shift;
      final outer = Rect.fromCircle(center: centre, radius: d.radius);
      // The slices part along a 2 px seam.
      final path = d.slicePath(s, gap: 2, out: out);
      if (surface case final surface?) {
        canvas.drawPath(d.slicePath(s, out: out), Paint()..color = surface);
      }
      canvas
        ..save()
        ..clipPath(path);
      _seriesFill(canvas, outer, palette[i % palette.length]);
      canvas.restore();
      final ring = focus;
      if (ring != null && at == i) {
        // Carbon's focus: a 2 px line of the focus colour round the slice,
        // just inside its seam.
        canvas
          ..save()
          ..clipPath(path)
          ..drawPath(
            path,
            Paint()
              ..color = ring
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.miter
              ..strokeWidth = 4,
          )
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.at != at ||
      old.focus != focus ||
      old.details != details ||
      old.palette != palette ||
      old.surface != surface;
}

/// A small line that shows how a value changed, without axes, for a card or a row.
///
/// ```dart
/// CarbonSparkline(values: const [12, 30, 18, 26, 40], semanticLabel: 'Pages this week')
/// ```
///
/// {@category Charts}
class CarbonSparkline extends StatelessWidget {
  /// A line through [values].
  const CarbonSparkline({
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

  /// The name for a screen reader, which also reads the last value.
  final String semanticLabel;

  /// Its width; null fills the width, or is 160 where the width has no limit, as in a [Row].
  final double? width;

  /// Its height.
  final double height;

  /// The text of a value for a screen reader; null reads the plain number.
  final String Function(double value)? formatValue;

  /// Its style, over [CarbonThemeData.chartStyle]. `iconColor` is the line's colour, and the width of `side` its width.
  ///
  /// Uses only `backgroundColor`, `iconColor`, `side`, `minimumSize`, `maximumSize` and `fixedSize`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final rest = RawStyleOf([style, theme.chartStyle], const {});
    String say(double v) => formatValue?.call(v) ?? l.formatFigure(v);
    Widget line = carbonSized(
      rest,
      LimitedBox(
        maxWidth: width ?? 160,
        child: SizedBox(
          width: width ?? double.infinity,
          height: height,
          child: CustomPaint(
            painter: _SparkPainter(
              values: values,
              color: rest.iconColor ?? c.interactive,
              width: rest.side?.width ?? 1.8,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
    if (rest.backgroundColor case final surface?) {
      line = ColoredBox(color: surface, child: line);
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
    required this.rtl,
    this.width = 1.8,
  });

  final List<double> values;
  final Color color;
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

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeJoin = StrokeJoin.miter
          ..strokeCap = StrokeCap.butt,
      )
      ..drawRect(
        Rect.fromCenter(center: at(values.length - 1), width: 6, height: 6),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(old.values, values) ||
      old.color != color ||
      old.rtl != rtl ||
      old.width != width;
}

/// A chart with its values as a table below it, when somebody opens that.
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

  // How often a screen reader has asked for the table: each ask builds the
  // disclosure open again.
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
              _open = true;
              _asked++;
            }),
          ),
        ),
        if (widget.toggle || _open) ...[
          const SizedBox(height: CarbonSpacing.spacing03),
          CarbonDisclosure(
            key: ValueKey(_asked),
            initiallyOpen: _open,
            onOpenChanged: (open) => _open = open,
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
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
  final theme = CarbonTheme.of(context);
  final c = theme.colors;
  final numeric = cell.column > 0;
  return DecoratedBox(
    decoration: BoxDecoration(
      color: cell.isHeader ? c.layerAccent01 : null,
      border: Border(bottom: BorderSide(color: c.borderSubtle01)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CarbonSpacing.spacing05,
        vertical: CarbonSpacing.spacing03,
      ),
      child: Text(
        cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: cell.isHeader
            ? theme.textTheme.headingCompact01.copyWith(color: c.textPrimary)
            : numeric
            ? theme.textTheme.bodyCompact01.tabular.copyWith(
                color: c.textPrimary,
              )
            : theme.textTheme.bodyCompact01.copyWith(color: c.textPrimary),
      ),
    ),
  );
}
