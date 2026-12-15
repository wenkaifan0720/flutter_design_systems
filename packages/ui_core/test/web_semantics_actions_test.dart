// On the web a screen reader has no custom actions: what a part offers as one
// is a button there (RawWebSemanticsActions, and the swipe row, the chart and
// the refresher that hold one). Nor can one element be a heading and a button:
// a heading that is pressed is two nodes there (RawPressableHeading, and the
// disclosure and the table that hold one).
import 'dart:ui' show Tristate;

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

/// The identifiers of the nodes in the tree.
Set<String> _identifiers(WidgetTester tester) {
  final found = <String>{};
  void visit(SemanticsNode node) {
    found.add(node.identifier);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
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

  // The button named [label], and the heading it stands in: two nodes.
  (SemanticsData, SemanticsData) headed(WidgetTester tester, String label) {
    final node = tester.semantics.simulatedAccessibilityTraversal().singleWhere(
      (node) => node.getSemanticsData().label == label,
    );
    return (node.parent!.getSemanticsData(), node.getSemanticsData());
  }

  _webTest('a heading that is pressed is a heading round a button', (
    tester,
  ) async {
    for (final level in [null, 3]) {
      await tester.pumpWidget(
        harness(
          RawPressableHeading(
            level: level,
            child: RawButton(
              onPressed: () => ran.add('$level'),
              builder: (context, states, _) => const Text('Returns'),
            ),
          ),
        ),
      );
      final (heading, button) = headed(tester, 'Returns');
      expect(heading.flagsCollection.isHeader, isTrue);
      expect(heading.headingLevel, level ?? 2);
      expect(heading.label, isEmpty);
      expect(heading.hasAction(SemanticsAction.tap), isFalse);
      expect(button.flagsCollection.isHeader, isFalse);
      expect(button.headingLevel, 0);
      expect(button.flagsCollection.isButton, isTrue);
      _press(tester, 'Returns');
    }
    expect(ran, ['null', '3']);
  });

  testWidgets('away from the web a heading that is pressed is one node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        RawPressableHeading(
          level: 3,
          child: RawButton(
            onPressed: () {},
            builder: (context, states, _) => const Text('Returns'),
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.text('Returns'));
    expect(node, isSemantics(label: 'Returns', isHeader: true, isButton: true));
    expect(node.getSemanticsData().headingLevel, 3);
    handle.dispose();
  });

  _webTest('an accordion\'s header is a button in a heading, and says whether '
      'it is open', (tester) async {
    await tester.pumpWidget(
      harness(
        RawAccordion<String>(
          child: RawDisclosure(
            value: 'Returns',
            heading: true,
            headingLevel: 3,
            headerBuilder: (context, details) => RawButton(
              onPressed: details.toggle,
              builder: (context, states, _) => const Text('Returns'),
            ),
            bodyBuilder: (context, details) => ClipRect(
              child: AnimatedBuilder(
                animation: details.animation,
                builder: (context, child) => Align(
                  heightFactor: details.animation.value.clamp(0, 1),
                  child: child,
                ),
                child: const Text('Thirty days'),
              ),
            ),
          ),
        ),
      ),
    );
    for (final open in [false, true, false]) {
      final (heading, button) = headed(tester, 'Returns');
      expect(heading.flagsCollection.isHeader, isTrue);
      expect(heading.headingLevel, 3);
      expect(heading.flagsCollection.isExpanded, Tristate.none);
      expect(button.flagsCollection.isHeader, isFalse);
      expect(button.flagsCollection.isButton, isTrue);
      expect(
        button.flagsCollection.isExpanded,
        open ? Tristate.isTrue : Tristate.isFalse,
      );
      expect(button.controlsNodes ?? const {}, hasLength(open ? 1 : 0));
      expect(find.text('Thirty days'), open ? findsOneWidget : findsNothing);
      _press(tester, 'Returns');
      // The web engine looks for the region in the frame the link is made.
      await tester.pump();
      final link = headed(tester, 'Returns').$2.controlsNodes ?? const {};
      expect(link, hasLength(open ? 0 : 1));
      expect(_identifiers(tester), containsAll(link));
      await tester.pumpAndSettle();
    }
  });

  _webTest('a calendar\'s days are named by their month, and no heading takes '
      'the focus', (tester) async {
    final controller = RawCalendarController(
      firstDate: DateTime(2026),
      lastDate: DateTime(2026, 12, 31),
      initialMonth: DateTime(2026, 9),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        RawCalendarDatePicker(
          controller: controller,
          dayBuilder: (context, day, states) => Text(day.label),
        ),
      ),
    );
    final grid = tester.getSemantics(find.text('September 2026'));
    expect(
      grid,
      isSemantics(label: 'September 2026', isFocusable: true, isHeader: false),
    );
    expect(grid.childrenCount, greaterThan(29));
  });

  _webTest('a table\'s sortable column is a button in a heading', (
    tester,
  ) async {
    final controller = RawDataTableController<int>(
      rows: const [2, 1],
      columns: [
        RawDataColumn(id: 'units', label: 'Units', sortKey: (row) => row),
        const RawDataColumn(id: 'note', label: 'Note'),
      ],
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        RawDataTable<int>(
          controller: controller,
          headerBuilder: (context, column, sort, states) => Text(column.label),
          cellBuilder: (context, row, column) => Text('$row'),
          rowBuilder: (context, row, cells) =>
              Row(children: [for (final cell in cells) Expanded(child: cell)]),
        ),
      ),
    );
    final (heading, button) = headed(tester, 'Units');
    expect(heading.flagsCollection.isHeader, isTrue);
    expect(heading.flagsCollection.isButton, isFalse);
    expect(button.flagsCollection.isButton, isTrue);
    expect(button.flagsCollection.isHeader, isFalse);
    expect(button.value, isEmpty);
    _press(tester, 'Units');
    await tester.pumpAndSettle();
    expect(headed(tester, 'Units').$2.value, isNotEmpty);
    // One that can't be sorted is a heading and nothing else.
    expect(
      tester.getSemantics(find.text('Note')),
      isSemantics(label: 'Note', isHeader: true, isButton: false),
    );
  });
}
