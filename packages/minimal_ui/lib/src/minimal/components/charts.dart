/// Bar charts in the quiet text colour with one bar in the full text colour, and sparklines.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/chart_figures.dart';
import '../helpers/chart_view.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../helpers/controls.dart';
import '../localizations.dart';
import '../theme.dart';
import 'pressable.dart';

/// A bar chart for a short series — a week of check-ins, a day of orders:
/// thin square-shouldered bars on a hairline baseline, mono axis labels
/// under them, and exactly one bar in the full text colour, the highest unless
/// [highlight] names another. Every other bar stays in the quiet text colour; a
/// zero draws no bar at all.
///
/// With [onBarPressed] each bar is a control (the overlay, the focus ring, a
/// hit column at the minimum tap target): a page keeps the tapped index and passes it back as
/// [highlight] to read one bar out.
///
/// ```dart
/// MinimalBarChart([4, 9, 6, 12], labels: ['M', 'T', 'W', 'T'])
/// ```
class MinimalBarChart extends StatelessWidget {
  /// A bar for each of [values].
  const MinimalBarChart(
    this.values, {
    super.key,
    this.labels,
    this.height,
    this.highlight,
    this.onBarPressed,
    this.semanticLabel,
    this.format,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The bars' values, in order.
  final List<double> values;

  /// One short axis label per bar (`M`, `09`, `W34`), printed in mono.
  final List<String>? labels;

  /// The plot's height, above the label strip; null takes the style's
  /// size, else 120.
  final double? height;

  /// The chart's style, over `components.barChart` (`selected` for the bar
  /// read out): `fill` the bars' colour (the full text colour read out, the faint one
  /// else, unless given), `shape`, `borderRadius` and `corners` a bar's
  /// outline, `side` (or `edge`) the baseline, `foreground` and
  /// `textStyle` the axis labels' colour and text style, `minimumSize`,
  /// `maximumSize` and `fixedSize` the plot's height, and `tapTargetSize`
  /// a pressable bar's target. A bar is a mark, not a glyph or a card:
  /// `padding`, `iconColor`, `iconSize`, `shadows` and `depth` do not
  /// apply.
  final MinimalStyle? style;

  /// The bar drawn in the full text colour; null takes the highest.
  final int? highlight;

  /// Makes every bar a control that reports its index.
  final ValueChanged<int>? onBarPressed;

  /// Writes a bar's value as a screen reader hears it, with its unit
  /// (`2h 30m`); null writes the figure in the reader's digits.
  final String Function(double value)? format;

  /// What a screen reader announces for the chart as a whole; each bar
  /// reads its own label and value after it.
  final String? semanticLabel;

  /// The widest a bar paints, however wide its slot: the chart stays an
  /// instrument, never a wall of blocks.
  static const double maxBarWidth = 12;

  /// The most the axis labels grow with the reader's text size, as Material's
  /// navigation bar labels do: a week's names (`Mon`) stay whole in their
  /// seventh of a phone at 300%. The chart's semantics carry each bar's
  /// label and value at any size.
  static const double maxLabelScale = 1.3;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final labelStyle = t.countFigure.c(t.mutedForeground);
    final so = RawStyleOf([style, t.components.barChart], const {});
    final height = this.height ?? so.boxSize(const Size(0, 120)).height;
    final max = values.isEmpty ? 0.0 : values.reduce(math.max);
    final scale = max <= 0 ? 1.0 : max;
    final names = labels;
    String nameOf(int i) => names != null && i < names.length
        ? names[i]
        : MinimalLocalizations.of(context).bar(i + 1);
    String say(double v) => format?.call(v) ?? minimalPlainFigure(context, v);
    RawStyleOf barStyle(bool on) => RawStyleOf(
      [style, t.components.barChart],
      {if (on) WidgetState.selected},
    );
    TextStyle nameStyle(bool on) {
      final bs = barStyle(on);
      return bs.textStyle == null && bs.foregroundColor == null
          ? (on ? labelStyle.c(t.foreground).medium : labelStyle)
          : bs.text(
              on ? labelStyle.medium : labelStyle,
              bs.foregroundColor ?? (on ? t.foreground : t.mutedForeground),
            );
    }

    // The names' line under the bars.
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: maxLabelScale);
    var line = 0.0;
    if (names != null) {
      for (final on in const [false, true]) {
        final tp = TextPainter(
          text: TextSpan(text: 'Mg', style: nameStyle(on)),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        line = math.max(line, tp.height);
        tp.dispose();
      }
    }
    final under = names == null ? 0.0 : MinimalSpacing.s4 + line;
    final whole = (height + under).ceilToDouble();

    // Bar [i]'s column and its name; [on] the bar in the full text colour,
    // [ringed] the one the keys are on, ringed 2 px out in the focus ring.
    Widget cell(
      int i,
      ({double? start, double column, double width}) name, {
      required bool on,
      required double tall,
      bool ringed = false,
    }) {
      final v = values[i];
      final bs = barStyle(on);
      final ink = bs.backgroundColor ?? (on ? t.foreground : t.textTertiary);
      final fraction = (v / scale).clamp(0.0, 1.0);
      final column = SizedBox(
        height: tall,
        child: LayoutBuilder(
          builder: (context, box) {
            final face = Container(
              width: math.min(maxBarWidth, box.maxWidth * 0.6),
              // A zero draws nothing over the baseline: no bar, no stub.
              height: v > 0 ? math.max(fraction * tall, 2) : 0,
              decoration: bs.shaped
                  ? minimalFrame(bs.outline(t, RawCorner.none), fill: ink)
                  : BoxDecoration(
                      // The bar read out is said in the ink; a chart is no
                      // act to take, so it never wears the accent.
                      color: ink,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(t.smallRadius / 2),
                      ),
                    ),
            );
            final out = 2 + t.focusWidth;
            return Align(
              alignment: Alignment.bottomCenter,
              child: !ringed || t.focusWidth <= 0
                  ? face
                  : Stack(
                      clipBehavior: Clip.none,
                      children: [
                        face,
                        Positioned(
                          left: -out,
                          top: -out,
                          right: -out,
                          bottom: -out,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: minimalFrame(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    t.smallRadius / 2 + out,
                                  ),
                                ),
                                side: minimalLineSide(t.ring, t.focusWidth),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            );
          },
        ),
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(border: Border(bottom: so.rule(t.rule))),
            child: column,
          ),
          if (names != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s4),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: maxLabelScale,
              child: _OwnPlace(
                start: name.start ?? 0,
                column: name.column,
                width: name.width,
                child: Text(
                  name.start == null ? '' : names[i],
                  style: nameStyle(on),
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          ],
        ],
      );
    }

    final rest = highlight ?? (max > 0 ? values.indexOf(max) : -1);
    Widget row(
      int lit, {
      int? ringed,
      Widget Function(int i, Widget c)? wrap,
    }) => ListenableBuilder(
      // The names are measured again when a font arrives.
      listenable: PaintingBinding.instance.systemFonts,
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final column = box.maxWidth / math.max(1, values.length);
          // In a box too short for both, the bars give way to their names.
          final tall = math.max(0.0, math.min(height, box.maxHeight - under));
          final places = _namePlaces(
            context,
            [
              for (var i = 0; i < values.length; i++)
                names != null && i < names.length ? names[i] : '',
            ],
            nameStyle(true),
            column,
            keep: rest < 0 ? 0 : rest,
          );
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: (wrap ?? (_, c) => c)(
                    i,
                    cell(
                      i,
                      places[i],
                      on: i == lit,
                      tall: tall,
                      ringed: i == ringed,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    final tap = onBarPressed;
    final l = RawWidgetsLocalizations.of(context);
    Widget table() => RawChartTable(
      series: [
        RawChartSeries(
          label: semanticLabel ?? l.chartValueHeader,
          points: [
            for (final (i, v) in values.indexed) RawChartPoint(i.toDouble(), v),
          ],
        ),
      ],
      xAxis: RawChartXAxis.band,
      categories: [for (var i = 0; i < values.length; i++) nameOf(i)],
      formatY: say,
      xHeader: labelHeader ?? '',
      semanticLabel: semanticLabel,
      cellBuilder: minimalChartTableCell,
    );
    if (values.isEmpty) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: RawChartBounds(plotHeight: whole, child: row(rest)),
      );
    }
    if (tap != null) {
      // Each bar a control that reports its index: the page reads the one
      // it keeps out as [highlight].
      return MinimalChartWithTable(
        height: whole,
        toggle: showTableToggle,
        table: table,
        chart: (showTable) => RawWebSemanticsActions(
          actions: {
            CustomSemanticsAction(label: l.chartShowTableLabel): showTable,
          },
          child: Semantics(
            container: true,
            label: semanticLabel,
            customSemanticsActions: {
              CustomSemanticsAction(label: l.chartShowTableLabel): showTable,
            },
            child: row(
              rest,
              wrap: (i, c) => MinimalPressable(
                onPressed: () => tap(i),
                shape: t.shapes.mark,
                style: barStyle(i == rest).press,
                semanticLabel: '${nameOf(i)}: ${say(values[i])}',
                selected: i == rest,
                child: ExcludeSemantics(child: c),
              ),
            ),
          ),
        ),
      );
    }
    // ui_core picks the bar (a pointer over its column, a finger's scrub, a
    // tap, the arrow keys once it has focus) and says it; the picked bar
    // takes the full text colour, its value in a card over it. The plot is
    // as tall as the bars and their names.
    return MinimalChartWithTable(
      height: whole,
      toggle: showTableToggle,
      table: table,
      chart: (showTable) => SizedBox(
        height: whole,
        child: _FocusShown(
          builder: (shown) => RawChart(
            onShowTable: showTable,
            semanticLabel: semanticLabel ?? '',
            // Each bar's name and value, as the bars once said them one by one.
            semanticSummary: [
              for (var i = 0; i < values.length; i++)
                '${nameOf(i)}: ${say(values[i])}',
            ].join(l.listSeparator),
            series: [
              RawChartSeries(
                label: semanticLabel ?? l.chartValueHeader,
                points: [
                  for (final (i, v) in values.indexed)
                    RawChartPoint(i.toDouble(), v),
                ],
              ),
            ],
            xAxis: RawChartXAxis.band,
            categories: [for (var i = 0; i < values.length; i++) nameOf(i)],
            formatY: say,
            builder: (context, chart) {
              final at = chart.active?.index;
              // While the keys' focus shows, the bar they are on (before the
              // first arrow, the first) is the one read and ringed.
              final focused =
                  chart.states.contains(WidgetState.focused) && shown;
              final ringed = focused ? at ?? 0 : null;
              final width = chart.size.width;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  ExcludeSemantics(
                    child: row(at ?? ringed ?? rest, ringed: ringed),
                  ),
                  if (at != null)
                    MinimalChartReadout(
                      label: nameOf(at),
                      rows: [
                        (
                          semanticLabel ?? '',
                          say(values[at]),
                          barStyle(true).backgroundColor ?? t.foreground,
                        ),
                      ],
                      x: (at + .5) * width / values.length,
                      width: width,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double>('values', values))
      ..add(IterableProperty<String>('labels', labels, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(IntProperty('highlight', highlight, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has('onBarPressed', onBarPressed),
      )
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

/// Where each of [names] starts in its own column, [column] wide, centred
/// and held inside the row's sides: every one, or every second, third...
/// counted from the one to [keep] when they are wider than their columns, so
/// none is cut or runs into the next. A name left out has no start.
List<({double? start, double column, double width})> _namePlaces(
  BuildContext context,
  List<String> names,
  TextStyle style,
  double column, {
  required int keep,
}) {
  final scaler = MediaQuery.textScalerOf(context)
      .clamp(maxScaleFactor: MinimalBarChart.maxLabelScale);
  final widths = [
    for (final name in names)
      RawScaleTick.widestLabel(
        [RawScaleTick(value: 0, position: 0, label: name)],
        style: style,
        textScaler: scaler,
        textDirection: Directionality.of(context),
      ),
  ];
  final starts = [
    for (final (i, w) in widths.indexed)
      ((i + 0.5) * column - w / 2)
          .clamp(0.0, math.max(0.0, column * names.length - w))
          .toDouble(),
  ];
  bool clear(int every) {
    for (var i = keep % every + every; i < names.length; i += every) {
      final before = i - every;
      if (starts[before] + widths[before] + MinimalSpacing.s4 > starts[i]) {
        return false;
      }
    }
    return true;
  }

  var every = 1;
  while (!clear(every)) {
    every++;
  }
  return [
    for (final (i, w) in widths.indexed)
      (
        start: i % every == keep % every ? starts[i] - i * column : null,
        column: column,
        width: w,
      ),
  ];
}

/// [child], [width] wide, at [start] from its column's reading start; it
/// may reach past the [column].
class _OwnPlace extends StatelessWidget {
  const _OwnPlace({
    required this.start,
    required this.column,
    required this.width,
    required this.child,
  });

  final double start;
  final double column;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final free = column - width;
    if (free >= 0) return child;
    return OverflowBox(
      maxWidth: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      alignment: AlignmentDirectional(2 * start / free - 1, 0),
      child: child,
    );
  }
}

/// Builds [builder] with whether the keys' focus shows on the chart under
/// it (a pointer's press focuses a chart without showing it).
class _FocusShown extends StatefulWidget {
  const _FocusShown({required this.builder});

  final Widget Function(bool shown) builder;

  @override
  State<_FocusShown> createState() => _FocusShownState();
}

class _FocusShownState extends State<_FocusShown> {
  late final RawFocusShown _shown = RawFocusShown((_) {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: _shown.onFocusChange,
    child: widget.builder(_shown.value),
  );
}

/// A trend line with no axes — the shape of a series inside a stat, a KPI
/// cell or a row, never a chart in its own right: a 1.6 px line with round
/// joins over a faint area, ending on a dot where the series stands now.
/// The line spans the series' own range; a flat series (every value
/// equal) runs through the middle of the box, steady, and a series of
/// zeros lies along its foot.
/// Time runs from the start edge, as in Minimal's bar and line charts: right
/// to left, the series begins at the right and stands now on the left.
///
/// ```dart
/// MinimalSparkline(weekly, height: 26, color: t.success)
/// ```
class MinimalSparkline extends StatelessWidget {
  /// A line through [data].
  const MinimalSparkline(
    this.data, {
    super.key,
    this.height,
    this.color,
    this.area = true,
    this.endDot = true,
    this.semanticLabel,
    this.style,
  });

  /// The values, in order.
  final List<double> data;

  /// Its height; null takes the style's size, else 40.
  final double? height;

  /// Null takes the style's `foreground`, else the text colour: Minimal's
  /// charts are monochrome, the accent left for what is acted on.
  final Color? color;

  /// The line's style, over `components.sparkline`: `foreground` the line's
  /// colour (under [color]) and `minimumSize`, `maximumSize` and `fixedSize`
  /// its box's height. It draws only the line: `fill`, `edge`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `textStyle`,
  /// `iconColor`, `iconSize`, `shadows` and `depth` do not apply.
  final MinimalStyle? style;

  /// Fill the faint area under the line.
  final bool area;

  /// Mark the last point, where the series stands now.
  final bool endDot;

  /// What a screen reader announces ('Revenue, rising'); null keeps the
  /// line out of the semantics tree as the decoration it usually is.
  final String? semanticLabel;

  /// The line's stroke.
  static const double stroke = 1.6;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.sparkline], const {});
    final paint = SizedBox(
      height: height ?? so.boxSize(const Size(0, 40)).height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          data,
          color ?? so.foregroundColor ?? t.foreground,
          area: area,
          endDot: endDot,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: paint);
    return Semantics(label: label, image: true, child: paint);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double>('data', data))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(FlagProperty('area', value: area, ifFalse: 'area: false'))
      ..add(FlagProperty('endDot', value: endDot, ifFalse: 'endDot: false'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(
    this.data,
    this.color, {
    required this.area,
    required this.endDot,
    required this.rtl,
  });

  final List<double> data;
  final Color color;
  final bool area;
  final bool endDot;

  /// Whether time runs from the right.
  final bool rtl;

  static const double _dot = 2.2;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final lo = data.reduce(math.min);
    final hi = data.reduce(math.max);
    final flat = hi == lo;
    final range = flat ? 1.0 : hi - lo;
    final none = flat && lo == 0;
    // The dot's radius is kept clear on every edge so it never clips.
    const pad = _dot + MinimalSparkline.stroke / 2;
    final w = size.width - pad * 2;
    final h = size.height - pad * 2;

    Offset at(int i) {
      final along = i / (data.length - 1) * w;
      return Offset(
        rtl ? size.width - pad - along : pad + along,
        none
            ? pad + h
            : flat
            ? size.height / 2
            : pad + h - (data[i] - lo) / range * h,
      );
    }

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < data.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    if (area) {
      final fill = Path.from(line)
        ..lineTo(at(data.length - 1).dx, size.height)
        ..lineTo(at(0).dx, size.height)
        ..close();
      canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.12));
    }
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = MinimalSparkline.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true
        ..color = color,
    );
    if (endDot) {
      canvas.drawCircle(at(data.length - 1), _dot, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.data != data ||
      old.color != color ||
      old.area != area ||
      old.endDot != endDot ||
      old.rtl != rtl;
}
