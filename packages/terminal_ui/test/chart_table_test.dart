import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawChart, RawChartInteraction, RawChartTable;

Widget _app(Widget chart) => TermApp(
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
        const TermLineChart(
          series: [
            TermSeries(label: 'Orders', values: [12, 20, 16]),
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
          const TermLineChart(
            series: [
              TermSeries(label: 'Orders', values: [12, 20, 16]),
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

  testWidgets("a bar chart's table lists each bar", (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const TermBarChart(
          bars: [('Supplies', 50), ('Travel', 30)],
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
        const TermLineChart(
          series: [
            TermSeries(label: 'Orders', values: [12, 20, 16]),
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

  group('bars as lines', () {
    const chart = TermBarChart(
      bars: [('api', 42), ('web', 18), ('worker', 7)],
      unit: 'min',
      semanticLabel: 'Build minutes',
    );

    // The line's shade behind [name]'s row: the ColoredBox the row stands in,
    // round the one the cursor lights.
    Color shadeOf(WidgetTester tester, String name) => tester
        .widget<ColoredBox>(
          find
              .ancestor(of: find.text(name), matching: find.byType(ColoredBox))
              .at(1),
        )
        .color;

    testWidgets('the keys light the first bar, step down the bars and say '
        'each', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(chart));
      await tester.pumpAndSettle();
      expect(shadeOf(tester, 'api').a, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      // Before an arrow: the first bar's line shaded, no other.
      expect(shadeOf(tester, 'api').a, greaterThan(0));
      expect(shadeOf(tester, 'web').a, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(shadeOf(tester, 'api').a, 0);
      expect(shadeOf(tester, 'web').a, greaterThan(0));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Build minutes')).value,
        'web, Build minutes: 18 min',
      );
      semantics.dispose();
    });

    testWidgets('a tap picks the bar on its line; a drag scrolls the page', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const Column(children: [chart, SizedBox(height: 2000)])),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('worker'));
      await tester.pumpAndSettle();
      expect(shadeOf(tester, 'worker').a, greaterThan(0));
      final before = tester.getTopLeft(find.text('api')).dy;
      await tester.drag(find.text('web'), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('api')).dy, lessThan(before - 100));
    });

    testWidgets('tapAndDrag: a vertical drag scrubs down the bars', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const TermBarChart(
            bars: [('api', 42), ('web', 18), ('worker', 7)],
            semanticLabel: 'Build minutes',
            interaction: RawChartInteraction.tapAndDrag,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final from = tester.getCenter(find.text('api'));
      final to = tester.getCenter(find.text('worker'));
      final drag = await tester.startGesture(from);
      await drag.moveTo(from + const Offset(0, 4));
      await drag.moveTo(to);
      await tester.pump();
      expect(shadeOf(tester, 'worker').a, greaterThan(0));
      await drag.up();
    });

    testWidgets('right to left: the names stand at the right', (tester) async {
      await tester.pumpWidget(
        _app(
          const Directionality(textDirection: TextDirection.rtl, child: chart),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('api')).dx,
        greaterThan(tester.getCenter(find.text('42 min')).dx),
      );
    });
  });
}
