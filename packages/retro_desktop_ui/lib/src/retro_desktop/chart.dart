import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';
import 'component_themes.dart';
import 'controls.dart' show RetroDesktopDisclosure;
import 'frames.dart' show RetroDesktopWell;
import 'parts/face.dart';
import 'localizations.dart';
import 'parts/layout.dart';
import 'behavior.dart' show RetroDesktopFocusRing;
import 'press.dart';
import 'tokens.dart';
import 'raised.dart' show RetroDesktopTooltipSurface;
import 'chart_table.dart' show retroDesktopChartTableCell;

/// A named series. Missing values leave a gap in a line and no bar.
@immutable
class RetroDesktopChartSeries {
  /// Creates a [RetroDesktopChartSeries].
  ///
  /// [values] is kept as given, not copied: it must not be changed afterwards.
  const RetroDesktopChartSeries(this.label, this.values);

  /// The visible or accessible name of this part.
  final String label;

  /// The values plotted in their supplied order. Not to be changed once given.
  final List<double?> values;
  @override
  bool operator ==(Object other) =>
      other is RetroDesktopChartSeries &&
      label == other.label &&
      listEquals(values, other.values);
  @override
  int get hashCode => Object.hash(label, Object.hashAll(values));
}

/// Straight pixel lines, hatched bars and areas, or a ringed donut; data marks
/// keep square ends, as plotted data does.
enum RetroDesktopChartType {
  /// Draws connected line series with gaps for missing values.
  line,

  /// Draws grouped bars with distinct hatch patterns.
  bar,

  /// Draws each series as a line over a hatched fill down to the baseline.
  area,

  /// Draws the first series' values as a ring, one segment per label.
  donut,
}

/// A data chart in a desktop plot well: its axes' readings, a legend, and one readable summary. Pointing at the plot
/// (or tapping it, or the arrow keys once it has focus) shows the reading at that place in a tooltip. With no values it
/// says so in the well; [loading] holds the well while data comes.
///
/// ```dart
/// const RetroDesktopChart(semanticLabel: 'Weekly activity', series: [RetroDesktopChartSeries('Visits', [12, 18, 9])], labels: ['Mon', 'Tue', 'Wed'])
/// ```
class RetroDesktopChart extends StatefulWidget {
  /// Creates a [RetroDesktopChart].
  ///
  /// [series] and [labels] are kept as given, not copied: they must not be
  /// changed afterwards (build a new list to change the data).
  const RetroDesktopChart({
    super.key,
    required this.semanticLabel,
    required this.series,
    this.labels = const [],
    this.kind = RetroDesktopChartType.line,
    this.height = 180,
    this.format,
    this.summary,
    this.bandLow,
    this.bandHigh,
    this.loading = false,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(height > 0),
       assert((bandLow == null) == (bandHigh == null));

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final RetroDesktopStyle? style;

  /// The visible or accessible name of this part.
  final String semanticLabel;

  /// The named data series shown on the plot.
  final List<RetroDesktopChartSeries> series;

  /// Labels corresponding to the supplied data positions (a donut's segments).
  final List<String> labels;

  /// The visual category used to draw this item.
  final RetroDesktopChartType kind;

  /// The height in logical pixels.
  final double height;

  /// Formats a value for display and accessibility.
  final String Function(double)? format;

  /// An optional accessible summary in place of the generated one.
  final String? summary;

  /// The lower edge of the optional reference band.
  final double? bandLow;

  /// The upper edge of the optional reference band.
  final double? bandHigh;

  /// Holds the well, quietly hatched, while the data is on its way.
  final bool loading;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  State<RetroDesktopChart> createState() => _ChartState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<RetroDesktopChartSeries>('series', series))
      ..add(IterableProperty<String>('labels', labels))
      ..add(
        EnumProperty<RetroDesktopChartType>(
          'kind',
          kind,
          defaultValue: RetroDesktopChartType.line,
        ),
      )
      ..add(DoubleProperty('height', height, defaultValue: 180))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format))
      ..add(StringProperty('summary', summary, defaultValue: null))
      ..add(DoubleProperty('bandLow', bandLow, defaultValue: null))
      ..add(DoubleProperty('bandHigh', bandHigh, defaultValue: null))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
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

class _ChartState extends State<RetroDesktopChart> {
  int get _count => widget.kind == RetroDesktopChartType.donut
      ? (widget.series.isEmpty ? 0 : widget.series.first.values.length)
      : widget.series.fold<int>(0, (n, s) => math.max(n, s.values.length));

  // The gutter is measured as the values are laid out: when a face arrives
  // (an Arabic or a CJK fallback on the web, fetched after the first frame)
  // its values relay out, so the gutter is measured again with them.
  @override
  Widget build(BuildContext context) {
    final chart = ListenableBuilder(
      listenable: PaintingBinding.instance.systemFonts,
      builder: (context, _) => _build(context),
    );
    final labels = widget.labels;
    String name(int i) => i < labels.length ? labels[i] : '${i + 1}';
    final donut = widget.kind == RetroDesktopChartType.donut;
    return RawChartBounds(
      plotHeight: widget.height,
      minWidth: 120,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The chart stays the column's first child, open or closed, so a
          // screen reader's "Show data table" keeps its place on it.
          Flexible(child: chart),
          if (widget.showTableToggle || _open) ...[
            const SizedBox(height: RetroDesktopSpacing.s8),
            RetroDesktopDisclosure(
              title: Text(
                RawWidgetsLocalizations.of(context).chartShowTableLabel,
              ),
              expanded: _open,
              onExpansionChanged: (open) => setState(() => _open = open),
              // The values in a well, as RetroDesktopTable sets its rows.
              child: RetroDesktopWell(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: donut
                      ? RawChartTable.slices(
                          slices: [
                            for (final (i, v)
                                in (widget.series.isEmpty
                                        ? const <double?>[]
                                        : widget.series.first.values)
                                    .indexed)
                              RawPieSlice(
                                label: name(i),
                                value: v != null && v.isFinite && v > 0 ? v : 0,
                              ),
                          ],
                          formatValue: widget.format,
                          xHeader: widget.labelHeader ?? '',
                          semanticLabel: widget.semanticLabel,
                          cellBuilder: retroDesktopChartTableCell,
                        )
                      : RawChartTable(
                          series: _data,
                          xAxis: RawChartXAxis.band,
                          categories: [
                            for (var i = 0; i < _count; i++) name(i),
                          ],
                          formatY: widget.format,
                          xHeader: widget.labelHeader ?? '',
                          semanticLabel: widget.semanticLabel,
                          cellBuilder: retroDesktopChartTableCell,
                        ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // The table's open; a screen reader's "Show data table" opens it.
  var _open = false;

  void _showTable() => setState(() => _open = true);

  List<RawChartSeries> get _data => [
    for (final s in widget.series)
      RawChartSeries(
        label: s.label,
        points: [
          for (final (i, v) in s.values.indexed)
            RawChartPoint(i.toDouble(), v != null && v.isFinite ? v : null),
        ],
      ),
  ];

  Widget _build(BuildContext context) {
    final kind = widget.kind;
    final series = widget.series;
    final labels = widget.labels;
    final style = widget.style;
    final theme = RetroDesktopTheme.of(context);
    final words = RetroDesktopLocalizations.of(context);
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, theme.chartTheme], get, const {});
    final note = theme.textTheme.note
        .merge(slot((s) => s.textStyle))
        .copyWith(color: slot((s) => s.foregroundColor));
    // The scale stands half a value's line inside the plate at its top and
    // foot: each value then sits level with its gridline (held inside the
    // gutter, the end ones stood 8 px off theirs), and a point on the top line
    // keeps its whole dot (the area's May was cut in half by the frame).
    final pad =
        (MediaQuery.textScalerOf(context).scale(note.fontSize ?? 12) *
                (note.height ?? 1.3) /
                2)
            .ceilToDouble();
    final plotColors = theme.colors.copyWith(
      paper: slot((s) => s.backgroundColor),
      control: slot((s) => s.side)?.color ?? slot((s) => s.sideColor),
      tones: slot((s) => s.foregroundColor) == null
          ? null
          : [slot((s) => s.foregroundColor)!],
    );
    final plotInks = slot((s) => s.foregroundColor) == null
        ? plotColors.chartTones
        : [slot((s) => s.foregroundColor)!];
    final donut = kind == RetroDesktopChartType.donut;
    final values = [
      for (final s in donut ? series.take(1) : series)
        for (final v in s.values)
          if (v != null && v.isFinite && (!donut || v > 0)) v,
    ];
    final empty = values.isEmpty;
    var low = values.isEmpty ? 0.0 : values.reduce(math.min);
    var high = values.isEmpty ? 1.0 : values.reduce(math.max);
    if (kind != RetroDesktopChartType.line) {
      low = math.min(low, 0);
      high = math.max(high, 0);
    }
    if (widget.bandLow?.isFinite ?? false) low = math.min(low, widget.bandLow!);
    if (widget.bandHigh?.isFinite ?? false) {
      high = math.max(high, widget.bandHigh!);
    }
    if (low == high && low == 0) {
      // Every value at zero stands on 0 to 1: no negative half under data that has none.
      high = 1;
    } else if (low == high) {
      low -= 1;
      high += 1;
    }
    // The scale widens to the round values that hold the data, and every
    // gridline stands on one and is named in the gutter.
    final ticks = _roundTicks(RawWidgetsLocalizations.of(context), low, high);
    low = ticks.first;
    high = ticks.last;
    String fmt(double value) =>
        widget.format?.call(value) ?? words.formatNumber(value);
    String reading(int i) {
      if (donut) {
        final v = series.first.values[i];
        final name = i < labels.length ? labels[i] : '${i + 1}';
        return '$name: ${v == null ? '–' : fmt(v)}';
      }
      final head = i < labels.length ? labels[i] : null;
      final parts = [
        for (final s in series)
          if (i < s.values.length && s.values[i] != null)
            '${s.label} ${fmt(s.values[i]!)}',
      ];
      return [?head, parts.join(', ')].join(' · ');
    }

    final read = widget.loading
        ? RawWidgetsLocalizations.of(context).loadingLabel
        : empty
        ? words.noData
        : widget.summary ??
              (donut
                  ? [for (var i = 0; i < _count; i++) reading(i)].join('; ')
                  : [
                      for (final s in series)
                        '${s.label}: ${[for (final v in s.values)
                          if (v != null && v.isFinite) fmt(v)].join(', ')}',
                    ].join('; '));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final quiet = widget.loading || empty;

    // The plate of paper and what is drawn on it, the reading [at] marked and
    // read in a tooltip over the plot.
    // While the keys' focus shows, [focusAt] is the reading they are on (the
    // picked one, or before the first arrow the first): marked as picked and
    // ringed in the look's own focus (Platinum's ring, Chisel's dots).
    Widget plate(int? at, {RawPieChartDetails? pie, int? focusAt}) => Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: retroDesktopSurface(
            states: const {},
            component: theme.chartTheme.over(
              RetroDesktopStyle(
                backgroundColor: WidgetStatePropertyAll(theme.colors.paper),
              ),
            ),
            style: style,
            scale: RetroDesktopSurfaceScale.surface,
            padding: EdgeInsets.zero,
            child: quiet
                ? CustomPaint(
                    painter: _QuietPainter(
                      colors: plotColors,
                      hatch: widget.loading,
                    ),
                    // The words on a plate of paper: the hatch never runs through them.
                    child: Center(
                      child: ColoredBox(
                        color: plotColors.paper,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          child: Text(
                            read,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.meta,
                          ),
                        ),
                      ),
                    ),
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: pie != null
                            ? _DonutPainter(
                                pie: pie,
                                inks: plotInks,
                                colors: plotColors,
                                rtl: rtl,
                                focus: focusAt == null ? null : theme.focus,
                              )
                            : _ChartPainter(
                                series: series,
                                kind: kind,
                                low: low,
                                high: high,
                                bandLow: widget.bandLow,
                                bandHigh: widget.bandHigh,
                                ticks: ticks,
                                colors: plotColors,
                                inks: plotInks,
                                guideWidth: theme.strokes.hairline,
                                seriesWidth: theme.strokes.heavy,
                                rtl: rtl,
                                at: at ?? focusAt,
                                pad: pad,
                              ),
                      ),
                      if (pie == null && focusAt != null && _count > 0)
                        LayoutBuilder(
                          builder: (context, box) {
                            // The reading's band, as the painter lays it out.
                            final bounds = (Offset.zero & box.biggest).deflate(
                              1,
                            );
                            final slot = bounds.width / _count;
                            final share = (focusAt + .5) / _count;
                            final centre = Offset(
                              bounds.left +
                                  (rtl ? 1 - share : share) * bounds.width,
                              bounds.center.dy,
                            );
                            return Stack(
                              children: [
                                Positioned.fromRect(
                                  rect: Rect.fromCenter(
                                    center: centre,
                                    width: slot,
                                    height: bounds.height,
                                  ).deflate(1),
                                  child: IgnorePointer(
                                    child: RetroDesktopHighlight(
                                      shape: theme.shapes.small,
                                      focused: true,
                                      inside: true,
                                      child: const SizedBox.expand(),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                    ],
                  ),
          ),
        ),
        if (at != null)
          PositionedDirectional(
            top: 6,
            start: 0,
            end: 0,
            child: Align(
              alignment: AlignmentDirectional(
                donut || _count < 2
                    ? 0
                    : (kind == RetroDesktopChartType.bar
                                  ? (at + .5) / _count
                                  : at / (_count - 1)) *
                              2 -
                          1,
                -1,
              ),
              child: IgnorePointer(
                child: RetroDesktopTooltipSurface(message: reading(at)),
              ),
            ),
          ),
      ],
    );

    // ui_core's chart picks the reading: a pointer over a value's band (or a
    // donut's segment), a finger's scrub, a tap, or the arrow keys once it has
    // focus; a screen reader hears the name, the summary and each reading. Its
    // focus shows only after a key, on the reading the keys are on.
    final Widget plot;
    if (quiet) {
      plot = RetroDesktopHighlight(
        shape: theme.shapes.medium,
        focused: false,
        child: plate(null),
      );
    } else if (donut) {
      plot = RawPieChart(
        onShowTable: _showTable,
        semanticLabel: widget.semanticLabel,
        semanticSummary: widget.summary,
        slices: [
          for (final (i, v) in series.first.values.indexed)
            RawPieSlice(
              label: i < labels.length ? labels[i] : '${i + 1}',
              value: v != null && v.isFinite && v > 0 ? v : 0,
            ),
        ],
        // The ring stands 8 inside the plate; its hole is .58 of it.
        padding: const EdgeInsets.all(8),
        holeRadius: .58,
        formatValue: widget.format,
        builder: (context, pie) => plate(
          pie.active,
          pie: pie,
          focusAt: pie.states.contains(WidgetState.focused)
              ? pie.active ?? 0
              : null,
        ),
      );
    } else {
      plot = RawChart(
        onShowTable: _showTable,
        semanticLabel: widget.semanticLabel,
        semanticSummary: widget.summary,
        series: _data,
        // Every kind stands each value in the middle of its band (as the
        // painter draws it), so a band picks it.
        xAxis: RawChartXAxis.band,
        categories: [
          for (var i = 0; i < _count; i++)
            i < labels.length ? labels[i] : '${i + 1}',
        ],
        // Its scale is the picking's and the speech's only (the plate draws
        // its own); from zero, an all-zero line names no value below it.
        yIncludesZero: true,
        formatY: widget.format,
        builder: (context, chart) => plate(
          chart.active?.index,
          focusAt: chart.states.contains(WidgetState.focused)
              ? chart.active?.index ?? 0
              : null,
        ),
      );
    }
    final legend = Wrap(
      spacing: RetroDesktopSpacing.s14,
      runSpacing: RetroDesktopSpacing.s6,
      children: [
        for (final (index, name)
            in (donut
                    ? [
                        for (var i = 0; i < _count; i++)
                          i < labels.length ? labels[i] : '${i + 1}',
                      ]
                    : [for (final s in series) s.label])
                .indexed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The swatch grows with the name beside it.
              retroDesktopOwnSize(
                width: MediaQuery.textScalerOf(context).scale(24),
                height: MediaQuery.textScalerOf(context).scale(14),
                child: CustomPaint(
                  painter: _LegendPainter(
                    index: index,
                    kind: kind,
                    ink: plotInks[index % plotInks.length],
                    paper: plotColors.paper,
                  ),
                ),
              ),
              const SizedBox(width: RetroDesktopSpacing.s6),
              Flexible(child: Text(name, style: note)),
            ],
          ),
      ],
    );
    // The gutter is as wide as its widest value as the reader's locale lays it out (its words, digits and faces), so
    // that value starts on the chart's start edge, the keyline the words and buttons above and below it stand on (a
    // 60 px floor left "4h" 44 px in). It grows with the reader's text up
    // to 72 scaled (room for "2 h 20 min"); a value longer than that still ends in an ellipsis rather than push the
    // plot out.
    final most = MediaQuery.textScalerOf(context).scale(72);
    var gutter = 0.0;
    for (final v in ticks) {
      final tp = TextPainter(
        text: TextSpan(text: fmt(v), style: note),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      )..layout();
      gutter = math.max(gutter, tp.width.ceilToDouble() + 1);
      tp.dispose();
    }
    gutter = math.min(gutter, math.max(72.0, most));
    Widget bodyIn(double gutter) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SizedBox(
            height: widget.height,
            child: donut
                ? Center(child: AspectRatio(aspectRatio: 1, child: plot))
                // With nothing to scale, no gutter: the plate takes the column.
                : empty || widget.loading
                ? plot
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: gutter,
                        child: LayoutBuilder(
                          builder: (context, box) {
                            // Each value level with its gridline (the
                            // plot's lines run 1 px inside its box), the
                            // end ones held inside the gutter; a value whose
                            // words would meet those of the one below it is
                            // left unnamed, counted from the foot, so large
                            // text never stacks two values on each other.
                            final line =
                                MediaQuery.textScalerOf(context)
                                    .scale(note.fontSize ?? 12) *
                                (note.height ?? 1.3);
                            final inset = math.min(
                              pad,
                              math.max(0.0, box.maxHeight - 2) / 4,
                            );
                            final span = math.max(
                              0.0,
                              box.maxHeight - 2 - 2 * inset,
                            );
                            // How far down the plot a value stands, as
                            // the painter reckons it (a range too wide
                            // to subtract is taken by its magnitude).
                            final range = high - low;
                            final magnitude = math.max(low.abs(), high.abs());
                            double down(double v) => range.isFinite
                                ? (high - v) / range
                                : (high / magnitude - v / magnitude) /
                                      (high / magnitude - low / magnitude);
                            final room = math.max(0.0, box.maxHeight - line);
                            double top(double v) =>
                                (1 + inset + span * down(v) - line / 2).clamp(
                                  0.0,
                                  room,
                                );
                            // One stride from the foot (every value, every
                            // second, every third…): the first whose names
                            // all stand clear of each other, so the named
                            // values keep an even step.
                            var named = <double, double>{};
                            for (
                              var every = 1;
                              every <= ticks.length;
                              every++
                            ) {
                              final pick = <double, double>{};
                              var clear = true;
                              var limit = double.infinity;
                              for (var i = 0; i < ticks.length; i += every) {
                                final at = top(ticks[i]);
                                if (at + line > limit) {
                                  clear = false;
                                  break;
                                }
                                pick[ticks[i]] = at;
                                limit = at - 2;
                              }
                              named = pick;
                              if (clear) break;
                            }
                            return Stack(
                              children: [
                                for (final MapEntry(key: v, value: top)
                                    in named.entries)
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: top,
                                    child: Text(
                                      fmt(v),
                                      style: note,
                                      textAlign: TextAlign.end,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: RetroDesktopSpacing.s8),
                      Expanded(child: plot),
                    ],
                  ),
          ),
        ),
        if (labels.isNotEmpty && !donut && !empty && !widget.loading)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: gutter + 8,
              top: RetroDesktopSpacing.s4,
            ),
            // Each name whole, on one line under its column; where they would meet, every second (or third…)
            // one is named, so no word breaks inside itself.
            child: LayoutBuilder(
              builder: (context, box) {
                final painters = [
                  for (final text in labels)
                    TextPainter(
                      text: TextSpan(text: text, style: note),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      locale: Localizations.maybeLocaleOf(context),
                      maxLines: 1,
                    )..layout(),
                ];
                final widths = [
                  for (final p in painters) p.width.ceilToDouble(),
                ];
                final tall = painters.fold(
                  0.0,
                  (h, p) => math.max(h, p.height.ceilToDouble()),
                );
                for (final p in painters) {
                  p.dispose();
                }
                final column = box.maxWidth / labels.length;
                // Centred on its column, held off the plot's far end (it may reach into the gutter).
                double start(int i) => math.max(
                  -60,
                  math.min(
                    (i + .5) * column - widths[i] / 2,
                    box.maxWidth - widths[i],
                  ),
                );
                bool clear(int every) {
                  for (var i = every; i < labels.length; i += every) {
                    final before = i - every;
                    if (start(before) + widths[before] + 6 > start(i)) {
                      return false;
                    }
                  }
                  return true;
                }

                var every = 1;
                while (!clear(every)) {
                  every++;
                }
                return SizedBox(
                  height: tall,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var i = 0; i < labels.length; i += every)
                        PositionedDirectional(
                          top: 0,
                          width: widths[i],
                          start: start(i),
                          child: Text(
                            labels[i],
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            style: note,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        if (!empty && !widget.loading) ...[
          const SizedBox(height: RetroDesktopSpacing.s8),
          ExcludeSemantics(child: legend),
        ],
      ],
    );
    // The values take no more than half the chart from its plot; a ring has
    // none beside it.
    final body = donut
        ? bodyIn(0)
        : LayoutBuilder(
            builder: (context, box) =>
                bodyIn(math.min(gutter, box.maxWidth / 2)),
          );
    // Quiet, the chart says its state alone; with data, the plot's own node
    // says it (the scale, the names and the legend are drawn words only).
    if (quiet) {
      return Semantics(
        container: true,
        label: widget.semanticLabel,
        value: read,
        excludeSemantics: true,
        child: body,
      );
    }
    return body;
  }
}

/// A small line of recent values with no axes, for a row or a figure: the
/// last value marked in the highlight, as the reading now.
///
/// ```dart
/// RetroDesktopSparkline(semanticLabel: 'Visits this week', values: const [3, 5, 4, 8, 6, 9, 7])
/// ```
class RetroDesktopSparkline extends StatelessWidget {
  /// Creates a [RetroDesktopSparkline].
  const RetroDesktopSparkline({
    super.key,
    this.style,
    required this.semanticLabel,
    required this.values,
    this.width = 96,
    this.height = 24,
    this.format,
  });

  /// The line's accessible name.
  final String semanticLabel;

  /// The values, oldest first; null leaves a gap.
  final List<double?> values;

  /// The width in logical pixels.
  final double width;

  /// The height in logical pixels.
  final double height;

  /// Formats a value for the accessible reading.
  final String Function(double)? format;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).chartTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final words = RetroDesktopLocalizations.of(context);
    final shown = [
      for (final v in values)
        if (v != null && v.isFinite) format?.call(v) ?? words.formatNumber(v),
    ];
    return Semantics(
      label: semanticLabel,
      value: shown.isEmpty ? words.noData : shown.join(', '),
      excludeSemantics: true,
      child: retroDesktopOwnSize(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _SparkPainter(
            values: values,
            ink: t.colors.textSecondary,
            now: t.colors.highlight,
            width: t.strokes.regular,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<double?>('values', values))
      ..add(DoubleProperty('width', width, defaultValue: 96))
      ..add(DoubleProperty('height', height, defaultValue: 24))
      ..add(ObjectFlagProperty<String Function(double)>.has('format', format));
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({
    required this.values,
    required this.ink,
    required this.now,
    required this.width,
    required this.rtl,
  });
  final List<double?> values;
  final Color ink, now;
  final double width;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size size) {
    final finite = [
      for (final v in values)
        if (v != null && v.isFinite) v,
    ];
    if (finite.isEmpty || size.isEmpty) return;
    var low = finite.reduce(math.min), high = finite.reduce(math.max);
    if (low == high) {
      low -= 1;
      high += 1;
    }
    final box = (Offset.zero & size).deflate(3);
    Offset at(int i, double v) {
      final share = values.length < 2 ? .5 : i / (values.length - 1);
      return Offset(
        box.left + (rtl ? 1 - share : share) * box.width,
        box.bottom - (v - low) / (high - low) * box.height,
      );
    }

    final path = Path();
    var linked = false;
    Offset? last;
    for (final (i, v) in values.indexed) {
      if (v == null || !v.isFinite) {
        linked = false;
        continue;
      }
      final p = at(i, v);
      linked ? path.lineTo(p.dx, p.dy) : path.moveTo(p.dx, p.dy);
      linked = true;
      last = p;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
    if (last != null) {
      canvas.drawRect(
        Rect.fromCenter(center: last, width: 5, height: 5),
        Paint()..color = now,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(values, old.values) ||
      ink != old.ink ||
      now != old.now ||
      width != old.width ||
      rtl != old.rtl;
}

// An empty or loading well: the guides alone, hatched while loading.
class _QuietPainter extends CustomPainter {
  const _QuietPainter({required this.colors, required this.hatch});
  final RetroDesktopColors colors;
  final bool hatch;
  @override
  void paint(Canvas canvas, Size size) {
    // Empty, the plate stays blank: gridlines with no scale named nothing and ran through the words. Loading, it is
    // hatched.
    final bounds = (Offset.zero & size).deflate(1);
    if (bounds.isEmpty || !hatch) return;
    canvas.save();
    canvas.clipRect(bounds);
    final line = Paint()
      ..color = colors.divider
      ..strokeWidth = 1;
    for (double x = -bounds.height; x < bounds.width; x += 8) {
      canvas.drawLine(
        Offset(bounds.left + x, bounds.bottom),
        Offset(bounds.left + x + bounds.height, bounds.top),
        line,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_QuietPainter old) =>
      colors != old.colors || hatch != old.hatch;
}

// A ring in segments, one per value, each in its tone and hatch; the one read
// stands out a little from the ring.
class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.pie,
    required this.inks,
    required this.colors,
    required this.rtl,
    this.focus,
  });

  // The look's focus ring while the keys are on the ring: the segment they
  // are on (before the first arrow, the first) stands out and is ringed.
  final RetroDesktopFocusRing? focus;

  /// The ring as ui_core lays it out: each segment's angles, the picked one.
  final RawPieChartDetails pie;
  final List<Color> inks;
  final RetroDesktopColors colors;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || pie.radius <= 0) return;
    final centre = pie.centre;
    final outer = pie.radius, inner = pie.holeRadius;
    final edge = Paint()
      ..color = colors.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final lit =
        pie.active ?? (focus != null && pie.slices.isNotEmpty ? 0 : null);
    Path? ringed;
    for (final (i, s) in pie.slices.indexed) {
      if (s.sweepAngle.abs() < 1e-3) continue;
      final grow = i == lit ? 4.0 : 0.0;
      final path = Path()
        ..arcTo(
          Rect.fromCircle(center: centre, radius: outer + grow),
          s.startAngle,
          s.sweepAngle,
          true,
        )
        ..arcTo(
          Rect.fromCircle(center: centre, radius: inner),
          s.startAngle + s.sweepAngle,
          -s.sweepAngle,
          false,
        )
        ..close();
      canvas.save();
      canvas.clipPath(path);
      _paintBar(
        canvas,
        Rect.fromCircle(center: centre, radius: outer + grow),
        inks[i % inks.length],
        colors.paper,
        i,
      );
      canvas.restore();
      // Each segment drawn round in a 1 px line: the lines part neighbours
      // without colour, as the system's own pie charts did.
      canvas.drawPath(path, edge);
      if (i == lit) ringed = path;
    }
    final ring = focus;
    if (ring != null && ringed != null && ring.width > 0) {
      final pen = Paint()
        ..color = ring.color ?? colors.text
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring.width;
      if (!ring.dotted) {
        canvas.drawPath(ringed, pen);
      } else {
        // Chisel's dots: a pixel on, a pixel off, round the segment.
        for (final m in ringed.computeMetrics()) {
          for (var d = 0.0; d < m.length; d += 2) {
            canvas.drawPath(m.extractPath(d, math.min(d + 1, m.length)), pen);
          }
        }
      }
    }
    // The ring's bevel: its outer rim lit at the top start, shaded at the
    // bottom end (the light mirrored right to left).
    final rim = Rect.fromCircle(center: centre, radius: outer + 2);
    final light = rtl ? -math.pi / 4 : -3 * math.pi / 4;
    canvas
      ..drawArc(
        rim,
        light - math.pi / 2,
        math.pi,
        false,
        Paint()
          ..color = colors.bevelLight
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..drawArc(
        rim,
        light + math.pi / 2,
        math.pi,
        false,
        Paint()
          ..color = colors.bevelDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      pie != old.pie ||
      !listEquals(inks, old.inks) ||
      colors != old.colors ||
      rtl != old.rtl ||
      focus != old.focus;
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.series,
    required this.kind,
    required this.low,
    required this.high,
    required this.colors,
    required this.inks,
    required this.rtl,
    required this.guideWidth,
    required this.seriesWidth,
    required this.ticks,
    this.bandLow,
    this.bandHigh,
    this.at,
    this.pad = 0,
  });
  // The position read in the tooltip, marked by a rule down the plot.
  final int? at;
  // How far inside the plate the scale's ends stand (a quarter of it at most).
  final double pad;
  // The round values the gridlines stand on, the first and last the scale's ends.
  final List<double> ticks;
  final List<RetroDesktopChartSeries> series;
  final RetroDesktopChartType kind;
  final double low, high;
  final double? bandLow, bandHigh;
  final RetroDesktopColors colors;
  final List<Color> inks;
  final bool rtl;
  final double guideWidth, seriesWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = (Offset.zero & size).deflate(1);
    if (bounds.isEmpty) return;
    canvas.drawRect(bounds, Paint()..color = colors.paper);
    // Finite observations can still overflow when their range is subtracted.
    // A constant huge value may also be unchanged by the one-unit range padding.
    final range = high - low;
    final magnitude = math.max(low.abs(), high.abs());
    final inset = math.min(pad, bounds.height / 4);
    final scale = Rect.fromLTRB(
      bounds.left,
      bounds.top + inset,
      bounds.right,
      bounds.bottom - inset,
    );
    double y(double value) {
      final share = high == low
          ? .5
          : range.isFinite
          ? (value - low) / range
          : (value / magnitude - low / magnitude) /
                (high / magnitude - low / magnitude);
      return scale.bottom - share.clamp(0, 1) * scale.height;
    }

    final count = series.fold<int>(0, (n, s) => math.max(n, s.values.length));
    // Every kind stands each value in the middle of its band, under its label: a line's ends then sit inside the
    // frame, not half cut by it.
    double x(int index) {
      final share = (index + .5) / math.max(1, count);
      return bounds.left + (rtl ? 1 - share : share) * bounds.width;
    }

    if (bandLow != null &&
        bandHigh != null &&
        bandLow!.isFinite &&
        bandHigh!.isFinite) {
      canvas.drawRect(
        Rect.fromLTRB(bounds.left, y(bandHigh!), bounds.right, y(bandLow!)),
        Paint()..color = colors.highlightContainer,
      );
    }
    // The picked bars' column washed in the highlight's tint, under the
    // gridlines; a line's reading, a rule down the plot.
    if (at case final int read
        when read < count && kind == RetroDesktopChartType.bar) {
      final slot = bounds.width / math.max(1, count);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x(read), bounds.center.dy),
          width: slot,
          height: bounds.height,
        ),
        Paint()..color = colors.highlightContainer,
      );
    }
    // The gridlines dotted, a pixel on and one off, as the system drew its
    // guides.
    final guide = Paint()
      ..color = colors.divider
      ..strokeWidth = guideWidth;
    for (final tick in ticks) {
      final at = y(tick).roundToDouble() + .5;
      for (var dx = bounds.left; dx < bounds.right; dx += 2) {
        canvas.drawLine(
          Offset(dx, at),
          Offset(math.min(dx + 1, bounds.right), at),
          guide,
        );
      }
    }
    if (at case final int read
        when read < count && kind != RetroDesktopChartType.bar) {
      canvas.drawLine(
        Offset(x(read), bounds.top),
        Offset(x(read), bounds.bottom),
        Paint()
          ..color = colors.textTertiary
          ..strokeWidth = guideWidth,
      );
    }
    canvas.save();
    canvas.clipRect(bounds);
    final base = y(math.max(low, math.min(0, high)));
    // Areas first, then every line, then every point: an area is a plate of
    // its own (opaque, the guides stop under it, no glass) and stands under
    // the other series' lines and points.
    final lines = <(Path, Paint, int)>[];
    final points = <(Rect, Color)>[];
    for (final (index, s) in series.indexed) {
      final ink = inks[index % inks.length];
      final stroke = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = seriesWidth;
      final path = Path();
      final fill = Path();
      var linked = false;
      Offset? last;
      void closeFill() {
        if (last != null) {
          fill
            ..lineTo(last.dx, base)
            ..close();
        }
      }

      for (final (i, value) in s.values.indexed) {
        if (value == null || !value.isFinite) {
          if (linked) closeFill();
          linked = false;
          continue;
        }
        if (kind != RetroDesktopChartType.bar) {
          final point = Offset(x(i), y(value));
          if (linked) {
            path.lineTo(point.dx, point.dy);
            fill.lineTo(point.dx, point.dy);
          } else {
            path.moveTo(point.dx, point.dy);
            fill
              ..moveTo(point.dx, base)
              ..lineTo(point.dx, point.dy);
          }
          linked = true;
          last = point;
          points.add((
            Rect.fromCenter(center: point, width: 4, height: 4),
            ink,
          ));
        } else {
          final slot = bounds.width / math.max(1, count);
          final barWidth = slot * .75 / math.max(1, series.length);
          // A day's bars in the legend's order, which reads from the right
          // in right to left (the days turned and their bars did not).
          final place = rtl ? series.length - 1 - index : index;
          final left = x(i) - slot * .375 + place * barWidth;
          var bar = Rect.fromLTRB(
            left,
            math.min(y(0), y(value)),
            left + barWidth * .85,
            math.max(y(0), y(value)),
          ).snap();
          // A zero still stands: a raised stub a pixel and its bevel tall.
          if (bar.height < 3) {
            bar = Rect.fromLTRB(bar.left, base - 3, bar.right, base);
          }
          _paintBar(canvas, bar, ink, colors.paper, index);
          _bevel(canvas, bar, colors, rtl: rtl);
          if (i == at) {
            canvas.drawRect(
              bar.inflate(.5),
              Paint()
                ..color = colors.outline
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1,
            );
          }
        }
      }
      if (kind == RetroDesktopChartType.area) {
        if (linked) closeFill();
        canvas.drawPath(fill, Paint()..color = _areaInk(ink, colors.paper));
      }
      if (kind != RetroDesktopChartType.bar) lines.add((path, stroke, index));
    }
    for (final (path, stroke, index) in lines) {
      _paintLine(canvas, path, stroke, index);
    }
    for (final (rect, ink) in points) {
      canvas.drawRect(rect, Paint()..color = ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      pad != old.pad ||
      guideWidth != old.guideWidth ||
      seriesWidth != old.seriesWidth ||
      !listEquals(series, old.series) ||
      !listEquals(inks, old.inks) ||
      !listEquals(ticks, old.ticks) ||
      kind != old.kind ||
      low != old.low ||
      high != old.high ||
      bandLow != old.bandLow ||
      bandHigh != old.bandHigh ||
      colors != old.colors ||
      at != old.at ||
      rtl != old.rtl;
}

/// Round gridline values holding [low] to [high], on ui_core's scale ([RawLinearScale.nice]): a step of 1, 2 or 5
/// times a power of ten, about four steps to a chart, from the last round value at or under [low] to the first at or
/// over [high]. A range too wide to subtract keeps its two ends.
List<double> _roundTicks(
  RawWidgetsLocalizations words,
  double low,
  double high,
) {
  final range = high - low;
  if (!range.isFinite || range <= 0) return [low, high];
  final scale = RawLinearScale.nice(
    min: low,
    max: high,
    start: 0,
    end: 1,
    tickCount: 4,
  );
  final ticks = [for (final t in scale.ticks(words, count: 4)) t.value];
  return ticks.length < 2 || ticks.length > 13 ? [low, high] : ticks;
}

void _paintLine(Canvas canvas, Path path, Paint stroke, int index) {
  final pattern = const <List<double>>[
    [],
    [7, 4],
    [2, 3],
    [8, 3, 2, 3],
    [12, 5],
  ][index % 5];
  if (pattern.isEmpty) {
    canvas.drawPath(path, stroke);
    return;
  }
  for (final metric in path.computeMetrics()) {
    var at = 0.0, part = 0;
    while (at < metric.length) {
      final end = math.min(at + pattern[part % pattern.length], metric.length);
      if (part.isEven) canvas.drawPath(metric.extractPath(at, end), stroke);
      at = end;
      part++;
    }
  }
}

extension on Rect {
  // On whole pixels, so a bar's 1 px bevel stays crisp.
  Rect snap() => Rect.fromLTRB(
    left.roundToDouble(),
    top.roundToDouble(),
    right.roundToDouble(),
    bottom.roundToDouble(),
  );
}

/// A raised block's 1 px bevel: lit along its top and start edges, shaded
/// along its bottom and end (the light mirrored right to left).
void _bevel(Canvas canvas, Rect r, RetroDesktopColors c, {required bool rtl}) {
  if (r.width < 3 || r.height < 3) return;
  final lit = Paint()..color = c.bevelLight;
  final shade = Paint()..color = c.bevelDark;
  final start = rtl ? r.right - 1 : r.left;
  final end = rtl ? r.left : r.right - 1;
  canvas
    ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, 1), lit)
    ..drawRect(Rect.fromLTWH(start, r.top, 1, r.height), lit)
    ..drawRect(Rect.fromLTWH(r.left, r.bottom - 1, r.width, 1), shade)
    ..drawRect(Rect.fromLTWH(end, r.top + 1, 1, r.height - 1), shade);
}

void _paintBar(Canvas canvas, Rect bar, Color ink, Color paper, int index) {
  canvas.drawRect(bar, Paint()..color = ink);
  canvas.save();
  canvas.clipRect(bar);
  final stroke = Paint()
    ..color = paper
    ..strokeWidth = 1;
  switch (index % 5) {
    case 0:
      // Solid is the first series; its legend carries the same solid swatch.
      break;
    case 1:
      for (double x = -bar.height; x < bar.width; x += 6) {
        canvas.drawLine(
          Offset(bar.left + x, bar.bottom),
          Offset(bar.left + x + bar.height, bar.top),
          stroke,
        );
      }
    case 2:
      for (double x = 0; x < bar.width + bar.height; x += 6) {
        canvas.drawLine(
          Offset(bar.left + x, bar.bottom),
          Offset(bar.left + x - bar.height, bar.top),
          stroke,
        );
      }
    case 3:
      for (double x = bar.left + 3; x < bar.right; x += 6) {
        canvas.drawLine(Offset(x, bar.top), Offset(x, bar.bottom), stroke);
      }
    case 4:
      for (double y = bar.top + 3; y < bar.bottom; y += 6) {
        canvas.drawLine(Offset(bar.left, y), Offset(bar.right, y), stroke);
      }
  }
  canvas.restore();
}

// An area's ink: its line's, mixed into the paper and opaque. A fifth of the
// way by day; a third at night, where a fifth of a light ink on dark paper
// all but vanishes.
Color _areaInk(Color ink, Color paper) => Color.alphaBlend(
  ink.withValues(alpha: paper.computeLuminance() < .5 ? .34 : .2),
  paper,
);

class _LegendPainter extends CustomPainter {
  const _LegendPainter({
    required this.index,
    required this.kind,
    required this.ink,
    required this.paper,
  });
  final int index;
  final RetroDesktopChartType kind;
  final Color ink, paper;
  @override
  void paint(Canvas canvas, Size size) {
    if (kind == RetroDesktopChartType.bar ||
        kind == RetroDesktopChartType.donut) {
      _paintBar(canvas, Offset.zero & size, ink, paper, index);
    } else {
      if (kind == RetroDesktopChartType.area) {
        canvas.drawRect(
          Rect.fromLTRB(0, size.height / 2, size.width, size.height),
          Paint()..color = _areaInk(ink, paper),
        );
      }
      _paintLine(
        canvas,
        Path()
          ..moveTo(0, size.height / 2)
          ..lineTo(size.width, size.height / 2),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
        index,
      );
    }
  }

  @override
  bool shouldRepaint(_LegendPainter old) =>
      index != old.index ||
      kind != old.kind ||
      ink != old.ink ||
      paper != old.paper;
}
