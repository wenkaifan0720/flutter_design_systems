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

import 'display.dart' show BrutalDisclosure;
import 'options.dart' show BrutalFocusForm, BrutalFocusStyle;
import 'localizations.dart';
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
    required this.legend,
    required this.chart,
    required this.layered,
  });

  final List<(String, Color)> legend;
  final Widget chart;
  final RawStyleOf layered;

  // The chart under it speaks for the whole: its name, its values, a step
  // per point. The legend is not read again.
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: chart),
      if (legend.length > 1) ...[
        const SizedBox(height: BrutalSpacing.medium),
        ExcludeSemantics(
          child: _Legend(entries: legend, layered: layered),
        ),
      ],
    ],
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

/// What a painter draws of a pick: the point or slice picked, or the keys'
/// place, and the keys' focus mark while it shows.
@immutable
class _Pick {
  const _Pick(this.at, {this.focus, this.style = const BrutalFocusStyle()});

  /// The point's index, or the slice's.
  final int at;

  /// The focus mark's colour while the keys' focus shows; null otherwise.
  final Color? focus;

  /// The theme's focus mark: its form, width and gap.
  final BrutalFocusStyle style;

  @override
  bool operator ==(Object other) =>
      other is _Pick &&
      other.at == at &&
      other.focus == focus &&
      other.style == style;

  @override
  int get hashCode => Object.hash(at, focus, style);
}

/// The keys' focus on a mark, as a Brutal surface draws it, made to the
/// mark's size: its hard shadow cast in the focus colour (the bar form; a bar
/// inside the face's lower edge when it casts none), or a rule
/// [BrutalFocusStyle.gap] round it. [_castBy] colours the shadow.
void _paintFocus(
  Canvas canvas,
  Rect face,
  Offset shadow,
  double rule,
  _Pick pick,
) {
  final focus = pick.focus;
  if (focus == null) return;
  final w = pick.style.width;
  switch (pick.style.form) {
    case BrutalFocusForm.bar:
      if (shadow != Offset.zero) return;
      final under = face.deflate(rule);
      final t = math.min(w, under.height);
      canvas.drawRect(
        Rect.fromLTRB(under.left, under.bottom - t, under.right, under.bottom),
        Paint()..color = focus,
      );
    case BrutalFocusForm.outline:
      canvas.drawRect(
        face.inflate(pick.style.gap + w / 2),
        Paint()
          ..color = focus
          ..style = PaintingStyle.stroke
          ..strokeWidth = w,
      );
    case BrutalFocusForm.none:
      break;
  }
}

/// The colour a mark's hard shadow is cast in: the focus colour while the
/// keys are on it and the theme's focus is a bar, else [shadow].
Color _castBy(_Pick? pick, Color shadow) =>
    pick?.focus != null && pick!.style.form == BrutalFocusForm.bar
    ? pick.focus!
    : shadow;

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

  /// The point picked, or the keys' place; set by the chart over the
  /// painter, null while none is.
  _Pick? pick;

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

  // The value axis's ticks as written. Nothing above 0: the axis counts 0
  // and 1, whole, not tenths of a scale no value reaches.
  List<RawScaleTick> get _ticks => valueFormat.labelTicks(
    scale.ticks(numbers, count: _empty ? 1 : 4),
    numbers,
  );

  /// The plot's room in the chart: the numbers' gutter at the reading start,
  /// half the top number over it, 4 at the end and the labels' row under it.
  EdgeInsetsDirectional get room {
    final scaled = _ticks;
    final gutter =
        RawScaleTick.widestLabel(
          scaled,
          style: _labelStyle,
          textScaler: textScaler,
          textDirection: direction,
        ) +
        8;
    final top = _label(scaled.last.label);
    final zero = _label('0');
    final insets = EdgeInsetsDirectional.fromSTEB(
      gutter,
      top.height / 2,
      4,
      labels.isEmpty ? 0.0 : zero.height + 8,
    );
    top.dispose();
    zero.dispose();
    return insets;
  }

  /// Where the chart's points stand across the plot, as [RawChart] picks
  /// them: inside [room].
  EdgeInsetsDirectional get plotPadding => room;

  /// Paints the grid and the axes and returns the plot's rectangle, left to
  /// right (draw it through [flip]).
  Rect paintAxes(Canvas canvas, Size size) {
    _width = size.width;
    final scaled = _ticks;
    final ticks = [for (final t in scaled) t.value];
    final tickLabels = [for (final t in scaled) _label(t.label)];
    // The numbers' room beside the plot, at the reading start (flipped
    // right to left with the rest).
    final insets = room;
    final gutter = insets.start;
    final plot = Rect.fromLTRB(
      gutter,
      insets.top,
      size.width - insets.end,
      size.height - insets.bottom,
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
      old.pick != pick ||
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

  // The first and last points stand 8 in from the plot's ends.
  @override
  EdgeInsetsDirectional get plotPadding =>
      room.add(const EdgeInsetsDirectional.symmetric(horizontal: 8))
          as EdgeInsetsDirectional;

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
    final pick = this.pick;
    if (pick != null && pick.at < n) {
      // A rule down the picked x, under the lines.
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x(pick.at), plot.center.dy),
          width: width,
          height: plot.height,
        ),
        Paint()..color = edge,
      );
    }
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
    if (pick != null && pick.at < n) {
      // The picked points stand up as blocks on their hard shadows; the keys'
      // focus marks the first series' as a Brutal surface's.
      for (final (si, s) in series.indexed) {
        if (pick.at >= s.values.length) continue;
        final r = Rect.fromCenter(
          center: Offset(x(pick.at), y(s.values[pick.at])),
          width: 16,
          height: 16,
        );
        if (shadow != Offset.zero) {
          canvas.drawRect(
            r.shift(shadow),
            Paint()
              ..color = si == 0
                  ? _castBy(pick, shadowColor ?? edge)
                  : shadowColor ?? edge,
          );
        }
        canvas
          ..drawRect(r, Paint()..color = _colorOf(colors, series, si))
          ..drawRect(
            r.deflate(width / 2),
            Paint()
              ..color = edge
              ..style = PaintingStyle.stroke
              ..strokeWidth = width,
          );
        if (si == 0) _paintFocus(canvas, r, shadow, width, pick);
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
    final blocks = <(Rect, Color, int, int)>[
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
              i,
              si,
            ),
    ];
    // The hard shadows first, so a group's next block stands on its
    // neighbour's shadow as the look's cards do; then the blocks.
    final pick = this.pick;
    final keys = pick?.focus != null;
    if (shadow != Offset.zero) {
      for (final (r, _, i, _) in blocks) {
        if (r.height <= 2) continue;
        final keyed = keys && i == pick!.at;
        canvas.drawRect(
          r.shift(shadow),
          Paint()
            ..color = keyed
                ? _castBy(pick, shadowColor ?? edge)
                : shadowColor ?? edge,
        );
      }
    }
    for (final (r, color, i, _) in blocks) {
      // A pointer's pick sits down on its shadows, as a pressed block does;
      // the keys' stands up on a shadow of the focus colour.
      final picked = pick != null && i == pick.at;
      final face = picked && !keys && r.height > 2 ? r.shift(shadow) : r;
      canvas
        ..drawRect(face, Paint()..color = color)
        ..drawRect(face.deflate(width / 2), rule);
      if (picked) _paintFocus(canvas, face, shadow, width, pick);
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
    this.showTableToggle = false,
    this.labelHeader,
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

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the labels are: "Month"); none
  /// when null.
  final String? labelHeader;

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
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.chartStyle], const {});
    final numbers = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    CustomPainter paint([_Pick? pick]) {
      final p = painter(theme, layered, direction, numbers, textScaler);
      if (p is _AxesPainter) p.pick = pick;
      return p;
    }

    // ui_core's chart picks the point under a pointer or a finger, steps it
    // with the keys, and reads the chart and each point to a screen reader;
    // its plot is the painter's. A painter of your own draws no pick.
    final probe = paint();
    final bars = probe is _BarPainter;
    final padding = probe is _AxesPainter
        ? probe.plotPadding
        : EdgeInsetsDirectional.zero;
    final n = series.fold<int>(0, (a, s) => math.max(a, s.values.length));
    String name(double x) {
      final i = x.round();
      return i >= 0 && i < labels.length ? labels[i] : '${i + 1}';
    }

    final data = [
      for (final s in series)
        RawChartSeries(
          label: s.label,
          points: [
            for (final (i, v) in s.values.indexed)
              RawChartPoint(i.toDouble(), v),
          ],
        ),
    ];
    final names = [for (var i = 0; i < n; i++) name(i.toDouble())];
    return _WithTable(
      height: height,
      toggle: showTableToggle,
      table: () => RawChartTable(
        series: data,
        xAxis: RawChartXAxis.band,
        categories: names,
        formatX: name,
        valueFormat: valueFormat,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) => _Framed(
        layered: layered,
        legend: [
          for (final (i, s) in series.indexed)
            (s.label, _colorOf(theme.colors, series, i)),
        ],
        // Its sizes hold the plot.
        chart: layered.constrain(
          SizedBox(
            height: height,
            child: RawChart(
              series: data,
              semanticLabel: semanticLabel,
              semanticSummary: _readOut(labels, series, numbers, valueFormat),
              xAxis: bars ? RawChartXAxis.band : RawChartXAxis.linear,
              categories: bars ? names : null,
              formatX: name,
              valueFormat: valueFormat,
              padding: padding,
              onShowTable: showTable,
              builder: (context, d) {
                // Before their first arrow the keys stand on the first point.
                final keys = d.states.contains(WidgetState.focused);
                final at = d.active?.index ?? (keys && n > 0 ? 0 : null);
                final focus =
                    keys && theme.focusStyle.form != BrutalFocusForm.none
                    ? theme.focusColorOn(c.paper)
                    : null;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(
                      size: d.size,
                      painter: paint(
                        at == null
                            ? null
                            : _Pick(at, focus: focus, style: theme.focusStyle),
                      ),
                    ),
                    if (at != null)
                      // The reading stands at the top, beside the pick.
                      Positioned.fill(
                        child: CustomSingleChildLayout(
                          delegate: _Beside(
                            _across(
                              at,
                              n,
                              bars,
                              padding,
                              d.size.width,
                              direction,
                            ),
                            bars
                                ? (d.size.width - padding.horizontal) /
                                      math.max(1, n) *
                                      0.35
                                : 8,
                            direction,
                          ),
                          child: _Readout(
                            title: name(at.toDouble()),
                            focus: focus,
                            rows: [
                              for (final (i, s) in series.indexed)
                                if (at < s.values.length)
                                  (
                                    _colorOf(c, series, i),
                                    '${s.label} ${valueFormat.format(s.values[at], numbers)}',
                                  ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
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
      ..add(IntProperty('series', series.length))
      ..add(IntProperty('labels', labels.length))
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
    super.showTableToggle,
    super.labelHeader,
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
    super.showTableToggle,
    super.labelHeader,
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
    super.showTableToggle,
    super.labelHeader,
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
    this.showTableToggle = false,
    this.labelHeader,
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

  /// Whether a "Show data table" disclosure under the pie opens its slices
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the slices are: "Category");
  /// none when null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final raw = [
      for (final s in slices) RawPieSlice(label: s.label, value: s.value),
    ];
    return _WithTable(
      toggle: showTableToggle,
      table: () => RawChartTable.slices(
        slices: raw,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) => _pie(context, raw, showTable),
    );
  }

  Widget _pie(
    BuildContext context,
    List<RawPieSlice> raw,
    VoidCallback showTable,
  ) {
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
    final shadow = theme.shadow.offset;
    // ui_core's pie picks the slice under a pointer or a finger, steps it with
    // the keys and reads each to a screen reader. Its disc is the painter's:
    // the square less the shadow, inside the rule.
    final pie = SizedBox.square(
      dimension: layered.squareOf(size),
      child: RawPieChart(
        slices: raw,
        semanticLabel: semanticLabel,
        semanticSummary: [for (final s in slices) '${s.label} ${share(s)}']
            .join(', '),
        holeRadius: 0,
        onShowTable: showTable,
        padding: EdgeInsetsDirectional.fromSTEB(
          (shadow.dx < 0 ? -shadow.dx : 0) + theme.borderWidth / 2,
          (shadow.dy < 0 ? -shadow.dy : 0) + theme.borderWidth / 2,
          (shadow.dx > 0 ? shadow.dx : 0) + theme.borderWidth / 2,
          (shadow.dy > 0 ? shadow.dy : 0) + theme.borderWidth / 2,
        ),
        builder: (context, d) {
          // Before their first arrow the keys stand on the first slice.
          final keys = d.states.contains(WidgetState.focused);
          final at = d.active ?? (keys && slices.isNotEmpty ? 0 : null);
          final focus = keys && theme.focusStyle.form != BrutalFocusForm.none
              ? theme.focusColorOn(c.paper)
              : null;
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: d.size,
                painter: _PiePainter(
                  direction: Directionality.of(context),
                  values: [for (final s in slices) s.value],
                  colors: colors,
                  ink: rule,
                  width: theme.borderWidth,
                  hole: donut ? c.surface : null,
                  paper: c.paper,
                  // The painter mirrors itself right to left: its shadow
                  // stands toward the end side as drawn.
                  shadow: shadow,
                  shadowColor: theme.shadow.color ?? rule,
                  pick: at == null
                      ? null
                      : _Pick(at, focus: focus, style: theme.focusStyle),
                ),
              ),
              if (at != null && at < d.slices.length)
                // The reading stands on the slice (in a donut's hole).
                Positioned.fill(
                  child: CustomSingleChildLayout(
                    delegate: _CentredAt(
                      donut
                          ? d.centre
                          : d.centre +
                                Offset(
                                      math.cos(d.slices[at].midAngle),
                                      math.sin(d.slices[at].midAngle),
                                    ) *
                                    d.radius *
                                    0.5,
                    ),
                    child: _Readout(
                      title: slices[at].label,
                      focus: focus,
                      rows: [(colors[at], share(slices[at]))],
                    ),
                  ),
                ),
            ],
          );
        },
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
                // The share drops under a name it doesn't fit beside.
                Flexible(
                  child: Wrap(
                    spacing: BrutalSpacing.small,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(s.label, style: layered.text(theme.textTheme.body)),
                      Text(
                        share(s),
                        style: layered
                            .text(theme.textTheme.secondary)
                            .copyWith(
                              color: layered.foregroundColor,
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
          ),
      ],
    );
    // The pie speaks for the whole; the legend is not read again.
    return Wrap(
      spacing: BrutalSpacing.large,
      runSpacing: BrutalSpacing.regular,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        pie,
        ExcludeSemantics(child: legend),
      ],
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
      )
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

class _PiePainter extends CustomPainter {
  const _PiePainter({
    required this.direction,
    required this.values,
    required this.colors,
    required this.ink,
    required this.width,
    required this.hole,
    required this.paper,
    this.shadow = Offset.zero,
    this.shadowColor,
    this.pick,
  });

  /// The page, for the gap round a focus rule.
  final Color paper;

  /// The slice picked, or the keys' place: it stands out of the pie.
  final _Pick? pick;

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
    final arcs = <(double, double)>[];
    var start = -math.pi / 2;
    for (final v in values) {
      final sweep = 2 * math.pi * v / total;
      arcs.add((start, sweep));
      start += sweep;
    }
    final pick = this.pick;
    final picked = pick != null && pick.at < values.length ? pick.at : null;
    for (final (i, (start, sweep)) in arcs.indexed) {
      if (i == picked) continue;
      canvas
        ..drawArc(rect, start, sweep, true, Paint()..color = colors[i])
        ..drawArc(rect, start, sweep, true, rule);
    }
    if (hole != null) {
      canvas
        ..drawOval(inner, Paint()..color = hole!)
        ..drawOval(inner, rule);
    }
    if (picked != null) {
      // The picked slice stands out of the pie, on its own hard shadow.
      final (start, sweep) = arcs[picked];
      final mid = start + sweep / 2;
      final out = Offset(math.cos(mid), math.sin(mid)) * 8;
      final at = rect.shift(out);
      final wedge = Path();
      if (sweep >= 2 * math.pi - 1e-6) {
        wedge.addOval(at);
      } else {
        wedge
          ..moveTo(at.center.dx, at.center.dy)
          ..arcTo(at, start, sweep, false)
          ..close();
      }
      if (hole != null) {
        wedge
          ..fillType = PathFillType.evenOdd
          ..addOval(inner.shift(out));
      }
      final focus = pick!.focus;
      if (focus != null && pick.style.form == BrutalFocusForm.outline) {
        // A rule round the slice, its gap of the page between.
        final w = pick.style.width, gap = pick.style.gap;
        canvas
          ..drawPath(
            wedge,
            Paint()
              ..color = focus
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.miter
              ..strokeWidth = width + 2 * (gap + w),
          )
          ..drawPath(
            wedge,
            Paint()
              ..color = paper
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.miter
              ..strokeWidth = width + 2 * gap,
          );
      }
      if (shadow != Offset.zero && shadowColor != null) {
        canvas.drawPath(
          wedge.shift(shadow),
          Paint()..color = _castBy(pick, shadowColor!),
        );
      }
      canvas
        ..drawPath(wedge, Paint()..color = colors[picked])
        ..drawPath(wedge, rule);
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
      old.paper != paper ||
      old.pick != pick ||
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
          : BrutalLocalizations.of(context).rangeLabel(
              const RawChartValueFormat().format(
                values.first,
                RawWidgetsLocalizations.of(context),
              ),
              const RawChartValueFormat().format(
                values.last,
                RawWidgetsLocalizations.of(context),
              ),
            ),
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

/// The reading of a pick: its name over each value, by a swatch of its
/// colour, on a Brutal surface standing on its hard shadow; while the keys
/// are on it, their focus marks it as it marks any surface.
class _Readout extends StatelessWidget {
  const _Readout({required this.title, required this.rows, this.focus});

  final String title;
  final List<(Color, String)> rows;
  final Color? focus;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    return ExcludeSemantics(
      child: BrutalSurface(
        decoration: BrutalSurfaceDecoration(
          fill: c.surface,
          border: theme.ruleColor,
          foreground: c.foreground,
          shadow: theme.shadow.color ?? theme.ruleColor,
          focus: focus ?? const Color(0x00000000),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BrutalSpacing.small,
            vertical: BrutalSpacing.tight,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                theme.letters(
                  title,
                  locale: Localizations.maybeLocaleOf(context),
                ),
                semanticsLabel: title,
                style: t.caption.copyWith(color: c.foreground),
              ),
              for (final (color, words) in rows)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 10,
                      child: DecoratedBox(
                        decoration: brutalFrame(
                          theme,
                          theme.ruleColor,
                          theme.borderWidth,
                          fill: color,
                        ),
                      ),
                    ),
                    const SizedBox(width: BrutalSpacing.tight),
                    Flexible(
                      child: Text(
                        words,
                        style: t.secondary.copyWith(
                          color: c.foreground,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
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

/// A chart and, on request, its readings as a table under it: a screen
/// reader's "Show data table" opens it, and with [toggle] a disclosure
/// under the chart opens and closes it for anyone.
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
  Widget build(BuildContext context) {
    final chart = widget.chart(() => setState(() => _open = true));
    if (!widget.toggle && !_open) {
      return RawChartBounds(plotHeight: widget.height, child: chart);
    }
    return RawChartBounds(
      plotHeight: widget.height,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: chart),
          const SizedBox(height: BrutalSpacing.medium),
          BrutalDisclosure(
            expanded: _open,
            onExpansionChanged: (open) => setState(() => _open = open),
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: widget.table(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A cell of a chart's table as [BrutalTable] sets its cells: the headings
/// in the caption face on a text colour band, the rest in the body face,
/// ruled at the theme's width, figures at the end in even widths.
Widget _tableCell(BuildContext context, RawChartTableCellDetails cell) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final t = theme.textTheme;
  final numeric = cell.column > 0;
  final style = cell.isHeader
      ? t.caption.copyWith(color: c.paper)
      : t.body.copyWith(color: c.foreground);
  return DecoratedBox(
    decoration: BoxDecoration(
      color: cell.isHeader ? c.foreground : null,
      border: Border(
        bottom: BorderSide(color: theme.ruleColor, width: theme.borderWidth),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(BrutalSpacing.medium),
      child: Text(
        cell.isHeader
            ? theme.letters(
                cell.text,
                locale: Localizations.maybeLocaleOf(context),
              )
            : cell.text,
        semanticsLabel: cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: numeric
            ? style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
            : style,
      ),
    ),
  );
}

// Where point or group [i] of [n] stands across a chart [width] wide, its
// plot inside [padding]: as the painters place them, mirrored right to left.
double _across(
  int i,
  int n,
  bool bars,
  EdgeInsetsDirectional padding,
  double width,
  TextDirection direction,
) {
  final inner = width - padding.start - padding.end;
  final ltr = bars
      ? padding.start + inner / math.max(1, n) * (i + 0.5)
      : n == 1
      ? padding.start + inner / 2
      : padding.start + inner * i / (n - 1);
  return direction == TextDirection.rtl ? width - ltr : ltr;
}

/// Lays a reading at the top beside x [at]: [gap] past it toward the end,
/// or before it where there is no room after.
class _Beside extends SingleChildLayoutDelegate {
  const _Beside(this.at, this.gap, this.direction);

  final double at, gap;
  final TextDirection direction;

  // As tall as its words: in a short chart it runs past the plot.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final rtl = direction == TextDirection.rtl;
    final after = rtl ? at - gap - child.width : at + gap;
    final before = rtl ? at + gap : at - gap - child.width;
    final fits = rtl ? after >= 0 : after + child.width <= size.width;
    final x = (fits ? after : before).clamp(
      0.0,
      math.max(0.0, size.width - child.width),
    );
    return Offset(x.toDouble(), 0);
  }

  @override
  bool shouldRelayout(_Beside old) =>
      old.at != at || old.gap != gap || old.direction != direction;
}

/// Lays a reading centred on [at], kept inside the box.
class _CentredAt extends SingleChildLayoutDelegate {
  const _CentredAt(this.at);

  final Offset at;

  // As tall as its words: in a short chart it runs past the plot.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) => Offset(
    (at.dx - child.width / 2)
        .clamp(0.0, math.max(0.0, size.width - child.width))
        .toDouble(),
    (at.dy - child.height / 2)
        .clamp(0.0, math.max(0.0, size.height - child.height))
        .toDouble(),
  );

  @override
  bool shouldRelayout(_CentredAt old) => old.at != at;
}
