/// Cyberdeck's data charts built on ui_core's [RawChart] and [RawPieChart]:
/// [CyberdeckLineChart], [CyberdeckBarChart], [CyberdeckAreaChart],
/// [CyberdeckDonutChart], and [CyberdeckSparkline].
library;

import 'containers.dart' show CyberdeckDisclosure;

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
    this.showTableToggle = false,
    this.labelHeader,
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

  /// Whether a "Show data table" disclosure under the chart opens its
  /// values as a table for anyone. A screen reader's "Show data table"
  /// opens the table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none
  /// when null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _DeckCartesianChart(
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    categories: categories,
    mode: _ChartMode.line,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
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
    this.showTableToggle = false,
    this.labelHeader,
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

  /// Whether a "Show data table" disclosure under the chart opens its
  /// values as a table for anyone. A screen reader's "Show data table"
  /// opens the table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none
  /// when null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _DeckCartesianChart(
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    categories: categories,
    mode: _ChartMode.bar,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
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
    this.showTableToggle = false,
    this.labelHeader,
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

  /// Whether a "Show data table" disclosure under the chart opens its
  /// values as a table for anyone. A screen reader's "Show data table"
  /// opens the table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none
  /// when null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _DeckCartesianChart(
    series: series,
    semanticLabel: semanticLabel,
    height: height,
    categories: categories,
    mode: _ChartMode.area,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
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
    this.interaction = RawChartInteraction.tapAndDrag,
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

  /// What reads a point out: a tap or a drag along it, the default; on a
  /// card that is a button, [RawChartInteraction.hoverOnly], so a tap is the
  /// card's.
  final RawChartInteraction interaction;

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
          interaction: interaction,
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
      ..add(IntProperty('values', values.length))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
        ),
      );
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
    this.showTableToggle = false,
    this.labelHeader,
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

  /// Whether a "Show data table" disclosure under the chart opens its
  /// values as a table for anyone. A screen reader's "Show data table"
  /// opens the table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none
  /// when null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.chartStyle], const {});
    final inks = _seriesPalette(c);
    final total = slices.fold<double>(0, (sum, s) => sum + s.value);
    final Widget readout = centerLabel ?? Text(_sayIn(context)(total));
    final words = cyberdeckTextOf(
      theme.textTheme.mono.copyWith(
        fontWeight: FontWeight.w700,
        color: layered.foregroundColor ?? c.text,
      ),
      layered.textStyle,
    );
    Widget donutOf(VoidCallback showTable) => SizedBox.square(
      dimension: size,
      child: RawPieChart(
        onShowTable: showTable,
        slices: slices,
        semanticLabel: semanticLabel,
        holeRadius: holeRadius,
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.all(CyberdeckSpacing.small),
        builder: (context, details) {
          // The keys' place before their first arrow is the first slice.
          final keys = details.states.contains(WidgetState.focused);
          final active = details.active ?? (keys ? 0 : null);
          final Widget label = active != null && active < details.slices.length
              ? Text(
                  '${upperCaseFor(details.slices[active].label, Localizations.maybeLocaleOf(context))}\n'
                  '${_sayIn(context)(slices[active].value)}',
                  semanticsLabel:
                      '${details.slices[active].label}\n'
                      '${_sayIn(context)(slices[active].value)}',
                  textAlign: TextAlign.center,
                )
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
                  picked: active,
                  pickedEdge: keys ? c.focusMark : c.text,
                ),
              ),
              if (holeRadius > 0.35)
                cyberdeckText(context, label, style: words),
            ],
          );
        },
      ),
    );
    return _WithTable(
      toggle: showTableToggle,
      table: () => RawChartTable.slices(
        slices: slices,
        formatValue: _sayIn(context),
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) {
        final donut = donutOf(showTable);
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
                        bottom: i + 1 < slices.length
                            ? CyberdeckSpacing.tight
                            : 0,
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
                          Flexible(
                            child: Text(
                              '${upperCaseFor(slice.label, Localizations.maybeLocaleOf(context))}  '
                              '${_sayIn(context)(slice.value)}',
                              semanticsLabel:
                                  '${slice.label}  '
                                  '${_sayIn(context)(slice.value)}',
                              style: cyberdeckTextOf(
                                theme.textTheme.mono.copyWith(
                                  fontSize: 12,
                                  color: layered.foregroundColor ?? c.text,
                                ),
                                layered.textStyle,
                              ),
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
      },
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

enum _ChartMode { line, bar, area }

// A value as the deck reads it, whole or to a tenth, in the reader's digits.
String Function(double value) _sayIn(BuildContext context) {
  final words = RawWidgetsLocalizations.of(context);
  return (v) =>
      words.formatDecimal(v, fractionDigits: v == v.roundToDouble() ? 0 : 1);
}

/// A chart and, on request, its readings as a table under it: a screen
/// reader's "Show data table" opens it, and with [toggle] a disclosure
/// under the chart opens and closes it for anyone. Once open, the disclosure
/// stays to close it.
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
  Widget build(BuildContext context) => RawChartBounds(
    plotHeight: widget.height,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: widget.chart(() => setState(() => _open = true))),
        if (widget.toggle || _open) ...[
          const SizedBox(height: CyberdeckSpacing.small),
          CyberdeckDisclosure(
            // Opened by a screen reader's action, it opens again as built.
            key: ValueKey(_open),
            initiallyExpanded: _open,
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

/// A cell of a chart's table in the deck's mono: headings in muted
/// capitals, rows on the rule, figures at the end in tabular widths.
Widget _tableCell(BuildContext context, RawChartTableCellDetails cell) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final numeric = cell.column > 0;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: cell.isHeader ? c.edge : c.rule),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CyberdeckSpacing.small,
        vertical: CyberdeckSpacing.tight,
      ),
      child: Text(
        cell.isHeader && theme.textTheme.lettering.capitals
            ? upperCaseFor(cell.text, Localizations.maybeLocaleOf(context))
            : cell.text,
        semanticsLabel: cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: theme.textTheme.mono.copyWith(
          fontSize: 12,
          fontWeight: cell.isHeader ? FontWeight.w700 : null,
          color: cell.isHeader ? c.textMuted : c.text,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
  );
}

class _DeckCartesianChart extends StatelessWidget {
  const _DeckCartesianChart({
    required this.series,
    required this.semanticLabel,
    required this.height,
    required this.categories,
    required this.mode,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  final List<RawChartSeries> series;
  final String semanticLabel;
  final double height;
  final List<String>? categories;
  final _ChartMode mode;
  final CyberdeckStyle? style;
  final bool showTableToggle;
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _WithTable(
    height: height,
    toggle: showTableToggle,
    table: () => RawChartTable(
      series: series,
      xAxis: categories != null ? RawChartXAxis.band : RawChartXAxis.linear,
      categories: categories,
      formatY: _sayIn(context),
      xHeader: labelHeader ?? '',
      semanticLabel: semanticLabel,
      cellBuilder: _tableCell,
    ),
    chart: (showTable) => _chart(context, showTable),
  );

  Widget _chart(BuildContext context, VoidCallback showTable) {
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
    final words = cyberdeckTextOf(
      theme.textTheme.mono.copyWith(
        fontSize: 11,
        color: layered.foregroundColor ?? c.textMuted,
      ),
      layered.textStyle,
    );
    // The axes' words at the reader's text size, and the room they take.
    final labels = words.copyWith(
      fontSize: MediaQuery.textScalerOf(context).scale(words.fontSize!),
    );
    final grown = math.max(
      0.0,
      (labels.fontSize! - words.fontSize!) * (words.height ?? 1.3),
    );
    final direction = Directionality.of(context);
    final room =
        (layered.padding(direction) ??
                const EdgeInsetsDirectional.fromSTEB(
                  44,
                  CyberdeckSpacing.regular,
                  CyberdeckSpacing.regular,
                  28,
                ))
            .resolve(direction) +
        EdgeInsets.only(top: grown / 2, bottom: grown);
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
            onShowTable: showTable,
            series: series,
            semanticLabel: semanticLabel,
            xAxis: categories != null
                ? RawChartXAxis.band
                : RawChartXAxis.linear,
            categories: categories,
            // The value axis stands at the reading start: on the right in a
            // right-to-left app, where the x scale runs from the right too.
            padding: room,
            // Values wider than the padding's room take what more they need.
            yLabelGutter: (ticks) => math.max(
              0,
              RawScaleTick.widestLabel(
                    ticks,
                    style: labels,
                    textDirection: direction,
                  ) +
                  12 -
                  (direction == TextDirection.rtl ? room.right : room.left),
            ),
            builder: (context, details) => CustomPaint(
              size: details.size,
              painter: _CartesianPainter(
                details: details,
                // The keys' place before their first arrow is the first
                // reading.
                at:
                    details.active ??
                    (details.states.contains(WidgetState.focused) &&
                            series.isNotEmpty
                        ? const RawChartPointRef(0, 0)
                        : null),
                focusMark: details.states.contains(WidgetState.focused)
                    ? c.focusMark
                    : null,
                onPicked: c.onFocus,
                say: _sayIn(context),
                inks: inks,
                // The first series a column of the fill text colour, edged
                // in the colour that holds it on paper; the reading picked
                // in the focus block's colour.
                body: c.fill,
                bodyEdge: c.fillEdge,
                picked: c.focus,
                capitals: theme.textTheme.lettering.capitals,
                locale: Localizations.maybeLocaleOf(context),
                ruleColor: c.rule,
                axisColor: c.edge,
                labelStyle: labels,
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
    required this.locale,
    required this.ruleColor,
    required this.axisColor,
    required this.labelStyle,
    required this.categories,
    required this.mode,
    required this.at,
    required this.focusMark,
    required this.onPicked,
    required this.say,
  });

  final RawChartDetails details;
  final List<Color> inks;
  final Color body;
  final Color bodyEdge;
  final Color picked;

  /// The reading picked, or the keys' place (the first before an arrow).
  final RawChartPointRef? at;

  /// The keys' focus marks, the brackets round the reading they are on;
  /// null while the focus doesn't show.
  final Color? focusMark;

  /// Words on a [picked] block: the readout's.
  final Color onPicked;

  /// A value in words.
  final String Function(double value) say;

  /// Whether the category names are set in capitals, as the theme's
  /// lettering sets its labels (a script without capitals keeps its
  /// letters).
  final bool capitals;

  /// Whose capitals ([upperCaseFor]).
  final Locale? locale;
  final Color ruleColor;
  final Color axisColor;
  final TextStyle labelStyle;
  final List<String>? categories;
  final _ChartMode mode;

  TextPainter _layLabel(String text) => TextPainter(
    text: TextSpan(
      text: capitals ? upperCaseFor(text, locale) : text,
      style: labelStyle,
    ),
    textDirection: details.textDirection,
    maxLines: 1,
  )..layout();

  /// The (name, centre) pairs [names] along the plot's foot, held clear of the
  /// plate's sides in [width]: every one, or every second, third... from the
  /// first, the most that stand apart.
  void _drawNames(Canvas canvas, List<(String, double)> names, double width) {
    final texts = [for (final (name, _) in names) _layLabel(name)];
    const side = CyberdeckSpacing.small;
    final lefts = [
      for (final (i, (_, centre)) in names.indexed)
        (centre - texts[i].width / 2)
            .clamp(side, math.max(side, width - side - texts[i].width))
            .toDouble(),
    ];
    bool clear(int every) {
      for (var i = every; i < names.length; i += every) {
        final (a, b) = lefts[i - every] <= lefts[i]
            ? (i - every, i)
            : (i, i - every);
        if (lefts[a] + texts[a].width + CyberdeckSpacing.small > lefts[b]) {
          return false;
        }
      }
      return true;
    }

    var every = 1;
    while (!clear(every)) {
      every++;
    }
    for (var i = 0; i < names.length; i += every) {
      texts[i].paint(canvas, Offset(lefts[i], details.plotArea.bottom + 6));
    }
    for (final text in texts) {
      text.dispose();
    }
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset anchor, {
    bool rightAlign = false,
    bool centerY = false,
  }) {
    final tp = _layLabel(text);
    try {
      final dx = rightAlign ? anchor.dx - tp.width : anchor.dx;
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

    // A value's name every step, or every second or third step where a line
    // of words is taller than that.
    final ticks = details.yTicks;
    final line = labelStyle.fontSize! * (labelStyle.height ?? 1.3);
    final every = ticks.length < 2
        ? 1
        : math.max(
            1,
            (line / math.max(1, (ticks[1].position - ticks[0].position).abs()))
                .ceil(),
          );
    for (final (i, tick) in ticks.indexed) {
      final y = details.y.map(tick.value);
      // The HUD's rules dashed, under the solid axes.
      for (var x = area.left; x < area.right; x += 10) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 6, area.right), y),
          gridPaint,
        );
      }
      if (i % every != 0) continue;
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
      _drawNames(canvas, [
        for (var i = 0; i < pCount; i++)
          (
            categories != null && i < categories!.length
                ? categories![i]
                : (i < details.xTicks.length
                      ? details.xTicks[i].label
                      : '${i + 1}'),
            slotCentre(i),
          ),
      ], size.width);
      final active = at;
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
          if (lit) {
            final mark = focusMark;
            if (mark != null) _brackets(canvas, bar.inflate(4), mark);
            _readout(canvas, area, bar.center.dx, i);
          }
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

    _drawNames(canvas, [
      if (categories != null && categories!.isNotEmpty)
        for (final (i, name) in categories!.indexed) (name, mapX(i.toDouble()))
      else
        for (final tick in details.xTicks) (tick.label, mapX(tick.value)),
    ], size.width);

    (double, int)? readAt;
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
        final active = at?.series == s && at?.index == i;
        paintCyberdeckDiamond(
          canvas,
          pos,
          active ? 5.0 : 3.2,
          active ? (Paint()..color = picked) : marker,
        );
        if (active) {
          final mark = focusMark;
          if (mark != null) {
            _brackets(canvas, Rect.fromCircle(center: pos, radius: 9), mark);
          }
          readAt = (pos.dx, i);
        }
      }
    }
    if (readAt != null) _readout(canvas, area, readAt.$1, readAt.$2);
  }

  /// The deck's focus brackets: a short arm along each side from each
  /// corner of [r], all four alike.
  void _brackets(Canvas canvas, Rect r, Color color) {
    final arm = math.min(6.0, r.shortestSide / 3);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final (corner, dx, dy) in [
      (r.topLeft, 1.0, 1.0),
      (r.topRight, -1.0, 1.0),
      (r.bottomLeft, 1.0, -1.0),
      (r.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx + dx * arm, corner.dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(corner.dx, corner.dy + dy * arm),
        paint,
      );
    }
  }

  /// The picked reading in words on a block of the picked colour, at the
  /// plot's top on the far side from [x]: its label, then each series'
  /// value.
  void _readout(Canvas canvas, Rect area, double x, int index) {
    final label = categories != null && index < categories!.length
        ? categories![index]
        : (index < details.series.first.points.length
              ? _xWords(details.series.first.points[index].x)
              : '');
    final lines = [
      label,
      for (final s in details.series)
        if (index < s.points.length && s.points[index].y != null)
          details.series.length > 1
              ? '${s.label}  ${say(s.points[index].y!)}'
              : say(s.points[index].y!),
    ];
    final tp = TextPainter(
      text: TextSpan(
        text: (capitals ? lines.map((l) => upperCaseFor(l, locale)) : lines)
            .join('\n'),
        style: labelStyle.copyWith(color: onPicked),
      ),
      textDirection: details.textDirection,
    );
    try {
      const pad = 4.0;
      // Inside the chart: what doesn't fit on a line wraps.
      tp.layout(maxWidth: math.max(0, details.size.width - pad * 2));
      final w = tp.width + pad * 2;
      final h = tp.height + pad * 2;
      final left = (x > area.center.dx ? area.left + 6 : area.right - 6 - w)
          .clamp(0.0, math.max(0.0, details.size.width - w))
          .toDouble();
      final box = Rect.fromLTWH(left, area.top + 4, w, h);
      canvas.drawRect(box, Paint()..color = picked);
      tp.paint(canvas, box.topLeft + const Offset(pad, pad));
    } finally {
      tp.dispose();
    }
  }

  // An x value's label: the tick's at it, else the number.
  String _xWords(double x) {
    for (final t in details.xTicks) {
      if ((t.value - x).abs() < 1e-9) return t.label;
    }
    return say(x);
  }

  @override
  bool shouldRepaint(_CartesianPainter old) =>
      old.details != details ||
      old.mode != mode ||
      old.labelStyle != labelStyle ||
      old.body != body ||
      old.bodyEdge != bodyEdge ||
      old.picked != picked ||
      old.at != at ||
      old.focusMark != focusMark ||
      old.onPicked != onPicked ||
      old.capitals != capitals ||
      old.locale != locale;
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
    required this.picked,
    required this.pickedEdge,
  });

  final RawPieChartDetails details;
  final List<Color> inks;
  final Color ground;
  final Color edge;

  /// The slice picked, or the keys' place; its edge, the keys' focus mark
  /// while it shows.
  final int? picked;
  final Color pickedEdge;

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
    final at = picked;
    if (at != null && at < details.slices.length) {
      // The picked slice outlined.
      final s = details.slices[at];
      final inner = Rect.fromCircle(
        center: details.centre,
        radius: details.holeRadius,
      );
      // Clear of the slice on every side, so it reads on the ground.
      final reach = 4 / details.radius;
      canvas.drawPath(
        Path()
          ..arcTo(
            outer.inflate(3),
            s.startAngle - reach,
            s.sweepAngle + reach * 2,
            true,
          )
          ..arcTo(
            inner.deflate(3),
            s.startAngle + s.sweepAngle + reach,
            -s.sweepAngle - reach * 2,
            false,
          )
          ..close(),
        Paint()
          ..color = pickedEdge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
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
  bool shouldRepaint(_DonutPainter old) =>
      old.details != details ||
      old.picked != picked ||
      old.pickedEdge != pickedEdge;
}
