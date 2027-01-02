import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

@immutable
class _Work {
  const _Work(
    this.id,
    this.client, {
    this.project = '',
    this.hours,
    this.paid,
    this.parts = const [],
  });

  final int id;
  final String client, project;
  final num? hours;
  final RawMoney? paid;
  final List<_Work> parts;

  _Work copyWith({String? client, num? hours, List<_Work>? parts}) => _Work(
    id,
    client ?? this.client,
    project: project,
    hours: hours ?? this.hours,
    paid: paid,
    parts: parts ?? this.parts,
  );

  _Work changed(Map<int, _Work> now) {
    final changed = now[id] ?? this;
    return changed.copyWith(
      parts: [for (final part in changed.parts) part.changed(now)],
    );
  }
}

void main() {
  const white = Color(0xFFFFFFFF), red = Color(0xFFFF0000);
  late RawDataGridController<_Work> controller;
  late List<List<RawDataGridChange<_Work>>> calls;
  late List<int> leftOut;
  late List<String> said;
  late FocusNode focus;
  String? copied;
  // The cells in the lines of groups and totals, by what they say.
  final summaries = <String, RawDataGridSummary<_Work>>{};
  final cells = <String, RawDataGridCell<_Work>>{};

  List<RawDataGridColumn<_Work>> columns({
    bool pinned = false,
    bool atEnd = false,
  }) => [
    RawDataGridColumn.number(
      id: 'id',
      label: 'Number',
      width: 100,
      pinned: pinned ? RawDataGridPin.start : null,
      valueOf: (work) => work.id,
    ),
    RawDataGridColumn.text(
      id: 'client',
      label: 'Client',
      width: 100,
      valueOf: (work) => work.client,
      withValue: (work, client) => work.copyWith(client: client),
    ),
    RawDataGridColumn.text(
      id: 'project',
      label: 'Project',
      width: 100,
      valueOf: (work) => work.project,
    ),
    RawDataGridColumn.number(
      id: 'hours',
      label: 'Hours',
      width: 100,
      hasTotal: true,
      valueOf: (work) => work.hours,
      withValue: (work, hours) => work.copyWith(hours: hours),
    ),
    RawDataGridColumn.money(
      id: 'paid',
      label: 'Paid',
      width: 160,
      pinned: atEnd ? RawDataGridPin.end : null,
      hasTotal: true,
      valueOf: (work) => work.paid,
    ),
  ];

  const some = [
    _Work(1, 'Nord', project: 'App', hours: 2),
    _Work(2, 'Atlas', project: 'Web', hours: 1.5, paid: RawMoney(1000, 'EUR')),
    _Work(3, 'Nord', project: 'Shop', hours: 4),
    _Work(4, 'Atlas', project: 'App', hours: 9, paid: RawMoney(500, 'EUR')),
    _Work(5, 'Atlas', project: 'Web', paid: RawMoney(300, 'USD')),
  ];

  RawDataGridController<_Work> grouped(
    List<_Work> rows, {
    List<String> by = const ['client'],
    bool pinned = false,
    bool atEnd = false,
  }) => controller = RawDataGridController<_Work>(
    rows: rows,
    rowKey: (work) => work.id,
    groupBy: by,
    filter: (work, query) => work.project.contains(query),
    columns: columns(pinned: pinned, atEnd: atEnd),
  );

  setUp(() {
    calls = [];
    leftOut = [];
    said = [];
    copied = null;
    focus = FocusNode();
    addTearDown(focus.dispose);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          copied = (call.arguments as Map)['text'] as String?;
        case 'Clipboard.getData':
          return {'text': copied};
      }
      return null;
    });
    messenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final event = message! as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add(
            (event['data']! as Map<Object?, Object?>)['message']! as String,
          );
        }
        return null;
      },
    );
    addTearDown(() {
      messenger
        ..setMockMethodCallHandler(SystemChannels.platform, null)
        ..setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        );
      controller.dispose();
    });
  });

  Future<void> show(
    WidgetTester t, {
    double width = 600,
    double height = 200,
    TextDirection way = TextDirection.ltr,
    // White cells, and a red line above the totals.
    bool isPainted = false,
  }) => t.pumpWidget(
    Localizations(
      locale: const Locale('en'),
      delegates: const [
        RawWidgetsLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: way,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(800, 600),
            supportsAnnounce: true,
          ),
          child: TapRegionSurface(
            child: DefaultTextEditingShortcuts(
              child: Overlay.wrap(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: RawDataGrid<_Work>(
                      controller: controller,
                      semanticLabel: 'Work',
                      focusNode: focus,
                      rowExtent: 20,
                      headingBuilder: (context, heading) =>
                          Text(heading.column.label, softWrap: false),
                      cellBuilder: (context, cell) {
                        cells['${cell.row.id} ${cell.column.id}'] = cell;
                        final text = Text(
                          cell.text,
                          softWrap: false,
                          key: ValueKey('${cell.row.id} ${cell.column.id}'),
                        );
                        return isPainted
                            ? ColoredBox(color: white, child: text)
                            : cell.onToggle == null
                            ? text
                            : Row(
                                children: [
                                  GestureDetector(
                                    key: ValueKey('arrow ${cell.row.id}'),
                                    onTap: cell.onToggle,
                                    excludeFromSemantics: true,
                                    behavior: HitTestBehavior.opaque,
                                    child: const SizedBox.square(dimension: 20),
                                  ),
                                  text,
                                ],
                              );
                      },
                      summaryBuilder: (context, summary) {
                        final name = summary.label ?? summary.column.id;
                        summaries[name] = summary;
                        return GestureDetector(
                          onTap: summary.onToggle,
                          excludeFromSemantics: true,
                          behavior: HitTestBehavior.opaque,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: isPainted ? white : null,
                              boxShadow: [
                                if (isPainted)
                                  const BoxShadow(
                                    color: red,
                                    offset: Offset(0, -1),
                                  ),
                              ],
                            ),
                            child: Text(
                              summary.label ?? summary.text,
                              softWrap: false,
                              key: ValueKey('sum $name'),
                            ),
                          ),
                        );
                      },
                      rangeBuilder: (context, states) =>
                          const SizedBox.expand(key: ValueKey('frame')),
                      onRowsChanged: (changes) {
                        calls.add(changes);
                        final now = {
                          for (final change in changes)
                            change.before.id: change.after,
                        };
                        if (controller.roots.isNotEmpty) {
                          controller.roots = [
                            for (final work in controller.roots)
                              work.changed(now),
                          ];
                        } else {
                          controller.rows = [
                            for (final work in controller.rows)
                              now[work.id] ?? work,
                          ];
                        }
                      },
                      onLeftOut: leftOut.add,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> key(
    WidgetTester t,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? and,
  }) async {
    if (and != null) await t.sendKeyDownEvent(and);
    await t.sendKeyEvent(key);
    if (and != null) await t.sendKeyUpEvent(and);
    await t.pump();
  }

  Future<void> begin(WidgetTester t, int row, String column) async {
    controller.selectCell(row, column);
    focus.requestFocus();
    await t.pump();
  }

  const desktops = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
  });

  // The lines: a row by its number, and a group by a dash.
  String lines() => [
    for (var i = 0; i < controller.rowCount; i++)
      controller.rowAt(i)?.id ?? '-',
  ].join(' ');

  // What the lines say from the first one, as a copy has it.
  Future<List<String>> say(WidgetTester t, [String? only]) async {
    controller
      ..selectCell(0, only ?? 'id')
      ..selectCell(controller.rowCount - 1, only ?? 'paid', extend: true);
    await controller.copy();
    await t.pump();
    return copied!.split('\n');
  }

  String where() =>
      '${controller.range.value!.row} ${controller.range.value!.column}';

  test('a group by a column that is not there says which one', () {
    controller = RawDataGridController(
      rows: const [_Work(1, 'Almeida')],
      columns: columns(),
      groupBy: const ['customer'],
    );
    expect(
      () => controller.rowCount,
      throwsA(
        isA<ArgumentError>().having(
          (error) => '$error',
          'what it says',
          contains('no column "customer"'),
        ),
      ),
    );
  });

  group('groups', () {
    testWidgets('have their name and the totals of their rows, and the last '
        'line those of all', (t) async {
      grouped(some);
      await show(t);
      expect(lines(), '- 1 3 - 2 4 5 -');
      expect(await say(t), [
        'Nord\t\t\t6\t',
        '1\tNord\tApp\t2\t',
        '3\tNord\tShop\t4\t',
        'Atlas\t\t\t10.5\t€15.00, \$3.00',
        '2\tAtlas\tWeb\t1.5\t€10.00',
        '4\tAtlas\tApp\t9\t€5.00',
        '5\tAtlas\tWeb\t\t\$3.00',
        'Total\t\t\t16.5\t€15.00, \$3.00',
      ]);
      expect(summaries['Atlas']!.rows.map((work) => work.id), [2, 4, 5]);
      expect(summaries['Atlas']!.groupedBy!.id, 'client');
      expect(summaries['Total']!.groupedBy, null);
      expect(summaries['Total']!.onToggle, null);
      expect(controller.filteredRows.map((work) => work.id), [1, 3, 2, 4, 5]);
    });

    testWidgets('stand as the first of each does, unless they are sorted by '
        'their own column or by a total', (t) async {
      grouped(some);
      await show(t);
      controller.sortBy('project');
      expect(lines(), '- 1 3 - 4 2 5 -');
      controller.sortBy('project', RawSortDirection.descending);
      expect(lines(), '- 3 1 - 2 5 4 -');
      controller.sortBy('client');
      expect(lines(), '- 2 4 5 - 1 3 -');
      controller.sortBy('hours', RawSortDirection.descending);
      expect(lines().startsWith('- '), true);
      expect((await say(t, 'id')).where((line) => line.contains('a')), [
        'Atlas',
        'Total',
      ]);
      controller.sortBy('hours');
      expect(lines().split(' ').take(3), ['-', '1', '3']);
    });

    testWidgets('are in each other', (t) async {
      grouped(some, by: ['client', 'project']);
      await show(t, height: 400);
      expect(lines(), '- - 1 - 3 - - 2 5 - 4 -');
      expect(summaries['Web']!.depth, 1);
      expect(summaries['Web']!.text, '');
      controller.groupBy = const ['project'];
      expect(lines(), '- 1 4 - 2 5 - 3 -');
      controller.groupBy = const [];
      expect(lines(), '1 2 3 4 5 -');
    });

    testWidgets('Enter and Space close and open them, and so does a press on '
        'what the app draws', (t) async {
      grouped(some);
      await show(t);
      await begin(t, 0, 'hours');
      await key(t, LogicalKeyboardKey.enter);
      expect(lines(), '- - 2 4 5 -');
      expect(summaries['Nord']!.isOpen, false);
      expect(summaries['Nord']!.rows, hasLength(2));
      await key(t, LogicalKeyboardKey.space);
      expect(lines(), '- 1 3 - 2 4 5 -');
      await t.tap(find.byKey(const ValueKey('sum Atlas')));
      await t.pump();
      expect(lines(), '- 1 3 - -');
      expect(where(), '3 id');
      expect(calls, isEmpty);
      controller.collapseAll();
      expect(lines(), '- - -');
      controller.expandAll();
      expect(lines(), '- 1 3 - 2 4 5 -');
    });

    testWidgets('the keyboard goes to the group that was closed over its row', (
      t,
    ) async {
      grouped(some, by: ['client', 'project']);
      await show(t, height: 400);
      await begin(t, 7, 'hours');
      expect(controller.rowAt(7)!.id, 2);
      controller.collapseAll();
      await t.pump();
      expect(lines(), '- - -');
      expect(where(), '1 hours');
    });

    testWidgets('while rows are searched those that are left are open', (
      t,
    ) async {
      grouped(some);
      await show(t);
      controller.collapseAll();
      controller.query = 'Web';
      expect(lines(), '- 2 5 -');
      await begin(t, 0, 'id');
      await key(t, LogicalKeyboardKey.enter);
      expect(lines(), '- -');
      controller.query = '';
      expect(lines(), '- - -');
    });

    testWidgets(
      'nothing is typed into them, and Enter and Tab pass them over',
      (t) async {
        grouped(some);
        await show(t);
        await begin(t, 0, 'hours');
        t.testTextInput.enterText('7');
        await key(t, LogicalKeyboardKey.f2);
        await key(t, LogicalKeyboardKey.delete);
        expect(calls, isEmpty);

        await begin(t, 2, 'hours');
        t.testTextInput.enterText('7');
        await t.pump();
        await key(t, LogicalKeyboardKey.enter);
        expect(calls.single.single.after.hours, 7);
        expect(where(), '4 hours');
        expect(await say(t, 'hours'), [
          '9',
          '2',
          '7',
          '10.5',
          '1.5',
          '9',
          '',
          '19.5',
        ]);

        await begin(t, 2, 'hours');
        await key(t, LogicalKeyboardKey.f2);
        await key(t, LogicalKeyboardKey.tab);
        expect(where(), '4 client');
      },
      variant: desktops,
    );

    testWidgets('a row goes to another one once the keyboard has left it', (
      t,
    ) async {
      grouped(some);
      await show(t);
      await begin(t, 1, 'client');
      t.testTextInput.enterText('Atlas');
      await t.pump();
      await key(t, LogicalKeyboardKey.tab);
      expect(lines(), '- 1 3 - 2 4 5 -');
      await key(t, LogicalKeyboardKey.escape);
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(lines(), '- 3 - 1 2 4 5 -');
      expect(controller.rowAt(controller.range.value!.row)!.id, 3);
    }, variant: desktops);

    testWidgets('they stay in their places when the first row of one goes to '
        'another', (t) async {
      grouped(some);
      await show(t);
      await begin(t, 1, 'client');
      t.testTextInput.enterText('Atlas');
      await t.pump();
      await key(t, LogicalKeyboardKey.enter);
      expect(lines(), '- 3 - 1 2 4 5 -');
      controller.sortBy('client');
      await t.pump();
      expect(lines(), '- 1 2 4 5 - 3 -');
      controller.sortBy(null);
      await t.pump();
      expect(lines(), '- 1 2 4 5 - 3 -');
    }, variant: desktops);

    testWidgets('what is pasted goes from row to row past them, and a copy of '
        'them fits where it was', (t) async {
      grouped(some);
      await show(t);
      await begin(t, 1, 'hours');
      copied = '10\n20\n30\n40';
      await controller.paste();
      await t.pump();
      expect(
        [
          for (final change in calls.single)
            '${change.after.id} ${change.after.hours}',
        ],
        ['1 10', '3 20', '2 30', '4 40'],
      );
      expect(controller.range.value!.lastRow, 5);

      calls.clear();
      controller
        ..selectCell(1, 'hours')
        ..selectCell(5, 'hours', extend: true);
      await controller.copy();
      expect(copied, '10\n20\n70\n30\n40');
      await controller.paste();
      expect(calls, isEmpty);
      expect(leftOut, isEmpty);

      controller.selectCell(controller.rowCount - 1, 'hours');
      copied = '1\n2';
      await controller.paste();
      expect(calls, isEmpty);
    }, variant: desktops);

    testWidgets(
      'a reader hears their name, their rows and whether they are open',
      (t) async {
        final semantics = t.ensureSemantics();
        grouped(some);
        await show(t);
        await begin(t, 0, 'client');
        expect(said.last, 'Nord, 2 rows, Expanded, 1 of 8');
        await key(t, LogicalKeyboardKey.enter);
        await t.pump(const Duration(milliseconds: 100));
        expect(said.last, 'Nord, 2 rows, Collapsed, 1 of 6');
        await key(t, LogicalKeyboardKey.arrowDown);
        expect(said.last, 'Atlas, 3 rows, Expanded, 2 of 6');
        await key(t, LogicalKeyboardKey.end);
        expect(said.last, 'Paid, €15.00, \$3.00');

        final cell = t.semantics.find(find.byKey(const ValueKey('sum Atlas')));
        expect(
          cell,
          isSemantics(
            hasExpandedState: true,
            isExpanded: true,
            hasTapAction: true,
          ),
        );
        cell.owner!.performAction(cell.id, SemanticsAction.tap);
        await t.pump();
        expect(lines(), '- - -');
        semantics.dispose();
      },
    );
  });

  group('the totals', () {
    List<_Work> many() => [
      for (var i = 1; i <= 40; i++) _Work(i, 'Atlas', hours: 1),
    ];

    testWidgets('stay at the foot while the rows scroll', (t) async {
      grouped(many(), by: const []);
      await show(t);
      Rect total() => t.getRect(find.byKey(const ValueKey('sum Total')));
      expect(total().top, 180);
      expect(t.getTopLeft(find.byKey(const ValueKey('sum hours'))).dx, 300);
      await begin(t, 0, 'hours');
      await key(t, LogicalKeyboardKey.pageDown);
      // The row is seen whole above them.
      expect(controller.rowAt(controller.range.value!.row)!.id, 9);
      expect(t.getTopLeft(find.byKey(const ValueKey('9 hours'))).dy, 160);
      expect(total().top, 180);
      controller.selectCell(39, 'hours');
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(where(), '40 hours');
      expect(t.getRect(find.byKey(const ValueKey('frame'))).top, 180);
      expect(total().top, 180);
    });

    testWidgets('draw a line above them over the last row', (t) async {
      grouped(many(), by: const [], pinned: true);
      t.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      // The last row is cut off.
      await show(t, height: 190, isPainted: true);
      final image = (await t.runAsync(
        () => captureImage(t.element(find.byType(RawDataGrid<_Work>))),
      ))!;
      addTearDown(image.dispose);
      final pixels = (await t.runAsync(image.toByteData))!;
      int at(int x, int y) => pixels.getUint32((y * image.width + x) * 4);
      // In the pinned column, in the next one and over a total.
      for (final x in [90, 190, 390]) {
        expect(at(x, 169), 0xFF0000FF, reason: 'The line at $x');
        expect(at(x, 168), 0xFFFFFFFF, reason: 'The row at $x');
      }
    });

    testWidgets('stand under the rows where there is room', (t) async {
      grouped(some, by: const []);
      await show(t);
      expect(t.getTopLeft(find.byKey(const ValueKey('sum Total'))).dy, 120);
      controller.rows = const [];
      await t.pump();
      expect(controller.rowCount, 0);
      expect(find.byKey(const ValueKey('sum Total')), findsNothing);
    });

    testWidgets('a mouse that draws out over them goes from row to row', (
      t,
    ) async {
      grouped(many(), by: const []);
      await show(t);
      final mouse = await t.startGesture(
        const Offset(350, 110),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveTo(const Offset(350, 190));
      await t.pump();
      expect(controller.range.value!.lastRow, 7);
      await mouse.up();
      await t.pump();
      await t.tapAt(const Offset(350, 190), kind: PointerDeviceKind.mouse);
      await t.pump();
      expect(where(), '40 hours');
    });

    Finder nameOf(String label) => find
        .ancestor(
          of: find.byKey(ValueKey('sum $label')),
          matching: find.byType(RepaintBoundary),
        )
        .first;

    testWidgets('the name has the room up to the first one', (t) async {
      grouped(many(), by: const []);
      await show(t);
      expect(t.getSize(nameOf('Total')).width, 300);
      await begin(t, 40, 'project');
      expect(
        t.getRect(find.byKey(const ValueKey('frame'))),
        const Rect.fromLTWH(0, 180, 300, 20),
      );
      expect(summaries['Total']!.states, contains(WidgetState.focused));
    });

    for (final way in TextDirection.values) {
      testWidgets('the name in a pinned column reaches over those that scroll '
          '(${way.name})', (t) async {
        final by = way == TextDirection.ltr ? 1.0 : -1.0;
        grouped(many(), pinned: true);
        await show(t, width: 300, way: way);
        double wide() => t.getSize(nameOf('Atlas')).width;
        bool isOver() =>
            summaries['Atlas']!.states.contains(WidgetState.scrolledUnder);
        expect(wide(), 300);
        expect(isOver(), false);
        await t.drag(find.byType(RawDataGrid<_Work>), Offset(-120 * by, 0));
        await t.pumpAndSettle();
        expect(wide(), inInclusiveRange(150, 200));
        expect(isOver(), false);
        final name = t.getRect(nameOf('Atlas'));
        expect(way == TextDirection.ltr ? name.left : 300 - name.right, 0);
        // What it reaches over is its own, for a press and for the frame.
        await t.tapAt(name.center + Offset(50 * by, 0));
        await t.pump();
        expect(lines(), '- -');
        controller
          ..expandAll()
          ..selectCell(0, 'client');
        await t.pump();
        expect(t.getRect(find.byKey(const ValueKey('frame'))), name);
        await t.drag(find.byType(RawDataGrid<_Work>), Offset(-400 * by, 0));
        await t.pumpAndSettle();
        expect(wide(), 100);
        expect(isOver(), true);
      });
    }

    for (final way in TextDirection.values) {
      testWidgets('without a pinned column the name stays in view until the '
          'next total comes (${way.name})', (t) async {
        grouped(many());
        await show(t, width: 200, way: way);
        (double, double) room() {
          final Rect(:left, :right) = t.getRect(nameOf('Atlas'));
          return way == TextDirection.ltr
              ? (left, right)
              : (200 - right, 200 - left);
        }

        final along = Scrollable.of(
          t.element(nameOf('Atlas')),
          axis: Axis.horizontal,
        ).position;
        expect(room(), (0, 200));
        for (final (by, seen) in [
          (60.0, (0.0, 200.0)),
          (150.0, (0.0, 150.0)),
          (250.0, (-50.0, 50.0)),
        ]) {
          along.jumpTo(by);
          await t.pump();
          expect(room(), seen, reason: 'after $by');
        }
      });
    }

    testWidgets('a total at the end lies over the columns that scroll', (
      t,
    ) async {
      grouped(some, pinned: true, atEnd: true);
      await show(t, width: 530);
      await t.pump();
      bool isOver(String name) =>
          summaries[name]!.states.contains(WidgetState.scrolledUnder);
      expect(isOver('paid'), true);
      expect(isOver('Nord'), false);
      await t.drag(find.byType(RawDataGrid<_Work>), const Offset(-400, 0));
      await t.pumpAndSettle();
      expect(isOver('paid'), false);
    });

    testWidgets('other groups are shown from the top', (t) async {
      grouped(many());
      await show(t);
      await begin(t, 30, 'hours');
      final scroll = Scrollable.of(
        t.element(nameOf('Total')),
        axis: Axis.vertical,
      ).position;
      expect(scroll.pixels, greaterThan(0));
      controller.groupBy = const ['project'];
      await t.pump();
      expect(scroll.pixels, 0);
    });
  });

  group('a tree', () {
    const roots = [
      _Work(
        1,
        'Nord',
        hours: 9,
        parts: [
          _Work(
            2,
            'Shop',
            project: 'App',
            hours: 6,
            parts: [_Work(3, 'Cart', project: 'Web', hours: 6)],
          ),
          _Work(4, 'Data', hours: 3),
        ],
      ),
      _Work(5, 'Atlas', hours: 1),
    ];

    void tree() => controller = RawDataGridController<_Work>.tree(
      roots: roots,
      childrenOf: (work) => work.parts,
      rowKey: (work) => work.id,
      filter: (work, query) => work.project.contains(query),
      columns: [
        for (final id in ['client', 'id', 'project', 'hours'])
          columns().firstWhere((column) => column.id == id),
      ],
    );

    testWidgets('is closed at first, and Enter in the first column opens', (
      t,
    ) async {
      tree();
      await show(t);
      expect(lines(), '1 5 -');
      expect(cells['1 client']!.depth, 0);
      expect(cells['1 client']!.isOpen, false);
      expect(cells['1 hours']!.depth, null);
      expect(cells['1 hours']!.onToggle, null);
      expect(cells['5 client']!.onToggle, null);
      await begin(t, 0, 'client');
      await key(t, LogicalKeyboardKey.enter);
      expect(lines(), '1 2 4 5 -');
      expect(cells['1 client']!.isOpen, true);
      expect(cells['2 client']!.depth, 1);
      cells['2 client']!.onToggle!();
      await t.pump();
      expect(lines(), '1 2 3 4 5 -');
      expect(where(), '1 client');
      expect(calls, isEmpty);
      controller.collapseAll();
      await t.pump();
      expect(where(), '0 client');
      expect(controller.filteredRows.map((work) => work.id), [1, 2, 3, 4, 5]);
    });

    testWidgets('two quick presses on an arrow open and close, and change no '
        'text', (t) async {
      tree();
      await show(t);
      final arrow = find.byKey(const ValueKey('arrow 1'));
      for (final shown in ['1 2 4 5 -', '1 5 -', '1 2 4 5 -']) {
        final press = await t.startGesture(
          t.getCenter(arrow),
          kind: PointerDeviceKind.mouse,
        );
        await t.pump();
        final field = t.widget<EditableText>(find.byType(EditableText));
        expect(field.controller.text, isNot('Nord'));
        await press.up();
        await t.pump(const Duration(milliseconds: 50));
        expect(lines(), shown);
      }
      await t.pumpAndSettle();
    }, variant: desktops);

    testWidgets('people change what is deep in it', (t) async {
      tree();
      controller.expandAll();
      await show(t);
      expect(lines(), '1 2 3 4 5 -');
      await begin(t, 1, 'hours');
      await key(t, LogicalKeyboardKey.enter);
      t.testTextInput.enterText('7');
      await t.pump();
      await key(t, LogicalKeyboardKey.enter);
      expect(calls.single.single.before.id, 2);
      expect(where(), '2 hours');
      expect(controller.rowAt(1)!.hours, 7);
      expect(lines(), '1 2 3 4 5 -');
    });

    testWidgets('sorts what is beside each other, and adds up what is at the '
        'top', (t) async {
      tree();
      controller
        ..expandAll()
        ..sortBy('hours');
      await show(t);
      expect(lines(), '5 1 4 2 3 -');
      expect((await say(t, 'hours')).last, '10');
    });

    testWidgets('a search keeps what a row is in, and opens it', (t) async {
      tree();
      await show(t);
      controller.query = 'Web';
      expect(lines(), '1 2 3 -');
      controller.query = '';
      expect(lines(), '1 5 -');
    });

    testWidgets('a reader hears how deep a row stands', (t) async {
      final semantics = t.ensureSemantics();
      tree();
      await show(t);
      await begin(t, 0, 'hours');
      expect(said.last, 'Nord, Hours, 9, Collapsed, level 1, 1 of 2');
      controller.expandAll();
      await t.pump();
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(said.last, 'Shop, 6, Expanded, level 2, 1 of 2');
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(said.last, 'Cart, 6, level 3, 1 of 1');
      expect(
        t.semantics.find(find.byKey(const ValueKey('2 client'))),
        isSemantics(
          hasExpandedState: true,
          isExpanded: true,
          customActions: const [
            CustomSemanticsAction(label: 'Collapse'),
            CustomSemanticsAction(label: 'Edit'),
            CustomSemanticsAction(label: 'Copy'),
            CustomSemanticsAction(label: 'Paste'),
          ],
        ),
      );
      semantics.dispose();
    });
  });
}
