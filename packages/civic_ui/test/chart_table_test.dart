// A screen reader's "Show data table" opens the chart's own fold, the
// table under it.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawChart;

Widget _app(Widget chart) => CivicApp(
  debugShowCheckedModeBanner: false,
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 420, child: SingleChildScrollView(child: chart)),
  ),
);

void main() {
  testWidgets("a screen reader's Show data table opens the fold", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const CivicBarChart(
          height: 180,
          title: Text('Orders, first quarter'),
          labelHeader: 'Month',
          labels: ['Jan', 'Feb', 'Mar'],
          series: [
            CivicChartSeries('Orders', [12, 20, 16]),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Month').hitTestable(), findsNothing);
    final node = tester.getSemantics(find.byType(RawChart));
    final id = CustomSemanticsAction.getIdentifier(
      const CustomSemanticsAction(label: 'Show data table'),
    );
    tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
      node.id,
      SemanticsAction.customAction,
      id,
    );
    await tester.pumpAndSettle();
    expect(find.text('Month').hitTestable(), findsOneWidget);
    semantics.dispose();
  });
}
