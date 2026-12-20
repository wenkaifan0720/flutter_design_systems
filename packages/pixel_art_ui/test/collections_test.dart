import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

typedef _Task = ({String name, int hours});

const _tasks = <_Task>[
  (name: 'Map', hours: 3),
  (name: 'Guide', hours: 12),
  (name: 'Print', hours: 5),
];

PixelDataTableController<_Task> _table() => PixelDataTableController<_Task>(
  rows: _tasks,
  columns: [
    PixelDataColumn<_Task>(id: 'name', label: 'Task', sortKey: (t) => t.name),
    PixelDataColumn<_Task>(
      id: 'hours',
      label: 'Hours',
      numeric: true,
      sortKey: (t) => t.hours,
    ),
  ],
);

PixelTreeController<String> _tree() => PixelTreeController<String>(
  roots: const ['Studio', 'Print'],
  childrenOf: (node) => node == 'Studio' ? const ['Maps', 'Guides'] : const [],
);

Widget _wide(Widget child, {int art = 120}) => Builder(
  builder: (context) =>
      SizedBox(width: PixelGrid.of(context).art(art), child: child),
);

void main() {
  group('PixelDisclosure', () {
    testWidgets('a tap, Enter and Space open and close it', (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(
        host(
          _wide(
            PixelDisclosure(
              title: const Text('Shipping'),
              onExpansionChanged: changes.add,
              child: const Text('Two to four days.'),
            ),
          ),
        ),
      );
      expect(find.text('Two to four days.'), findsNothing);
      await tester.tap(find.text('Shipping'));
      await tester.pumpAndSettle();
      expect(find.text('Two to four days.'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Two to four days.'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(changes, [true, false, true]);
    });

    testWidgets('says it is a button that expands', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _wide(
            const PixelDisclosure(
              title: Text('Shipping'),
              initiallyExpanded: true,
              child: PixelText('Two to four days.'),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Shipping')),
        isSemantics(
          label: 'Shipping',
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('off, it does not open', (tester) async {
      await tester.pumpWidget(
        host(
          _wide(
            const PixelDisclosure(
              title: Text('Archive'),
              enabled: false,
              child: PixelText('Nothing here.'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing here.'), findsNothing);
    });

    testWidgets('opens at once under Reduce Motion', (tester) async {
      await tester.pumpWidget(
        host(
          reduce: true,
          _wide(
            const PixelDisclosure(
              title: Text('Shipping'),
              child: PixelText('Two to four days.'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Shipping'));
      await tester.pump();
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('Two to four days.'), findsOneWidget);
    });

    testWidgets('the chevron sits at the reading start', (tester) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            rtl: rtl,
            _wide(
              const PixelDisclosure(
                title: Text('Shipping'),
                child: PixelText('Body'),
              ),
            ),
          ),
        );
        final icon = tester.getCenter(find.byType(PixelIcon)).dx;
        final words = tester.getCenter(find.text('Shipping')).dx;
        expect(icon < words, !rtl);
      }
    });
  });

  testWidgets('PixelAccordion: one open at a time closes the other', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        _wide(
          const PixelAccordion<String>(
            multiple: false,
            initiallyExpanded: {'a'},
            children: [
              PixelDisclosure(
                value: 'a',
                title: Text('First'),
                child: PixelText('Body one'),
              ),
              PixelDisclosure(
                value: 'b',
                title: Text('Second'),
                child: PixelText('Body two'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Body one'), findsOneWidget);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(find.text('Body one'), findsNothing);
    expect(find.text('Body two'), findsOneWidget);
  });

  group('PixelTable', () {
    Widget table() => _wide(
      PixelTable(
        semanticLabel: 'Hours by task',
        columns: const [
          PixelTableColumn('Task', flex: 2),
          PixelTableColumn('Hours', numeric: true),
        ],
        rows: [
          for (final t in _tasks) [Text(t.name), Text('${t.hours}')],
        ],
      ),
    );

    testWidgets('says table, column headers and cells', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(table()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Hours by task')),
        isSemantics(label: 'Hours by task', role: SemanticsRole.table),
      );
      expect(
        tester.getSemantics(find.text('Task')),
        isSemantics(role: SemanticsRole.columnHeader),
      );
      expect(
        tester.getSemantics(find.text('Guide')),
        isSemantics(role: SemanticsRole.cell),
      );
      handle.dispose();
    });

    testWidgets('numbers sit at the reading end', (tester) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(host(rtl: rtl, table()));
        final box = tester.getRect(find.byType(PixelTable));
        final figure = tester.getRect(find.text('12'));
        final name = tester.getRect(find.text('Guide'));
        if (rtl) {
          expect(figure.left - box.left, lessThan(12));
          expect(name.center.dx, greaterThan(figure.center.dx));
        } else {
          expect(box.right - figure.right, lessThan(12));
          expect(name.center.dx, lessThan(figure.center.dx));
        }
      }
    });
  });

  group('PixelDataTable', () {
    testWidgets('a header sorts; a row and the corner box select', (
      tester,
    ) async {
      final controller = _table();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        host(
          _wide(
            art: 160,
            PixelDataTable<_Task>(
              controller: controller,
              cellBuilder: (context, t, column) =>
                  Text(column.id == 'name' ? t.name : '${t.hours}'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Hours'));
      await tester.pump();
      expect(controller.sortOf('hours'), RawSortDirection.ascending);
      expect(
        tester.getCenter(find.text('Map')).dy,
        lessThan(tester.getCenter(find.text('Guide')).dy),
      );
      expect(
        tester.getCenter(find.text('Print')).dy,
        lessThan(tester.getCenter(find.text('Guide')).dy),
      );
      await tester.tap(find.text('Guide'));
      await tester.pump();
      expect(controller.isSelected(_tasks[1]), isTrue);
      await tester.tap(find.bySemanticsLabel('Select all'));
      await tester.pump();
      expect(_tasks.every(controller.isSelected), isTrue);
    });

    testWidgets('the arrows walk its rows; Space selects', (tester) async {
      final controller = _table();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        host(
          _wide(
            art: 160,
            PixelDataTable<_Task>(
              controller: controller,
              cellBuilder: (context, t, column) =>
                  Text(column.id == 'name' ? t.name : '${t.hours}'),
            ),
          ),
        ),
      );
      bool onRow(String name) =>
          Focus.of(tester.element(find.text(name))).hasPrimaryFocus;
      for (var i = 0; i < 8 && !onRow('Map'); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(onRow('Map'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(onRow('Guide'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(_tasks.where(controller.isSelected), [_tasks[1]]);
    });
  });

  group('PixelTree', () {
    testWidgets('arrows open, close and walk; RTL mirrors them', (
      tester,
    ) async {
      for (final rtl in [false, true]) {
        final controller = _tree();
        await tester.pumpWidget(
          host(
            rtl: rtl,
            _wide(
              PixelTree<String>(
                key: ValueKey(rtl),
                controller: controller,
                labelOf: (node) => node,
                semanticLabel: 'Folders',
              ),
            ),
          ),
        );
        final open = rtl
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight;
        final close = rtl
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(open);
        await tester.pumpAndSettle();
        expect(controller.isExpanded('Studio'), isTrue);
        expect(find.text('Maps'), findsOneWidget);
        await tester.sendKeyEvent(close);
        await tester.pumpAndSettle();
        expect(controller.isExpanded('Studio'), isFalse);
        controller.dispose();
      }
    });

    testWidgets('a press selects; deeper rows sit further in', (tester) async {
      final controller = _tree()..expand('Studio');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        host(
          _wide(
            PixelTree<String>(controller: controller, labelOf: (node) => node),
          ),
        ),
      );
      await tester.tap(find.text('Guides'));
      await tester.pump();
      expect(controller.isSelected('Guides'), isTrue);
      expect(
        tester.getTopLeft(find.text('Maps')).dx,
        greaterThan(tester.getTopLeft(find.text('Studio')).dx),
      );
    });
  });

  testWidgets('PixelReorderableList: Alt+Down on a handle moves its row', (
    tester,
  ) async {
    var items = ['Sketch', 'Ink', 'Colour'];
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => _wide(
            PixelReorderableList<String>(
              items: items,
              labelOf: (item) => item,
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
    // The keyboard: Alt+Down on a handle moves its row.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (var i = 0; i < 2; i++) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
    }
    expect(items.last, 'Sketch');
  });

  group('PixelSwipeActions', () {
    testWidgets('a swipe shows the actions; a press runs one', (tester) async {
      var flagged = 0;
      await tester.pumpWidget(
        host(
          _wide(
            PixelSwipeActions(
              fullSwipe: false,
              endActions: [
                PixelSwipeAction(label: 'Flag', onPressed: () => flagged++),
              ],
              child: const PixelListTile(title: Text('Draft')),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Draft'), const Offset(-120, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Flag'));
      await tester.pumpAndSettle();
      expect(flagged, 1);
    });

    testWidgets('a screen reader gets the actions by name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _wide(
            PixelSwipeActions(
              endActions: [PixelSwipeAction(label: 'Flag', onPressed: () {})],
              child: const PixelListTile(title: Text('Draft')),
            ),
          ),
        ),
      );
      // On the row's own node, beside its name.
      final node = tester.getSemantics(find.text('Draft'));
      final data = node.getSemanticsData();
      expect(data.customSemanticsActionIds, isNotEmpty);
      handle.dispose();
    });
  });

  group('PixelRefreshIndicator', () {
    testWidgets('a pull past the mark refreshes', (tester) async {
      var refreshed = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 240,
            height: 300,
            child: PixelRefreshIndicator(
              onRefresh: () async => refreshed++,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                children: const [SizedBox(height: 60, child: PixelText('Row'))],
              ),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Row'), const Offset(0, 260));
      await tester.pumpAndSettle();
      expect(refreshed, 1);
    });

    test('the pips light with the pull', () {
      expect(PixelRefreshPips.litAt(0), 0);
      expect(PixelRefreshPips.litAt(0.5), 4);
      expect(PixelRefreshPips.litAt(1), 8);
    });
  });

  testWidgets('whole art pixels at every density and at 200%', (tester) async {
    final table = _table()..toggle(_tasks[0]);
    final tree = _tree()..expand('Studio');
    addTearDown(table.dispose);
    addTearDown(tree.dispose);
    for (final dpr in dprs) {
      for (final scale in [1.0, 2.0]) {
        setView(tester, dpr, const Size(900, 2400));
        await tester.pumpWidget(
          host(
            textScale: scale,
            alignment: Alignment.topLeft,
            SingleChildScrollView(
              child: _wide(
                art: 180,
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const PixelAccordion<String>(
                      initiallyExpanded: {'a'},
                      children: [
                        PixelDisclosure(
                          value: 'a',
                          title: Text('First'),
                          child: PixelText('Body one'),
                        ),
                        PixelDisclosure(
                          value: 'b',
                          title: Text('Second'),
                          child: PixelText('Body two'),
                        ),
                      ],
                    ),
                    PixelTable(
                      striped: true,
                      columns: const [
                        PixelTableColumn('Task'),
                        PixelTableColumn('Hours', numeric: true),
                      ],
                      rows: [
                        for (final t in _tasks)
                          [Text(t.name), Text('${t.hours}')],
                      ],
                    ),
                    PixelDataTable<_Task>(
                      controller: table,
                      cellBuilder: (context, t, column) =>
                          Text(column.id == 'name' ? t.name : '${t.hours}'),
                    ),
                    PixelTree<String>(
                      controller: tree,
                      labelOf: (node) => node,
                    ),
                    PixelReorderableList<String>(
                      items: const ['Sketch', 'Ink'],
                      labelOf: (item) => item,
                      onReorder: (from, to) {},
                    ),
                    PixelSwipeActions(
                      endActions: [
                        PixelSwipeAction(label: 'Flag', onPressed: () {}),
                      ],
                      child: const PixelListTile(title: Text('Draft')),
                    ),
                    const PixelSectionHeader(Text('Today')),
                    PixelListGroup(
                      header: const Text('Delivery'),
                      footer: const Text('Post takes three days.'),
                      children: [
                        PixelListTile(title: const Text('Email'), onTap: () {}),
                        PixelListTile(title: const Text('Post'), onTap: () {}),
                      ],
                    ),
                    const Align(
                      child: PixelRefreshPips(
                        mode: RawRefreshIndicatorMode.armed,
                        progress: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$dpr x$scale');
        expectWholeArt(tester, find.byType(Column).first, dpr);
      }
    }
  });

  group('PixelSectionHeader and PixelListGroup', () {
    testWidgets('the heading is a header; its key is pressed', (tester) async {
      var shown = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _wide(
            PixelSectionHeader(
              const Text('Today'),
              trailing: PixelLink(
                const Text('Show all'),
                onPressed: () => shown++,
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Today')),
        isSemantics(label: 'Today', isHeader: true),
      );
      await tester.tap(find.text('Show all'));
      expect(shown, 1);
      handle.dispose();
    });

    testWidgets('a group names its rows and mirrors right to left', (
      tester,
    ) async {
      String? chosen;
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            rtl: rtl,
            _wide(
              PixelListGroup(
                header: const Text('Delivery'),
                footer: const Text('Post takes three days.'),
                children: [
                  PixelListTile(
                    title: const Text('Email'),
                    onTap: () => chosen = 'Email',
                  ),
                  PixelListTile(
                    title: const Text('Post'),
                    onTap: () => chosen = 'Post',
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.tap(find.text('Post'));
        expect(chosen, 'Post');
        final group = tester.getRect(find.byType(PixelListGroup));
        final header = tester.getRect(find.text('Delivery'));
        expect(
          rtl ? group.right - header.right : header.left - group.left,
          lessThan(1),
        );
        expect(
          tester.getTopLeft(find.text('Email')).dy,
          greaterThan(header.bottom),
        );
        expect(
          tester.getTopLeft(find.text('Post takes three days.')).dy,
          greaterThan(tester.getBottomLeft(find.text('Post')).dy),
        );
      }
    });

    testWidgets('a theme and a part restyle the heading', (tester) async {
      const themed = Color(0xFF112233);
      const own = Color(0xFF445566);
      Color ink() => tester
          .widget<DefaultTextStyle>(
            find
                .ancestor(
                  of: find.text('Today'),
                  matching: find.byType(DefaultTextStyle),
                )
                .first,
          )
          .style
          .color!;
      for (final style in <PixelStyle?>[
        null,
        const PixelStyle(foregroundColor: WidgetStatePropertyAll(own)),
      ]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(),
              child: PixelTheme(
                data: PixelThemeData(
                  sectionHeaderStyle: const PixelStyle(
                    foregroundColor: WidgetStatePropertyAll(themed),
                  ),
                ),
                child: PixelSectionHeader(const Text('Today'), style: style),
              ),
            ),
          ),
        );
        expect(ink(), style == null ? themed : own);
      }
    });
  });
}
