/// Chart scales: values (a number, a time's milliseconds, a category's
/// index) to positions on screen and back, and the ticks between, labelled
/// in the reader's numbers and dates, and [RawChartValueFormat], a
/// value's text with its unit. No widgets: [RawChart] makes them for its
/// plot, and a design system may make its own.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'chart.dart' show RawChart, RawPieChart;
import 'date_field.dart' show RawTimeOfDay;
import 'internal/decimal.dart' as decimal;
import 'localizations.dart';

/// A tick on a scale: a [value], its [position], its [label].
///
/// {@category Data display}
@immutable
class RawScaleTick {
  /// A tick at [position] that marks [value], labelled [label].
  const RawScaleTick({
    required this.value,
    required this.position,
    required this.label,
    this.fractionDigits,
  });

  /// The value it marks: a number, a time's milliseconds since the epoch,
  /// or a category's index.
  final double value;

  /// Where it stands, in the scale's positions.
  final double position;

  /// Its label, in the reader's numbers and dates.
  final String label;

  /// The decimals its scale writes every tick's value with (a step of 0.2
  /// writes 1), so a format writes them alike
  /// ([RawChartValueFormat.labelTicks]); null for a category's or a
  /// time's tick.
  final int? fractionDigits;

  /// The width of the widest of [ticks]' labels set in [style] at
  /// [textScaler], for the room a design system keeps for them beside a plot
  /// ([RawChart.yLabelGutter]); 0 when there are none.
  ///
  /// ```dart
  /// RawScaleTick.widestLabel(
  ///   details.yTicks,
  ///   style: const TextStyle(fontSize: 12),
  ///   textScaler: MediaQuery.textScalerOf(context),
  /// )
  /// ```
  static double widestLabel(
    Iterable<RawScaleTick> ticks, {
    required TextStyle style,
    TextScaler textScaler = TextScaler.noScaling,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    var widest = 0.0;
    final painter = TextPainter(
      textDirection: textDirection,
      textScaler: textScaler,
    );
    for (final tick in ticks) {
      painter
        ..text = TextSpan(text: tick.label, style: style)
        ..layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    return widest;
  }

  /// How many ticks apart an axis's labels stand, so they read at one even
  /// step and none touches the next: 1 labels every tick, 2 every second, 3
  /// every third, counted from the first. It is the least step at which the
  /// labels keep [gap] between them.
  ///
  /// [labels] are the labels' starts and ends along the axis, in the ticks'
  /// order, each where it would be drawn (centred on its tick, or held inside
  /// the chart's edge). The axis may run either way, so a right to left chart
  /// passes its ticks as they are.
  ///
  /// ```dart
  /// final step = RawScaleTick.labelStep([
  ///   for (final (i, tick) in details.xTicks.indexed)
  ///     (tick.position - widths[i] / 2, tick.position + widths[i] / 2),
  /// ], gap: 8);
  /// for (var i = 0; i < details.xTicks.length; i += step) {
  ///   // Draw the label of tick i.
  /// }
  /// ```
  static int labelStep(List<(double, double)> labels, {double gap = 0}) {
    bool clear(int step) {
      for (var i = step; i < labels.length; i += step) {
        final (before, after) = labels[i - step].$1 <= labels[i].$1
            ? (labels[i - step], labels[i])
            : (labels[i], labels[i - step]);
        if (before.$2 + gap > after.$1) return false;
      }
      return true;
    }

    var step = 1;
    while (!clear(step)) {
      step++;
    }
    return step;
  }

  @override
  bool operator ==(Object other) =>
      other is RawScaleTick &&
      other.value == value &&
      other.position == position &&
      other.label == label &&
      other.fractionDigits == fractionDigits;

  @override
  int get hashCode => Object.hash(value, position, label, fractionDigits);

  @override
  String toString() => 'RawScaleTick($label at $position)';
}

/// Values to positions and back.
///
/// ```dart
/// const RawLinearScale(min: 0, max: 100, start: 0, end: 300).map(50)
/// ```
///
/// {@category Data display}
abstract class RawScale {
  /// A scale over the positions [start] to [end].
  const RawScale({required this.start, required this.end});

  /// The position of the least value (left, or right when the scale runs
  /// right to left; the bottom of a y scale).
  final double start;

  /// The position of the greatest value.
  final double end;

  /// The position of [value].
  double map(double value);

  /// The value at [position].
  double invert(double position);

  /// About [count] ticks across the scale, labelled for [localizations].
  List<RawScaleTick> ticks(
    RawWidgetsLocalizations localizations, {
    int count = 5,
  });
}

/// A number line: [min] at [start], [max] at [end].
///
/// ```dart
/// RawLinearScale.nice(min: 3, max: 97, start: 300, end: 0)
/// ```
///
/// {@category Data display}
class RawLinearScale extends RawScale {
  /// A scale from [min] to [max] exactly.
  const RawLinearScale({
    required this.min,
    required this.max,
    required super.start,
    required super.end,
    this.divisions,
  }) : assert(divisions == null || divisions > 0);

  /// A scale widened to whole ticks: [min] and [max] out to the nearest
  /// multiples of a 1, 2 or 5 × 10ⁿ step that gives about [tickCount]
  /// ticks, and to 0 when [includeZero]. A single value widens by one
  /// each way; zeros alone with [includeZero] (an empty week) run from 0 up
  /// in whole steps, as a week with data counts (0 1 2 3 4 for about five
  /// ticks, or one step per division), never below zero. With [divisions],
  /// the scale covers the data in exactly that many equal intervals,
  /// rounding the span up to 1, 2, 2.5 or 5 × 10ⁿ.
  factory RawLinearScale.nice({
    required double min,
    required double max,
    required double start,
    required double end,
    int tickCount = 5,
    bool includeZero = false,
    int? divisions,
  }) {
    assert(divisions == null || divisions > 0);
    var lo = math.min(min, max);
    var hi = math.max(min, max);
    if (includeZero) {
      lo = math.min(lo, 0);
      hi = math.max(hi, 0);
    }
    if (lo == hi && includeZero && lo == 0) {
      // Nothing to scale but zero: count up from it in ones.
      var ones = divisions ?? math.max(1, tickCount - 1);
      while (divisions == null &&
          _tickStep(0, ones.toDouble(), tickCount) < 1) {
        ones++;
      }
      return RawLinearScale(
        min: 0,
        max: ones.toDouble(),
        start: start,
        end: end,
        divisions: divisions,
      );
    }
    if (lo == hi) {
      // One is lost in a value with no room for units: a thousandth there.
      final by = lo.abs() < 1e15 ? 1.0 : lo.abs() / 1000;
      lo = math.max(-double.maxFinite, lo - by);
      hi = math.min(double.maxFinite, hi + by);
    }
    if (divisions != null) {
      final range = hi - lo;
      // Wider than a double holds: the data's own ends.
      if (range > double.maxFinite / 10) {
        return RawLinearScale(
          min: lo,
          max: hi,
          start: start,
          end: end,
          divisions: divisions,
        );
      }
      final unit = math
          .pow(10.0, (math.log(range) / math.ln10).floor())
          .toDouble();
      final span = const [1.0, 2.0, 2.5, 5.0, 10.0]
          .map((factor) => factor * unit)
          .firstWhere((width) => width >= range, orElse: () => 10 * unit);
      final step = span / divisions;
      // Keep zero on an end for a one-sided domain that includes it. For
      // other domains align the lower bound to a step if both ends fit.
      final aligned = (lo / step).floorToDouble() * step;
      final lower = hi == 0
          ? -span
          : aligned + span >= hi
          ? aligned
          : lo;
      return RawLinearScale(
        min: lower,
        max: math.max(hi, lower + span),
        start: start,
        end: end,
        divisions: divisions,
      );
    }
    // Until the step holds: widening can change it, and the ticks are read
    // at the step of the widened bounds (d3's nice).
    double? last;
    for (var i = 0; i < 10; i++) {
      final step = _tickStep(lo, hi, tickCount);
      if (step == last) break;
      lo = math.max(
        -double.maxFinite,
        _onStep((lo / step).floorToDouble() * step, step),
      );
      hi = math.min(
        double.maxFinite,
        _onStep((hi / step).ceilToDouble() * step, step),
      );
      last = step;
    }
    return RawLinearScale(min: lo, max: hi, start: start, end: end);
  }

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The exact number of equal intervals, or null to choose whole-number
  /// steps for the tick count requested by [ticks].
  final int? divisions;

  @override
  double map(double value) {
    if (max == min) return (start + end) / 2;
    final span = max - min;
    // Halves where the span passes the largest double.
    final share = span.isFinite
        ? (value - min) / span
        : (value / 2 - min / 2) / (max / 2 - min / 2);
    return start + share * (end - start);
  }

  @override
  double invert(double position) {
    if (end == start) return min;
    final share = (position - start) / (end - start);
    final span = max - min;
    return span.isFinite ? min + share * span : min * (1 - share) + max * share;
  }

  @override
  List<RawScaleTick> ticks(
    RawWidgetsLocalizations localizations, {
    int count = 5,
  }) {
    if (max <= min) {
      return [
        RawScaleTick(
          value: min,
          position: map(min),
          label: localizations.formatDecimal(min),
          fractionDigits: decimal.decimalsOf(min),
        ),
      ];
    }
    if (divisions case final n?) {
      final span = max - min;
      final step = span.isFinite ? span / n : max / n - min / n;
      final digits = math.min(
        math.max(decimal.decimalsOf(min), decimal.decimalsOf(step)),
        math.max(
              0,
              -(math.log(math.max(step, double.minPositive)) / math.ln10)
                  .floor(),
            ) +
            2,
      );
      return [
        for (var i = 0; i <= n; i++)
          if (i == n
                  ? max
                  : span.isFinite
                  ? min + i * step
                  : min * (1 - i / n) + max * (i / n)
              case final value)
            RawScaleTick(
              value: value,
              position: map(value),
              label: localizations.formatDecimal(value, fractionDigits: digits),
              fractionDigits: digits,
            ),
      ];
    }
    final step = _tickStep(min, max, count);
    final digits = decimal.decimalsOf(step);
    final first = (min / step - 1e-9).ceil();
    final last = (max / step + 1e-9).floor();
    return [
      for (var i = first; i <= last; i++)
        if (_onStep(i * step, step) case final value)
          RawScaleTick(
            value: value,
            position: map(value),
            label: localizations.formatDecimal(value, fractionDigits: digits),
            fractionDigits: digits,
          ),
    ];
  }

  @override
  String toString() => 'RawLinearScale($min–$max → $start–$end)';
}

// A multiple of [step] with no more decimals than it has (0.3, not
// 0.30000000000000004); as it is for a step finer than decimals are counted.
double _onStep(double value, double step) =>
    step < 1e-9 ? value : decimal.roundTo(value, decimal.decimalsOf(step));

// A 1, 2 or 5 × 10ⁿ step giving about [count] ticks from [lo] to [hi]
// (d3's tickStep).
double _tickStep(double lo, double hi, int count) {
  final n = math.max(1, count);
  final span = hi - lo;
  final raw = span.isFinite ? span / n : hi / n - lo / n;
  // Too near 0 to part in steps.
  if (raw <= 0) return span;
  final power = (math.log(raw) / math.ln10).floor();
  // A double's power: 10¹⁹ is past the largest int.
  final unit = math.pow(10.0, power).toDouble();
  final error = raw / unit;
  final factor = error >= 7.071
      ? 10
      : error >= 3.162
      ? 5
      : error >= 1.414
      ? 2
      : 1;
  return decimal.roundTo(factor * unit, math.max(0, -power));
}

/// A calendar step a time scale ticks on.
enum _Unit { second, minute, hour, day, week, month, year }

// The steps a time scale tries, shortest first.
const List<(_Unit, int)> _timeSteps = [
  (_Unit.second, 1),
  (_Unit.second, 5),
  (_Unit.second, 15),
  (_Unit.second, 30),
  (_Unit.minute, 1),
  (_Unit.minute, 5),
  (_Unit.minute, 15),
  (_Unit.minute, 30),
  (_Unit.hour, 1),
  (_Unit.hour, 3),
  (_Unit.hour, 6),
  (_Unit.hour, 12),
  (_Unit.day, 1),
  (_Unit.day, 2),
  (_Unit.week, 1),
  (_Unit.month, 1),
  (_Unit.month, 3),
  (_Unit.month, 6),
  (_Unit.year, 1),
];

int _approxMs(_Unit unit, int n) =>
    n *
    switch (unit) {
      _Unit.second => 1000,
      _Unit.minute => 60000,
      _Unit.hour => 3600000,
      _Unit.day => 86400000,
      _Unit.week => 604800000,
      _Unit.month => 2629746000,
      _Unit.year => 31556952000,
    };

/// Time, in local dates: [min] at [start], [max] at [end]. Its values are
/// milliseconds since the epoch ([DateTime.millisecondsSinceEpoch]); its
/// ticks fall on calendar steps (seconds to years) and read as the
/// reader's times and dates.
///
/// ```dart
/// RawTimeScale(
///   min: DateTime(2026),
///   max: DateTime(2026, 12),
///   start: 0,
///   end: 300,
/// )
/// ```
///
/// {@category Data display}
class RawTimeScale extends RawScale {
  /// A scale from [min] to [max] exactly.
  RawTimeScale({
    required this.min,
    required this.max,
    required super.start,
    required super.end,
  }) : _linear = RawLinearScale(
         min: min.millisecondsSinceEpoch.toDouble(),
         max: max.millisecondsSinceEpoch.toDouble(),
         start: start,
         end: end,
       );

  /// A scale widened to the calendar steps around [min] and [max] that
  /// give about [tickCount] ticks (a month's first day, a year's).
  factory RawTimeScale.nice({
    required DateTime min,
    required DateTime max,
    required double start,
    required double end,
    int tickCount = 5,
  }) {
    var lo = min.isAfter(max) ? max : min;
    var hi = min.isAfter(max) ? min : max;
    if (lo == hi) {
      lo = lo.subtract(const Duration(days: 1));
      hi = hi.add(const Duration(days: 1));
    }
    // Until the step holds, as for numbers.
    (_Unit, int)? last;
    for (var i = 0; i < 10; i++) {
      final step = _stepFor(lo, hi, tickCount);
      if (step == last) break;
      final (unit, n) = step;
      final ceil = _floor(hi, unit, n);
      hi = ceil.isBefore(hi) ? _add(ceil, unit, n) : ceil;
      lo = _floor(lo, unit, n);
      last = step;
    }
    return RawTimeScale(min: lo, max: hi, start: start, end: end);
  }

  /// The earliest time.
  final DateTime min;

  /// The latest time.
  final DateTime max;

  final RawLinearScale _linear;

  /// The position of [time].
  double mapDate(DateTime time) => map(time.millisecondsSinceEpoch.toDouble());

  @override
  double map(double value) => _linear.map(value);

  @override
  double invert(double position) => _linear.invert(position);

  @override
  List<RawScaleTick> ticks(
    RawWidgetsLocalizations localizations, {
    int count = 5,
  }) {
    final (unit, n) = _stepFor(min, max, count);
    final ticks = <RawScaleTick>[];
    var at = _floor(min, unit, n);
    if (at.isBefore(min)) at = _add(at, unit, n);
    while (!at.isAfter(max) && ticks.length < 1000) {
      final value = at.millisecondsSinceEpoch.toDouble();
      ticks.add(
        RawScaleTick(
          value: value,
          position: map(value),
          label: _label(localizations, at, unit),
        ),
      );
      at = _add(at, unit, n);
    }
    return ticks;
  }

  /// [time] labelled as a tick on a scale this long would be: a time of
  /// day within a day or two, a month and day within months, a month
  /// within years (January as its year), a year beyond.
  String label(RawWidgetsLocalizations localizations, DateTime time) =>
      _label(localizations, time, _stepFor(min, max, 5).$1);

  static String _label(RawWidgetsLocalizations l, DateTime at, _Unit unit) =>
      switch (unit) {
        _Unit.second => l.formatTimeOfDay(
          RawTimeOfDay.fromDateTime(at),
          showSeconds: true,
        ),
        _Unit.minute ||
        _Unit.hour => l.formatTimeOfDay(RawTimeOfDay.fromDateTime(at)),
        _Unit.day || _Unit.week => l.formatShortMonthDay(at),
        _Unit.month =>
          at.month == 1 ? l.formatYear(at) : l.formatShortMonth(at),
        _Unit.year => l.formatYear(at),
      };

  static (_Unit, int) _stepFor(DateTime lo, DateTime hi, int count) {
    final target =
        (hi.millisecondsSinceEpoch - lo.millisecondsSinceEpoch) /
        math.max(1, count);
    for (final (unit, n) in _timeSteps) {
      if (_approxMs(unit, n) >= target) return (unit, n);
    }
    // Years: a 1, 2 or 5 × 10ⁿ count of them.
    final years = _tickStep(0, target / _approxMs(_Unit.year, 1), 1);
    return (_Unit.year, math.max(1, years.round()));
  }

  // The step boundary at or before [time].
  static DateTime _floor(DateTime t, _Unit unit, int n) => switch (unit) {
    _Unit.second => DateTime(
      t.year,
      t.month,
      t.day,
      t.hour,
      t.minute,
      t.second - t.second % n,
    ),
    _Unit.minute => DateTime(
      t.year,
      t.month,
      t.day,
      t.hour,
      t.minute - t.minute % n,
    ),
    _Unit.hour => DateTime(t.year, t.month, t.day, t.hour - t.hour % n),
    _Unit.day => DateTime(t.year, t.month, t.day - (t.day - 1) % n),
    // Weeks from Monday, ISO's.
    _Unit.week => DateTime(t.year, t.month, t.day - (t.weekday - 1)),
    _Unit.month => DateTime(t.year, t.month - (t.month - 1) % n),
    _Unit.year => DateTime(t.year - t.year % n),
  };

  static DateTime _add(DateTime t, _Unit unit, int n) => switch (unit) {
    _Unit.second => DateTime(
      t.year,
      t.month,
      t.day,
      t.hour,
      t.minute,
      t.second + n,
    ),
    _Unit.minute => DateTime(t.year, t.month, t.day, t.hour, t.minute + n),
    _Unit.hour => DateTime(t.year, t.month, t.day, t.hour + n),
    _Unit.day => DateTime(t.year, t.month, t.day + n),
    _Unit.week => DateTime(t.year, t.month, t.day + 7 * n),
    _Unit.month => DateTime(t.year, t.month + n),
    _Unit.year => DateTime(t.year + n),
  };

  @override
  String toString() => 'RawTimeScale($min–$max → $start–$end)';
}

/// Categories side by side (bars): [count] bands from [start] to [end],
/// [paddingInner] of each step between bands and [paddingOuter] at the
/// ends. A value is a band's index; [map] gives its centre.
///
/// ```dart
/// const RawBandScale(
///   count: 4,
///   start: 0,
///   end: 400,
///   labels: ['Q1', 'Q2', 'Q3', 'Q4'],
/// ).map(2)
/// ```
///
/// {@category Data display}
class RawBandScale extends RawScale {
  /// A scale of [count] bands, from [start] to [end].
  const RawBandScale({
    required this.count,
    required super.start,
    required super.end,
    this.paddingInner = 0.1,
    this.paddingOuter = 0.05,
    this.labels,
  }) : assert(count >= 0),
       assert(paddingInner >= 0 && paddingInner < 1),
       assert(paddingOuter >= 0);

  /// How many bands.
  final int count;

  /// The share of a step between two bands, 0 to 1.
  final double paddingInner;

  /// The share of a step before the first band and after the last.
  final double paddingOuter;

  /// The bands' names, for their ticks; null: their numbers from 1.
  final List<String>? labels;

  /// The distance from one band's start to the next's, signed as [end] −
  /// [start] is.
  double get step =>
      (end - start) / math.max(1, count - paddingInner + paddingOuter * 2);

  /// A band's width.
  double get bandwidth => (step * (1 - paddingInner)).abs();

  // The first band's start edge.
  double get _first => start + step * paddingOuter;

  @override
  double map(double value) => _first + step * value + step.sign * bandwidth / 2;

  @override
  double invert(double position) {
    if (step == 0) return 0;
    return (position - _first - step.sign * bandwidth / 2) / step;
  }

  /// The band under [position] (its padding between bands shared by its
  /// neighbours); null before the first or after the last.
  int? indexAt(double position) {
    if (count == 0 || step == 0) return null;
    final index = invert(position).round();
    if (index < 0 || index >= count) return null;
    return (map(index.toDouble()) - position).abs() <= step.abs() / 2
        ? index
        : null;
  }

  @override
  List<RawScaleTick> ticks(
    RawWidgetsLocalizations localizations, {
    int count = 5,
  }) => [
    for (var i = 0; i < this.count; i++)
      RawScaleTick(
        value: i.toDouble(),
        position: map(i.toDouble()),
        label: labels != null && i < labels!.length
            ? labels![i]
            : localizations.formatDecimal(i + 1),
      ),
  ];

  @override
  String toString() => 'RawBandScale($count bands, $start–$end)';
}

/// The text for a value of [value] given as [figure]: the value in the
/// reader's digits at the scale's decimals; [localizations] writes others.
///
/// {@category Data display}
typedef RawChartValueBuilder = String Function(
  double value,
  String figure,
  RawWidgetsLocalizations localizations,
);

/// How a chart writes a value, on its axis, in what a screen reader hears
/// and in its table: in the reader's digits and separators (Arabic-Indic in
/// Arabic), at its scale's decimals (or [fractionDigits]), with a unit
/// ([prefix], [suffix]), or as [RawChartValueFormat.custom] builds it.
///
/// A design system's own painter writes its ticks with [labelTicks] and a
/// value with [format]; [RawChart.valueFormat] and [RawPieChart.valueFormat]
/// take one. The unit is text the app gives, in the reader's language: a
/// format writes digits for the locale, not units.
///
/// ```dart
/// const RawChartValueFormat(suffix: ' h')
///     .format(4, RawWidgetsLocalizations.of(context))
/// ```
///
/// {@category Data display}
@immutable
class RawChartValueFormat {
  /// A value with [prefix] before it and [suffix] after (r'$', ' h', '%').
  const RawChartValueFormat({
    this.prefix = '',
    this.suffix = '',
    this.fractionDigits,
  }) : _builder = null,
       assert(fractionDigits == null || fractionDigits >= 0);

  /// A value as [builder] writes it, from the figure in the reader's digits
  /// (a compact 1.2k past a thousand, say).
  const RawChartValueFormat.custom(
    RawChartValueBuilder builder, {
    this.fractionDigits,
  }) : _builder = builder,
       prefix = '',
       suffix = '',
       assert(fractionDigits == null || fractionDigits >= 0);

  /// What comes before the figure.
  final String prefix;

  /// What comes after the figure: a unit, with the space the language puts
  /// before it (' h').
  final String suffix;

  /// The decimals of every value; null: a tick's scale's, else as many as
  /// the value has, up to three.
  final int? fractionDigits;

  final RawChartValueBuilder? _builder;

  /// [value] as text for [localizations], with [fractionDigits] decimals
  /// when this format sets none (a scale's tick's).
  String format(
    double value,
    RawWidgetsLocalizations localizations, {
    int? fractionDigits,
  }) {
    final figure = localizations.formatDecimal(
      value,
      fractionDigits: this.fractionDigits ?? fractionDigits,
    );
    final builder = _builder;
    if (builder != null) return builder(value, figure, localizations);
    return '$prefix$figure$suffix';
  }

  /// [ticks] labelled by this format, each at its scale's decimals.
  List<RawScaleTick> labelTicks(
    List<RawScaleTick> ticks,
    RawWidgetsLocalizations localizations,
  ) => [
    for (final tick in ticks)
      RawScaleTick(
        value: tick.value,
        position: tick.position,
        label: format(
          tick.value,
          localizations,
          fractionDigits: tick.fractionDigits,
        ),
        fractionDigits: tick.fractionDigits,
      ),
  ];

  @override
  bool operator ==(Object other) =>
      other is RawChartValueFormat &&
      other.prefix == prefix &&
      other.suffix == suffix &&
      other.fractionDigits == fractionDigits &&
      other._builder == _builder;

  @override
  int get hashCode => Object.hash(prefix, suffix, fractionDigits, _builder);

  @override
  String toString() => _builder != null
      ? 'RawChartValueFormat.custom()'
      : 'RawChartValueFormat(${prefix.isEmpty ? '' : 'prefix: "$prefix", '}'
            '${suffix.isEmpty ? '' : 'suffix: "$suffix", '}'
            'fractionDigits: $fractionDigits)';
}
