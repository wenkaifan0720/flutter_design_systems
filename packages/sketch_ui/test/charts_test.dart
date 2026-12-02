// What each chart does: a hover picks a point and a panel reads it, the
// bars read a category, the donut a slice, the sparkline says its last
// value, the x axis reads from the right in RTL, and the series' tones
// read 3:1 in every sketch.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart' show sketchSeriesColor;
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';
import 'palettes.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

const _days = ['Mon', 'Tue', 'Wed'];

const _pages = [
  SketchChartSeries(
    label: 'Pages',
    points: [
      SketchChartPoint(0, 12),
      SketchChartPoint(1, 30),
      SketchChartPoint(2, 18),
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
    await pumpSketch(
      tester,
      SketchLineChart(
        semanticLabel: 'Pages a day',
        series: _pages,
        formatX: (x) => _days[x.round()],
      ),
    );
    expect(find.text('Tue'), findsNothing);
    final mouse = await _hover(
      tester,
      tester.getCenter(find.byType(SketchLineChart)),
    );
    expect(find.text('Tue'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    await mouse.moveTo(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(find.text('Tue'), findsNothing);
  });

  testWidgets('a chart is named to a screen reader', (tester) async {
    await pumpSketch(
      tester,
      const SketchAreaChart(semanticLabel: 'Pages a day', series: _pages),
    );
    expect(find.bySemanticsLabel(RegExp('Pages a day')), findsWidgets);
  });

  testWidgets('two series or more are named in a legend', (tester) async {
    await pumpSketch(
      tester,
      const SketchLineChart(
        semanticLabel: 'Reading',
        series: [
          SketchChartSeries(
            label: 'Pages',
            points: [SketchChartPoint(0, 1), SketchChartPoint(1, 2)],
          ),
          SketchChartSeries(
            label: 'Minutes',
            points: [SketchChartPoint(0, 3), SketchChartPoint(1, 1)],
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
    SketchChartPointRef? picked;
    await pumpSketch(
      tester,
      SketchBarChart(
        semanticLabel: 'Books finished',
        categories: const ['Sep', 'Oct', 'Nov'],
        series: const [
          SketchChartSeries(
            label: 'Books',
            points: [
              SketchChartPoint(0, 3),
              SketchChartPoint(1, 5),
              SketchChartPoint(2, 4),
            ],
          ),
        ],
        onActivePointChanged: (p) => picked = p,
      ),
    );
    await _hover(tester, tester.getCenter(find.byType(SketchBarChart)));
    expect(picked?.index, 1);
    expect(find.text('Oct'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });

  for (final direction in TextDirection.values) {
    testWidgets('the x axis reads from the start in ${direction.name}', (
      tester,
    ) async {
      SketchChartPointRef? picked;
      await pumpSketch(
        tester,
        SketchLineChart(
          semanticLabel: 'Pages a day',
          series: _pages,
          onActivePointChanged: (p) => picked = p,
        ),
        direction: direction,
      );
      final box = tester.getRect(find.byType(SketchLineChart));
      await _hover(tester, Offset(box.right - 50, box.center.dy));
      expect(picked?.index, direction == TextDirection.rtl ? 0 : 2);
    });
  }

  testWidgets('a donut reads the slice under the pointer', (tester) async {
    int? picked;
    await pumpSketch(
      tester,
      SketchPieChart(
        semanticLabel: 'Reading by shelf',
        centerLabel: const Text('42'),
        centerCaption: const Text('books'),
        slices: const [
          SketchPieSlice(label: 'Fiction', value: 24),
          SketchPieSlice(label: 'Poetry', value: 10),
          SketchPieSlice(label: 'Essays', value: 8),
        ],
        onActiveSliceChanged: (i) => picked = i,
      ),
    );
    expect(find.text('42'), findsOneWidget);
    expect(find.text('Poetry · 24%'), findsOneWidget);
    // The donut stands 200 square at the top of the chart, its ring from
    // 56 to 94 out: 75 to the right of its centre is the first slice.
    final chart = tester.getRect(find.byType(SketchPieChart));
    await _hover(tester, Offset(chart.center.dx + 75, chart.top + 100));
    expect(picked, 0);
    expect(find.text('57%'), findsOneWidget);
  });

  testWidgets('a sparkline says its name and its last value', (tester) async {
    await pumpSketch(
      tester,
      const SketchSparkline(
        values: [3, 5, 4, 8, 6],
        semanticLabel: 'Pages this week',
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Pages this week')).value,
      '6',
    );
  });

  test("the series' tones read 3:1 on the ground in every sketch", () {
    for (final name in inkIds) {
      for (final b in Brightness.values) {
        final c = inkColors(name, b);
        for (var i = 0; i < 6; i++) {
          for (final on in [c.paper, c.surface]) {
            expect(
              _contrast(sketchSeriesColor(c, i), on),
              greaterThanOrEqualTo(3),
              reason: '$name by ${b.name}: series $i',
            );
          }
        }
      }
    }
  });
}
