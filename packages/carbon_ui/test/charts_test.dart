// What each chart does: a hover picks a point and a panel reads it, the
// bars read a category, the donut a slice, the sparkline says its last
// value, the x axis reads from the right in RTL, and the series' tones
// read 3:1 in every carbon.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart' show carbonSeriesColor;
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';
import 'palettes.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

const _days = ['Mon', 'Tue', 'Wed'];

const _pages = [
  CarbonChartSeries(
    label: 'Pages',
    points: [
      CarbonChartPoint(0, 12),
      CarbonChartPoint(1, 30),
      CarbonChartPoint(2, 18),
    ],
  ),
];

Future<TestGesture> _hover(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
  return mouse;
}

void main() {
  testWidgets('a line chart reads the point under the pointer', (tester) async {
    await pumpCarbon(
      tester,
      CarbonLineChart(
        semanticLabel: 'Pages a day',
        series: _pages,
        formatX: (x) => _days[x.round()],
      ),
    );
    expect(find.text('Tue'), findsNothing);
    final mouse = await _hover(
      tester,
      tester.getCenter(find.byType(CarbonLineChart)),
    );
    expect(find.text('Tue'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    await mouse.moveTo(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(find.text('Tue'), findsNothing);
  });

  testWidgets('a chart is named to a screen reader', (tester) async {
    await pumpCarbon(
      tester,
      const CarbonAreaChart(semanticLabel: 'Pages a day', series: _pages),
    );
    expect(find.bySemanticsLabel(RegExp('Pages a day')), findsWidgets);
  });

  testWidgets('two series or more are named in a legend', (tester) async {
    await pumpCarbon(
      tester,
      const CarbonLineChart(
        semanticLabel: 'Reading',
        series: [
          CarbonChartSeries(
            label: 'Pages',
            points: [CarbonChartPoint(0, 1), CarbonChartPoint(1, 2)],
          ),
          CarbonChartSeries(
            label: 'Minutes',
            points: [CarbonChartPoint(0, 3), CarbonChartPoint(1, 1)],
          ),
        ],
      ),
    );
    expect(find.text('Pages'), findsOneWidget);
    expect(find.text('Minutes'), findsOneWidget);
  });

  testWidgets('a bar chart reads the category under the pointer', (
    tester,
  ) async {
    CarbonChartPointRef? picked;
    await pumpCarbon(
      tester,
      CarbonBarChart(
        semanticLabel: 'Books finished',
        categories: const ['Sep', 'Oct', 'Nov'],
        series: const [
          CarbonChartSeries(
            label: 'Books',
            points: [
              CarbonChartPoint(0, 3),
              CarbonChartPoint(1, 5),
              CarbonChartPoint(2, 4),
            ],
          ),
        ],
        onActivePointChanged: (p) => picked = p,
      ),
    );
    await _hover(tester, tester.getCenter(find.byType(CarbonBarChart)));
    expect(picked?.index, 1);
    expect(find.text('Oct'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });

  for (final direction in TextDirection.values) {
    testWidgets('the x axis reads from the start in ${direction.name}', (
      tester,
    ) async {
      CarbonChartPointRef? picked;
      await pumpCarbon(
        tester,
        CarbonLineChart(
          semanticLabel: 'Pages a day',
          series: _pages,
          onActivePointChanged: (p) => picked = p,
        ),
        direction: direction,
      );
      final box = tester.getRect(find.byType(CarbonLineChart));
      await _hover(tester, Offset(box.right - 50, box.center.dy));
      expect(picked?.index, direction == TextDirection.rtl ? 0 : 2);
    });
  }

  testWidgets('a donut reads the slice under the pointer', (tester) async {
    int? picked;
    await pumpCarbon(
      tester,
      CarbonPieChart(
        semanticLabel: 'Reading by shelf',
        centerLabel: const Text('42'),
        centerCaption: const Text('books'),
        slices: const [
          CarbonPieSlice(label: 'Fiction', value: 24),
          CarbonPieSlice(label: 'Poetry', value: 10),
          CarbonPieSlice(label: 'Essays', value: 8),
        ],
        onActiveSliceChanged: (i) => picked = i,
      ),
    );
    expect(find.text('42'), findsOneWidget);
    expect(find.text('Poetry · 24%'), findsOneWidget);
    // The donut stands 200 square at the top of the chart, its ring from
    // 56 to 94 out: 75 to the right of its centre is the first slice.
    final chart = tester.getRect(find.byType(CarbonPieChart));
    await _hover(tester, Offset(chart.center.dx + 75, chart.top + 100));
    expect(picked, 0);
    expect(find.text('57%'), findsOneWidget);
  });

  testWidgets('a sparkline says its name and its last value', (tester) async {
    await pumpCarbon(
      tester,
      const CarbonSparkline(
        values: [3, 5, 4, 8, 6],
        semanticLabel: 'Pages this week',
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Pages this week')).value,
      '6',
    );
  });

  test("the series' tones read 3:1 on the ground in every carbon", () {
    for (final name in inkIds) {
      for (final b in Brightness.values) {
        final c = inkColors(name, b);
        for (var i = 0; i < 6; i++) {
          // Carbon checks its palette on the theme's background.
          for (final on in [c.background]) {
            expect(
              _contrast(carbonSeriesColor(c, i), on),
              greaterThanOrEqualTo(3),
              reason: '$name by ${b.name}: series $i',
            );
          }
        }
      }
    }
  });
}
