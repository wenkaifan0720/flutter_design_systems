import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/engraving.dart';
import '../../parts/plot.dart';
import '../../localizations.dart';
import '../gauge/gauge.dart';
import '../pressable/pressable.dart' show LedgerFocusRing;
import 'table_view.dart';
import '../../theme.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A line across a chart with its value.
///
/// ```dart
/// LedgerGridLine(2000, '\$2k')
/// ```
class LedgerGridLine {
  /// A line at [value] that says [label].
  const LedgerGridLine(this.value, this.label);

  /// The value at which the line is.
  final double value;

  /// The text at the end of the line.
  final String label;
}

/// A day on a chart with a text, such as a payday.
///
/// ```dart
/// LedgerChartMark(23, 'Pay +\$3,412.50')
/// ```
class LedgerChartMark {
  /// A mark at [day] that says [text].
  const LedgerChartMark(this.day, this.text, {this.below = false});

  /// The day of the month; in [LedgerMonthBars], the index of a bar.
  final int day;

  /// The text.
  final String text;

  /// Whether the text is below the point.
  final bool below;
}

/// A note above a point of a chart. Text between `**` is darker.
///
/// ```dart
/// LedgerChartNote(0, '**Rent**\n\$1,150.00 · Nov 1', lift: 40, deskLift: 46, deskText: '**Rent** \$1,150.00 · Nov 1')
/// ```
class LedgerChartNote {
  /// A note at the point [index].
  const LedgerChartNote(
    this.index,
    this.text, {
    required this.lift,
    double? deskLift,
    String? deskText,
  }) : deskLift = deskLift ?? lift,
       deskText = deskText ?? text;

  /// The point it belongs to.
  final int index;

  /// The text on a phone.
  final String text;

  /// How far above the point it is on a phone.
  final double lift;

  /// How far above the point it is from 1024 wide.
  final double deskLift;

  /// The text from 1024 wide.
  final String deskText;
}

class _Engraving extends CustomPainter {
  _Engraving(this.ops);

  final List<void Function(Canvas canvas)> ops;

  @override
  void paint(Canvas canvas, Size size) {
    for (final op in ops) {
      op(canvas);
    }
  }

  @override
  bool shouldRepaint(_Engraving old) => true;
}

// Each chart's source parameters, per width class: the plot's aspect
// (height over width), its scale's gutter, the hatch's pitch and stroke.
typedef _Spec = ({double w, double h, double gut, double hatch, double sw});

/// The texts of a chart, always written from left to right.
Widget _words(
  Widget Function(TextAlign? align) words, {
  bool toPoint = false,
}) => Builder(
  builder: (context) {
    final mirrored = Directionality.of(context) == TextDirection.rtl;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: words(
        toPoint ? (mirrored ? TextAlign.left : TextAlign.right) : null,
      ),
    );
  },
);

LedgerPlotLabel _scaleLabel(
  LedgerThemeData t,
  bool wide,
  double y,
  Widget text,
) => LedgerPlotLabel(
  right: 0,
  top: y,
  shift: const Offset(0, -1),
  // On the paper, so a line that runs under a figure grown with a large
  // text (a projection's drop at the plot's end) breaks round it.
  child: Padding(
    padding: const EdgeInsets.only(bottom: LedgerSpacing.s2),
    child: ColoredBox(
      color: t.background,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: _scaleKnock),
        child: _words(
          (_) => ledgerText(text, softWrap: false, style: t.plotScale(wide)),
        ),
      ),
    ),
  ),
);

// The paper a scale's figure keeps clear before it.
const double _scaleKnock = 3;

LedgerPlotLabel _budgetLabel(
  LedgerThemeData t,
  bool wide,
  double y,
  Widget text,
) => LedgerPlotLabel(
  left: 0,
  top: y,
  shift: const Offset(0, -1),
  child: Padding(
    padding: const EdgeInsets.only(bottom: LedgerSpacing.s2),
    child: _words(
      (_) => ledgerText(
        text,
        softWrap: false,
        style: t.plotScale(wide).medium.tracked(.02).colored(t.textPrimary),
      ),
    ),
  ),
);

LedgerPlotLabel _pointLabel(
  LedgerThemeData t,
  Offset at,
  Widget text, {
  bool end = false,
  bool focused = false,
}) => LedgerPlotLabel(
  left: at.dx,
  top: at.dy,
  shift: end ? const Offset(-1, -1) : const Offset(-1, -.5),
  // On the paper, as a note is: the line it names may run close by it
  // ("Today" beside a falling line), and breaks round the words.
  child: Padding(
    padding: EdgeInsetsDirectional.only(
      end: end ? LedgerSpacing.s8 : 14 - _scaleKnock,
    ),
    child: ColoredBox(
      color: t.background,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: _scaleKnock,
          end: end ? 0 : _scaleKnock,
        ),
        child: _ruled(
          t,
          _words(
            (align) => ledgerText(
              text,
              softWrap: false,
              textAlign: align,
              style: t.plotPoint,
            ),
            toPoint: end,
          ),
          focused,
        ),
      ),
    ),
  ),
);

LedgerPlotLabel _noteLabel(
  LedgerThemeData t,
  Offset at,
  double lift,
  String text,
) => LedgerPlotLabel(
  left: at.dx,
  top: at.dy - lift,
  child: Container(
    height: lift,
    padding: const EdgeInsetsDirectional.only(start: LedgerSpacing.s8),
    alignment: AlignmentDirectional.topStart,
    decoration: BoxDecoration(
      border: BorderDirectional(start: BorderSide(color: t.textPrimary)),
    ),
    child: ColoredBox(
      color: t.background,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          end: LedgerSpacing.s4,
          bottom: LedgerLayout.hairline,
        ),
        child: _words(
          (_) => ledgerPlotText(Text(text), t.plotNote, t.textPrimary),
        ),
      ),
    ),
  ),
);

LedgerPlotLabel _markLabel(
  LedgerThemeData t,
  double x,
  double y,
  String text, {
  bool below = false,
  bool end = false,
  bool focused = false,
}) => below
    ? LedgerPlotLabel(
        left: x,
        top: y + 6,
        shift: const Offset(-.5, 0),
        child: ColoredBox(
          color: t.background,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: LedgerSpacing.s4,
              vertical: LedgerLayout.hairline,
            ),
            child: _ruled(
              t,
              _words(
                (_) => ledgerText(
                  Text(text),
                  softWrap: false,
                  style: t.plotMark.colored(t.textSecondary),
                ),
              ),
              focused,
            ),
          ),
        ),
      )
    : LedgerPlotLabel(
        left: x,
        top: y,
        shift: end ? const Offset(-1, -1) : const Offset(-.5, -1),
        child: Padding(
          padding: const EdgeInsets.only(bottom: LedgerSpacing.s8),
          // The rule kept in the room over the mark, clear of it.
          child: _ruled(
            t,
            _words((_) => Text(text, softWrap: false, style: t.plotMark)),
            focused,
            lift: 3,
          ),
        ),
      );

/// The days written below a chart: every seventh one, today and the last.
List<LedgerRulerMark> _dayRuler(
  BuildContext context,
  double Function(int day) x,
  int days,
  int today,
  bool wide,
  DateTime month,
) => [
  for (final day in [1, 8, 15, 22, today, days])
    if (!(day == 22 && today - day < 4))
      (
        text: day == today
            ? (wide
                  ? RawWidgetsLocalizations.of(context).currentDateLabel
                  : RawWidgetsLocalizations.of(context).formatFigure(day))
            : _rulerDay(context, month, day),
        x: day == 1 ? 0 : x(day),
        first: day == 1 && day != today,
        today: day == today,
      ),
];

/// A day as it is written below a chart; the first one has its month.
String _rulerDay(BuildContext context, DateTime month, int day) {
  final words = RawWidgetsLocalizations.of(context);
  return day == 1
      ? words.formatShortMonthDay(DateTime(month.year, month.month))
      : words.formatFigure(day);
}

/// A chart with its days below it.
class _WithRuler extends StatelessWidget {
  const _WithRuler({required this.plot, required this.ruler});

  final Widget plot;
  final List<LedgerRulerMark> Function(double width, bool wide) ruler;

  @override
  Widget build(BuildContext context) {
    final wide = LedgerLayout.isWide(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          plot,
          // The chart says its days itself, as it is stepped through.
          ExcludeSemantics(
            child: LedgerDayRulerLabels(
              marks: ruler(box.maxWidth, wide),
              width: box.maxWidth,
            ),
          ),
        ],
      ),
    );
  }
}

/// A number as a screen reader reads it.
String _figure(BuildContext context, double v) {
  final words = RawWidgetsLocalizations.of(context);
  return v == v.roundToDouble()
      ? words.formatFigure(v.toInt())
      : words.formatFigure(v, fractionDigits: 2);
}

/// A chart whose points can be picked with a mouse, a finger or the arrow keys.
Widget _pickable(
  BuildContext context, {
  required String label,
  required String? summary,
  required List<double> values,
  required RawChartXAxis xAxis,
  required double phoneAspect,
  required double deskAspect,
  required double? height,
  required EdgeInsets Function(Size size, bool wide) inset,
  required LedgerPlotParts Function(
    Size size,
    bool wide,
    int? picked,
    int? focusAt,
  )
  draw,
  double firstX = 0,
  List<double>? xs,
  List<String>? categories,
  String Function(double x)? formatX,
}) {
  final wide = LedgerLayout.isWide(context);
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth.isFinite ? box.maxWidth : _plotFallbackWidth;
      final h = height ?? w * (wide ? deskAspect : phoneAspect);
      final room = inset(Size(w, h), wide);
      return SizedBox(
        width: w,
        height: h,
        child: RawChart(
          onShowTable: LedgerChartShowTable.of(context),
          semanticLabel: label,
          semanticSummary: summary,
          series: [_seriesOf(label, values, firstX: firstX, xs: xs)],
          xAxis: xAxis,
          categories: categories,
          yIncludesZero: false,
          formatX: formatX,
          formatY: (v) => _figure(context, v),
          // The room is the drawing's, left to right: mirrored with it.
          padding: rtl
              ? EdgeInsets.fromLTRB(
                  room.right,
                  room.top,
                  room.left,
                  room.bottom,
                )
              : room,
          builder: (context, chart) {
            final picked = chart.active?.index;
            final focusAt = chart.states.contains(WidgetState.focused)
                ? picked ?? 0
                : null;
            return LedgerPlot(
              phoneAspect: phoneAspect,
              deskAspect: deskAspect,
              height: h,
              draw: (size, wide) => draw(size, wide, picked, focusAt),
            );
          },
        ),
      );
    },
  );
}

/// A day of [month] as a screen reader reads it.
String Function(double x) _dayWords(BuildContext context, DateTime month) =>
    (x) =>
        RawWidgetsLocalizations.of(context)
            .formatShortMonthDay(DateTime(month.year, month.month, x.round()));

/// The space around the days of a chart.
EdgeInsets _dayInset(Size size, double gutter, int days, int count) {
  final wp = size.width - gutter;
  return EdgeInsets.only(
    left: wp / days,
    right: math.max(0, size.width - count / days * wp),
  );
}

/// Paints the point that is picked.
void _pickedPoint(Canvas c, Offset p, double yb, Color ink, Color paper) {
  ledgerDrop(c, p, Offset(p.dx, yb), ink, width: .8);
  ledgerRing(c, p, ink, paper, radius: 3.6, width: 1.5);
}

/// [text], underlined while its point has the focus.
Widget _ruled(LedgerThemeData t, Widget text, bool on, {double lift = 0}) => on
    ? LedgerFocusRing(
        borderRadius: BorderRadius.zero,
        color: t.textPrimary,
        insets: EdgeInsets.only(bottom: lift),
        child: text,
      )
    : text;

/// The values as a series of ui_core's chart.
RawChartSeries _seriesOf(
  String label,
  List<double> values, {
  double firstX = 0,
  List<double>? xs,
}) => RawChartSeries(
  label: label,
  points: [
    for (var i = 0; i < values.length; i++)
      RawChartPoint(xs?[i] ?? firstX + i, values[i]),
  ],
);

/// [chart] with the table of its [values].
Widget _tabled(
  BuildContext context, {
  required bool toggle,
  required String? header,
  required String label,
  required List<double> values,
  required RawChartXAxis xAxis,
  required Widget chart,
  double firstX = 0,
  List<double>? xs,
  List<String>? categories,
  String Function(double x)? formatX,
}) => LedgerChartWithTable(
  toggle: toggle,
  chart: chart,
  table: () => RawChartTable(
    series: [_seriesOf(label, values, firstX: firstX, xs: xs)],
    xAxis: xAxis,
    categories: categories,
    formatX: formatX,
    formatY: (v) => _figure(context, v),
    xHeader: header ?? '',
    semanticLabel: label,
    cellBuilder: ledgerChartTableCell,
  ),
);

// How near the plot's start a figure over its point stands from the point
// on, not centred on it.
const double _figureRoom = 40;

// A plot's width with no bound, as LedgerPlot takes it.
const double _plotFallbackWidth = 342;

/// What someone owns over time, as a line with an area below it.
///
/// ```dart
/// LedgerNetWorthChart(values: const [61.4, 62.9, 78.18], low: 56, high: 82, grid: const [LedgerGridLine(80, '80k')], endLabel: Text('Oct 78.18k'))
/// ```
class LedgerNetWorthChart extends StatelessWidget {
  /// A chart of [values] between [low] and [high].
  const LedgerNetWorthChart({
    required this.values,
    required this.low,
    required this.high,
    required this.grid,
    required this.endLabel,
    this.months,
    this.height,
    this.semanticLabel,
    this.style,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(height == null || height > 0);

  /// The value at the end of each month; the last one is today's.
  final List<double> values;

  /// The value at the bottom of the chart.
  final double low;

  /// The value at the top of the chart.
  final double high;

  /// The dotted lines across, with their values.
  final List<LedgerGridLine> grid;

  /// The text beside the last point.
  final Widget endLabel;

  /// The text below each point, such as its month; an empty one shows nothing.
  final List<String>? months;

  /// The height; null follows the width.
  final double? height;

  /// {@template ledger.chartLabel}
  /// The name for a screen reader.
  /// {@endtemplate}
  /// Null takes [LedgerLocalizations.netWorthChart].
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 168, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 330, gut: 36, hatch: 3.5, sw: .65);

  /// Its style, over [LedgerComponentThemes.chart]. `foregroundColor` is the
  /// colour of its lines and `backgroundColor` what they are on: on a card,
  /// give the card's.
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double>('values', values))
      ..add(DoubleProperty('low', low))
      ..add(DoubleProperty('high', high))
      ..add(IterableProperty<LedgerGridLine>('grid', grid))
      ..add(ledgerSlotProperty('endLabel', endLabel))
      ..add(IterableProperty<String>('months', months, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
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

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final s = wide ? _desk : _phone;
    return _tabled(
      context,
      toggle: showTableToggle,
      header: labelHeader,
      label: semanticLabel ?? LedgerLocalizations.of(context).netWorthChart,
      values: values,
      xAxis: RawChartXAxis.band,
      categories: months?.length == values.length ? months : null,
      chart: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _pickable(
            context,
            label:
                semanticLabel ?? LedgerLocalizations.of(context).netWorthChart,
            summary: ledgerTextOf(endLabel),
            values: values,
            xAxis: RawChartXAxis.band,
            categories: months?.length == values.length ? months : null,
            phoneAspect: _phone.h / _phone.w,
            deskAspect: _desk.h / _desk.w,
            height: height,
            // The points stand in the slots before the scale's gutter.
            inset: (size, wide) =>
                EdgeInsets.only(right: (wide ? _desk : _phone).gut),
            draw: (size, wide, picked, focusAt) =>
                _draw(context, t, size, wide ? _desk : _phone, picked, focusAt),
          ),
          if (months case final keys?)
            ExcludeSemantics(
              child: LedgerMonthKeys(
                keys: keys,
                gutter: s.gut,
                now: keys.length - 1,
              ),
            ),
        ],
      ),
    );
  }

  LedgerPlotParts _draw(
    BuildContext context,
    LedgerThemeData t,
    Size size,
    _Spec s,
    int? picked,
    int? focusAt,
  ) {
    // The point picked, or the one the keys' focus is on.
    final lit = picked ?? focusAt;
    final ruled = focusAt != null;
    final w = size.width, h = size.height;
    const top = 6.0;
    final wp = w - s.gut, yb = h - 5.5;
    double x(int i) => (i + .5) * wp / values.length;
    double y(double v) => top + (high - v) / (high - low) * (yb - top);
    final pts = [
      for (var i = 0; i < values.length; i++) Offset(x(i), y(values[i])),
    ];
    final area = ledgerEngravedArea(pts, top, yb, s.hatch);
    final ink = t.textPrimary, green = t.pace, paper = t.background;
    final last = pts.last;
    final ops = <void Function(Canvas)>[
      for (final g in grid) (c) => ledgerDotted(c, y(g.value), 0, w, ink),
      (c) => ledgerPaintArea(c, area, ledgerFade(ink, top, yb), ink, s.sw),
      (c) => ledgerDrop(c, last, Offset(last.dx, yb), green),
      (c) => ledgerStrokedLine(c, pts, ink, paper),
      for (final p in pts.take(pts.length - 1))
        (c) => ledgerRing(c, p, ink, paper),
      (c) => ledgerNowMark(c, last, green, paper),
      (c) => c
        ..drawLine(Offset(0, yb), Offset(w, yb), ledgerStroke(ink, 1))
        ..drawLine(
          Offset(0, h - 1.5),
          Offset(w, h - 1.5),
          ledgerStroke(ink, .6),
        ),
      if (lit case final i? when i < pts.length - 1)
        (c) => _pickedPoint(c, pts[i], yb, ink, paper),
    ];
    final wide = s.w == _desk.w;
    return (
      painter: _Engraving(ops),
      labels: [
        for (final g in [...grid]..sort((a, b) => b.value.compareTo(a.value)))
          _scaleLabel(t, wide, y(g.value), Text(g.label)),
        _pointLabel(t, last, endLabel, focused: ruled && lit == pts.length - 1),
        if (lit case final i? when i < pts.length - 1)
          _pointLabel(
            t,
            pts[i],
            Text(_figure(context, values[i])),
            focused: ruled,
          ),
      ],
    );
  }
}

/// How the spending of a month adds up, beside the budget.
///
/// A dashed line shows an even spending over the month.
///
/// ```dart
/// LedgerCumulativeChart(cumulative: spent, budget: 2700, days: 31, high: 3000, grid: grid, budgetLabel: Text('Budget \$2,700'), month: DateTime(2026, 10))
/// ```
class LedgerCumulativeChart extends StatelessWidget {
  /// A chart of [cumulative] beside [budget].
  const LedgerCumulativeChart({
    required this.cumulative,
    required this.budget,
    required this.days,
    required this.high,
    required this.grid,
    required this.budgetLabel,
    this.note,
    required this.month,
    this.height,
    this.semanticLabel,
    this.style,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(days >= 1),
       assert(height == null || height > 0);

  /// What was spent by the end of each day, up to today.
  final List<double> cumulative;

  /// The budget of the month.
  final double budget;

  /// How many days the month has.
  final int days;

  /// The value at the top of the chart.
  final double high;

  /// The dotted lines across, with their values.
  final List<LedgerGridLine> grid;

  /// The text at the line of the budget.
  final Widget budgetLabel;

  /// A note at one of the days.
  final LedgerChartNote? note;

  /// The month it shows; the day is not used.
  final DateTime month;

  /// The height; null follows the width.
  final double? height;

  /// {@macro ledger.chartLabel} Null takes
  /// [LedgerLocalizations.cumulativeChart].
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 248, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 392, gut: 40, hatch: 3.6, sw: .7);

  /// Its style, over [LedgerComponentThemes.chart]. `foregroundColor` is the
  /// colour of its lines and `backgroundColor` what they are on: on a card,
  /// give the card's.
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double>('cumulative', cumulative))
      ..add(DoubleProperty('budget', budget))
      ..add(IntProperty('days', days))
      ..add(DoubleProperty('high', high))
      ..add(IterableProperty<LedgerGridLine>('grid', grid))
      ..add(ledgerSlotProperty('budgetLabel', budgetLabel))
      ..add(
        DiagnosticsProperty<LedgerChartNote>('note', note, defaultValue: null),
      )
      ..add(DiagnosticsProperty<DateTime>('month', month))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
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

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) {
    final t = context.ledgerTheme;
    final today = cumulative.length;
    return _tabled(
      context,
      toggle: showTableToggle,
      header: labelHeader,
      label: semanticLabel ?? LedgerLocalizations.of(context).cumulativeChart,
      values: cumulative,
      xAxis: RawChartXAxis.linear,
      firstX: 1,
      formatX: _dayWords(context, month),
      chart: _WithRuler(
        plot: _pickable(
          context,
          label:
              semanticLabel ?? LedgerLocalizations.of(context).cumulativeChart,
          summary: ledgerTextOf(budgetLabel),
          values: cumulative,
          xAxis: RawChartXAxis.linear,
          firstX: 1,
          formatX: _dayWords(context, month),
          phoneAspect: _phone.h / _phone.w,
          deskAspect: _desk.h / _desk.w,
          height: height,
          inset: (size, wide) => _dayInset(
            size,
            (wide ? _desk : _phone).gut,
            days,
            cumulative.length,
          ),
          draw: (size, wide, picked, focusAt) =>
              _draw(context, t, size, wide, picked, focusAt),
        ),
        ruler: (width, wide) {
          final wp = width - (wide ? _desk : _phone).gut;
          return _dayRuler(
            context,
            (d) => d / days * wp,
            days,
            today,
            wide,
            month,
          );
        },
      ),
    );
  }

  LedgerPlotParts _draw(
    BuildContext context,
    LedgerThemeData t,
    Size size,
    bool wide,
    int? picked,
    int? focusAt,
  ) {
    // The point picked, or the one the keys' focus is on.
    final lit = picked ?? focusAt;
    final ruled = focusAt != null;
    final s = wide ? _desk : _phone;
    final w = size.width, h = size.height;
    const top = 4.0;
    final wp = w - s.gut, yb = h - 14;
    final today = cumulative.length;
    double x(int d) => d / days * wp;
    double y(double v) => top + (high - v) / high * (yb - top);
    final pts = [
      Offset(x(0), y(0)),
      for (var d = 0; d < cumulative.length; d++)
        Offset(x(d + 1), y(cumulative[d])),
    ];
    final ink = t.textPrimary, green = t.pace, paper = t.background;
    final area = ledgerEngravedArea(pts, top, yb, s.hatch);
    final last = pts.last, first = pts[1];
    final ops = <void Function(Canvas)>[
      for (final g in grid) (c) => ledgerDotted(c, y(g.value), 0, w, ink),
      (c) => ledgerAhead(c, Rect.fromLTRB(x(today), top, x(days), yb), ink),
      (c) => ledgerDoubleRule(c, y(budget), 0, w, ink),
      (c) => ledgerPaintArea(
        c,
        area,
        ledgerFade(ink, y(budget), yb, a1: .12),
        ink,
        s.sw,
      ),
      (c) {
        final from = Offset(x(0), y(0)), to = Offset(x(days), y(budget));
        c.drawLine(from, to, ledgerStroke(paper, 4.5));
        c.drawPath(
          ledgerDashed(
            Path()
              ..moveTo(from.dx, from.dy)
              ..lineTo(to.dx, to.dy),
            const [5, 3],
          ),
          ledgerStroke(green, 1.4),
        );
      },
      (c) => ledgerStrokedLine(c, pts, ink, paper),
      (c) => ledgerDrop(
        c,
        Offset(last.dx, top),
        Offset(last.dx, yb),
        ink,
        width: .8,
      ),
      (c) => c
        ..drawCircle(last, 4.2, Paint()..color = ink)
        ..drawCircle(last, 4.2, ledgerStroke(paper, 1.5)),
      (c) => ledgerRing(c, first, ink, paper, radius: 2.6),
      (c) => c.drawLine(Offset(0, yb), Offset(wp, yb), ledgerStroke(ink, 1)),
      (c) => ledgerRulerTicks(c, x, yb, days, today, ink),
      if (lit case final i? when i < cumulative.length)
        (c) => _pickedPoint(c, pts[i + 1], yb, ink, paper),
    ];
    final labels = [
      if (lit case final i? when i < cumulative.length)
        _pointLabel(
          t,
          pts[i + 1],
          Text(_figure(context, cumulative[i])),
          focused: ruled,
        ),
      for (final g in [...grid]..sort((a, b) => b.value.compareTo(a.value)))
        _scaleLabel(t, wide, y(g.value), Text(g.label)),
      _budgetLabel(t, wide, y(budget) - 3, budgetLabel),
      if (note case final n?)
        _noteLabel(
          t,
          first,
          wide ? n.deskLift : n.lift,
          wide ? n.deskText : n.text,
        ),
    ];
    return (painter: _Engraving(ops), labels: labels);
  }
}

/// What was spent on each day of a month, as bars.
///
/// ```dart
/// LedgerDayBars(values: daily, days: 31, cap: 190, grid: grid, month: DateTime(2026, 10))
/// ```
class LedgerDayBars extends StatelessWidget {
  /// A chart with a bar for each of [values].
  const LedgerDayBars({
    required this.values,
    required this.days,
    this.cap,
    this.capLabels = const {},
    this.marks = const [],
    this.grid = const [],
    this.phoneGrid,
    this.high,
    this.tone = LedgerGaugeTone.ink,
    required this.month,
    this.height,
    this.deskHeight,
    this.semanticLabel,
    this.style,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(days >= 1),
       assert(height == null || height > 0);

  /// What was spent on each day, up to today.
  final List<double> values;

  /// How many days the month has.
  final int days;

  /// The value above which a bar is cut short; null cuts none.
  final double? cap;

  /// The text at a bar that is cut short, by its day. Text between `**` is
  /// darker.
  final Map<int, String> capLabels;

  /// Marks at the top, such as paydays.
  final List<LedgerChartMark> marks;

  /// The dotted lines across, with their values.
  final List<LedgerGridLine> grid;

  /// Those lines on a phone; null shows only the top one of [grid].
  final List<LedgerGridLine>? phoneGrid;

  /// The value at the top of the chart; null takes [cap] or the highest bar.
  final double? high;

  /// The colour of the bars.
  final LedgerGaugeTone tone;

  /// The month it shows; the day is not used.
  final DateTime month;

  /// The height on a phone; null follows the width.
  final double? height;

  /// The height from 1024 wide; null follows the width.
  final double? deskHeight;

  /// {@macro ledger.chartLabel} Null takes [LedgerLocalizations.dayBars].
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 132, gut: 30, hatch: 2.6, sw: .6);
  static const _Spec _desk = (w: 712, h: 236, gut: 40, hatch: 3.0, sw: .6);

  /// Its style, over [LedgerComponentThemes.chart]. `foregroundColor` is the
  /// colour of its lines and `backgroundColor` what they are on: on a card,
  /// give the card's.
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double>('values', values))
      ..add(IntProperty('days', days))
      ..add(DoubleProperty('cap', cap, defaultValue: null))
      ..add(DiagnosticsProperty<Map<int, String>>('capLabels', capLabels))
      ..add(IterableProperty<LedgerChartMark>('marks', marks))
      ..add(IterableProperty<LedgerGridLine>('grid', grid))
      ..add(
        IterableProperty<LedgerGridLine>(
          'phoneGrid',
          phoneGrid,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(EnumProperty<LedgerGaugeTone>('tone', tone))
      ..add(DiagnosticsProperty<DateTime>('month', month))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('deskHeight', deskHeight, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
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

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final today = values.length;
    return _tabled(
      context,
      toggle: showTableToggle,
      header: labelHeader,
      label: semanticLabel ?? LedgerLocalizations.of(context).dayBars,
      values: values,
      xAxis: RawChartXAxis.linear,
      firstX: 1,
      formatX: _dayWords(context, month),
      chart: _WithRuler(
        plot: _pickable(
          context,
          label: semanticLabel ?? LedgerLocalizations.of(context).dayBars,
          summary: null,
          values: values,
          xAxis: RawChartXAxis.linear,
          firstX: 1,
          formatX: _dayWords(context, month),
          phoneAspect: _phone.h / _phone.w,
          deskAspect: _desk.h / _desk.w,
          height: wide ? deskHeight : height,
          // Each day's bar stands in the middle of its slot.
          inset: (size, wide) {
            final slot = (size.width - (wide ? _desk : _phone).gut) / days;
            return EdgeInsets.only(
              left: slot / 2,
              right: math.max(0, size.width - (values.length - .5) * slot),
            );
          },
          draw: (size, wide, picked, focusAt) =>
              _draw(context, t, size, wide, picked, focusAt),
        ),
        ruler: (width, wide) {
          final slot = (width - (wide ? _desk : _phone).gut) / days;
          return _dayRuler(
            context,
            (d) => d * slot - slot / 2,
            days,
            today,
            wide,
            month,
          );
        },
      ),
    );
  }

  LedgerPlotParts _draw(
    BuildContext context,
    LedgerThemeData t,
    Size size,
    bool wide,
    int? picked,
    int? focusAt,
  ) {
    // The point picked, or the one the keys' focus is on.
    final lit = picked ?? focusAt;
    final ruled = focusAt != null;
    final s = wide ? _desk : _phone;
    final w = size.width, h = size.height;
    const top = 6.0;
    final wp = w - s.gut, yb = h - 14;
    final today = values.length;
    final hi = high ?? cap ?? values.reduce(math.max) * 1.12;
    final slot = wp / days;
    final bw = math.max(2.0, slot * .46);
    final lines = wide
        ? grid
        : phoneGrid ??
              (grid.isEmpty
                  ? const <LedgerGridLine>[]
                  : [grid.reduce((a, b) => a.value >= b.value ? a : b)]);
    double x(int d) => d * slot;
    double y(double v) => top + (hi - math.min(v, hi)) / hi * (yb - top);
    final ink = t.textPrimary, green = t.pace, paper = t.background;
    final color = tone == LedgerGaugeTone.accent ? green : ink;
    final ops = <void Function(Canvas)>[
      for (final g in lines) (c) => ledgerDotted(c, y(g.value), 0, w, ink),
      (c) => ledgerAhead(c, Rect.fromLTRB(x(today), top, x(days), yb), ink),
    ];
    final labels = <LedgerPlotLabel>[];
    for (final m in marks) {
      final cx = x(m.day - 1) + slot / 2;
      ops
        ..add(
          (c) => ledgerDrop(
            c,
            Offset(cx, top + 8),
            Offset(cx, yb),
            green,
            width: .9,
          ),
        )
        ..add(
          (c) => ledgerRing(
            c,
            Offset(cx, top + 4),
            green,
            paper,
            radius: 3.4,
            width: 1.3,
          ),
        );
      labels.add(_markLabel(t, cx, top + 4, m.text));
    }
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      final cx = x(i) + slot / 2;
      if (v <= 0) {
        // A day with nothing spent, picked: its figure on the ruler.
        if (i == lit) {
          labels.add(
            _markLabel(t, cx, yb - 2, _figure(context, v), focused: ruled),
          );
        }
        continue;
      }
      final x0 = cx - bw / 2, x1 = cx + bw / 2;
      var top0 = y(v);
      if (yb - top0 < 1.2) top0 = yb - 1.2;
      final bar = Rect.fromLTRB(x0, top0, x1, yb);
      final hatch = ledgerHatchRect(x0, top0, x1, yb, s.hatch);
      if (i == lit) {
        // The lit day solid, its figure over it.
        ops.add((c) => c.drawRect(bar, Paint()..color = color));
        labels.add(
          _markLabel(t, cx, top0 - 2, _figure(context, v), focused: ruled),
        );
      } else {
        ops
          ..add(
            (c) => c.drawPath(
              hatch,
              ledgerStroke(ledgerWithOpacity(color, .6), .6),
            ),
          )
          ..add((c) => c.drawRect(bar, ledgerStroke(color, .75)));
      }
      if (cap != null && v > cap!) {
        final yk = top + 14;
        for (final dy in const [0.0, 4.5]) {
          final a = Offset(x0 - 3, yk + dy + 2),
              b = Offset(x1 + 3, yk + dy - 2);
          ops.add(
            (c) => c
              ..drawLine(a, b, ledgerStroke(paper, 2.8))
              ..drawLine(a, b, ledgerStroke(color, .8)),
          );
        }
        if (capLabels[i + 1] case final words?) {
          labels.add(
            LedgerPlotLabel(
              left: x1 + 6,
              top: top + 14,
              // On the paper, a line it crosses (a payday's drop) breaking
              // round it clear of its descenders, not out of them.
              child: ColoredBox(
                color: paper,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    0,
                    1,
                    LedgerSpacing.s4,
                    LedgerSpacing.s4,
                  ),
                  child: _words(
                    (_) => ledgerPlotText(
                      Text(words),
                      t.plotCaption,
                      t.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
      }
    }
    ops
      ..add(
        (c) => c.drawLine(Offset(0, yb), Offset(wp, yb), ledgerStroke(ink, 1)),
      )
      // A tick under each bar's centre, where its day's label stands.
      ..add(
        (c) => ledgerRulerTicks(
          c,
          (d) => x(d - 1) + slot / 2,
          yb,
          days,
          today,
          ink,
          from: 1,
        ),
      );
    for (final g in lines) {
      labels.add(_scaleLabel(t, wide, y(g.value), Text(g.label)));
    }
    return (painter: _Engraving(ops), labels: labels);
  }
}

/// A balance over a month, as a line.
///
/// ```dart
/// LedgerMonthLine(values: balance, start: 2479.82, days: 31, low: 0, high: 7400, grid: grid, endLabel: Text('\$6,248.30'), month: DateTime(2026, 10))
/// ```
class LedgerMonthLine extends StatelessWidget {
  /// A chart of [values] between [low] and [high].
  const LedgerMonthLine({
    required this.values,
    required this.start,
    required this.days,
    required this.low,
    required this.high,
    required this.grid,
    this.endLabel,
    this.marks = const [],
    this.endAbove = false,
    required this.month,
    this.height,
    this.deskHeight,
    this.semanticLabel,
    this.style,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(days >= 1),
       assert(height == null || height > 0);

  /// The balance at the end of each day, up to today.
  final List<double> values;

  /// The balance at the start of the month.
  final double start;

  /// How many days the month has.
  final int days;

  /// The value at the bottom of the chart.
  final double low;

  /// The value at the top of the chart.
  final double high;

  /// The dotted lines across, with their values.
  final List<LedgerGridLine> grid;

  /// The text beside today's point.
  final Widget? endLabel;

  /// Marks at days, such as a payday.
  final List<LedgerChartMark> marks;

  /// Whether the text of today is above its point.
  final bool endAbove;

  /// The month it shows; the day is not used.
  final DateTime month;

  /// The height on a phone; null follows the width.
  final double? height;

  /// The height from 1024 wide; null follows the width.
  final double? deskHeight;

  /// {@macro ledger.chartLabel} Null takes [LedgerLocalizations.monthLine].
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 196, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 300, gut: 40, hatch: 3.5, sw: .65);

  /// Its style, over [LedgerComponentThemes.chart]. `foregroundColor` is the
  /// colour of its lines and `backgroundColor` what they are on: on a card,
  /// give the card's.
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double>('values', values))
      ..add(DoubleProperty('start', start))
      ..add(IntProperty('days', days))
      ..add(DoubleProperty('low', low))
      ..add(DoubleProperty('high', high))
      ..add(IterableProperty<LedgerGridLine>('grid', grid))
      ..add(ledgerSlotProperty('endLabel', endLabel, defaultValue: null))
      ..add(IterableProperty<LedgerChartMark>('marks', marks))
      ..add(FlagProperty('endAbove', value: endAbove, ifTrue: 'endAbove'))
      ..add(DiagnosticsProperty<DateTime>('month', month))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('deskHeight', deskHeight, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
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

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final today = values.length;
    return _tabled(
      context,
      toggle: showTableToggle,
      header: labelHeader,
      label: semanticLabel ?? LedgerLocalizations.of(context).monthLine,
      values: values,
      xAxis: RawChartXAxis.linear,
      firstX: 1,
      formatX: _dayWords(context, month),
      chart: _WithRuler(
        plot: _pickable(
          context,
          label: semanticLabel ?? LedgerLocalizations.of(context).monthLine,
          summary: ledgerTextOf(endLabel),
          values: values,
          xAxis: RawChartXAxis.linear,
          firstX: 1,
          formatX: _dayWords(context, month),
          phoneAspect: _phone.h / _phone.w,
          deskAspect: _desk.h / _desk.w,
          height: wide ? deskHeight : height,
          inset: (size, wide) =>
              _dayInset(size, (wide ? _desk : _phone).gut, days, values.length),
          draw: (size, wide, picked, focusAt) =>
              _draw(context, t, size, wide, picked, focusAt),
        ),
        ruler: (width, wide) {
          final wp = width - (wide ? _desk : _phone).gut;
          return _dayRuler(
            context,
            (d) => d / days * wp,
            days,
            today,
            wide,
            month,
          );
        },
      ),
    );
  }

  LedgerPlotParts _draw(
    BuildContext context,
    LedgerThemeData t,
    Size size,
    bool wide,
    int? picked,
    int? focusAt,
  ) {
    // The point picked, or the one the keys' focus is on.
    final lit = picked ?? focusAt;
    final ruled = focusAt != null;
    final s = wide ? _desk : _phone;
    final w = size.width, h = size.height;
    const top = 10.0;
    final wp = w - s.gut, yb = h - 14;
    final today = values.length;
    double x(int d) => d / days * wp;
    double y(double v) => top + (high - v) / (high - low) * (yb - top);
    final pts = [
      Offset(x(0), y(start)),
      for (var d = 0; d < values.length; d++) Offset(x(d + 1), y(values[d])),
    ];
    final ink = t.textPrimary, green = t.pace, paper = t.background;
    final area = ledgerEngravedArea(pts, top, yb, s.hatch);
    final last = pts.last;
    final ops = <void Function(Canvas)>[
      for (final g in grid) (c) => ledgerDotted(c, y(g.value), 0, w, ink),
      (c) => ledgerAhead(c, Rect.fromLTRB(x(today), top, x(days), yb), ink),
      (c) => ledgerPaintArea(
        c,
        area,
        ledgerFade(ink, top, yb, a1: .12),
        ink,
        s.sw,
      ),
      (c) => ledgerStrokedLine(c, pts, ink, paper),
    ];
    final labels = <LedgerPlotLabel>[];
    for (final m in marks) {
      final p = pts[m.day];
      ops.add(
        m.below
            ? (c) => ledgerRing(c, p, ink, paper, radius: 2.6)
            : (c) => ledgerRing(c, p, green, paper, radius: 3, width: 1.3),
      );
      labels.add(
        _markLabel(t, p.dx, p.dy + (m.below ? 4 : -4), m.text, below: m.below),
      );
    }
    ops
      ..add((c) => ledgerDrop(c, last, Offset(last.dx, yb), green))
      ..add((c) => ledgerNowMark(c, last, green, paper))
      ..add(
        (c) => c.drawLine(Offset(0, yb), Offset(wp, yb), ledgerStroke(ink, 1)),
      )
      ..add((c) => ledgerRulerTicks(c, x, yb, days, today, ink));
    // A lit day's point, ringed and dropped, its figure beside it (the
    // last one's words are the end's own, when it has them).
    if (lit case final i?
        when i < values.length &&
            !(i == values.length - 1 && endLabel != null)) {
      ops.add((c) => _pickedPoint(c, pts[i + 1], yb, ink, paper));
      labels.add(
        _pointLabel(
          t,
          pts[i + 1],
          Text(_figure(context, values[i])),
          focused: ruled,
        ),
      );
    }
    for (final g in [...grid]..sort((a, b) => b.value.compareTo(a.value))) {
      labels.add(_scaleLabel(t, wide, y(g.value), Text(g.label)));
    }
    if (endLabel case final words?) {
      labels.add(
        endAbove
            ? _pointLabel(
                t,
                Offset(last.dx, last.dy - 9),
                words,
                end: true,
                focused: ruled && lit == values.length - 1,
              )
            : _pointLabel(
                t,
                last,
                words,
                focused: ruled && lit == values.length - 1,
              ),
      );
    }
    return (painter: _Engraving(ops), labels: labels);
  }
}

/// A bracket over some of the bars of a [LedgerMonthBars].
///
/// ```dart
/// LedgerChartBracket(2, 11, '2026 to date **\$667.75**')
/// ```
class LedgerChartBracket {
  /// A bracket from [first] to [last] that says [text].
  const LedgerChartBracket(this.first, this.last, this.text);

  /// The index of its first bar.
  final int first;

  /// The index of its last bar.
  final int last;

  /// The text. Text between `**` is darker.
  final String text;
}

/// An amount for each month, as bars. The last bar is filled.
///
/// ```dart
/// LedgerMonthBars(values: interest, bracket: const LedgerChartBracket(2, 11, '2026 to date **\$667.75**'), marks: const [LedgerChartMark(11, '+\$73.42')])
/// ```
class LedgerMonthBars extends StatelessWidget {
  /// A chart with a bar for each of [values].
  const LedgerMonthBars({
    required this.values,
    this.bracket,
    this.marks = const [],
    this.tone = LedgerGaugeTone.accent,
    this.high,
    this.months,
    this.height,
    this.semanticLabel,
    this.style,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(height == null || height > 0);

  /// The amount of each month, the latest last.
  final List<double> values;

  /// A bracket over some of the bars.
  final LedgerChartBracket? bracket;

  /// Texts above bars; [LedgerChartMark.day] is the index of the bar.
  final List<LedgerChartMark> marks;

  /// The colour of the bars.
  final LedgerGaugeTone tone;

  /// The value at the top of the chart; null takes the highest bar.
  final double? high;

  /// The text below each bar.
  final List<String>? months;

  /// The height; null follows the width.
  final double? height;

  /// {@macro ledger.chartLabel} Null takes [LedgerLocalizations.monthBars].
  final String? semanticLabel;

  static const _phone = (w: 342.0, h: 164.0, top: 58.0, hatch: 2.6);
  static const _desk = (w: 712.0, h: 240.0, top: 64.0, hatch: 3.0);

  /// Its style, over [LedgerComponentThemes.chart]. `foregroundColor` is the
  /// colour of its lines and `backgroundColor` what they are on: on a card,
  /// give the card's.
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double>('values', values))
      ..add(
        DiagnosticsProperty<LedgerChartBracket>(
          'bracket',
          bracket,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<LedgerChartMark>('marks', marks))
      ..add(EnumProperty<LedgerGaugeTone>('tone', tone))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(IterableProperty<String>('months', months, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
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

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) {
    assert(
      marks.every((m) => m.day >= 0 && m.day < values.length),
      "a mark's day is one of the bars",
    );
    assert(
      bracket == null ||
          (bracket!.first >= 0 &&
              bracket!.first <= bracket!.last &&
              bracket!.last < values.length),
      "the bracket's first and last are bars, in order",
    );
    final t = context.ledgerTheme;
    return _tabled(
      context,
      toggle: showTableToggle,
      header: labelHeader,
      label: semanticLabel ?? LedgerLocalizations.of(context).monthBars,
      values: values,
      xAxis: RawChartXAxis.band,
      categories: months?.length == values.length ? months : null,
      chart: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _pickable(
            context,
            label: semanticLabel ?? LedgerLocalizations.of(context).monthBars,
            summary: null,
            values: values,
            xAxis: RawChartXAxis.band,
            categories: months?.length == values.length ? months : null,
            phoneAspect: _phone.h / _phone.w,
            deskAspect: _desk.h / _desk.w,
            height: height,
            inset: (size, wide) => EdgeInsets.zero,
            draw: (size, wide, picked, focusAt) =>
                _draw(context, t, size, wide, picked, focusAt),
          ),
          if (months case final keys?)
            ExcludeSemantics(
              child: LedgerMonthKeys(keys: keys, now: keys.length - 1),
            ),
        ],
      ),
    );
  }

  LedgerPlotParts _draw(
    BuildContext context,
    LedgerThemeData t,
    Size size,
    bool wide,
    int? picked,
    int? focusAt,
  ) {
    // The point picked, or the one the keys' focus is on.
    final lit = picked ?? focusAt;
    final ruled = focusAt != null;
    final s = wide ? _desk : _phone;
    final w = size.width, h = size.height;
    final n = values.length;
    final yb = h - 5.5, slot = w / n, bw = slot * .5;
    final hi = high ?? values.reduce(math.max) * 1.08;
    // Room over the bars for the bracket and the marks' words; with neither,
    // a line for the lit bar's figure.
    final mark = t.plotMark;
    final top = bracket != null || marks.isNotEmpty
        ? s.top
        : math.min(
            s.top,
            MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: LedgerPlot.labelTextScale)
                        .scale(mark.fontSize!) *
                    (mark.height ?? 1.3) +
                LedgerSpacing.s4,
          );
    double y(double v) => top + (hi - v) / hi * (yb - top);
    double cx(int i) => (i + .5) * slot;
    final ink = t.textPrimary;
    final color = tone == LedgerGaugeTone.accent ? t.pace : ink;
    final ops = <void Function(Canvas)>[];
    for (var i = 0; i < n; i++) {
      final x0 = cx(i) - bw / 2, y0 = y(values[i]);
      final bar = Rect.fromLTRB(x0, y0, x0 + bw, yb);
      // The latest, and the one lit, solid; the rest engraved.
      if (i == n - 1 || i == lit) {
        ops.add((c) => c.drawRect(bar, Paint()..color = color));
      } else {
        final hatch = ledgerHatchRect(x0, y0, x0 + bw, yb, s.hatch);
        ops
          ..add(
            (c) => c.drawPath(
              hatch,
              ledgerStroke(ledgerWithOpacity(color, .75), .6),
            ),
          )
          ..add((c) => c.drawRect(bar, ledgerStroke(color, .8)));
      }
    }
    final labels = <LedgerPlotLabel>[];
    if (bracket case final b?) {
      final x0 = cx(b.first) - bw / 2, x1 = cx(b.last) + bw / 2;
      final yk = top - 24;
      ops.add(
        (c) => c.drawPath(
          Path()
            ..moveTo(x0, yk + 5)
            ..lineTo(x0, yk)
            ..lineTo(x1, yk)
            ..lineTo(x1, yk + 5),
          ledgerStroke(ink, .8),
        ),
      );
      labels.add(
        LedgerPlotLabel(
          left: (x0 + x1) / 2,
          top: yk,
          shift: const Offset(-.5, -1),
          child: Padding(
            padding: const EdgeInsets.only(bottom: LedgerSpacing.s4),
            child: _words(
              (_) => ledgerPlotText(Text(b.text), t.plotCaption, t.textPrimary),
            ),
          ),
        ),
      );
    }
    for (final m in marks) {
      final i = m.day;
      labels.add(
        i == n - 1
            ? _markLabel(
                t,
                cx(i) + bw / 2,
                y(values[i]) - 2,
                m.text,
                end: true,
                focused: ruled && i == lit,
              )
            : _markLabel(
                t,
                cx(i),
                y(values[i]) - 2,
                m.text,
                focused: ruled && i == lit,
              ),
      );
    }
    // The lit bar's figure over it, unless a mark already words it.
    if (lit case final i? when i < n && marks.every((m) => m.day != i)) {
      labels.add(
        _markLabel(
          t,
          cx(i),
          y(values[i]) - 2,
          _figure(context, values[i]),
          focused: ruled,
        ),
      );
    }
    ops.add((c) => ledgerDoubleRule(c, yb + 3, 0, w, ink));
    return (painter: _Engraving(ops), labels: labels);
  }
}

/// The bills of a month added up as they fall due, as steps.
///
/// ```dart
/// LedgerStepTotal(steps: const [(1, 1150), (3, 35)], days: 30, high: 3000, grid: grid, month: DateTime(2026, 11))
/// ```
class LedgerStepTotal extends StatelessWidget {
  /// A chart of [steps] up to [high].
  const LedgerStepTotal({
    required this.steps,
    required this.days,
    required this.high,
    required this.grid,
    this.notes = const [],
    required this.month,
    this.height,
    this.semanticLabel,
    this.style,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(days >= 1),
       assert(height == null || height > 0);

  /// The day and the amount of each bill, by date.
  final List<(int, double)> steps;

  /// How many days the month has.
  final int days;

  /// The value at the top of the chart.
  final double high;

  /// The dotted lines across, with their values.
  final List<LedgerGridLine> grid;

  /// Notes at some of the steps.
  final List<LedgerChartNote> notes;

  /// The month it shows; the day is not used.
  final DateTime month;

  /// The height; null follows the width.
  final double? height;

  /// {@macro ledger.chartLabel} Null takes [LedgerLocalizations.stepTotal].
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 220, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 320, gut: 40, hatch: 3.5, sw: .65);

  /// Its style, over [LedgerComponentThemes.chart]. `foregroundColor` is the
  /// colour of its lines and `backgroundColor` what they are on: on a card,
  /// give the card's.
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<Object?>('steps', steps));
    properties
      ..add(IntProperty('days', days))
      ..add(DoubleProperty('high', high))
      ..add(IterableProperty<LedgerGridLine>('grid', grid))
      ..add(IterableProperty<LedgerChartNote>('notes', notes))
      ..add(DiagnosticsProperty<DateTime>('month', month))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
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

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) {
    final t = context.ledgerTheme;
    final label = semanticLabel ?? LedgerLocalizations.of(context).stepTotal;
    final formatX = _dayWords(context, month);
    // Each step's day and the total it steps up to.
    final xs = <double>[], totals = <double>[];
    var run = 0.0;
    for (final (day, a) in steps) {
      run += a;
      xs.add(day.toDouble());
      totals.add(run);
    }
    final Widget plot;
    if (steps.isEmpty) {
      plot = Semantics(
        label: label,
        excludeSemantics: true,
        child: LedgerPlot(
          phoneAspect: _phone.h / _phone.w,
          deskAspect: _desk.h / _desk.w,
          height: height,
          draw: (size, wide) => _draw(context, t, size, wide, null, null),
        ),
      );
    } else {
      final first = xs.reduce(math.min), last = xs.reduce(math.max);
      plot = _pickable(
        context,
        label: label,
        summary: null,
        values: totals,
        xs: xs,
        xAxis: RawChartXAxis.linear,
        formatX: formatX,
        phoneAspect: _phone.h / _phone.w,
        deskAspect: _desk.h / _desk.w,
        height: height,
        // Each step stands in the middle of its day's slot.
        inset: (size, wide) {
          final slot = (size.width - (wide ? _desk : _phone).gut) / days;
          return EdgeInsets.only(
            left: (first - .5) * slot,
            right: math.max(0, size.width - (last - .5) * slot),
          );
        },
        draw: (size, wide, picked, focusAt) =>
            _draw(context, t, size, wide, picked, focusAt),
      );
    }
    return _tabled(
      context,
      toggle: showTableToggle,
      header: labelHeader,
      label: label,
      values: totals,
      xs: xs,
      xAxis: RawChartXAxis.linear,
      formatX: formatX,
      chart: _WithRuler(
        plot: plot,
        ruler: (width, wide) {
          final slot = (width - (wide ? _desk : _phone).gut) / days;
          return [
            for (final day in [1, 8, 15, 22, days])
              (
                text: _rulerDay(context, month, day),
                x: day == 1 ? 0.0 : (day - 1) * slot + slot / 2,
                first: day == 1,
                today: false,
              ),
          ];
        },
      ),
    );
  }

  LedgerPlotParts _draw(
    BuildContext context,
    LedgerThemeData t,
    Size size,
    bool wide,
    int? picked,
    int? focusAt,
  ) {
    // The step picked, or the one the keys' focus is on.
    final lit = picked ?? focusAt;
    final ruled = focusAt != null;
    final s = wide ? _desk : _phone;
    final w = size.width, h = size.height;
    const top = 8.0;
    final wp = w - s.gut, yb = h - 14, slot = wp / days;
    double x(int d) => d * slot;
    double y(double v) => top + (high - v) / high * (yb - top);
    final pts = <Offset>[Offset(0, y(0))];
    final risers = <Offset>[];
    final runs = <double>[];
    var run = 0.0;
    for (final (day, a) in steps) {
      final sx = x(day - 1) + slot / 2;
      pts.add(Offset(sx, y(run)));
      run += a;
      pts.add(Offset(sx, y(run)));
      risers.add(Offset(sx, y(run)));
      runs.add(run);
    }
    pts.add(Offset(x(days), y(run)));
    // The risers nudged apart so the hatch has a function to follow.
    final fnPts = [
      for (var i = 0; i < pts.length; i++)
        Offset(pts[i].dx + (i.isEven && i > 0 ? .01 : 0), pts[i].dy),
    ];
    final ink = t.textPrimary, paper = t.background;
    final area = ledgerEngravedArea(fnPts, top, yb, s.hatch, band: false);
    final ops = <void Function(Canvas)>[
      for (final g in grid) (c) => ledgerDotted(c, y(g.value), 0, w, ink),
      (c) => ledgerPaintArea(
        c,
        area,
        ledgerFade(ink, top, yb, a1: .12),
        ink,
        s.sw,
      ),
      (c) => ledgerStrokedLine(c, pts, ink, paper),
      for (final r in risers) (c) => ledgerRing(c, r, ink, paper),
      (c) => c.drawLine(Offset(0, yb), Offset(wp, yb), ledgerStroke(ink, 1)),
      // A tick under each day's centre, where its steps and labels stand.
      (c) => ledgerRulerTicks(
        c,
        (d) => x(d - 1) + slot / 2,
        yb,
        days,
        -1,
        ink,
        from: 1,
        long: {1, 8, 15, 22, 29, days},
      ),
      if (lit case final i? when i < risers.length)
        (c) => _pickedPoint(c, risers[i], yb, ink, paper),
    ];
    final labels = [
      for (final g in [...grid]..sort((a, b) => b.value.compareTo(a.value)))
        _scaleLabel(t, wide, y(g.value), Text(g.label)),
      for (final n in notes)
        if (n.index < risers.length)
          _noteLabel(
            t,
            risers[n.index],
            math.min(wide ? n.deskLift : n.lift, risers[n.index].dy - 2),
            wide ? n.deskText : n.text,
          ),
      // The step's figure over its riser: beside it, the first step's
      // would hang off the plot's start.
      if (lit case final i? when i < risers.length)
        LedgerPlotLabel(
          left: risers[i].dx,
          top: risers[i].dy - 4,
          shift: Offset(risers[i].dx < _figureRoom ? 0 : -.5, -1),
          child: Padding(
            padding: const EdgeInsets.only(bottom: LedgerSpacing.s8),
            child: ColoredBox(
              color: t.background,
              child: _ruled(
                t,
                _words(
                  (_) => Text(
                    _figure(context, runs[i]),
                    softWrap: false,
                    style: t.plotPoint,
                  ),
                ),
                ruled,
                lift: 3,
              ),
            ),
          ),
        ),
    ];
    return (painter: _Engraving(ops), labels: labels);
  }
}

/// What is saved for a goal over time, beside the target.
///
/// ```dart
/// LedgerGoalChart(history: saved, months: 19, target: 4000, low: 0, high: 4400, grid: grid, targetLabel: Text('Target \$4,000'))
/// ```
class LedgerGoalChart extends StatelessWidget {
  /// A chart of [history] beside [target].
  const LedgerGoalChart({
    required this.history,
    required this.months,
    required this.target,
    required this.low,
    required this.high,
    required this.grid,
    required this.targetLabel,
    this.projection = const [],
    this.endLabel,
    this.gapLabel,
    this.keys,
    this.now,
    this.height,
    this.deskHeight,
    this.semanticLabel,
    this.style,
    super.key,
    this.showTableToggle = false,
    this.labelHeader,
  }) : assert(months >= 1),
       assert(height == null || height > 0);

  /// What was saved by the end of each month so far, by the month's index.
  final List<(int, double)> history;

  /// What will be saved by the end of each later month, by the month's index.
  final List<(int, double)> projection;

  /// How many months it shows.
  final int months;

  /// The target.
  final double target;

  /// The value at the bottom of the chart.
  final double low;

  /// The value at the top of the chart.
  final double high;

  /// The dotted lines across, with their values.
  final List<LedgerGridLine> grid;

  /// The text at the line of the target.
  final Widget targetLabel;

  /// The text at the end of [projection].
  final Widget? endLabel;

  /// The text of what is still missing, when there is no [projection].
  final Widget? gapLabel;

  /// The text below each month.
  final List<String>? keys;

  /// The index in [keys] of the current month, which is green.
  final int? now;

  /// The height on a phone; null follows the width.
  final double? height;

  /// The height from 1024 wide; null follows the width.
  final double? deskHeight;

  /// {@macro ledger.chartLabel} Null takes [LedgerLocalizations.goalChart].
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 196, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 300, gut: 40, hatch: 3.5, sw: .65);

  /// Its style, over [LedgerComponentThemes.chart]. `foregroundColor` is the
  /// colour of its lines and `backgroundColor` what they are on: on a card,
  /// give the card's.
  ///
  /// Doesn't use `overlayColor` and `depth`.
  final LedgerStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<Object?>('history', history));
    properties.add(IterableProperty<Object?>('projection', projection));
    properties
      ..add(IntProperty('months', months))
      ..add(DoubleProperty('target', target))
      ..add(DoubleProperty('low', low))
      ..add(DoubleProperty('high', high))
      ..add(IterableProperty<LedgerGridLine>('grid', grid))
      ..add(ledgerSlotProperty('targetLabel', targetLabel))
      ..add(ledgerSlotProperty('endLabel', endLabel, defaultValue: null))
      ..add(ledgerSlotProperty('gapLabel', gapLabel, defaultValue: null))
      ..add(IterableProperty<String>('keys', keys, defaultValue: null))
      ..add(IntProperty('now', now, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('deskHeight', deskHeight, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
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

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.chart], const {});
    final inked = so.themeOver(t);
    return so.framed(
      t,
      Directionality.of(context),
      identical(inked, t)
          ? Builder(builder: _chart)
          : LedgerTheme(
              data: inked,
              child: Builder(builder: _chart),
            ),
    );
  }

  Widget _chart(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final s = wide ? _desk : _phone;
    final label = semanticLabel ?? LedgerLocalizations.of(context).goalChart;
    // The months so far, then the months projected.
    final xs = [
      for (final (i, _) in history) i.toDouble(),
      for (final (i, _) in projection) i.toDouble(),
    ];
    final values = [
      for (final (_, v) in history) v,
      for (final (_, v) in projection) v,
    ];
    final names = keys;
    String formatX(double x) {
      final i = x.round();
      return names != null && i >= 0 && i < names.length
          ? names[i]
          : RawWidgetsLocalizations.of(context).formatFigure(i + 1);
    }

    final first = xs.reduce(math.min), last = xs.reduce(math.max);
    return _tabled(
      context,
      toggle: showTableToggle,
      header: labelHeader,
      label: label,
      values: values,
      xs: xs,
      xAxis: RawChartXAxis.linear,
      formatX: formatX,
      chart: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _pickable(
            context,
            label: label,
            summary: ledgerTextOf(targetLabel),
            values: values,
            xs: xs,
            xAxis: RawChartXAxis.linear,
            formatX: formatX,
            phoneAspect: _phone.h / _phone.w,
            deskAspect: _desk.h / _desk.w,
            height: wide ? deskHeight : height,
            // Each month's point stands in the middle of its slot.
            inset: (size, wide) {
              final slot = (size.width - (wide ? _desk : _phone).gut) / months;
              return EdgeInsets.only(
                left: (first + .5) * slot,
                right: math.max(0, size.width - (last + .5) * slot),
              );
            },
            draw: (size, wide, picked, focusAt) =>
                _draw(context, t, size, wide, picked, focusAt),
          ),
          if (keys case final k?)
            ExcludeSemantics(
              child: LedgerMonthKeys(
                keys: k,
                gutter: s.gut,
                now: now,
                end: projection.isEmpty ? null : k.length - 1,
              ),
            ),
        ],
      ),
    );
  }

  LedgerPlotParts _draw(
    BuildContext context,
    LedgerThemeData t,
    Size size,
    bool wide,
    int? picked,
    int? focusAt,
  ) {
    // The month picked, or the one the keys' focus is on.
    final lit = picked ?? focusAt;
    final ruled = focusAt != null;
    final s = wide ? _desk : _phone;
    final w = size.width, h = size.height;
    const top = 8.0;
    final wp = w - s.gut, yb = h - 5.5;
    double x(int i) => (i + .5) * wp / months;
    double y(double v) => top + (high - v) / (high - low) * (yb - top);
    final hp = [for (final (i, v) in history) Offset(x(i), y(v))];
    final pp = [hp.last, for (final (i, v) in projection) Offset(x(i), y(v))];
    final ink = t.textPrimary, green = t.pace, paper = t.background;
    final area = ledgerEngravedArea(hp, top, yb, s.hatch);
    final now = hp.last, end = pp.last;
    final ahead = projection.isNotEmpty;
    final ops = <void Function(Canvas)>[
      for (final g in grid) (c) => ledgerDotted(c, y(g.value), 0, w, ink),
      if (ahead)
        (c) =>
            ledgerAhead(c, Rect.fromLTRB(now.dx, top, x(months - 1), yb), ink),
      (c) => ledgerDoubleRule(c, y(target), 0, w, ink),
      (c) => ledgerPaintArea(
        c,
        area,
        ledgerFade(green, top, yb, a0: .7, a1: .12),
        green,
        s.sw,
      ),
      if (ahead)
        (c) => ledgerStrokedLine(
          c,
          pp,
          green,
          paper,
          width: 1.4,
          knock: 4.5,
          dash: const [4, 3],
        ),
      (c) => ledgerStrokedLine(c, hp, ink, paper),
      for (final p in hp.take(hp.length - 1))
        (c) => ledgerRing(c, p, ink, paper, radius: 2.2),
      if (ahead) ...[
        (c) => ledgerDrop(
          c,
          Offset(end.dx, top),
          Offset(end.dx, yb),
          green,
          width: .9,
        ),
        (c) => ledgerRing(c, end, green, paper, radius: 3.4, width: 1.4),
      ],
      (c) => ledgerNowMark(c, now, green, paper),
      (c) => c
        ..drawLine(Offset(0, yb), Offset(w, yb), ledgerStroke(ink, 1))
        ..drawLine(
          Offset(0, h - 1.5),
          Offset(w, h - 1.5),
          ledgerStroke(ink, .6),
        ),
    ];
    // Every month's point and figure, as the chart picks them: the months so
    // far, then those projected.
    final all = [...hp, ...pp.skip(1)];
    final figures = [
      for (final (_, v) in history) v,
      for (final (_, v) in projection) v,
    ];
    final endWorded = ahead && endLabel != null;
    if (lit case final i?
        when i < all.length && !(i == all.length - 1 && endWorded)) {
      ops.add((c) => _pickedPoint(c, all[i], yb, ink, paper));
    }
    final labels = [
      for (final g in [...grid]..sort((a, b) => b.value.compareTo(a.value)))
        _scaleLabel(t, wide, y(g.value), Text(g.label)),
      _budgetLabel(t, wide, y(target) - 3, targetLabel),
      if (endLabel case final words?)
        _pointLabel(
          t,
          Offset(end.dx, yb - 5),
          words,
          end: true,
          focused: ruled && endWorded && lit == all.length - 1,
        ),
      if (lit case final i?
          when i < all.length && !(i == all.length - 1 && endWorded))
        _pointLabel(
          t,
          all[i],
          Text(_figure(context, figures[i])),
          focused: ruled,
        ),
    ];
    if (gapLabel case final words?) {
      final g0 = y(target) + 2.5, g1 = now.dy - 12;
      ops
        ..add(
          (c) => c.drawPath(
            ledgerDashed(
              Path()
                ..moveTo(now.dx, g0)
                ..lineTo(now.dx, g1),
              const [2, 2.4],
            ),
            ledgerStroke(ink, .9),
          ),
        )
        ..add(
          (c) => c.drawLine(
            Offset(now.dx - 4.5, g0),
            Offset(now.dx + 4.5, g0),
            ledgerStroke(ink, 1.1),
          ),
        );
      labels.add(
        LedgerPlotLabel(
          left: now.dx,
          top: (g0 + g1) / 2,
          shift: const Offset(-1, -.5),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: LedgerSpacing.s14),
            child: _words(
              (_) => ledgerPlotText(
                words,
                t.plotPoint
                    .copyWith(fontWeight: FontWeight.w400)
                    .colored(t.textSecondary),
                t.textPrimary,
              ),
            ),
          ),
        ),
      );
    }
    return (painter: _Engraving(ops), labels: labels);
  }
}
