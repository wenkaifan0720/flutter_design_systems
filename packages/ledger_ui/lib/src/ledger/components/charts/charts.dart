import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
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

/// A line across a plot at [value], its [label] at the plot's end above it
/// ($2k, 60k).
///
/// ```dart
/// LedgerGridLine(2000, '\$2k')
/// ```
class LedgerGridLine {
  /// A line at [value], labelled [label].
  const LedgerGridLine(this.value, this.label);

  /// Where the line stands, on the plot's scale.
  final double value;

  /// The scale's text for it, at the plot's end.
  final String label;
}

/// A day ringed on a month's plot and labelled: a payday above
/// its point, a card's payment [below] it.
///
/// ```dart
/// LedgerChartMark(23, 'Pay +\$3,412.50')
/// ```
class LedgerChartMark {
  /// A ringed [day] labelled [text], above its point unless [below].
  const LedgerChartMark(this.day, this.text, {this.below = false});

  /// The day of the month (its index on a month's bars).
  final int day;

  /// The mark's text.
  final String text;

  /// Whether the text stands under the point (a card's payment) rather than
  /// over it.
  final bool below;
}

/// A note hung on a plot's point on a leader [lift] above it:
/// the rent's jump on day 1, a large bill's step; its `**strong**` run in
/// the text colour. [deskLift] stands it on the desktop's plot, and [deskText]
/// text it there (a phone's note may break where the desktop's runs on).
///
/// ```dart
/// LedgerChartNote(0, '**Rent**\n\$1,150.00 · Nov 1', lift: 40, deskLift: 46, deskText: '**Rent** \$1,150.00 · Nov 1')
/// ```
class LedgerChartNote {
  /// A note on point [index]; [deskLift] and [deskText] default to [lift] and
  /// [text].
  const LedgerChartNote(
    this.index,
    this.text, {
    required this.lift,
    double? deskLift,
    String? deskText,
  }) : deskLift = deskLift ?? lift,
       deskText = deskText ?? text;

  /// Which point it hangs on (a step's index; 0 for the first day).
  final int index;

  /// The note's text, its `**strong**` run in the text colour.
  final String text;

  /// How far above its point the note stands, on a leader.
  final double lift;

  /// The lift on the desktop's plot.
  final double deskLift;

  /// The note's text on the desktop.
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

/// A plot label's words, set left to right in any page so a figure's sign
/// and a date's words keep their order; [toPoint] sets their lines against
/// the side their point stands on (the end, as the plot is drawn, which a
/// right-to-left page mirrors).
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

/// The day ruler's labels as `art.day_ruler` picks them: the 1st, the 8th,
/// the 15th, the 22nd (unless today is within 4 of it), today and the
/// last day; today read "Today" on the desktop (the shared text's
/// [RawWidgetsLocalizations.currentDateLabel]).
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
                  : RawWidgetsLocalizations.of(context).formatDecimal(day))
            : _rulerDay(context, month, day),
        x: day == 1 ? 0 : x(day),
        first: day == 1 && day != today,
        today: day == today,
      ),
];

/// A day of [month] as a ruler labels it: the 1st with the month's short
/// name, in the reader's language ("Oct 1"; German "1. Okt."), another day by
/// its figure in the reader's digits ("8"; Arabic "٨").
String _rulerDay(BuildContext context, DateTime month, int day) {
  final words = RawWidgetsLocalizations.of(context);
  return day == 1
      ? words.formatShortMonthDay(DateTime(month.year, month.month))
      : words.formatDecimal(day);
}

/// A month's chart and the day ruler under it, as `.chart` stands them.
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

/// A figure as a chart's picked point reads it: whole, or to two places,
/// in the reader's digits.
String _figure(BuildContext context, double v) {
  final words = RawWidgetsLocalizations.of(context);
  return v == v.roundToDouble()
      ? words.formatDecimal(v.toInt())
      : words.formatDecimal(v, fractionDigits: 2);
}

/// A Ledger plot stood in ui_core's chart, which picks a point (a pointer,
/// a finger, the arrow keys once focused) and says the chart's [label], its
/// [summary] and each value picked to a screen reader, whose "Show data
/// table" opens the table of the chart around it ([_ShowTable]). The plot
/// reads in the page's direction, mirrored right to left as [LedgerPlot]
/// draws it, and the chart picks and steps with it. [draw] draws it with
/// the point picked and, while the keys' focus shows, the point they are on
/// (the one picked, or before the first arrow the first); [inset] is the
/// plot's room round the first and last points, at its size, left to right.
/// Each value stands at [xs], or by its place from [firstX].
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

/// A day of [month] as a screen reader hears a picked point's ("Oct 8").
String Function(double x) _dayWords(BuildContext context, DateTime month) =>
    (x) =>
        RawWidgetsLocalizations.of(context)
            .formatShortMonthDay(DateTime(month.year, month.month, x.round()));

/// A month plot's room round its first day's point and its last's: the
/// days stand [x] across the plot before its scale's [gutter].
EdgeInsets _dayInset(Size size, double gutter, int days, int count) {
  final wp = size.width - gutter;
  return EdgeInsets.only(
    left: wp / days,
    right: math.max(0, size.width - count / days * wp),
  );
}

/// A picked point as the engraving marks it: an ink ring, wider than a
/// month's, and a dashed drop to the base line [yb].
void _pickedPoint(Canvas c, Offset p, double yb, Color ink, Color paper) {
  ledgerDrop(c, p, Offset(p.dx, yb), ink, width: .8);
  ledgerRing(c, p, ink, paper, radius: 3.6, width: 1.5);
}

/// [text] ruled under while the keys' focus is on its mark ([on]), as a
/// Ledger control shows its focus: the double rule in ink, [lift] up into
/// the room under the words.
Widget _ruled(LedgerThemeData t, Widget text, bool on, {double lift = 0}) => on
    ? LedgerFocusRing(
        borderRadius: BorderRadius.zero,
        color: t.textPrimary,
        insets: EdgeInsets.only(bottom: lift),
        child: text,
      )
    : text;

/// One series of [values], each at [xs] or by its place from [firstX].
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

/// [chart] with the data table of its [values] under it
/// ([LedgerChartWithTable]), each named as the chart says it.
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

/// The net worth over a year of month ends (`art.net_worth`): an engraved
/// area under the dark line, each month ringed, today's point green with
/// its halo and a dotted drop, the [grid] dotted across with its scale,
/// and today's [endLabel] beside its point; [months] keys each month under
/// it (the last green), each key centred under its point and whole however
/// narrow its slot (an empty key draws nothing, so a day's or a year's
/// range can key only some points). Sized by its width: Ledger's 342
/// by 168 on a phone, 712 by 330 from 1024, or [height]. Read as its label
/// and end.
///
/// ```dart
/// LedgerNetWorthChart(values: const [61.4, 62.9, 78.18], low: 56, high: 82, grid: const [LedgerGridLine(80, '80k')], endLabel: Text('Oct 78.18k'))
/// ```
class LedgerNetWorthChart extends StatelessWidget {
  /// A year of month-end [values] between [low] and [high].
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

  /// Each month end's net worth, the last today's.
  final List<double> values;

  /// The plot's minimum.
  final double low;

  /// The plot's ceiling.
  final double high;

  /// The dotted lines across, with their scale.
  final List<LedgerGridLine> grid;

  /// Today's text beside its point.
  final Widget endLabel;

  /// A key under each point, the last green; an empty key draws nothing.
  final List<String>? months;

  /// The plot's height; null takes the phone's or the desktop's.
  final double? height;

  /// {@template ledger.chartLabel}
  /// What a screen reader says the chart is.
  /// {@endtemplate}
  /// Null says `LedgerLocalizations.netWorthChart` ("Net worth by month" in English).
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 168, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 330, gut: 36, hatch: 3.5, sw: .65);

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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
              child: _PointKeys(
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

/// The keys under the net worth's points: one slot per point and the
/// plot's gutter after them (`repeat(12, 1fr) 30px`, 36 from 1024), 8 under the
/// plot, each key centred on its slot (its point) in the 10 mono on 12 (11 from
/// 1024), the [now] key medium in the green. CSS's `1fr` slot never clips its
/// key (its least is the key's own width), so a key wider than its slot stands
/// whole, centred, over its neighbours' empty slots.
class _PointKeys extends StatelessWidget {
  const _PointKeys({required this.keys, required this.gutter, this.now});

  final List<String> keys;
  final double gutter;
  final int? now;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final base = t.plotScale(LedgerLayout.isWide(context));
    return Padding(
      padding: const EdgeInsets.only(top: _top),
      // Under its plot, in the page's direction as the plot is; each key
      // centred on its point grows as the plot's labels do.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: LedgerPlot.labelTextScale,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < keys.length; i++)
              Expanded(
                child: keys[i].isEmpty
                    ? const SizedBox.shrink()
                    : OverflowBox(
                        maxWidth: double.infinity,
                        fit: OverflowBoxFit.deferToChild,
                        child: Text(
                          keys[i],
                          textAlign: TextAlign.center,
                          softWrap: false,
                          style: i == now ? base.medium.colored(t.pace) : base,
                        ),
                      ),
              ),
            if (gutter > 0) SizedBox(width: gutter),
          ],
        ),
      ),
    );
  }

  // `.xlabs { margin-top: 8px }`.
  static const double _top = 8;
}

/// A month's spending summed day in light mode against its budget
/// (`art.cumulative`): the engraved area under the dark line, the budget
/// as a double rule with its label, the budget's pace as a dashed green
/// line from nothing to the budget at the month's end, the days ahead
/// shaded, today's point and its dotted drop, the rent day's [note], and
/// the day ruler under it. 342 by 248 on a phone, 712 by 392 from 1024.
///
/// ```dart
/// LedgerCumulativeChart(cumulative: spent, budget: 2700, days: 31, high: 3000, grid: grid, budgetLabel: Text('Budget \$2,700'), month: DateTime(2026, 10))
/// ```
class LedgerCumulativeChart extends StatelessWidget {
  /// A month's [cumulative] spending against its [budget].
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

  /// The month's spending summed by the end of each day so far.
  final List<double> cumulative;

  /// The month's budget, drawn as a double rule.
  final double budget;

  /// How many days the month has.
  final int days;

  /// The plot's ceiling.
  final double high;

  /// The dotted lines across, with their scale.
  final List<LedgerGridLine> grid;

  /// The budget rule's text.
  final Widget budgetLabel;

  /// A note hung on a day (the rent's jump).
  final LedgerChartNote? note;

  /// The month shown (its year and month; the day is not read): the ruler's
  /// first label is its 1st in the reader's language ("Oct 1"; German
  /// "1. Okt.").
  final DateTime month;

  /// The plot's height; null takes the phone's or the desktop's.
  final double? height;

  /// {@macro ledger.chartLabel}
  /// Null says `LedgerLocalizations.cumulativeChart` ("Spent through the month against the budget" in English).
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 248, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 392, gut: 40, hatch: 3.6, sw: .7);

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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

/// A month's spending in light mode as hatched bars (`art.day_bars`): one bar per
/// day so far, as tall as the money spent that day, on the month's ruler; a
/// bar past [cap] broken the way an engraver breaks an axis and labelled
/// with its amount from [capLabels]; [marks] ring the paydays along the top
/// on a dotted drop; the rest of the month shaded, nothing spent there yet;
/// the [grid] dotted with its amounts ([phoneGrid] on a phone, its top line
/// alone by default). 342 by 132 on a phone, 712 by 236 from 1024 ([height]
/// for another).
///
/// ```dart
/// LedgerDayBars(values: daily, days: 31, cap: 190, grid: grid, month: DateTime(2026, 10))
/// ```
class LedgerDayBars extends StatelessWidget {
  /// A bar for each of the month's [values] so far, of [days].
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

  /// Each day's spending so far.
  final List<double> values;

  /// How many days the month has.
  final int days;

  /// The height past which a bar is broken; null breaks none.
  final double? cap;

  /// A broken bar's text by its day (`**$1,172.40** Oct 1, rent day`).
  final Map<int, String> capLabels;

  /// The days ringed along the top (the paydays).
  final List<LedgerChartMark> marks;

  /// The dotted lines across, with their amounts.
  final List<LedgerGridLine> grid;

  /// The lines on a phone; null keeps [grid]'s top line alone.
  final List<LedgerGridLine>? phoneGrid;

  /// The plot's ceiling; null takes the tallest bar's (or the [cap]).
  final double? high;

  /// How the bars are coloured.
  final LedgerGaugeTone tone;

  /// The month shown (its year and month; the day is not read): the ruler's
  /// first label is its 1st in the reader's language ("Oct 1"; German
  /// "1. Okt.").
  final DateTime month;

  /// The plot's height on a phone and from 1024 (a category's bars stand
  /// 120 and 268).
  final double? height;

  /// The plot's height from 1024.
  final double? deskHeight;

  /// {@macro ledger.chartLabel}
  /// Null says `LedgerLocalizations.dayBars` ("Spent per day" in English).
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 132, gut: 30, hatch: 2.6, sw: .6);
  static const _Spec _desk = (w: 712, h: 236, gut: 40, hatch: 3.0, sw: .6);

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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

/// A month as a line (`art.month_line`): an account's balance or a
/// portfolio by the end of each day from its [start], engraved under the
/// dark line on the month's ruler, its [marks] ringed (a payday above, a
/// card's payment below), today ringed green with its [endLabel] (above
/// its ring with [endAbove]), the days ahead shaded, the [grid] dotted.
/// 342 by 196 on a phone, 712 by 300 from 1024, or [height] / [deskHeight].
///
/// ```dart
/// LedgerMonthLine(values: balance, start: 2479.82, days: 31, low: 0, high: 7400, grid: grid, endLabel: Text('\$6,248.30'), month: DateTime(2026, 10))
/// ```
class LedgerMonthLine extends StatelessWidget {
  /// A month's daily [values] from [start], between [low] and [high].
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

  /// The balance by the end of each day so far.
  final List<double> values;

  /// The balance the month opened with.
  final double start;

  /// How many days the month has.
  final int days;

  /// The plot's minimum.
  final double low;

  /// The plot's ceiling.
  final double high;

  /// The dotted lines across, with their scale.
  final List<LedgerGridLine> grid;

  /// Today's text beside its ring.
  final Widget? endLabel;

  /// The days ringed and labelled (a payday, a card's payment).
  final List<LedgerChartMark> marks;

  /// Whether today's text stands above its ring.
  final bool endAbove;

  /// The month shown (its year and month; the day is not read): the ruler's
  /// first label is its 1st in the reader's language ("Oct 1"; German
  /// "1. Okt.").
  final DateTime month;

  /// The plot's height on a phone.
  final double? height;

  /// The plot's height from 1024.
  final double? deskHeight;

  /// {@macro ledger.chartLabel}
  /// Null says `LedgerLocalizations.monthLine` ("Balance through the month" in English).
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 196, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 300, gut: 40, hatch: 3.5, sw: .65);

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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

/// The bracket over a run of [LedgerMonthBars] and its text.
///
/// ```dart
/// LedgerChartBracket(2, 11, '2026 to date **\$667.75**')
/// ```
class LedgerChartBracket {
  /// A bracket from bar [first] to bar [last], worded [text].
  const LedgerChartBracket(this.first, this.last, this.text);

  /// The first bar's index.
  final int first;

  /// The last bar's index.
  final int last;

  /// The bracket's text, its `**strong**` run in the text colour.
  final String text;
}

/// Months as bars (`art.month_bars`): one hatched bar per month, the
/// latest solid, on a double rule; a [bracket] over a run of them with its
/// text, [marks] labelling a bar's top (the latest's ending on its right
/// side). Green by default. 342 by 164 on a phone (its bars 58 under the
/// top), 712 by 240 from 1024 (64).
///
/// ```dart
/// LedgerMonthBars(values: interest, bracket: const LedgerChartBracket(2, 11, '2026 to date **\$667.75**'), marks: const [LedgerChartMark(11, '+\$73.42')])
/// ```
class LedgerMonthBars extends StatelessWidget {
  /// A bar for each of [values], the latest solid.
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

  /// Each month's amount, the latest last.
  final List<double> values;

  /// A bracket over a run of the bars.
  final LedgerChartBracket? bracket;

  /// Each mark's [LedgerChartMark.day] is a bar's index.
  final List<LedgerChartMark> marks;

  /// How the bars are coloured; green by default.
  final LedgerGaugeTone tone;

  /// The plot's ceiling; null takes the tallest bar's.
  final double? high;

  /// A key under each bar.
  final List<String>? months;

  /// The plot's height; null takes the phone's or the desktop's.
  final double? height;

  /// {@macro ledger.chartLabel}
  /// Null says `LedgerLocalizations.monthBars` ("By month" in English).
  final String? semanticLabel;

  static const _phone = (w: 342.0, h: 164.0, top: 58.0, hatch: 2.6);
  static const _desk = (w: 712.0, h: 240.0, top: 64.0, hatch: 3.0);

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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
    final top = s.top;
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

/// A month of bills summed as they fall due (`art.step_total`): the
/// running total steps up on each due date, engraved under the dark
/// steps, each step ringed, the large bills' [notes] hung on leaders, the
/// [grid] dotted, the month's ruler under it (1, 8, 15, 22, the last day).
/// 342 by 220 on a phone, 712 by 320 from 1024.
///
/// ```dart
/// LedgerStepTotal(steps: const [(1, 1150), (3, 35)], days: 30, high: 3000, grid: grid, month: DateTime(2026, 11))
/// ```
class LedgerStepTotal extends StatelessWidget {
  /// A month of [days] whose bills' [steps] sum up to [high].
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

  /// Each bill's day and amount, in date order.
  final List<(int, double)> steps;

  /// How many days the month has.
  final int days;

  /// The plot's ceiling.
  final double high;

  /// The dotted lines across, with their scale.
  final List<LedgerGridLine> grid;

  /// Notes hung on the large bills' steps.
  final List<LedgerChartNote> notes;

  /// The month shown (its year and month; the day is not read): the ruler's
  /// first label is its 1st in the reader's language ("Oct 1"; German
  /// "1. Okt.").
  final DateTime month;

  /// The plot's height; null takes the phone's or the desktop's.
  final double? height;

  /// {@macro ledger.chartLabel}
  /// Null says `LedgerLocalizations.stepTotal` ("Bills summed as they fall due" in English).
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 220, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 320, gut: 40, hatch: 3.5, sw: .65);

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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

/// A goal's saving over time (`art.goal_chart`): the months saved engraved
/// in the green under the dark line, each ringed, today green with its
/// halo; the [target] as a double rule with its label; the [projection]
/// on as a dashed green line to a ring at the goal's date over the shaded
/// months ahead, its [endLabel] at the foot; or, with no projection, the
/// [gapLabel]'s dimension line from today up to the target. [months] keys
/// the months under it. 342 by 196 on a phone, 712 by 300 from 1024, or
/// [height] / [deskHeight].
///
/// ```dart
/// LedgerGoalChart(history: saved, months: 19, target: 4000, low: 0, high: 4400, grid: grid, targetLabel: Text('Target \$4,000'))
/// ```
class LedgerGoalChart extends StatelessWidget {
  /// A goal's [history] over [months] against its [target].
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

  /// Each month's index and the sum saved by its end, up to now.
  final List<(int, double)> history;

  /// Each later month's index and the sum projected by its end.
  final List<(int, double)> projection;

  /// How many months the plot spans.
  final int months;

  /// The goal's target, drawn as a double rule.
  final double target;

  /// The plot's minimum.
  final double low;

  /// The plot's ceiling.
  final double high;

  /// The dotted lines across, with their scale.
  final List<LedgerGridLine> grid;

  /// The target rule's text.
  final Widget targetLabel;

  /// The projection's text at its foot.
  final Widget? endLabel;

  /// With no projection, the text of the gap from today to the target.
  final Widget? gapLabel;

  /// Each month's key under the plot, and which is now (green).
  final List<String>? keys;

  /// The index of the key that is now.
  final int? now;

  /// The plot's height on a phone.
  final double? height;

  /// The plot's height from 1024.
  final double? deskHeight;

  /// {@macro ledger.chartLabel}
  /// Null says `LedgerLocalizations.goalChart` ("Saved over time against the target" in English).
  final String? semanticLabel;

  static const _Spec _phone = (w: 342, h: 196, gut: 30, hatch: 3.1, sw: .6);
  static const _Spec _desk = (w: 712, h: 300, gut: 40, hatch: 3.5, sw: .65);

  /// Its look, over `components.chart`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// Whether a "Show data table" disclosure under the chart opens its values
  /// as a table for anyone. A screen reader's "Show data table" opens the
  /// table either way.
  final bool showTableToggle;

  /// The table's first column heading (what the rows are: "Month"); none when
  /// null.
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
          : RawWidgetsLocalizations.of(context).formatDecimal(i + 1);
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
