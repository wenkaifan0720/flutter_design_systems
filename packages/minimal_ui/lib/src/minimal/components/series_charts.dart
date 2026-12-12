/// Line, area and donut charts: series over a run of labels, and parts of
/// a whole.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/cap_label.dart';
import '../component_themes.dart';
import '../helpers/chart_figures.dart';
import '../helpers/chart_view.dart';
import '../helpers/controls.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'feedback.dart';

/// One named run of values in a [MinimalLineChart] or [MinimalAreaChart]:
/// one value per label. [color] overrides the chart's palette.
@immutable
class MinimalChartSeries {
  /// A series called [name] through [values].
  const MinimalChartSeries(this.name, this.values, {this.color});

  /// What it measures, in the legend.
  final String name;

  /// Its values, one per label.
  final List<double> values;

  /// Its colour; null takes the next of the chart's.
  final Color? color;
}

/// One part of a [MinimalPieChart]'s whole.
@immutable
class MinimalChartSlice {
  /// A part called [label] worth [value].
  const MinimalChartSlice(this.label, this.value, {this.color});

  /// What it is, in the legend.
  final String label;

  /// How much it is.
  final double value;

  /// Its colour; null takes the next of the chart's.
  final Color? color;
}

/// The colours a chart gives its series in order: the look's inks from the
/// text colour down, then the tones. A chart is an instrument in Minimal's
/// monochrome; the accent stays for what is acted on, so no series wears it
/// unless it is given it.
///
/// In light mode the inks are the text colour, the quiet and the faint text
/// colours. In dark mode the text colour is softened a fifth toward the
/// background and the third ink is the text colour at half over the card: a
/// slice of the full colour glares on the dark background, and one of the faint
/// text colour all but sinks into it.
List<Color> minimalChartPalette(MinimalThemeData t) => [
  if (t.isLightAppearance) ...[
    t.foreground,
    t.mutedForeground,
    t.textTertiary,
  ] else ...[
    Color.alphaBlend(t.foreground.withValues(alpha: 0.8), t.card),
    t.mutedForeground,
    Color.alphaBlend(t.foreground.withValues(alpha: 0.5), t.card),
  ],
  t.success,
  t.warning,
  t.destructive,
];

/// A step of 1, 2 or 5 times a power of ten near [rough].
double _nice(double rough) {
  if (rough <= 0) return 1;
  final power = math.pow(10, (math.log(rough) / math.ln10).floor()).toDouble();
  final f = rough / power;
  final step = f <= 1
      ? 1
      : f <= 2
      ? 2
      : f <= 5
      ? 5
      : 10;
  return step * power;
}

/// The scale a plot of [series] runs on: its lowest and highest rule and
/// the step between them. [series] holds at least one value.
// A line reads its values' own range, as Material's does; an area stands on
// zero, its fill meaning the whole of each value.
({double bottom, double top, double step}) _scaleOf(
  List<List<double>> series, {
  bool fromZero = true,
}) {
  final all = [for (final s in series) ...s];
  var lo = all.reduce(math.min);
  var hi = all.reduce(math.max);
  if (fromZero && lo > 0) lo = 0;
  if (hi == lo) hi = lo + 1;
  final step = _nice((hi - lo) / 4);
  return (
    bottom: (lo / step).floor() * step,
    top: (hi / step).ceil() * step,
    step: step,
  );
}

/// A series over a run of labels — signups a day, revenue a month, two
/// plans against each other: 1.6 px lines with round joins on a plot of
/// hairline rules, the values' scale in mono down its start edge and
/// [labels] in mono under it, a legend over it when there is more than one
/// series. The first series takes the text colour, the next the quieter
/// inks: no series wears the accent unless given it.
///
/// The readout follows the pointer, a finger dragged across it, or the
/// arrow keys once the chart has focus: a hairline down the nearest label,
/// a dot on each line and a small card with the label and every series'
/// value — a chart's readout is information, so it answers a hovering
/// pointer. [loading] shows a pulsing placeholder over the whole box the
/// chart takes (its plot and the labels under it); with no values the
/// plot's rules run across that box and say so ([emptyLabel], else
/// "No data").
///
/// ```dart
/// MinimalLineChart(series: [MinimalChartSeries('Signups', weekly)], labels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
/// ```
class MinimalLineChart extends StatelessWidget {
  /// Lines through [series].
  const MinimalLineChart({
    super.key,
    required this.series,
    this.labels,
    this.height,
    this.loading = false,
    this.emptyLabel,
    this.semanticLabel,
    this.format,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The lines.
  final List<MinimalChartSeries> series;

  /// One short label per value (`M`, `Jan`, `09:00`), in mono under the
  /// plot; long runs print as many as fit, evenly spaced, the first and the
  /// last among them whenever two fit.
  final List<String>? labels;

  /// The plot's height.
  /// Null takes the style's size, else 180.
  final double? height;

  /// The chart's style, over `components.lineChart`: `side` (or `edge`) the
  /// rules (colour and width), `foreground` and `textStyle` the scale's and
  /// the labels' colour and text style, `fill` the background the points stand on (the
  /// surface unless given: set it on a tinted card), `shape`,
  /// `borderRadius` and `corners` the focus ring's and the skeleton's
  /// outline, `minimumSize`, `maximumSize` and `fixedSize` the plot's
  /// height, and `padding` the space round the chart (none unless given).
  /// Each series keeps its own colour: `iconColor`, `iconSize`, `shadows`
  /// and `depth` do not apply.
  final MinimalStyle? style;

  /// {@template minimal.loading}
  /// Whether the data is still coming: a skeleton.
  /// {@endtemplate}
  final bool loading;

  /// What a chart with no values says.
  final String? emptyLabel;

  /// What a screen reader hears for the chart as a whole.
  final String? semanticLabel;

  /// How a value prints in the scale and the readout; null prints it
  /// short (`1.2k`).
  final String Function(double value)? format;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _SeriesChart(
    series: series,
    labels: labels,
    height: height,
    loading: loading,
    emptyLabel: emptyLabel,
    semanticLabel: semanticLabel,
    format: format,
    styles: [style, context.minimalTheme.components.lineChart],
    area: false,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(StringProperty('emptyLabel', emptyLabel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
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

/// A [MinimalLineChart] with the background under each line filled with one
/// flat, faint tint of its colour: for a
/// quantity that accumulates or a total over time, where the area itself
/// says "how much". Everything else — the scale, the labels, the legend,
/// the readout, the loading and empty states — is the line chart's.
///
/// ```dart
/// MinimalAreaChart(series: [MinimalChartSeries('Revenue', monthly)], labels: months, format: (v) => '\$${v.round()}')
/// ```
class MinimalAreaChart extends StatelessWidget {
  /// Filled areas under [series].
  const MinimalAreaChart({
    super.key,
    required this.series,
    this.labels,
    this.height,
    this.loading = false,
    this.emptyLabel,
    this.semanticLabel,
    this.format,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The areas.
  final List<MinimalChartSeries> series;

  /// The run of labels under the chart.
  final List<String>? labels;

  /// Its plot's height.
  /// Null takes the style's size, else 180.
  final double? height;

  /// The chart's style, over `components.areaChart`: `side` (or `edge`) the
  /// rules (colour and width), `foreground` and `textStyle` the scale's and
  /// the labels' colour and text style, `fill` the background the points stand on (the
  /// surface unless given: set it on a tinted card), `shape`,
  /// `borderRadius` and `corners` the focus ring's and the skeleton's
  /// outline, `minimumSize`, `maximumSize` and `fixedSize` the plot's
  /// height, and `padding` the space round the chart (none unless given).
  /// Each series keeps its own colour: `iconColor`, `iconSize`, `shadows`
  /// and `depth` do not apply.
  final MinimalStyle? style;

  /// {@macro minimal.loading}
  final bool loading;

  /// What a chart with no values says.
  final String? emptyLabel;

  /// What a screen reader calls the chart.
  final String? semanticLabel;

  /// Prints a value in the readout and to a screen reader.
  final String Function(double value)? format;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _SeriesChart(
    series: series,
    labels: labels,
    height: height,
    loading: loading,
    emptyLabel: emptyLabel,
    semanticLabel: semanticLabel,
    format: format,
    styles: [style, context.minimalTheme.components.areaChart],
    area: true,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(StringProperty('emptyLabel', emptyLabel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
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

class _SeriesChart extends StatefulWidget {
  const _SeriesChart({
    required this.series,
    required this.labels,
    required this.height,
    required this.loading,
    required this.emptyLabel,
    required this.semanticLabel,
    this.format,
    required this.styles,
    required this.area,
    required this.showTableToggle,
    required this.labelHeader,
  });

  final bool showTableToggle;
  final String? labelHeader;

  final List<MinimalChartSeries> series;
  final List<String>? labels;
  final double? height;

  /// The chart's style over its part theme.
  final List<MinimalStyle?> styles;
  final bool loading;
  final String? emptyLabel;
  final String? semanticLabel;

  /// The caller's words for a value; null: [minimalChartValues].
  final String Function(double)? format;
  final bool area;

  @override
  State<_SeriesChart> createState() => _SeriesChartState();
}

class _SeriesChartState extends State<_SeriesChart> {
  // Whether the values show as a table under the chart.
  var _open = false;

  final _ChartWords _words = _ChartWords();

  // Whether the chart shows its focus.
  late final RawFocusShown _shown = RawFocusShown((_) {
    if (mounted) setState(() {});
  });

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_fontsChanged);
  }

  // A font arrived: the gutters and the laid words are measured again.
  void _fontsChanged() => setState(_words.dispose);

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_fontsChanged);
    _shown.dispose();
    _words.dispose();
    super.dispose();
  }

  int get _count =>
      widget.series.fold(0, (n, s) => math.max(n, s.values.length));

  String _say(double v) =>
      widget.format?.call(v) ?? minimalChartFigure(context, v);

  /// The scale's least width at the start edge.
  static const double _axis = 36;

  /// The space between a scale figure and the plot.
  static const double _figureGap = 6;

  /// The space between the plot's lowest rule and the labels under it.
  static const double _labelGap = 6;

  /// The bands over and under the plot, from the line a scale figure or a
  /// label takes at the text scale: over it ([head]) half that line, so the
  /// top figure, centred on the top rule, stands inside the chart's box;
  /// under it ([strip]) the labels' line and the space above it.
  ({double head, double strip}) _bands(TextStyle figure, TextScaler scaler) {
    final tp = TextPainter(
      text: TextSpan(text: '0', style: figure),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final line = tp.height;
    tp.dispose();
    return (
      head: (line / 2).ceilToDouble(),
      strip: (_labelGap + line).ceilToDouble(),
    );
  }

  /// The plot's gutters: at the start edge as wide as the widest scale
  /// figure needs (never less than [_axis]), at the end edge half the
  /// widest label, so the last label stands centred on its own point.
  ({double axis, double end}) _gutters(TextStyle figure, TextScaler scaler) {
    final scale = _scaleOf([
      for (final s in widget.series) s.values,
    ], fromZero: widget.area);
    final widest = RawScaleTick.widestLabel(
      [
        for (
          var v = scale.bottom;
          v <= scale.top + scale.step / 2;
          v += scale.step
        )
          RawScaleTick(value: v, position: v, label: _say(v)),
      ],
      style: figure,
      textScaler: scaler,
    );
    final names = widget.labels;
    final label = names == null || names.isEmpty
        ? 0.0
        : RawScaleTick.widestLabel(
            [
              for (final (i, name) in names.take(_count).indexed)
                RawScaleTick(
                  value: i.toDouble(),
                  position: i.toDouble(),
                  label: name,
                ),
            ],
            style: figure,
            textScaler: scaler,
          );
    return (
      axis: math.max(_axis, (widest + _figureGap).ceilToDouble()),
      end: (label / 2).ceilToDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(widget.styles, const {});
    final ruleColour = so.side?.color ?? so.sideColor ?? t.border;
    final ruleWidth = so.side?.width ?? t.hairline;
    final frame = so.outlineOr(t, RawCorner.small, t.shapes.small);
    final palette = minimalChartPalette(t);
    final colours = [
      for (var i = 0; i < widget.series.length; i++)
        widget.series[i].color ?? palette[i % palette.length],
    ];
    final legend = widget.series.length > 1
        ? Padding(
            padding: const EdgeInsets.only(bottom: MinimalSpacing.s12),
            child: _Legend(
              names: [for (final s in widget.series) s.name],
              colours: colours,
            ),
          )
        : null;
    final n = _count;
    final figure = so.textStyle == null && so.foregroundColor == null
        ? t.countFigure.c(t.mutedForeground)
        : so.text(t.countFigure, so.foregroundColor ?? t.mutedForeground);
    final scaler = MediaQuery.textScalerOf(context);
    final (:head, :strip) = _bands(figure, scaler);
    final height = widget.height ?? so.boxSize(const Size(0, 180)).height;
    // The box a loaded chart takes under its legend: the plot, half a
    // figure's line over it and the labels under it. Loading and empty
    // charts fill the same box, so nothing blank hangs below them.
    final whole = head + height + strip;
    final Widget plot;
    if (widget.loading) {
      // The chart's whole width, as the empty state: with no axis labels
      // drawn yet, a gutter kept for them reads as a misaligned block. A
      // plot-sized block takes the chart's own corners (its focus frame's),
      // not a text line's.
      plot = SizedBox(
        height: whole,
        child: Semantics(
          label: MinimalLocalizations.of(context).loading,
          child: MinimalSkeleton(height: double.infinity, shape: frame),
        ),
      );
    } else if (n == 0) {
      // The plot's rules with no line on them, and why: one hairline alone
      // would read as a stray divider.
      plot = SizedBox(
        height: whole,
        child: CustomPaint(
          painter: _EmptyPlotPainter(rule: ruleColour, stroke: ruleWidth),
          child: Center(
            child: Text(
              widget.emptyLabel ?? MinimalLocalizations.of(context).noData,
              // Why it is empty is content: the caption's quiet ink, as a
              // table's empty line (the faintest ink is a placeholder's).
              style: t.bodySmall.c(t.mutedForeground),
            ),
          ),
        ),
      );
    } else {
      final (:axis, :end) = _gutters(figure, scaler);
      final labels = widget.labels;
      // ui_core picks the point (a pointer along x, a finger's scrub, the
      // keys), says it and the data, and holds the focus; Minimal's painter
      // keeps its own plot, which the padding hands ui_core: the gutters
      // at the sides, half a figure's line over it, the labels under it.
      plot = SizedBox(
        height: whole,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: _shown.onFocusChange,
          child: RawChart(
            onShowTable: () => setState(() => _open = true),
            semanticLabel:
                widget.semanticLabel ??
                [for (final s in widget.series) s.name].join(', '),
            series: [
              for (final s in widget.series)
                RawChartSeries(
                  label: s.name,
                  points: [
                    for (var i = 0; i < s.values.length; i++)
                      RawChartPoint(i.toDouble(), s.values[i]),
                  ],
                ),
            ],
            // One point stands in the middle, as the painter draws it.
            xAxis: n <= 1 ? RawChartXAxis.band : RawChartXAxis.linear,
            padding: EdgeInsetsDirectional.fromSTEB(axis, head, end, strip),
            formatX: (x) {
              final i = x.round();
              return labels != null && i >= 0 && i < labels.length
                  ? labels[i]
                  : '${i + 1}';
            },
            formatY: widget.format,
            valueFormat: minimalChartValues,
            builder: (context, chart) {
              final at = chart.active?.index;
              final width = chart.size.width;
              final span = width - axis - end;
              // While the keys' focus shows, the place they are on (before
              // the first arrow, the first) is marked as picked and its
              // points ringed in the focus ring's ink; the plot keeps no
              // frame of its own.
              final ring =
                  chart.states.contains(WidgetState.focused) && _shown.value;
              // Reading a line is aiming at a point: the crosshair.
              return MouseRegion(
                cursor: SystemMouseCursors.precise,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(
                      size: Size(width, whole),
                      painter: _SeriesPainter(
                        series: [for (final s in widget.series) s.values],
                        colours: colours,
                        labels: widget.labels,
                        area: widget.area,
                        at: at ?? (ring ? 0 : null),
                        focus: ring ? t.ring : null,
                        focusWidth: t.focusWidth,
                        format: _say,
                        rule: ruleColour,
                        guide: t.textTertiary,
                        ground: so.backgroundColor ?? t.card,
                        figure: figure,
                        stroke: ruleWidth,
                        axis: axis,
                        end: end,
                        figureGap: _figureGap,
                        head: head,
                        strip: strip,
                        labelGap: _labelGap,
                        rtl: Directionality.of(context) == TextDirection.rtl,
                        scaler: scaler,
                        words: _words,
                      ),
                    ),
                    if (at != null)
                      MinimalChartReadout(
                        label: labels != null && at < labels.length
                            ? labels[at]
                            : null,
                        rows: [
                          for (var s = 0; s < widget.series.length; s++)
                            if (at < widget.series[s].values.length)
                              (
                                widget.series[s].name,
                                _say(widget.series[s].values[at]),
                                colours[s],
                              ),
                        ],
                        x: n <= 1
                            ? axis + span / 2
                            : axis + span * at / (n - 1),
                        width: width,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    }
    // A loading or empty plot is no stop: its words are its node.
    final node = widget.loading || n == 0
        ? Semantics(container: true, label: widget.semanticLabel, child: plot)
        : plot;
    final room = so.paddingIn(context);
    // The chart stays the column's first rows whether its table shows or
    // not, so opening the table keeps the reading it was on.
    final whole2 = RawChartBounds(
      plotHeight: whole,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?legend,
          Flexible(child: node),
          if (n > 0 && !widget.loading && (widget.showTableToggle || _open))
            minimalChartTable(
              context,
              open: _open,
              onChanged: (open) => setState(() => _open = open),
              table: RawChartTable(
                series: [
                  for (final s in widget.series)
                    RawChartSeries(
                      label: s.name,
                      points: [
                        for (var i = 0; i < s.values.length; i++)
                          RawChartPoint(i.toDouble(), s.values[i]),
                      ],
                    ),
                ],
                xAxis: RawChartXAxis.band,
                categories: [
                  for (var i = 0; i < n; i++)
                    widget.labels != null && i < widget.labels!.length
                        ? widget.labels![i]
                        : '${i + 1}',
                ],
                formatY: widget.format,
                valueFormat: minimalChartValues,
                xHeader: widget.labelHeader ?? '',
                semanticLabel:
                    widget.semanticLabel ??
                    [for (final s in widget.series) s.name].join(', '),
                cellBuilder: minimalChartTableCell,
              ),
            ),
        ],
      ),
    );
    return room == null ? whole2 : Padding(padding: room, child: whole2);
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.names, required this.colours});

  final List<String> names;
  final List<Color> colours;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return ExcludeSemantics(
      child: Wrap(
        spacing: MinimalSpacing.s12,
        runSpacing: MinimalSpacing.s4,
        children: [
          for (var i = 0; i < names.length; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: ShapeDecoration(
                    color: colours[i],
                    shape: const CircleBorder(),
                  ),
                ),
                const SizedBox.square(dimension: MinimalSpacing.s4 + 2),
                Flexible(
                  child: minimalCapLabel(
                    Text(names[i], style: t.caption.c(t.mutedForeground)),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// An empty chart's rules: four hairlines a third of its box apart, top to
/// bottom, as a plot's scale stands, with the text that say why between
/// the middle two.
class _EmptyPlotPainter extends CustomPainter {
  const _EmptyPlotPainter({required this.rule, required this.stroke});

  final Color rule;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (stroke <= 0 || size.height < stroke) return;
    final line = Paint()
      ..color = rule
      ..strokeWidth = stroke;
    for (var i = 0; i <= 3; i++) {
      // On the pixel grid, as the scale's rules are, and inside the box.
      final y = ((size.height * i / 3).roundToDouble() + stroke / 2).clamp(
        stroke / 2,
        size.height - stroke / 2,
      );
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_EmptyPlotPainter old) =>
      old.rule != rule || old.stroke != stroke;
}

/// A series chart's words (its scale figures and labels), each laid out once
/// and kept while their style and scale hold: a frame's painter reuses the
/// last frame's, and the chart's state disposes them with itself.
class _ChartWords {
  final Map<String, TextPainter> _laid = {};
  TextStyle? _style;
  TextScaler? _scaler;
  TextDirection? _direction;

  /// [s] laid out in [style] at [scaler], in the page's [direction].
  TextPainter of(
    String s,
    TextStyle style,
    TextScaler scaler,
    TextDirection direction,
  ) {
    if (style != _style || scaler != _scaler || direction != _direction) {
      dispose();
      _style = style;
      _scaler = scaler;
      _direction = direction;
    }
    return _laid.putIfAbsent(
      s,
      () => TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout(),
    );
  }

  void dispose() {
    for (final painter in _laid.values) {
      painter.dispose();
    }
    _laid.clear();
  }
}

class _SeriesPainter extends CustomPainter {
  _SeriesPainter({
    required this.series,
    required this.colours,
    required this.labels,
    required this.area,
    required this.at,
    required this.format,
    required this.rule,
    required this.guide,
    required this.ground,
    required this.figure,
    required this.stroke,
    required this.axis,
    required this.end,
    required this.figureGap,
    required this.head,
    required this.strip,
    required this.labelGap,
    required this.rtl,
    required this.scaler,
    required this.words,
    this.focus,
    this.focusWidth = 0,
  });

  /// The focus ring's ink while the keys are on the chart: the points at
  /// [at] are ringed in it, [focusWidth] wide and 2 px out.
  final Color? focus;
  final double focusWidth;

  final List<List<double>> series;
  final List<Color> colours;
  final List<String>? labels;
  final bool area;
  final int? at;
  final String Function(double) format;
  final Color rule;
  final Color guide;
  final Color ground;
  final TextStyle figure;
  final double stroke;
  final double axis;

  /// The gutter past the last point, at the end edge.
  final double end;
  final double figureGap;

  /// The band over the plot: space for the top figure's upper half.
  final double head;

  /// The band under the plot: the labels and the space over them.
  final double strip;

  /// The space between the lowest rule and the labels.
  final double labelGap;
  final bool rtl;
  final TextScaler scaler;

  /// The chart's laid-out words, which its state owns and disposes.
  final _ChartWords words;

  TextPainter _text(String s) =>
      words.of(s, figure, scaler, rtl ? TextDirection.rtl : TextDirection.ltr);

  @override
  void paint(Canvas canvas, Size size) {
    final (:bottom, :top, :step) = _scaleOf(series, fromZero: area);
    final plotH = size.height - head - strip;
    final plotW = size.width - axis - end;
    final foot = head + plotH;
    final n = series.fold(0, (m, s) => math.max(m, s.length));
    double y(double v) => foot - (v - bottom) / (top - bottom) * plotH;
    double x(int i) {
      final along = n <= 1 ? plotW / 2 : plotW * i / (n - 1);
      return rtl ? size.width - axis - along : axis + along;
    }

    // The scale: a hairline at each step across the plot, from the first
    // point to the last, where an area's fill ends too; its figure in the
    // start gutter, which is as wide as the widest figure needs. Each
    // figure is centred on its rule but the lowest, which rises to stand
    // on its rule (as far as the figure over it leaves room), so the scale
    // stops above the labels and the corner where the two meet keeps its
    // air.
    // A hairline of 0 draws no rules; the figures stay.
    final line = Paint()
      ..color = stroke > 0 ? rule : const Color(0x00000000)
      ..strokeWidth = stroke;
    final from = rtl ? end : axis;
    final to = rtl ? size.width - axis : size.width - end;
    final pitch = plotH * step / (top - bottom);
    var lowest = true;
    for (var v = bottom; v <= top + step / 2; v += step) {
      final yy = y(v).roundToDouble() + stroke / 2;
      canvas.drawLine(Offset(from, yy), Offset(to, yy), line);
      final tp = _text(format(v));
      final tx = rtl
          ? size.width - axis + figureGap
          : axis - figureGap - tp.width;
      final rise = lowest
          ? math.min((tp.height + stroke) / 2, math.max(0.0, pitch - tp.height))
          : 0.0;
      tp.paint(canvas, Offset(tx, yy - tp.height / 2 - rise));
      lowest = false;
    }

    // The labels: as many as fit, each centred on its own point, evenly
    // spaced and keeping both ends, so the line never runs past its last
    // label. One that cannot stand on its point inside the chart is left
    // out rather than pushed off it.
    final names = labels;
    if (names != null && names.isNotEmpty && n > 0) {
      final widest = names.map((s) => _text(s).width).reduce(math.max);
      final count = math.min(n, names.length);
      final shown = _evenLabels(
        count,
        pitch: n <= 1 ? 0 : plotW / (n - 1),
        room: widest + 12,
      );
      for (final i in shown) {
        final tp = _text(names[i]);
        final left = x(i) - tp.width / 2;
        if (left < -0.5 || left + tp.width > size.width + 0.5) continue;
        tp.paint(canvas, Offset(left, foot + labelGap));
      }
    }

    // The guide under the readout.
    final a = at;
    if (a != null) {
      canvas.drawLine(
        Offset(x(a), head),
        Offset(x(a), foot),
        Paint()
          ..color = stroke > 0 ? guide : const Color(0x00000000)
          ..strokeWidth = stroke,
      );
    }

    for (var s = 0; s < series.length; s++) {
      final values = series[s];
      if (values.isEmpty) continue;
      final colour = colours[s];
      final path = Path()..moveTo(x(0), y(values[0]));
      for (var i = 1; i < values.length; i++) {
        path.lineTo(x(i), y(values[i]));
      }
      if (area) {
        final fill = Path.from(path)
          ..lineTo(x(values.length - 1), foot)
          ..lineTo(x(0), foot)
          ..close();
        // One flat tint, as a sparkline's: Minimal draws no gradients.
        canvas.drawPath(fill, Paint()..color = colour.withValues(alpha: 0.1));
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = colour,
      );
      if (a != null && a < values.length) {
        final c = Offset(x(a), y(values[a]));
        canvas
          ..drawCircle(c, 4, Paint()..color = ground)
          ..drawCircle(
            c,
            4,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = colour,
          );
        if (focus case final ink? when focusWidth > 0) {
          canvas.drawCircle(
            c,
            5 + 2 + focusWidth / 2,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = focusWidth
              ..color = ink,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SeriesPainter old) =>
      old.series != series ||
      old.colours.length != colours.length ||
      old.at != at ||
      old.focus != focus ||
      old.focusWidth != focusWidth ||
      old.area != area ||
      old.rule != rule ||
      old.figure != figure ||
      old.axis != axis ||
      old.end != end ||
      old.head != head ||
      old.strip != strip ||
      old.rtl != rtl ||
      old.labels != labels;
}

/// Which of a run of [count] labels, [pitch] apart, a chart prints when
/// each needs [room] from the next: every one when they fit, else the most
/// that fit at evenly spaced indices that keep the first and the last
/// (index `round(i * (count - 1) / (m - 1))` for m labels), else the first
/// alone.
List<int> _evenLabels(
  int count, {
  required double pitch,
  required double room,
}) {
  if (count <= 1) return [for (var i = 0; i < count; i++) i];
  final last = count - 1;
  // No more than the even gaps could hold; fewer when rounding brings two
  // picks a point closer than the rest.
  final most = pitch <= 0
      ? 1
      : math.min(count, (last * pitch / room).floor() + 1);
  for (var m = most; m >= 2; m--) {
    final picks = [for (var i = 0; i < m; i++) (i * last / (m - 1)).round()];
    var fits = true;
    for (var i = 1; i < m && fits; i++) {
      fits = (picks[i] - picks[i - 1]) * pitch >= room;
    }
    if (fits) return picks;
  }
  return const [0];
}

/// Parts of a whole — spend by category, plans by count, a disk by kind:
/// a donut of the [slices] in the chart palette with a 2 px gap of the
/// surface between them, and in its hole the total (or [centerValue] and
/// [centerLabel]); beside it (under it when narrow) a legend of each
/// slice's swatch, label, value and share. Keep it to five or six slices;
/// fold the rest into "Other".
///
/// The readout: pointing at or tapping a slice, or the arrow keys once the
/// chart has focus, picks it — the others fade back and the hole reads
/// that slice's label and share. [loading] shows a pulsing ring; with no
/// values it says so ([emptyLabel], else "No data").
///
/// ```dart
/// MinimalPieChart(slices: const [MinimalChartSlice('Design', 42), MinimalChartSlice('Build', 31), MinimalChartSlice('Ops', 12)], centerLabel: 'Hours')
/// ```
class MinimalPieChart extends StatefulWidget {
  /// A ring of [slices].
  const MinimalPieChart({
    super.key,
    required this.slices,
    this.centerLabel,
    this.centerValue,
    this.size,
    this.thickness = 22,
    this.legend = true,
    this.loading = false,
    this.emptyLabel,
    this.semanticLabel,
    this.format,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The parts.
  final List<MinimalChartSlice> slices;

  /// The text under the figure in the hole ("Hours", "Total").
  final String? centerLabel;

  /// The figure in the hole; null prints the total.
  final String? centerValue;

  /// The donut's diameter; null takes the style's size, else 168.
  final double? size;

  /// The ring's width.
  final double thickness;

  /// Whether it lists the parts beside the ring.
  final bool legend;

  /// {@macro minimal.loading}
  final bool loading;

  /// What a chart with no values says.
  final String? emptyLabel;

  /// What a screen reader calls the chart.
  final String? semanticLabel;

  /// Prints a value in the legend and to a screen reader.
  final String Function(double value)? format;

  /// The chart's style, over `components.pieChart`: `edge` the ring's
  /// track, `fill` the gaps between parts (the surface unless given: set it
  /// on a tinted card), `foreground` and `textStyle` the figure in the
  /// hole, `minimumSize`, `maximumSize` and `fixedSize` the diameter, and
  /// `padding` the space round the chart (none unless given). Each part
  /// keeps its own colour and the ring stays round: `side`, `shape`,
  /// `borderRadius`, `corners`, `iconColor`, `iconSize`, `shadows` and
  /// `depth` do not apply.
  final MinimalStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  State<MinimalPieChart> createState() => _MinimalPieChartState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalChartSlice>('slices', slices))
      ..add(StringProperty('centerLabel', centerLabel, defaultValue: null))
      ..add(StringProperty('centerValue', centerValue, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(DoubleProperty('thickness', thickness, defaultValue: 22))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'legend: false'))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(StringProperty('emptyLabel', emptyLabel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has('format', format),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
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

class _MinimalPieChartState extends State<MinimalPieChart> {
  /// ui_core's picked slice, mirrored for the legend beside the ring.
  int? _at;

  // Whether the values show as a table under the chart.
  var _open = false;

  // Whether the ring shows its focus.
  late final RawFocusShown _shown = RawFocusShown((_) {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  /// The widest the legend runs.
  static const double _legendWidth = 280;

  double get _total =>
      widget.slices.fold(0.0, (s, x) => s + math.max(0.0, x.value));

  void _picked(int? i) {
    if (i == _at) return;
    void set() {
      if (mounted) setState(() => _at = i);
    }

    // A pick the chart drops as it builds (new slices) lands after it.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => set());
    } else {
      set();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([widget.style, t.components.pieChart], const {});
    final size = widget.size ?? so.boxSize(const Size.square(168)).shortestSide;
    final gap = so.backgroundColor ?? t.card;
    final l = MinimalLocalizations.of(context);
    final format = widget.format ?? (v) => minimalChartFigure(context, v);
    final palette = minimalChartPalette(t);
    final colours = [
      for (var i = 0; i < widget.slices.length; i++)
        widget.slices[i].color ?? palette[i % palette.length],
    ];
    final total = _total;
    final at = _at;
    String share(double v) =>
        total <= 0 ? '0%' : '${(v / total * 100).round()}%';
    final summary = [
      for (final s in widget.slices) '${s.label} ${format(s.value)}',
    ].join(', ');
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final Widget donut;
    if (widget.loading) {
      donut = Semantics(
        label: l.loading,
        child: MinimalSkeleton.circle(size: size),
      );
    } else if (total <= 0) {
      donut = SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _DonutPainter(
            values: const [],
            colours: const [],
            thickness: widget.thickness,
            // The empty ring is a placeholder's grey: by night the strong
            // hairline's, as the skeleton and a progress track take.
            track:
                so.sideColor ??
                (t.isLightAppearance ? t.border : t.borderStrong),
            gap: gap,
            at: null,
          ),
          child: Center(
            child: Text(
              widget.emptyLabel ?? l.noData,
              style: t.bodySmall.c(t.mutedForeground),
            ),
          ),
        ),
      );
    } else {
      // ui_core picks the slice (a pointer or a finger by angle on the
      // ring, the keys), says it and holds the focus; Minimal paints the
      // ring, its gaps and the words in the hole.
      final radius = size / 2;
      donut = SizedBox.square(
        dimension: size,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: _shown.onFocusChange,
          child: RawPieChart(
            onShowTable: () => setState(() => _open = true),
            semanticLabel:
                widget.semanticLabel ??
                widget.centerLabel ??
                [for (final s in widget.slices) s.label].join(', '),
            // Each part with its figure, as the legend prints them.
            semanticSummary: summary,
            slices: [
              for (final s in widget.slices)
                RawPieSlice(label: s.label, value: math.max(0.0, s.value)),
            ],
            holeRadius: math.max(0.0, radius - widget.thickness) / radius,
            formatValue: format,
            onActiveSliceChanged: _picked,
            builder: (context, pie) {
              final active = pie.active;
              final picked = active == null ? null : widget.slices[active];
              // While the keys' focus shows, the slice they are on (before
              // the first arrow, the first) is marked as picked and ringed
              // in the focus ring's ink; the ring keeps no frame of its own.
              final ring =
                  pie.states.contains(WidgetState.focused) && _shown.value;
              // A slice is picked by a tap, as a control is.
              return MouseRegion(
                child: CustomPaint(
                  size: pie.size,
                  painter: _DonutPainter(
                    values: [
                      for (final s in widget.slices) math.max(0.0, s.value),
                    ],
                    colours: colours,
                    thickness: widget.thickness,
                    track: so.sideColor ?? t.border,
                    gap: gap,
                    at: active ?? (ring ? 0 : null),
                    rtl: rtl,
                    focus: ring ? t.ring : null,
                    focusWidth: t.focusWidth,
                  ),
                  child: Center(
                    child: ExcludeSemantics(
                      child: _InHole(
                        radius: pie.holeRadius,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              picked == null
                                  ? widget.centerValue ?? format(total)
                                  : share(picked.value),
                              style: so.text(
                                t.figure,
                                so.foregroundColor ?? t.foreground,
                              ),
                            ),
                            if (picked != null || widget.centerLabel != null)
                              Text(
                                picked?.label ?? widget.centerLabel!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.caption.c(t.mutedForeground),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }
    final legend = widget.legend && total > 0 && !widget.loading
        ? (double room) => ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < widget.slices.length; i++)
                  Container(
                    constraints: const BoxConstraints(minHeight: 28),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: ShapeDecoration(
                            color: colours[i],
                            shape: const CircleBorder(),
                          ),
                        ),
                        const SizedBox.square(dimension: MinimalSpacing.s8),
                        // Words and figures by their capitals, so the dot
                        // stands on their middle at any text size.
                        Expanded(
                          child: minimalCapLabel(
                            Text(
                              widget.slices[i].label,
                              style:
                                  (i == at ? t.bodySmall.medium : t.bodySmall)
                                      .c(t.foreground),
                            ),
                          ),
                        ),
                        const SizedBox.square(dimension: MinimalSpacing.s16),
                        // The figures take what they need, up to half the row: past that, at large text, the share stands under its
                        // value and the name keeps the other half.
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: room / 2),
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            children: [
                              minimalCapLabel(
                                Text(
                                  format(widget.slices[i].value),
                                  style: t.countFigure.c(t.foreground),
                                ),
                              ),
                              SizedBox(
                                width: MediaQuery.textScalerOf(context)
                                    .scale(44),
                                child: minimalCapLabel(
                                  Text(
                                    share(widget.slices[i].value),
                                    textAlign: TextAlign.end,
                                    style: t.countFigure.c(t.mutedForeground),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          )
        : null;
    // A loading or empty ring is no stop: its words are its node. A live
    // one is ui_core's node, what a tap reaches being what a screen reader
    // outlines (the legend beside it is printed, its words in the
    // summary).
    final ringed = widget.loading || total <= 0
        ? Semantics(
            container: true,
            label: widget.semanticLabel,
            value: summary,
            child: donut,
          )
        : donut;
    final room = so.paddingIn(context);
    final chart = LayoutBuilder(
      builder: (context, box) {
        if (legend == null) return Center(child: ringed);
        final wide = box.maxWidth >= size + 200;
        // A legend no wider than it reads: as wide as its longest label
        // and its figures (at most [_legendWidth]), so each figure
        // stands just past the labels instead of out at the far edge.
        final held = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _legendWidth),
          child: IntrinsicWidth(
            child: legend(
              math.min(
                _legendWidth,
                wide ? box.maxWidth - size - MinimalSpacing.s24 : box.maxWidth,
              ),
            ),
          ),
        );
        return wide
            ? Row(
                children: [
                  ringed,
                  const SizedBox.square(dimension: MinimalSpacing.s24),
                  Flexible(child: held),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: ringed),
                  const SizedBox.square(dimension: MinimalSpacing.s16),
                  Center(child: held),
                ],
              );
      },
    );
    // The chart stays the column's first row whether its table shows or
    // not, so opening the table keeps the reading it was on.
    final body = RawChartBounds(
      minWidth: 120,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          chart,
          if (total > 0 && !widget.loading && (widget.showTableToggle || _open))
            minimalChartTable(
              context,
              open: _open,
              onChanged: (open) => setState(() => _open = open),
              table: RawChartTable.slices(
                slices: [
                  for (final s in widget.slices)
                    RawPieSlice(label: s.label, value: math.max(0.0, s.value)),
                ],
                formatValue: format,
                xHeader: widget.labelHeader ?? '',
                semanticLabel:
                    widget.semanticLabel ??
                    widget.centerLabel ??
                    [for (final s in widget.slices) s.label].join(', '),
                cellBuilder: minimalChartTableCell,
              ),
            ),
        ],
      ),
    );
    return room == null ? body : Padding(padding: room, child: body);
  }
}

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

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.values,
    required this.colours,
    required this.thickness,
    required this.track,
    required this.gap,
    required this.at,
    this.rtl = false,
    this.focus,
    this.focusWidth = 0,
  });

  /// The focus ring's ink while the keys are on the ring: the slice at
  /// [at] is ringed in it, [focusWidth] wide and 2 px out.
  final Color? focus;
  final double focusWidth;

  final List<double> values;
  final List<Color> colours;
  final double thickness;
  final Color track;
  final Color gap;
  final int? at;

  /// Counter-clockwise from twelve o'clock, as ui_core lays a pie out
  /// right to left.
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final sign = rtl ? -1.0 : 1.0;
    final rect = (Offset.zero & size).deflate(thickness / 2);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness;
    final total = values.fold(0.0, (s, v) => s + v);
    if (total <= 0) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, ring..color = track);
      return;
    }
    var start = -math.pi / 2;
    Path? outline;
    for (var i = 0; i < values.length; i++) {
      final sweep = sign * values[i] / total * 2 * math.pi;
      if (sweep == 0) continue;
      final faded = at != null && at != i;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        ring..color = colours[i].withValues(alpha: faded ? 0.3 : 1),
      );
      if (i == at && focus != null && focusWidth > 0) {
        final c = size.center(Offset.zero);
        final out = size.width / 2 + 2 + focusWidth / 2;
        final inner = math.max(
          0.0,
          size.width / 2 - thickness - 2 - focusWidth / 2,
        );
        outline = Path()
          ..arcTo(Rect.fromCircle(center: c, radius: out), start, sweep, true)
          ..arcTo(
            Rect.fromCircle(center: c, radius: inner),
            start + sweep,
            -sweep,
            false,
          )
          ..close();
      }
      start += sweep;
    }
    // A 2 px gap of the surface at each boundary.
    if (values.where((v) => v > 0).length > 1) {
      final r = size.width / 2;
      final c = size.center(Offset.zero);
      final cut = Paint()
        ..color = gap
        ..strokeWidth = 2;
      var a = -math.pi / 2;
      for (final v in values) {
        if (v <= 0) continue;
        final dir = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(c + dir * (r - thickness - 1), c + dir * (r + 1), cut);
        a += sign * v / total * 2 * math.pi;
      }
    }
    // The ring round the slice the keys are on, over the gaps.
    if (outline != null) {
      canvas.drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = focusWidth
          ..color = focus!,
      );
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.values != values ||
      old.at != at ||
      old.focus != focus ||
      old.focusWidth != focusWidth ||
      old.thickness != thickness ||
      old.track != track ||
      old.gap != gap ||
      old.rtl != rtl ||
      old.colours.length != colours.length;
}
