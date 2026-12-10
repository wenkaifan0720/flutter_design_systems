/// Brutal's charts, drawn flat: text colour axes at the theme's rule width, thin
/// muted grid lines, heavy lines on square markers, bars and wedges in
/// solid block colours edged with text colour, and a legend of squares. Each reads
/// its numbers to a screen reader.
///
/// Every chart reads its `style`'s `edge` (the axes and the rules round
/// bars, wedges and legend squares), `foreground` (the axis labels, and a
/// sparkline's line) and `textStyle` (the labels and the legend), then
/// [BrutalThemeData.chartStyle]'s.
///
/// Right to left they are mirrored, as the text reads: the categories and
/// time run from the right, the value axis and its numbers stand on the
/// right, a sparkline runs from the right and a pie's slices go round the
/// other way from the top.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart';
import 'theme.dart';

/// One named run of values on a chart.
@immutable
class BrutalSeries {
  /// [label]'s [values], one for each of the chart's labels.
  const BrutalSeries(this.label, this.values, {this.color});

  /// Its name, in the legend.
  final String label;

  /// Its values, left to right.
  final List<double> values;

  /// Its colour; null takes the next of blue, pink, the lead block's colour,
  /// violet and the signal: the look's block colours, each edged in text
  /// colour and set on its hard shadow.
  final Color? color;
}

List<Color> _palette(BrutalColors c) => [
  c.blue,
  c.pink,
  c.lead,
  c.violet,
  c.signal,
];

Color _colorOf(BrutalColors c, List<BrutalSeries> series, int i) =>
    series[i].color ?? _palette(c)[i % 5];

String _readOut(
  List<String> labels,
  List<BrutalSeries> series,
  RawWidgetsLocalizations numbers,
  RawChartValueFormat valueFormat,
) => [
  for (final s in series)
    '${s.label}: ${[for (final (i, v) in s.values.indexed) '${i < labels.length ? labels[i] : i + 1} ${valueFormat.format(v, numbers)}'].join(', ')}',
].join('; ');

/// The chart and its legend under it.
class _Framed extends StatelessWidget {
  const _Framed({
    required this.semanticLabel,
    required this.readOut,
    required this.legend,
    required this.chart,
    required this.layered,
  });

  final String semanticLabel;
  final String readOut;
  final List<(String, Color)> legend;
  final Widget chart;
  final RawStyleOf layered;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    value: readOut,
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        chart,
        if (legend.length > 1) ...[
          const SizedBox(height: BrutalSpacing.medium),
          _Legend(entries: legend, layered: layered),
        ],
      ],
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.entries, required this.layered});

  final List<(String, Color)> entries;
  final RawStyleOf layered;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    return Wrap(
      spacing: BrutalSpacing.regular,
      runSpacing: BrutalSpacing.small,
      children: [
        for (final (label, color) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 12,
                child: DecoratedBox(
                  decoration: brutalFrame(
                    theme,
                    rule,
                    theme.borderWidth,
                    shape: layered.outlineIn(theme),
                    fill: color,
                  ),
                ),
              ),
              const SizedBox(width: BrutalSpacing.small),
              Flexible(
                child: Text(
                  label,
                  style: layered.text(theme.textTheme.secondary),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// What the axes painter shares between the line, area and bar charts.
abstract class _AxesPainter extends CustomPainter {
  _AxesPainter({
    required this.colors,
    required this.text,
    required this.labels,
    required this.series,
    required this.direction,
    required this.edge,
    required this.width,
    required this.words,
    required this.numbers,
    required this.textScaler,
    required this.valueFormat,
    this.shadow = Offset.zero,
    this.shadowColor,
  }) : super(repaint: PaintingBinding.instance.systemFonts);

  /// Where a block's hard shadow stands from it, as drawn (toward the end
  /// side); zero for none.
  final Offset shadow;

  /// The hard shadow's colour; null takes [edge].
  final Color? shadowColor;

  final BrutalColors colors;
  final TextStyle text;
  final TextScaler textScaler;
  final List<String> labels;
  final List<BrutalSeries> series;
  final TextDirection direction;

  /// The axes' and the rules' colour.
  final Color edge;

  /// The axes' and the rules' width.
  final double width;

  /// The labels' colour.
  final Color words;

  /// The reader's numbers, for the ticks' labels.
  final RawWidgetsLocalizations numbers;

  /// How the value axis writes its ticks: in the reader's digits, at the
  /// scale's decimals, with the chart's unit.
  final RawChartValueFormat valueFormat;

  // The value axis: from 0 to a whole tick over the largest value, about
  // four steps of 1, 2 or 5 × 10ⁿ (ui_core's nice scale), mapped 0 to 1;
  // 0 to 1 when nothing is above 0.
  late final RawLinearScale scale = RawLinearScale.nice(
    min: 0,
    max: switch (series.expand((s) => s.values).fold<double>(0, math.max)) {
      > 0 && final most => most,
      _ => 1,
    },
    start: 0,
    end: 1,
    tickCount: 4,
    includeZero: true,
  );

  /// The value axis's top.
  double get top => scale.max;

  // Whether no value is above 0.
  bool get _empty =>
      series.expand((s) => s.values).fold<double>(0, math.max) <= 0;

  /// Right to left: the chart mirrored, as the text reads (the categories
  /// and time from the right, the value axis and its numbers on the right).
  /// The painters place everything left to right and draw through [flip].
  bool get _rtl => direction == TextDirection.rtl;

  double _width = 0;

  /// A left-to-right x where it is drawn.
  double flip(double x) => _rtl ? _width - x : x;

  /// A left-to-right rectangle where it is drawn.
  Rect flipRect(Rect r) => _rtl
      ? Rect.fromLTRB(_width - r.right, r.top, _width - r.left, r.bottom)
      : r;

  TextStyle get _labelStyle => text.copyWith(
    color: words,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextPainter _label(String s) => TextPainter(
    text: TextSpan(text: s, style: _labelStyle),
    textDirection: direction,
    textScaler: textScaler,
  )..layout();

  /// Paints the grid and the axes and returns the plot's rectangle, left to
  /// right (draw it through [flip]).
  Rect paintAxes(Canvas canvas, Size size) {
    _width = size.width;
    // Nothing above 0: the axis counts 0 and 1, whole, not tenths of a
    // scale no value reaches.
    final scaled = valueFormat.labelTicks(
      scale.ticks(numbers, count: _empty ? 1 : 4),
      numbers,
    );
    final ticks = [for (final t in scaled) t.value];
    final tickLabels = [for (final t in scaled) _label(t.label)];
    // The numbers' room beside the plot, at the reading start (flipped
    // right to left with the rest).
    final gutter =
        RawScaleTick.widestLabel(
          scaled,
          style: _labelStyle,
          textScaler: textScaler,
          textDirection: direction,
        ) +
        8;
    final zero = _label('0');
    final xHeight = labels.isEmpty ? 0.0 : zero.height + 8;
    zero.dispose();
    final plot = Rect.fromLTRB(
      gutter,
      tickLabels.last.height / 2,
      size.width - 4,
      size.height - xHeight,
    );
    final grid = Paint()
      ..color = colors.textMuted.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (final (i, t) in ticks.indexed) {
      final y = plot.bottom - plot.height * t / top;
      if (i > 0) {
        // The grid dashed, under the solid axes: guides, not rules.
        for (var x = plot.left; x < plot.right; x += 8) {
          canvas.drawLine(
            Offset(flip(x), y),
            Offset(flip(math.min(x + 4, plot.right)), y),
            grid,
          );
        }
      }
      // The numbers end 8 px before the value axis: flush to it.
      final p = tickLabels[i];
      final x = _rtl ? flip(gutter - 8) : gutter - 8 - p.width;
      p.paint(canvas, Offset(x, y - p.height / 2));
    }
    for (final p in tickLabels) {
      p.dispose();
    }
    final axis = Paint()
      ..color = edge
      ..strokeWidth = width;
    canvas
      ..drawLine(
        Offset(flip(plot.left), plot.bottom),
        Offset(flip(plot.right), plot.bottom),
        axis,
      )
      ..drawLine(
        Offset(flip(plot.left), plot.top),
        Offset(flip(plot.left), plot.bottom),
        axis,
      );
    return plot;
  }

  /// Paints category names inside the frame, keeping the two end labels
  /// when there is too little space to show all of them.
  void paintXLabels(
    Canvas canvas,
    Rect plot,
    int count,
    double Function(int) position,
  ) {
    final n = math.min(labels.length, count);
    if (n == 0) return;
    final last = _label(labels[n - 1]);
    double start(int i, TextPainter p) => (position(i) - p.width / 2)
        .clamp(0, math.max(0, _width - p.width))
        .toDouble();
    final endStart = start(n - 1, last);
    var previousEnd = -double.infinity;
    for (var i = 0; i < n; i++) {
      final p = i == n - 1 ? last : _label(labels[i]);
      final left = start(i, p);
      if (left >= previousEnd + 4 &&
          (i == 0 || i == n - 1 || left + p.width + 4 <= endStart)) {
        final x = _rtl ? _width - left - p.width : left;
        p.paint(canvas, Offset(x, plot.bottom + 6));
        previousEnd = left + p.width;
      }
      p.dispose();
    }
  }

  @override
  bool shouldRepaint(_AxesPainter old) =>
      old.series != series ||
      old.labels != labels ||
      old.colors != colors ||
      old.edge != edge ||
      old.width != width ||
      old.words != words ||
      old.numbers != numbers ||
      old.direction != direction ||
      old.textScaler != textScaler ||
      old.valueFormat != valueFormat ||
      old.shadow != shadow ||
      old.shadowColor != shadowColor ||
      old.text != text;
}

class _LinePainter extends _AxesPainter {
  _LinePainter({
    required super.colors,
    required super.text,
    required super.labels,
    required super.series,
    required super.direction,
    required super.edge,
    required super.width,
    required super.words,
    required super.numbers,
    required super.textScaler,
    required super.valueFormat,
    super.shadow,
    super.shadowColor,
    required this.area,
  });

  final bool area;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = paintAxes(canvas, size);
    final n = series.fold<int>(0, (a, s) => math.max(a, s.values.length));
    if (n == 0) return;
    double ltr(int i) => n == 1
        ? plot.center.dx
        : plot.left + 8 + (plot.width - 16) * i / (n - 1);
    double x(int i) => flip(ltr(i));
    double y(double v) => plot.bottom - plot.height * v / top;
    paintXLabels(canvas, plot, n, ltr);
    for (final (si, s) in series.indexed) {
      final color = _colorOf(colors, series, si);
      final line = Path();
      for (final (i, v) in s.values.indexed) {
        i == 0 ? line.moveTo(x(i), y(v)) : line.lineTo(x(i), y(v));
      }
      if (area && s.values.isNotEmpty) {
        final fill = Path.from(line)
          ..lineTo(x(s.values.length - 1), plot.bottom)
          ..lineTo(x(0), plot.bottom)
          ..close();
        canvas.drawPath(
          fill,
          Paint()..color = color.withValues(alpha: series.length > 1 ? 0.6 : 1),
        );
      }
      canvas.drawPath(
        line,
        Paint()
          ..color = area ? edge : color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.miter,
      );
      if (!area) {
        for (final (i, v) in s.values.indexed) {
          final r = Rect.fromCenter(
            center: Offset(x(i), y(v)),
            width: 10,
            height: 10,
          );
          // A block of the series' colour, edged as the bars are.
          canvas
            ..drawRect(r, Paint()..color = color)
            ..drawRect(
              r,
              Paint()
                ..color = edge
                ..style = PaintingStyle.stroke
                ..strokeWidth = width,
            );
        }
      }
    }
  }
}

class _BarPainter extends _AxesPainter {
  _BarPainter({
    required super.colors,
    required super.text,
    required super.labels,
    required super.series,
    required super.direction,
    required super.edge,
    required super.width,
    required super.words,
    required super.numbers,
    required super.textScaler,
    required super.valueFormat,
    super.shadow,
    super.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final plot = paintAxes(canvas, size);
    final n = series.fold<int>(0, (a, s) => math.max(a, s.values.length));
    if (n == 0) return;
    final slot = plot.width / n;
    final group = slot * 0.7;
    final bar = group / series.length;
    final rule = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    // Each block's rectangle: nought a stub on the axis, told from a value
    // that is missing.
    final blocks = <(Rect, Color)>[
      for (var i = 0; i < n; i++)
        for (final (si, s) in series.indexed)
          if (i < s.values.length)
            (
              flipRect(
                Rect.fromLTWH(
                  plot.left + slot * i + (slot - group) / 2 + bar * si,
                  plot.bottom - math.max(plot.height * s.values[i] / top, 2),
                  bar,
                  math.max(plot.height * s.values[i] / top, 2),
                ),
              ),
              _colorOf(colors, series, si),
            ),
    ];
    // The hard shadows first, so a group's next block stands on its
    // neighbour's shadow as the look's cards do; then the blocks.
    if (shadow != Offset.zero) {
      final cast = Paint()..color = shadowColor ?? edge;
      for (final (r, _) in blocks) {
        if (r.height > 2) canvas.drawRect(r.shift(shadow), cast);
      }
    }
    for (final (r, color) in blocks) {
      canvas
        ..drawRect(r, Paint()..color = color)
        ..drawRect(r.deflate(width / 2), rule);
    }
    paintXLabels(canvas, plot, n, (i) => plot.left + slot * (i + 0.5));
  }
}

/// A chart of [series] over [labels] on two axes: what [BrutalLineChart],
/// [BrutalAreaChart] and [BrutalBarChart] share (the frame and its legend,
/// the read-out a screen reader hears, the value format, the style). A chart
/// of your own on the same axes extends it and paints in [painter].
abstract class BrutalAxesChart extends StatelessWidget {
  /// A chart of [series] over [labels], [height] tall.
  const BrutalAxesChart({
    super.key,
    required this.labels,
    required this.series,
    required this.semanticLabel,
    required this.height,
    this.valueFormat = const RawChartValueFormat(),
    this.style,
  });

  /// The names along the category axis, one a value of each series.
  final List<String> labels;

  /// The values drawn, each series in its own block colour.
  final List<BrutalSeries> series;

  /// What a screen reader calls the chart, before it reads the values out.
  final String semanticLabel;

  /// The plot's height.
  final double height;

  /// How a value is written on the value axis and in what a screen reader
  /// hears: in the reader's digits, each tick at its scale's decimals, with
  /// a unit (`RawChartValueFormat(suffix: ' h')`). Defaults to the figure
  /// alone.
  final RawChartValueFormat valueFormat;

  /// Its style, over [BrutalThemeData.chartStyle].
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final BrutalStyle? style;

  /// What draws the plot: its axes, rules and marks, in [theme]'s colours
  /// and [layered]'s style, laid out for [direction], its figures written
  /// in [numbers]' digits at [textScaler].
  @protected
  CustomPainter painter(
    BrutalThemeData theme,
    RawStyleOf layered,
    TextDirection direction,
    RawWidgetsLocalizations numbers, [
    TextScaler textScaler = TextScaler.noScaling,
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layered = RawStyleOf([style, theme.chartStyle], const {});
    return _Framed(
      layered: layered,
      semanticLabel: semanticLabel,
      readOut: _readOut(
        labels,
        series,
        RawWidgetsLocalizations.of(context),
        valueFormat,
      ),
      legend: [
        for (final (i, s) in series.indexed)
          (s.label, _colorOf(theme.colors, series, i)),
      ],
      // Its sizes hold the plot.
      chart: layered.constrain(
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: painter(
              theme,
              layered,
              Directionality.of(context),
              RawWidgetsLocalizations.of(context),
              MediaQuery.textScalerOf(context),
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('series', series.length))
      ..add(IntProperty('labels', labels.length));
  }
}

/// [series] as heavy lines over [labels], each value on a square marker.
///
/// ```dart
/// BrutalLineChart(semanticLabel: 'Tickets sold by night', labels: ['Mon', 'Tue', 'Wed'], series: [BrutalSeries('Sold', [120, 180, 150])])
/// ```
class BrutalLineChart extends BrutalAxesChart {
  /// A line chart.
  const BrutalLineChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    super.height = 220,
    super.valueFormat,
    super.style,
  });

  @override
  CustomPainter painter(
    BrutalThemeData theme,
    RawStyleOf layered,
    TextDirection direction,
    RawWidgetsLocalizations numbers, [
    TextScaler textScaler = TextScaler.noScaling,
  ]) => _LinePainter(
    colors: theme.colors,
    text: layered.text(theme.textTheme.caption),
    labels: labels,
    series: series,
    direction: direction,
    edge: layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
    width: theme.borderWidth,
    words: layered.foregroundColor ?? theme.colors.textMuted,
    numbers: numbers,
    textScaler: textScaler,
    valueFormat: valueFormat,
    shadow: theme.shadow.shiftIn(direction),
    shadowColor: theme.shadow.color,
    area: false,
  );
}

/// [series] as flat filled areas over [labels], each under a text-coloured line.
///
/// ```dart
/// BrutalAreaChart(semanticLabel: 'Visits', labels: days, series: [BrutalSeries('Visits', visits)])
/// ```
class BrutalAreaChart extends BrutalAxesChart {
  /// An area chart.
  const BrutalAreaChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    super.height = 220,
    super.valueFormat,
    super.style,
  });

  @override
  CustomPainter painter(
    BrutalThemeData theme,
    RawStyleOf layered,
    TextDirection direction,
    RawWidgetsLocalizations numbers, [
    TextScaler textScaler = TextScaler.noScaling,
  ]) => _LinePainter(
    colors: theme.colors,
    text: layered.text(theme.textTheme.caption),
    labels: labels,
    series: series,
    direction: direction,
    edge: layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
    width: theme.borderWidth,
    words: layered.foregroundColor ?? theme.colors.textMuted,
    numbers: numbers,
    textScaler: textScaler,
    valueFormat: valueFormat,
    shadow: theme.shadow.shiftIn(direction),
    shadowColor: theme.shadow.color,
    area: true,
  );
}

/// [series] as solid text colour-edged bars, side by side for each of [labels].
///
/// ```dart
/// BrutalBarChart(semanticLabel: 'Sold by night', labels: days, series: [BrutalSeries('Sold', sold)])
/// ```
class BrutalBarChart extends BrutalAxesChart {
  /// A bar chart.
  const BrutalBarChart({
    super.key,
    required super.labels,
    required super.series,
    required super.semanticLabel,
    super.height = 220,
    super.valueFormat,
    super.style,
  });

  @override
  CustomPainter painter(
    BrutalThemeData theme,
    RawStyleOf layered,
    TextDirection direction,
    RawWidgetsLocalizations numbers, [
    TextScaler textScaler = TextScaler.noScaling,
  ]) => _BarPainter(
    colors: theme.colors,
    text: layered.text(theme.textTheme.caption),
    labels: labels,
    series: series,
    direction: direction,
    edge: layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
    width: theme.borderWidth,
    words: layered.foregroundColor ?? theme.colors.textMuted,
    numbers: numbers,
    textScaler: textScaler,
    valueFormat: valueFormat,
    shadow: theme.shadow.shiftIn(direction),
    shadowColor: theme.shadow.color,
  );
}

/// One wedge of a [BrutalPieChart].
@immutable
class BrutalSlice {
  /// [label]'s share, [value] of the whole.
  const BrutalSlice(this.label, this.value, {this.color});

  /// Its name, in the legend.
  final String label;

  /// Its amount; the chart sums them.
  final double value;

  /// Its colour; null takes the next of the block colours.
  final Color? color;
}

/// [slices] as flat wedges divided by text colour rules, with a legend of squares
/// that also gives each share; [donut] cuts the middle out.
///
/// ```dart
/// BrutalPieChart(semanticLabel: 'Tickets by type', slices: [BrutalSlice('Standing', 340), BrutalSlice('Seated', 120)])
/// ```
class BrutalPieChart extends StatelessWidget {
  /// A pie of [slices].
  const BrutalPieChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.donut = false,
    this.size = 180,
    this.style,
  });

  /// The wedges, clockwise from the top.
  final List<BrutalSlice> slices;

  /// What the chart shows, for a screen reader.
  final String semanticLabel;

  /// Whether the middle is cut out.
  final bool donut;

  /// The pie's diameter.
  final double size;

  /// Its style, over [BrutalThemeData.chartStyle].
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.chartStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    final blocks = [c.blue, c.pink, c.lead, c.violet, c.signal, c.foreground];
    final total = slices.fold<double>(0, (a, s) => a + s.value);
    String share(BrutalSlice s) =>
        total == 0 ? '0%' : '${(s.value / total * 100).round()}%';
    final colors = [
      for (final (i, s) in slices.indexed) s.color ?? blocks[i % blocks.length],
    ];
    final pie = SizedBox.square(
      dimension: layered.squareOf(size),
      child: CustomPaint(
        painter: _PiePainter(
          direction: Directionality.of(context),
          values: [for (final s in slices) s.value],
          colors: colors,
          ink: rule,
          width: theme.borderWidth,
          hole: donut ? c.surface : null,
          // The painter mirrors itself right to left: its shadow stands
          // toward the end side as drawn.
          shadow: theme.shadow.offset,
          shadowColor: theme.shadow.color ?? rule,
        ),
      ),
    );
    final legend = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, s) in slices.indexed)
          Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(vertical: BrutalSpacing.tight),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 14,
                  child: DecoratedBox(
                    decoration: brutalFrame(
                      theme,
                      rule,
                      theme.borderWidth,
                      shape: layered.outlineIn(theme),
                      fill: colors[i],
                    ),
                  ),
                ),
                const SizedBox(width: BrutalSpacing.small),
                Flexible(
                  child: Text(
                    s.label,
                    style: layered.text(theme.textTheme.body),
                  ),
                ),
                const SizedBox(width: BrutalSpacing.small),
                Text(
                  share(s),
                  style: layered
                      .text(theme.textTheme.secondary)
                      .copyWith(
                        color: layered.foregroundColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ],
            ),
          ),
      ],
    );
    return Semantics(
      label: semanticLabel,
      value: [for (final s in slices) '${s.label} ${share(s)}'].join(', '),
      excludeSemantics: true,
      child: Wrap(
        spacing: BrutalSpacing.large,
        runSpacing: BrutalSpacing.regular,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [pie, legend],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalSlice>('slices', slices))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(FlagProperty('donut', value: donut, ifTrue: 'donut'))
      ..add(DoubleProperty('size', size))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _PiePainter extends CustomPainter {
  const _PiePainter({
    required this.direction,
    required this.values,
    required this.colors,
    required this.ink,
    required this.width,
    required this.hole,
    this.shadow = Offset.zero,
    this.shadowColor,
  });

  /// The whole pie's hard shadow, left to right (the painter mirrors it);
  /// zero for none.
  final Offset shadow;
  final Color? shadowColor;

  final List<double> values;
  final List<Color> colors;
  final Color ink;
  final double width;
  final Color? hole;

  /// Right to left, the slices go round the other way from the top.
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final total = values.fold<double>(0, (a, v) => a + v);
    // The pie keeps its shadow inside its square.
    final side = math.max(
      0.0,
      math.min(size.width - shadow.dx.abs(), size.height - shadow.dy.abs()),
    );
    final rect =
        (Offset(
                  shadow.dx < 0 ? -shadow.dx : 0,
                  shadow.dy < 0 ? -shadow.dy : 0,
                ) &
                Size.square(side))
            .deflate(width / 2);
    final rule = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.miter;
    if (total <= 0) {
      canvas.drawOval(rect, rule);
      return;
    }
    final inner = Rect.fromCenter(
      center: rect.center,
      width: rect.width * 0.5,
      height: rect.height * 0.5,
    );
    if (shadow != Offset.zero && shadowColor != null) {
      // The disc's hard shadow; a donut's has its hole, cut by the even-odd
      // rule (Path.combine draws wrong on the web).
      final cast = Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(rect.inflate(width / 2));
      if (hole != null) cast.addOval(inner.deflate(width / 2));
      canvas.drawPath(cast.shift(shadow), Paint()..color = shadowColor!);
    }
    var start = -math.pi / 2;
    for (final (i, v) in values.indexed) {
      final sweep = 2 * math.pi * v / total;
      canvas.drawArc(rect, start, sweep, true, Paint()..color = colors[i]);
      canvas.drawArc(rect, start, sweep, true, rule);
      start += sweep;
    }
    if (hole != null) {
      canvas
        ..drawOval(inner, Paint()..color = hole!)
        ..drawOval(inner, rule);
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      !listEquals(old.values, values) ||
      !listEquals(old.colors, colors) ||
      old.ink != ink ||
      old.width != width ||
      old.direction != direction ||
      old.shadow != shadow ||
      old.shadowColor != shadowColor ||
      old.hole != hole;
}

/// A trend in a line of text: [values] as a line at the theme's rule
/// width, the last on a square; no axes. A screen reader hears [semanticLabel] and the first
/// and last values.
///
/// ```dart
/// BrutalSparkline(values: [3, 5, 4, 8, 7], semanticLabel: 'Sales this week')
/// ```
class BrutalSparkline extends StatelessWidget {
  /// A sparkline of [values].
  const BrutalSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.color,
    this.width = 96,
    this.height = 28,
    this.style,
  });

  /// The values, in reading order: left to right, right to left in
  /// right-to-left text.
  final List<double> values;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// The line's colour; null is the style's `foreground`, or text colour.
  final Color? color;

  /// Its width.
  final double width;

  /// Its height.
  final double height;

  /// Its style, over [BrutalThemeData.chartStyle].
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize` and `fixedSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.chartStyle], const {});
    return Semantics(
      label: semanticLabel,
      value: values.isEmpty
          ? null
          : 'from ${const RawChartValueFormat().format(values.first, RawWidgetsLocalizations.of(context))} '
                'to ${const RawChartValueFormat().format(values.last, RawWidgetsLocalizations.of(context))}',
      excludeSemantics: true,
      // Its sizes hold it.
      child: layered.constrain(
        SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _SparkPainter(
              direction: Directionality.of(context),
              values: values,
              color: color ?? layered.foregroundColor ?? c.foreground,
              width: theme.borderWidth,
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
      ..add(IterableProperty<double>('values', values))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('height', height))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({
    required this.direction,
    required this.values,
    required this.color,
    required this.width,
  });

  final List<double> values;
  final Color color;
  final double width;

  /// Right to left, the line runs from the right.
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi == lo ? 1 : hi - lo;
    final box = (Offset.zero & size).deflate(4);
    Offset at(int i) => Offset(
      values.length == 1
          ? box.center.dx
          : box.left + box.width * i / (values.length - 1),
      box.bottom - box.height * (values[i] - lo) / span,
    );
    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.miter;
    canvas
      ..drawPath(line, paint)
      ..drawRect(
        Rect.fromCenter(center: at(values.length - 1), width: 7, height: 7),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(old.values, values) ||
      old.color != color ||
      old.direction != direction ||
      old.width != width;
}
