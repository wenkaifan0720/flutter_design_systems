/// A stat, headless: a figure with its name, which way it moved and whether
/// that is good news, said as one sentence to a screen reader.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'chart_scale.dart' show RawChartValueFormat;
import 'localizations.dart';

/// Which way a [RawStat] moved.
///
/// {@category Data display}
enum RawStatTrend {
  /// It rose.
  up,

  /// It fell.
  down,

  /// It held.
  flat,
}

/// Whether a [RawStat]'s move is good news, which its colour says.
///
/// {@category Data display}
enum RawStatSentiment {
  /// Good news: a rise where more is better, a fall where less is.
  positive,

  /// Bad news.
  negative,

  /// Neither: no change, or no change given.
  neutral,
}

/// A [RawStat] as its builder draws it.
///
/// {@category Data display}
@immutable
class RawStatDetails {
  /// A stat's details; the stat makes them.
  const RawStatDetails({
    required this.label,
    required this.value,
    required this.change,
    required this.trend,
    required this.sentiment,
    required this.comparison,
    required this.semanticsValue,
  });

  /// What the figure is ("Revenue").
  final String label;

  /// The figure, written ("$12,400").
  final String value;

  /// How much it moved, without a sign ("12%"); null: no change shown.
  final String? change;

  /// Which way it moved; null when no [change] is given.
  final RawStatTrend? trend;

  /// Whether the move is good news.
  final RawStatSentiment sentiment;

  /// What it is measured against ("vs last month"); null: nothing.
  final String? comparison;

  /// What a screen reader hears after [label]: the figure, the move in
  /// words and [comparison] ("$12,400, up 12%, vs last month"). A design
  /// system that makes the stat a button gives it this.
  final String semanticsValue;

  /// [change] with its sign: "+12%", "−3%" (a minus sign, U+2212), or as it
  /// is when it held; null when there is no [change].
  String? get signedChange => switch ((change, trend)) {
    (final c?, RawStatTrend.up) => '+$c',
    (final c?, RawStatTrend.down) => '−$c',
    (final c?, _) => c,
    _ => null,
  };
}

/// Draws a [RawStat] from its details.
///
/// {@category Data display}
typedef RawStatBuilder = Widget Function(
  BuildContext context,
  RawStatDetails details,
);

/// A figure with its name and how it moved: a dashboard's key number.
///
/// ## Anatomy
///
/// [builder] draws everything (the figure, its name, an arrow, a coloured
/// change, a sparkline) from the [RawStatDetails]: the written [value],
/// [change] without a sign and its [trend], the [RawStatSentiment] its
/// colour follows ([increaseIsPositive] turns it round for a figure where
/// less is better: costs, errors, response time), and [comparison].
///
/// [changeOf] writes the change between two numbers, as a share or as a
/// figure, in the reader's digits.
///
/// ## Screen reader
///
/// One node: [label], then the figure, the move in words and [comparison]
/// ("Revenue, $12,400, up 12%, vs last month"), never a colour or an arrow
/// alone. Nothing the builder paints is read.
///
/// No Material part matches: the trend and its sentiment follow Tremor's
/// delta badge (`isIncreasePositive`) and Polaris' metric card.
///
/// ```dart
/// RawStat(
///   label: 'Revenue',
///   value: r'$12,400',
///   change: '12%',
///   trend: RawStatTrend.up,
///   builder: (context, details) => Text(details.value),
/// )
/// ```
///
/// {@category Data display}
class RawStat extends StatelessWidget {
  /// A stat called [label] showing [value].
  const RawStat({
    super.key,
    required this.label,
    required this.value,
    required this.builder,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What the figure is ("Revenue").
  final String label;

  /// The figure, written as the reader reads it ("$12,400"; see
  /// [RawChartValueFormat]).
  final String value;

  /// Draws the stat.
  final RawStatBuilder builder;

  /// How much it moved, without a sign ("12%"); null: no change shown.
  final String? change;

  /// Which way it moved; given with [change].
  final RawStatTrend? trend;

  /// Whether a rise is good news (true by default); false for a figure
  /// where less is better.
  final bool increaseIsPositive;

  /// What it is measured against ("vs last month"), in the reader's
  /// language; null: nothing.
  final String? comparison;

  /// The change from [previous] to [current], written for [localizations]:
  /// a share of [previous] ("12%", in the reader's digits, with
  /// [fractionDigits] decimals) when [asShare], else the difference written
  /// by [format]; and its trend. A [previous] of zero gives the difference.
  /// A change too small to write at those decimals is [RawStatTrend.flat].
  static ({String change, RawStatTrend trend}) changeOf(
    double previous,
    double current,
    RawWidgetsLocalizations localizations, {
    bool asShare = true,
    int fractionDigits = 0,
    RawChartValueFormat format = const RawChartValueFormat(),
  }) {
    final delta = current - previous;
    final share = asShare && previous != 0;
    String write(double v) => share
        ? localizations.formatPercent(v, fractionDigits: fractionDigits)
        : format.format(v, localizations, fractionDigits: fractionDigits);
    final text = write(share ? (delta / previous).abs() : delta.abs());
    final trend = delta == 0 || text == write(0)
        ? RawStatTrend.flat
        : delta > 0
        ? RawStatTrend.up
        : RawStatTrend.down;
    return (change: text, trend: trend);
  }

  RawStatSentiment get _sentiment => switch (change == null ? null : trend) {
    RawStatTrend.up when increaseIsPositive => RawStatSentiment.positive,
    RawStatTrend.up => RawStatSentiment.negative,
    RawStatTrend.down when increaseIsPositive => RawStatSentiment.negative,
    RawStatTrend.down => RawStatSentiment.positive,
    _ => RawStatSentiment.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final c = change;
    final moved = c == null
        ? null
        : switch (trend!) {
            RawStatTrend.up => l.statIncreaseLabel(c),
            RawStatTrend.down => l.statDecreaseLabel(c),
            RawStatTrend.flat => l.statNoChangeLabel,
          };
    final heard = [value, ?moved, ?comparison].join(l.listSeparator);
    final details = RawStatDetails(
      label: label,
      value: value,
      change: c,
      trend: c == null ? null : trend,
      sentiment: _sentiment,
      comparison: comparison,
      semanticsValue: heard,
    );
    return Semantics(
      container: true,
      label: label,
      value: heard,
      child: ExcludeSemantics(child: builder(context, details)),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(ObjectFlagProperty<RawStatBuilder>.has('builder', builder))
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(EnumProperty<RawStatTrend>('trend', trend, defaultValue: null))
      ..add(
        FlagProperty(
          'increaseIsPositive',
          value: increaseIsPositive,
          ifFalse: 'a fall is good news',
          defaultValue: true,
        ),
      )
      ..add(StringProperty('comparison', comparison, defaultValue: null));
  }
}
