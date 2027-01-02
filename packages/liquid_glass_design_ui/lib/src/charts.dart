import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glass.dart' show GlassScope, GlassShape, accentTone;
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';
import 'ramp.dart';

// Charts as iOS 27 draws Swift Charts' marks. Charts are what a page shows, not glass: Apple's are drawn on the page, and a glass callout
// in an annotation renders broken on iOS 27.2, so the callout here lies on a plain grey.

// The grid: lines half a point wide of #3C3C43 at 30 % and, in the dark, #EBEBF5 at 30 %; 70 % and 55 % with more contrast (196 on
// white and 70 on black; 119 and 129).
const _grid = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xB23C3C43),
  Color(0x8CEBEBF5),
);

// The axes' and the legend's words: the secondary label (138 on white, 141 on black; 99 and 164 with more contrast).
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

// The rule through a picked value: grey at 30 % in light and dark (221 on white, 43 on black); the callout above it on grey at 12 % (241).
const _rule = Tones(
  Color(0x4D8E8E93),
  Color(0x4D8E8E93),
  Color(0x4D8E8E93),
  Color(0x4D8E8E93),
);
// Opaque, as it comes out on a card (white, #1C1C1E, #242426), so that words over the chart don't show through it.
const _calloutFill = Tones(
  Color(0xFFF1F1F2),
  Color(0xFF2A2A2C),
  Color(0xFFF1F1F2),
  Color(0xFF313133),
);

// A callout's two lines, its corners and the room round its words: Apple's sample's on a phone and an iPad; a Mac's Subheadline and Title 3,
// with corners and room of ours, on a desktop.
const _calloutTouch = (
  small: 12.0,
  smallLine: 16.0,
  large: 20.0,
  largeLine: 25.0,
  round: 4.0,
  room: EdgeInsets.all(6),
);
const _calloutDesktop = (
  small: 11.0,
  smallLine: 14.0,
  large: 15.0,
  largeLine: 20.0,
  round: 8.0,
  room: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
);

// The middle of a hollow symbol: the page Apple's charts lie on.
const _hole = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
);

/// The colours a chart gives its series in turn, as Apple's do by foregroundStyle(by:): blue, green, orange, purple, red, cyan and yellow,
/// then blue again. The library exports it not.
const chartTones = <Tones>[
  blue,
  Tones(
    Color(0xFF34C759),
    Color(0xFF30D158),
    Color(0xFF008932),
    Color(0xFF4AD968),
  ),
  Tones(
    Color(0xFFFF8D28),
    Color(0xFFFF9230),
    Color(0xFFC55300),
    Color(0xFFFFA056),
  ),
  Tones(
    Color(0xFFCB30E0),
    Color(0xFFDB34F2),
    Color(0xFFB02FC2),
    Color(0xFFEA8DFF),
  ),
  Tones(
    Color(0xFFFF383C),
    Color(0xFFFF4245),
    Color(0xFFE9152D),
    Color(0xFFFF6165),
  ),
  Tones(
    Color(0xFF00C3D0),
    Color(0xFF00D2E0),
    Color(0xFF008198),
    Color(0xFF3BDDEC),
  ),
  Tones(
    Color(0xFFFFCC00),
    Color(0xFFFFD600),
    Color(0xFFA16A00),
    Color(0xFFFEDF43),
  ),
];

// Apple's axis labels by the body's size, from large to accessibility 5: capitals 7.67, 12, 14, 16.67 and 20.33 high, and from a zero's
// height at 53.
const _bodies = <double>[17, 23, 28, 33, 40, 53];
const _labels = <double>[11, 17.2, 20.1, 24.2, 29.2, 40.3];

// The categories' row under the plot at those sizes: it grows faster than the words at the largest (the axis 25, 28, 33, 39 and 52 points
// over the chart's end).
const _strips = <double>[18, 25, 28, 32.67, 39, 52];

// [x] along the line through [xs] and [ys]: past the last, in proportion; before the first, along the first step.
double _along(List<double> xs, List<double> ys, double x) {
  for (var i = 1; i < xs.length; i++) {
    if (x <= xs[i] || i == 1 && x < xs[0]) {
      return ys[i - 1] +
          (ys[i] - ys[i - 1]) * (x - xs[i - 1]) / (xs[i] - xs[i - 1]);
    }
  }
  return ys.last * x / xs.last;
}

double _labelSize(TextScaler scaler) =>
    _along(_bodies, _labels, scaler.scale(17));

// The height of a capital, as a share of the size.
const _cap = .7;

// How long a finger lies still before it picks: Apple's chart shows its pick 100 to 117 ms after the finger lands, and
// a tap shorter than that picks nothing.
const _holdFor = Duration(milliseconds: 110);

// Under the plot, at labels of [s] points: the categories' row, the labels' baselines 3.5 and .952 of the size under the axis, and with a
// legend its baseline 1.302 of the size further and .24 over the chart's end.
double _strip(double s) => _along(_labels, _strips, s);
double _xBaseline(double s) => 3.5 + .952 * s;
double _legendBaseline(double s) => _strip(s) + 1.302 * s;
double _withLegend(double s) => _strip(s) + 1.542 * s;

// Apple's ticks: the least step of 1, 2, 2.5 or 5 × 10ⁿ that spans [lo] to [hi] from multiples of it in at most [most] steps (0 to 15,
// 000 by 5, 000 for 11, 200; by 2, 500 to 10, 000 for 10, 000; 0 to 150 by 50 for 109; −20 to 20 by 10; x 0 to 999 by 250).
({double min, double max, double step}) _steps(
  double lo,
  double hi, {
  int most = 4,
  bool fromZero = false,
}) {
  // Zeros alone, as in a week with no entries: count up from zero in ones, never below it.
  if (fromZero && lo == 0 && hi == 0) {
    return (min: 0, max: most.toDouble(), step: 1);
  }
  if (lo == hi) {
    lo -= 1;
    hi += 1;
  }
  var unit = math
      .pow(10, (math.log((hi - lo) / 4) / math.ln10).floor() - 1)
      .toDouble();
  while (true) {
    for (final f in const [1.0, 2.0, 2.5, 5.0]) {
      final step = f * unit,
          from = (lo / step + 1e-9).floor(),
          to = (hi / step - 1e-9).ceil();
      if (to - from <= most) {
        return (min: from * step, max: to * step, step: step);
      }
    }
    unit *= 10;
  }
}

// Ticks at the multiples of [step] from [min] to [max], labelled in the reader's numbers with the step's decimals.
List<RawScaleTick> _ticksOf(
  RawScale scale,
  double min,
  double max,
  double step,
  RawWidgetsLocalizations l,
  RawChartValueFormat? format,
) {
  var digits = 0;
  while (digits < 9 &&
      ((step * math.pow(10, digits)) -
                  (step * math.pow(10, digits)).roundToDouble())
              .abs() >
          1e-6) {
    digits++;
  }
  return [
    for (
      var i = (min / step - 1e-9).ceil();
      i <= (max / step + 1e-9).floor();
      i++
    )
      RawScaleTick(
        value: i * step,
        position: scale.map(i * step),
        label: _written(i * step, l, format, digits: digits),
        fractionDigits: digits,
      ),
  ];
}

// A value in the app's [format], with the minus that the app's language writes, as in Apple's charts: a hyphen in English and German, a longer
// one in Swedish. [RawChartValueFormat] has the longer one everywhere. A minus of the app's own beside the number stays as it is.
String _written(
  double value,
  RawWidgetsLocalizations l,
  RawChartValueFormat? format, {
  int? digits,
}) {
  final places = format?.fractionDigits ?? digits,
      number = l.formatDecimal(value, fractionDigits: places);
  return format
          ?.format(value, l, fractionDigits: digits)
          .replaceFirst(
            l.formatFigure(value, fractionDigits: places),
            number,
          ) ??
      number;
}

/// A run of values a chart draws: its name, for the legend and a screen reader, and its values in order.
///
/// ```dart
/// GlassChartSeries(label: 'Steps', values: [5200, 8400, 6100])
/// ```
@immutable
class GlassChartSeries {
  /// A series called [label].
  const GlassChartSeries({
    required this.label,
    required this.values,
    this.x,
    this.color,
  });

  /// Its name ("Steps"), in the legend and said by a screen reader.
  final String label;

  /// Its values in order; null leaves a gap.
  final List<double?> values;

  /// Where each value stands along x, for a chart of numbers; null: on the chart's categories, or 0, 1, 2 … in order.
  final List<double>? x;

  /// Its colour; null: the next of the system's (blue, green, orange, purple, red).
  final Color? color;

  @override
  bool operator ==(Object other) =>
      other is GlassChartSeries &&
      other.label == label &&
      listEquals(other.values, values) &&
      listEquals(other.x, x) &&
      other.color == color;

  @override
  int get hashCode => Object.hash(
    label,
    Object.hashAll(values),
    x == null ? null : Object.hashAll(x!),
    color,
  );
}

/// Bars, as Swift Charts' BarMark draws them: a bar for each category, the values' grid behind, the categories under the bars and the
/// values at the end of the reading line. More than one series stack, with a legend under the chart.
///
/// ```dart
/// GlassBarChart(
///   semanticLabel: 'Steps this week',
///   categories: const ['Mon', 'Tue', 'Wed'],
///   series: const [GlassChartSeries(label: 'Steps', values: [5200, 8400, 6100])],
/// )
/// ```
///
/// A finger on the chart picks the bar under it: a rule runs through it and a callout above the chart says its value, as Apple's
/// sample charts do with chartXSelection; [onSelected] hears the pick. With [visibleCount] fewer than the categories, the bars scroll
/// sideways under a still value axis, as chartScrollableAxes does, and a tap picks. The keyboard steps through the bars, and a screen
/// reader hears each one.
class GlassBarChart extends StatelessWidget {
  /// Creates it.
  const GlassBarChart({
    super.key,
    required this.semanticLabel,
    required this.categories,
    required this.series,
    this.valueFormat,
    this.visibleCount,
    this.initialCategory = 0,
    this.onSelected,
    this.calloutBuilder,
    this.enabled = true,
    this.brightness,
  }) : assert(visibleCount == null || visibleCount > 0);

  /// What the chart shows ("Steps this week"), said first by a screen reader.
  final String semanticLabel;

  /// The categories along x, one bar each.
  final List<String> categories;

  /// The values; more than one series stack.
  final List<GlassChartSeries> series;

  /// How the values are written, on the axis, in the callout and to a screen reader; null: the reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// How many categories are in view at once; fewer than all, and the bars scroll sideways. Null: all.
  final int? visibleCount;

  /// The first category in view when the bars scroll.
  final int initialCategory;

  /// Called with the category picked, or null when the pick goes.
  final ValueChanged<int?>? onSelected;

  /// What the callout over a picked bar shows; null: a [GlassChartCallout] of its category and value.
  final GlassChartCalloutBuilder? calloutBuilder;

  /// Whether a finger, a mouse or the keyboard picks a bar. A chart that can't be used looks the same, as Apple's does.
  final bool enabled;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => _Chart(
    kind: _Kind.bar,
    semanticLabel: semanticLabel,
    categories: categories,
    series: series,
    valueFormat: valueFormat,
    visibleCount: visibleCount,
    initialCategory: initialCategory,
    onSelected: onSelected,
    calloutBuilder: calloutBuilder,
    enabled: enabled,
    brightness: brightness,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('categories', categories.length))
      ..add(IntProperty('series', series.length))
      ..add(IntProperty('visibleCount', visibleCount, defaultValue: null))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'disabled',
          defaultValue: true,
        ),
      );
  }
}

/// A line through values, as Swift Charts' LineMark draws it, or the area under it (AreaMark); with [showSymbols], each value marked as
/// .symbol(by:) marks it (a ring, a square …). The values' grid lies behind, x's labels under the plot and the values' at the end of the
/// reading line; more than one series have a legend under the chart.
///
/// ```dart
/// GlassLineChart(
///   semanticLabel: 'Sales',
///   categories: const ['Jan', 'Feb', 'Mar'],
///   series: const [GlassChartSeries(label: 'Sales', values: [820, 940, 1240])],
/// )
/// ```
///
/// A finger dragged along it picks the nearest value: a rule and a dot mark it and a callout above the chart says it.
class GlassLineChart extends StatelessWidget {
  /// Creates it.
  const GlassLineChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.categories,
    this.showArea = false,
    this.showSymbols = false,
    this.includesZero = true,
    this.valueFormat,
    this.formatX,
    this.onSelected,
    this.calloutBuilder,
    this.enabled = true,
    this.brightness,
  });

  /// What the chart shows ("Sales by month"), said first by a screen reader.
  final String semanticLabel;

  /// The values.
  final List<GlassChartSeries> series;

  /// The categories along x, one value each; null: the series' x, numbers.
  final List<String>? categories;

  /// Whether the area under the line is filled, as AreaMark fills it.
  final bool showArea;

  /// Whether each value is marked, each series with its own symbol.
  final bool showSymbols;

  /// Whether the value axis reaches 0.
  final bool includesZero;

  /// How the values are written; null: the reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// How x's numbers are written; null: the reader's numbers, or the categories.
  final RawChartFormat? formatX;

  /// Called with the value picked (its place in its series), or null when the pick goes.
  final ValueChanged<int?>? onSelected;

  /// What the callout over a picked value shows; null: a [GlassChartCallout] of its x and value.
  final GlassChartCalloutBuilder? calloutBuilder;

  /// Whether a finger, a mouse or the keyboard picks a value.
  final bool enabled;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => _Chart(
    kind: showArea ? _Kind.area : _Kind.line,
    semanticLabel: semanticLabel,
    categories: categories,
    series: series,
    symbols: showSymbols,
    includesZero: includesZero,
    valueFormat: valueFormat,
    formatX: formatX,
    onSelected: onSelected,
    calloutBuilder: calloutBuilder,
    enabled: enabled,
    brightness: brightness,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(
        FlagProperty(
          'showArea',
          value: showArea,
          ifTrue: 'area',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'showSymbols',
          value: showSymbols,
          ifTrue: 'symbols',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'includesZero',
          value: includesZero,
          ifFalse: 'not from 0',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'disabled',
          defaultValue: true,
        ),
      );
  }
}

/// Points, as Swift Charts' PointMark draws them: each value where its x and its value meet, each series in its own colour and symbol (a
/// circle, a cross, a triangle, a plus, a square, an asterisk, a diamond), the values' grid behind, x's numbers under it and the values'
/// at the end of the reading line; more than one series have a legend under the chart. Both scales reach 0 unless [includesZero] is false,
/// as Apple's do.
///
/// ```dart
/// GlassScatterChart(
///   semanticLabel: 'Height and stride',
///   includesZero: false,
///   series: const [GlassChartSeries(label: 'Walkers', x: [150, 162, 171], values: [62, 66, 70])],
/// )
/// ```
///
/// A finger held on it a moment picks the nearest point: a rule runs through it and a callout above the chart says its x and its value,
/// as Apple's sample charts do with chartXSelection; [onSelected] hears the pick. The keyboard steps through the points, and a screen reader
/// hears each one.
class GlassScatterChart extends StatelessWidget {
  /// Creates it.
  const GlassScatterChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.includesZero = true,
    this.valueFormat,
    this.formatX,
    this.onSelected,
    this.calloutBuilder,
    this.enabled = true,
    this.brightness,
  });

  /// What the chart shows ("Height and stride"), said first by a screen reader.
  final String semanticLabel;

  /// The points: each series' [GlassChartSeries.x] and values.
  final List<GlassChartSeries> series;

  /// Whether both scales reach 0.
  final bool includesZero;

  /// How the values are written; null: the reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// How x's numbers are written; null: the reader's numbers.
  final RawChartFormat? formatX;

  /// Called with the point picked (its series and its place in it), or null when the pick goes.
  final ValueChanged<RawChartPointRef?>? onSelected;

  /// What the callout over a picked point shows; null: a [GlassChartCallout] of its x and value.
  final GlassChartCalloutBuilder? calloutBuilder;

  /// Whether a finger, a mouse or the keyboard picks a point.
  final bool enabled;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => _Chart(
    kind: _Kind.point,
    semanticLabel: semanticLabel,
    series: series,
    includesZero: includesZero,
    valueFormat: valueFormat,
    formatX: formatX,
    onPick: onSelected,
    calloutBuilder: calloutBuilder,
    enabled: enabled,
    brightness: brightness,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(
        FlagProperty(
          'includesZero',
          value: includesZero,
          ifFalse: 'not from 0',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'disabled',
          defaultValue: true,
        ),
      );
  }
}

/// A slice of a [GlassPieChart]: its name, its value and, if it has one, its own colour.
///
/// ```dart
/// GlassPieSlice(label: 'Rent', value: 1200)
/// ```
@immutable
class GlassPieSlice {
  /// A slice of [value] called [label].
  const GlassPieSlice({required this.label, required this.value, this.color});

  /// Its name ("Rent"), in the legend and said by a screen reader.
  final String label;

  /// Its value, 0 or more; its share is its part of all of them.
  final double value;

  /// Its colour; null: the next of the system's (blue, green, orange, purple, red, cyan, yellow).
  final Color? color;

  @override
  bool operator ==(Object other) =>
      other is GlassPieSlice &&
      other.label == label &&
      other.value == value &&
      other.color == color;

  @override
  int get hashCode => Object.hash(label, value, color);
}

/// What shows in the middle of a [GlassPieChart]: [picked] is the slice picked, or null.
typedef GlassPieCenterBuilder = Widget Function(
  BuildContext context,
  int? picked,
);

/// A pie, or with [innerRadius] a donut, as Swift Charts' SectorMark draws it: a slice for each value from twelve o'clock round the way the
/// reader reads, each in the next of the system's colours, with a legend under it. [angularInset] keeps the slices apart and [cornerRadius]
/// rounds their corners, as SectorMark's do; Apple's sample donut takes .618, 1.5 and 5.
///
/// ```dart
/// GlassPieChart(
///   semanticLabel: 'Spending',
///   innerRadius: .618,
///   angularInset: 1.5,
///   cornerRadius: 5,
///   slices: const [GlassPieSlice(label: 'Rent', value: 1200), GlassPieSlice(label: 'Food', value: 600)],
/// )
/// ```
///
/// A finger held on it a moment picks the slice at its angle and the others fade to 30 %, as Apple's sample charts do with
/// chartAngleSelection; [onSelected] hears the pick and [centerBuilder] can say it in the middle. The keyboard steps through the slices,
/// and a screen reader hears each one.
class GlassPieChart extends StatefulWidget {
  /// Creates it.
  const GlassPieChart({
    super.key,
    required this.semanticLabel,
    required this.slices,
    this.innerRadius = 0,
    this.angularInset = 0,
    this.cornerRadius = 0,
    this.valueFormat,
    this.onSelected,
    this.centerBuilder,
    this.enabled = true,
    this.brightness,
  }) : assert(innerRadius >= 0 && innerRadius < 1),
       assert(angularInset >= 0),
       assert(cornerRadius >= 0);

  /// What the chart shows ("Spending"), said first by a screen reader.
  final String semanticLabel;

  /// The slices, in order.
  final List<GlassPieSlice> slices;

  /// The hole's radius as a share of the pie's: 0, a pie.
  final double innerRadius;

  /// How far each slice's sides stand in from its neighbours', in points.
  final double angularInset;

  /// The radius of the slices' corners, in points.
  final double cornerRadius;

  /// How the values are written for a screen reader; null: the reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// Called with the slice picked, or null when the pick goes.
  final ValueChanged<int?>? onSelected;

  /// What shows in the middle (the hole of a donut), as Apple's sample charts put the picked slice's name there; null: nothing.
  final GlassPieCenterBuilder? centerBuilder;

  /// Whether a finger, a mouse or the keyboard picks a slice.
  final bool enabled;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassPieChart> createState() => _GlassPieChartState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('slices', slices.length))
      ..add(DoubleProperty('innerRadius', innerRadius, defaultValue: 0))
      ..add(DoubleProperty('angularInset', angularInset, defaultValue: 0))
      ..add(DoubleProperty('cornerRadius', cornerRadius, defaultValue: 0))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'disabled',
          defaultValue: true,
        ),
      );
  }
}

/// What the callout over a [GlassHeatmap]'s picked cell shows.
typedef GlassHeatmapCalloutBuilder = Widget Function(
  BuildContext context,
  RawHeatmapCell cell,
);

/// A grid of values as colour, as Swift Charts' RectangleMark draws one coloured by a value: a cell for each value, .9 of its column and its
/// row, from a pale [color] for the least to [color] itself for the greatest, the rows' names in a column of their own before the grid, the
/// columns' names under it and the colour scale under them.
///
/// ```dart
/// GlassHeatmap(
///   semanticLabel: 'Busy hours',
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9', '10', '11'],
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
/// )
/// ```
///
/// A finger held on it a moment picks the cell under it: a ring marks it and a callout above the grid says its row, its column and its
/// value; [onSelected] hears the pick. The keyboard moves a cell at a time, and a screen reader hears each one.
class GlassHeatmap extends StatefulWidget {
  /// Creates it.
  const GlassHeatmap({
    super.key,
    required this.semanticLabel,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    this.color,
    this.min,
    this.max,
    this.cellRatio = .9,
    this.cornerRadius = 0,
    this.showLegend = true,
    this.colorOf,
    this.valueFormat,
    this.onSelected,
    this.calloutBuilder,
    this.enabled = true,
    this.brightness,
  }) : assert(cellRatio > 0 && cellRatio <= 1),
       assert(cornerRadius >= 0);

  /// What the grid shows ("Busy hours"), said first by a screen reader.
  final String semanticLabel;

  /// The values, a list per row in column order; null, a cell left empty.
  final List<List<double?>> values;

  /// Each row's name ("Mon").
  final List<String> rowLabels;

  /// Each column's name ("9").
  final List<String> columnLabels;

  /// The greatest value's colour; null: the system's blue.
  final Color? color;

  /// The value given the palest colour; null: the least value.
  final double? min;

  /// The value given [color]; null: the greatest value.
  final double? max;

  /// Each cell's share of its column's width and its row's height.
  final double cellRatio;

  /// The radius of the cells' corners, in points.
  final double cornerRadius;

  /// Whether the colour scale shows under the grid.
  final bool showLegend;

  /// Each cell's colour from its value, in place of the scale's, as a fixed foregroundStyle sets RectangleMark's; the scale under the grid
  /// still shows [color]'s unless [showLegend] is false.
  final Color Function(double value)? colorOf;

  /// How the values are written; null: the reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// Called with the cell picked, or null when the pick goes.
  final ValueChanged<RawHeatmapCell?>? onSelected;

  /// What the callout over a picked cell shows; null: a [GlassChartCallout] of its row, its column and its value.
  final GlassHeatmapCalloutBuilder? calloutBuilder;

  /// Whether a finger, a mouse or the keyboard picks a cell.
  final bool enabled;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassHeatmap> createState() => _GlassHeatmapState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('rows', values.length))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('cellRatio', cellRatio, defaultValue: .9))
      ..add(DoubleProperty('cornerRadius', cornerRadius, defaultValue: 0))
      ..add(
        FlagProperty(
          'showLegend',
          value: showLegend,
          ifFalse: 'no legend',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'disabled',
          defaultValue: true,
        ),
      );
  }
}

/// A small line with no axes, as a Swift Charts LineMark with its axes hidden draws it in a row: how [values] went, at a glance. Its
/// values run from their least to their greatest, not from 0; with [showArea], a fade of its colour lies under it.
///
/// ```dart
/// SizedBox(width: 120, height: 36, child: GlassSparkline(semanticLabel: 'Rising', values: [12, 13, 12.5, 14]))
/// ```
///
/// A screen reader hears [semanticLabel] and the values in a sentence; it can step through them.
class GlassSparkline extends StatelessWidget {
  /// Creates it.
  const GlassSparkline({
    super.key,
    required this.semanticLabel,
    required this.values,
    this.color,
    this.showArea = false,
    this.brightness,
  });

  /// What it shows, said by a screen reader.
  final String semanticLabel;

  /// The values in order.
  final List<double> values;

  /// Its colour; null: the page's accent ([GlassScope.accentOf]).
  final Color? color;

  /// Whether a fade of its colour lies under it.
  final bool showArea;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => _Chart(
    kind: showArea ? _Kind.sparkArea : _Kind.spark,
    semanticLabel: semanticLabel,
    series: [
      GlassChartSeries(label: semanticLabel, values: values, color: color),
    ],
    includesZero: false,
    enabled: false,
    brightness: brightness,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('values', values.length))
      ..add(
        FlagProperty(
          'showArea',
          value: showArea,
          ifTrue: 'area',
          defaultValue: false,
        ),
      );
  }
}

/// Builds what the callout over a picked value shows: the [index]th value of the [series]th series.
typedef GlassChartCalloutBuilder = Widget Function(
  BuildContext context,
  int series,
  int index,
);

/// The callout over a chart's picked value: [title] in the secondary grey over [value] in bold, on a light grey, dark in dark mode, with corners of 4.
///
/// With a Mac's sizes ([GlassDevice]) its words are 11 and 15 points, not 12 and 20, and its corners 8.
///
/// Apple's charts draw no callout of their own; this is the one Apple's sample charts put in a RuleMark's annotation (caption and title3
/// bold, padded 6). It is not glass: glass in an annotation renders broken on iOS 27.2.
///
/// ```dart
/// GlassBarChart(
///   semanticLabel: 'Steps by day',
///   categories: days,
///   series: [GlassChartSeries(label: 'Steps', values: steps)],
///   calloutBuilder: (context, series, index) => GlassChartCallout(title: days[index], value: '${steps[index]} steps'),
/// )
/// ```
class GlassChartCallout extends StatelessWidget {
  /// Creates it.
  const GlassChartCallout({
    super.key,
    required this.title,
    required this.value,
    this.brightness,
  });

  /// What was picked ("Wed").
  final String title;

  /// Its value ("6,100 steps").
  final String value;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) {
      final style = DefaultTextStyle.of(context).style
          .merge(const TextStyle(decoration: TextDecoration.none));
      final (:small, :smallLine, :large, :largeLine, :round, :room) =
          macSizesAt(context) ? _calloutDesktop : _calloutTouch;
      return DecoratedBox(
        decoration: BoxDecoration(
          color: _calloutFill.at(dark, strong),
          borderRadius: BorderRadius.circular(round),
        ),
        child: Padding(
          padding: room,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                style: style.copyWith(
                  fontSize: small,
                  height: smallLine / small,
                  leadingDistribution: TextLeadingDistribution.even,
                  color: _second.at(dark, strong),
                ),
              ),
              Text(
                value,
                maxLines: 1,
                style: style.copyWith(
                  fontSize: large,
                  height: largeLine / large,
                  leadingDistribution: TextLeadingDistribution.even,
                  fontWeight: FontWeight.w700,
                  color: pageInk(context).at(dark, strong),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(StringProperty('value', value));
  }
}

enum _Kind { bar, line, area, spark, sparkArea, point }

// What a chart is drawn with, resolved for light or dark and contrast.
@immutable
class _Look {
  const _Look({
    required this.grid,
    required this.label,
    required this.ink,
    required this.rule,
    required this.fill,
    required this.hole,
    required this.colors,
    required this.text,
    required this.size,
  });

  final Color grid, label, ink, rule, fill, hole;
  final List<Color> colors;
  final TextStyle text;
  final double size;

  @override
  bool operator ==(Object other) =>
      other is _Look &&
      other.grid == grid &&
      other.label == label &&
      other.ink == ink &&
      other.rule == rule &&
      other.fill == fill &&
      other.hole == hole &&
      listEquals(other.colors, colors) &&
      other.text == text &&
      other.size == size;

  @override
  int get hashCode => Object.hash(
    grid,
    label,
    ink,
    rule,
    fill,
    hole,
    Object.hashAll(colors),
    text,
    size,
  );
}

class _Chart extends StatefulWidget {
  const _Chart({
    required this.kind,
    required this.semanticLabel,
    required this.series,
    this.categories,
    this.symbols = false,
    this.includesZero = true,
    this.valueFormat,
    this.formatX,
    this.visibleCount,
    this.initialCategory = 0,
    this.onSelected,
    this.onPick,
    this.calloutBuilder,
    required this.enabled,
    this.brightness,
  });

  final _Kind kind;
  final String semanticLabel;
  final List<GlassChartSeries> series;
  final List<String>? categories;
  final bool symbols, includesZero, enabled;
  final RawChartValueFormat? valueFormat;
  final RawChartFormat? formatX;
  final int? visibleCount;
  final int initialCategory;
  final ValueChanged<int?>? onSelected;
  final ValueChanged<RawChartPointRef?>? onPick;
  final GlassChartCalloutBuilder? calloutBuilder;
  final Brightness? brightness;

  bool get axes => kind != _Kind.spark && kind != _Kind.sparkArea;
  bool get stacked => kind == _Kind.bar && series.length > 1;
  bool get legend => axes && series.length > 1;

  @override
  State<_Chart> createState() => _ChartState();
}

// RawChart's own scales (D3's ticks) only pick and speak; the chart draws on Apple's (_steps).
const _ticks = 5;

class _ChartState extends State<_Chart> {
  late List<RawChartSeries> _raw;
  ScrollController? _scroll;
  // What a held finger picks, and the last layout and value scale it is found in.
  RawChartPointRef? _held;
  RawChartDetails? _seen;
  RawLinearScale? _seenY;
  // Over stacked bars, the segment under a pointer or a finger: the shared pick reads each value from the axis's foot, as if alone, and so
  // took the lower segment of a bar for the upper.
  RawChartPointRef? _overStack;

  @override
  void initState() {
    super.initState();
    _raw = _rawOf(widget);
  }

  @override
  void didUpdateWidget(_Chart old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.series, widget.series) ||
        !listEquals(old.categories, widget.categories)) {
      _raw = _rawOf(widget);
    }
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  static List<RawChartSeries> _rawOf(_Chart w) => [
    for (final s in w.series)
      RawChartSeries(
        label: s.label,
        points: [
          for (var i = 0; i < s.values.length; i++)
            RawChartPoint(s.x?[i] ?? i.toDouble(), s.values[i]),
        ],
      ),
  ];

  // A finger held still a moment picks what lies under it and keeps a pick as it moves; lifting lets go in the next frame.
  void _holdAt(Offset? at) {
    final d = _seen, y = _seenY;
    final next = at == null || d == null || y == null
        ? null
        : _pickAt(d, y, at);
    if (next == _held) return;
    setState(() => _held = next);
    widget.onSelected?.call(next?.index);
    widget.onPick?.call(next);
  }

  void _pointAt(Offset? at) {
    if (!mounted) return;
    final d = _seen, y = _seenY;
    final next = at == null || d == null || y == null
        ? null
        : _pickAt(d, y, at);
    if (next != _overStack) setState(() => _overStack = next);
  }

  // The point nearest [at] along x; at that x, the series whose mark is nearest it: the bar's segment under it, or the line's point.
  RawChartPointRef? _pickAt(RawChartDetails d, RawLinearScale y, Offset at) {
    if (widget.kind == _Kind.point) return _nearest(d, y, at);
    int? index;
    var far = double.infinity;
    for (final s in d.series) {
      for (var i = 0; i < s.points.length; i++) {
        if (s.points[i].y == null) continue;
        final dx = (d.x.map(s.points[i].x) - at.dx).abs();
        if (dx < far) {
          far = dx;
          index = i;
        }
      }
    }
    if (index == null) return null;
    var series = 0, near = double.infinity, up = 0.0, down = 0.0;
    for (var k = 0; k < d.series.length; k++) {
      final points = d.series[k].points;
      final v = index < points.length ? points[index].y : null;
      if (v == null) continue;
      double dy;
      if (widget.stacked) {
        final from = v >= 0 ? up : down, a = y.map(from), b = y.map(from + v);
        v >= 0 ? up += v : down += v;
        dy = at.dy < math.min(a, b)
            ? math.min(a, b) - at.dy
            : math.max(0, at.dy - math.max(a, b));
      } else {
        dy = (y.map(v) - at.dy).abs();
      }
      if (dy < near) {
        near = dy;
        series = k;
      }
    }
    return RawChartPointRef(series, index);
  }

  // The values' extent as the chart shows them: stacked, the sums each way.
  (double, double) _extent() {
    var lo = double.infinity, hi = -double.infinity;
    if (widget.stacked) {
      final n = widget.series.fold(0, (n, s) => math.max(n, s.values.length));
      for (var i = 0; i < n; i++) {
        var up = 0.0, down = 0.0;
        for (final s in widget.series) {
          final v = i < s.values.length ? s.values[i] ?? 0 : 0.0;
          if (v >= 0) {
            up += v;
          } else {
            down += v;
          }
        }
        lo = math.min(lo, down);
        hi = math.max(hi, up);
      }
    } else {
      for (final s in widget.series) {
        for (final v in s.values) {
          if (v == null) continue;
          lo = math.min(lo, v);
          hi = math.max(hi, v);
        }
      }
    }
    return lo > hi ? (0, 1) : (lo, hi);
  }

  // Points: the one nearest [at] across.
  RawChartPointRef? _nearest(RawChartDetails d, RawLinearScale y, Offset at) {
    RawChartPointRef? best;
    var far = double.infinity;
    for (var s = 0; s < d.series.length; s++) {
      final points = d.series[s].points;
      for (var i = 0; i < points.length; i++) {
        final v = points[i].y;
        if (v == null) continue;
        final distance =
            (Offset(d.x.map(points[i].x), y.map(v)) - at).distanceSquared;
        if (distance < far) {
          far = distance;
          best = RawChartPointRef(s, i);
        }
      }
    }
    return best;
  }

  // x's extent over the values shown, from 0 when the chart includes it.
  (double, double) _xExtent() {
    var lo = double.infinity, hi = -double.infinity;
    for (final s in widget.series) {
      for (var i = 0; i < s.values.length; i++) {
        if (s.values[i] == null) continue;
        final x = s.x?[i] ?? i.toDouble();
        lo = math.min(lo, x);
        hi = math.max(hi, x);
      }
    }
    if (widget.includesZero) {
      lo = math.min(lo, 0);
      hi = math.max(hi, 0);
    }
    return lo > hi ? (0, 1) : (lo, hi);
  }

  // The value axis's ends and step: Apple's ticks; a sparkline's values from their least to their greatest, as Apple's with its axes
  // hidden draws them (820 at the foot and 1, 640 at the top).
  ({double min, double max, double step}) _yAxis([int most = 4]) {
    var (lo, hi) = _extent();
    if (!widget.axes) {
      return lo == hi
          ? (min: lo - 1, max: hi + 1, step: 1)
          : (min: lo, max: hi, step: hi - lo);
    }
    if (widget.includesZero) {
      lo = math.min(lo, 0);
      hi = math.max(hi, 0);
    }
    return _steps(lo, hi, most: most, fromZero: widget.includesZero);
  }

  // A sparkline wears the page's accent; the series of other charts take the system's colours in turn.
  _Look _look(BuildContext context, double dark, double strong) =>
      _lookFor(context, dark, strong, [
        for (var i = 0; i < widget.series.length; i++)
          widget.series[i].color ??
              (widget.kind == _Kind.spark || widget.kind == _Kind.sparkArea
                  ? accentTone(context, dark, strong)
                  : chartTones[i % chartTones.length].at(dark, strong)),
      ]);

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: widget.brightness,
    builder: (context, dark, strong) {
      final look = _look(context, dark, strong);
      final l = RawWidgetsLocalizations.of(context);
      if (widget.series.every((s) => s.values.every((v) => v == null))) {
        // Apple's chart with no values draws nothing, not even its axes.
        return Semantics(
          label: widget.semanticLabel,
          child: const SizedBox.expand(),
        );
      }
      final visible = widget.visibleCount;
      final n = widget.categories?.length ?? 0;
      final scrolls =
          widget.kind == _Kind.bar && visible != null && visible < n;
      final names = widget.legend
          ? [for (final s in widget.series) s.label]
          : null;
      // Under the plot: x's labels, and the legend in as many lines as [width] needs.
      double under(double width) {
        if (!widget.axes) return 0;
        if (names == null) return _strip(look.size);
        return _withLegend(look.size) +
            (_legendLines(names, width, look.text) - 1) *
                _legendStep(look.size);
      }

      // The room for the value labels at the end of the reading line: the widest and 4.67 points ('2, 000' starts 4.67 points past the
      // plot's edge, and the plot ends the widest label short of that; the same at accessibility 2).
      double gutterOf(_Steps axis) {
        if (!widget.axes) return 0;
        final ticks = _ticksOf(
          RawLinearScale(min: axis.min, max: axis.max, start: 0, end: 1),
          axis.min,
          axis.max,
          axis.step,
          l,
          widget.valueFormat,
        );
        return 4.67 + RawScaleTick.widestLabel(ticks, style: look.text);
      }

      Widget chart(
        EdgeInsetsGeometry padding,
        _Steps axis, {
        required bool fixedAxis,
        _Span? span,
        (double, double)? inView,
      }) => RawChart(
        series: _raw,
        semanticLabel: widget.semanticLabel,
        xAxis: widget.categories != null
            ? RawChartXAxis.band
            : RawChartXAxis.linear,
        categories: widget.categories,
        padding: padding,
        yIncludesZero: widget.includesZero,
        tickCount: _ticks,
        valueFormat: widget.valueFormat,
        formatX: widget.formatX,
        // A tap goes on to what holds the chart, as Apple's picks nothing on one; a drag along x scrubs, but where it scrolls the bars.
        interaction: scrolls
            ? RawChartInteraction.hoverOnly
            : RawChartInteraction.dragOnly,
        onActivePointChanged: widget.onSelected == null
            ? null
            : (p) => widget.onSelected!(p?.index),
        motion: Moves.of(context) == Moves.all ? null : RawMotion.none,
        builder: (context, raw) {
          _Answers.tell(context, raw.states);
          final d = span == null ? raw : span.widen(raw);
          final y = RawLinearScale(
            min: axis.min,
            max: axis.max,
            start: d.plotArea.bottom,
            end: d.plotArea.top,
          );
          final x = d.x;
          var xTicks = d.xTicks;
          if (x is RawLinearScale) {
            // x's numbers on Apple's ticks too, within the values (0, 250, 500, 750 for 0 to 999).
            final lo = math.min(x.min, x.max), hi = math.max(x.min, x.max);
            xTicks = _ticksOf(
              x,
              lo,
              hi,
              span?.step ?? _steps(lo, hi).step,
              l,
              null,
            );
            if (widget.formatX case final f?) {
              xTicks = [
                for (final t in xTicks)
                  RawScaleTick(
                    value: t.value,
                    position: t.position,
                    label: f(t.value),
                  ),
              ];
            }
          }
          _seen = d;
          _seenY = y;
          var picked = d.active;
          if (picked != null &&
              widget.stacked &&
              d.activeBy != null &&
              _overStack?.index == picked.index) {
            picked = _overStack;
          }
          final plot = _Plot(
            details: d,
            active: picked ?? _held,
            inView: inView,
            look: look,
            kind: widget.kind,
            symbols: widget.symbols,
            y: y,
            yTicks: _ticksOf(
              y,
              axis.min,
              axis.max,
              axis.step,
              l,
              widget.valueFormat,
            ),
            xTicks: xTicks,
            legend: widget.legend
                ? [for (final s in widget.series) s.label]
                : null,
            legendSymbols: widget.symbols,
            points: widget.kind == _Kind.point,
            fixedAxis: fixedAxis,
            raw: widget.series,
            valueFormat: widget.valueFormat,
            categories: widget.categories,
            formatX: widget.formatX,
            calloutBuilder: widget.calloutBuilder,
            brightness: widget.brightness,
          );
          if (!widget.axes) return plot;
          final held = _holding(this, _holdAt, plot);
          if (!widget.stacked) return held;
          return MouseRegion(
            onHover: (e) => _pointAt(e.localPosition),
            onExit: (_) => _pointAt(null),
            child: Listener(
              onPointerDown: (e) => _pointAt(e.localPosition),
              onPointerMove: (e) => _pointAt(e.localPosition),
              child: held,
            ),
          );
        },
      );
      final Widget body;
      if (!scrolls) {
        body = LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth.isFinite ? box.maxWidth : 300.0,
                room = under(width);
            if (widget.kind != _Kind.point) {
              final axis = _yAxis();
              return chart(
                EdgeInsetsDirectional.only(end: gutterOf(axis), bottom: room),
                axis,
                fixedAxis: false,
              );
            }
            // Points: x on Apple's ticks too, the plot widened past the values to them (140 to 200 for 150 to 196), each scale in as
            // many steps as its length holds.
            final axis = _yAxis(
              box.maxHeight.isFinite ? _most(box.maxHeight - room) : 4,
            );
            final gutter = gutterOf(axis), plot = math.max(0.0, width - gutter);
            final (lo, hi) = _xExtent();
            final xs = _steps(
                  lo,
                  hi,
                  most: _most(plot),
                  fromZero: widget.includesZero,
                ),
                k = plot / (xs.max - xs.min);
            final span = _Span(
              min: xs.min,
              max: xs.max,
              step: xs.step,
              before: (lo - xs.min) * k,
              after: (xs.max - hi) * k,
            );
            return chart(
              EdgeInsetsDirectional.only(
                start: span.before,
                end: gutter + span.after,
                bottom: room,
              ),
              axis,
              fixedAxis: false,
              span: span,
            );
          },
        );
      } else {
        final axis = _yAxis(), gutter = gutterOf(axis);
        body = LayoutBuilder(
          builder: (context, box) {
            final room = under(box.maxWidth);
            // Apple's visible domain counts the steps between the first category and the last: 7 of 29 in view for 30 (bands of 50.83 in a
            // view of 368.3).
            final view = math.max(0.0, box.maxWidth - gutter),
                band = view * (n - 1) / (visible * n);
            final rtl = Directionality.of(context) == TextDirection.rtl;
            _scroll ??= ScrollController(
              initialScrollOffset:
                  band * widget.initialCategory.clamp(0, n - 1).toDouble(),
            );
            // The part of the bars in view, from their reading start, that a pick's callout keeps within.
            final scrolled = _scroll!.hasClients
                ? _scroll!.offset
                : _scroll!.initialScrollOffset;
            final from = rtl ? band * n - scrolled - view : scrolled;
            final scale = RawLinearScale(
              min: axis.min,
              max: axis.max,
              start: box.maxHeight - room,
              end: 0,
            );
            return Stack(
              children: [
                // The value axis stays while the bars scroll under it, as Apple's does.
                Positioned.fill(
                  child: CustomPaint(
                    painter: _AxisPainter(
                      look: look,
                      ticks: _ticksOf(
                        scale,
                        axis.min,
                        axis.max,
                        axis.step,
                        l,
                        widget.valueFormat,
                      ),
                      plot: rtl
                          ? Rect.fromLTRB(
                              gutter,
                              0,
                              box.maxWidth,
                              box.maxHeight - room,
                            )
                          : Rect.fromLTRB(0, 0, view, box.maxHeight - room),
                      rtl: rtl,
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: view,
                  // Cut at its sides only: a pick's callout rises over the chart, as it does where nothing scrolls.
                  child: ClipRect(
                    clipper: const _Sides(),
                    child: SingleChildScrollView(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: SizedBox(
                        width: band * n,
                        child: chart(
                          EdgeInsets.only(bottom: room),
                          axis,
                          fixedAxis: true,
                          inView: (from, from + view),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }
      return _Answers(enabled: widget.enabled, child: body);
    },
  );
}

// A chart that can be turned off, and that shows when the keyboard is on it, before an arrow has picked a value.
class _Answers extends StatefulWidget {
  const _Answers({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  // What the chart at [context], as it is drawn, says of its focus.
  static void tell(BuildContext context, Set<WidgetState> states) {
    final chart = context.findAncestorStateOfType<_AnswersState>()!;
    chart._on = states.contains(WidgetState.focused);
    if (chart._on == chart._shown) return;
    SchedulerBinding.instance.addPostFrameCallback((_) => chart._follow());
  }

  @override
  State<_Answers> createState() => _AnswersState();
}

class _AnswersState extends State<_Answers> {
  bool _on = false, _shown = false;

  void _follow() {
    if (mounted && _shown != _on) setState(() => _shown = _on);
  }

  @override
  Widget build(BuildContext context) {
    // The numbers beside it end at its edge, and the top one stands half over it: the ring lies clear of them, 4 of it inside its outline where
    // it doesn't lie round it.
    final clear = _labelSize(MediaQuery.textScalerOf(context)) * .36 + 2;
    return IgnorePointer(
      ignoring: !widget.enabled,
      child: ExcludeFocus(
        excluding: !widget.enabled,
        child: Ring.along(
          shown: _shown,
          outline: (size, {required round}) {
            final by = round ? clear : clear + 4;
            return GlassShape.rounded(6 + by)
                .path((Offset.zero & size).inflate(by));
          },
          child: widget.child,
        ),
      ),
    );
  }
}

// A chart as drawn from RawChart's details: the grid and labels, the marks, and over them the pick.
class _Plot extends StatelessWidget {
  const _Plot({
    required this.details,
    required this.active,
    required this.inView,
    required this.look,
    required this.kind,
    required this.symbols,
    required this.y,
    required this.yTicks,
    required this.xTicks,
    required this.legend,
    required this.legendSymbols,
    required this.points,
    required this.fixedAxis,
    required this.raw,
    required this.valueFormat,
    required this.categories,
    required this.formatX,
    required this.calloutBuilder,
    required this.brightness,
  });

  final RawChartDetails details;
  // What is picked: by the shared pick, or by a held finger.
  final RawChartPointRef? active;
  // Where the chart scrolls, the part of it in view.
  final (double, double)? inView;
  final _Look look;
  final _Kind kind;
  final bool symbols, fixedAxis;
  final RawLinearScale y;
  final List<RawScaleTick> yTicks, xTicks;
  final List<String>? legend;
  final bool legendSymbols, points;
  final List<GlassChartSeries> raw;
  final RawChartValueFormat? valueFormat;
  final List<String>? categories;
  final RawChartFormat? formatX;
  final GlassChartCalloutBuilder? calloutBuilder;
  final Brightness? brightness;

  bool get axes => kind != _Kind.spark && kind != _Kind.sparkArea;

  @override
  Widget build(BuildContext context) {
    final active = this.active, plot = details.plotArea;
    double? ruleX;
    Offset? dot;
    if (active != null && axes) {
      final p = details.series[active.series].points[active.index];
      ruleX = details.x.map(p.x);
      if (kind != _Kind.bar && kind != _Kind.point && p.y != null) {
        dot = Offset(ruleX, y.map(p.y!));
      }
    }
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        if (axes)
          RepaintBoundary(
            child: CustomPaint(
              painter: _GridPainter(
                details: details,
                look: look,
                yTicks: yTicks,
                xTicks: xTicks,
                y: y,
                legend: legend,
                legendSymbols: legendSymbols,
                points: points,
                fixedAxis: fixedAxis,
              ),
            ),
          ),
        if (ruleX != null)
          // The rule lies behind the marks, from 10 points over the plot to its foot (Apple's sample: RuleMark .offset(yStart: -10),
          // .zIndex(-1); 2 points wide with round ends).
          CustomPaint(
            painter: _RulePainter(
              x: ruleX,
              top: plot.top - 10,
              bottom: plot.bottom,
              color: look.rule,
            ),
          ),
        RepaintBoundary(
          child: CustomPaint(
            painter: _MarksPainter(
              details: details,
              look: look,
              kind: kind,
              symbols: symbols,
              y: y,
            ),
          ),
        ),
        if (dot != null)
          CustomPaint(
            painter: _DotPainter(at: dot, color: look.colors[active!.series]),
          ),
        if (active != null && ruleX != null)
          ExcludeSemantics(
            child: CustomSingleChildLayout(
              delegate: _CalloutPlace(
                x: ruleX,
                bottom: plot.top - 10,
                inView: inView,
              ),
              child:
                  calloutBuilder?.call(context, active.series, active.index) ??
                  GlassChartCallout(
                    title: _xWords(context, active),
                    value: _valueWords(context, active),
                    brightness: brightness,
                  ),
            ),
          ),
      ],
    );
  }

  String _xWords(BuildContext context, RawChartPointRef p) {
    final x = details.series[p.series].points[p.index].x,
        l = RawWidgetsLocalizations.of(context);
    if (formatX != null) return formatX!(x);
    final c = categories;
    if (c == null) return l.formatDecimal(x);
    final i = x.round();
    return i >= 0 && i < c.length ? c[i] : l.formatDecimal(i + 1);
  }

  String _valueWords(BuildContext context, RawChartPointRef p) {
    final v = raw[p.series].values[p.index],
        l = RawWidgetsLocalizations.of(context);
    if (v == null) return '';
    final words = _written(v, l, valueFormat);
    return raw.length > 1 ? '${raw[p.series].label} $words' : words;
  }
}

// Lays a callout over the rule, its foot at [bottom], kept within the chart's width (Apple's sample's annotation: .top, spacing 0,
// overflow x .fit(to: .chart), y .disabled, so it may rise over the chart). Where the chart scrolls, within the part of it in view.
class _CalloutPlace extends SingleChildLayoutDelegate {
  const _CalloutPlace({required this.x, required this.bottom, this.inView});

  final double x, bottom;
  final (double, double)? inView;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final (from, to) = inView ?? (0.0, size.width);
    return Offset(
      (x - childSize.width / 2).clamp(
        from,
        math.max(from, to - childSize.width),
      ),
      bottom - childSize.height,
    );
  }

  @override
  bool shouldRelayout(_CalloutPlace oldDelegate) =>
      oldDelegate.x != x ||
      oldDelegate.bottom != bottom ||
      oldDelegate.inView != inView;
}

// Cuts at the sides only.
class _Sides extends CustomClipper<Rect> {
  const _Sides();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -size.height, size.width, 2 * size.height);

  @override
  bool shouldReclip(_Sides oldClipper) => false;
}

// Words on one line with their baseline at [baseline]: from [x], or [align] of their width before it. Past [maxWidth] they are cut as Apple
// cuts its labels: as many letters as fit and an ellipsis ('M…'), else the ellipsis alone, and where not even that fits, the words from the
// room's reading start, clipped at its end.
void _text(
  Canvas canvas,
  String words,
  TextStyle style,
  double x,
  double baseline, {
  double align = 0,
  double? maxWidth,
  bool rtl = false,
}) {
  TextPainter lay(String s, [TextDirection way = TextDirection.ltr]) =>
      TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: way,
        maxLines: 1,
      )..layout();
  void paint(TextPainter p, double left) => p
    ..paint(
      canvas,
      Offset(
        left,
        baseline - p.computeDistanceToActualBaseline(TextBaseline.alphabetic),
      ),
    )
    ..dispose();
  var painter = lay(words);
  if (maxWidth == null || painter.width <= maxWidth) {
    return paint(painter, x - align * painter.width);
  }
  final letters = words.characters.toList();
  for (var k = letters.length - 1; k >= 0; k--) {
    // The "…" ends the words where the page reads to.
    final cut = lay(
      '${letters.take(k).join().trimRight()}…',
      rtl ? TextDirection.rtl : TextDirection.ltr,
    );
    if (cut.width <= maxWidth) {
      painter.dispose();
      return paint(cut, x - align * cut.width);
    }
    cut.dispose();
  }
  final room = Rect.fromLTWH(x - align * maxWidth, -1e4, maxWidth, 2e4);
  canvas
    ..save()
    ..clipRect(room);
  paint(painter, rtl ? room.right - painter.width : room.left);
  canvas.restore();
}

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..strokeWidth = width
  ..style = PaintingStyle.stroke;

// A dashed line down at [x], two points on and two off from [top] (the categories' lines).
void _dashes(Canvas canvas, double x, double top, double bottom, Paint paint) {
  for (var y = top; y < bottom; y += 4) {
    canvas.drawLine(Offset(x, y), Offset(x, math.min(y + 2, bottom)), paint);
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.details,
    required this.look,
    required this.yTicks,
    required this.xTicks,
    required this.y,
    required this.legend,
    required this.legendSymbols,
    required this.points,
    required this.fixedAxis,
  });

  final RawChartDetails details;
  final _Look look;
  final List<RawScaleTick> yTicks, xTicks;
  final RawLinearScale y;
  final List<String>? legend;
  final bool legendSymbols, points, fixedAxis;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = details.plotArea,
        s = look.size,
        rtl = details.textDirection == TextDirection.rtl;
    final grid = _stroke(look.grid, .5),
        words = look.text.merge(TextStyle(color: look.label));
    // The values' lines, whole across the plot, and their labels 4.67 points past its end, their capitals' middles on the lines.
    if (!fixedAxis) {
      for (final t in yTicks) {
        canvas.drawLine(
          Offset(plot.left, t.position),
          Offset(plot.right, t.position),
          grid,
        );
        _text(
          canvas,
          t.label,
          words,
          rtl ? plot.left - 4.67 : plot.right + 4.67,
          t.position + _cap * s / 2,
          align: rtl ? 1 : 0,
        );
      }
    }
    // The categories' lines, dashed, at the bands' edges and down through the labels' row.
    final strip = plot.bottom + _strip(s), base = plot.bottom + _xBaseline(s);
    final x = details.x;
    if (x is RawBandScale) {
      final n = xTicks.length, band = x.step.abs();
      if (n > 0) {
        final from = math.min(x.map(0), x.map(n - 1.0)) - band / 2;
        for (var i = 0; i <= n; i++) {
          _dashes(canvas, from + i * band, plot.top, strip, grid);
        }
      }
      for (final t in xTicks) {
        _text(
          canvas,
          t.label,
          words,
          t.position,
          base,
          align: .5,
          maxWidth: band,
          rtl: rtl,
        );
      }
    } else {
      // Numbers: a line at each tick, its label just past it. As Apple's, a label that would reach the next line, or the plot's end, is cut
      // short of it; the plot's far end has a line alone, as its label would start past it (no 200 at 140 to 200).
      final end = rtl ? plot.left : plot.right;
      for (final (i, t) in xTicks.indexed) {
        _dashes(canvas, t.position, plot.top, strip, grid);
        final next = i + 1 < xTicks.length ? xTicks[i + 1].position : end;
        final room = (next - t.position).abs() - 4;
        if (room < _textWidth('…', words)) continue;
        _text(
          canvas,
          t.label,
          words,
          t.position + (rtl ? -2 : 2),
          base,
          align: rtl ? 1 : 0,
          maxWidth: room,
          rtl: rtl,
        );
      }
      _dashes(canvas, plot.left, plot.top, strip, grid);
      _dashes(canvas, plot.right, plot.top, strip, grid);
    }
    // The legend under the labels, from the reading start (the same at accessibility 2).
    final names = legend;
    if (names != null) {
      _paintLegend(
        canvas,
        names: names,
        look: look,
        baseline: plot.bottom + _legendBaseline(s),
        width: details.size.width,
        rtl: rtl,
        symbol: (i, c) => points
            ? _pointPath(i, c)
            : _symbolPath(legendSymbols ? i : 0, c, 4),
      );
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      oldDelegate.look != look ||
      oldDelegate.fixedAxis != fixedAxis ||
      oldDelegate.legendSymbols != legendSymbols ||
      oldDelegate.points != points ||
      oldDelegate.details.plotArea != details.plotArea ||
      oldDelegate.details.size != details.size ||
      oldDelegate.details.textDirection != details.textDirection ||
      !listEquals(
        [for (final t in oldDelegate.yTicks) (t.label, t.position)],
        [for (final t in yTicks) (t.label, t.position)],
      ) ||
      !listEquals(
        [for (final t in oldDelegate.xTicks) (t.label, t.position)],
        [for (final t in xTicks) (t.label, t.position)],
      ) ||
      !listEquals(oldDelegate.legend, legend);
}

// A series' symbol round [c], [r] from its middle to its side, in Apple's order: a circle, a square .917 as wide, a triangle, a diamond
// and a pentagon, each as high as it is wide but the triangle, then the circle again.
Path _symbolPath(int series, Offset c, double r) {
  switch (series % 5) {
    case 0:
      return Path()..addOval(Rect.fromCircle(center: c, radius: r));
    case 1:
      final h = r * .917;
      return Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: 2 * h, height: 2 * h),
          Radius.circular(r * .17),
        ),
      );
    case 2:
      return Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r * 1.083, c.dy + r)
        ..lineTo(c.dx - r * 1.083, c.dy + r)
        ..close();
    case 3:
      final d = r * 1.083;
      return Path()
        ..moveTo(c.dx, c.dy - d)
        ..lineTo(c.dx + d, c.dy)
        ..lineTo(c.dx, c.dy + d)
        ..lineTo(c.dx - d, c.dy)
        ..close();
    default:
      // Its corners on a circle of 1.095 r, the box round them centred on [c].
      final k = r * 1.095,
          mid = c.dy + k * (1 - math.cos(math.pi / 5)) / 2,
          path = Path();
      for (var i = 0; i < 5; i++) {
        final a = -math.pi / 2 + i * 2 * math.pi / 5,
            p = Offset(c.dx + k * math.cos(a), mid + k * math.sin(a));
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
  }
}

// The value axis of bars that scroll: its lines across the view and its labels, still.
class _AxisPainter extends CustomPainter {
  const _AxisPainter({
    required this.look,
    required this.ticks,
    required this.plot,
    required this.rtl,
  });

  final _Look look;
  final List<RawScaleTick> ticks;
  final Rect plot;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = _stroke(look.grid, .5),
        words = look.text.merge(TextStyle(color: look.label));
    for (final t in ticks) {
      canvas.drawLine(
        Offset(plot.left, t.position),
        Offset(plot.right, t.position),
        grid,
      );
      _text(
        canvas,
        t.label,
        words,
        rtl ? plot.left - 4.67 : plot.right + 4.67,
        t.position + _cap * look.size / 2,
        align: rtl ? 1 : 0,
      );
    }
  }

  @override
  bool shouldRepaint(_AxisPainter oldDelegate) =>
      oldDelegate.look != look ||
      oldDelegate.plot != plot ||
      oldDelegate.rtl != rtl ||
      !listEquals(
        [for (final t in oldDelegate.ticks) t.label],
        [for (final t in ticks) t.label],
      );
}

class _RulePainter extends CustomPainter {
  const _RulePainter({
    required this.x,
    required this.top,
    required this.bottom,
    required this.color,
  });

  final double x, top, bottom;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
    Offset(x, top + 1),
    Offset(x, bottom),
    _stroke(color, 2)..strokeCap = StrokeCap.round,
  );

  @override
  bool shouldRepaint(_RulePainter oldDelegate) =>
      oldDelegate.x != x ||
      oldDelegate.top != top ||
      oldDelegate.bottom != bottom ||
      oldDelegate.color != color;
}

// The picked value of a line: a dot of its colour, 8 points across.
class _DotPainter extends CustomPainter {
  const _DotPainter({required this.at, required this.color});

  final Offset at;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawCircle(at, 4, Paint()..color = color);

  @override
  bool shouldRepaint(_DotPainter oldDelegate) =>
      oldDelegate.at != at || oldDelegate.color != color;
}

class _MarksPainter extends CustomPainter {
  const _MarksPainter({
    required this.details,
    required this.look,
    required this.kind,
    required this.symbols,
    required this.y,
  });

  final RawChartDetails details;
  final _Look look;
  final _Kind kind;
  final bool symbols;
  final RawLinearScale y;

  @override
  void paint(Canvas canvas, Size size) {
    switch (kind) {
      case _Kind.bar:
        _bars(canvas);
      case _Kind.line || _Kind.spark:
        _lines(canvas, area: false);
      case _Kind.area || _Kind.sparkArea:
        _lines(canvas, area: true);
      case _Kind.point:
        _points(canvas);
    }
  }

  // Points filled in their series' colour and symbol (circles 8 points across and crosses).
  void _points(Canvas canvas) {
    for (var s = 0; s < details.series.length; s++) {
      final paint = Paint()..color = look.colors[s];
      for (final p in details.series[s].points) {
        final v = p.y;
        if (v != null) {
          canvas.drawPath(
            _pointPath(s, Offset(details.x.map(p.x), y.map(v))),
            paint,
          );
        }
      }
    }
  }

  // Bars 0.7 of their band wide, their far corners rounded 1.67 points; series stack from the first up (37 of 52.57, 44.67 of 64, 36 of
  // 51).
  void _bars(Canvas canvas) {
    final x = details.x, series = details.series;
    final band = x is RawBandScale
        ? x.step.abs()
        : details.plotArea.width / math.max(1, series.first.points.length);
    final w = band * .7;
    final n = series.fold(0, (n, s) => math.max(n, s.points.length));
    for (var i = 0; i < n; i++) {
      // The last series each way is the one whose far end is rounded.
      int? lastUp, lastDown;
      for (var s = 0; s < series.length; s++) {
        final v = i < series[s].points.length ? series[s].points[i].y : null;
        if (v == null || v == 0) continue;
        if (v > 0) {
          lastUp = s;
        } else {
          lastDown = s;
        }
      }
      var up = 0.0, down = 0.0;
      for (var s = 0; s < series.length; s++) {
        final points = series[s].points;
        if (i >= points.length) continue;
        final v = points[i].y;
        if (v == null || v == 0) continue;
        final cx = x.map(points[i].x), from = v > 0 ? up : down, to = from + v;
        if (v > 0) {
          up = to;
        } else {
          down = to;
        }
        final a = y.map(from), b = y.map(to);
        final rect = Rect.fromLTRB(
          cx - w / 2,
          math.min(a, b),
          cx + w / 2,
          math.max(a, b),
        );
        final r = Radius.circular(math.min(1.67, rect.height / 2));
        final RRect shape;
        if (s != (v > 0 ? lastUp : lastDown)) {
          shape = RRect.fromRectAndRadius(rect, Radius.zero);
        } else if (v > 0) {
          shape = RRect.fromRectAndCorners(rect, topLeft: r, topRight: r);
        } else {
          shape = RRect.fromRectAndCorners(rect, bottomLeft: r, bottomRight: r);
        }
        canvas.drawRRect(shape, Paint()..color = look.colors[s]);
      }
    }
  }

  // Lines 2 points wide; an area filled whole down to 0 (AreaMark), or under a sparkline a fade of its colour from 30 % to nothing.
  void _lines(Canvas canvas, {required bool area}) {
    final plot = details.plotArea;
    for (var s = 0; s < details.series.length; s++) {
      final color = look.colors[s], path = Path(), dots = <Offset>[];
      var open = false;
      for (final p in details.series[s].points) {
        final v = p.y;
        if (v == null) {
          open = false;
          continue;
        }
        final o = Offset(details.x.map(p.x), y.map(v));
        dots.add(o);
        if (open) {
          path.lineTo(o.dx, o.dy);
        } else {
          path.moveTo(o.dx, o.dy);
          open = true;
        }
      }
      if (dots.isEmpty) continue;
      if (area && dots.length > 1) {
        final base = kind == _Kind.sparkArea
            ? plot.bottom
            : y.map(0.0.clamp(y.min, y.max));
        final fill = Path.from(path)
          ..lineTo(dots.last.dx, base)
          ..lineTo(dots.first.dx, base)
          ..close();
        final paint = Paint()..color = color;
        if (kind == _Kind.sparkArea) {
          paint.shader = GlassLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: color.a * .3),
              color.withValues(alpha: 0),
            ],
          ).createShader(plot);
        }
        canvas.drawPath(fill, paint);
        if (kind == _Kind.area) continue;
      }
      canvas.drawPath(
        path,
        _stroke(color, 2)
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      if (symbols) {
        for (final o in dots) {
          _symbol(canvas, s, o, color);
        }
      }
    }
  }

  // A series' symbol drawn 2 points wide round the page's colour: a ring 8 points across, a square of 7.33 (the two cities).
  void _symbol(Canvas canvas, int series, Offset at, Color color) {
    final shape = _symbolPath(series, at, 3);
    canvas
      ..drawPath(shape, Paint()..color = look.hole)
      ..drawPath(shape, _stroke(color, 2)..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_MarksPainter oldDelegate) =>
      oldDelegate.look != look ||
      oldDelegate.kind != kind ||
      oldDelegate.symbols != symbols ||
      oldDelegate.details.plotArea != details.plotArea ||
      oldDelegate.details.textDirection != details.textDirection ||
      oldDelegate.y.min != y.min ||
      oldDelegate.y.max != y.max ||
      oldDelegate.y.start != y.start ||
      oldDelegate.y.end != y.end ||
      !identical(oldDelegate.details.series, details.series) &&
          !listEquals(oldDelegate.details.series, details.series);
}

typedef _Steps = ({double min, double max, double step});

// How many steps a scale [length] points long holds: Apple's give a short one fewer (0 to 75 by 25 up 122 points, where 20 would be the
// least step; a heatmap's scale: 0 to 10 by 5 along 120).
int _most(double length) => (length / 40).floor().clamp(2, 4);

// Points' x on Apple's ticks: the ticks' span, and the room before and after the values' extent that the plot widens by to reach it.
class _Span {
  const _Span({
    required this.min,
    required this.max,
    required this.step,
    required this.before,
    required this.after,
  });

  final double min, max, step, before, after;

  // [d] with its plot and x widened to the ticks' span.
  RawChartDetails widen(RawChartDetails d) {
    final rtl = d.textDirection == TextDirection.rtl, p = d.plotArea;
    final plot = rtl
        ? Rect.fromLTRB(p.left - after, p.top, p.right + before, p.bottom)
        : Rect.fromLTRB(p.left - before, p.top, p.right + after, p.bottom);
    return RawChartDetails(
      size: d.size,
      plotArea: plot,
      x: RawLinearScale(
        min: min,
        max: max,
        start: rtl ? plot.right : plot.left,
        end: rtl ? plot.left : plot.right,
      ),
      y: d.y,
      xTicks: d.xTicks,
      yTicks: d.yTicks,
      series: d.series,
      active: d.active,
      activePosition: d.activePosition,
      activeBy: d.activeBy,
      states: d.states,
      textDirection: d.textDirection,
      direction: d.direction,
    );
  }
}

_Look _lookFor(
  BuildContext context,
  double dark,
  double strong,
  List<Color> colors,
) {
  final size = _labelSize(MediaQuery.textScalerOf(context));
  return _Look(
    grid: _grid.at(dark, strong),
    label: _second.at(dark, strong),
    ink: pageInk(context).at(dark, strong),
    rule: _rule.at(dark, strong),
    fill: _calloutFill.at(dark, strong),
    hole: _hole.at(dark, strong),
    colors: colors,
    text: DefaultTextStyle.of(context).style.merge(
      TextStyle(
        fontSize: size,
        height: 1,
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      ),
    ),
    size: size,
  );
}

// A finger held still [_holdFor] picks, keeps picking as it moves and lets go as it lifts; a tap goes on to what holds the chart.
Widget _holding(Object owner, ValueChanged<Offset?> at, Widget child) =>
    RawGestureDetector(
      gestures: {
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(
                duration: _holdFor,
                debugOwner: owner,
              ),
              (r) => r
                ..onLongPressStart = ((e) => at(e.localPosition))
                ..onLongPressMoveUpdate = ((e) => at(e.localPosition))
                ..onLongPressEnd = ((_) => at(null))
                ..onLongPressCancel = (() => at(null)),
            ),
      },
      child: child,
    );

double _textWidth(String words, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: words, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// The height of a line of [style]'s words.
double _lineHeight(TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: 'Mg', style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}

// How many columns apart labels [widths] wide must be, [step] apart, to keep [gap] between them: 1 while the widest fits, else the
// smallest of 2, 3, 4, 5, 6, 8, 10, 12... that does, or all of them (one label) when none does.
int _labelStride(List<double> widths, double step, double gap) {
  if (widths.isEmpty || step <= 0) return 1;
  final widest = widths.reduce(math.max);
  for (final k in [1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 20, 25, 30, 40, 50]) {
    if (k >= widths.length) break;
    if (widest + gap <= k * step) return k;
  }
  return widths.length;
}

// Every how many of a scale's labels, each in the middle of its place in [at], are drawn so that none comes nearer the next than [gap]:
// evenly, and always the first and the last, as a scale says nothing without its ends.
int _endsStride(List<double> widths, List<double> at, double gap) {
  final last = widths.length - 1;
  for (var k = 1; k < last; k++) {
    if (last % k != 0) continue;
    var fits = true;
    for (var i = k; i <= last; i += k) {
      final room = (at[i] - at[i - k]).abs();
      fits = fits && (widths[i] + widths[i - k]) / 2 + gap <= room;
    }
    if (fits) return k;
  }
  return math.max(last, 1);
}

// A legend's next line: 1.2 of the size and 7.63 points under the last (42.67 at 29.2 points; 56 at 40.3).
double _legendStep(double s) => 1.2 * s + 7.63;

// The room a legend of [lines] takes under a chart with no axes (17.33 at 11 points; 26.67 at 17.2).
double _legendRoom(double s, int lines) =>
    1.542 * s + (lines - 1) * _legendStep(s);

// A legend's entries in a grid: on one line while they fit, else in as many columns as fit, each as wide as its widest entry and 9 points
// from the next, the entries filling the lines from the reading start ('Other' under 'Rent', 'Food' 92.67 on; three columns). Each entry
// is its symbol 8 points across and its words 5.67 points on.
({int columns, List<double> widths}) _legendGrid(
  List<String> names,
  double width,
  TextStyle style,
) {
  final entries = [for (final n in names) 13.67 + _textWidth(n, style)];
  for (var columns = entries.length; columns > 1; columns--) {
    final widths = List<double>.filled(columns, 0);
    for (var i = 0; i < entries.length; i++) {
      widths[i % columns] = math.max(widths[i % columns], entries[i]);
    }
    if (widths.fold<double>(0, (a, b) => a + b) + 9 * (columns - 1) <= width) {
      return (columns: columns, widths: widths);
    }
  }
  return (columns: 1, widths: [entries.fold<double>(0, math.max)]);
}

// How many lines a legend takes.
int _legendLines(List<String> names, double width, TextStyle style) {
  if (names.isEmpty) return 1;
  final columns = _legendGrid(names, width, style).columns;
  return (names.length + columns - 1) ~/ columns;
}

// A legend from the reading start, its first line's baseline at [baseline], each entry's [symbol] in its colour.
void _paintLegend(
  Canvas canvas, {
  required List<String> names,
  required _Look look,
  required double baseline,
  required double width,
  required bool rtl,
  required Path Function(int i, Offset c) symbol,
}) {
  if (names.isEmpty) return;
  final s = look.size,
      words = look.text.merge(TextStyle(color: look.label)),
      grid = _legendGrid(names, width, look.text);
  for (var i = 0; i < names.length; i++) {
    final column = i % grid.columns,
        base = baseline + (i ~/ grid.columns) * _legendStep(s),
        middle = base - _cap * s / 2;
    var from = 0.0;
    for (var k = 0; k < column; k++) {
      from += grid.widths[k] + 9;
    }
    canvas.drawPath(
      symbol(i, Offset(rtl ? width - from - 4 : from + 4, middle)),
      Paint()..color = look.colors[i % look.colors.length],
    );
    final painter = TextPainter(
      text: TextSpan(text: names[i], style: words),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final at = from + 13.67;
    painter.paint(
      canvas,
      Offset(
        rtl ? width - at - painter.width : at,
        base - painter.computeDistanceToActualBaseline(TextBaseline.alphabetic),
      ),
    );
    painter.dispose();
  }
}

// A point's symbol, filled, in the order Apple gives series of points: a circle 8 points across, a cross, a triangle, a plus, a square, an
// asterisk and a diamond, then the circle again (the cross 8 points across with arms 2.8 thick, the plus 9.2 with 3.1, the asterisk 9.67
// high with 2.2).
Path _pointPath(int series, Offset c) {
  Path bars(List<double> turns, double half, double thick) {
    final path = Path();
    for (final turn in turns) {
      final bar = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: 2 * half,
              height: thick,
            ),
            Radius.circular(thick / 2),
          ),
        );
      path.addPath(bar.transform(Matrix4.rotationZ(turn).storage), c);
    }
    return path;
  }

  switch (series % 7) {
    case 0:
      return _symbolPath(0, c, 4);
    case 1:
      return bars(const [math.pi / 4, -math.pi / 4], 5.08, 2.8);
    case 2:
      return _symbolPath(2, c, 4);
    case 3:
      return bars(const [0, math.pi / 2], 4.6, 3.1);
    case 4:
      return _symbolPath(1, c, 4);
    case 5:
      return bars(const [math.pi / 2, math.pi / 6, -math.pi / 6], 4.83, 2.2);
    default:
      return _symbolPath(3, c, 4);
  }
}

// Colours blended in Oklab, as Apple's colour scale runs (its ten steps within 4 levels of an Oklab blend of its ends; 27 off blended in
// sRGB).
List<double> _oklab(Color c) {
  double linear(double v) =>
      v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
  double root(double v) => math.pow(v, 1 / 3).toDouble();
  final r = linear(c.r), g = linear(c.g), b = linear(c.b);
  final l = root(.4122214708 * r + .5363325363 * g + .0514459929 * b);
  final m = root(.2119034982 * r + .6806995451 * g + .1073969566 * b);
  final s = root(.0883024619 * r + .2817188376 * g + .6299787005 * b);
  return [
    .2104542553 * l + .7936177850 * m - .0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + .4505937099 * s,
    .0259040371 * l + .7827717662 * m - .8086757660 * s,
  ];
}

Color _fromOklab(List<double> lab, double alpha) {
  double cube(double v) => v * v * v;
  double gamma(double v) {
    final x = v.clamp(0.0, 1.0);
    return x <= .0031308
        ? 12.92 * x
        : 1.055 * math.pow(x, 1 / 2.4).toDouble() - .055;
  }

  final l = cube(lab[0] + .3963377774 * lab[1] + .2158037573 * lab[2]);
  final m = cube(lab[0] - .1055613458 * lab[1] - .0638541728 * lab[2]);
  final s = cube(lab[0] - .0894841775 * lab[1] - 1.2914855480 * lab[2]);
  return Color.from(
    alpha: alpha,
    red: gamma(4.0767416621 * l - 3.3077115913 * m + .2309699292 * s),
    green: gamma(-1.2684380046 * l + 2.6097574011 * m - .3413193965 * s),
    blue: gamma(-.0041960863 * l - .7034186147 * m + 1.7076147010 * s),
  );
}

Color _oklabMix(Color a, Color b, double t) {
  final x = _oklab(a), y = _oklab(b);
  return _fromOklab([
    for (var i = 0; i < 3; i++) x[i] + (y[i] - x[i]) * t,
  ], a.a + (b.a - a.a) * t);
}

// How far toward the page the scale's palest end lies, blended in Oklab: .785 in light, .744 in the dark, .759 and .798 with more contrast
// (within 2 to 5 levels of Apple's).
double _heatFade(double dark, double strong) {
  double mix(double a, double b, double t) => a + (b - a) * t;
  return mix(mix(.785, .744, dark), mix(.759, .798, dark), strong);
}

// The slice at [at]'s angle round the middle, as chartAngleSelection picks by angle alone.
int? _sliceAt(RawPieChartDetails d, Offset at) {
  final v = at - d.centre;
  if (v == Offset.zero) return null;
  final angle = math.atan2(v.dy, v.dx);
  for (var i = 0; i < d.slices.length; i++) {
    final s = d.slices[i];
    if (s.share <= 0) continue;
    final from = math.min(s.startAngle, s.startAngle + s.sweepAngle);
    if ((angle - from) % (2 * math.pi) <= s.sweepAngle.abs()) return i;
  }
  return null;
}

// A slice from [from] to [to] (radians, clockwise from three o'clock) between [inner] and [outer], its sides [inset] points in from their
// radii, shrunk by [corner] all round: a stroke [corner] wide each side round it brings it back with corners that round (SectorMark's
// angularInset and cornerRadius; gaps 2.8 points across at every radius).
Path _sectorPath(
  Offset c,
  double outer,
  double inner,
  double from,
  double to,
  double inset,
  double corner,
) {
  final side = inset + corner,
      far = outer - corner,
      near = inner > 0 ? inner + corner : 0.0,
      span = to - from;
  if (far <= 0) return Path();
  // Where the two sides meet, along the slice's middle.
  final apex = side / math.sin(span / 2);
  if (apex >= far) return Path();
  final out = math.asin(math.min(1, side / far));
  final path = Path()
    ..arcTo(
      Rect.fromCircle(center: c, radius: far),
      from + out,
      span - 2 * out,
      true,
    );
  if (near > apex) {
    final into = math.asin(math.min(1, side / near));
    path.arcTo(
      Rect.fromCircle(center: c, radius: near),
      to - into,
      -(span - 2 * into),
      false,
    );
  } else {
    final mid = (from + to) / 2;
    path.lineTo(c.dx + apex * math.cos(mid), c.dy + apex * math.sin(mid));
  }
  return path..close();
}

class _GlassPieChartState extends State<GlassPieChart> {
  // What a held finger picks, and the last layout it is found in.
  int? _held;
  RawPieChartDetails? _seen;

  void _holdAt(Offset? at) {
    final d = _seen;
    final next = at == null || d == null ? null : _sliceAt(d, at);
    if (next == _held) return;
    setState(() => _held = next);
    widget.onSelected?.call(next);
  }

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: widget.brightness,
    builder: (context, dark, strong) {
      final look = _lookFor(context, dark, strong, [
        for (var i = 0; i < widget.slices.length; i++)
          widget.slices[i].color ??
              chartTones[i % chartTones.length].at(dark, strong),
      ]);
      // Apple's pie with no values draws nothing, not even its legend.
      if (widget.slices.every((s) => s.value <= 0)) {
        return Semantics(
          label: widget.semanticLabel,
          child: const SizedBox.expand(),
        );
      }
      final names = [for (final s in widget.slices) s.label],
          rtl = Directionality.of(context) == TextDirection.rtl;
      return _Answers(
        enabled: widget.enabled,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth.isFinite ? box.maxWidth : 300.0;
            final room = _legendRoom(
              look.size,
              _legendLines(names, width, look.text),
            );
            return RawPieChart(
              slices: [
                for (final s in widget.slices)
                  RawPieSlice(label: s.label, value: math.max(0, s.value)),
              ],
              semanticLabel: widget.semanticLabel,
              padding: EdgeInsets.only(bottom: room),
              holeRadius: widget.innerRadius,
              valueFormat: widget.valueFormat,
              interaction: RawChartInteraction.dragOnly,
              onActiveSliceChanged: widget.onSelected,
              motion: Moves.of(context) == Moves.all ? null : RawMotion.none,
              builder: (context, d) {
                _seen = d;
                _Answers.tell(context, d.states);
                final active = d.active ?? _held, centre = widget.centerBuilder;
                return _holding(
                  this,
                  _holdAt,
                  Stack(
                    clipBehavior: Clip.none,
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: _PiePainter(
                          details: d,
                          look: look,
                          names: names,
                          active: active,
                          inset: widget.angularInset,
                          corner: widget.cornerRadius,
                          legendTop: d.size.height - room,
                          rtl: rtl,
                        ),
                      ),
                      if (centre != null)
                        Positioned.fromRect(
                          rect: Rect.fromCircle(
                            center: d.centre,
                            radius:
                                (d.holeRadius > 0 ? d.holeRadius : d.radius) /
                                math.sqrt2,
                          ),
                          child: Center(child: centre(context, active)),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      );
    },
  );
}

// A pie as drawn: its slices, the others at 30 % while one is picked (Apple's sample: .opacity(.3)), and the legend under it, its baseline
// 1.302 of the size under the plot (the dots' middles 10.67 under the ring at 11 points, 38.67 at 40.3).
class _PiePainter extends CustomPainter {
  const _PiePainter({
    required this.details,
    required this.look,
    required this.names,
    required this.active,
    required this.inset,
    required this.corner,
    required this.legendTop,
    required this.rtl,
  });

  final RawPieChartDetails details;
  final _Look look;
  final List<String> names;
  final int? active;
  final double inset, corner, legendTop;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details, c = d.centre;
    // One slice is the whole ring: no sides to stand in or round.
    final whole = d.slices.where((s) => s.share > 0).length == 1;
    for (var i = 0; i < d.slices.length; i++) {
      final slice = d.slices[i];
      if (slice.share <= 0) continue;
      final color = active == null || active == i
          ? look.colors[i]
          : look.colors[i].withValues(alpha: look.colors[i].a * .3);
      if (whole) {
        final ring = Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(Rect.fromCircle(center: c, radius: d.radius));
        if (d.holeRadius > 0) {
          ring.addOval(Rect.fromCircle(center: c, radius: d.holeRadius));
        }
        canvas.drawPath(ring, Paint()..color = color);
        continue;
      }
      final from = math.min(
        slice.startAngle,
        slice.startAngle + slice.sweepAngle,
      );
      final path = _sectorPath(
        c,
        d.radius,
        d.holeRadius,
        from,
        from + slice.sweepAngle.abs(),
        inset,
        corner,
      );
      if (corner <= 0) {
        canvas.drawPath(path, Paint()..color = color);
        continue;
      }
      // Its fill and the stroke round it in one layer, so a faded slice fades once.
      final solid = color.withValues(alpha: 1), faded = color.a < 1;
      if (faded) {
        canvas.saveLayer(
          Rect.fromCircle(center: c, radius: d.radius + 1),
          Paint()..color = Color.fromRGBO(0, 0, 0, color.a),
        );
      }
      canvas
        ..drawPath(path, Paint()..color = solid)
        ..drawPath(
          path,
          _stroke(solid, 2 * corner)..strokeJoin = StrokeJoin.round,
        );
      if (faded) canvas.restore();
    }
    _paintLegend(
      canvas,
      names: names,
      look: look,
      baseline: legendTop + 1.302 * look.size,
      width: size.width,
      rtl: rtl,
      symbol: (i, o) => _symbolPath(0, o, 4),
    );
  }

  @override
  bool shouldRepaint(_PiePainter oldDelegate) =>
      oldDelegate.details != details ||
      oldDelegate.look != look ||
      oldDelegate.active != active ||
      oldDelegate.inset != inset ||
      oldDelegate.corner != corner ||
      oldDelegate.legendTop != legendTop ||
      oldDelegate.rtl != rtl ||
      !listEquals(oldDelegate.names, names);
}

// The cell under [at], held within the grid as a finger drifts past its edge.
RawHeatmapCell? _cellAt(RawHeatmapDetails d, Offset at) {
  if (d.rows == 0 || d.columns == 0) return null;
  final g = d.grid;
  final r = ((at.dy - g.top) / (g.height / d.rows)).floor().clamp(
    0,
    d.rows - 1,
  );
  final drawn = ((at.dx - g.left) / (g.width / d.columns)).floor().clamp(
    0,
    d.columns - 1,
  );
  final cell = RawHeatmapCell(
    r,
    d.textDirection == TextDirection.rtl ? d.columns - 1 - drawn : drawn,
  );
  return d.valueAt(cell) == null ? null : cell;
}

class _GlassHeatmapState extends State<GlassHeatmap> {
  // What a held finger picks, and the last layout it is found in.
  RawHeatmapCell? _held;
  RawHeatmapDetails? _seen;

  void _holdAt(Offset? at) {
    final d = _seen;
    final next = at == null || d == null ? null : _cellAt(d, at);
    if (next == _held) return;
    setState(() => _held = next);
    widget.onSelected?.call(next);
  }

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: widget.brightness,
    builder: (context, dark, strong) {
      final color = widget.color ?? chartTones.first.at(dark, strong),
          look = _lookFor(context, dark, strong, [color]);
      var lo = double.infinity, hi = -double.infinity;
      for (final row in widget.values) {
        for (final v in row) {
          if (v == null) continue;
          lo = math.min(lo, v);
          hi = math.max(hi, v);
        }
      }
      // Apple's chart with no values draws nothing.
      if (lo > hi) {
        return Semantics(
          label: widget.semanticLabel,
          child: const SizedBox.expand(),
        );
      }
      lo = widget.min ?? lo;
      hi = widget.max ?? hi;
      final l = RawWidgetsLocalizations.of(context), s = look.size;
      // The scale's labels along its 120 points: Apple's ticks over the values (0, 5 and 10 for 0 to 9); none for one value.
      var ticks = const <RawScaleTick>[];
      var span = (min: lo, max: hi);
      if (widget.showLegend && hi > lo) {
        final steps = _steps(lo, hi, most: _most(120));
        span = (min: steps.min, max: steps.max);
        ticks = _ticksOf(
          RawLinearScale(min: steps.min, max: steps.max, start: 0, end: 120),
          steps.min,
          steps.max,
          steps.step,
          l,
          widget.valueFormat,
        );
      }
      // Under the grid: the columns' names; the scale 8.33 under them and 12 high; its labels' row, or 5.67 with none (58.33 at 11 points,
      // 126.33 at 40.3; 44).
      final under =
          _strip(s) +
          (!widget.showLegend
              ? 0.0
              : 20.33 + (ticks.isEmpty ? 5.67 : _strip(s) + 2));
      final cool = _oklabMix(color, look.hole, _heatFade(dark, strong));
      String words(double? v) =>
          v == null ? '' : _written(v, l, widget.valueFormat);
      String name(List<String> names, int i) =>
          i < names.length ? names[i] : l.formatDecimal(i + 1);
      return _Answers(
        enabled: widget.enabled,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth.isFinite ? box.maxWidth : 300.0,
                rows = widget.values.length;
            // The rows' names in a column at the reading start, 8 points from the grid, never more than two fifths of the chart.
            final gutter = math.min(
              _HeatPainter.nameGap +
                  widget.rowLabels
                      .take(rows)
                      .fold<double>(
                        0,
                        (w, n) => math.max(w, _textWidth(n, look.text)),
                      ),
              width * .4,
            );
            // Each row at least a line of its name and a quarter of its size more, so names never touch: the chart grows as far as what
            // holds it lets it (the example's card).
            final line = _lineHeight(look.text),
                gap = (look.text.fontSize ?? 11) / 4;
            final least = rows * (line + gap) + under;
            return ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.min(least, box.maxHeight),
              ),
              child: RawHeatmap(
                values: widget.values,
                rowLabels: widget.rowLabels,
                columnLabels: widget.columnLabels,
                semanticLabel: widget.semanticLabel,
                min: widget.min,
                max: widget.max,
                padding: EdgeInsetsDirectional.only(
                  start: gutter,
                  bottom: under,
                ),
                valueFormat: widget.valueFormat,
                interaction: RawChartInteraction.dragOnly,
                onActiveCellChanged: widget.onSelected,
                builder: (context, d) {
                  _seen = d;
                  _Answers.tell(context, d.states);
                  final active = d.active ?? _held;
                  return _holding(
                    this,
                    _holdAt,
                    Stack(
                      clipBehavior: Clip.none,
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(
                          painter: _HeatPainter(
                            details: d,
                            look: look,
                            cool: cool,
                            lo: lo,
                            hi: hi,
                            ratio: widget.cellRatio,
                            corner: widget.cornerRadius,
                            colorOf: widget.colorOf,
                            rowLine: line + gap,
                            rowLabels: widget.rowLabels,
                            columnLabels: widget.columnLabels,
                            legend: widget.showLegend,
                            ticks: ticks,
                            span: span,
                            active: active,
                          ),
                        ),
                        if (active != null)
                          ExcludeSemantics(
                            child: CustomSingleChildLayout(
                              delegate: _CalloutPlace(
                                x: d.cellRect(active).center.dx,
                                bottom: d.grid.top - 10,
                              ),
                              child:
                                  widget.calloutBuilder?.call(
                                    context,
                                    active,
                                  ) ??
                                  GlassChartCallout(
                                    title:
                                        '${name(widget.rowLabels, active.row)}, ${name(widget.columnLabels, active.column)}',
                                    value: words(d.valueAt(active)),
                                    brightness: widget.brightness,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
    },
  );
}

// A heatmap as drawn: the rule from the callout to a picked cell's column, the cells, a ring round the picked one, the names and the colour scale. The cells stand so near each other
// that lines between them would only outline them.
class _HeatPainter extends CustomPainter {
  const _HeatPainter({
    required this.details,
    required this.look,
    required this.cool,
    required this.lo,
    required this.hi,
    required this.ratio,
    required this.corner,
    required this.colorOf,
    required this.rowLine,
    required this.rowLabels,
    required this.columnLabels,
    required this.legend,
    required this.ticks,
    required this.span,
    required this.active,
  });

  final RawHeatmapDetails details;
  final _Look look;
  final Color cool;
  final double lo, hi, ratio, corner, rowLine;
  final Color Function(double value)? colorOf;
  final bool legend;
  final List<String> rowLabels, columnLabels;
  final List<RawScaleTick> ticks;
  final ({double min, double max}) span;
  final RawHeatmapCell? active;

  // How far the rows' names end before the grid.
  static const nameGap = 8.0;

  // A value's colour: the scale's from its palest to its full colour; a single value's halfway.
  Color _shade(double v) => _oklabMix(
    cool,
    look.colors.first,
    hi > lo ? ((v - lo) / (hi - lo)).clamp(0.0, 1.0) : .5,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final d = details,
        g = d.grid,
        s = look.size,
        rtl = d.textDirection == TextDirection.rtl;
    final rows = d.rows,
        columns = d.columns,
        band = rows == 0 ? 0.0 : g.height / rows,
        step = columns == 0 ? 0.0 : g.width / columns;
    final words = look.text.merge(TextStyle(color: look.label));
    final a = active;
    if (a != null) {
      final x = d.cellRect(a).center.dx;
      canvas.drawLine(
        Offset(x, g.top - 9),
        Offset(x, g.top),
        _stroke(look.rule, 2)..strokeCap = StrokeCap.round,
      );
    }
    // Each cell in the middle of its column and its row.
    RRect cell(RawHeatmapCell at) {
      final area = d.cellRect(at);
      return RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: area.center,
          width: area.width * ratio,
          height: area.height * ratio,
        ),
        Radius.circular(corner),
      );
    }

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < d.values[r].length; c++) {
        final v = d.values[r][c];
        if (v == null) continue;
        canvas.drawRRect(
          cell(RawHeatmapCell(r, c)),
          Paint()..color = colorOf?.call(v) ?? _shade(v),
        );
      }
    }
    if (a != null) {
      canvas.drawRRect(cell(a).inflate(1), _stroke(look.ink, 2));
    }
    // The rows' names end beside the grid, their capitals' middles on their row's. Where a box too short to grow leaves rows under a line,
    // every second, third... name from the top, so none touch.
    final everyRow = _labelStride(List.filled(rows, rowLine), band, 0);
    for (var r = 0; r < rows && r < rowLabels.length; r += everyRow) {
      _text(
        canvas,
        rowLabels[r],
        words,
        rtl ? g.right + nameGap : g.left - nameGap,
        g.top + (r + .5) * band + _cap * s / 2,
        align: rtl ? 0 : 1,
        maxWidth: (rtl ? size.width - g.right : g.left) - nameGap,
      );
    }
    // The columns' names under the grid, in each one's middle. Where the widest doesn't fit its column with a quarter of a letter's height
    // to spare, every second, third... name from the reading start, as Swift Charts strides an axis it can't fit; so names never touch.
    final every = _labelStride(
      [for (final l in columnLabels.take(columns)) _textWidth(l, words)],
      step,
      (words.fontSize ?? 11) / 4,
    );
    for (var c = 0; c < columns && c < columnLabels.length; c += every) {
      _text(
        canvas,
        columnLabels[c],
        words,
        d.cellRect(RawHeatmapCell(0, c)).center.dx,
        g.bottom + _xBaseline(s),
        align: .5,
        maxWidth: math.min(every * step - (words.fontSize ?? 11) / 4, g.width),
        rtl: rtl,
      );
    }
    if (!legend) return;
    // The scale: 120 points by 12, 8.33 under the columns' names, its first label's middle at its start (20 to 140 under a grid from 16,
    // '0' on 20); a single value's, the full colour alone from the grid's start.
    final top = g.bottom + _strip(s) + 8.33;
    final first = ticks.isEmpty ? 0.0 : _textWidth(ticks.first.label, words),
        start = rtl ? g.right - first / 2 : g.left + first / 2;
    final bar = Rect.fromLTWH(rtl ? start - 120 : start, top, 120, 12);
    if (ticks.isEmpty) {
      canvas.drawRect(bar, Paint()..color = look.colors.first);
      return;
    }
    // Its colours over the ticks' span, the values' from their least to their greatest and still past them (full from 9).
    final width = span.max - span.min,
        from = ((lo - span.min) / width).clamp(0.0, 1.0),
        to = ((hi - span.min) / width).clamp(0.0, 1.0);
    final at = <double>{
      0,
      1,
      for (var k = 0; k <= 12; k++) from + (to - from) * k / 12,
    }.toList()..sort();
    canvas.drawRect(
      bar,
      Paint()
        ..shader = GlassLinearGradient(
          begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
          end: rtl ? Alignment.centerLeft : Alignment.centerRight,
          colors: [for (final p in at) _shade(span.min + width * p)],
          stops: at,
        ).createShader(bar),
    );
    final widths = [for (final t in ticks) _textWidth(t.label, words)];
    final everyTick = _endsStride(widths, [
      for (final t in ticks) t.position,
    ], (words.fontSize ?? 11) / 4);
    for (var i = 0; i < ticks.length; i += everyTick) {
      final t = ticks[i];
      _text(
        canvas,
        t.label,
        words,
        start + (rtl ? -t.position : t.position),
        top + 14.33 + _xBaseline(s),
        align: .5,
      );
    }
  }

  @override
  bool shouldRepaint(_HeatPainter oldDelegate) =>
      oldDelegate.details != details ||
      oldDelegate.look != look ||
      oldDelegate.cool != cool ||
      oldDelegate.lo != lo ||
      oldDelegate.hi != hi ||
      oldDelegate.ratio != ratio ||
      oldDelegate.corner != corner ||
      oldDelegate.colorOf != colorOf ||
      oldDelegate.legend != legend ||
      oldDelegate.span != span ||
      oldDelegate.active != active ||
      !listEquals(oldDelegate.rowLabels, rowLabels) ||
      !listEquals(oldDelegate.columnLabels, columnLabels) ||
      !listEquals(
        [for (final t in oldDelegate.ticks) (t.label, t.position)],
        [for (final t in ticks) (t.label, t.position)],
      );
}
