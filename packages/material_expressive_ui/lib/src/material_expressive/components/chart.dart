/// Bar, line, area, paired-series and donut charts.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawChart,
        RawChartBounds,
        RawChartInteraction,
        RawChartPoint,
        RawChartSeries,
        RawChartXAxis,
        RawPieChart,
        RawPieChartDetails,
        RawPieSlice,
        RawChartTable,
        RawChartTableCellDetails;

import '../internal/tokens/linear_progress_indicator_tokens.g.dart';
import '../motion.dart';
import '../shape.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../spacing.dart';
import '../strings.dart';
import '../theme.dart';
import '../internal/tokens/shape_tokens.g.dart';
import '../parts/focus_ring.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/list_tokens.g.dart';
import 'lists.dart' show ExpressiveDisclosure;
import '../parts/style_layers.dart';
import '../internal/card_taps.dart';
import '../states.dart' show ExpressiveFocusRing;
import 'feedback.dart' show ExpressiveSkeleton;

/// One point of a chart: its [label] on the axis and its [value].
@immutable
class ExpressiveChartPoint {
  /// A point labelled [label] with [value], standing at [at] when given, in [color] when given.
  const ExpressiveChartPoint(this.label, this.value, {this.at, this.color});

  /// The axis label.
  final String label;

  /// The value (≥ 0 on a zero domain).
  final double value;

  /// Where the point stands on the x axis, in the unit of the chart's
  /// `span` (days from the range's start, say: a reading at 8 PM stands at
  /// 8 PM of its day); by its index when null.
  final double? at;

  /// The point's own colour on a line (the status its value is in: a
  /// score under its goal in an amber, a pulse in its zone's colour),
  /// drawing its dot and the segment that ends at it; the series' colour
  /// when null. Never the only sign of the status: the card around the
  /// chart names it.
  final Color? color;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveChartPoint &&
      other.label == label &&
      other.value == value &&
      other.at == at &&
      other.color == color;

  @override
  int get hashCode => Object.hash(label, value, at, color);
}

/// A candidate x-axis label: where it stands, in the unit of the chart's
/// `span`, and what it says (`Sep 21`).
@immutable
class ExpressiveChartTick {
  /// A tick standing at [at] and reading [label].
  const ExpressiveChartTick(this.at, this.label);

  /// Where the label stands.
  final double at;

  /// What it says.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveChartTick && other.at == at && other.label == label;

  @override
  int get hashCode => Object.hash(at, label);
}

/// One named series of a paired chart: its [label] (the legend's word and
/// what a screen reader says) and its [points].
@immutable
class ExpressiveChartSeries {
  /// A series named [label] of [points].
  const ExpressiveChartSeries(this.label, this.points);

  /// The series' name: `Systolic`.
  final String label;

  /// The points, in axis order.
  final List<ExpressiveChartPoint> points;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveChartSeries &&
      other.label == label &&
      listEquals(other.points, points);

  @override
  int get hashCode => Object.hash(label, Object.hashAll(points));
}

/// A band across the plot between two values (a target range, a
/// person's usual range), drawn in `surfaceContainerHigh` (or its own
/// [color]) under the series and named in the legend and to a screen
/// reader.
@immutable
class ExpressiveChartBand {
  /// A band from [low] to [high], named [label].
  const ExpressiveChartBand(
    this.low,
    this.high, {
    required this.label,
    this.color,
  });

  /// The band's lower value.
  final double low;

  /// The band's upper value.
  final double high;

  /// Its name, in a paired chart's legend and to a screen reader:
  /// `Your target`.
  final String label;

  /// The range's fill: the theme's [ExpressiveChartColors.band] when null,
  /// else its `primaryContainer`.
  final Color? color;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveChartBand &&
      other.low == low &&
      other.high == high &&
      other.label == label &&
      other.color == color;

  @override
  int get hashCode => Object.hash(low, high, label, color);
}

/// A goal across the plot at one value, drawn as a dotted line in
/// `outline` under the series (a sleep goal, a goal weight) and named to a
/// screen reader.
@immutable
class ExpressiveChartTarget {
  /// A target at [value], named [label].
  const ExpressiveChartTarget(this.value, {required this.label});

  /// Where the goal stands.
  final double value;

  /// What it is called: `Goal`.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveChartTarget &&
      other.value == value &&
      other.label == label;

  @override
  int get hashCode => Object.hash(value, label);
}

enum _DomainKind { zero, data, fixed }

/// What a chart's y axis spans.
///
/// - [ExpressiveChartDomain.zero] (the default): 0 to the largest value,
///   for counts.
/// - [ExpressiveChartDomain.data]: the values' own range, padded, for a
///   measure (pulse 64–78 reads 60–80 by 5).
/// - [ExpressiveChartDomain.fixed]: a pinned range, widened to any value
///   that falls outside it (a blood pressure's 60–180 by 20).
///
/// A scaled axis (anything but a plain zero chart) snaps outward to a round
/// step, 1, 2 or 5 × 10ⁿ, about four steps high unless a [step] is given,
/// and draws its gridlines there.
@immutable
final class ExpressiveChartDomain {
  /// From zero to the largest value.
  const ExpressiveChartDomain.zero()
    : _kind = _DomainKind.zero,
      padding = 0,
      min = null,
      max = null,
      step = null;

  /// The values' range, padded each side by [padding] of it (a flat series
  /// gets ±1), snapped outward to round steps.
  const ExpressiveChartDomain.data({this.padding = 0.1, this.step})
    : assert(padding >= 0, 'padding is a share of the range, not negative'),
      assert(step == null || step > 0, 'a step is positive'),
      _kind = _DomainKind.data,
      min = null,
      max = null;

  /// [min] to [max], widened to the values at [step] (a round step about
  /// four high when null).
  const ExpressiveChartDomain.fixed(
    double this.min,
    double this.max, {
    this.step,
  }) : assert(min <= max, 'min must not exceed max'),
       assert(step == null || step > 0, 'a step is positive'),
       _kind = _DomainKind.fixed,
       padding = 0;

  final _DomainKind _kind;

  /// The share of the data's range added each side ([ExpressiveChartDomain.data]).
  final double padding;

  /// The pinned bounds ([ExpressiveChartDomain.fixed]).
  final double? min;

  /// The pinned upper bound ([ExpressiveChartDomain.fixed]).
  final double? max;

  /// The gridlines' step; a round step about four high when null.
  final double? step;

  /// Whether the axis starts at zero (a count), so a line may carry its
  /// tonal area down to it.
  bool get fromZero => _kind == _DomainKind.zero;

  /// The axis this domain gives [values]: its bounds and gridline step.
  ExpressiveChartAxis resolve(Iterable<double> values) {
    final list = values.toList();
    switch (_kind) {
      case _DomainKind.zero:
        final peak = list.fold<double>(0, math.max);
        final hi = peak <= 0 ? 1.0 : peak;
        final s = step ?? _niceStep(hi / 4);
        return ExpressiveChartAxis(0, _up(hi, s), s);
      case _DomainKind.data:
        if (list.isEmpty) return const ExpressiveChartAxis(0, 1, 0.25);
        var lo = list.reduce(math.min);
        var hi = list.reduce(math.max);
        if (hi - lo < 1e-9) {
          lo -= 1;
          hi += 1;
        }
        final pad = (hi - lo) * padding;
        lo -= pad;
        hi += pad;
        final s = step ?? _niceStep((hi - lo) / 4);
        return ExpressiveChartAxis(_down(lo, s), _up(hi, s), s);
      case _DomainKind.fixed:
        var lo = min!;
        var hi = max!;
        final s = step ?? _niceStep((hi - lo) / 4);
        if (list.isNotEmpty) {
          lo = math.min(lo, _down(list.reduce(math.min), s));
          hi = math.max(hi, _up(list.reduce(math.max), s));
        }
        return ExpressiveChartAxis(lo, hi, s);
    }
  }

  /// The round step (1, 2 or 5 × 10ⁿ) at or above [raw].
  static double _niceStep(double raw) {
    if (raw <= 0 || !raw.isFinite) return 1;
    final magnitude = math
        .pow(10, (math.log(raw) / math.ln10).floor())
        .toDouble();
    final fraction = raw / magnitude;
    final nice = fraction <= 1
        ? 1
        : fraction <= 2
        ? 2
        : fraction <= 5
        ? 5
        : 10;
    return magnitude * nice;
  }

  // Snapping tolerates float noise: 172.0 / 0.5 must floor to 344, not 343.
  static double _down(double v, double step) =>
      (v / step + 1e-9).floor() * step;

  static double _up(double v, double step) => (v / step - 1e-9).ceil() * step;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveChartDomain &&
      other._kind == _kind &&
      other.padding == padding &&
      other.min == min &&
      other.max == max &&
      other.step == step;

  @override
  int get hashCode => Object.hash(_kind, padding, min, max, step);
}

/// A resolved y axis: its bounds and the step its gridlines stand at.
@immutable
class ExpressiveChartAxis {
  /// An axis from [min] to [max] with gridlines every [step].
  const ExpressiveChartAxis(this.min, this.max, this.step);

  /// The lowest value: the baseline.
  final double min;

  /// The highest value: the top gridline.
  final double max;

  /// The gridlines' step.
  final double step;

  /// The values the gridlines stand at, [min] to [max].
  List<double> get lines {
    final count = ((max - min) / step).round();
    return <double>[for (var i = 0; i <= count; i++) min + step * i];
  }

  /// How [value] reads on this axis: as many decimals as the step needs, in
  /// [words]' digits and separators when given.
  String format(double value, [RawWidgetsLocalizations? words]) {
    var decimals = 0;
    var scaled = step;
    while (decimals < 3 && (scaled - scaled.roundToDouble()).abs() > 1e-6) {
      decimals++;
      scaled *= 10;
    }
    return words?.formatDecimal(value, fractionDigits: decimals) ??
        value.toStringAsFixed(decimals);
  }

  @override
  bool operator ==(Object other) =>
      other is ExpressiveChartAxis &&
      other.min == min &&
      other.max == max &&
      other.step == step;

  @override
  int get hashCode => Object.hash(min, max, step);

  @override
  String toString() => 'ExpressiveChartAxis($min, $max, $step)';
}

/// Which x-axis labels a chart shows.
enum ExpressiveChartLabels {
  /// Every point's label (the default): a chart of a few counts.
  all,

  /// Every label when they fit; otherwise every k-th, counted back from the
  /// last, k the smallest step at which no two come closer than 8dp and at
  /// most seven remain, so the gaps are even (a week shows all seven days,
  /// a month every fifth).
  sparse,

  /// No labels, no gridlines and no baseline: a list row's sparkline,
  /// announced by its row, not by the chart.
  none,

  /// Every point's label under it, and no y axis or gridlines: a card's
  /// trend (a week of scores under the week's score), its scale said by
  /// the card. The [ExpressiveChart.highlight] point's label (today)
  /// stands on a `surfaceContainerHighest` pill.
  plain,
}

/// A chart's kinds.
enum ExpressiveChartType {
  /// Rounded bars, one per point.
  bar,

  /// A line through the points over a tonal area.
  line,

  /// Two series on one axis: the first solid with filled points, the
  /// second dashed with diamond points.
  paired,

  /// A ring of parts of a whole, a legend of each part's value under it.
  donut,
}

/// A simple chart on tokens, no chart library: [points] as rounded bars
/// ([ExpressiveChart.bar]: `outline`, the role Material gives a mark that
/// carries a value, the [highlight] bar in `primary`) or as a line ([ExpressiveChart.line]: a `primary`
/// stroke of the linear progress indicator's track thickness over a
/// `primaryContainer` area, the [highlight] point marked), on a hairline
/// `outlineVariant` baseline, with each point's label under it in
/// `labelSmall`. The plot is [aspectRatio] wide to high; a change of values
/// springs the bars and the line to their new heights (the default spatial
/// spring).
///
/// A line of a measure takes a [domain] (a data domain fills the plot:
/// pulse 64–78 reads 60–80 by 5) and [labels] (`sparse` for a month of
/// points, `none` for a sparkline). On a scaled axis the gridlines stand at
/// round steps in `outlineVariant`, each labelled in `labelSmall` and
/// centred on its line; a domain off zero draws no tonal area (it would
/// read as a quantity from zero). Points with an `at` stand at their time
/// across [span], with [ticks] as the x labels; where the points start
/// after the span does, [emptyLabel] says so in the empty stretch
/// ("No readings before Sep 8").
///
/// [ExpressiveChart.paired] draws two series on one axis (a blood
/// pressure), each a 4dp round-capped line: the first in `primary`,
/// solid, with round points; the second in `tertiary`, in pill dashes,
/// with diamond points (Material's library shapes), so the two never rest
/// on colour alone; an optional [band] (a target) on the small corner
/// in the primary container; a legend under the plot drawing each
/// series' own line and point. Points are drawn while they stand 20dp
/// apart or more on average (a week of two readings a day); denser, the
/// line and its dash carry the series.
///
/// [ExpressiveChart.donut] draws parts of a whole as a ring: each part an
/// arc in its own colour (`primary`, `tertiary`, `secondary`, `outline` in
/// turn, or the point's own), 4dp apart, its ends round, an optional
/// [centerValue] over [centerLabel] in the hole, and a legend under it
/// naming each part with its value.
///
/// While [loading] the plot is a skeleton of its own size; with no points
/// it says so ([ExpressiveLocalizations.chartEmpty]) over a baseline. A
/// count chart with [tooltip] shows the point under a pointer (a hover, or
/// a finger down) in a plain tooltip's pill above it, without taking the
/// tap from a card it stands in.
///
/// Announced as one image: [semanticLabel], or every label and value when
/// null (a paired chart: each series' count and range). A sparkline
/// ([ExpressiveChartLabels.none]) is left to its row.
///
/// ```dart
/// ExpressiveChart.bar(points: week, highlight: 6, semanticLabel: 'Minutes read, last 7 days')
/// ```
class ExpressiveChart extends StatelessWidget {
  /// Rounded bars, their corners never rounder than a short bar is tall;
  /// an optional [target] (a daily goal) dotted across them, the axis
  /// reaching it.
  const ExpressiveChart.bar({
    required this.points,
    this.highlight,
    this.aspectRatio = 2,
    this.semanticLabel,
    this.target,
    this.style,
    this.loading = false,
    this.tooltip = false,
    this.interaction,
    this.showTableToggle = false,
    this.labelHeader,
    super.key,
  }) : kind = ExpressiveChartType.bar,
       centerLabel = null,
       centerValue = null,
       domain = const ExpressiveChartDomain.zero(),
       labels = ExpressiveChartLabels.all,
       span = null,
       ticks = null,
       emptyLabel = null,
       first = null,
       second = null,
       band = null,
       color = null;

  /// A line over a tonal area; on a [domain] off zero, a line alone. A
  /// [band] (a usual range) and a [target] (a goal's dotted line) stand
  /// under it; [color] is the series' colour.
  const ExpressiveChart.line({
    required this.points,
    this.highlight,
    this.aspectRatio = 2,
    this.semanticLabel,
    this.domain = const ExpressiveChartDomain.zero(),
    this.labels = ExpressiveChartLabels.all,
    this.span,
    this.ticks,
    this.emptyLabel,
    this.band,
    this.target,
    this.color,
    this.style,
    this.loading = false,
    this.tooltip = false,
    this.interaction,
    this.showTableToggle = false,
    this.labelHeader,
    super.key,
  }) : kind = ExpressiveChartType.line,
       first = null,
       second = null,
       centerLabel = null,
       centerValue = null;

  /// Two series on one axis.
  const ExpressiveChart.paired({
    required ExpressiveChartSeries this.first,
    required ExpressiveChartSeries this.second,
    this.band,
    this.aspectRatio = 1.6,
    this.semanticLabel,
    this.domain = const ExpressiveChartDomain.fixed(60, 180, step: 20),
    this.labels = ExpressiveChartLabels.sparse,
    this.span,
    this.ticks,
    this.emptyLabel,
    this.style,
    this.loading = false,
    this.interaction,
    this.showTableToggle = false,
    this.labelHeader,
    super.key,
  }) : kind = ExpressiveChartType.paired,
       points = const <ExpressiveChartPoint>[],
       highlight = null,
       target = null,
       color = null,
       tooltip = false,
       centerLabel = null,
       centerValue = null;

  /// Parts of a whole as a ring, [centerValue] over [centerLabel] in its
  /// hole, a legend of each part's value under it.
  const ExpressiveChart.donut({
    required this.points,
    this.centerValue,
    this.centerLabel,
    this.aspectRatio = 1,
    this.semanticLabel,
    this.style,
    this.loading = false,
    this.interaction,
    this.showTableToggle = false,
    this.labelHeader,
    super.key,
  }) : kind = ExpressiveChartType.donut,
       highlight = null,
       domain = const ExpressiveChartDomain.zero(),
       labels = ExpressiveChartLabels.all,
       span = null,
       ticks = null,
       emptyLabel = null,
       first = null,
       second = null,
       band = null,
       target = null,
       color = null,
       tooltip = false;

  /// Whether the data is still coming: the plot is a skeleton of its size.
  final bool loading;

  /// Whether a count chart (bars, or a line from zero) shows the point under
  /// a pointer in a tooltip.
  final bool tooltip;

  /// How a touch and a click reach the chart. Null picks for where it
  /// stands: in a pressable [ExpressiveCard] a drag scrubs and a tap opens
  /// the card ([RawChartInteraction.dragOnly]); in a page that swipes
  /// sideways both go on to the page ([RawChartInteraction.hoverOnly]);
  /// elsewhere both pick ([RawChartInteraction.tapAndDrag]). A hover, the
  /// keys and a screen reader pick in every case.
  final RawChartInteraction? interaction;

  /// Whether a disclosure under the chart opens its values as a table for
  /// anyone; without it a screen reader's "Show data table" still opens it.
  final bool showTableToggle;

  /// The heading of the table's first column, the one that names each
  /// value (`Month`); blank when null.
  final String? labelHeader;

  /// A donut's figure in its hole (`1,240`); none when null.
  final String? centerValue;

  /// A donut's text under [centerValue] (`Spent`); none when null.
  final String? centerLabel;

  /// Stateful frame, label and primary-colour overrides; data coordinates are unchanged.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The points, in axis order (bar and line).
  final List<ExpressiveChartPoint> points;

  /// The index of the point drawn in the accent; none when null.
  final int? highlight;

  /// The plot's width-to-height ratio (the labels and legend included on a
  /// scaled axis).
  final double aspectRatio;

  /// Bars, a line or a pair.
  final ExpressiveChartType kind;

  /// What a screen reader says; every label and value when null.
  final String? semanticLabel;

  /// What the y axis spans.
  final ExpressiveChartDomain domain;

  /// Which x labels show.
  final ExpressiveChartLabels labels;

  /// The x axis's extent, 0 to [span], in the unit of the points' `at`;
  /// the last point's `at` (or index) when null.
  final double? span;

  /// The candidate x labels; each point's label at the point when null.
  final List<ExpressiveChartTick>? ticks;

  /// The text for the stretch before the first point, where the points
  /// start after the span does; nothing is said when null.
  final String? emptyLabel;

  /// The paired chart's first series (solid, filled points, `primary`).
  final ExpressiveChartSeries? first;

  /// The paired chart's second series (dashed, diamond points, `tertiary`).
  final ExpressiveChartSeries? second;

  /// The band under a line or a pair (a target range, a usual range), or
  /// none.
  final ExpressiveChartBand? band;

  /// A line's or the bars' goal, dotted across the plot, or none.
  final ExpressiveChartTarget? target;

  /// A line's colour; `primary` when null. A point's own
  /// [ExpressiveChartPoint.color] draws its dot and the segment ending at
  /// it.
  final Color? color;

  /// Whether this chart is the original count chart: a bar, or a line from
  /// zero with a label under every point at its index.
  bool get _plain =>
      kind == ExpressiveChartType.bar ||
      (kind == ExpressiveChartType.line &&
          domain == const ExpressiveChartDomain.zero() &&
          labels == ExpressiveChartLabels.all &&
          span == null &&
          ticks == null &&
          emptyLabel == null &&
          band == null &&
          target == null &&
          color == null &&
          points.every((point) => point.at == null && point.color == null));

  static List<double> _lerp(List<double> a, List<double> b, double t) =>
      a.length != b.length
      ? b
      : <double>[for (var i = 0; i < b.length; i++) a[i] + (b[i] - a[i]) * t];

  // A value in the reader's digits and separators, to one decimal.
  static String Function(double value) _numberIn(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return (value) => words.formatDecimal(
      value,
      fractionDigits: value == value.roundToDouble() ? 0 : 1,
    );
  }

  bool get _empty => kind == ExpressiveChartType.paired
      ? first!.points.isEmpty && second!.points.isEmpty
      : points.isEmpty;

  @override
  Widget build(BuildContext context) =>
      RawChartBounds(plotAspectRatio: aspectRatio, child: _build(context));

  Widget _build(BuildContext context) {
    if (loading) return _buildLoading(context);
    if (_empty) return _buildEmpty(context);
    // A sparkline (no labels) is decoration and has no table.
    if (labels == ExpressiveChartLabels.none) return _buildScaled(context);
    return _WithTable(
      toggle: showTableToggle,
      table: () => _table(context),
      chart: (showTable) => _ShowTable(
        show: showTable,
        child: Builder(
          builder: (context) => kind == ExpressiveChartType.donut
              ? _buildDonut(context)
              : _plain
              ? _buildPlain(context)
              : _buildScaled(context),
        ),
      ),
    );
  }

  /// The values as a table: a donut's parts with their shares, else a row
  /// for each place along the axis and a column for each series.
  Widget _table(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final number = _numberIn(context);
    if (kind == ExpressiveChartType.donut) {
      return RawChartTable.slices(
        slices: <RawPieSlice>[
          for (final p in points)
            RawPieSlice(label: p.label, value: math.max(0, p.value)),
        ],
        formatValue: number,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      );
    }
    final lines = kind == ExpressiveChartType.paired
        ? <ExpressiveChartSeries>[first!, second!]
        : <ExpressiveChartSeries>[
            ExpressiveChartSeries(
              semanticLabel ?? words.chartValueHeader,
              points,
            ),
          ];
    return RawChartTable(
      series: <RawChartSeries>[
        for (final s in lines)
          RawChartSeries(
            label: s.label,
            points: <RawChartPoint>[
              for (final (i, p) in s.points.indexed)
                RawChartPoint(p.at ?? i.toDouble(), p.value),
            ],
          ),
      ],
      formatX: (double x) {
        for (final s in lines) {
          for (final (i, p) in s.points.indexed) {
            if ((p.at ?? i.toDouble()) == x) return p.label;
          }
        }
        return number(x);
      },
      formatY: number,
      xHeader: labelHeader ?? '',
      semanticLabel: semanticLabel,
      cellBuilder: _tableCell,
    );
  }

  /// The plot's size as a skeleton, announced as loading.
  Widget _buildLoading(BuildContext context) => Semantics(
    label: ExpressiveLocalizations.of(context).loading,
    child: ExcludeSemantics(
      child: _frame(
        context,
        AspectRatio(
          aspectRatio: aspectRatio,
          child: LayoutBuilder(
            builder: (context, box) =>
                ExpressiveSkeleton(width: box.maxWidth, height: box.maxHeight),
          ),
        ),
      ),
    ),
  );

  /// No points: the plot's space, a hairline baseline and the text.
  Widget _buildEmpty(BuildContext context) {
    final theme = context.expressiveTheme;
    final words = ExpressiveLocalizations.of(context).chartEmpty;
    return Semantics(
      label: semanticLabel == null ? words : '$semanticLabel: $words',
      child: ExcludeSemantics(
        child: _frame(
          context,
          AspectRatio(
            aspectRatio: aspectRatio,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: theme.colors.outlineVariant,
                    width: 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  words,
                  textAlign: TextAlign.center,
                  style: theme.type.bodyMedium.copyWith(
                    color: theme.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The donut's parts in turn: `primary`, `tertiary`, `secondary`,
  /// `outline`, or each point's own colour.
  static List<Color> _partColors(
    ExpressiveThemeData theme,
    List<ExpressiveChartPoint> points,
  ) {
    final colors = theme.colors;
    final cycle = <Color>[
      colors.primary,
      colors.tertiary,
      colors.secondary,
      colors.outline,
    ];
    return <Color>[
      for (var i = 0; i < points.length; i++)
        points[i].color ?? cycle[i % cycle.length],
    ];
  }

  Widget _buildDonut(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    final visual = theme.chartTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final typography = visual.textStyle?.resolve(states);
    final parts = _partColors(theme, points);
    final total = points.fold<double>(0, (a, p) => a + math.max(0, p.value));
    final words = RawWidgetsLocalizations.of(context);
    final number = _numberIn(context);
    String share(ExpressiveChartPoint p) => total <= 0
        ? number(p.value)
        : '${number(p.value)} (${words.formatPercent(p.value / total)})';
    final legendStyle = theme.type.bodySmall
        .merge(typography)
        .copyWith(color: colors.onSurfaceVariant);
    final summary = <String>[
      if (centerLabel case final words?)
        centerValue == null ? words : '$words $centerValue',
      points.map((p) => '${p.label} ${share(p)}').join(', '),
    ].join('; ');
    final middle = theme.type.headlineSmall
        .merge(typography)
        .copyWith(color: colors.onSurface);
    final under = theme.type.labelMedium
        .merge(typography)
        .copyWith(color: colors.onSurfaceVariant);
    // ui_core's pie picks a part (a pointer, a finger, the arrow keys once
    // focused) and says each; the picked part's arc stands thicker and the
    // hole reads its value and name.
    final ring = AspectRatio(
      aspectRatio: aspectRatio,
      child: _ChartValues(
        values: <double>[for (final p in points) math.max(0, p.value)],
        builder: (shown) => _live(
          RawPieChart(
            onShowTable: _ShowTable.of(context),
            semanticLabel: semanticLabel ?? summary,
            semanticSummary: semanticLabel == null ? null : summary,
            interaction: _interactionIn(context, interaction),
            slices: <RawPieSlice>[
              for (var i = 0; i < points.length; i++)
                RawPieSlice(label: points[i].label, value: shown[i]),
            ],
            padding: const EdgeInsets.all(_ringGrow),
            holeRadius: 1 - _ringBand,
            formatValue: number,
            builder: (context, pie) {
              final at = pie.active;
              final picked = at == null || at >= points.length
                  ? null
                  : points[at];
              return CustomPaint(
                size: Size.infinite,
                painter: _DonutPainter(
                  pie: pie,
                  colors: parts,
                  focus: pie.states.contains(WidgetState.focused)
                      ? colors.secondary
                      : null,
                ),
                child: Center(
                  child: ExcludeSemantics(
                    child: _InHole(
                      radius: pie.holeRadius,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (picked != null) ...<Widget>[
                            Text(share(picked), maxLines: 1, style: middle),
                            Text(picked.label, maxLines: 1, style: under),
                          ] else ...<Widget>[
                            if (centerValue case final value?)
                              Text(value, maxLines: 1, style: middle),
                            if (centerLabel case final words?)
                              Text(words, maxLines: 1, style: under),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    return _frame(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ExpressiveSpacing.s16,
        children: <Widget>[
          // In a bounded height (a card of fixed size) the ring gives way
          // to the legend, centred and still round, rather than
          // overflowing; unbounded, a loose flex lays out as before.
          Flexible(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 1,
              child: ring,
            ),
          ),
          ExcludeSemantics(
            child: Wrap(
              spacing: ExpressiveSpacing.s16,
              runSpacing: ExpressiveSpacing.s4,
              children: <Widget>[
                for (var i = 0; i < points.length; i++)
                  _LegendEntry(
                    label: '${points[i].label} · ${share(points[i])}',
                    style: legendStyle,
                    mark: _Legend(color: parts[i], dashed: false, swatch: true),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _frame(BuildContext context, Widget child) => ExpressiveSurface(
    componentStyle: context.expressiveTheme.chartTheme,
    style: style,
    clipBehavior:
        context.expressiveTheme.chartTheme
                .layeredUnder(style)
                .shape
                ?.resolve({}) !=
            null
        ? Clip.antiAlias
        : Clip.none,
    shape: context.expressiveTheme.shapes.none,
    color: expressiveTransparent,
    padding: EdgeInsets.zero,
    child: child,
  );

  Widget _buildPlain(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    final visual = theme.chartTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final ink = visual.foregroundColor?.resolve(states);
    final typography = visual.textStyle?.resolve(states);
    final number = _numberIn(context);
    final values = <double>[for (final point in points) point.value];
    final summary = <String>[
      points.map((p) => '${p.label} ${number(p.value)}').join(', '),
      if (target case final target?) '${target.label}: ${number(target.value)}',
    ].join('; ');
    final gap = points.length > 12
        ? ExpressiveSpacing.s2
        : ExpressiveSpacing.s8;
    final accent = ink ?? colors.primary;
    final peak = values.fold<double>(
      kind == ExpressiveChartType.bar ? target?.value ?? 0 : 0,
      math.max,
    );
    final labelStyle = theme.type.labelSmall
        .merge(typography)
        .copyWith(color: ink ?? colors.onSurfaceVariant);
    final accentLabel = theme.type.labelSmallEmphasized
        .merge(typography)
        .copyWith(color: ink ?? colors.onSurface);
    // ui_core's chart picks a step (a pointer, a finger, the arrow keys once
    // focused) and says the chart and each value; the step picked is
    // [highlight]'s look, its value in a tooltip's pill over it.
    Widget plot(ValueChanged<int?> pick) => AspectRatio(
      aspectRatio: aspectRatio,
      child: _live(
        RawChart(
          onShowTable: _ShowTable.of(context),
          onActivePointChanged: (ref) => pick(ref?.index),
          // Unnamed, the chart is called by its values, as it was.
          semanticLabel: semanticLabel ?? summary,
          semanticSummary: semanticLabel == null ? null : summary,
          interaction: _interactionIn(context, interaction),
          series: <RawChartSeries>[
            RawChartSeries(
              label: semanticLabel ?? '',
              points: <RawChartPoint>[
                for (var i = 0; i < values.length; i++)
                  RawChartPoint(i.toDouble(), values[i]),
              ],
            ),
          ],
          xAxis: RawChartXAxis.band,
          categories: <String>[for (final p in points) p.label],
          formatY: number,
          builder: (context, chart) {
            final picked = chart.active?.index;
            final focused = chart.states.contains(WidgetState.focused);
            return _ChartValues(
              values: values,
              builder: (shown) => Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  CustomPaint(
                    size: Size.infinite,
                    painter: _ChartPainter(
                      direction: Directionality.of(context),
                      kind: kind,
                      values: shown,
                      // While the keys' focus shows, the step they are on
                      // (before the first arrow, the first) is the one lit
                      // and ringed; the plot itself is never ringed.
                      highlight: picked ?? (focused ? 0 : highlight),
                      gap: gap,
                      stroke: ExpressiveLinearProgressIndicatorTokens
                          .trackThickness,
                      bar: _restTone(accent, colors.surface),
                      accent: accent,
                      area: colors.primaryContainer,
                      ground: colors.surface,
                      baseline: colors.outlineVariant,
                      zero: colors.outline,
                      ruleWidth: 1,
                      target: kind == ExpressiveChartType.bar
                          ? target?.value
                          : null,
                      targetColor: colors.outline,
                      focus: focused ? colors.secondary : null,
                    ),
                  ),
                  if (tooltip && picked != null && picked < points.length)
                    _ValuePill(
                      words:
                          '${points[picked].label} · ${number(points[picked].value)}',
                      centre: _ChartPainter.centreOf(
                        picked,
                        points.length,
                        chart.size.width,
                        gap,
                        Directionality.of(context),
                      ),
                      top:
                          chart.size.height -
                          (peak <= 0
                                  ? 0.0
                                  : math.max(0.0, points[picked].value) /
                                        peak) *
                              chart.size.height,
                      width: chart.size.width,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
    return _frame(
      context,
      _Picking(
        builder: (context, picked, pick) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ExpressiveSpacing.s8,
          children: <Widget>[
            Flexible(child: plot(pick)),
            ExcludeSemantics(
              child: _FootNames(
                names: <String>[for (final p in points) p.label],
                styleOf: (i) =>
                    i == (picked ?? highlight) ? accentLabel : labelStyle,
                measure: accentLabel,
                keep: highlight ?? 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A bar's resting tone: [accent] laid over the [ground] at the least
  /// strength from 60% up that still stands 3:1 off it, so the bars read
  /// as a lighter tone of the picked one's and never fade into the page.
  static Color _restTone(Color accent, Color ground) {
    final under = ground.computeLuminance();
    for (var a = 0.6; a < 1; a += 0.05) {
      final tone = Color.alphaBlend(accent.withValues(alpha: a), ground);
      final over = tone.computeLuminance();
      final ratio =
          (math.max(over, under) + 0.05) / (math.min(over, under) + 0.05);
      if (ratio >= 3) return tone;
    }
    return accent;
  }

  /// The series a scaled chart draws, in paint order.
  List<List<ExpressiveChartPoint>> get _series =>
      kind == ExpressiveChartType.paired
      ? <List<ExpressiveChartPoint>>[first!.points, second!.points]
      : <List<ExpressiveChartPoint>>[points];

  String _semantics(
    ExpressiveLocalizations words,
    String Function(double value) say, {
    bool own = true,
  }) {
    if (semanticLabel case final label? when own) return label;
    if (kind != ExpressiveChartType.paired) {
      return <String>[
        points.map((p) => '${p.label} ${say(p.value)}').join(', '),
        if (band case final band?)
          words.chartBand(band.label, say(band.low), say(band.high)),
        if (target case final target?) '${target.label}: ${say(target.value)}',
      ].join('; ');
    }
    String describe(ExpressiveChartSeries series) {
      final values = series.points.map((p) => p.value);
      if (values.isEmpty) return words.chartSeriesEmpty(series.label);
      return words.chartSeries(
        series.label,
        values.length,
        say(values.reduce(math.min)),
        say(values.reduce(math.max)),
      );
    }

    return <String>[
      describe(first!),
      describe(second!),
      if (band case final band?)
        words.chartBand(band.label, say(band.low), say(band.high)),
      ?emptyLabel,
    ].join('; ');
  }

  Widget _buildScaled(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    final visual = theme.chartTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final ink = visual.foregroundColor?.resolve(states);
    final typography = visual.textStyle?.resolve(states);
    final series = _series;
    final values = <double>[
      for (final s in series)
        for (final p in s) p.value,
    ];
    final axis = domain.resolve(<double>[
      ...values,
      if (band case final band?) ...<double>[band.low, band.high],
      if (target case final target?) target.value,
    ]);
    final reader = RawWidgetsLocalizations.of(context);
    String say(double value) => axis.format(value, reader);
    // x positions: a point's `at`, else its index.
    final xs = <List<double>>[
      for (final s in series)
        <double>[for (var i = 0; i < s.length; i++) s[i].at ?? i.toDouble()],
    ];
    final allX = <double>[for (final x in xs) ...x];
    final extent = span ?? (allX.isEmpty ? 0.0 : allX.reduce(math.max));
    final candidates =
        ticks ??
        <ExpressiveChartTick>[
          for (var i = 0; i < series.first.length; i++)
            ExpressiveChartTick(xs.first[i], series.first[i].label),
        ];
    // The tick under the highlighted point (a plain chart pills its label).
    final marked = highlight;
    final markedAt = marked == null || marked < 0 || marked >= xs.first.length
        ? null
        : xs.first[marked];
    final markedTick = markedAt == null
        ? -1
        : candidates.indexWhere((tick) => tick.at == markedAt);
    final paired = kind == ExpressiveChartType.paired;
    final chart = theme.chartColors;
    final rangeColor = band == null
        ? expressiveTransparent
        : band!.color ?? chart.band ?? colors.primaryContainer;
    final firstRole = chart.series ?? colors.primary;
    final secondRole = chart.secondSeries ?? colors.tertiary;
    final firstInk =
        ink ??
        color ??
        (band == null ? firstRole : chart.seriesOnBand ?? firstRole);
    final secondInk = band == null
        ? secondRole
        : chart.secondSeriesOnBand ?? secondRole;
    _ScaledChartPainter painterFor(
      List<double> shown, {
      (int, int)? active,
      Color? focus,
      String? pill,
    }) {
      var at = 0;
      final lines = <_Line>[
        for (var s = 0; s < series.length; s++)
          _Line(
            xs: xs[s],
            ys: <double>[for (final _ in series[s]) shown[at++]],
            color: s == 0 ? firstInk : secondInk,
            dashed: s == 1,
            colors: <Color?>[for (final p in series[s]) p.color],
          ),
      ];
      return _ScaledChartPainter(
        active: active,
        focus: focus,
        pill: pill,
        guide: colors.outlineVariant,
        pillFill: colors.inverseSurface,
        pillStyle: theme.type.bodySmall.copyWith(
          color: colors.inverseOnSurface,
        ),
        lines: lines,
        axis: axis,
        reader: reader,
        span: extent,
        ticks: candidates,
        labels: labels,
        emptyLabel: emptyLabel,
        firstX: allX.isEmpty ? null : allX.reduce(math.min),
        band: band == null ? null : (band!.low, band!.high),
        bandColor: rangeColor,
        target: target?.value,
        targetColor: colors.outline,
        highlightFill: colors.surfaceContainerHighest,
        highlightStyle: theme.type.labelSmallEmphasized
            .merge(typography)
            .copyWith(color: ink ?? colors.onSurface),
        area:
            kind == ExpressiveChartType.line && domain.fromZero && band == null
            ? colors.primaryContainer
            : null,
        highlight: highlight,
        highlightTick: markedTick < 0 ? null : markedTick,
        grid: colors.surfaceContainerHighest,
        ruleWidth: 1,
        pointStroke: ExpressiveSpacing.s2,
        labelStyle: theme.type.labelSmall
            .merge(typography)
            .copyWith(color: ink ?? colors.onSurfaceVariant),
        stroke: kind == ExpressiveChartType.paired
            ? _seriesStroke
            : ExpressiveLinearProgressIndicatorTokens.trackThickness,
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
      );
    }

    final rtl = Directionality.of(context) == TextDirection.rtl;
    final Widget plot;
    if (labels == ExpressiveChartLabels.none) {
      plot = AspectRatio(
        aspectRatio: aspectRatio,
        child: _ChartValues(
          values: values,
          builder: (shown) =>
              CustomPaint(size: Size.infinite, painter: painterFor(shown)),
        ),
      );
    } else {
      final summary = _semantics(
        ExpressiveLocalizations.of(context),
        say,
        own: false,
      );
      String words(int s, int i) {
        final point = series[s][i];
        final value = '${point.label} · ${say(point.value)}';
        if (!paired) return value;
        return '${(s == 0 ? first! : second!).label}, $value';
      }

      // ui_core's chart picks a point (a pointer, a finger, the arrow keys
      // once focused) and says the chart and each value, over the painter's
      // own plot: its x from the first point to the last, where the painter
      // stands them.
      plot = AspectRatio(
        aspectRatio: aspectRatio,
        child: LayoutBuilder(
          builder: (context, box) {
            final size = box.biggest;
            final r = painterFor(values).plotFor(size);
            double px(double at) => extent <= 0
                ? r.center.dx
                : rtl
                ? r.right - r.width * at / extent
                : r.left + r.width * at / extent;
            final ends = allX.isEmpty
                ? (r.left, r.right)
                : (px(allX.reduce(math.min)), px(allX.reduce(math.max)));
            final from = math.min(ends.$1, ends.$2);
            final to = math.max(ends.$1, ends.$2);
            return _live(
              RawChart(
                onShowTable: _ShowTable.of(context),
                // Unnamed, the chart is called by what it shows, as it was.
                semanticLabel: semanticLabel ?? summary,
                semanticSummary: semanticLabel == null ? null : summary,
                interaction: _interactionIn(context, interaction),
                series: <RawChartSeries>[
                  for (var s = 0; s < series.length; s++)
                    RawChartSeries(
                      label: paired
                          ? (s == 0 ? first! : second!).label
                          : semanticLabel ?? '',
                      points: <RawChartPoint>[
                        for (var i = 0; i < series[s].length; i++)
                          RawChartPoint(xs[s][i], series[s][i].value),
                      ],
                    ),
                ],
                formatX: (x) {
                  for (final s in series) {
                    for (var i = 0; i < s.length; i++) {
                      if ((s[i].at ?? i.toDouble()) == x) return s[i].label;
                    }
                  }
                  return say(x);
                },
                formatY: say,
                yIncludesZero: false,
                padding: EdgeInsets.fromLTRB(
                  math.max(0, from),
                  math.max(0, r.top),
                  math.max(0, size.width - to),
                  math.max(0, size.height - r.bottom),
                ),
                builder: (context, chart) => _ChartValues(
                  values: values,
                  builder: (shown) => CustomPaint(
                    size: Size.infinite,
                    painter: painterFor(
                      shown,
                      // While the keys' focus shows, the point they are on
                      // (before the first arrow, the first) is the one
                      // grown and ringed; its value shows once picked.
                      active: switch (chart.active) {
                        final a? => (a.series, a.index),
                        null =>
                          chart.states.contains(WidgetState.focused) &&
                                  series.isNotEmpty &&
                                  series.first.isNotEmpty
                              ? (0, 0)
                              : null,
                      },
                      focus: chart.states.contains(WidgetState.focused)
                          ? colors.secondary
                          : null,
                      pill: switch (chart.active) {
                        final a? => words(a.series, a.index),
                        null => null,
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }
    if (labels == ExpressiveChartLabels.none) {
      return ExcludeSemantics(child: _frame(context, plot));
    }
    final Widget body;
    if (paired) {
      final legendStyle = theme.type.labelMedium
          .merge(typography)
          .copyWith(color: ink ?? colors.onSurfaceVariant);
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ExpressiveSpacing.s8,
        children: <Widget>[
          Flexible(child: plot),
          ExcludeSemantics(
            child: Wrap(
              spacing: ExpressiveSpacing.s16,
              runSpacing: ExpressiveSpacing.s4,
              children: <Widget>[
                _LegendEntry(
                  label: first!.label,
                  style: legendStyle,
                  mark: _Legend(
                    color: firstInk,
                    dashed: false,
                    pointStroke: ExpressiveSpacing.s2,
                  ),
                ),
                _LegendEntry(
                  label: second!.label,
                  style: legendStyle,
                  mark: _Legend(
                    color: secondInk,
                    dashed: true,
                    pointStroke: ExpressiveSpacing.s2,
                  ),
                ),
                if (band case final band?)
                  _LegendEntry(
                    label: band.label,
                    style: legendStyle,
                    mark: _Legend(
                      color: rangeColor,
                      dashed: false,
                      swatch: true,
                      edge: colors.outlineVariant,
                      edgeStroke: 0,
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    } else {
      body = plot;
    }
    return _frame(context, body);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(FlagProperty('tooltip', value: tooltip, ifTrue: 'tooltip'))
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'showTableToggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null))
      ..add(StringProperty('centerValue', centerValue, defaultValue: null))
      ..add(StringProperty('centerLabel', centerLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<ExpressiveChartPoint>('points', points))
      ..add(IntProperty('highlight', highlight, defaultValue: null))
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: 2))
      ..add(EnumProperty<ExpressiveChartType>('kind', kind))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveChartDomain>(
          'domain',
          domain,
          defaultValue: const ExpressiveChartDomain.zero(),
        ),
      )
      ..add(
        EnumProperty<ExpressiveChartLabels>(
          'labels',
          labels,
          defaultValue: ExpressiveChartLabels.all,
        ),
      )
      ..add(DoubleProperty('span', span, defaultValue: null))
      ..add(
        IterableProperty<ExpressiveChartTick>(
          'ticks',
          ticks,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('emptyLabel', emptyLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveChartSeries?>(
          'first',
          first,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveChartSeries?>(
          'second',
          second,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveChartBand?>(
          'band',
          band,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveChartTarget?>(
          'target',
          target,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: null,
        ),
      );
  }
}

/// The chart's values, springing to each new list (the default spatial
/// spring): a list is compared by its contents, so a rebuild with equal
/// values does not restart the run.
/// The ring's band, as a share of its radius; and the room round it for the
/// picked part's arc to stand thicker.
/// Hands a chart's "Show data table" down to the ui_core chart under it.
class _ShowTable extends InheritedWidget {
  const _ShowTable({required this.show, required super.child});

  final VoidCallback show;

  static VoidCallback? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShowTable>()?.show;

  @override
  bool updateShouldNotify(_ShowTable old) => old.show != show;
}

/// A chart with its values as a table under it, in an
/// [ExpressiveDisclosure] titled "Show data table": shown when [toggle]
/// asks for it or a screen reader's action opened it. The chart keeps its
/// state (the reading it was on) as the table opens.
class _WithTable extends StatefulWidget {
  const _WithTable({
    required this.chart,
    required this.table,
    required this.toggle,
  });

  final Widget Function(VoidCallback showTable) chart;
  final Widget Function() table;
  final bool toggle;

  @override
  State<_WithTable> createState() => _WithTableState();
}

class _WithTableState extends State<_WithTable> {
  var _open = false;

  void _show() => setState(() => _open = true);

  // The chart's own subtree, kept (its pick, its focus) as it moves into
  // the column when the table opens.
  final GlobalKey _chart = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final chart = KeyedSubtree(key: _chart, child: widget.chart(_show));
    // Alone while no table shows, so a chart in a box of fixed height still
    // gives way inside it.
    if (!widget.toggle && !_open) return chart;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Flexible(child: chart),
        if (widget.toggle || _open) ...<Widget>[
          const SizedBox(height: ExpressiveSpacing.s8),
          ExpressiveDisclosure(
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            expanded: _open,
            onExpansionChanged: (bool open) => setState(() => _open = open),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: widget.table(),
            ),
          ),
        ],
      ],
    );
  }
}

/// A cell of a chart's table, as [ExpressiveTable] rules its rows: heads in
/// `labelLarge` and `onSurfaceVariant`, cells in the list item's type,
/// figures at the end in tabular widths, rows on `outlineVariant` rules.
Widget _tableCell(BuildContext context, RawChartTableCellDetails cell) {
  final t = context.expressiveTheme;
  final figures = cell.column > 0;
  final style = cell.isHeader
      ? t.type
            .of(ExpressiveTypeKey.labelLarge)
            .copyWith(color: t.colors.onSurfaceVariant)
      : t.type
            .of(ExpressiveListTokens.itemLabelTextFont)
            .copyWith(
              color: t.colors.onSurface,
              fontFeatures: figures
                  ? const <FontFeature>[FontFeature.tabularFigures()]
                  : null,
            );
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: t.colors.outlineVariant)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ExpressiveSpacing.s16,
        vertical: ExpressiveSpacing.s12,
      ),
      child: Text(
        cell.text,
        textAlign: figures ? TextAlign.end : TextAlign.start,
        style: style,
      ),
    ),
  );
}

const double _ringBand = 0.26;
const double _ringGrow = ExpressiveSpacing.s6;

/// The words in a ring's hole: drawn smaller, whole, where the text size or
/// a small chart would carry them onto the ring.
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

/// A donut's ring as ui_core lays it out: one round-capped arc per part,
/// 4dp apart, from 12 o'clock the way the reader reads; the picked part's
/// arc thicker, ringed in focus while the chart's focus shows.
class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.pie, required this.colors, this.focus});

  final RawPieChartDetails pie;
  final List<Color> colors;
  final Color? focus;

  @override
  void paint(Canvas canvas, Size size) {
    if (pie.radius <= 0) return;
    final stroke = pie.radius - pie.holeRadius;
    final mid = pie.holeRadius + stroke / 2;
    final rect = Rect.fromCircle(center: pie.centre, radius: mid);
    // The gap between parts, as an angle; round ends reach into it by half
    // the stroke on each side.
    final gap = (ExpressiveSpacing.s4 + stroke) / mid;
    final parts = pie.slices.where((s) => s.sweepAngle.abs() > 0).length;
    // The part drawn picked: ui_core's pick, or while the keys' focus shows
    // before the first arrow, the first.
    final lit =
        pie.active ??
        (focus == null
            ? null
            : pie.slices.indexWhere((s) => s.sweepAngle.abs() > 0));
    (double, double, bool)? ringed;
    for (final (i, slice) in pie.slices.indexed) {
      final sweep = slice.sweepAngle;
      if (sweep == 0) continue;
      final sign = sweep.sign;
      final drawn = parts > 1 ? math.max(0.0, sweep.abs() - gap) : sweep.abs();
      if (drawn <= 0) continue;
      final picked = i == lit;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = picked ? stroke + _ringGrow * 2 : stroke
        ..strokeCap = parts == 1 ? StrokeCap.butt : StrokeCap.round;
      final from = slice.startAngle + (parts > 1 ? sign * gap / 2 : 0);
      canvas.drawArc(rect, from, sign * drawn, false, paint);
      if (picked && focus != null) {
        ringed = (from, sign * drawn, parts == 1);
      }
    }
    // The focus ring round the part the keys are on, its offset out from
    // the grown arc's edge, round where the arc's ends are round.
    if ((focus, ringed) case (
      final ring?,
      (final from, final sweep, final whole)?,
    )) {
      final half =
          stroke / 2 +
          _ringGrow +
          ExpressiveFocusRing.offset +
          ExpressiveFocusRing.thickness / 2;
      final pen = Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = ExpressiveFocusRing.thickness;
      if (whole) {
        canvas
          ..drawCircle(pie.centre, mid + half, pen)
          ..drawCircle(pie.centre, math.max(0, mid - half), pen);
      } else {
        Offset at(double angle, double radius) =>
            pie.centre + Offset(math.cos(angle), math.sin(angle)) * radius;
        final end = from + sweep;
        final cw = sweep > 0;
        canvas.drawPath(
          Path()
            ..moveTo(at(from, mid + half).dx, at(from, mid + half).dy)
            ..arcTo(
              Rect.fromCircle(center: pie.centre, radius: mid + half),
              from,
              sweep,
              false,
            )
            ..arcToPoint(
              at(end, math.max(0, mid - half)),
              radius: Radius.circular(half),
              clockwise: cw,
            )
            ..arcTo(
              Rect.fromCircle(
                center: pie.centre,
                radius: math.max(0, mid - half),
              ),
              end,
              -sweep,
              false,
            )
            ..arcToPoint(
              at(from, mid + half),
              radius: Radius.circular(half),
              clockwise: cw,
            )
            ..close(),
          pen,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.pie != pie || !listEquals(old.colors, colors) || old.focus != focus;
}

class _ChartValues extends StatelessWidget {
  const _ChartValues({required this.values, required this.builder});

  final List<double> values;
  final Widget Function(List<double> shown) builder;

  @override
  Widget build(BuildContext context) => ExpressiveSpringTween<_Values>(
    value: _Values(values),
    motion: ExpressiveMotionKey.defaultSpatial,
    lerp: (a, b, t) => _Values(ExpressiveChart._lerp(a.list, b.list, t)),
    builder: (context, shown, _) => builder(shown.list),
  );
}

/// How touches reach a chart that names none: a card that opens on a tap
/// gets the tap, a page that swipes sideways gets the swipe.
RawChartInteraction _interactionIn(
  BuildContext context,
  RawChartInteraction? given,
) {
  if (given != null) return given;
  for (var s = Scrollable.maybeOf(context); s != null;) {
    if (axisDirectionToAxis(s.axisDirection) == Axis.horizontal) {
      return RawChartInteraction.hoverOnly;
    }
    s = Scrollable.maybeOf(s.context);
  }
  return ExpressiveCardTaps.of(context)
      ? RawChartInteraction.dragOnly
      : RawChartInteraction.tapAndDrag;
}

/// A live chart under the pointer Material shows over what a click acts on:
/// the hand, as over a slider, since a click there picks a value.
Widget _live(Widget chart) =>
    MouseRegion(cursor: SystemMouseCursors.click, child: chart);

/// A list of values with value equality.
@immutable
class _Values {
  const _Values(this.list);

  final List<double> list;

  @override
  bool operator ==(Object other) {
    if (other is! _Values || other.list.length != list.length) return false;
    for (var i = 0; i < list.length; i++) {
      if (other.list[i] != list[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(list);
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.direction,
    required this.kind,
    required this.values,
    required this.highlight,
    required this.gap,
    required this.stroke,
    required this.bar,
    required this.accent,
    required this.area,
    required this.ground,
    required this.baseline,
    required this.zero,
    required this.ruleWidth,
    this.target,
    this.targetColor = expressiveTransparent,
    this.focus,
  });

  final TextDirection direction;
  final ExpressiveChartType kind;
  final List<double> values;
  final int? highlight;
  final double gap;
  final double stroke;

  /// A bar at rest: a lighter tone of [accent].
  final Color bar;

  /// The highlighted (or picked) bar, and a line.
  final Color accent;
  final Color area;
  final Color ground;
  final Color baseline;

  /// A zero's stub: a small pill on the baseline.
  final Color zero;
  final double ruleWidth;

  /// The bars' goal, dotted across them; none when null.
  final double? target;
  final Color targetColor;

  /// The focus ring round the highlighted mark (or the plot, with none),
  /// while the chart's focus shows; none when null.
  final Color? focus;

  /// A step's centre: each of [count] steps in an equal share of [width],
  /// its column [gap] narrower, mirrored right to left.
  static double centreOf(
    int i,
    int count,
    double width,
    double gap,
    TextDirection direction,
  ) {
    final slot = width / count;
    final at = direction == TextDirection.rtl ? count - 1 - i : i;
    return slot * (at + 0.5);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final peak = values.fold<double>(target ?? 0, (a, b) => a > b ? a : b);
    final top = peak <= 0 ? 1.0 : peak;
    final count = values.length;
    final column = math.min(_barMost, math.max(0.0, size.width / count - gap));
    double centre(int i) => centreOf(i, count, size.width, gap, direction);
    // A line at its peak stays inside, its stroke and its marker with it.
    final most = kind == ExpressiveChartType.bar
        ? size.height
        : math.max(0.0, size.height - stroke * 2);
    double height(double v) => (v.clamp(0, top) / top) * most;
    Rect? marked;

    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()
        ..color = baseline
        ..strokeWidth = ruleWidth,
    );

    switch (kind) {
      case ExpressiveChartType.bar:
        if (target case final goal? when goal > 0) {
          final at = size.height - height(goal);
          final dot = Paint()..color = targetColor;
          for (var dx = 0.0; dx <= size.width + 0.5; dx += _targetPitch) {
            canvas.drawCircle(Offset(dx, at), _targetDot, dot);
          }
        }
        for (var i = 0; i < count; i++) {
          final h = height(values[i]);
          final left = centre(i) - column / 2;
          if (h <= 0) {
            // A zero: a small pill on the baseline, so the step reads as
            // counted, not missing.
            final stub = Rect.fromLTWH(
              left + column / 4,
              size.height - _zeroStub - ruleWidth,
              column / 2,
              _zeroStub,
            );
            canvas.drawRRect(
              RRect.fromRectAndRadius(stub, const Radius.circular(_zeroStub)),
              Paint()..color = i == highlight ? accent : zero,
            );
            if (i == highlight) marked = stub;
            continue;
          }
          // Every corner rounded, as Expressive's shapes are, to the large
          // corner at most and never past half the bar, so a short bar
          // stays a pill and a tall one a column, never a dome.
          final radius = Radius.circular(
            math.min(_barCorner, math.min(column, h) / 2),
          );
          final rect = Rect.fromLTWH(left, size.height - h, column, h);
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, radius),
            Paint()..color = i == highlight ? accent : bar,
          );
          if (i == highlight) marked = rect;
        }
      case ExpressiveChartType.line:
      case ExpressiveChartType.paired:
      // A donut has a painter of its own.
      case ExpressiveChartType.donut:
        final line = Path();
        for (var i = 0; i < count; i++) {
          final y = size.height - height(values[i]);
          if (i == 0) {
            line.moveTo(centre(i), y);
          } else {
            line.lineTo(centre(i), y);
          }
        }
        final fill = Path.from(line)
          ..lineTo(centre(count - 1), size.height)
          ..lineTo(centre(0), size.height)
          ..close();
        canvas
          ..drawPath(fill, Paint()..color = area)
          ..drawPath(
            line,
            Paint()
              ..color = accent
              ..style = PaintingStyle.stroke
              ..strokeWidth = stroke
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round,
          );
        final at = highlight;
        if (at != null && at >= 0 && at < count) {
          final point = Offset(centre(at), size.height - height(values[at]));
          // The marker: a dot of twice the stroke's width, ringed in the
          // background so it reads over the line.
          canvas
            ..drawCircle(point, stroke * 2, Paint()..color = ground)
            ..drawCircle(point, stroke * 1.5, Paint()..color = accent);
          marked = Rect.fromCircle(center: point, radius: stroke * 1.5);
        }
    }
    if (focus case final ring?) {
      final round = marked != null && kind != ExpressiveChartType.bar;
      expressivePaintFocusRing(
        canvas,
        marked ?? Offset.zero & size,
        round
            ? const CircleBorder()
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  marked == null
                      ? ExpressiveShapeTokens.cornerValueSmall
                      : math.min(_barCorner, marked.shortestSide / 2),
                ),
              ),
        color: ring,
        thickness: ExpressiveFocusRing.thickness,
        offset: ExpressiveFocusRing.offset,
        textDirection: direction,
      );
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.direction != direction ||
      old.kind != kind ||
      old.highlight != highlight ||
      old.gap != gap ||
      old.stroke != stroke ||
      old.bar != bar ||
      old.accent != accent ||
      old.area != area ||
      old.ground != ground ||
      old.baseline != baseline ||
      old.zero != zero ||
      old.ruleWidth != ruleWidth ||
      old.target != target ||
      old.targetColor != targetColor ||
      old.focus != focus ||
      _Values(old.values) != _Values(values);
}

/// Holds the step a chart has picked, for what stands outside the chart
/// (its labels) to light it too.
class _Picking extends StatefulWidget {
  const _Picking({required this.builder});

  final Widget Function(
    BuildContext context,
    int? picked,
    ValueChanged<int?> pick,
  )
  builder;

  @override
  State<_Picking> createState() => _PickingState();
}

class _PickingState extends State<_Picking> {
  int? _picked;

  void _pick(int? i) {
    if (i != _picked && mounted) setState(() => _picked = i);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _picked, _pick);
}

/// A bar's width at most, so a few bars stand as columns, not slabs.
const double _barMost = ExpressiveSpacing.s48;

/// A bar's corner at most: Material's large corner.
const double _barCorner = ExpressiveShapeTokens.cornerValueLarge;

/// A zero's stub: its height, and its corner.
const double _zeroStub = ExpressiveSpacing.s4;

/// The picked step's value in a plain tooltip's `inverseSurface` pill,
/// centred over [centre] and standing clear above [top] (in the chart's
/// box, [width] wide), pulled in from the box's ends.
class _ValuePill extends StatelessWidget {
  const _ValuePill({
    required this.words,
    required this.centre,
    required this.top,
    required this.width,
  });

  final String words;
  final double centre;
  final double top;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    return Positioned(
      left: 0,
      right: 0,
      top: math.max(0, top - ExpressiveSpacing.s32 - ExpressiveSpacing.s4),
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Align(
            alignment: Alignment(
              width <= 0 ? 0 : (centre / width).clamp(0.0, 1.0) * 2 - 1,
              0,
            ),
            child: ExpressiveSurface(
              shape: theme.shapes.extraSmall,
              color: theme.colors.inverseSurface,
              contentColor: theme.colors.inverseOnSurface,
              padding: const EdgeInsets.symmetric(
                horizontal: ExpressiveSpacing.s8,
                vertical: ExpressiveSpacing.s4,
              ),
              child: Text(
                words,
                maxLines: 1,
                style: theme.type.bodySmall.copyWith(
                  color: theme.colors.inverseOnSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The scaled axis
// ---------------------------------------------------------------------------

/// The x labels a chart keeps of [ticks] ([ExpressiveChartLabels.sparse]):
/// all of them when they fit; otherwise every k-th, counted back from the
/// last, k the smallest step at which no two labels come closer than [gap]
/// and at most [most] remain. [ticks] are evenly spaced, [widths] their
/// label widths and [scale] logical pixels a unit of the span.
@visibleForTesting
List<int> expressiveSparseTicks(
  List<ExpressiveChartTick> ticks,
  List<double> widths, {
  required double scale,
  double gap = ExpressiveSpacing.s8,
  int most = 7,
}) {
  if (ticks.length < 2) {
    return <int>[for (var i = 0; i < ticks.length; i++) i];
  }
  final spacing = (ticks[1].at - ticks[0].at).abs() * scale;
  final widest = widths.reduce(math.max);
  var k = spacing <= 0
      ? ticks.length
      : math.max(1, ((widest + gap) / spacing).ceil());
  while ((ticks.length + k - 1) ~/ k > most) {
    k++;
  }
  return <int>[for (var i = ticks.length - 1; i >= 0; i -= k) i].reversed
      .toList();
}

/// One series as the scaled painter draws it.
@immutable
class _Line {
  const _Line({
    required this.xs,
    required this.ys,
    required this.color,
    required this.dashed,
    this.colors = const <Color?>[],
  });

  final List<double> xs;
  final List<double> ys;
  final Color color;
  final bool dashed;

  /// Each point's own colour, or null for the line's.
  final List<Color?> colors;

  /// Point [i]'s colour.
  Color at(int i) => (i < colors.length ? colors[i] : null) ?? color;

  /// Whether any point wears its own colour.
  bool get tinted => colors.any((c) => c != null);

  @override
  bool operator ==(Object other) =>
      other is _Line &&
      listEquals(other.xs, xs) &&
      listEquals(other.ys, ys) &&
      other.color == color &&
      other.dashed == dashed &&
      listEquals(other.colors, colors);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(xs),
    Object.hashAll(ys),
    color,
    dashed,
    Object.hashAll(colors),
  );
}

/// A target's dots: their radius and the distance between their centres.
const double _targetDot = ExpressiveSpacing.s2 / 2 + ExpressiveSpacing.s2 / 4;
const double _targetPitch = ExpressiveSpacing.s4 + ExpressiveSpacing.s2;

/// A scaled series' stroke: the count line's track thickness, round
/// capped, Expressive's weight for a line that carries the page.
const double _seriesStroke = ExpressiveSpacing.s4;

/// A band's corner: Material's small step, enough to soften the band
/// without rounding off the range it marks at the plot's ends.
const double _bandCorner = ExpressiveShapeTokens.cornerValueSmall;

/// Each series' point shape, from Material's shape library: the first a
/// circle, the second a diamond, so two series part by shape as well as
/// colour and dash.
const List<ExpressiveMaterialShape> _pointShapes = <ExpressiveMaterialShape>[
  ExpressiveMaterialShape.circle,
  ExpressiveMaterialShape.diamond,
];

/// A point's radius, and the clear ring around it that parts it from the
/// line.
const double _pointRadius = ExpressiveSpacing.s6;
const double _pointGap = ExpressiveSpacing.s2;

/// A dash's length and the gap after it, between the round caps' centres:
/// pill dashes, each cap reaching half the stroke past its end.
const double _dashOn = ExpressiveSpacing.s4;
const double _dashOff = ExpressiveSpacing.s10;

/// Points are drawn while a series' points stand this far apart on
/// average, or farther; denser, the line and its dash carry the series.
const double _pointsFrom = ExpressiveSpacing.s20;

/// Strokes [path] solid or in dashes.
void _strokeSeries(
  Canvas canvas,
  Path path,
  Color color,
  double width, {
  required bool dashed,
}) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  if (!dashed) {
    canvas.drawPath(path, paint);
    return;
  }
  for (final metric in path.computeMetrics()) {
    for (var d = 0.0; d < metric.length; d += _dashOn + _dashOff) {
      canvas.drawPath(
        metric.extractPath(d, math.min(d + _dashOn, metric.length)),
        paint,
      );
    }
  }
}

/// A series point at [at]: the line cleared around it, then the series'
/// library shape ([_pointShapes]; the second series' when [second]),
/// filled. Paint inside a layer, so the clearing takes only the series'
/// own line.
void _drawPoint(
  Canvas canvas,
  Offset at,
  Color color, {
  required bool second,
  double stroke = ExpressiveSpacing.s2,
}) {
  final shape = ExpressiveMaterialShapeBorder(_pointShapes[second ? 1 : 0]);
  canvas.drawPath(
    shape.getOuterPath(
      Rect.fromCircle(center: at, radius: _pointRadius + _pointGap),
    ),
    Paint()..blendMode = BlendMode.clear,
  );
  canvas.drawPath(
    shape.getOuterPath(Rect.fromCircle(center: at, radius: _pointRadius)),
    Paint()..color = color,
  );
}

class _ScaledChartPainter extends CustomPainter {
  _ScaledChartPainter({
    required this.lines,
    required this.axis,
    required this.reader,
    required this.span,
    required this.ticks,
    required this.labels,
    required this.emptyLabel,
    required this.firstX,
    required this.band,
    required this.bandColor,
    required this.target,
    required this.targetColor,
    required this.highlightFill,
    required this.highlightStyle,
    required this.area,
    required this.highlight,
    this.highlightTick,
    required this.grid,
    required this.ruleWidth,
    required this.pointStroke,
    required this.labelStyle,
    required this.stroke,
    required this.textScaler,
    required this.textDirection,
    this.active,
    this.focus,
    this.pill,
    this.guide = expressiveTransparent,
    this.pillFill = expressiveTransparent,
    this.pillStyle,
  });

  /// The picked point: its series and its index.
  final (int, int)? active;

  /// The focus ring round the picked point (or the plot), while the chart's
  /// focus shows; none when null.
  final Color? focus;

  /// The picked point's words, in a pill over it; none when null.
  final String? pill;

  /// The picked step's rule.
  final Color guide;

  /// The pill's fill and its words' style.
  final Color pillFill;
  final TextStyle? pillStyle;

  final List<_Line> lines;
  final ExpressiveChartAxis axis;

  /// The reader's digits and separators, for [axis]'s values.
  final RawWidgetsLocalizations reader;
  final double span;
  final List<ExpressiveChartTick> ticks;
  final ExpressiveChartLabels labels;
  final String? emptyLabel;
  final double? firstX;
  final (double, double)? band;
  final Color bandColor;
  final double? target;
  final Color targetColor;
  final Color highlightFill;
  final TextStyle highlightStyle;
  final Color? area;
  final int? highlight;

  /// The tick under [highlight]'s point, whose label a plain chart pills.
  final int? highlightTick;
  final Color grid;
  final double ruleWidth;
  final double pointStroke;
  final TextStyle labelStyle;
  final double stroke;
  final TextScaler textScaler;
  final TextDirection textDirection;

  /// The labels one paint laid out, disposed when it is done.
  final List<TextPainter> _made = <TextPainter>[];

  TextPainter _label(String text, {double? maxWidth, TextStyle? style}) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style ?? labelStyle),
      textAlign: TextAlign.center,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout(maxWidth: maxWidth ?? double.infinity);
    _made.add(painter);
    return painter;
  }

  @override
  void paint(Canvas canvas, Size size) {
    try {
      _paint(canvas, size);
    } finally {
      for (final painter in _made) {
        painter.dispose();
      }
      _made.clear();
    }
  }

  /// Lays out the labels and the plot in [size]; the labels are disposed
  /// with the paint's.
  ({
    Rect plot,
    List<TextPainter> yLabels,
    List<TextPainter> xLabels,
    double xLabelTop,
  })
  _layout(Size size) {
    final rtl = textDirection == TextDirection.rtl;
    final sparkline = labels == ExpressiveChartLabels.none;
    final plain = labels == ExpressiveChartLabels.plain;
    final inset = _pointRadius + _pointGap;
    final Rect plot;
    final yLabels = <TextPainter>[];
    final xLabels = <TextPainter>[];
    var xLabelTop = 0.0;
    final gridValues = axis.lines;
    if (sparkline) {
      plot = Rect.fromLTRB(
        inset,
        inset,
        size.width - inset,
        size.height - inset,
      );
    } else if (plain) {
      // A card's trend: the points' labels under them, each (today's on
      // its pill) centred on its point, and no y axis.
      xLabels.addAll(<TextPainter>[
        for (var i = 0; i < ticks.length; i++)
          _label(
            ticks[i].label,
            style: i == highlightTick ? highlightStyle : null,
          ),
      ]);
      final lineHeight = xLabels.isEmpty
          ? 0.0
          : xLabels.map((p) => p.height).reduce(math.max);
      xLabelTop = ExpressiveSpacing.s8;
      final pill = xLabels.isEmpty
          ? inset
          : xLabels.map((p) => p.width).reduce(math.max) / 2 +
                ExpressiveSpacing.s6;
      final side = math.max(inset, pill);
      plot = Rect.fromLTRB(
        side,
        inset,
        size.width - side,
        size.height - xLabelTop - lineHeight - ExpressiveSpacing.s2,
      );
    } else {
      yLabels.addAll(<TextPainter>[
        for (final v in gridValues) _label(axis.format(v, reader)),
      ]);
      final gutter =
          yLabels.map((p) => p.width).reduce(math.max) + ExpressiveSpacing.s8;
      // Every y label centres on its line, the lowest too, so the axis
      // reads as evenly spaced as its values; the x labels sit below the
      // lowest one's lower half, clear of it.
      final lineHeight = yLabels.first.height;
      xLabelTop = lineHeight / 2 + ExpressiveSpacing.s4;
      final xBand = xLabelTop + lineHeight;
      xLabels.addAll(<TextPainter>[for (final t in ticks) _label(t.label)]);
      // Room at the end for the last label to centre under its point.
      final endRoom = xLabels.isEmpty
          ? inset
          : math.max(inset, xLabels.last.width / 2);
      plot = Rect.fromLTRB(
        rtl ? endRoom : gutter,
        math.max(inset, lineHeight / 2),
        size.width - (rtl ? gutter : endRoom),
        size.height - xBand,
      );
    }
    return (
      plot: plot,
      yLabels: yLabels,
      xLabels: xLabels,
      xLabelTop: xLabelTop,
    );
  }

  /// The plot's rectangle in [size], for ui_core's chart to pick over.
  Rect plotFor(Size size) {
    try {
      return _layout(size).plot;
    } finally {
      for (final painter in _made) {
        painter.dispose();
      }
      _made.clear();
    }
  }

  void _paint(Canvas canvas, Size size) {
    final rtl = textDirection == TextDirection.rtl;
    final sparkline = labels == ExpressiveChartLabels.none;
    final plain = labels == ExpressiveChartLabels.plain;
    final gridValues = axis.lines;
    final (:plot, :yLabels, :xLabels, :xLabelTop) = _layout(size);
    if (plot.width <= 0 || plot.height <= 0) return;
    final range = axis.max - axis.min;
    double y(double v) =>
        plot.bottom - (range <= 0 ? 0.5 : (v - axis.min) / range) * plot.height;
    double x(double at) => span <= 0
        ? plot.center.dx
        : rtl
        ? plot.right - plot.width * at / span
        : plot.left + plot.width * at / span;

    if (band case (final low, final high)) {
      // On the small corner (8dp, or half the band when thinner):
      // the band is a shape on the plot, as Expressive draws a container.
      final rect = Rect.fromLTRB(plot.left, y(high), plot.right, y(low));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(math.min(_bandCorner, rect.shortestSide.abs() / 2)),
        ),
        Paint()..color = bandColor,
      );
    }

    if (target case final goal?) {
      final at = y(goal);
      final dot = Paint()..color = targetColor;
      for (var dx = plot.left; dx <= plot.right + 0.5; dx += _targetPitch) {
        canvas.drawCircle(Offset(dx, at), _targetDot, dot);
      }
    }

    if (plain) {
      for (var i = 0; i < xLabels.length; i++) {
        final label = xLabels[i];
        final centre = x(ticks[i].at);
        final top = plot.bottom + xLabelTop;
        if (i == highlightTick) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(centre, top + label.height / 2),
                width: label.width + ExpressiveSpacing.s8,
                height: label.height + ExpressiveSpacing.s2,
              ),
              const Radius.circular(ExpressiveSpacing.s4),
            ),
            Paint()..color = highlightFill,
          );
        }
        label.paint(canvas, Offset(centre - label.width / 2, top));
      }
    }

    // The stretch before the first point, said in words; the gridlines
    // part around them rather than a background being painted under them, so
    // the chart sits on any container.
    Rect? note;
    TextPainter? notePainter;
    if (!sparkline && emptyLabel != null && firstX != null && firstX! > 0) {
      final first = x(firstX!);
      final start = rtl ? first : plot.left;
      final end = rtl ? plot.right : first;
      final room = end - start - ExpressiveSpacing.s8;
      final label = room > ExpressiveSpacing.s40
          ? _label(emptyLabel!, maxWidth: room)
          : null;
      // At most two lines: a note broken word by word down a narrow
      // stretch reads as debris on the plot, so it gives way.
      if (label != null && label.computeLineMetrics().length <= 2) {
        notePainter = label;
        final at = Offset(
          start + (end - start - notePainter.width) / 2,
          plot.center.dy - notePainter.height / 2,
        );
        note = (at & notePainter.size).inflate(ExpressiveSpacing.s4);
      }
    }

    if (!sparkline && !plain) {
      final gridPaint = Paint()
        ..color = grid
        ..strokeWidth = ruleWidth;
      final centres = <double>[];
      canvas.save();
      if (note != null) {
        canvas.clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(Offset.zero & size)
            ..addRect(note),
        );
      }
      for (var i = 0; i < gridValues.length; i++) {
        final at = y(gridValues[i]);
        canvas.drawLine(
          Offset(plot.left, at),
          Offset(plot.right, at),
          gridPaint,
        );
      }
      canvas.restore();
      // A label at each line, or at every second, third... where large text
      // would close them up.
      final pitch = gridValues.length < 2
          ? double.infinity
          : (y(gridValues[1]) - y(gridValues[0])).abs();
      final every = pitch <= 0
          ? gridValues.length
          : math.max(1, (yLabels.first.height / pitch).ceil());
      for (var i = 0; i < gridValues.length; i++) {
        final at = y(gridValues[i]);
        final label = yLabels[i];
        final top = at - label.height / 2;
        centres.add(top + label.height / 2);
        if (i % every != 0) continue;
        label.paint(
          canvas,
          Offset(
            rtl
                ? plot.right + ExpressiveSpacing.s8
                : plot.left - ExpressiveSpacing.s8 - label.width,
            top,
          ),
        );
      }
      // A measure's axis: its labels stand as evenly apart as its values,
      // or the axis reads as non-linear.
      assert(() {
        for (var i = 2; i < centres.length; i++) {
          final a = centres[i - 1] - centres[i - 2];
          final b = centres[i] - centres[i - 1];
          if ((a - b).abs() > 0.5) return false;
        }
        return true;
      }(), 'ExpressiveChart: the y labels are not evenly spaced ($centres).');
      notePainter?.paint(canvas, note!.deflate(ExpressiveSpacing.s4).topLeft);

      // The x labels: the kept ones, placed from the last back, so a label
      // pulled in from an edge never crowds its neighbour (the neighbour
      // gives way; the last never does).
      final kept = labels == ExpressiveChartLabels.sparse
          ? expressiveSparseTicks(ticks, <double>[
              for (final p in xLabels) p.width,
            ], scale: span <= 0 ? plot.width : plot.width / span)
          : <int>[for (var i = 0; i < ticks.length; i++) i];
      var limit = rtl
          ? -ExpressiveSpacing.s8
          : size.width + ExpressiveSpacing.s8;
      for (final i in kept.reversed) {
        final label = xLabels[i];
        final left = (x(ticks[i].at) - label.width / 2)
            .clamp(0.0, math.max(0.0, size.width - label.width))
            .toDouble();
        if (rtl
            ? left < limit + ExpressiveSpacing.s8
            : left + label.width > limit - ExpressiveSpacing.s8) {
          continue;
        }
        label.paint(canvas, Offset(left, plot.bottom + xLabelTop));
        limit = rtl ? left + label.width : left;
      }
    }

    final most = lines.fold<int>(0, (n, line) => math.max(n, line.xs.length));
    final dots = most < 2 || plot.width / (most - 1) >= _pointsFrom;
    for (final line in lines) {
      if (line.xs.isEmpty) continue;
      final path = Path();
      for (var i = 0; i < line.xs.length; i++) {
        final p = Offset(x(line.xs[i]), y(line.ys[i]));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      if (area case final fill? when line.xs.length > 1) {
        canvas.drawPath(
          Path.from(path)
            ..lineTo(x(line.xs.last), y(axis.min))
            ..lineTo(x(line.xs.first), y(axis.min))
            ..close(),
          Paint()..color = fill,
        );
      }
      canvas.saveLayer(Offset.zero & size, Paint());
      if (line.tinted && !line.dashed) {
        // Each segment in the colour of the point it ends at.
        for (var i = 1; i < line.xs.length; i++) {
          _strokeSeries(
            canvas,
            Path()
              ..moveTo(x(line.xs[i - 1]), y(line.ys[i - 1]))
              ..lineTo(x(line.xs[i]), y(line.ys[i])),
            line.at(i),
            stroke,
            dashed: false,
          );
        }
      } else {
        _strokeSeries(canvas, path, line.color, stroke, dashed: line.dashed);
      }
      if (dots && !sparkline) {
        for (var i = 0; i < line.xs.length; i++) {
          _drawPoint(
            canvas,
            Offset(x(line.xs[i]), y(line.ys[i])),
            line.at(i),
            second: line.dashed,
            stroke: pointStroke,
          );
        }
      } else if (sparkline || highlight != null) {
        // A sparkline marks where it ends; a line its highlighted point.
        final i = sparkline ? line.xs.length - 1 : highlight!;
        if (i >= 0 && i < line.xs.length) {
          _drawPoint(
            canvas,
            Offset(x(line.xs[i]), y(line.ys[i])),
            line.at(i),
            second: line.dashed,
            stroke: pointStroke,
          );
        }
      }
      canvas.restore();
    }

    if (sparkline) return;
    final pick = active;
    if (pick != null &&
        pick.$1 < lines.length &&
        pick.$2 < lines[pick.$1].xs.length) {
      final line = lines[pick.$1];
      final at = Offset(x(line.xs[pick.$2]), y(line.ys[pick.$2]));
      // The picked step's rule, its point grown, and its value in a plain
      // tooltip's pill above it.
      canvas.drawLine(
        Offset(at.dx, plot.top),
        Offset(at.dx, plot.bottom),
        Paint()
          ..color = guide
          ..strokeWidth = ruleWidth,
      );
      final shape = ExpressiveMaterialShapeBorder(
        _pointShapes[line.dashed ? 1 : 0],
      );
      final grown = Rect.fromCircle(center: at, radius: _pointRadius * 1.4);
      canvas.drawPath(
        shape.getOuterPath(grown),
        Paint()..color = line.at(pick.$2),
      );
      if (pill case final words?) {
        final text = _label(words, style: pillStyle);
        final box = Size(
          text.width + ExpressiveSpacing.s8 * 2,
          text.height + ExpressiveSpacing.s4 * 2,
        );
        var top = grown.top - ExpressiveSpacing.s8 - box.height;
        if (top < 0) top = grown.bottom + ExpressiveSpacing.s8;
        final left = (at.dx - box.width / 2)
            .clamp(0.0, math.max(0.0, size.width - box.width))
            .toDouble();
        final rect = Offset(left, top) & box;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect,
            const Radius.circular(ExpressiveShapeTokens.cornerValueExtraSmall),
          ),
          Paint()..color = pillFill,
        );
        text.paint(
          canvas,
          rect.topLeft +
              const Offset(ExpressiveSpacing.s8, ExpressiveSpacing.s4),
        );
      }
      if (focus case final ring?) {
        expressivePaintFocusRing(
          canvas,
          grown,
          const CircleBorder(),
          color: ring,
          thickness: ExpressiveFocusRing.thickness,
          offset: ExpressiveFocusRing.offset,
          textDirection: textDirection,
        );
      }
    } else if (focus case final ring?) {
      expressivePaintFocusRing(
        canvas,
        Offset.zero & size,
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            ExpressiveShapeTokens.cornerValueSmall,
          ),
        ),
        color: ring,
        thickness: ExpressiveFocusRing.thickness,
        offset: ExpressiveFocusRing.offset,
        textDirection: textDirection,
      );
    }
  }

  @override
  bool shouldRepaint(_ScaledChartPainter old) =>
      !listEquals(old.lines, lines) ||
      old.axis != axis ||
      old.reader != reader ||
      old.span != span ||
      !listEquals(old.ticks, ticks) ||
      old.labels != labels ||
      old.emptyLabel != emptyLabel ||
      old.firstX != firstX ||
      old.band != band ||
      old.bandColor != bandColor ||
      old.target != target ||
      old.targetColor != targetColor ||
      old.highlightFill != highlightFill ||
      old.highlightStyle != highlightStyle ||
      old.area != area ||
      old.highlight != highlight ||
      old.highlightTick != highlightTick ||
      old.grid != grid ||
      old.ruleWidth != ruleWidth ||
      old.pointStroke != pointStroke ||
      old.labelStyle != labelStyle ||
      old.stroke != stroke ||
      old.textScaler != textScaler ||
      old.textDirection != textDirection ||
      old.active != active ||
      old.focus != focus ||
      old.pill != pill ||
      old.guide != guide ||
      old.pillFill != pillFill ||
      old.pillStyle != pillStyle;
}

/// The names under a plot, each centred in its column on one line: every one,
/// or every second, third... when they are wider than their columns, held
/// inside the row's sides, so none is cut or runs into the next.
class _FootNames extends StatelessWidget {
  const _FootNames({
    required this.names,
    required this.styleOf,
    required this.measure,
    this.keep = 0,
  });

  final List<String> names;
  final TextStyle Function(int index) styleOf;

  /// The widest of the names' styles, which sets how many stand.
  final TextStyle measure;

  /// The space between two names, and at a lone name's sides.
  static const double gap = ExpressiveSpacing.s4;

  /// The name that always stands: the thinning counts from it.
  final int keep;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The names are measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _measured(context),
  );

  Widget _measured(BuildContext context) {
    var height = 0.0;
    final widths = <double>[];
    for (final name in names) {
      final text = TextPainter(
        text: TextSpan(text: name, style: measure),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      widths.add(text.width);
      height = math.max(height, text.height);
      text.dispose();
    }
    // Its height stands without its width, so the chart answers a row that
    // asks its tiles how tall they are.
    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (_, box) => _names(box.maxWidth, widths)),
    );
  }

  Widget _names(double width, List<double> widths) {
    final column = width / math.max(1, names.length);
    Text text(int i) => Text(
      names[i],
      textAlign: TextAlign.center,
      maxLines: 1,
      softWrap: false,
      style: styleOf(i),
    );
    if (widths.every((w) => w + gap <= column)) {
      return Row(
        children: [
          for (var i = 0; i < names.length; i++) Expanded(child: text(i)),
        ],
      );
    }
    final starts = [
      for (final (i, w) in widths.indexed)
        ((i + 0.5) * column - w / 2)
            .clamp(0.0, math.max(0.0, width - w))
            .toDouble(),
    ];
    List<int> every(int step) => [
      for (
        var i = keep.clamp(0, names.length - 1) % step;
        i < names.length;
        i += step
      )
        i,
    ];
    bool clear(List<int> shown) {
      for (var j = 1; j < shown.length; j++) {
        final (a, b) = (shown[j - 1], shown[j]);
        if (starts[a] + widths[a] + gap > starts[b]) return false;
      }
      return true;
    }

    var step = 1;
    while (step < names.length && !clear(every(step))) {
      step++;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final i in every(step))
          PositionedDirectional(start: starts[i], top: 0, child: text(i)),
      ],
    );
  }
}

/// A legend entry: the series' own mark beside its name.
class _LegendEntry extends StatelessWidget {
  const _LegendEntry({
    required this.label,
    required this.style,
    required this.mark,
  });

  final String label;
  final TextStyle style;
  final _Legend mark;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: ExpressiveSpacing.s6,
    children: <Widget>[
      CustomPaint(
        // Long enough for a dash either side of a point, so a solid line
        // reads solid and a dashed one dashed.
        size: const Size(ExpressiveSpacing.s36, ExpressiveSpacing.s12),
        painter: mark,
      ),
      Flexible(child: Text(label, style: style)),
    ],
  );
}

/// A legend's mark: the series' line and point (solid and filled, or
/// dashed with a diamond), or a band's swatch.
class _Legend extends CustomPainter {
  const _Legend({
    required this.color,
    required this.dashed,
    this.swatch = false,
    this.edge,
    this.edgeStroke = 0,
    this.pointStroke = ExpressiveSpacing.s2,
  });

  final Color color;
  final bool dashed;
  final bool swatch;

  /// A swatch's hairline edge, so a band's tint reads on the background.
  final Color? edge;
  final double edgeStroke;
  final double pointStroke;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.center(Offset.zero);
    if (swatch) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: mid, width: size.height, height: size.height),
          const Radius.circular(ExpressiveSpacing.s2),
        ),
        Paint()..color = color,
      );
      if (edge case final edge?) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: mid,
              width: size.height,
              height: size.height,
            ).deflate(edgeStroke == 0 ? 0.5 : edgeStroke / 2),
            const Radius.circular(ExpressiveSpacing.s2),
          ),
          Paint()
            ..color = edge
            ..strokeWidth = edgeStroke
            ..style = PaintingStyle.stroke,
        );
      }
      return;
    }
    canvas.saveLayer(Offset.zero & size, Paint());
    // A dashed legend line starts on a dash centred under its point.
    final start = dashed ? mid.dx - _dashOn / 2 - (_dashOn + _dashOff) : 0.0;
    _strokeSeries(
      canvas,
      Path()
        ..moveTo(start, mid.dy)
        ..lineTo(size.width, mid.dy),
      color,
      _seriesStroke,
      dashed: dashed,
    );
    _drawPoint(canvas, mid, color, second: dashed, stroke: pointStroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Legend old) =>
      old.color != color ||
      old.dashed != dashed ||
      old.swatch != swatch ||
      old.edge != edge ||
      old.edgeStroke != edgeStroke ||
      old.pointStroke != pointStroke;
}

// ---------------------------------------------------------------------------
// The chart stems: one class per chart a developer reaches for by name, each
// an [ExpressiveChart] of one kind (the one API across looks names them
// `<Prefix>LineChart`, `<Prefix>BarChart`, ...). They draw exactly what that
// kind draws.
// ---------------------------------------------------------------------------

/// A line of a measure over time on an axis scaled to its data (pulse
/// 64–78 reads 60–80 by 5): a `primary` stroke, the [highlight] point
/// marked, gridlines at round steps, no area (an axis off zero would make
/// an area read as a quantity from zero). The x labels thin out to fit
/// (`sparse`). An [ExpressiveChart.line] on [ExpressiveChartDomain.data].
///
/// ```dart
/// ExpressiveLineChart(points: pulse, semanticLabel: 'Pulse this week, 64 to 78 beats a minute')
/// ```
class ExpressiveLineChart extends StatelessWidget {
  /// A line through [points].
  const ExpressiveLineChart({
    required this.points,
    this.highlight,
    this.aspectRatio = 2,
    this.semanticLabel,
    this.domain = const ExpressiveChartDomain.data(),
    this.labels = ExpressiveChartLabels.sparse,
    this.span,
    this.ticks,
    this.emptyLabel,
    this.band,
    this.target,
    this.color,
    this.style,
    this.loading = false,
    this.interaction,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The values, in order.
  final List<ExpressiveChartPoint> points;

  /// The point marked (today), if any.
  final int? highlight;

  /// The plot's width over its height.
  final double aspectRatio;

  /// What a screen reader says; every label and value when null.
  final String? semanticLabel;

  /// The y axis: scaled to the data by default.
  final ExpressiveChartDomain domain;

  /// Which x labels show.
  final ExpressiveChartLabels labels;

  /// The time the x axis spans, for points with an `at`.
  final double? span;

  /// The x labels of a timed axis.
  final List<ExpressiveChartTick>? ticks;

  /// What the empty stretch before the first point says.
  final String? emptyLabel;

  /// A usual range under the line.
  final ExpressiveChartBand? band;

  /// A goal's dotted line.
  final ExpressiveChartTarget? target;

  /// The series' colour; `primary` when null.
  final Color? color;

  /// Overrides of the chart's theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Whether the plot is a skeleton while the data loads.
  final bool loading;

  /// How a touch and a click reach the chart; null picks for where it
  /// stands ([ExpressiveChart.interaction]).
  final RawChartInteraction? interaction;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => ExpressiveChart.line(
    points: points,
    highlight: highlight,
    aspectRatio: aspectRatio,
    semanticLabel: semanticLabel,
    domain: domain,
    labels: labels,
    span: span,
    ticks: ticks,
    emptyLabel: emptyLabel,
    band: band,
    target: target,
    color: color,
    style: style,
    loading: loading,
    interaction: interaction,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveChartPoint>('points', points))
      ..add(IntProperty('highlight', highlight, defaultValue: null))
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: 2))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveChartDomain>(
          'domain',
          domain,
          defaultValue: const ExpressiveChartDomain.data(),
        ),
      )
      ..add(
        EnumProperty<ExpressiveChartLabels>(
          'labels',
          labels,
          defaultValue: ExpressiveChartLabels.sparse,
        ),
      )
      ..add(DoubleProperty('span', span, defaultValue: null))
      ..add(
        IterableProperty<ExpressiveChartTick>(
          'ticks',
          ticks,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('emptyLabel', emptyLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveChartBand?>(
          'band',
          band,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveChartTarget?>(
          'target',
          target,
          defaultValue: null,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: null,
        ),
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

/// A count over time as a line over a tonal area from zero: a `primary`
/// stroke over `primaryContainer`, the [highlight] point marked, every
/// label under its point; values spring to new heights. With [tooltip] a
/// pointer shows the point under it. An [ExpressiveChart.line] on
/// [ExpressiveChartDomain.zero].
///
/// ```dart
/// ExpressiveAreaChart(points: mood, highlight: 11, semanticLabel: 'Mood over two weeks')
/// ```
class ExpressiveAreaChart extends StatelessWidget {
  /// An area under [points].
  const ExpressiveAreaChart({
    required this.points,
    this.highlight,
    this.aspectRatio = 2,
    this.semanticLabel,
    this.target,
    this.style,
    this.loading = false,
    this.tooltip = false,
    this.interaction,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The values, in order.
  final List<ExpressiveChartPoint> points;

  /// The point marked (today), if any.
  final int? highlight;

  /// The plot's width over its height.
  final double aspectRatio;

  /// What a screen reader says; every label and value when null.
  final String? semanticLabel;

  /// A goal's dotted line.
  final ExpressiveChartTarget? target;

  /// Overrides of the chart's theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Whether the plot is a skeleton while the data loads.
  final bool loading;

  /// Whether a pointer shows the point under it.
  final bool tooltip;

  /// How a touch and a click reach the chart; null picks for where it
  /// stands ([ExpressiveChart.interaction]).
  final RawChartInteraction? interaction;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => ExpressiveChart.line(
    points: points,
    highlight: highlight,
    aspectRatio: aspectRatio,
    semanticLabel: semanticLabel,
    target: target,
    style: style,
    loading: loading,
    tooltip: tooltip,
    interaction: interaction,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveChartPoint>('points', points))
      ..add(IntProperty('highlight', highlight, defaultValue: null))
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: 2))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveChartTarget?>(
          'target',
          target,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(FlagProperty('tooltip', value: tooltip, ifTrue: 'tooltip'))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: null,
        ),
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

/// Counts as rounded bars, one per point: `outline` bars, the [highlight]
/// bar in `primary`, each label under its bar; an optional [target]
/// dotted across them; values spring to new heights. With [tooltip] a
/// pointer shows the bar under it. An [ExpressiveChart.bar].
///
/// ```dart
/// ExpressiveBarChart(points: week, highlight: 5, semanticLabel: 'Minutes read this week')
/// ```
class ExpressiveBarChart extends StatelessWidget {
  /// A bar for each of [points].
  const ExpressiveBarChart({
    required this.points,
    this.highlight,
    this.aspectRatio = 2,
    this.semanticLabel,
    this.target,
    this.style,
    this.loading = false,
    this.tooltip = false,
    this.interaction,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The values, in order.
  final List<ExpressiveChartPoint> points;

  /// The bar drawn in `primary` (today), if any.
  final int? highlight;

  /// The plot's width over its height.
  final double aspectRatio;

  /// What a screen reader says; every label and value when null.
  final String? semanticLabel;

  /// A goal's dotted line.
  final ExpressiveChartTarget? target;

  /// Overrides of the chart's theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Whether the plot is a skeleton while the data loads.
  final bool loading;

  /// Whether a pointer shows the bar under it.
  final bool tooltip;

  /// How a touch and a click reach the chart; null picks for where it
  /// stands ([ExpressiveChart.interaction]).
  final RawChartInteraction? interaction;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => ExpressiveChart.bar(
    points: points,
    highlight: highlight,
    aspectRatio: aspectRatio,
    semanticLabel: semanticLabel,
    target: target,
    style: style,
    loading: loading,
    tooltip: tooltip,
    interaction: interaction,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveChartPoint>('points', points))
      ..add(IntProperty('highlight', highlight, defaultValue: null))
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: 2))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveChartTarget?>(
          'target',
          target,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(FlagProperty('tooltip', value: tooltip, ifTrue: 'tooltip'))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: null,
        ),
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

/// Parts of a whole as a donut: each part an arc in its own colour
/// (`primary`, `tertiary`, `secondary`, `outline` in turn), 4dp apart, its
/// ends round, [centerValue] over [centerLabel] in the hole and a legend
/// of each part's value under it.
/// An [ExpressiveChart.donut].
///
/// ```dart
/// ExpressivePieChart(points: spend, centerValue: '2,420', centerLabel: 'Spent in March')
/// ```
class ExpressivePieChart extends StatelessWidget {
  /// A ring of [points].
  const ExpressivePieChart({
    required this.points,
    this.centerValue,
    this.centerLabel,
    this.aspectRatio = 1,
    this.semanticLabel,
    this.style,
    this.loading = false,
    this.interaction,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The parts, in order round the ring.
  final List<ExpressiveChartPoint> points;

  /// The total, in the hole.
  final String? centerValue;

  /// What the total is, under it.
  final String? centerLabel;

  /// The plot's width over its height.
  final double aspectRatio;

  /// What a screen reader says; every part and value when null.
  final String? semanticLabel;

  /// Overrides of the chart's theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Whether the plot is a skeleton while the data loads.
  final bool loading;

  /// How a touch and a click reach the chart; null picks for where it
  /// stands ([ExpressiveChart.interaction]).
  final RawChartInteraction? interaction;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => ExpressiveChart.donut(
    points: points,
    centerValue: centerValue,
    centerLabel: centerLabel,
    aspectRatio: aspectRatio,
    semanticLabel: semanticLabel,
    style: style,
    loading: loading,
    interaction: interaction,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveChartPoint>('points', points))
      ..add(StringProperty('centerValue', centerValue, defaultValue: null))
      ..add(StringProperty('centerLabel', centerLabel, defaultValue: null))
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: 1))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: null,
        ),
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

/// A trend at a glance, inline: a `primary` line on an axis scaled to its
/// data, with no labels, gridlines or baseline. Its row says what it is (a
/// screen reader hears the row, not the line). An [ExpressiveChart.line]
/// with [ExpressiveChartLabels.none].
///
/// ```dart
/// SizedBox(width: 88, height: 36, child: ExpressiveSparkline(points: pulse))
/// ```
class ExpressiveSparkline extends StatelessWidget {
  /// A trend through [points].
  const ExpressiveSparkline({
    required this.points,
    this.aspectRatio = 88 / 36,
    this.color,
    this.style,
    this.semanticLabel,
    super.key,
  });

  /// What a screen reader calls the line; it then hears each value in
  /// order after the name. Null leaves the line to its row's words, as
  /// decoration.
  final String? semanticLabel;

  /// The values, in order.
  final List<ExpressiveChartPoint> points;

  /// The line's width over its height.
  final double aspectRatio;

  /// The line's colour; `primary` when null.
  final Color? color;

  /// Overrides of the chart's theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final line = ExpressiveChart.line(
      points: points,
      domain: const ExpressiveChartDomain.data(),
      labels: ExpressiveChartLabels.none,
      aspectRatio: aspectRatio,
      color: color,
      style: style,
    );
    final label = semanticLabel;
    if (label == null) return line;
    final number = ExpressiveChart._numberIn(context);
    // Named, the line is one node: its name, then its values first to last.
    return Semantics(
      container: true,
      label: label,
      value: points
          .map((p) => '${p.label} ${number(p.value)}')
          .join(RawWidgetsLocalizations.of(context).listSeparator),
      child: line,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveChartPoint>('points', points))
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: 88 / 36))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
