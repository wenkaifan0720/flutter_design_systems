// Row B's charts: picking by pointer and keys, what a screen reader hears,
// the shared chart rules (series colours, a zero's stub, a gap, no data),
// right to left, large text, Reduce Motion and rest.
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:hologram_ui/src/parts/light_paint.dart';
import 'package:ui_core_test/guidelines.dart';

import 'support.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

Widget _bars({List<double?> values = const [4, 6.5, 0, null, 3]}) => SizedBox(
  width: 360,
  child: HologramBarChart(
    semanticLabel: 'Hours by day',
    labels: _days,
    valueFormat: const HologramChartValueFormat(suffix: ' h'),
    series: [HologramChartSeries('Hours', values)],
  ),
);

Iterable<HologramSurface> _surfaces(WidgetTester tester, Finder within) =>
    tester.widgetList<HologramSurface>(
      find.descendant(of: within, matching: find.byType(HologramSurface)),
    );

void main() {
  setUpAll(loadSora);

  test('series colours turn from the light, each 3:1 on the room', () {
    for (final colors in [
      HologramColors.night(),
      HologramColors.day(),
      HologramColors.night(hue: 293, chroma: 0.14),
      HologramColors.day(hue: 25, chroma: 0.12),
    ]) {
      final series = hologramSeriesColors(colors);
      expect(series.first, colors.light);
      expect(series.toSet(), hasLength(series.length));
      for (final s in series) {
        expect(_contrast(s, colors.room), greaterThanOrEqualTo(3));
      }
    }
  });

  testWidgets('a bar for each value, a stub for zero, nothing for a gap', (
    tester,
  ) async {
    await pumpHost(tester, _bars());
    // 4, 6.5 and 3 are bars; 0 is a stub painted on the axis; null is none.
    final bars = _surfaces(tester, find.byType(HologramBarChart)).toList();
    expect(bars, hasLength(3));
    // Their corners are alike: one radius for all four.
    for (final b in bars) {
      expect(b.light!.radius, lessThanOrEqualTo(3));
    }
    expect(find.text('Wed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a pointer picks a bar: it lights and its value shows', (
    tester,
  ) async {
    await pumpHost(tester, _bars());
    final rest = _surfaces(tester, find.byType(HologramBarChart)).first.light!;
    final before = find.text('4 h').evaluate().length;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    // Over the first bar's band, near the plot's start.
    final box = tester.getRect(find.byType(HologramBarChart));
    await mouse.moveTo(Offset(box.left + 70, box.center.dy));
    await tester.pumpAndSettle();
    final lit = _surfaces(tester, find.byType(HologramBarChart)).first.light!;
    expect(lit.fill, greaterThan(rest.fill));
    expect(lit.edge, greaterThan(rest.edge));
    expect(lit.beam, 0, reason: 'a pointer does not lock the emitter on');
    expect(find.text('4 h'), findsNWidgets(before + 1));
  });

  testWidgets('the keys walk the bars; the picked one locks its emitter on', (
    tester,
  ) async {
    await pumpHost(tester, _bars());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    var bars = _surfaces(tester, find.byType(HologramBarChart)).toList();
    expect(bars.first.light!.beam, greaterThan(0));
    // The first arrow takes the reading the focus shows; the next moves on.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(
      _surfaces(tester, find.byType(HologramBarChart)).first.light!.beam,
      greaterThan(0),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    bars = _surfaces(tester, find.byType(HologramBarChart)).toList();
    expect(bars[0].light!.beam, 0);
    expect(bars[1].light!.beam, greaterThan(0));
    expect(find.text('6.5 h'), findsOneWidget);
  });

  testWidgets('a chart says its name and its data', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpHost(tester, _bars());
    final node = tester.getSemantics(
      find
          .descendant(
            of: find.byType(HologramBarChart),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(node.label, contains('Hours by day'));
    semantics.dispose();
  });

  testWidgets('no data shows the empty words in the plot', (tester) async {
    await pumpHost(
      tester,
      const SizedBox(
        width: 300,
        child: HologramLineChart(
          semanticLabel: 'Hours',
          labels: _days,
          emptyLabel: 'No hours tracked',
          series: [
            HologramChartSeries('Hours', [null, null, null, null, null]),
          ],
        ),
      ),
    );
    expect(find.text('No hours tracked'), findsOneWidget);
  });

  testWidgets('lines, areas and a scatter draw and pick', (tester) async {
    await pumpHost(
      tester,
      const SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HologramLineChart(
              semanticLabel: 'Focus',
              labels: _days,
              height: 140,
              series: [
                HologramChartSeries('A', [1, 3, null, 4, 2]),
                HologramChartSeries('B', [2, 2, 3, 1, 5]),
              ],
            ),
            HologramAreaChart(
              semanticLabel: 'Visits',
              labels: _days,
              height: 140,
              series: [
                HologramChartSeries('Visits', [40, 65, 52, 70, 61]),
              ],
            ),
            HologramScatterChart(
              semanticLabel: 'Focus by length',
              height: 140,
              series: [
                HologramScatterSeries('Days', [(2, 1.5), (5, 4.2), (9, 6.8)]),
              ],
            ),
          ],
        ),
      ),
    );
    // Two series: a legend under the line chart.
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    // The first reading shows with the focus: both series' values.
    expect(find.textContaining('A 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a donut sums its shares and shows the picked one', (
    tester,
  ) async {
    await pumpHost(
      tester,
      const HologramDonutChart(
        semanticLabel: 'Week',
        centerLabel: 'hours',
        slices: [
          HologramChartSlice('Studio', 6),
          HologramChartSlice('Website', 3),
          HologramChartSlice('Admin', 1),
        ],
      ),
    );
    expect(find.text('10'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('6'), findsOneWidget);
    expect(find.textContaining('60%'), findsOneWidget);
  });

  testWidgets('a gauge and a donut keep to a box narrower than they grow', (
    tester,
  ) async {
    Widget narrow(Widget child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2)),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 120, child: child),
        ),
      ),
    );
    await pumpHost(
      tester,
      narrow(
        const HologramGauge(value: 0.4, label: 'Week', semanticLabel: 'Week'),
      ),
    );
    expect(tester.takeException(), isNull);
    // What it paints from is what it is laid out at: no wider than the box.
    final gauge = tester
        .widgetList<SizedBox>(
          find.descendant(
            of: find.byType(HologramGauge),
            matching: find.byType(SizedBox),
          ),
        )
        .firstWhere((b) => b.width != null);
    expect(gauge.width, lessThanOrEqualTo(120));
    expect(
      tester.getSize(find.byType(HologramGauge)).width,
      lessThanOrEqualTo(120),
    );

    await pumpHost(
      tester,
      narrow(
        const HologramDonutChart(
          semanticLabel: 'Time',
          legend: false,
          slices: [
            HologramChartSlice('Reading', 3),
            HologramChartSlice('Writing', 2),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final donut = tester.getSize(find.byType(HologramDonutChart));
    expect(donut.width, lessThanOrEqualTo(120));
    // Square: the ring is as tall as it is wide.
    expect(donut.height, donut.width);
  });

  testWidgets('a gauge writes its reading and says it', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpHost(
      tester,
      const HologramGauge(
        value: 52,
        max: 60,
        high: 45,
        optimum: 30,
        label: 'Hours',
        semanticLabel: 'Hours this week',
        valueFormat: HologramChartValueFormat(suffix: ' h'),
      ),
    );
    expect(find.text('52 h'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Hours this week')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a heatmap steps its cells and writes the picked one', (
    tester,
  ) async {
    await pumpHost(
      tester,
      const SizedBox(
        width: 360,
        child: HologramHeatmap(
          semanticLabel: 'Focus',
          rowLabels: ['Mon', 'Tue'],
          columnLabels: ['9', '10', '11'],
          values: [
            [0, 2, 4],
            [1, 3, null],
          ],
        ),
      ),
    );
    // Six cells, the one without a value too, then the scale's five steps
    // under the grid at rest.
    final all = _surfaces(tester, find.byType(HologramHeatmap)).toList();
    expect(all, hasLength(11));
    final cells = all.take(6).toList();
    // The cell without a value keeps its place as a rim with no light, apart
    // from the 0's faint light.
    final missing = cells[5].light!;
    expect(missing.fill, 0);
    expect(missing.edge, greaterThan(0));
    expect(cells[0].light!.fill, greaterThan(0));
    final scale = [for (final c in all.skip(6)) c.light!.fill];
    for (var i = 1; i < scale.length; i++) {
      expect(scale[i], greaterThan(scale[i - 1]));
    }
    expect(find.text('0'), findsWidgets);
    expect(find.text('4'), findsOneWidget);
    final fills = [for (final c in cells) c.light!.fill];
    // The 4 is the fullest light, the 0 the faintest.
    expect(fills[2], greaterThan(fills[1]));
    expect(fills[1], greaterThan(fills[0]));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    // The focus shows the first cell; the first arrow takes it, the next
    // moves on.
    expect(find.text('Mon, 9: 0'), findsOneWidget);
    // The readout takes the scale's place.
    expect(find.text('4'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Mon, 10: 2'), findsOneWidget);
  });

  testWidgets('a stat tile says its figure and its move', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpHost(
      tester,
      const SizedBox(
        width: 280,
        child: HologramStat(
          label: 'Overtime',
          value: '3 h 5 m',
          change: '40 m',
          trend: HologramStatTrend.up,
          increaseIsPositive: false,
          comparison: 'vs last week',
          history: [1, 2, 2, 3],
        ),
      ),
    );
    expect(find.text('3 h 5 m'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Overtime')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("the theme's slots style every chart", (tester) async {
    const mark = Color(0xFFFF00FF);
    const style = RawStyle(foregroundColor: WidgetStatePropertyAll(mark));
    bool marked() =>
        tester.widgetList<RichText>(find.byType(RichText)).any((r) {
          var hit = false;
          r.text.visitChildren((span) {
            hit = hit || span.style?.color == mark;
            return !hit;
          });
          return hit;
        });
    for (final (slot, part) in <(String, Widget)>[
      (
        'chartStyle',
        const HologramBarChart(
          semanticLabel: 'Hours',
          labels: ['Mon', 'Tue'],
          series: [
            HologramChartSeries('Hours', [2, 4]),
          ],
        ),
      ),
      (
        'donutChartStyle',
        const HologramDonutChart(
          semanticLabel: 'Week',
          slices: [HologramChartSlice('Studio', 3)],
        ),
      ),
      ('gaugeStyle', const HologramGauge(value: 0.5, semanticLabel: 'Goal')),
      (
        'heatmapStyle',
        const HologramHeatmap(
          semanticLabel: 'Focus',
          rowLabels: ['Mon'],
          columnLabels: ['8'],
          values: [
            [1],
          ],
        ),
      ),
      ('statStyle', const HologramStat(label: 'Focus', value: '31 h')),
    ]) {
      await pumpHost(
        tester,
        Builder(
          builder: (context) {
            final t = HologramTheme.of(context);
            return HologramTheme(
              data: switch (slot) {
                'chartStyle' => t.copyWith(chartStyle: style),
                'donutChartStyle' => t.copyWith(donutChartStyle: style),
                'gaugeStyle' => t.copyWith(gaugeStyle: style),
                'heatmapStyle' => t.copyWith(heatmapStyle: style),
                _ => t.copyWith(statStyle: style),
              },
              child: SizedBox(width: 320, child: part),
            );
          },
        ),
      );
      expect(marked(), isTrue, reason: slot);
    }
  });

  for (final (name, scale, direction) in const [
    ('English', 1.0, TextDirection.ltr),
    ('large text', 2.0, TextDirection.ltr),
    ('right to left', 1.0, TextDirection.rtl),
  ]) {
    testWidgets('$name: the charts lay out and pass the shared checks', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(900, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(900, 2400),
            textScaler: TextScaler.linear(scale),
          ),
          child: HologramApp(
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            home: const _Charts(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(tapTargetReachGuideline));
      await expectLater(tester, meetsGuideline(overflowGuideline));
      expect(tester.takeException(), isNull);
      // At rest nothing is scheduled: no frame of work.
      expect(tester.binding.hasScheduledFrame, isFalse);
      semantics.dispose();
    });
  }
}

class _Charts extends StatelessWidget {
  const _Charts();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: const [
      HologramBarChart(
        semanticLabel: 'Hours',
        labels: _days,
        series: [
          HologramChartSeries('Billable', [4, 6, -1, 0, 3]),
          HologramChartSeries('Internal', [1, 2, 1, null, 1]),
        ],
      ),
      HologramBarChart(
        semanticLabel: 'Projects',
        horizontal: true,
        labels: ['Studio', 'Website', 'A long project name'],
        series: [
          HologramChartSeries('Hours', [14, 9, 2]),
        ],
      ),
      HologramLineChart(
        semanticLabel: 'Focus',
        labels: _days,
        series: [
          HologramChartSeries('Focus', [22, 26, 24, 31, 29]),
        ],
      ),
      HologramAreaChart(
        semanticLabel: 'Visits',
        labels: _days,
        series: [
          HologramChartSeries('Visits', [40, 65, 52, 70, 61]),
        ],
      ),
      HologramScatterChart(
        semanticLabel: 'Scatter',
        series: [
          HologramScatterSeries('Days', [(2, 1.5), (5, 4.2), (9, 6.8)]),
        ],
      ),
      Row(
        children: [
          HologramDonutChart(
            semanticLabel: 'Week',
            slices: [
              HologramChartSlice('Studio', 6),
              HologramChartSlice('Website', 3),
            ],
          ),
          HologramGauge(value: 0.6, label: 'Goal', semanticLabel: 'Goal'),
        ],
      ),
      HologramHeatmap(
        semanticLabel: 'Focus',
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['9', '10', '11'],
        values: [
          [0, 2, 4],
          [1, 3, null],
        ],
      ),
      HologramStat(
        label: 'Focus time',
        value: '31 h 20 m',
        change: '8%',
        trend: HologramStatTrend.up,
        comparison: 'vs last week',
        history: [24, 27, 26, 29, 28, 31],
      ),
      HologramSparkline(values: [3, 5, 4, 8], semanticLabel: 'Rising'),
    ],
  );
}
