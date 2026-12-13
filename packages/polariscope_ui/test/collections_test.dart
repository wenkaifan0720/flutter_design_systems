import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

typedef _Row = ({String name, int hours});

const _rows = <_Row>[
  (name: 'Northwind', hours: 12),
  (name: 'Contoso', hours: 3),
  (name: 'Fabrikam', hours: 8),
];

PolariscopeDataTableController<_Row> _controller({int? pageSize}) =>
    PolariscopeDataTableController(
      rows: _rows,
      rowKey: (r) => r.name,
      pageSize: pageSize,
      columns: [
        PolariscopeDataColumn(
          id: 'name',
          label: 'Client',
          sortKey: (r) => r.name,
        ),
        PolariscopeDataColumn(
          id: 'hours',
          label: 'Hours',
          numeric: true,
          sortKey: (r) => r.hours,
        ),
      ],
    );

Widget _cell(BuildContext context, _Row r, PolariscopeDataColumn<_Row> c) =>
    Text(c.id == 'name' ? r.name : '${r.hours}');

class _Node {
  const _Node(this.name, [this.children = const []]);
  final String name;
  final List<_Node> children;
}

const _roots = [
  _Node('Northwind', [_Node('Brand'), _Node('Report')]),
  _Node('Internal'),
];

void main() {
  testWidgets('a table is heard by rows and cells', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: PolariscopeTable(
            semanticLabel: 'Hours',
            columns: [
              PolariscopeTableColumn('Project'),
              PolariscopeTableColumn('Hours', numeric: true),
            ],
            rows: [
              [Text('Brand'), Text('12')],
              [Text('Report'), Text('8')],
            ],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Hours'), findsWidgets);
    final cell = tester.getSemantics(find.text('12'));
    expect(cell.label, '12');
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics && w.properties.role == SemanticsRole.columnHeader,
      ),
      findsNWidgets(2),
    );
    handle.dispose();
  });

  testWidgets('a data table sorts, chooses and pages', (tester) async {
    final controller = _controller(pageSize: 2);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 420,
          child: PolariscopeDataTable<_Row>(
            controller: controller,
            cellBuilder: _cell,
          ),
        ),
      ),
    );
    expect(find.text('Fabrikam'), findsNothing);
    await tester.tap(find.text('Hours'));
    await tester.pumpAndSettle();
    expect(controller.pageRows.first.name, 'Contoso');
    await tester.tap(find.text('Contoso'));
    await tester.pumpAndSettle();
    expect(controller.selectedRows.map((r) => r.name), ['Contoso']);
    await tester.tap(find.bySemanticsLabel('Select all'));
    await tester.pumpAndSettle();
    expect(controller.selectedRows.length, 2);
    controller.goToPage(1);
    await tester.pumpAndSettle();
    expect(find.text('Northwind'), findsOneWidget);
  });

  testWidgets('a tree opens by touch and walks by keys', (tester) async {
    final controller = PolariscopeTreeController<_Node>(
      roots: _roots,
      childrenOf: (n) => n.children,
    );
    addTearDown(controller.dispose);
    final opened = <String>[];
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: PolariscopeTree<_Node>(
            controller: controller,
            labelOf: (n) => n.name,
            onActivate: (n) => opened.add(n.name),
          ),
        ),
      ),
    );
    expect(find.text('Brand'), findsNothing);
    await tester.tap(find.text('Northwind'));
    await tester.pumpAndSettle();
    expect(find.text('Brand'), findsOneWidget);
    // A tap opens a row without taking the focus; Tab goes to that row.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(opened, ['Brand']);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('Brand'), findsNothing);
  });

  testWidgets('a reorderable list moves a row by its grip keys', (
    tester,
  ) async {
    final items = ['One', 'Two', 'Three'];
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 320,
            child: PolariscopeReorderableList<String>(
              items: items,
              labelOf: (s) => s,
              onReorder: (from, to) => setState(() {
                final s = items.removeAt(from);
                items.insert(to, s);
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

  testWidgets('swipe actions open and run', (tester) async {
    var archived = 0;
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: PolariscopeSwipeActions(
            endActions: [
              PolariscopeSwipeAction(
                label: 'Archive',
                onPressed: () => archived++,
              ),
            ],
            child: const PolariscopeListTile(title: Text('Invoice')),
          ),
        ),
      ),
    );
    await tester.drag(find.text('Invoice'), const Offset(-120, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(archived, 1);
  });

  testWidgets('a carousel turns by its keys and dots', (tester) async {
    final pages = <int>[];
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          height: 300,
          child: PolariscopeCarousel(
            itemCount: 3,
            onPageChanged: pages.add,
            itemBuilder: (context, i) => Text('Slide $i'),
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Next page'));
    await tester.pumpAndSettle();
    expect(pages.last, 1);
    await tester.tap(find.bySemanticsLabel('Slide 3 of 3').last);
    await tester.pumpAndSettle();
    expect(pages.last, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('page dots say which page is on', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(const PolariscopePageDots(pageCount: 3, page: 1)),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Slide 2 of 3')),
      isSemantics(
        label: 'Slide 2 of 3',
        isSelected: true,
        hasSelectedState: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a split view moves by its arrow keys', (tester) async {
    final shares = <double>[];
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 400,
          height: 200,
          child: PolariscopeSplitView(
            initialFraction: 0.5,
            onChanged: shares.add,
            semanticLabel: 'Resize',
            first: const Text('A'),
            second: const Text('B'),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(shares.last, greaterThan(0.5));
  });

  for (final (name, scale, rtl, day) in [
    ('200% text', 2.0, false, false),
    ('right to left by day', 1.0, true, true),
  ]) {
    testWidgets('the collection parts lay out at $name', (tester) async {
      tester.view.physicalSize = const Size(390, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final table = _controller();
      final tree = PolariscopeTreeController<_Node>(
        roots: _roots,
        childrenOf: (n) => n.children,
        expanded: [_roots.first],
      );
      addTearDown(table.dispose);
      addTearDown(tree.dispose);
      await tester.pumpWidget(
        host(
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PolariscopeTable(
                  columns: [
                    PolariscopeTableColumn('Project', flex: 2),
                    PolariscopeTableColumn('Hours', numeric: true),
                  ],
                  rows: [
                    [Text('Brand refresh'), Text('12.5')],
                  ],
                ),
                PolariscopeDataTable<_Row>(
                  controller: table,
                  cellBuilder: _cell,
                ),
                PolariscopeTree<_Node>(
                  controller: tree,
                  labelOf: (n) => n.name,
                ),
                PolariscopeReorderableList<String>(
                  items: const ['Draft the brief', 'Send to client'],
                  labelOf: (s) => s,
                  onReorder: (_, _) {},
                ),
                PolariscopeSwipeActions(
                  endActions: [
                    PolariscopeSwipeAction(label: 'Delete', onPressed: () {}),
                  ],
                  child: const PolariscopeListTile(title: Text('Swipe me')),
                ),
                SizedBox(
                  height: 260,
                  child: PolariscopeCarousel(
                    itemCount: 3,
                    itemBuilder: (context, i) => Text('Slide $i'),
                  ),
                ),
                const SizedBox(
                  height: 160,
                  child: PolariscopeSplitView(
                    first: Text('Folders'),
                    second: Text('Contents'),
                  ),
                ),
              ],
            ),
          ),
          textScale: scale,
          rtl: rtl,
          day: day,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
