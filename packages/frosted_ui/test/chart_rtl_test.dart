// On a right-to-left page a chart mirrors: the first point stands at the
// right, a pointer picks what is under it, the arrow keys step in reading
// order and a pie runs counter-clockwise from twelve.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget chart) => FrostedApp(
  debugShowCheckedModeBanner: false,
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: Alignment.topRight,
      child: SizedBox(width: 420, child: SingleChildScrollView(child: chart)),
    ),
  ),
);

// Text widgets that read [words] exactly.
int _count(WidgetTester tester, String words) => tester
    .widgetList<Text>(find.byType(Text))
    .where((w) => (w.data ?? w.textSpan?.toPlainText() ?? '') == words)
    .length;

// A mouse, added once per test, that [_hover] moves.
Future<TestGesture> _mouse(WidgetTester tester) async {
  final g = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await g.addPointer(location: Offset.zero);
  addTearDown(g.removePointer);
  return g;
}

Future<void> _hover(WidgetTester tester, TestGesture mouse, Offset at) async {
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
}

Widget _chart(String kind) => Builder(
  builder: (context) {
    switch (kind) {
      case 'bar':
        const period = 'Q1';
        const months = ['Jan', 'Feb', 'Mar'];
        const orders = <double>[12, 20, 16];
        return const FrostedBarChart(
          labels: months,
          series: [FrostedChartSeries('Orders', orders)],
          label: '$period monthly orders',
        );
      case 'line':
        const period = 'January';
        const balances = <double>[90, 100, 94, 106];
        return const FrostedLineChart(
          labels: ['1', '2', '3', '4'],
          series: [FrostedChartSeries('Balance', balances)],
          label: '$period daily balance',
        );
      case 'area':
        const period = 'January';
        const totals = <double>[12, 34, 55, 80];
        return const FrostedAreaChart(
          labels: ['1', '2', '3', '4'],
          series: [FrostedChartSeries('Spent', totals)],
          label: '$period cumulative spending',
        );
      default:
        const period = 'Plan A';
        const amounts = <double>[50, 30, 20];
        return FrostedPieChart(
          slices: [
            FrostedPieSlice('Supplies', amounts[0]),
            FrostedPieSlice('Travel', amounts[1]),
            FrostedPieSlice('Fees', amounts[2]),
          ],
          label: '$period budget by category',
        );
    }
  },
);

void main() {
  for (final (kind, first, second) in [
    ('bar', 'Jan', 'Feb'),
    ('line', '1', '2'),
    ('area', '1', '2'),
  ]) {
    testWidgets('$kind: the first point stands at the right and the keys '
        'step in reading order', (tester) async {
      await tester.pumpWidget(_app(_chart(kind)));
      await tester.pumpAndSettle();
      final plot = tester.getRect(find.byType(RawChart));
      final mouse = await _mouse(tester);
      // Near the right edge, past the values' gutter on the left: the first.
      await _hover(tester, mouse, Offset(plot.right - 12, plot.center.dy));
      expect(_count(tester, first), greaterThan(0));
      // Near the left, past the gutter: not the first.
      await _hover(tester, mouse, Offset(plot.left + 64, plot.center.dy));
      expect(_count(tester, first), 0);
    });

    testWidgets('$kind: the arrow toward the end steps to the next point', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_chart(kind)));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      // Before an arrow the keys stand on the first point.
      expect(_count(tester, first), greaterThan(0));
      // Left is the reading order's next on a right-to-left page.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(_count(tester, second), greaterThan(0));
    });
  }

  testWidgets('pie: the first slice runs counter-clockwise from twelve', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_chart('pie')));
    await tester.pumpAndSettle();
    final ring = tester.getRect(find.byType(RawPieChart));
    final mouse = await _mouse(tester);
    // Up and to the left of the middle, on the band: the first slice.
    await _hover(
      tester,
      mouse,
      ring.center + Offset(-ring.shortestSide * .3, -ring.shortestSide * .28),
    );
    expect(_count(tester, 'Supplies'), 2);
    // Up and to the right: the last.
    await _hover(
      tester,
      mouse,
      ring.center + Offset(ring.shortestSide * .3, -ring.shortestSide * .28),
    );
    expect(_count(tester, 'Fees'), 2);
  });
}
