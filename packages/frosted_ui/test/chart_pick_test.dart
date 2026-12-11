// A chart picks a point with the keys or a pointer and reads it out, in the
// look's material: on the mark, never as an outline round the whole chart.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget chart) => FrostedApp(
  debugShowCheckedModeBanner: false,
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 420, child: SingleChildScrollView(child: chart)),
  ),
);

// Text widgets that read [words] anywhere in them, in any case (a look may
// set its labels in capitals).
int _count(WidgetTester tester, String words) => tester
    .widgetList<Text>(find.byType(Text))
    .where(
      (w) => (w.data ?? w.textSpan?.toPlainText() ?? '').toLowerCase().contains(
        words.toLowerCase(),
      ),
    )
    .length;

void main() {
  testWidgets('the keys pick the first group and a reading shows its figure', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            const period = 'Q1';
            const months = ['Jan', 'Feb', 'Mar'];
            const orders = <double>[12, 20, 16];
            return const FrostedBarChart(
              labels: months,
              series: [FrostedChartSeries('Orders', orders)],
              label: '$period monthly orders',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_count(tester, '12'), 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_count(tester, '12'), greaterThan(0));
    // The first arrow lands on the first group, the next steps on.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_count(tester, '20'), greaterThan(0));
  });

  testWidgets('a pointer over a slice reads it', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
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
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final before = _count(tester, 'Supplies');
    final ring = tester.getRect(find.byType(RawPieChart));
    final g = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await g.addPointer(location: Offset.zero);
    addTearDown(g.removePointer);
    // Into the first slice, clockwise from twelve.
    await g.moveTo(
      ring.center + Offset(ring.shortestSide * .3, -ring.shortestSide * .28),
    );
    await tester.pumpAndSettle();
    expect(_count(tester, 'Supplies'), greaterThan(before));
  });
}
