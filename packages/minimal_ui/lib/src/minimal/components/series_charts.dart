/// Line, area and pie charts.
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
import '../helpers/series_chart.dart';
import '../helpers/controls.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'feedback.dart';

/// A named series of values for a [MinimalLineChart] or a [MinimalAreaChart].
@immutable
class MinimalChartSeries {
  /// A series called [name], with a value for each label of the chart.
  const MinimalChartSeries(this.name, this.values, {this.color});

  /// Its name in the legend.
  final String name;

  /// Its values, one for each label.
  final List<double> values;

  /// Its colour; null uses the next of [minimalChartPalette].
  final Color? color;
}

/// A part of a [MinimalPieChart].
@immutable
class MinimalChartSlice {
  /// A slice labelled [label], worth [value].
  const MinimalChartSlice(this.label, this.value, {this.color});

  /// Its label in the legend.
  final String label;

  /// Its value.
  final double value;

  /// Its colour; null uses the next of [minimalChartPalette].
  final Color? color;
}

/// The colours that charts give their first [count] series, in order: three
/// greys, then green, amber and red, and then darker and lighter ones of the
/// same.
List<Color> minimalChartPalette(MinimalThemeData t, {int count = 6}) {
  final inks = [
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
  return [
    for (var i = 0; i < count; i++)
      RawPalette.seriesColor(inks, i, on: [t.card], ratio: 3),
  ];
}

/// A line chart, such as sign-ups per day. More than one series gets a legend.
///
/// Moving the mouse or a finger over it, or the arrow keys, shows the values of
/// one label.
///
/// ```dart
/// MinimalLineChart(series: [MinimalChartSeries('Signups', weekly)], labels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
/// ```
class MinimalLineChart extends StatelessWidget {
  /// A line for each of the [series].
  const MinimalLineChart({
    super.key,
    required this.series,
    this.labels,
    this.range,
    this.height,
    this.loading = false,
    this.emptyLabel,
    this.semanticLabel,
    this.format,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The series.
  final List<MinimalChartSeries> series;

  /// A short label for each value. When there is no room for all, some are left
  /// out.
  final List<String>? labels;

  /// Which part is in view, for a chart that people can zoom in; null always
  /// shows everything. Several charts can share one.
  ///
  /// Give people a [MinimalChartOverview] or buttons beside it: with one finger
  /// they can move the chart, but not get back to the whole.
  final RawChartRangeController? range;

  /// The height of the chart without its labels; null uses the style's size, or
  /// 180.
  final double? height;

  /// Its style, over [MinimalComponentThemes.lineChart]: `side` is the lines of
  /// the scale, `foregroundColor` and `textStyle` its texts, `backgroundColor`
  /// the inside of the picked points, the height that of the chart.
  ///
  /// Doesn't use `iconSize`, `depth`, `shadows`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  /// {@template minimal.loading}
  /// Whether the data is still loading: it shows a placeholder.
  /// {@endtemplate}
  final bool loading;

  /// Shown when there are no values; "No data" when null.
  final String? emptyLabel;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The text of a value; null writes it short, such as `1.2k`.
  final String Function(double value)? format;

  /// Whether a button under the chart shows its values as a table. A screen
  /// reader can always open it.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => MinimalSeriesChart(
    kind: MinimalSeriesKind.line,
    series: series,
    labels: labels,
    range: range,
    height: height,
    loading: loading,
    emptyLabel: emptyLabel,
    semanticLabel: semanticLabel,
    format: format,
    styles: [style, context.minimalTheme.components.lineChart],
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawChartRangeController>(
          'range',
          range,
          defaultValue: null,
        ),
      )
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

/// A [MinimalLineChart] with a light tint under each line, for an amount. Its
/// scale starts at zero.
///
/// ```dart
/// MinimalAreaChart(series: [MinimalChartSeries('Revenue', monthly)], labels: months, format: (v) => '\$${v.round()}')
/// ```
class MinimalAreaChart extends StatelessWidget {
  /// An area for each of the [series].
  const MinimalAreaChart({
    super.key,
    required this.series,
    this.labels,
    this.range,
    this.height,
    this.loading = false,
    this.emptyLabel,
    this.semanticLabel,
    this.format,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The series.
  final List<MinimalChartSeries> series;

  /// A short label for each value. When there is no room for all, some are left
  /// out.
  final List<String>? labels;

  /// Which part is in view, for a chart that people can zoom in; null always
  /// shows everything. Several charts can share one.
  ///
  /// Give people a [MinimalChartOverview] or buttons beside it: with one finger
  /// they can move the chart, but not get back to the whole.
  final RawChartRangeController? range;

  /// The height of the chart without its labels; null uses the style's size, or
  /// 180.
  final double? height;

  /// Its style, over [MinimalComponentThemes.areaChart], as
  /// [MinimalLineChart.style].
  ///
  /// Doesn't use `iconSize`, `depth`, `shadows`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  /// {@macro minimal.loading}
  final bool loading;

  /// Shown when there are no values; "No data" when null.
  final String? emptyLabel;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The text of a value; null writes it short, such as `1.2k`.
  final String Function(double value)? format;

  /// Whether a button under the chart shows its values as a table. A screen
  /// reader can always open it.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => MinimalSeriesChart(
    kind: MinimalSeriesKind.area,
    series: series,
    labels: labels,
    range: range,
    height: height,
    loading: loading,
    emptyLabel: emptyLabel,
    semanticLabel: semanticLabel,
    format: format,
    styles: [style, context.minimalTheme.components.areaChart],
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawChartRangeController>(
          'range',
          range,
          defaultValue: null,
        ),
      )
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

/// A pie chart as a ring, with the total in the middle and a legend beside it.
/// Keep it to six slices and put the rest in "Other".
///
/// Pressing a slice, moving the mouse over it or the arrow keys show its share.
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

  /// The slices.
  final List<MinimalChartSlice> slices;

  /// The label under the number in the middle, such as "Hours".
  final String? centerLabel;

  /// The number in the middle; null shows the total.
  final String? centerValue;

  /// The width and height of the ring; null uses the style's size, or 168.
  final double? size;

  /// The thickness of the ring.
  final double thickness;

  /// Whether it lists the slices beside the ring.
  final bool legend;

  /// {@macro minimal.loading}
  final bool loading;

  /// Shown when there are no values; "No data" when null.
  final String? emptyLabel;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The text of a value; null writes it short, such as `1.2k`.
  final String Function(double value)? format;

  /// Its style, over [MinimalComponentThemes.pieChart]: `backgroundColor` is
  /// the gaps between the slices, `sideColor` the ring when there are no values,
  /// `foregroundColor` and `textStyle` the number in the middle, the size that
  /// of the ring.
  ///
  /// Uses only these, `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final MinimalStyle? style;

  /// Whether a button under the chart shows its values as a table. A screen
  /// reader can always open it.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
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
  /// The picked part, for the legend.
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

  /// The most the legend's width can be.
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
    final gap = so.backgroundColor;
    final l = MinimalLocalizations.of(context);
    final format = widget.format ?? (v) => minimalChartFigure(context, v);
    final palette = minimalChartPalette(t, count: widget.slices.length);
    final colours = [
      for (final (i, s) in widget.slices.indexed) s.color ?? palette[i],
    ];
    final total = _total;
    final at = _at;
    String share(double v) =>
        RawWidgetsLocalizations.of(context)
            .formatPercent(total <= 0 ? 0 : v / total);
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
            // The empty ring is a placeholder's grey: in dark mode the strong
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

/// The text in the middle, made smaller when it doesn't fit.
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

  /// The colour of the focus ring around the slice at [at]; null for none.
  final Color? focus;
  final double focusWidth;

  final List<double> values;
  final List<Color> colours;
  final double thickness;
  final Color track;

  /// The gaps between the slices; null leaves them open.
  final Color? gap;

  final int? at;

  /// Whether the slices go counter-clockwise.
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
    // A 2 px gap at each boundary: from the middle of the ring's hole outward.
    final c = size.center(Offset.zero), r = size.width / 2;
    final gaps = <(Offset, Offset)>[];
    if (values.where((v) => v > 0).length > 1) {
      var a = -math.pi / 2;
      for (final v in values) {
        if (v <= 0) continue;
        final dir = Offset(math.cos(a), math.sin(a));
        gaps.add((c + dir * (r - thickness - 1), c + dir * (r + 1)));
        a += sign * v / total * 2 * math.pi;
      }
    }
    canvas.save();
    if (gap == null) {
      clipOut(canvas, (Offset.zero & size).inflate(1), [
        for (final (from, to) in gaps)
          if (Offset(from.dy - to.dy, to.dx - from.dx) / (to - from).distance
              case final side)
            Path()..addPolygon([
              from + side,
              to + side,
              to - side,
              from - side,
            ], true),
      ]);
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
        final out = size.width / 2 + 2 + focusWidth / 2;
        final inner = math.max(
          0.0,
          size.width / 2 - thickness - 2 - focusWidth / 2,
        );
        final rim = Rect.fromCircle(center: c, radius: out);
        final hole = Rect.fromCircle(center: c, radius: inner);
        // An arc of a whole turn, as one share alone has, would be empty.
        outline = sweep.abs() > 2 * math.pi - 1e-3
            ? (Path()
                ..addOval(rim)
                ..addOval(hole))
            : (Path()
                ..arcTo(rim, start, sweep, true)
                ..arcTo(hole, start + sweep, -sweep, false)
                ..close());
      }
      start += sweep;
    }
    canvas.restore();
    if (gap case final gap?) {
      final cut = Paint()
        ..color = gap
        ..strokeWidth = 2;
      for (final (from, to) in gaps) {
        canvas.drawLine(from, to, cut);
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
