/// A bar chart, and a small line without axes.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/chart_figures.dart';
import '../helpers/chart_view.dart';
import '../helpers/series_chart.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../helpers/controls.dart';
import '../localizations.dart';
import '../theme.dart';
import 'pressable.dart';
import 'series_charts.dart';

/// A bar chart for a few values, such as a week. The highest bar is in the text
/// colour, or the one of [highlight]; the others are grey.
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
    this.range,
    this.height,
    this.highlight,
    this.onBarPressed,
    this.semanticLabel,
    this.format,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(
         range == null || onBarPressed == null,
         'a press on a bar chart with a range reads the bar',
       );

  /// The values.
  final List<double> values;

  /// A short label for each bar.
  final List<String>? labels;

  /// Which part is in view, for a chart that people can zoom in; null always
  /// shows everything. Several charts can share one.
  ///
  /// Give people a [MinimalChartOverview] or buttons beside it: with one finger
  /// they can move the chart, but not get back to the whole. The bars
  /// have a scale then, and can't be pressed.
  final RawChartRangeController? range;

  /// The height of the bars, without the labels; null uses the style's size, or
  /// 120.
  final double? height;

  /// Its style, over [MinimalComponentThemes.barChart]; [WidgetState.selected]
  /// is the bar of [highlight]. `backgroundColor` is a bar's colour, `side` the
  /// line below the bars, the height that of the bars.
  ///
  /// Doesn't use `padding`, `iconSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  /// The index of the bar in the text colour; null is the highest.
  final int? highlight;

  /// Called with the index of the bar that is pressed; null for a chart that
  /// can't be pressed.
  final ValueChanged<int>? onBarPressed;

  /// The text of a value for a screen reader, with its unit; null reads the
  /// plain number.
  final String Function(double value)? format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The most a bar's width can be.
  static const double maxBarWidth = 12;

  /// How much the labels grow at most with the reader's text size.
  static const double maxLabelScale = 1.3;

  /// Whether a button under the chart shows its values as a table. A screen
  /// reader can always open it.
  final bool showTableToggle;

  /// The heading of the table's first column, such as "Month"; null for none.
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

    Decoration faceOf(bool on) {
      final bs = barStyle(on);
      final ink = bs.backgroundColor ?? (on ? t.foreground : t.textTertiary);
      return bs.shaped
          ? minimalFrame(bs.outline(t, RawCorner.none), fill: ink)
          : BoxDecoration(
              // The bar read out is said in the ink; a chart is no
              // act to take, so it never wears the accent.
              color: ink,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(t.smallRadius / 2),
              ),
            );
    }

    final rest = highlight ?? (max > 0 ? values.indexOf(max) : -1);
    if (range != null && values.isNotEmpty) {
      return MinimalSeriesChart(
        kind: MinimalSeriesKind.bars,
        range: range,
        series: [
          MinimalChartSeries(
            semanticLabel ??
                RawWidgetsLocalizations.of(context).chartValueHeader,
            values,
            color: barStyle(true).backgroundColor ?? t.foreground,
          ),
        ],
        labels: labels,
        height: height,
        semanticLabel: semanticLabel,
        format: format,
        styles: [style, t.components.barChart],
        showTableToggle: showTableToggle,
        labelHeader: labelHeader,
        highlight: rest,
        barFace: faceOf,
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
      final fraction = (v / scale).clamp(0.0, 1.0);
      final column = SizedBox(
        height: tall,
        child: LayoutBuilder(
          builder: (context, box) {
            final face = Container(
              width: math.min(maxBarWidth, box.maxWidth * 0.6),
              // A zero draws nothing over the baseline: no bar, no stub.
              height: v > 0 ? math.max(fraction * tall, 2) : 0,
              decoration: faceOf(on),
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
      ..add(
        DiagnosticsProperty<RawChartRangeController>(
          'range',
          range,
          defaultValue: null,
        ),
      )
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

/// Where the names under the bars start. When they don't all fit, only every
/// second or third is shown, always with the one of [keep].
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

/// [child] in a column, from [start]; it can be wider than the column.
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

/// Tells [builder] whether to show the focus, which only the keyboard makes
/// visible.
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

/// A small line that shows how a value changed, without axes, for a card or a
/// row.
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

  /// The values, oldest first.
  final List<double> data;

  /// Its height; null uses the style's size, or 40.
  final double? height;

  /// Its colour; null uses the style's `foregroundColor`, or the text colour.
  final Color? color;

  /// Its style, over [MinimalComponentThemes.sparkline].
  ///
  /// Uses only `foregroundColor` and the height of `minimumSize`, `maximumSize`
  /// and `fixedSize`.
  final MinimalStyle? style;

  /// Whether the area under the line has a light tint.
  final bool area;

  /// Whether the last value has a dot.
  final bool endDot;

  /// The name for a screen reader; null hides it from one.
  final String? semanticLabel;

  /// The width of the line.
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

  /// Whether it starts at the right.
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
