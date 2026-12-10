/// A stat, headless: a figure with its name, which way it moved and whether
/// that is good news, said as one sentence to a screen reader.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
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

/// A run of a stat's written value: a figure or a unit. "15h 45m" is four:
/// 15, h, 45, m.
///
/// {@category Data display}
@immutable
class RawStatValuePart {
  /// A run of [text]; a unit when [isUnit].
  const RawStatValuePart(this.text, {this.isUnit = false});

  /// A unit's run: drawn smaller and quieter on the figure's baseline, as a
  /// design system sets it.
  const RawStatValuePart.unit(this.text) : isUnit = true;

  /// Its text.
  final String text;

  /// Whether it is a unit ("h", "%", "kg", "$") rather than a figure.
  final bool isUnit;

  @override
  bool operator ==(Object other) =>
      other is RawStatValuePart && other.text == text && other.isUnit == isUnit;

  @override
  int get hashCode => Object.hash(text, isUnit);

  @override
  String toString() =>
      isUnit ? 'RawStatValuePart.unit($text)' : 'RawStatValuePart($text)';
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
    this.valueParts = const [],
    this.footnote,
    this.history = const [],
  });

  /// What the figure is ("Revenue").
  final String label;

  /// The figure, written ("$12,400").
  final String value;

  /// [value] as runs of figures and units ([RawStat.valueParts]), for a
  /// design system that sets the units smaller; one figure run of [value]
  /// when none were given.
  final List<RawStatValuePart> valueParts;

  /// How much it moved, without a sign ("12%"); null: no change shown.
  final String? change;

  /// Which way it moved; null when no [change] is given.
  final RawStatTrend? trend;

  /// Whether the move is good news.
  final RawStatSentiment sentiment;

  /// What it is measured against ("vs last month"); null: nothing.
  final String? comparison;

  /// A line under the figure ("Updated 5 min ago"); null: none.
  final String? footnote;

  /// The recent values for a micro chart (thin bars or ticks), oldest
  /// first, the last one now; empty: no chart.
  final List<double> history;

  /// What a screen reader hears after [label]: the figure, the move in
  /// words, [comparison], the micro chart's summary and [footnote]
  /// ("$12,400, up 12%, vs last month"). A design system that makes the stat
  /// a button gives it this.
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
/// figure, in the reader's digits. [valueParts] splits the figure from its
/// units ("15h 45m") so the units can be set smaller on its baseline.
///
/// ## Slots
///
/// A design system draws up to five: the name (with an icon of its own),
/// the figure with its units ([valueParts]), the change on the name's row,
/// a micro chart of [history] (now last), and a [footnote] line. Only the
/// figure is required.
///
/// ## A row of stats
///
/// Wrapping the drawn figure in a [RawStatValue] makes the stat's baseline
/// the figure's: in a [Row] with [CrossAxisAlignment.baseline] the figures
/// of a row of stats line up even where one name wraps onto two lines.
///
/// ## Screen reader
///
/// One node: [label], then the figure, the move in words, [comparison],
/// [historySummary] and [footnote] ("Revenue, $12,400, up 12%, vs last
/// month, Updated 5 min ago"), never a colour or an arrow alone. Nothing the
/// builder paints is read: the micro chart is a picture, heard only as its
/// one-phrase summary.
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
    this.valueParts,
    this.footnote,
    this.history,
    this.historySummary,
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

  /// [value] as runs of figures and units, in order (`[RawStatValuePart('15'),
  /// RawStatValuePart.unit('h'), …]`), for the builder; null: [value] as one
  /// figure. A screen reader still hears [value].
  final List<RawStatValuePart>? valueParts;

  /// A line under the figure ("Updated 5 min ago", "Target 15,000"), read
  /// last; null: none.
  final String? footnote;

  /// The recent values for a micro chart, oldest first, the last one now;
  /// null: no chart. The builder draws it; a screen reader hears
  /// [historySummary] instead.
  final List<double>? history;

  /// The micro chart in one phrase ("rising for 6 weeks"), in the reader's
  /// language; null: the chart is not read.
  final String? historySummary;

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
    final heard = [
      value,
      ?moved,
      ?comparison,
      ?historySummary,
      ?footnote,
    ].join(l.listSeparator);
    final details = RawStatDetails(
      label: label,
      value: value,
      change: c,
      trend: c == null ? null : trend,
      sentiment: _sentiment,
      comparison: comparison,
      semanticsValue: heard,
      valueParts: valueParts ?? [RawStatValuePart(value)],
      footnote: footnote,
      history: history ?? const [],
    );
    return Semantics(
      container: true,
      label: label,
      value: heard,
      child: _StatBaseline(
        child: ExcludeSemantics(child: builder(context, details)),
      ),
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
      ..add(StringProperty('comparison', comparison, defaultValue: null))
      ..add(
        IterableProperty<RawStatValuePart>(
          'valueParts',
          valueParts,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      );
  }
}

/// The drawn figure of a [RawStat]: the stat's baseline is this child's,
/// so a [Row] of stats aligned by [CrossAxisAlignment.baseline] lines up
/// their figures, whatever stands above them.
///
/// ```dart
/// const RawStatValue(child: Text(r'$12,400'))
/// ```
///
/// {@category Data display}
class RawStatValue extends SingleChildRenderObjectWidget {
  /// Marks [child] as the stat's figure.
  const RawStatValue({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStatValue();
}

class _RenderStatValue extends RenderProxyBox {
  // The child's alphabetic and ideographic baselines, as laid out.
  double? _alphabetic;
  double? _ideographic;

  @override
  void performLayout() {
    super.performLayout();
    _alphabetic = child?.getDistanceToBaseline(
      TextBaseline.alphabetic,
      onlyReal: true,
    );
    _ideographic = child?.getDistanceToBaseline(
      TextBaseline.ideographic,
      onlyReal: true,
    );
    for (RenderObject? up = parent; up != null; up = up.parent) {
      if (up is _RenderStatBaseline) {
        up._value = this;
        break;
      }
    }
  }
}

class _StatBaseline extends SingleChildRenderObjectWidget {
  const _StatBaseline({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStatBaseline();
}

class _RenderStatBaseline extends RenderProxyBox {
  _RenderStatValue? _value;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final value = _value;
    if (value == null || !value.attached || !value.hasSize || !_holds(value)) {
      return super.computeDistanceToActualBaseline(baseline);
    }
    final own = baseline == TextBaseline.alphabetic
        ? value._alphabetic
        : value._ideographic;
    if (own == null) return super.computeDistanceToActualBaseline(baseline);
    // Where the figure stands in the stat: the offsets down to it.
    var dy = 0.0;
    for (RenderObject? at = value; at != null && at != this; at = at.parent) {
      final data = at.parentData;
      if (data is BoxParentData) dy += data.offset.dy;
    }
    return dy + own;
  }

  // Whether [value] is still this stat's figure (a rebuilt builder may have
  // dropped it).
  bool _holds(RenderObject value) {
    for (RenderObject? up = value.parent; up != null; up = up.parent) {
      if (up is _RenderStatBaseline) return identical(up, this);
    }
    return false;
  }
}
