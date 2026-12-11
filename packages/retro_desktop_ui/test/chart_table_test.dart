import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
// ignore: implementation_imports
import 'package:retro_desktop_ui/src/retro_desktop/press.dart'
    show RetroDesktopHighlight;
import 'package:ui_core/ui_core.dart'
    show RawChart, RawChartInteraction, RawChartTable;

Widget _app(Widget chart) => RetroDesktopApp(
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
        const RetroDesktopBarChart(
          labels: ['Jan', 'Feb', 'Mar'],
          series: [
            RetroDesktopChartSeries('Orders', [12, 20, 16]),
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
          const RetroDesktopBarChart(
            labels: ['Jan', 'Feb', 'Mar'],
            series: [
              RetroDesktopChartSeries('Orders', [12, 20, 16]),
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
        const RetroDesktopPieChart(
          semanticLabel: 'Spend by kind',
          labels: ['Supplies', 'Travel'],
          series: [
            RetroDesktopChartSeries('Spend', [50, 30]),
          ],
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
        const RetroDesktopBarChart(
          labels: ['Jan', 'Feb', 'Mar'],
          series: [
            RetroDesktopChartSeries('Orders', [12, 20, 16]),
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

  group('a tree of shares', () {
    const tree = RetroDesktopTreeBars(
      semanticLabel: 'Disk use',
      rows: [
        RetroDesktopTreeRow('Pictures', '538 MB', share: .39, isExpanded: true),
        RetroDesktopTreeRow('Scans', '412 MB', share: .3, level: 1),
        RetroDesktopTreeRow('Mail', '96 MB', share: .07),
      ],
      totalName: Text('Total'),
      total: '1,046 MB',
    );

    // The picked row's wash and ring, under the rows.
    Finder lit() => find.descendant(
      of: find.byType(RawChart),
      matching: find.byType(RetroDesktopHighlight),
    );

    void expectLitOn(WidgetTester tester, String name, {required bool ring}) {
      expect(lit(), findsOneWidget);
      final y = tester.getCenter(find.text(name)).dy;
      final band = tester.getRect(lit());
      expect(band.top, lessThan(y), reason: name);
      expect(band.bottom, greaterThan(y), reason: name);
      expect(tester.widget<RetroDesktopHighlight>(lit()).focused, ring);
    }

    testWidgets('the keys light the first row, step down the rows and say '
        'each', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(tree));
      await tester.pumpAndSettle();
      expect(lit(), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Disk use')).value,
        'Total 1,046 MB',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expectLitOn(tester, 'Pictures', ring: true);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expectLitOn(tester, 'Scans', ring: true);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Disk use')).value,
        'Scans, 412 MB, Share: 30%',
      );
      semantics.dispose();
    });

    testWidgets('a tap picks the row under it, washed with no ring; a drag '
        'scrolls the window', (tester) async {
      await tester.pumpWidget(
        _app(Column(children: [tree, const SizedBox(height: 2000)])),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mail'));
      await tester.pumpAndSettle();
      expectLitOn(tester, 'Mail', ring: false);
      final before = tester.getTopLeft(find.text('Pictures')).dy;
      await tester.drag(find.text('Scans'), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Pictures')).dy,
        lessThan(before - 100),
      );
    });

    testWidgets('tapAndDrag: a vertical drag scrubs down the rows', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const RetroDesktopTreeBars(
            semanticLabel: 'Disk use',
            interaction: RawChartInteraction.tapAndDrag,
            rows: [
              RetroDesktopTreeRow('Pictures', '538 MB', share: .39),
              RetroDesktopTreeRow('Scans', '412 MB', share: .3),
              RetroDesktopTreeRow('Mail', '96 MB', share: .07),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final from = tester.getCenter(find.text('Pictures'));
      final drag = await tester.startGesture(from);
      await drag.moveTo(from + const Offset(0, 4));
      await drag.moveTo(tester.getCenter(find.text('Mail')));
      await tester.pump();
      expectLitOn(tester, 'Mail', ring: false);
      await drag.up();
    });

    testWidgets('the rows stand where they stood: picking adds no room', (
      tester,
    ) async {
      await tester.pumpWidget(_app(tree));
      await tester.pumpAndSettle();
      final rows = [
        for (final name in ['Pictures', 'Scans', 'Mail', 'Total'])
          tester.getTopLeft(find.text(name)).dy,
      ];
      // Four apart, the total after its rule.
      expect(rows[1] - rows[0], rows[2] - rows[1]);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect([
        for (final name in ['Pictures', 'Scans', 'Mail', 'Total'])
          tester.getTopLeft(find.text(name)).dy,
      ], rows);
    });
  });
}
