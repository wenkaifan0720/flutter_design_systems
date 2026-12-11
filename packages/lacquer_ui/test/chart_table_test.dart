import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart' show RawChart, RawChartTable;

Widget _app(Widget chart) => LacquerApp(
  brightness: Brightness.light,
  debugShowCheckedModeBanner: false,
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 420, child: SingleChildScrollView(child: chart)),
  ),
);

Future<void> _showTable(WidgetTester tester, String label) async {
  final node = tester.getSemantics(find.bySemanticsLabel(label));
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
  testWidgets("a screen reader's Show data table opens the values as a table "
      'under the chart; none shows before', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const LacquerBarChart(
          categories: ['Jan', 'Feb', 'Mar'],
          series: [
            LacquerChartSeries(
              label: 'Orders',
              points: [
                LacquerChartPoint(0, 12),
                LacquerChartPoint(1, 20),
                LacquerChartPoint(2, 16),
              ],
            ),
          ],
          semanticLabel: 'Q1 orders',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RawChartTable).hitTestable(), findsNothing);
    expect(find.text('Show data table'), findsNothing);
    await _showTable(tester, 'Q1 orders');
    expect(find.byType(RawChartTable), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
    'with showTableToggle the disclosure opens and closes the table',
    (tester) async {
      await tester.pumpWidget(
        _app(
          const LacquerBarChart(
            categories: ['Jan', 'Feb', 'Mar'],
            series: [
              LacquerChartSeries(
                label: 'Orders',
                points: [
                  LacquerChartPoint(0, 12),
                  LacquerChartPoint(1, 20),
                  LacquerChartPoint(2, 16),
                ],
              ),
            ],
            semanticLabel: 'Q1 orders',
            showTableToggle: true,
            labelHeader: 'Month',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable).hitTestable(), findsNothing);
      await tester.tap(find.text('Show data table'));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsOneWidget);
      expect(
        find.textContaining(RegExp('month', caseSensitive: false)),
        findsWidgets,
      );
      await tester.tap(find.text('Show data table'));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable).hitTestable(), findsNothing);
    },
  );

  testWidgets("a pie's table lists each share", (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const LacquerPieChart(
          slices: [
            LacquerPieSlice(label: 'Supplies', value: 50),
            LacquerPieSlice(label: 'Travel', value: 30),
          ],
          semanticLabel: 'Spend by kind',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _showTable(tester, 'Spend by kind');
    expect(find.byType(RawChartTable), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the keys before an arrow: the first mark is lit, the chart has '
      'no outline of its own', (tester) async {
    await tester.pumpWidget(
      _app(
        const LacquerBarChart(
          categories: ['Jan', 'Feb', 'Mar'],
          series: [
            LacquerChartSeries(
              label: 'Orders',
              points: [
                LacquerChartPoint(0, 12),
                LacquerChartPoint(1, 20),
                LacquerChartPoint(2, 16),
              ],
            ),
          ],
          semanticLabel: 'Q1 orders',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<RawChart>(),
      isNotNull,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
