// On the web a screen reader has no custom actions: what a part offers as one
// is a button there (RawWebSemanticsActions, and the swipe row, the chart and
// the refresher that hold one).
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/browser_menu.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// Runs [body] as if in a browser.
void _webTest(String name, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(name, (tester) async {
      RawBrowserMenu.onWeb = true;
      addTearDown(() => RawBrowserMenu.onWeb = kIsWeb);
      final handle = tester.ensureSemantics();
      await body(tester);
      handle.dispose();
    });

// The labels of the buttons a screen reader finds, in its order.
List<String> _buttons(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    if (node.getSemanticsData().flagsCollection.isButton)
      node.getSemanticsData().label,
];

void _press(WidgetTester tester, String label) {
  tester.semantics.tap(find.semantics.byLabel(label));
}

class _Kept extends StatefulWidget {
  const _Kept();

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  Widget build(BuildContext context) => const Text('Route note');
}

void main() {
  final ran = <String>[];
  setUp(ran.clear);
  CustomSemanticsAction named(String label) =>
      CustomSemanticsAction(label: label);

  Widget page(
    Map<CustomSemanticsAction, VoidCallback> actions, {
    bool before = false,
  }) => harness(
    Center(
      child: RawWebSemanticsActions(
        actions: actions,
        before: before,
        child: const SizedBox(width: 200, height: 48, child: _Kept()),
      ),
    ),
  );

  testWidgets('away from the web it is the child alone', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(page({named('Pin'): () {}}));
    expect(_buttons(tester), isEmpty);
    expect(find.byType(Stack), findsNothing);
    handle.dispose();
  });

  _webTest('each action is a button after the child, in order, and the child '
      'keeps its size and state', (tester) async {
    await tester.pumpWidget(
      page({
        named('Pin'): () => ran.add('Pin'),
        named('Archive'): () => ran.add('Archive'),
      }),
    );
    expect(
      tester.getSize(find.byType(RawWebSemanticsActions)),
      const Size(200, 48),
    );
    expect(
      [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          if (node.label.isNotEmpty) node.label,
      ],
      ['Route note', 'Pin', 'Archive'],
    );
    _press(tester, 'Archive');
    _press(tester, 'Pin');
    expect(ran, ['Archive', 'Pin']);
    final state = tester.state(find.byType(_Kept));
    await tester.pumpWidget(page(const {}));
    expect(_buttons(tester), isEmpty);
    expect(tester.state(find.byType(_Kept)), same(state));
    await tester.pumpWidget(page({named('Pin'): () {}}, before: true));
    expect(
      [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          if (node.label.isNotEmpty) node.label,
      ],
      ['Pin', 'Route note'],
    );
  });

  _webTest('a swipe row\'s actions are buttons after the row, until it opens '
      'and shows its own', (tester) async {
    final controller = RawSwipeActionsController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: 56,
            child: RawSwipeActions(
              controller: controller,
              startActions: [
                RawSwipeAction(label: 'Pin', onPressed: () => ran.add('Pin')),
              ],
              endActions: [
                RawSwipeAction(
                  label: 'Delete',
                  onPressed: () => ran.add('Delete'),
                ),
              ],
              actionBuilder: (context, action, details) => Text(action.label),
              child: RawButton(
                onPressed: () => ran.add('row'),
                builder: (context, states, _) =>
                    const SizedBox.expand(child: Text('Route note')),
              ),
            ),
          ),
        ),
      ),
    );
    expect(_buttons(tester), ['Route note', 'Pin', 'Delete']);
    _press(tester, 'Delete');
    _press(tester, 'Route note');
    expect(ran, ['Delete', 'row']);
    controller.openEndActions();
    await tester.pumpAndSettle();
    expect(_buttons(tester).where((b) => b == 'Delete'), hasLength(1));
    expect(_buttons(tester), isNot(contains('Pin')));
    controller.close();
    await tester.pumpAndSettle();
    expect(_buttons(tester), ['Route note', 'Pin', 'Delete']);
  });

  _webTest('a chart\'s data table is a button after the chart, where the app '
      'shows one', (tester) async {
    Widget chart(VoidCallback? onShowTable) => harness(
      SizedBox(
        width: 300,
        child: RawChart(
          semanticLabel: 'Revenue',
          series: const [
            RawChartSeries(
              label: 'Revenue',
              points: [RawChartPoint(0, 820), RawChartPoint(1, 1240)],
            ),
          ],
          onShowTable: onShowTable,
          builder: (context, chart) => SizedBox.fromSize(size: chart.size),
        ),
      ),
    );
    await tester.pumpWidget(chart(() => ran.add('table')));
    expect(_buttons(tester), ['Show data table']);
    _press(tester, 'Show data table');
    expect(ran, ['table']);
    await tester.pumpWidget(chart(null));
    expect(_buttons(tester), isEmpty);
  });

  _webTest('a list that refreshes on a pull has a Refresh button before it', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        SizedBox(
          height: 300,
          child: RawRefreshIndicator(
            onRefresh: () async => ran.add('refresh'),
            indicatorBuilder: (context, details) => const SizedBox(height: 40),
            child: ListView(children: const [Text('Issue 1')]),
          ),
        ),
      ),
    );
    expect(
      [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          if (node.label.isNotEmpty) node.label,
      ],
      ['Refresh', 'Issue 1'],
    );
    _press(tester, 'Refresh');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(ran, ['refresh']);
  });
}
