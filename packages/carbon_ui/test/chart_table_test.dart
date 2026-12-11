// A chart's values as a table: a screen reader's "Show data table" opens
// it under the chart, and showTableToggle adds a disclosure that opens and
// closes it for anyone.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget chart) => CarbonApp(
  debugShowCheckedModeBanner: false,
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 420, child: SingleChildScrollView(child: chart)),
  ),
);

// Text that reads [words] in any case (a look may set its labels in
// capitals).
Finder _text(String words) => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      (w.data ?? w.textSpan?.toPlainText() ?? '').toLowerCase() ==
          words.toLowerCase(),
);

Future<void> _showTable(WidgetTester tester, Finder chart) async {
  final node = tester.getSemantics(chart);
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
  testWidgets("bar: a screen reader's Show data table opens the values as a "
      'table under the chart; none shows before', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            const period = 'Q1';
            const months = ['Jan', 'Feb', 'Mar'];
            const orders = <double>[12, 20, 16];
            return CarbonBarChart(
              height: 160,
              categories: months,
              series: [
                RawChartSeries(
                  label: 'Orders',
                  points: [
                    for (final (i, y) in orders.indexed)
                      RawChartPoint(i.toDouble(), y),
                  ],
                ),
              ],
              semanticLabel: '$period monthly orders',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RawChartTable), findsNothing);
    expect(_text('Show data table'), findsNothing);
    await _showTable(tester, find.byType(RawChart));
    expect(find.byType(RawChartTable), findsOneWidget);
    semantics.dispose();
  });
  testWidgets("line: a screen reader's Show data table opens the values as a "
      'table under the chart; none shows before', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            const period = 'January';
            const balances = <double>[90, 100, 94, 106];
            return CarbonLineChart(
              height: 160,
              formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
              series: [
                RawChartSeries(
                  label: 'Balance',
                  points: [
                    for (final (i, y) in balances.indexed)
                      RawChartPoint(i.toDouble(), y),
                  ],
                ),
              ],
              semanticLabel: '$period daily balance',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RawChartTable), findsNothing);
    expect(_text('Show data table'), findsNothing);
    await _showTable(tester, find.byType(RawChart));
    expect(find.byType(RawChartTable), findsOneWidget);
    semantics.dispose();
  });
  testWidgets("area: a screen reader's Show data table opens the values as a "
      'table under the chart; none shows before', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            const period = 'January';
            const totals = <double>[12, 34, 55, 80];
            return CarbonAreaChart(
              height: 160,
              formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
              series: [
                RawChartSeries(
                  label: 'Spent',
                  points: [
                    for (final (i, y) in totals.indexed)
                      RawChartPoint(i.toDouble(), y),
                  ],
                ),
              ],
              semanticLabel: '$period cumulative spending',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RawChartTable), findsNothing);
    expect(_text('Show data table'), findsNothing);
    await _showTable(tester, find.byType(RawChart));
    expect(find.byType(RawChartTable), findsOneWidget);
    semantics.dispose();
  });
  testWidgets("pie: a screen reader's Show data table opens the values as a "
      'table under the chart; none shows before', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            const period = 'Plan A';
            const amounts = <double>[50, 30, 20];
            return CarbonPieChart(
              size: 170,
              slices: [
                RawPieSlice(label: 'Supplies', value: amounts[0]),
                RawPieSlice(label: 'Travel', value: amounts[1]),
                RawPieSlice(label: 'Fees', value: amounts[2]),
              ],
              semanticLabel: '$period budget by category',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RawChartTable), findsNothing);
    expect(_text('Show data table'), findsNothing);
    await _showTable(tester, find.byType(RawPieChart));
    expect(find.byType(RawChartTable), findsOneWidget);
    semantics.dispose();
  });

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
              return CarbonBarChart(
                showTableToggle: true,
                labelHeader: 'Month',
                height: 160,
                categories: months,
                series: [
                  RawChartSeries(
                    label: 'Orders',
                    points: [
                      for (final (i, y) in orders.indexed)
                        RawChartPoint(i.toDouble(), y),
                    ],
                  ),
                ],
                semanticLabel: '$period monthly orders',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable).hitTestable(), findsNothing);
      await tester.tap(_text('Show data table'));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsOneWidget);
      expect(_text('Month'), findsOneWidget);
      await tester.tap(_text('Show data table'));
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
            return CarbonPieChart(
              showTableToggle: true,
              labelHeader: 'Category',
              size: 170,
              slices: [
                RawPieSlice(label: 'Supplies', value: amounts[0]),
                RawPieSlice(label: 'Travel', value: amounts[1]),
                RawPieSlice(label: 'Fees', value: amounts[2]),
              ],
              semanticLabel: '$period budget by category',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(_text('Show data table'));
    await tester.pumpAndSettle();
    expect(_text('Category'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(RawChartTable),
        matching: find.text('50%'),
      ),
      findsOneWidget,
    );
  });
}
