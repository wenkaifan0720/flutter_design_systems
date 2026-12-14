// Row B's data: the table, data table, tree, timeline, reorderable list and
// swipe actions; presses, keys and what a screen reader hears; the theme's
// slots; right to left, large text and rest.
import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/guidelines.dart';

import 'support.dart';

typedef _Row = ({String subject, int minutes});

HologramDataTableController<_Row> _sessions({int? pageSize}) =>
    HologramDataTableController<_Row>(
      rows: const [
        (subject: 'Biology', minutes: 50),
        (subject: 'Chemistry', minutes: 25),
        (subject: 'History', minutes: 40),
      ],
      columns: [
        HologramDataColumn<_Row>(
          id: 'subject',
          label: 'Subject',
          sortKey: (r) => r.subject,
        ),
        HologramDataColumn<_Row>(
          id: 'minutes',
          label: 'Minutes',
          numeric: true,
          sortKey: (r) => r.minutes,
        ),
      ],
      pageSize: pageSize,
    );

Widget _cell(BuildContext context, _Row r, HologramDataColumn<_Row> column) =>
    Text(column.id == 'subject' ? r.subject : '${r.minutes}');

HologramTreeController<String> _folders() => HologramTreeController<String>(
  roots: const ['Courses', 'Archive'],
  childrenOf: (n) => switch (n) {
    'Courses' => const ['Biology', 'Chemistry'],
    'Archive' => const ['Last term'],
    _ => const [],
  },
);

Iterable<HologramSurface> _segments(WidgetTester tester) => tester
    .widgetList<HologramSurface>(find.byType(HologramSurface))
    .where((s) => s.kind == HologramSurfaceKind.segment);

class _All extends StatefulWidget {
  const _All();

  @override
  State<_All> createState() => _AllState();
}

class _AllState extends State<_All> {
  final _table = _sessions(pageSize: 2);
  final _tree = _folders()..expand('Courses');
  var _items = const ['One', 'Two', 'Three'];

  @override
  void dispose() {
    _table.dispose();
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const HologramTable(
        semanticLabel: 'Week',
        columns: [
          HologramTableColumn('Task', flex: 2),
          HologramTableColumn('Hours', numeric: true),
        ],
        rows: [
          [Text('Lab report'), Text('6.5')],
          [Text('Essay'), Text('3')],
        ],
      ),
      const SizedBox(height: 16),
      HologramDataTable<_Row>(
        controller: _table,
        selectable: true,
        cellBuilder: _cell,
      ),
      const SizedBox(height: 16),
      HologramTreeView<String>(controller: _tree, labelOf: (n) => n),
      const SizedBox(height: 16),
      const HologramTimeline(
        entries: [
          HologramTimelineEntry(title: 'Packed', time: '09:10'),
          HologramTimelineEntry(
            title: 'On its way',
            status: HologramTimelineStatus.current,
          ),
          HologramTimelineEntry(
            title: 'Delivered',
            status: HologramTimelineStatus.upcoming,
          ),
        ],
      ),
      const SizedBox(height: 16),
      HologramReorderableList<String>(
        shrinkWrap: true,
        items: _items,
        labelOf: (s) => s,
        onReorder: (from, to) => setState(() {
          final next = [..._items];
          next.insert(to, next.removeAt(from));
          _items = next;
        }),
      ),
      const SizedBox(height: 16),
      HologramSwipeActions(
        endActions: [HologramSwipeAction(label: 'Archive', onPressed: () {})],
        child: const HologramListRow(title: Text('Lab report')),
      ),
    ],
  );
}

void main() {
  setUpAll(loadSora);

  group('table', () {
    testWidgets('a table in a labelled section keeps a node of its own', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpHost(
        tester,
        Semantics(
          label: 'This week',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 400,
                child: HologramTable(
                  columns: [HologramTableColumn('Task')],
                  rows: [
                    [Text('Lab report')],
                  ],
                ),
              ),
              HologramButton(onPressed: () {}, child: const Text('More')),
            ],
          ),
        ),
      );
      // Merged into the section, the table took its button as a row.
      expect(tester.takeException(), isNull);
      final table = tester.getSemantics(find.byType(HologramTable));
      expect(table.role, SemanticsRole.table);
      table.visitChildren((row) {
        expect(row.role, SemanticsRole.row);
        return true;
      });
      semantics.dispose();
    });

    testWidgets('a screen reader hears a table of rows and cells', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 360,
            child: HologramTable(
              semanticLabel: 'Week',
              columns: [
                HologramTableColumn('Task'),
                HologramTableColumn('Hours', numeric: true),
              ],
              rows: [
                [Text('Lab report'), Text('6.5')],
              ],
            ),
          ),
        ),
      );
      final table = tester.getSemantics(find.bySemanticsLabel('Week'));
      expect(table.getSemanticsData().role, SemanticsRole.table);
      expect(find.text('6.5'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('data table', () {
    testWidgets('a press on a name sorts by it; again turns it', (
      tester,
    ) async {
      final table = _sessions();
      addTearDown(table.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: HologramDataTable<_Row>(
              controller: table,
              cellBuilder: _cell,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Minutes'));
      await tester.pumpAndSettle();
      expect(table.pageRows.first.minutes, 25);
      await tester.tap(find.text('Minutes'));
      await tester.pumpAndSettle();
      expect(table.pageRows.first.minutes, 50);
    });

    testWidgets('a press selects a row, which lights', (tester) async {
      final table = _sessions();
      addTearDown(table.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: HologramDataTable<_Row>(
              controller: table,
              selectable: true,
              cellBuilder: _cell,
            ),
          ),
        ),
      );
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(table.selectedRows.single.subject, 'History');
      expect(
        _segments(tester).where((s) => s.states.contains(WidgetState.selected)),
        hasLength(1),
      );
    });

    testWidgets('the keys move along the rows and Enter opens one', (
      tester,
    ) async {
      final table = _sessions();
      addTearDown(table.dispose);
      _Row? opened;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: HologramDataTable<_Row>(
              controller: table,
              onActivate: (r) => opened = r,
              cellBuilder: _cell,
            ),
          ),
        ),
      );
      // The two names, then the rows.
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(opened?.subject, 'Chemistry');
    });

    testWidgets('a narrow table stands each row as a block', (tester) async {
      final table = _sessions();
      addTearDown(table.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 200,
            child: HologramDataTable<_Row>(
              controller: table,
              cellBuilder: _cell,
            ),
          ),
        ),
      );
      // Each row names its other columns.
      expect(find.text('Minutes'), findsNWidgets(4));
      expect(tester.takeException(), isNull);
    });

    testWidgets('pages show their keys under it', (tester) async {
      final table = _sessions(pageSize: 2);
      addTearDown(table.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: HologramDataTable<_Row>(
              controller: table,
              cellBuilder: _cell,
            ),
          ),
        ),
      );
      expect(find.byType(HologramPagination), findsOneWidget);
      expect(find.text('History'), findsNothing);
    });
  });

  group('tree', () {
    testWidgets('a branch opens and closes; a row is chosen', (tester) async {
      final tree = _folders();
      addTearDown(tree.dispose);
      String? chosen;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: HologramTreeView<String>(
              controller: tree,
              labelOf: (n) => n,
              onActivate: (n) => chosen = n,
            ),
          ),
        ),
      );
      expect(find.text('Biology'), findsNothing);
      await tester.tap(find.byType(AnimatedRotation).first);
      await tester.pumpAndSettle();
      expect(find.text('Biology'), findsOneWidget);
      await tester.tap(find.text('Biology'));
      await tester.pumpAndSettle();
      expect(chosen, 'Biology');
    });

    testWidgets('Right opens the branch the keys hold, lit', (tester) async {
      final tree = _folders();
      addTearDown(tree.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: HologramTreeView<String>(
              controller: tree,
              labelOf: (n) => n,
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(tree.isExpanded('Courses'), isTrue);
      expect(
        _segments(tester).where((s) => s.states.contains(WidgetState.focused)),
        hasLength(1),
      );
    });
  });

  group('timeline', () {
    testWidgets('a screen reader hears a list of its entries', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 320,
            child: HologramTimeline(
              entries: [
                HologramTimelineEntry(title: 'Packed', time: '09:10'),
                HologramTimelineEntry(
                  title: 'Delivered',
                  status: HologramTimelineStatus.upcoming,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Packed'), findsOneWidget);
      expect(find.text('09:10'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.byType(HologramTimeline))
            .getSemanticsData()
            .role,
        SemanticsRole.list,
      );
      semantics.dispose();
    });
  });

  group('reorderable list and swipe', () {
    testWidgets('Alt+Down on a handle moves its item', (tester) async {
      var items = const ['One', 'Two', 'Three'];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            height: 400,
            child: StatefulBuilder(
              builder: (context, setState) => HologramReorderableList<String>(
                items: items,
                labelOf: (s) => s,
                onReorder: (from, to) => setState(() {
                  final next = [...items];
                  next.insert(to, next.removeAt(from));
                  items = next;
                }),
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(items, ['Two', 'One', 'Three']);
    });

    testWidgets('a swipe from the end shows the actions; one runs', (
      tester,
    ) async {
      var archived = false;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: HologramSwipeActions(
              endActions: [
                HologramSwipeAction(
                  label: 'Archive',
                  onPressed: () => archived = true,
                ),
              ],
              child: const HologramListRow(title: Text('Lab report')),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Lab report'), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(find.text('Archive'), findsOneWidget);
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(archived, isTrue);
    });
  });

  testWidgets("the theme's slots style the data parts' words", (tester) async {
    const magenta = Color(0xFFFF00FF);
    const look = RawStyle(foregroundColor: WidgetStatePropertyAll(magenta));
    final table = _sessions();
    final tree = _folders();
    addTearDown(table.dispose);
    addTearDown(tree.dispose);
    for (final (slot, part) in <(String, Widget)>[
      (
        'tableStyle',
        const HologramTable(
          columns: [HologramTableColumn('Task')],
          rows: [
            [Text('Lab report')],
          ],
        ),
      ),
      (
        'dataTableStyle',
        HologramDataTable<_Row>(controller: table, cellBuilder: _cell),
      ),
      (
        'treeViewStyle',
        HologramTreeView<String>(controller: tree, labelOf: (n) => n),
      ),
      (
        'timelineStyle',
        const HologramTimeline(
          entries: [HologramTimelineEntry(title: 'Packed')],
        ),
      ),
      (
        'reorderableListStyle',
        HologramReorderableList<String>(
          shrinkWrap: true,
          items: const ['One'],
          labelOf: (s) => s,
          onReorder: (_, _) {},
        ),
      ),
    ]) {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: Builder(
              builder: (context) {
                final t = HologramTheme.of(context);
                return HologramTheme(
                  data: switch (slot) {
                    'tableStyle' => t.copyWith(tableStyle: look),
                    'dataTableStyle' => t.copyWith(dataTableStyle: look),
                    'treeViewStyle' => t.copyWith(treeViewStyle: look),
                    'timelineStyle' => t.copyWith(timelineStyle: look),
                    _ => t.copyWith(reorderableListStyle: look),
                  },
                  child: part,
                );
              },
            ),
          ),
        ),
      );
      final painted = tester
          .widgetList<RichText>(find.byType(RichText))
          .any((r) => r.text.style?.color == magenta);
      expect(painted, isTrue, reason: slot);
    }
  });

  for (final (name, scale, direction) in [
    ('English', 1.0, TextDirection.ltr),
    ('large text', 2.0, TextDirection.ltr),
    ('right to left', 1.0, TextDirection.rtl),
  ]) {
    testWidgets('$name: the data parts lay out and pass the shared checks', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(420, 3200)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(420, 3200),
            textScaler: TextScaler.linear(scale),
          ),
          child: HologramApp(
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            home: const _All(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(tapTargetReachGuideline));
      await expectLater(tester, meetsGuideline(overflowGuideline));
      expect(tester.takeException(), isNull);
      // At rest nothing is scheduled: no frame of work.
      expect(tester.binding.hasScheduledFrame, isFalse);
      semantics.dispose();
    });
  }
}
