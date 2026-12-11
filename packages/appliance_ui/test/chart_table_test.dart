// A chart's values as a table: a screen reader's "Show data table" opens
// it under the chart, and showTableToggle adds a disclosure that opens and
// closes it for anyone.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawChartTable;

Widget _app(Widget chart) => ApplianceApp(
  debugShowCheckedModeBanner: false,
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 420, child: SingleChildScrollView(child: chart)),
  ),
);

Future<void> _showTable(WidgetTester tester, String label) async {
  final node = tester.getSemantics(find.bySemanticsLabel(label).first);
  final id = CustomSemanticsAction.getIdentifier(
    const CustomSemanticsAction(label: 'Show data table'),
  );
  tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
    node.id,
    SemanticsAction.customAction,
    id,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    "${'bar'}: a screen reader's Show data table opens the values as a "
    'table under the chart; none shows before',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              const period = 'Q1';
              const months = ['Jan', 'Feb', 'Mar'];
              const orders = <double>[12, 20, 16];
              return const ApplianceBarChart(
                labels: months,
                series: [ApplianceChartSeries('Orders', orders)],
                semanticLabel: '$period monthly orders',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsNothing);
      expect(find.text('Show data table'), findsNothing);
      await _showTable(tester, 'Q1 monthly orders');
      expect(find.byType(RawChartTable), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets(
    "${'line'}: a screen reader's Show data table opens the values as a "
    'table under the chart; none shows before',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              const period = 'January';
              const balances = <double>[90, 100, 94, 106];
              return const ApplianceLineChart(
                labels: ['1', '2', '3', '4'],
                series: [ApplianceChartSeries('Balance', balances)],
                semanticLabel: '$period daily balance',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsNothing);
      expect(find.text('Show data table'), findsNothing);
      await _showTable(tester, 'January daily balance');
      expect(find.byType(RawChartTable), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets(
    "${'area'}: a screen reader's Show data table opens the values as a "
    'table under the chart; none shows before',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              const period = 'January';
              const totals = <double>[12, 34, 55, 80];
              return const ApplianceAreaChart(
                labels: ['1', '2', '3', '4'],
                series: [ApplianceChartSeries('Spent', totals)],
                semanticLabel: '$period cumulative spending',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsNothing);
      expect(find.text('Show data table'), findsNothing);
      await _showTable(tester, 'January cumulative spending');
      expect(find.byType(RawChartTable), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets(
    "${'pie'}: a screen reader's Show data table opens the values as a "
    'table under the chart; none shows before',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              const period = 'Plan A';
              const amounts = <double>[50, 30, 20];
              return ApplianceDonutChart(
                slices: [
                  ('Supplies', amounts[0]),
                  ('Travel', amounts[1]),
                  ('Fees', amounts[2]),
                ],
                semanticLabel: '$period budget by category',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsNothing);
      expect(find.text('Show data table'), findsNothing);
      await _showTable(tester, 'Plan A budget by category');
      expect(find.byType(RawChartTable), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets(
    'with showTableToggle the disclosure opens and closes the table',
    (tester) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              const period = 'Q1';
              const months = ['Jan', 'Feb', 'Mar'];
              const orders = <double>[12, 20, 16];
              return const ApplianceBarChart(
                showTableToggle: true,
                labelHeader: 'Month',
                labels: months,
                series: [ApplianceChartSeries('Orders', orders)],
                semanticLabel: '$period monthly orders',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable).hitTestable(), findsNothing);
      await tester.tap(find.text('Show data table'));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsOneWidget);
      expect(find.text('Month'), findsOneWidget);
      expect(find.text('Feb'), findsWidgets);
      await tester.tap(find.text('Show data table'));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable).hitTestable(), findsNothing);
    },
  );

  testWidgets("a pie's table lists each share", (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            const period = 'Plan A';
            const amounts = <double>[50, 30, 20];
            return ApplianceDonutChart(
              showTableToggle: true,
              labelHeader: 'Category',
              slices: [
                ('Supplies', amounts[0]),
                ('Travel', amounts[1]),
                ('Fees', amounts[2]),
              ],
              semanticLabel: '$period budget by category',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show data table'));
    await tester.pumpAndSettle();
    expect(find.text('Category'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(RawChartTable),
        matching: find.text('50%'),
      ),
      findsOneWidget,
    );
  });
}
