import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
// The rule a Ledger control draws under itself as its keys' focus.
// ignore: implementation_imports
import 'package:ledger_ui/src/ledger/components/pressable/pressable.dart'
    show LedgerFocusRing;
import 'package:ui_core/ui_core.dart' show RawChart, RawChartTable, RawPieChart;

Widget _app(Widget chart, {TextDirection direction = TextDirection.ltr}) =>
    LedgerApp(
      currency: 'USD',
      brightness: Brightness.light,
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 420,
            child: SingleChildScrollView(child: chart),
          ),
        ),
      ),
    );

const _bars = LedgerMonthBars(
  values: [12, 20, 16, 9, 14, 18],
  months: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
  semanticLabel: 'Orders',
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

Future<void> _focusChart(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
  expect(
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<RawChart>(),
    isNotNull,
  );
}

void main() {
  testWidgets("a screen reader's Show data table opens the values as a table "
      'under the chart; none shows before', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(_bars));
    await tester.pumpAndSettle();
    expect(find.byType(RawChartTable), findsNothing);
    expect(find.text('Show data table'), findsNothing);
    await _showTable(tester, find.byType(RawChart));
    expect(find.byType(RawChartTable).hitTestable(), findsOneWidget);
    expect(find.text('Jan'), findsWidgets);
    semantics.dispose();
  });

  testWidgets(
    'with showTableToggle the disclosure opens and closes the table',
    (tester) async {
      await tester.pumpWidget(
        _app(
          const LedgerMonthBars(
            values: [12, 20, 16],
            months: ['Jan', 'Feb', 'Mar'],
            semanticLabel: 'Orders',
            showTableToggle: true,
            labelHeader: 'Month',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable).hitTestable(), findsNothing);
      await tester.tap(find.text('Show data table'));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable).hitTestable(), findsOneWidget);
      expect(find.text('MONTH'), findsOneWidget);
      await tester.tap(find.text('Show data table'));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable).hitTestable(), findsNothing);
    },
  );

  testWidgets("a pie's table lists each share", (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const LedgerPieChart(
          shares: [LedgerShare('Supplies', 50), LedgerShare('Travel', 30)],
          label: Text('Budget'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _showTable(tester, find.byType(RawPieChart));
    expect(find.byType(RawChartTable).hitTestable(), findsOneWidget);
    expect(find.text('Supplies'), findsWidgets);
    semantics.dispose();
  });

  testWidgets('the keys before an arrow: the first bar is lit with its figure '
      'ruled under, and no rule stands round the chart', (tester) async {
    await tester.pumpWidget(_app(_bars));
    await tester.pumpAndSettle();
    expect(find.text('12'), findsNothing);
    await _focusChart(tester);
    expect(find.text('12'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('12'),
        matching: find.byType(LedgerFocusRing),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byType(RawChart),
        matching: find.byType(LedgerFocusRing),
      ),
      findsNothing,
    );
    // The first arrow picks the mark the focus stands on; the next steps on.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('12'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('20'), findsOneWidget);
    expect(find.text('12'), findsNothing);
  });

  testWidgets('a pointer pick lights its bar without the rule', (tester) async {
    await tester.pumpWidget(_app(_bars));
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byType(RawChart));
    await tester.tapAt(Offset(box.left + box.width / 12, box.center.dy));
    await tester.pumpAndSettle();
    expect(find.text('12'), findsOneWidget);
    expect(find.byType(LedgerFocusRing), findsNothing);
  });

  testWidgets('in a right-to-left page the plot mirrors: the first month '
      'stands at the right and the arrow toward the end steps left', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_bars, direction: TextDirection.rtl));
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byType(RawChart));
    expect(tester.getCenter(find.text('Jan')).dx, greaterThan(box.center.dx));
    expect(tester.getCenter(find.text('Jun')).dx, lessThan(box.center.dx));
    await _focusChart(tester);
    final first = tester.getCenter(find.text('12'));
    expect(first.dx, greaterThan(box.center.dx));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('20')).dx, lessThan(first.dx));
  });

  testWidgets('the step total and the goal chart pick and say their points', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            LedgerStepTotal(
              steps: const [(1, 1150), (3, 35), (12, 120)],
              days: 30,
              high: 1500,
              grid: const [LedgerGridLine(1000, '1k')],
              month: DateTime(2026, 11),
              semanticLabel: 'Bills',
            ),
            const LedgerGoalChart(
              history: [(0, 10), (1, 14), (2, 19)],
              projection: [(4, 30)],
              months: 6,
              target: 40,
              low: 0,
              high: 50,
              grid: [LedgerGridLine(40, '40')],
              targetLabel: Text('Goal 40'),
              keys: ['J', 'F', 'M', 'A', 'M', 'J'],
              semanticLabel: 'Savings',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RawChart), findsNWidgets(2));
    expect(find.bySemanticsLabel('Bills'), findsOneWidget);
    expect(find.bySemanticsLabel('Savings'), findsOneWidget);
    await _focusChart(tester);
    expect(find.text('1,150'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('1,185'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('10'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("a sparkline says its first and last values in the reader's "
      'words', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(const LedgerSparkline(label: 'Balance', values: [3, 5, 4, 6, 8])),
    );
    await tester.pumpAndSettle();
    final node = tester.getSemantics(find.bySemanticsLabel('Balance'));
    expect(node.value, '3.00 to 8.00');
    semantics.dispose();
  });
}
