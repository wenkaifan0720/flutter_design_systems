// General series charts for apps and kit parts, on the same pressed material.
import 'component_themes.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'frames.dart';
import 'format.dart';
import 'helpers/part_layout.dart';
import 'controls.dart' show NeumorphicTapSurface;
import 'localizations.dart';
import 'raised.dart';
import 'rows.dart';
import 'tell.dart';
import 'styled.dart';
import 'theme.dart';
import 'helpers/axis_labels.dart';
import 'helpers/chart_relief.dart';
import 'helpers/chart_table.dart';
import 'helpers/geometry.dart' show neumorphicRoundStep;
import 'helpers/inner_shade.dart';
import 'helpers/moulded.dart';
import 'helpers/relief.dart';

/// The kind of a chart.
enum NeumorphicChartKind {
  /// A line, with a gap where a value is missing.
  line,

  /// Bars.
  bar,

  /// A line with the area below it filled, down to zero.
  area,
}

/// A series of a chart: a name and its values.
@immutable
class NeumorphicChartSeries {
  /// A series called [label] with [values].
  const NeumorphicChartSeries(this.label, this.values);

  /// Its name.
  final String label;

  /// The values, in order. Null leaves a gap.
  final List<double?> values;
  @override
  bool operator ==(Object other) =>
      other is NeumorphicChartSeries &&
      other.label == label &&
      listEquals(other.values, values);
  @override
  int get hashCode => Object.hash(label, Object.hashAll(values));
}

/// A range of values to mark behind the series of a chart, such as a target.
@immutable
class NeumorphicChartBand {
  /// A range from [low] to [high].
  const NeumorphicChartBand(this.low, this.high, {this.label})
    : assert(low <= high);

  /// The smallest value of the range.
  final double low;

  /// The largest value of the range.
  final double high;

  /// The name of the range; null for none.
  final String? label;
  @override
  bool operator ==(Object other) =>
      other is NeumorphicChartBand &&
      other.low == low &&
      other.high == high &&
      other.label == label;
  @override
  int get hashCode => Object.hash(low, high, label);
}

/// A chart of any [kind], in a recessed area. The pointer, a finger or the arrow keys pick a position and show its
/// values.
///
/// ```dart
/// NeumorphicChart(semanticLabel: 'Hours slept', series: const [NeumorphicChartSeries('Sleep', [7, null, 8])])
/// ```
class NeumorphicChart extends StatelessWidget {
  /// A chart of [series].
  const NeumorphicChart({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.series,
    this.kind = NeumorphicChartKind.line,
    this.labels = const [],
    this.band,
    this.summary,
    this.height = 180,
    this.format,
    this.loading = false,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(height >= 60);

  /// The style; it overrides [NeumorphicThemeData.cardStyle]. It is for the recessed area round the chart.
  final NeumorphicStyle? style;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The series, drawn on the same scale.
  final List<NeumorphicChartSeries> series;

  /// The kind of chart.
  final NeumorphicChartKind kind;

  /// The labels of the horizontal axis, one for each value.
  final List<String> labels;

  /// A range of values to mark behind the series, such as a target; null marks none.
  final NeumorphicChartBand? band;

  /// A sentence on what the data shows, for a screen reader; null makes one from the values.
  final String? summary;

  /// The height of the chart without its labels.
  final double height;

  /// Writes a value with its unit; null writes the number in the user's language.
  final String Function(double value)? format;

  /// Whether the values are still loading. A placeholder then shows.
  final bool loading;

  /// Whether a section below the chart shows its values as a table. A screen reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The axes' room is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _chart(context),
  );

  Widget _chart(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    if (loading) {
      return _ChartLoading(
        label: semanticLabel,
        style: style,
        height: height + 32,
      );
    }
    // The figures are ui_core's (RawChartValueFormat), in the reader's digits; [format] replaces them.
    final figures = RawWidgetsLocalizations.of(context);
    const plain = RawChartValueFormat();
    final fmt = format ?? (double value) => plain.format(value, figures);
    final values = [
      for (final s in series)
        for (final value in s.values)
          if (value != null && value.isFinite) value,
    ];
    if (values.isEmpty) {
      return NeumorphicEmptyState(
        title: Text(NeumorphicLocalizations.of(context).nothingToShow),
      );
    }
    final least = math.min(
      0.0,
      math.min(values.reduce(math.min), band?.low ?? double.infinity),
    );
    final most = math.max(
      least + 1,
      math.max(values.reduce(math.max), band?.high ?? double.negativeInfinity),
    );
    // The gridlines stand on a round step, four of them at most across the data, and the plot runs from whole step to
    // whole step, so every gridline is labelled with a round value in the gutter.
    final step = neumorphicRoundStep((most - least) / 4);
    final low = (least / step).floor() * step;
    final steps = math.max(1, ((most - low) / step - 1e-9).ceil());
    final high = low + steps * step;
    final ticks = [for (var i = 0; i <= steps; i++) low + i * step];
    final scaler = MediaQuery.textScalerOf(context);
    final tickStyle = DefaultTextStyle.of(context).style
        .merge(t.textTheme.micro.tabular);
    // Every gridline's label at the step's decimals (a step of 0.5 writes 1.0, not 1), and the gutter as wide as
    // the widest of them.
    var digits = 0;
    while (digits < 6 &&
        ((step * math.pow(10, digits)) - (step * math.pow(10, digits)).round())
                .abs() >
            1e-6) {
      digits++;
    }
    final marks = [
      for (final value in ticks)
        RawScaleTick(
          value: value,
          position: value,
          label:
              format?.call(value) ??
              plain.format(value, figures, fractionDigits: digits),
          fractionDigits: digits,
        ),
    ];
    final gutter = RawScaleTick.widestLabel(
      marks,
      style: tickStyle,
      textScaler: scaler,
    ).ceilToDouble();
    final line = TextPainter(
      text: TextSpan(text: marks.first.label, style: tickStyle),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final tickHeight = line.height;
    line.dispose();
    const gutterGap = 8.0;
    final read =
        summary ??
        [
          for (final s in series)
            '${s.label}: ${[for (final value in s.values)
              if (value != null && value.isFinite) fmt(value)].join(', ')}',
          if (band != null)
            '${band!.label ?? ''} ${fmt(band!.low)}–${fmt(band!.high)}',
        ].join('; ');
    final direction = Directionality.of(context);
    final wellLook = neumorphicStyleOf([
      style,
      t.cardStyle,
    ], NeumorphicStatesScope.of(context));
    // The plot's inset inside the well, as the well resolves it: its padding and its shape's own width.
    final inset =
        (wellLook.padding(direction) ?? const EdgeInsets.all(14)) +
        (wellLook.shape?.dimensions.resolve(direction) ?? EdgeInsets.zero);
    final count = series.fold<int>(0, (n, s) => math.max(n, s.values.length));
    const barRadius = 2.0;
    String readAt(int i) => [
      if (i < labels.length) labels[i],
      for (final s in series)
        if (i < s.values.length && s.values[i] != null && s.values[i]!.isFinite)
          '${s.label} ${fmt(s.values[i]!)}',
    ].join('\n');
    // The plot's picking is ui_core's (RawChart): a mouse over it, a finger drawn across it or a tap on it, the
    // keys (one tab stop: Left and Right, Home and End, Escape) and a screen reader's steps choose a sample; the look
    // draws the plot, marks the sample and raises its values above it. The chart's one node is RawChart's: its
    // name, the summary, and the sample the keys or a screen reader step to. The words round the plot are drawn only.
    // The plot reads in the page's direction, as ui_core's picking does: right to left, the first sample stands at the
    // right, the gutter and its scale too.
    final rtl = direction == TextDirection.rtl;
    final data = [
      for (final s in series)
        RawChartSeries(
          label: s.label,
          points: [
            for (final (i, value) in s.values.indexed)
              RawChartPoint(
                i.toDouble(),
                value != null && value.isFinite ? value : null,
              ),
          ],
        ),
    ];
    Widget plotOf(VoidCallback showTable) => RawChart(
      onShowTable: showTable,
      semanticLabel: semanticLabel,
      semanticSummary: read,
      series: data,
      xAxis: kind == NeumorphicChartKind.bar
          ? RawChartXAxis.band
          : RawChartXAxis.linear,
      categories: kind == NeumorphicChartKind.bar
          ? [
              for (var i = 0; i < count; i++)
                i < labels.length
                    ? labels[i]
                    : RawWidgetsLocalizations.of(context).formatFigure(i + 1),
            ]
          : null,
      // The plot's own 4 px margin (_plotArea): ui_core's columns are the look's, sample for sample.
      padding: const EdgeInsets.all(4),
      formatX: (x) {
        final i = x.round();
        return i >= 0 && i < labels.length
            ? labels[i]
            : RawWidgetsLocalizations.of(context).formatFigure(i + 1);
      },
      formatY: format,
      valueFormat: format == null ? plain : null,
      builder: (context, chart) => _Readout(
        selected: chart.active?.index,
        focused: chart.states.contains(WidgetState.focused),
        count: count,
        kind: kind,
        read: readAt,
        child: CustomPaint(
          painter: _ChartPainter(
            series,
            kind,
            band,
            low,
            high,
            step,
            t.colors,
            barRadius,
            chart.active?.index,
            focused: chart.states.contains(WidgetState.focused),
            rtl: rtl,
            flat: NeumorphicFlatScope.of(context),
            relief: NeumorphicFlatScope.reliefOf(context) * t.chartRelief,
          ),
        ),
      ),
    );
    return NeumorphicChartWithTable(
      toggle: showTableToggle,
      table: () => RawChartTable(
        series: data,
        xAxis: kind == NeumorphicChartKind.bar
            ? RawChartXAxis.band
            : RawChartXAxis.linear,
        formatX: (x) {
          final i = x.round();
          return i >= 0 && i < labels.length
              ? labels[i]
              : RawWidgetsLocalizations.of(context).formatFigure(i + 1);
        },
        formatY: format,
        valueFormat: format == null ? plain : null,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: neumorphicChartTableCell,
      ),
      chart: (showTable) {
        final plot = plotOf(showTable);
        return RawChartBounds(
          minWidth: 28 + gutter + gutterGap + 48,
          child: NeumorphicFill(
            maxWidth: 680,
            alignment: AlignmentDirectional.topStart,
            child: NeumorphicColumn(
              gap: 8,
              children: [
                NeumorphicWell(
                  style: style,
                  padding: const EdgeInsets.all(14),
                  // The top and bottom labels stand centred on their gridlines, half a line past the plot's 4 px margin.
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: math.max(0.0, tickHeight / 2 - 4),
                    ),
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: neumorphicOwnSize(
                            width: gutter,
                            height: height,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                for (final tick in marks)
                                  PositionedDirectional(
                                    end: 0,
                                    top:
                                        4 +
                                        (high - tick.value) /
                                            (high - low) *
                                            math.max(0.0, height - 8) -
                                        tickHeight / 2,
                                    child: Text(
                                      tick.label,
                                      style: t.textTheme.micro.tabular,
                                      textDirection: TextDirection.ltr,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: gutterGap),
                        Expanded(
                          child: SizedBox(height: height, child: plot),
                        ),
                      ],
                    ),
                  ),
                ),
                if (labels.isNotEmpty)
                  ExcludeSemantics(
                    child: _AxisLabels(
                      labels: labels,
                      kind: kind,
                      count: count,
                      // The well's inset, the gutter and the plot's own 4 px margin: the labels sit under the bars and
                      // points.
                      left: inset.left + (rtl ? 0 : gutter + gutterGap),
                      right: inset.right + (rtl ? gutter + gutterGap : 0),
                      rtl: rtl,
                      style: t.textTheme.micro,
                    ),
                  ),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      for (final (i, s) in series.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            neumorphicOwnSize(
                              width: 24,
                              height: 12,
                              child: CustomPaint(
                                painter: _SeriesKeyPainter(
                                  i,
                                  t.colors,
                                  bar: kind == NeumorphicChartKind.bar,
                                  // The bars' pill, in little.
                                  radius: 6,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(s.label, style: t.textTheme.caption),
                            ),
                          ],
                        ),
                      if (band != null)
                        Text(
                          '${band!.label ?? ''} ${fmt(band!.low)}–${fmt(band!.high)}',
                          style: t.textTheme.caption,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<NeumorphicChartSeries>('series', series))
      ..add(
        EnumProperty<NeumorphicChartKind>(
          'kind',
          kind,
          defaultValue: NeumorphicChartKind.line,
        ),
      )
      ..add(
        IterableProperty<String>(
          'labels',
          labels,
          defaultValue: const <String>[],
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicChartBand>(
          'band',
          band,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(DiagnosticsProperty<bool>('loading', loading, defaultValue: false))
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

typedef _ChartColors = ({List<Color> inks, Color band});

final _chartColors = Expando<_ChartColors>();

_ChartColors _chartPalette(NeumorphicColors c) => _chartColors[c] ??= (() {
  final grounds = [
    c.background,
    c.surfaceStart,
    c.surfaceEnd,
    c.wellStart,
    c.wellEnd,
  ];
  double limit(double opacity) {
    final wash = c.quiet.withValues(alpha: opacity);
    final luminances = [
      ...grounds,
      for (final ground in grounds) Color.alphaBlend(wash, ground),
    ].map((color) => color.computeLuminance());
    final boundary = c.dark
        ? (luminances.reduce(math.max) + .05) * 3.1 - .05
        : (luminances.reduce(math.min) + .05) / 3.1 - .05;
    return neumorphicLightness(boundary.clamp(0.0, 1.0));
  }

  // A target interval keeps its printed outline. On a custom palette with
  // little luminance room, reduce only its wash until all three inks fit.
  var opacity = .12;
  double room(double alpha) => c.dark ? 100 - limit(alpha) : limit(alpha);
  if (room(opacity) < 41.5) {
    var low = 0.0, high = opacity;
    for (var i = 0; i < 24; i++) {
      final middle = (low + high) / 2;
      if (room(middle) >= 41.5) {
        low = middle;
      } else {
        high = middle;
      }
    }
    opacity = low;
  }
  // Three ink tones in the pigment's hue, at least 20 CIELAB units apart by
  // L* alone (the extra half unit survives 8-bit rasterization), each keeping
  // 3.1:1 on every surface, with room above 3:1. The first series prints in
  // the pigment itself, flat (in dark mode its dark step); the others step away
  // from the ground where there is room, else towards it, else either side.
  // Where no ladder starts at the pigment's own lightness, the first ink takes
  // the nearest lightness one does, so the pigment moves no further than the
  // three inks need.
  final gap = math.min(20.5, room(opacity) / 2);
  final edge = limit(opacity);
  final least = c.dark ? edge : 0.0, most = c.dark ? 100.0 : edge;
  final pigment = neumorphicLightness(c.accent.computeLuminance());
  final away = c.dark ? gap : -gap;
  var ladder = <double>[];
  var moved = double.infinity;
  for (final steps in [
    [0.0, away, 2 * away],
    [0.0, -away, -2 * away],
    [0.0, away, -away],
  ]) {
    final low = least - steps.reduce(math.min);
    final high = most - steps.reduce(math.max);
    if (low > high) continue;
    final first = pigment.clamp(low, high).toDouble();
    if ((first - pigment).abs() < moved) {
      moved = (first - pigment).abs();
      ladder = [for (final step in steps) first + step];
    }
  }
  return (
    inks: [for (final l in ladder) neumorphicAtLightness(c.accent, l)],
    band: c.quiet.withValues(alpha: opacity),
  );
})();

Color _seriesInk(NeumorphicColors c, int index) {
  final inks = _chartPalette(c).inks;
  return inks[index % inks.length];
}

void _seriesLine(Canvas canvas, Offset a, Offset b, int index, Paint paint) {
  if (index % 3 == 0) {
    canvas.drawLine(a, b, paint);
    return;
  }
  final delta = b - a, length = delta.distance;
  if (length == 0) return;
  final dash = index % 3 == 1 ? 7.0 : 2.0;
  for (var start = 0.0; start < length; start += dash + 4) {
    canvas.drawLine(
      a + delta * (start / length),
      a + delta * (math.min(start + dash, length) / length),
      paint,
    );
  }
}

/// Draws the mark of a series beside its name.
class _SeriesKeyPainter extends CustomPainter {
  const _SeriesKeyPainter(
    this.index,
    this.colors, {
    this.bar = false,
    this.radius = 2,
  });
  final int index;
  final NeumorphicColors colors;
  final bool bar;
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final ink = _seriesInk(colors, index);
    if (bar) {
      final side = math.min(size.height, size.width);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, (size.height - side) / 2, side, side),
          Radius.circular(radius),
        ),
        Paint()..color = ink,
      );
      return;
    }
    _seriesLine(
      canvas,
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      index,
      Paint()
        ..color = ink
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_SeriesKeyPainter old) =>
      old.index != index ||
      old.colors != colors ||
      old.bar != bar ||
      old.radius != radius;
}

/// The labels below a chart, each in the middle of its bar or point.
class _AxisLabels extends StatelessWidget {
  const _AxisLabels({
    required this.labels,
    required this.kind,
    required this.count,
    required this.left,
    required this.right,
    required this.style,
    this.rtl = false,
  });
  final List<String> labels;
  final NeumorphicChartKind kind;
  final int count;
  final double left, right;

  /// Whether the first value is at the right.
  final bool rtl;
  final TextStyle style;

  Rect _plot(double width) =>
      Rect.fromLTWH(left + 4, 0, math.max(0, width - left - right - 8), 1);

  @override
  Widget build(BuildContext context) {
    final n = math.max(count, 1);
    return NeumorphicAxisLabels(
      labels: labels.take(n).toList(),
      style: style,
      middle: (width, i) {
        final plot = _plot(width);
        return _mirror(plot, _plotX(plot, i, n, kind), rtl);
      },
      slot: (width) =>
          _plot(width).width /
          (kind == NeumorphicChartKind.bar ? n : math.max(1, n - 1)),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(
    List<NeumorphicChartSeries> series,
    this.kind,
    this.band,
    this.low,
    this.high,
    this.step,
    this.colors,
    this.barRadius,
    this.selected, {
    this.focused = false,
    this.rtl = false,
    this.flat = false,
    this.relief = 1,
  }) : series = [
         for (final s in series)
           NeumorphicChartSeries(s.label, List.unmodifiable(s.values)),
       ];
  final List<NeumorphicChartSeries> series;
  final NeumorphicChartKind kind;
  final NeumorphicChartBand? band;
  final double low, high, step;
  final NeumorphicColors colors;
  final double barRadius;
  final int? selected;

  /// Whether it has the keyboard focus. The picked value is then raised.
  final bool focused;

  /// Whether the first value is at the right.
  final bool rtl;

  /// Whether it is drawn without light and shadow, and how strong they are otherwise.
  final bool flat;
  final double relief;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final area = _plotArea(size);
    if (area.isEmpty) return;
    final count = series.fold<int>(0, (n, s) => math.max(n, s.values.length));
    final selected = this.selected ?? (focused && count > 0 ? 0 : null);
    double y(double v) => area.bottom - (v - low) / (high - low) * area.height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    if (band != null) {
      canvas.drawRect(
        Rect.fromLTRB(area.left, y(band!.high), area.right, y(band!.low)),
        Paint()..color = _chartPalette(colors).band,
      );
      final edge = Paint()
        ..color = colors.edge
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(area.left, y(band!.high)),
        Offset(area.right, y(band!.high)),
        edge,
      );
      canvas.drawLine(
        Offset(area.left, y(band!.low)),
        Offset(area.right, y(band!.low)),
        edge,
      );
    }
    final guide = Paint()
      ..color = colors.crease
      ..strokeWidth = 1;
    // One gridline a step, each labelled in the gutter beside the plot.
    final steps = ((high - low) / step).round();
    for (var i = 0; i <= steps; i++) {
      final at = y(low + i * step);
      canvas.drawLine(Offset(area.left, at), Offset(area.right, at), guide);
    }
    if (kind != NeumorphicChartKind.bar &&
        selected != null &&
        selected < count) {
      final x = _plotX(area, selected, count, kind);
      canvas.drawLine(
        Offset(x, area.top),
        Offset(x, area.bottom),
        Paint()
          ..color = colors.textTertiary
          ..strokeWidth = 1,
      );
    }
    if (kind == NeumorphicChartKind.area) {
      final zero = y(0).clamp(area.top, area.bottom);
      for (final (index, s) in series.indexed) {
        final fill = Paint()
          ..color = _seriesInk(colors, index).withValues(alpha: .14);
        Path? run;
        double? first, last;
        void close() {
          if (run != null && first != null && last != null) {
            run!
              ..lineTo(last!, zero)
              ..lineTo(first!, zero)
              ..close();
            canvas.drawPath(run!, fill);
          }
          run = null;
          first = last = null;
        }

        for (final (i, value) in s.values.indexed) {
          if (value == null || !value.isFinite) {
            close();
            continue;
          }
          final x = _plotX(area, i, count, kind);
          if (run == null) {
            run = Path()
              ..moveTo(x, zero)
              ..lineTo(x, y(value));
            first = x;
          } else {
            run!.lineTo(x, y(value));
          }
          last = x;
        }
        close();
      }
    }
    // Each value pressed into the well as a groove the plot's height, the value raised out of it as a pill in the
    // series' ink; the picked one stands higher, a step further from the ground. A zero is the groove alone; a gap
    // (no value) has none.
    if (kind == NeumorphicChartKind.bar) {
      final group = area.width / math.max(count, 1);
      final n = math.max(series.length, 1);
      final width = math.min(24.0, group * .62 / n);
      final pad = math.min(4.0, group * .06);
      for (final (index, s) in series.indexed) {
        final ink = _seriesInk(colors, index);
        for (final (i, value) in s.values.indexed) {
          if (value == null || !value.isFinite) continue;
          final centre =
              _plotX(area, i, count, kind) +
              (index - (n - 1) / 2) * (width + 2 * pad + 2);
          final groove = RRect.fromRectAndRadius(
            Rect.fromLTRB(
              centre - width / 2 - pad,
              area.top - pad,
              centre + width / 2 + pad,
              area.bottom + pad,
            ),
            Radius.circular(width / 2 + pad),
          );
          neumorphicChartGroove(
            canvas,
            neumorphicRound(groove),
            colors,
            flat: flat,
            relief: relief,
          );
          final top = math.min(y(0), y(value)),
              bottom = math.max(y(0), y(value));
          if (bottom - top < .5) continue;
          final pill = RRect.fromRectAndRadius(
            Rect.fromLTRB(centre - width / 2, top, centre + width / 2, bottom),
            Radius.circular(width / 2),
          );
          final picked = i == selected;
          neumorphicChartRaised(
            canvas,
            neumorphicRound(pill),
            picked ? neumorphicPickedInk(colors, ink) : ink,
            colors,
            lifted: picked,
            risen: picked && focused,
            flat: flat,
            relief: relief,
          );
        }
      }
      canvas.restore();
      return;
    }
    for (final (index, s) in series.indexed) {
      final ink = _seriesInk(colors, index);
      final paint = Paint()
        ..color = ink
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      Offset? previous;
      final points = <(Offset, bool)>[];
      for (final (i, value) in s.values.indexed) {
        if (value == null || !value.isFinite) {
          previous = null;
          continue;
        }
        final point = Offset(_plotX(area, i, count, kind), y(value));
        if (previous != null) {
          _seriesLine(canvas, previous, point, index, paint);
        }
        points.add((point, i == selected));
        previous = point;
      }
      // The points raised out of the well as knobs in the ink, over the line; the picked one stands higher.
      for (final (point, picked) in points) {
        neumorphicChartRaised(
          canvas,
          neumorphicOval(
            Rect.fromCircle(
              center: point,
              radius: picked ? (focused ? 6 : 5) : 3.5,
            ),
          ),
          ink,
          colors,
          lifted: picked,
          risen: picked && focused,
          flat: flat,
          relief: relief,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      !listEquals(series, old.series) ||
      kind != old.kind ||
      band != old.band ||
      low != old.low ||
      high != old.high ||
      step != old.step ||
      colors != old.colors ||
      barRadius != old.barRadius ||
      selected != old.selected ||
      focused != old.focused ||
      rtl != old.rtl ||
      flat != old.flat ||
      relief != old.relief;
}

Rect _plotArea(Size size) => (Offset.zero & size).deflate(4);

/// The position [x] in [area]; mirrored when [rtl] is true.
double _mirror(Rect area, double x, bool rtl) =>
    rtl ? area.left + area.right - x : x;

/// The horizontal position of value [i] of [count]: a point of a line, or the middle of a group of bars.
double _plotX(Rect area, int i, int count, NeumorphicChartKind kind) {
  if (kind == NeumorphicChartKind.bar) {
    final group = area.width / math.max(count, 1);
    return area.left + group * (i + .5);
  }
  return count <= 1 ? area.center.dx : area.left + area.width * i / (count - 1);
}

/// Shows the picked values above the chart. A screen reader gets them from the chart itself.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.selected,
    required this.focused,
    required this.count,
    required this.kind,
    required this.read,
    required this.child,
  });
  final int? selected;
  final bool focused;
  final int count;
  final NeumorphicChartKind kind;
  final String Function(int index) read;
  final Widget child;

  @override
  Widget build(BuildContext context) => NeumorphicTapSurface(
    states: const {},
    child: LayoutBuilder(
      builder: (context, box) {
        final at = selected != null && selected! < count ? selected : null;
        final text = at == null ? '' : read(at);
        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            child,
            if (text.isNotEmpty)
              Align(
                alignment: Alignment(
                  (_mirror(
                                _plotArea(box.biggest),
                                _plotX(
                                  _plotArea(box.biggest),
                                  at!,
                                  count,
                                  kind,
                                ),
                                Directionality.of(context) == TextDirection.rtl,
                              ) /
                              math.max(box.maxWidth, 1) *
                              2 -
                          1)
                      .clamp(-1.0, 1.0),
                  -1,
                ),
                child: IgnorePointer(
                  child: NeumorphicTooltipSurface(message: text),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// The placeholder of a chart while its values load.
class _ChartLoading extends StatelessWidget {
  const _ChartLoading({required this.label, this.style, required this.height});
  final String label;
  final NeumorphicStyle? style;
  final double height;
  @override
  Widget build(BuildContext context) => RawValueSemantics(
    container: true,
    label: label,
    value: NeumorphicLocalizations.of(context).loading,
    child: ExcludeSemantics(
      child: NeumorphicFill(
        maxWidth: 680,
        alignment: AlignmentDirectional.topStart,
        child: NeumorphicWell(
          style: style,
          padding: const EdgeInsets.all(14),
          child: LayoutBuilder(
            builder: (context, box) => NeumorphicSkeleton.box(
              aspect:
                  (box.hasBoundedWidth ? math.min(box.maxWidth, 640.0) : 240) /
                  height,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A slice of a [NeumorphicPieChart].
@immutable
class NeumorphicPieSlice {
  /// A slice with [label] and [value].
  const NeumorphicPieSlice(this.label, this.value) : assert(value >= 0);

  /// The name.
  final String label;

  /// The value. The chart shows its share of the sum.
  final double value;
  @override
  bool operator ==(Object other) =>
      other is NeumorphicPieSlice &&
      other.label == label &&
      other.value == value;
  @override
  int get hashCode => Object.hash(label, value);
}

/// A pie chart with a hole in the middle, in a recessed area. The hole shows the total, or the slice that the pointer
/// or a finger picks. The names and shares of all slices are beside it, or below it with little space.
///
/// ```dart
/// NeumorphicPieChart(semanticLabel: 'Where the time went', slices: const [NeumorphicPieSlice('Work', 6), NeumorphicPieSlice('Rest', 2)])
/// ```
class NeumorphicPieChart extends StatefulWidget {
  /// A pie chart of [slices].
  const NeumorphicPieChart({
    super.key,
    required this.semanticLabel,
    required this.slices,
    this.total,
    this.caption,
    this.summary,
    this.size = 168,
    this.format,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(size >= 96);

  /// The name for a screen reader.
  final String semanticLabel;

  /// The slices, at most six. Put the smallest ones together as "Other".
  final List<NeumorphicPieSlice> slices;

  /// The text in the middle; null writes the sum of the values.
  final String? total;

  /// A second text in the middle, below [total].
  final String? caption;

  /// A sentence on what the data shows, for a screen reader; null reads every slice with its share.
  final String? summary;

  /// The width and height.
  final double size;

  /// Writes a value; null writes the number in the user's language.
  final String Function(double value)? format;

  /// Whether the values are still loading. A placeholder then shows.
  final bool loading;

  /// The style; it overrides [NeumorphicThemeData.cardStyle]. It is for the recessed area round the chart.
  final NeumorphicStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows none.
  final String? labelHeader;

  @override
  State<NeumorphicPieChart> createState() => _NeumorphicDonutState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<NeumorphicPieSlice>('slices', slices))
      ..add(StringProperty('total', total, defaultValue: null))
      ..add(StringProperty('caption', caption, defaultValue: null))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 168))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(DiagnosticsProperty<bool>('loading', loading, defaultValue: false))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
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

class _NeumorphicDonutState extends State<NeumorphicPieChart> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    assert(
      widget.slices.length <= 6,
      'Six slices at most: the three inks, solid and hollow.',
    );
    final t = NeumorphicTheme.of(context);
    final words = NeumorphicLocalizations.of(context);
    if (widget.loading) {
      return _ChartLoading(
        label: widget.semanticLabel,
        style: widget.style,
        height: widget.size,
      );
    }
    final fmt =
        widget.format ??
        (double value) => NeumorphicFormat.number(context, value);
    final sum = widget.slices.fold<double>(0, (n, s) => n + s.value);
    if (sum <= 0) {
      return NeumorphicEmptyState(title: Text(words.nothingToShow));
    }
    final selected = _selected != null && _selected! < widget.slices.length
        ? _selected
        : null;
    String share(NeumorphicPieSlice s) => words.formatPercent(s.value / sum);
    final read =
        widget.summary ??
        [
          for (final s in widget.slices)
            '${s.label}: ${fmt(s.value)}, ${share(s)}',
        ].join('; ');
    final middle = selected == null
        ? (widget.total ?? fmt(sum), widget.caption)
        : (
            fmt(widget.slices[selected].value),
            '${widget.slices[selected].label}, ${share(widget.slices[selected])}',
          );
    // The ring's picking is ui_core's (RawPieChart): a mouse over a slice, a finger on it, the keys (one tab stop:
    // the arrows, Home and End) and a screen reader's steps choose one; the look raises it, names it in the hole and
    // brings its row in the key up to the ink. A pointer picks on the ring and 6 px either side of it, never in the
    // hole. The chart's one node is RawPieChart's.
    final ringWidth = widget.size * .15;
    final ringRadius = (widget.size - ringWidth) / 2 - 4;
    final slices = [
      for (final s in widget.slices)
        RawPieSlice(label: s.label, value: s.value),
    ];
    Widget ringOf(VoidCallback showTable) => Directionality(
      // Clockwise from twelve in every language, as the key beside it reads.
      textDirection: TextDirection.ltr,
      child: SizedBox.square(
        dimension: widget.size,
        child: RawPieChart(
          onShowTable: showTable,
          semanticLabel: widget.semanticLabel,
          semanticSummary: read,
          slices: slices,
          formatValue: fmt,
          holeRadius: math.max(
            0.0,
            (ringRadius - ringWidth / 2 - 6) / (widget.size / 2),
          ),
          onActiveSliceChanged: (index) => setState(() => _selected = index),
          builder: (context, pie) => NeumorphicTapSurface(
            states: const {},
            round: true,
            child: CustomPaint(
              painter: _DonutPainter(
                widget.slices,
                sum,
                selected,
                t.colors,
                focused: pie.states.contains(WidgetState.focused),
                rtl: Directionality.of(context) == TextDirection.rtl,
                flat: NeumorphicFlatScope.of(context),
                relief: NeumorphicFlatScope.reliefOf(context) * t.chartRelief,
              ),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(widget.size * .2),
                  // The hole's width for the words to wrap in; under large text the readout scales down to the hole
                  // rather than spill out of it. Its words grow only so far (1.3), as an instrument face's do: at twice
                  // the text the caption would break over three lines and its corners graze the ring.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: widget.size * .6,
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.3,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              middle.$1,
                              style: t.textTheme.value,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (middle.$2 != null)
                              Text(
                                middle.$2!,
                                style: t.textTheme.micro,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // The key is drawn only: the slices are the chart's node's.
    final key = ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final room = box.maxWidth;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, s) in widget.slices.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox.square(
                        dimension: 14,
                        child: CustomPaint(
                          painter: _SliceKeyPainter(i, t.colors),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.label,
                          style: t.textTheme.caption.copyWith(
                            color: i == selected ? t.colors.text : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // The figures take what they need, up to half the row: past that, at large text in a narrow
                      // well, the share stands under its value and the name keeps the other half.
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: room / 2),
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          // A gap before the share's column, which grows with the text: a fixed 52 ran '9.2' into
                          // '57%' at twice the text ('9.257%').
                          spacing: 10,
                          children: [
                            Text(
                              fmt(s.value),
                              style: t.textTheme.caption.tabular,
                              textAlign: TextAlign.end,
                            ),
                            SizedBox(
                              width: MediaQuery.textScalerOf(context).scale(44),
                              child: Text(
                                share(s),
                                style: t.textTheme.micro.tabular,
                                textAlign: TextAlign.end,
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
        },
      ),
    );
    return NeumorphicChartWithTable(
      toggle: widget.showTableToggle,
      table: () => RawChartTable.slices(
        slices: slices,
        formatValue: fmt,
        xHeader: widget.labelHeader ?? '',
        semanticLabel: widget.semanticLabel,
        cellBuilder: neumorphicChartTableCell,
      ),
      chart: (showTable) {
        final ring = ringOf(showTable);
        return NeumorphicFill(
          maxWidth: 680,
          alignment: AlignmentDirectional.topStart,
          child: NeumorphicWell(
            style: widget.style,
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, box) =>
                  !box.hasBoundedWidth || box.maxWidth >= widget.size + 220
                  ? Row(
                      children: [
                        ring,
                        const SizedBox(width: 24),
                        // A key as wide as a key reads, beside the ring: run across a wide well, each slice's
                        // figures would stand 300 px from its name, and the eye lose the row between them.
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.textScalerOf(context)
                                    .scale(320),
                              ),
                              child: key,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(child: ring),
                        const SizedBox(height: 16),
                        key,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

// How far a slice after the third is filled inside its outline: not, a little or
// more, so that they can be told apart as well.
double _hollowFill(int index) => const [0.0, 0.35, 0.65][index % 3];

/// Draws slice [index]: the first three are filled, the next three have an outline and less of a fill.
void _paintSlice(
  Canvas canvas,
  Rect oval,
  double start,
  double sweep,
  double width,
  int index,
  NeumorphicColors colors, {
  bool lifted = false,
  bool risen = false,
  bool flat = false,
  bool rtl = false,
  double relief = 1,
}) {
  final ink = _seriesInk(colors, index);
  final band = neumorphicShape(
    ('slice', start, sweep, width),
    oval.inflate(width / 2),
    // An arc of a whole turn, as one share alone has, would be empty.
    (outer) => sweep > 2 * math.pi - .001
        ? (Path()
            ..fillType = PathFillType.evenOdd
            ..addOval(outer)
            ..addOval(outer.deflate(width)))
        : (Path()
            ..arcTo(outer, start, sweep, true)
            ..arcTo(outer.deflate(width), start + sweep, -sweep, false)
            ..close()),
  );
  if (index < 3) {
    // Raised out of the ring's groove in the ink.
    neumorphicChartRaised(
      canvas,
      band,
      ink,
      colors,
      lifted: lifted,
      risen: risen,
      flat: flat,
      rtl: rtl,
      relief: relief,
    );
    return;
  }
  // A hollow slice: its outline drawn heavier when it is read out.
  canvas
    ..drawPath(band, Paint()..color = ink.withValues(alpha: _hollowFill(index)))
    ..drawPath(
      band,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = lifted ? 2.5 : 1.5,
    );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(
    List<NeumorphicPieSlice> slices,
    this.sum,
    this.selected,
    this.colors, {
    this.focused = false,
    this.rtl = false,
    this.flat = false,
    this.relief = 1,
  }) : slices = List.unmodifiable(slices);
  final List<NeumorphicPieSlice> slices;
  final double sum;
  final int? selected;
  final NeumorphicColors colors;

  /// Whether it has the keyboard focus. The picked slice is then raised.
  final bool focused;

  /// Whether the light comes from the top right, as in a right-to-left language.
  final bool rtl;

  /// Whether it is drawn without light and shadow, and how strong they are otherwise.
  final bool flat;
  final double relief;
  @override
  void paint(Canvas canvas, Size size) {
    final width = size.shortestSide * .15;
    final oval = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - width) / 2 - 4,
    );
    // The ring pressed into the face as a groove; the slices stand raised in it.
    neumorphicChartGroove(
      canvas,
      neumorphicShape(
        ('groove', width),
        oval.inflate(width / 2 + 3),
        (outer) => Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(outer)
          ..addOval(outer.deflate(width + 6)),
      ),
      colors,
      flat: flat,
      rtl: rtl,
      relief: relief,
    );
    final gap = slices.where((s) => s.value > 0).length > 1
        ? 3 / (oval.width / 2)
        : 0.0;
    final selected = this.selected ?? (focused && slices.isNotEmpty ? 0 : null);
    var start = -math.pi / 2;
    for (final (i, s) in slices.indexed) {
      final sweep = s.value / sum * 2 * math.pi;
      if (sweep > gap) {
        _paintSlice(
          canvas,
          oval,
          start + gap / 2,
          sweep - gap,
          i == selected ? width + 6 : width,
          i,
          colors,
          lifted: i == selected,
          risen: i == selected && focused,
          flat: flat,
          rtl: rtl,
          relief: relief,
        );
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      !listEquals(slices, old.slices) ||
      sum != old.sum ||
      selected != old.selected ||
      focused != old.focused ||
      colors != old.colors ||
      rtl != old.rtl ||
      flat != old.flat ||
      relief != old.relief;
}

class _SliceKeyPainter extends CustomPainter {
  const _SliceKeyPainter(this.index, this.colors);
  final int index;
  final NeumorphicColors colors;
  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(1);
    final ink = _seriesInk(colors, index);
    canvas.drawOval(
      box,
      Paint()
        ..color = index < 3 ? ink : ink.withValues(alpha: _hollowFill(index)),
    );
    if (index < 3) return;
    canvas.drawOval(
      box,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_SliceKeyPainter old) =>
      old.index != index || old.colors != colors;
}

/// A small line without labels, to show a trend beside a text or a number. A dot marks the last value.
///
/// ```dart
/// NeumorphicSparkline(semanticLabel: 'Steps this week', values: const [4.2, 6.1, 5.0, 7.3])
/// ```
class NeumorphicSparkline extends StatelessWidget {
  /// A sparkline of [values].
  const NeumorphicSparkline({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.values,
    this.summary,
    this.width = 96,
    this.height = 32,
    this.format,
  });

  /// The name for a screen reader.
  final String semanticLabel;

  /// The values, oldest first. Null is left out.
  final List<double?> values;

  /// A sentence on what the data shows, for a screen reader; null reads the values.
  final String? summary;

  /// The width.
  final double width;

  /// The height.
  final double height;

  /// Writes a value for a screen reader; null reads the number in the user's language.
  final String Function(double value)? format;

  /// The style; it overrides [NeumorphicThemeData.chartStyle]. `foregroundColor` is the colour of the line.
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `maximumSize` and `fixedSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final fmt =
        format ?? (double value) => NeumorphicFormat.number(context, value);
    final look = neumorphicStyleOf([
      style,
      t.chartStyle,
    ], NeumorphicStatesScope.of(context));
    final area = neumorphicSizeOf(look, Size(width, height));
    final points = [
      for (final v in values)
        if (v != null && v.isFinite) v,
    ];
    return RawValueSemantics(
      container: true,
      label: semanticLabel,
      value: summary ?? points.map(fmt).join(', '),
      child: ExcludeSemantics(
        child: neumorphicOwnSize(
          width: area.width,
          height: area.height,
          child: CustomPaint(
            painter: _SparkPainter(
              points,
              t.colors,
              rtl: Directionality.of(context) == TextDirection.rtl,
              relief: t.chartRelief,
              ink: look.foregroundColor,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<double?>('values', values))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 96))
      ..add(DoubleProperty('height', height, defaultValue: 32))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(
    List<double> points,
    this.colors, {
    this.rtl = false,
    this.relief = 1,
    this.ink,
  }) : points = List.unmodifiable(points);

  /// How strong the light and shadow of the dot are.
  final double relief;
  final List<double> points;
  final NeumorphicColors colors;

  /// The colour of the line; null uses that of a first series.
  final Color? ink;

  /// Whether the last value is at the left.
  final bool rtl;
  @override
  void paint(Canvas canvas, Size size) {
    // The latest value's knob and its relief stay inside the box.
    const knob = 7.0;
    final area = EdgeInsets.fromLTRB(
      rtl ? knob : 2,
      knob,
      rtl ? 2 : knob,
      knob,
    ).deflateRect(Offset.zero & size);
    final ink = this.ink ?? _seriesInk(colors, 0);
    if (points.length < 2) {
      canvas.drawLine(
        area.centerLeft,
        area.centerRight,
        Paint()
          ..color = colors.textTertiary
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    final low = points.reduce(math.min), high = points.reduce(math.max);
    final span = high - low == 0 ? 1.0 : high - low;
    Offset at(int i) => Offset(
      _mirror(area, area.left + area.width * i / (points.length - 1), rtl),
      high == low
          ? area.center.dy
          : area.bottom - (points[i] - low) / span * area.height,
    );
    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    // Where it stands now: a knob raised in the ink.
    neumorphicChartRaised(
      canvas,
      neumorphicOval(
        Rect.fromCircle(center: at(points.length - 1), radius: 3.5),
      ),
      ink,
      colors,
      rtl: rtl,
      relief: relief,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(points, old.points) ||
      colors != old.colors ||
      rtl != old.rtl ||
      relief != old.relief ||
      ink != old.ink;
}
