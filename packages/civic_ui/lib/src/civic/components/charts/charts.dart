import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/chart_look.dart';
import '../../parts/content.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A series of values in a chart, one for each label; null leaves a gap.
@immutable
class CivicChartSeries {
  /// A series with [label] and [values].
  const CivicChartSeries(this.label, this.values);

  /// The name, for the legend, the table and a screen reader.
  final String label;

  /// The values, in the order of the chart's labels.
  final List<double?> values;

  @override
  bool operator ==(Object other) =>
      other is CivicChartSeries &&
      other.label == label &&
      listEquals(other.values, values);

  @override
  int get hashCode => Object.hash(label, Object.hashAll(values));
}

enum _Kind { line, area, bar }

/// A line chart.
///
/// The lines are different by colour, dashes and points, up to four of them;
/// then they repeat.
///
/// A pointer, a finger or the arrow keys show the values of a label. A "Show
/// data table" button under the chart shows all values as a table.
///
/// ```dart
/// CivicLineChart(
///   title: Text('Permits issued each month'),
///   labels: const ['Jan', 'Feb', 'Mar'],
///   series: const [
///     CivicChartSeries('Resident', [120, 135, 128]),
///     CivicChartSeries('Visitor', [80, 92, 110]),
///   ],
/// )
/// ```
class CivicLineChart extends StatelessWidget {
  /// A line chart with [series].
  const CivicLineChart({
    super.key,
    required this.title,
    required this.labels,
    required this.series,
    this.summary,
    this.valueLabel,
    this.labelHeader,
    this.missingLabel,
    this.height = 240,
    this.focusNode,
    this.style,
  });

  /// The title, also for a screen reader.
  final Widget title;

  /// A sentence below the title about what the chart shows.
  final Widget? summary;

  /// The labels below the chart, one for each value of a series.
  final List<String> labels;

  /// The series.
  final List<CivicChartSeries> series;

  /// Writes a value, such as "€1,240"; a number in the app's language when
  /// null.
  final String Function(double value)? valueLabel;

  /// The heading of the table's first column, such as "Month".
  final String? labelHeader;

  /// The text for a missing value, such as "No data yet"; "Empty" in the app's
  /// language when null.
  final String? missingLabel;

  /// The height, with the labels but without the title and the legend. It grows
  /// with the user's text size, up to 1.5 times.
  final double height;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [CivicThemeData.chartStyle].
  ///
  /// Uses only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => _Cartesian(
    kind: _Kind.line,
    title: title,
    summary: summary,
    labels: labels,
    series: series,
    valueLabel: valueLabel,
    labelHeader: labelHeader,
    missingLabel: missingLabel,
    height: height,
    focusNode: focusNode,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    _describe(
      properties,
      title,
      summary,
      labels,
      series,
      valueLabel,
      labelHeader,
      missingLabel,
      height,
      focusNode,
      style,
    );
  }
}

/// A line chart with the area below each line filled, for amounts. Everything
/// else is as in a [CivicLineChart].
///
/// ```dart
/// CivicAreaChart(
///   title: Text('Applications waiting'),
///   labels: const ['Mon', 'Tue', 'Wed'],
///   series: const [CivicChartSeries('Waiting', [42, 38, 51])],
/// )
/// ```
class CivicAreaChart extends StatelessWidget {
  /// An area chart with [series].
  const CivicAreaChart({
    super.key,
    required this.title,
    required this.labels,
    required this.series,
    this.summary,
    this.valueLabel,
    this.labelHeader,
    this.missingLabel,
    this.height = 240,
    this.focusNode,
    this.style,
  });

  /// The title, also for a screen reader.
  final Widget title;

  /// A sentence below the title about what the chart shows.
  final Widget? summary;

  /// The labels below the chart, one for each value of a series.
  final List<String> labels;

  /// The series.
  final List<CivicChartSeries> series;

  /// Writes a value, such as "€1,240"; a number in the app's language when
  /// null.
  final String Function(double value)? valueLabel;

  /// The heading of the table's first column, such as "Month".
  final String? labelHeader;

  /// The text for a missing value, such as "No data yet"; "Empty" in the app's
  /// language when null.
  final String? missingLabel;

  /// The height, with the labels but without the title and the legend. It grows
  /// with the user's text size, up to 1.5 times.
  final double height;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [CivicThemeData.chartStyle].
  ///
  /// Uses only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => _Cartesian(
    kind: _Kind.area,
    title: title,
    summary: summary,
    labels: labels,
    series: series,
    valueLabel: valueLabel,
    labelHeader: labelHeader,
    missingLabel: missingLabel,
    height: height,
    focusNode: focusNode,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    _describe(
      properties,
      title,
      summary,
      labels,
      series,
      valueLabel,
      labelHeader,
      missingLabel,
      height,
      focusNode,
      style,
    );
  }
}

/// A bar chart. With several series, their bars are side by side.
///
/// The value is written above a bar when there is space for it. Everything else
/// is as in a [CivicLineChart].
///
/// ```dart
/// CivicBarChart(
///   title: Text('Fines paid by quarter'),
///   labels: const ['Q1', 'Q2', 'Q3', 'Q4'],
///   series: const [CivicChartSeries('Fines paid', [310, 280, 355, 290])],
/// )
/// ```
class CivicBarChart extends StatelessWidget {
  /// A bar chart with [series].
  const CivicBarChart({
    super.key,
    required this.title,
    required this.labels,
    required this.series,
    this.summary,
    this.valueLabel,
    this.labelHeader,
    this.missingLabel,
    this.height = 240,
    this.focusNode,
    this.style,
  });

  /// The title, also for a screen reader.
  final Widget title;

  /// A sentence below the title about what the chart shows.
  final Widget? summary;

  /// The labels below the chart, one for each value of a series.
  final List<String> labels;

  /// The series.
  final List<CivicChartSeries> series;

  /// Writes a value, such as "€1,240"; a number in the app's language when
  /// null.
  final String Function(double value)? valueLabel;

  /// The heading of the table's first column, such as "Month".
  final String? labelHeader;

  /// The text for a missing value, such as "No data yet", also in the place of
  /// its bar; "Empty" in the app's language when null.
  final String? missingLabel;

  /// The height, with the labels but without the title and the legend. It grows
  /// with the user's text size, up to 1.5 times.
  final double height;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [CivicThemeData.chartStyle].
  ///
  /// Uses only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => _Cartesian(
    kind: _Kind.bar,
    title: title,
    summary: summary,
    labels: labels,
    series: series,
    valueLabel: valueLabel,
    labelHeader: labelHeader,
    missingLabel: missingLabel,
    height: height,
    focusNode: focusNode,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    _describe(
      properties,
      title,
      summary,
      labels,
      series,
      valueLabel,
      labelHeader,
      missingLabel,
      height,
      focusNode,
      style,
    );
  }
}

void _describe(
  DiagnosticPropertiesBuilder properties,
  Widget title,
  Widget? summary,
  List<String> labels,
  List<CivicChartSeries> series,
  String Function(double value)? valueLabel,
  String? labelHeader,
  String? missingLabel,
  double height,
  FocusNode? focusNode,
  CivicStyle? style,
) {
  properties
    ..add(DiagnosticsProperty<Widget>('title', title))
    ..add(DiagnosticsProperty<Widget>('summary', summary, defaultValue: null))
    ..add(IterableProperty<String>('labels', labels))
    ..add(IntProperty('series', series.length))
    ..add(
      ObjectFlagProperty<String Function(double value)>.has(
        'valueLabel',
        valueLabel,
      ),
    )
    ..add(StringProperty('labelHeader', labelHeader, defaultValue: null))
    ..add(StringProperty('missingLabel', missingLabel, defaultValue: null))
    ..add(DoubleProperty('height', height, defaultValue: 240))
    ..add(
      DiagnosticsProperty<FocusNode>(
        'focusNode',
        focusNode,
        defaultValue: null,
      ),
    )
    ..add(DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null));
}

class _Cartesian extends StatelessWidget {
  const _Cartesian({
    required this.kind,
    required this.title,
    required this.summary,
    required this.labels,
    required this.series,
    required this.valueLabel,
    required this.labelHeader,
    required this.missingLabel,
    required this.height,
    required this.focusNode,
    required this.style,
  });

  final _Kind kind;
  final Widget title;
  final Widget? summary;
  final List<String> labels;
  final List<CivicChartSeries> series;
  final String Function(double value)? valueLabel;
  final String? labelHeader;
  final String? missingLabel;
  final double height;
  final FocusNode? focusNode;
  final CivicStyle? style;

  List<RawChartSeries> get _data => [
    for (final s in series)
      RawChartSeries(
        label: s.label,
        points: [
          for (final (i, v) in s.values.indexed)
            if (i < labels.length) RawChartPoint(i.toDouble(), v),
        ],
      ),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The axes' room is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _cartesian(context),
  );

  Widget _cartesian(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.chartStyle], const {});
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final l = RawWidgetsLocalizations.of(context);
    String say(double v) => valueLabel?.call(v) ?? l.formatFigure(v);
    final missing = missingLabel ?? l.emptyValueLabel;
    final small = text.bodySmall
        .merge(so.textStyle)
        .copyWith(
          color: so.foregroundColor ?? t.textSecondary,
          fontFeatures: const [ui.FontFeature.tabularFigures()],
        );
    final looks = [
      for (var i = 0; i < series.length; i++) CivicSeriesLook.of(t, i),
    ];
    // Room at the start for the widest number, at the foot for a line of
    // labels, over the bars for their values.
    final values = [
      for (final s in series)
        for (final v in s.values) ?v,
    ];
    final top = values.isEmpty ? 0.0 : values.reduce(math.max);
    final low = values.isEmpty ? 0.0 : values.reduce(math.min);
    var widest = 0.0;
    for (final v in {top * 1.25, low, 0.0}) {
      final p = civicChartTextPainter(say(v), small, scaler, direction);
      widest = math.max(widest, p.width);
      p.dispose();
    }
    final line = scaler.scale(small.fontSize ?? 16) * (small.height ?? 1.3);
    final data = _data;
    Widget chart(VoidCallback showTable) => RawChart(
      series: data,
      semanticLabel: civicTextOf(title) ?? '',
      xAxis: RawChartXAxis.band,
      categories: labels,
      formatY: say,
      focusNode: focusNode,
      onShowTable: showTable,
      padding: EdgeInsetsDirectional.only(
        start: widest + CivicSpacing.s12,
        end: CivicSpacing.s8,
        top: kind == _Kind.bar ? line + CivicSpacing.s8 : CivicSpacing.s12,
        bottom: line + CivicSpacing.s12,
      ),
      builder: (context, chart) => _Readout(
        chart: chart,
        painter: (shown, along, index) => _CartesianPainter(
          shown: shown,
          along: along,
          index: index,
          kind: kind,
          chart: chart,
          looks: looks,
          t: t,
          small: small,
          bold: text.label.copyWith(color: t.textPrimary),
          plain: text.bodySmall.copyWith(color: t.textPrimary),
          rule: so.sideColor ?? t.rule,
          scaler: scaler,
          direction: direction,
          say: say,
          missing: missing,
          labels: labels,
        ),
      ),
    );
    // An app's size asks the plot's height (and the chart's width).
    final tall = civicAsksSize(so)
        ? civicAskedSize(so, Size(0, height)).height
        : height * scaler.scale(1).clamp(1.0, 1.5);
    return civicWidthOf(
      so,
      CivicChartFrame(
        height: tall,
        title: title,
        summary: summary,
        legend: series.length > 1
            ? CivicChartLegend(
                lines: kind != _Kind.bar,
                entries: [
                  for (final (i, s) in series.indexed) (s.label, looks[i]),
                ],
              )
            : null,
        chart: (showTable) => SizedBox(
          height: tall,
          child: civicPadded(context, so, chart(showTable)),
        ),
        table: CivicChartTableView(
          label: civicTextOf(title) ?? '',
          headers: [labelHeader ?? '', for (final s in series) s.label],
          rows: [
            for (final (i, x) in labels.indexed)
              [
                x,
                for (final s in series)
                  switch (i < s.values.length ? s.values[i] : null) {
                    final double v => say(v),
                    null => null,
                  },
              ],
          ],
          missing: missing,
        ),
      ),
    );
  }
}

/// Paints the chart and moves the box with the values.
class _Readout extends StatefulWidget {
  const _Readout({required this.chart, required this.painter});

  final RawChartDetails chart;
  final CustomPainter Function(double shown, double along, int index) painter;

  @override
  State<_Readout> createState() => _ReadoutState();
}

class _ReadoutState extends State<_Readout> {
  // The label last picked, kept while the readout goes; and which showing
  // of it this is, so a new one starts at its label rather than gliding
  // from the last.
  var _last = 0;
  var _showing = 0;
  var _was = false;

  @override
  Widget build(BuildContext context) {
    // The keys' place before their first arrow is the first label.
    final active =
        widget.chart.active ??
        (widget.chart.states.contains(WidgetState.focused) &&
                widget.chart.series.isNotEmpty
            ? const RawChartPointRef(0, 0)
            : null);
    if (active != null) {
      if (!_was) _showing++;
      _last = active.index;
    }
    _was = active != null;
    return CivicSpringValue(
      value: active == null ? 0 : 1,
      role: CivicMotionRole.state,
      effects: true,
      builder: (context, shown, _) => CivicSpringValue(
        key: ValueKey(_showing),
        value: _last.toDouble(),
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, along, _) => CustomPaint(
          size: widget.chart.size,
          painter: widget.painter(shown.clamp(0.0, 1.0), along, _last),
        ),
      ),
    );
  }
}

class _CartesianPainter extends CustomPainter {
  _CartesianPainter({
    required this.shown,
    required this.along,
    required this.index,
    required this.kind,
    required this.chart,
    required this.looks,
    required this.t,
    required this.small,
    required this.bold,
    required this.plain,
    required this.rule,
    required this.scaler,
    required this.direction,
    required this.say,
    required this.missing,
    required this.labels,
  });

  /// How far the box with the values has appeared, from 0 to 1.
  final double shown;

  /// Where the box with the values is, as the index of a label.
  final double along;

  /// The index of the label whose values are shown.
  final int index;
  final _Kind kind;
  final RawChartDetails chart;
  final List<CivicSeriesLook> looks;
  final CivicThemeData t;
  final TextStyle small;
  final TextStyle bold;
  final TextStyle plain;
  final Color rule;
  final TextScaler scaler;
  final TextDirection direction;
  final String Function(double) say;
  final String missing;
  final List<String> labels;

  bool get _rtl => direction == TextDirection.rtl;

  // Whether the keys are on the chart (their focus shows).
  bool get focused => chart.states.contains(WidgetState.focused);

  // How many points a line has at most for each to have its mark.
  static const _marked = 24;

  // The mark of a line's point, null where it has no value.
  CivicPlacedMark? _mark(int s, int i, double radius, {double gap = 2}) {
    final points = chart.series[s].points;
    if (i >= points.length) return null;
    final RawChartPoint(:x, :y) = points[i];
    if (y == null) return null;
    return CivicPlacedMark(
      Offset(chart.x.map(x), chart.y.map(y)),
      radius,
      looks[s].mark,
      looks[s].color,
      gap: gap,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plot = chart.plotArea;
    final hair = Paint()
      ..color = rule
      ..strokeWidth = 1;
    final zero = chart.y.map(
      chart.y.min <= 0 && chart.y.max >= 0 ? 0 : chart.y.min,
    );
    // The marks of the lines, and of the picked points over them. What is under
    // them is left out round each, for the chart may stand on any colour: all of
    // it where they rest, and as far as they have come where they are picked.
    final marks = [
      for (final (s, data) in chart.series.indexed)
        <CivicPlacedMark?>[
          if (kind != _Kind.bar && data.points.length <= _marked)
            for (var i = 0; i < data.points.length; i++) _mark(s, i, 4),
        ],
    ];
    final picked = [
      for (final (s, own) in marks.indexed)
        if (kind != _Kind.bar && shown >= 0.01)
          _mark(s, index, 6, gap: 2 - (1 - shown) * (own.isEmpty ? 8 : 2))
        else
          null,
    ];
    void clear(int from) => clipOut(canvas, (Offset.zero & size).inflate(24), [
      for (final own in marks.skip(from))
        for (final mark in own) ?mark?.room,
      for (final mark in picked) ?mark?.room,
      // The rules don't show in the stripes of the bars, down to the zero line.
      if (kind == _Kind.bar)
        for (final (s, data) in chart.series.indexed)
          for (final (i, p) in data.points.indexed)
            if (p.y case final y?)
              Path()..addRect(_bar(s, i, y, y < 0 ? zero + 1 : zero - 1)),
    ]);
    canvas.save();
    clear(0);
    // The numbers up the start, each on its hairline: every hairline, and
    // as many of the numbers, counted from the one nearest zero, as stand
    // clear of each other.
    final ticks = chart.yTicks.toList();
    final numbers = [
      for (final tick in ticks)
        civicChartTextPainter(tick.label, small, scaler, direction),
    ];
    var apart = double.infinity;
    var nearest = 0;
    final zeroAt = chart.y.map(0);
    for (var i = 0; i < ticks.length; i++) {
      if (i > 0) {
        apart = math.min(
          apart,
          (ticks[i].position - ticks[i - 1].position).abs(),
        );
      }
      if ((ticks[i].position - zeroAt).abs() <
          (ticks[nearest].position - zeroAt).abs()) {
        nearest = i;
      }
    }
    final tallest = numbers.fold(0.0, (h, p) => math.max(h, p.height));
    final every = apart.isFinite && apart > 0
        ? math.max(1, ((tallest + CivicSpacing.s4) / apart).ceil())
        : 1;
    for (final (i, tick) in ticks.indexed) {
      final y = tick.position;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), hair);
      final p = numbers[i];
      if ((i - nearest) % every == 0) {
        final x = _rtl
            ? plot.right + CivicSpacing.s8
            : plot.left - CivicSpacing.s8 - p.width;
        p.paint(canvas, Offset(x, y - p.height / 2));
      }
      p.dispose();
    }
    // Zero, the line the bars and the areas stand on, in ink.
    canvas.drawLine(
      Offset(plot.left, zero),
      Offset(plot.right, zero),
      Paint()
        ..color = t.textPrimary
        ..strokeWidth = 2,
    );
    _labelsAlong(canvas, plot);
    canvas.restore();
    if (kind == _Kind.bar) {
      _group(canvas, plot);
      _bars(canvas, zero);
    } else {
      for (final (s, own) in marks.indexed) {
        canvas.save();
        clear(s);
        _line(canvas, s, zero);
        canvas.restore();
        for (final (i, mark) in own.indexed) {
          mark?.paint(canvas, [
            ...own.skip(i + 1).nonNulls,
            for (final later in marks.skip(s + 1)) ...later.nonNulls,
            for (final (other, mark) in picked.indexed)
              if (other != s || i != index) ?mark,
          ]);
        }
      }
    }
    _picked(canvas, size, plot, picked);
  }

  // The labels along the foot, each under its place but kept within the
  // plot (clear of the numbers up the start), as many as stand clear of
  // each other.
  void _labelsAlong(Canvas canvas, Rect plot) {
    if (labels.isEmpty) return;
    final painters = [
      for (final words in labels)
        civicChartTextPainter(words, small, scaler, direction),
    ];
    Rect place(int i) {
      final p = painters[i];
      final x = chart.x.map(i.toDouble());
      final left = (x - p.width / 2)
          .clamp(plot.left, math.max(plot.left, plot.right - p.width))
          .toDouble();
      return Rect.fromLTWH(
        left,
        plot.bottom + CivicSpacing.s8,
        p.width,
        p.height,
      );
    }

    bool clear(int every) {
      Rect? last;
      for (var i = 0; i < labels.length; i += every) {
        final at = place(i);
        if (last != null &&
            at.left < last.right + CivicSpacing.s8 &&
            at.right > last.left - CivicSpacing.s8) {
          return false;
        }
        last = at;
      }
      return true;
    }

    var every = 1;
    while (every < labels.length && !clear(every)) {
      every++;
    }
    for (var i = 0; i < labels.length; i += every) {
      painters[i].paint(canvas, place(i).topLeft);
    }
    for (final p in painters) {
      p.dispose();
    }
  }

  void _line(Canvas canvas, int s, double zero) {
    final data = chart.series[s];
    final look = looks[s];
    final path = Path();
    final area = Path();
    var open = false;
    double? firstX;
    double? lastX;
    void closeArea() {
      if (firstX != null && lastX != null) {
        area
          ..lineTo(lastX!, zero)
          ..lineTo(firstX!, zero)
          ..close();
      }
      firstX = null;
      lastX = null;
    }

    for (final p in data.points) {
      final y = p.y;
      if (y == null) {
        open = false;
        closeArea();
        continue;
      }
      final at = Offset(chart.x.map(p.x), chart.y.map(y));
      if (!open) {
        path.moveTo(at.dx, at.dy);
        area.moveTo(at.dx, at.dy);
        firstX = at.dx;
        open = true;
      } else {
        path.lineTo(at.dx, at.dy);
        area.lineTo(at.dx, at.dy);
      }
      lastX = at.dx;
    }
    closeArea();
    if (kind == _Kind.area) {
      canvas.drawPath(
        area,
        Paint()..color = look.color.withValues(alpha: t.isDark ? 0.28 : 0.16),
      );
    }
    civicStrokeDashed(
      canvas,
      path,
      Paint()
        ..color = look.color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
      look.dash,
    );
  }

  double get _band {
    final step = labels.length > 1
        ? (chart.x.map(1) - chart.x.map(0)).abs()
        : chart.plotArea.width;
    return step * 0.7;
  }

  // The gap between a group's bars.
  double get _gap => chart.series.length > 1 ? 2.0 : 0.0;

  Rect _bar(int s, int i, double value, double zero) {
    final n = math.max(1, chart.series.length);
    final group = _band;
    final each = (group - _gap * (n - 1)) / n;
    final centre = chart.x.map(i.toDouble());
    final order = _rtl ? n - 1 - s : s;
    final left = centre - group / 2 + order * (each + _gap);
    final y = chart.y.map(value);
    return Rect.fromLTRB(
      left,
      math.min(y, zero),
      left + each,
      math.max(y, zero),
    );
  }

  // The room over a bar for its value: its own width and the gap to its
  // neighbours, less a space, so two values never meet; alone in its
  // group, most of the step to the next.
  double _room(Rect box) {
    if (chart.series.length > 1) return box.width + _gap - CivicSpacing.s4;
    final step = labels.length > 1
        ? (chart.x.map(1) - chart.x.map(0)).abs()
        : chart.plotArea.width;
    return step - CivicSpacing.s8;
  }

  void _bars(Canvas canvas, double zero) {
    final values = <(TextPainter, Rect, double)>[];
    var fit = true;
    for (final (s, data) in chart.series.indexed) {
      final look = looks[s];
      for (final (i, p) in data.points.indexed) {
        final y = p.y;
        if (y == null) {
          _missing(canvas, _bar(s, i, 0, zero), zero);
          continue;
        }
        // Nought a 2 px stub on the base line, told from a value missing.
        final bar = _bar(s, i, y, zero);
        final box = bar.height >= 2
            ? bar
            : Rect.fromLTRB(bar.left, zero - 2, bar.right, zero);
        civicFillHatched(canvas, Path()..addRect(box), look.color, look.hatch);
        final w = civicChartTextPainter(
          say(y),
          small.copyWith(color: t.textPrimary),
          scaler,
          direction,
        );
        if (w.width > _room(box)) fit = false;
        values.add((w, box, y));
      }
    }
    // The values over their bars, only where every one fits its place (a
    // chart with some values and not others reads as if those were
    // missing); the card and the table give them all.
    for (final (w, box, y) in values) {
      if (fit) {
        w.paint(
          canvas,
          Offset(
            box.center.dx - w.width / 2,
            (y >= 0 ? box.top : box.bottom) - w.height - CivicSpacing.s4,
          ),
        );
      }
      w.dispose();
    }
  }

  // A missing value leaves its bar's place empty but for [missing],
  // standing on the zero line in its place (a dash where a word of it is
  // wider than the place).
  void _missing(Canvas canvas, Rect place, double zero) {
    final style = small.copyWith(color: t.textSecondary);
    final room = _room(place);
    var words = TextPainter(
      text: TextSpan(text: missing, style: style),
      textDirection: direction,
      textScaler: scaler,
      textAlign: TextAlign.center,
    )..layout(maxWidth: math.max(0, room));
    if (words.minIntrinsicWidth > room ||
        words.height > zero - chart.plotArea.top - CivicSpacing.s4) {
      words.dispose();
      words = civicChartTextPainter('–', style, scaler, direction);
    }
    words.paint(
      canvas,
      Offset(
        place.center.dx - words.width / 2,
        zero - words.height - CivicSpacing.s4,
      ),
    );
    words.dispose();
  }

  // The picked group of bars, in the action's tint behind them.
  void _group(Canvas canvas, Rect plot) {
    if (shown < 0.01) return;
    final x = chart.x.map(along);
    final half = _band / 2 + CivicSpacing.s8;
    canvas.drawRect(
      Rect.fromLTRB(x - half, plot.top, x + half, plot.bottom),
      Paint()..color = t.secondaryFill.withValues(alpha: shown),
    );
  }

  void _picked(
    Canvas canvas,
    Size size,
    Rect plot,
    List<CivicPlacedMark?> marks,
  ) {
    if (shown < 0.01) return;
    final x = chart.x.map(along);
    final fading = shown < 0.99;
    if (fading) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..color = Color.fromRGBO(0, 0, 0, shown),
      );
    }
    // A line through the picked label; bars have their group's tint.
    if (kind != _Kind.bar) {
      canvas.save();
      clipOut(canvas, plot.inflate(1), [for (final mark in marks) ?mark?.room]);
      canvas
        ..drawLine(
          Offset(x, plot.top),
          Offset(x, plot.bottom),
          Paint()
            ..color = t.textPrimary
            ..strokeWidth = 1,
        )
        ..restore();
    }
    // The card stands over the highest of the picked points.
    var anchorY = plot.bottom;
    final lines = <(String, CivicSeriesLook?)>[
      (index < labels.length ? labels[index] : '', null),
    ];
    for (final (s, data) in chart.series.indexed) {
      if (index >= data.points.length) continue;
      final y = data.points[index].y;
      lines.add(('${data.label}: ${y == null ? missing : say(y)}', looks[s]));
      if (y == null) continue;
      final bar = _bar(s, index, y, chart.y.map(0));
      final at = kind == _Kind.bar
          ? bar.topCenter
          : Offset(chart.x.map(index.toDouble()), chart.y.map(y));
      // A picked bar's cap: a 4 px rule in ink across its top, as a
      // printed chart marks the figure it reads out.
      if (kind == _Kind.bar && y >= 0) {
        canvas.drawRect(
          Rect.fromLTRB(bar.left, bar.top - 4, bar.right, bar.top),
          Paint()..color = t.textPrimary,
        );
      }
      anchorY = math.min(anchorY, at.dy);
      if (kind != _Kind.bar) {
        marks[s]?.paint(canvas, marks.skip(s + 1).nonNulls);
        // The keys' focus on the point they are on: the ink edge and the
        // yellow ring outside it.
        if (focused && s == (chart.active?.series ?? 0)) {
          civicChartFocusRing(
            canvas,
            t,
            Path()..addOval(Rect.fromCircle(center: at, radius: 9)),
          );
        }
      }
    }
    // The keys' focus on the group they are on: the ink edge and the yellow
    // ring outside it, round the group's tint.
    if (focused && kind == _Kind.bar) {
      final half = _band / 2 + CivicSpacing.s8;
      civicChartFocusRing(
        canvas,
        t,
        Path()
          ..addRect(Rect.fromLTRB(x - half, plot.top, x + half, plot.bottom)),
      );
    }
    civicPaintReadout(
      canvas,
      t: t,
      lines: lines,
      anchor: Offset(x, anchorY),
      bounds: Offset.zero & size,
      bold: bold,
      plain: plain,
      scaler: scaler,
      direction: direction,
      touch: chart.activeBy == PointerDeviceKind.touch,
      reach: kind == _Kind.bar ? _band / 2 + CivicSpacing.s8 : 0,
    );
    if (fading) canvas.restore();
  }

  @override
  bool shouldRepaint(_CartesianPainter old) =>
      old.chart != chart ||
      old.shown != shown ||
      old.along != along ||
      old.index != index ||
      old.missing != missing ||
      old.t != t ||
      old.kind != kind ||
      old.scaler != scaler ||
      old.direction != direction ||
      !listEquals(old.labels, labels);
}

/// A small line without axes, with its last value as text, for a table or
/// beside a sentence.
///
/// ```dart
/// CivicSparkline(
///   label: 'Visitor permits this week',
///   values: const [12, 18, 15, 22, 19, 26, 31],
/// )
/// ```
class CivicSparkline extends StatelessWidget {
  /// A line through [values].
  const CivicSparkline({
    super.key,
    required this.label,
    required this.values,
    this.valueLabel,
    this.width = 96,
    this.height = 32,
    this.style,
  });

  /// What it shows, for a screen reader, which also says the first and the last
  /// value. It isn't visible.
  final String label;

  /// The values, in order.
  final List<double> values;

  /// The text after the line, such as "31 this week"; the last value when null.
  final String? valueLabel;

  /// The width of the line.
  final double width;

  /// The height of the line. It grows with the user's text size, up to 1.5
  /// times.
  final double height;

  /// Its style, over [CivicThemeData.chartStyle].
  ///
  /// Uses only `foreground` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.chartStyle], const {});
    final l = RawWidgetsLocalizations.of(context);
    final last = values.isEmpty ? null : values.last;
    final words = valueLabel ?? (last == null ? '' : l.formatFigure(last));
    final said = values.isEmpty
        ? label
        : '$label${l.listSeparator}'
              '${l.chartRangeLabel(l.formatFigure(values.first), words)}';
    final tall =
        height * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.5);
    return Semantics(
      container: true,
      label: said,
      excludeSemantics: true,
      // The value drops under a line it doesn't fit beside.
      child: Wrap(
        spacing: CivicSpacing.s8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CustomPaint(
            size: Size(width, tall),
            painter: _Spark(
              values: values,
              color: so.foregroundColor ?? t.action,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
          if (words.isNotEmpty)
            Text(
              words,
              style: context.civicText.label
                  .copyWith(
                    color: t.textPrimary,
                    fontFeatures: const [ui.FontFeature.tabularFigures()],
                  )
                  .merge(so.textStyle),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(IterableProperty<double>('values', values))
      ..add(StringProperty('valueLabel', valueLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 96))
      ..add(DoubleProperty('height', height, defaultValue: 32))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _Spark extends CustomPainter {
  _Spark({required this.values, required this.color, required this.rtl});

  final List<double> values;
  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    // Room round the plot for the end mark (3.5 across its centre) and the
    // line's half width: a painter's measure.
    const room = 6.0;
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final span = high - low == 0 ? 1 : high - low;
    Offset at(int i) {
      final along = values.length == 1 ? 0.5 : i / (values.length - 1);
      final x = room + along * (size.width - 2 * room);
      final y =
          room + (1 - (values[i] - low) / span) * (size.height - 2 * room);
      return Offset(rtl ? size.width - x : x, y);
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    final end = CivicPlacedMark(
      at(values.length - 1),
      3.5,
      CivicMarkShape.circle,
      color,
    );
    canvas.save();
    clipOut(canvas, (Offset.zero & size).inflate(2), [end.room]);
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
    end.paint(canvas);
  }

  @override
  bool shouldRepaint(_Spark old) =>
      !listEquals(old.values, values) || old.color != color || old.rtl != rtl;
}
