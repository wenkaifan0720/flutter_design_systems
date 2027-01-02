import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _Entry {
  const _Entry(this.id, {this.hours, this.due, this.paid, this.billed});

  final int id;
  final double? hours;
  final DateTime? due;
  final RawMoney? paid;
  final bool? billed;
}

void main() {
  const grip = Color(0xFF00FF00);
  late RawDataGridController<_Entry> controller;
  late RawTableLayout layout;
  late int built;
  late Map<String, Set<WidgetState>> states;
  late List<String> asked;
  late FocusNode after;

  final entries = [
    for (var i = 0; i < 10000; i++) _Entry(i, hours: (i * 7 % 50) / 2),
  ];

  // Fifty columns: the name stays at the start, and the sum at the end.
  List<RawDataGridColumn<_Entry>> fifty() => [
    RawDataGridColumn.number(
      id: 'name',
      label: 'Name',
      width: 120,
      pinned: RawDataGridPin.start,
      valueOf: (entry) => entry.id,
    ),
    for (var i = 1; i < 49; i++)
      RawDataGridColumn(
        id: 'c$i',
        label: 'Column $i',
        width: 100,
        textOf: (entry) => '${entry.id}.$i',
      ),
    RawDataGridColumn.number(
      id: 'hours',
      label: 'Hours',
      width: 80,
      fractionDigits: 1,
      pinned: RawDataGridPin.end,
      valueOf: (entry) => entry.hours,
    ),
  ];

  RawDataGridController<_Entry> grid({
    List<_Entry>? rows,
    List<RawDataGridColumn<_Entry>>? columns,
  }) {
    final made = RawDataGridController(
      rows: rows ?? entries,
      rowKey: (entry) => entry.id,
      columns: columns ?? fifty(),
    );
    addTearDown(made.dispose);
    return made;
  }

  setUp(() {
    controller = grid();
    layout = const RawTableLayout();
    built = 0;
    states = {};
    asked = [];
    after = FocusNode();
    addTearDown(after.dispose);
  });

  Future<void> show(
    WidgetTester t, {
    double width = 800,
    double height = 420,
    TextDirection way = TextDirection.ltr,
    Locale locale = const Locale('en'),
    bool changes = true,
    Widget Function(BuildContext context)? handle,
    Widget Function(BuildContext context)? edge,
    double text = 1,
  }) => t.pumpWidget(
    Localizations(
      locale: locale,
      delegates: const [
        RawWidgetsLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: way,
        child: MediaQuery(
          data: MediaQueryData(
            size: const Size(800, 600),
            supportsAnnounce: true,
            textScaler: TextScaler.linear(text),
          ),
          child: Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(
                autofocus: true,
                child: Stack(
                  children: [
                    Positioned(
                      top: 580,
                      left: 0,
                      child: Focus(
                        focusNode: after,
                        child: const SizedBox(width: 20, height: 20),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: width,
                        height: height,
                        child: StatefulBuilder(
                          builder: (context, set) => RawDataGrid<_Entry>(
                            controller: controller,
                            semanticLabel: 'Entries',
                            rowExtent: 20,
                            layout: layout,
                            onLayoutChanged: changes
                                ? (now) => set(() => layout = now)
                                : null,
                            edgeBuilder: edge == null
                                ? null
                                : (context, _) => edge(context),
                            onChooseColumns: (heading, id) => asked.add(
                              '$id of '
                              '${RawTableColumns.choicesOf(heading).length}',
                            ),
                            headingBuilder: (context, heading) => Text(
                              '${heading.column.label}${switch (heading.sort) {
                                null => '',
                                RawSortDirection.ascending => ' up',
                                RawSortDirection.descending => ' down',
                              }}',
                              softWrap: false,
                            ),
                            cellBuilder: (context, cell) {
                              built++;
                              states['${cell.index} ${cell.column.id}'] =
                                  cell.states;
                              return Text(cell.text, softWrap: false);
                            },
                            rangeBuilder: (context, states) => SizedBox.expand(
                              key: ValueKey(
                                'frame ${states.contains(WidgetState.focused)}',
                              ),
                            ),
                            handleBuilder: handle,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Offset at(WidgetTester t, String text) => t.getTopLeft(find.text(text));

  Future<void> wheel(WidgetTester t, Offset by) async {
    final mouse = TestPointer(7, PointerDeviceKind.mouse);
    await t.sendEventToBinding(mouse.hover(const Offset(300, 200)));
    await t.sendEventToBinding(mouse.scroll(by));
    await t.pump();
  }

  group('scrolling', () {
    testWidgets('it builds the cells on the screen and a few more', (t) async {
      await show(t);
      // 20 rows are seen and 6 are ahead; 6 columns scroll and 2 are ahead.
      expect(built, lessThan(27 * 12));
      await t.pump();
      built = 0;
      await wheel(t, const Offset(0, 100));
      // Five rows come, each with ten cells and the two pinned ones.
      expect(built, lessThanOrEqualTo(6 * 12));
    });

    testWidgets('the headings stay, and the rows go under them', (t) async {
      await show(t);
      expect(at(t, 'Column 1'), const Offset(120, 0));
      expect(at(t, '0.1'), const Offset(120, 20));
      await wheel(t, const Offset(0, 50));
      expect(at(t, 'Column 1'), const Offset(120, 0));
      expect(at(t, '4.1'), const Offset(120, 50));
      // What is under a heading gets no press there.
      expect(find.text('2.1').hitTestable(at: Alignment.topLeft), findsNothing);
    });

    testWidgets('the pinned columns stay at both sides', (t) async {
      await show(t);
      expect(at(t, 'Name').dx, 0);
      expect(at(t, 'Hours').dx, 720);
      await wheel(t, const Offset(250, 0));
      expect(at(t, 'Name').dx, 0);
      expect(at(t, 'Hours').dx, 720);
      expect(at(t, 'Column 4').dx, 120 + 300 - 250);
    });

    testWidgets('a pinned column knows that others are under it', (t) async {
      await show(t);
      List<String> over() => [
        for (final MapEntry(:key, :value) in states.entries)
          if (key.startsWith('5 ') && value.contains(WidgetState.scrolledUnder))
            key,
      ];
      await t.pump();
      expect(over(), ['5 hours']);
      await wheel(t, const Offset(50, 0));
      await t.pump();
      expect(over(), unorderedEquals(['5 name', '5 hours']));
      await wheel(t, const Offset(1e9, 0));
      await t.pump();
      expect(over(), ['5 name']);
    });

    testWidgets('both ways at once', (t) async {
      await show(t);
      await wheel(t, const Offset(30, 40));
      expect(at(t, '3.3'), const Offset(120 + 200 - 30, 20 + 60 - 40));
    });

    testWidgets('down to the last row and the last column', (t) async {
      await show(t);
      await wheel(t, const Offset(1e9, 1e9));
      await t.pumpAndSettle();
      await wheel(t, const Offset(1e9, 1e9));
      await t.pumpAndSettle();
      expect(at(t, '9999.48'), const Offset(620, 400));
    });

    testWidgets('a narrow window lets the pinned columns go too, those at the '
        'end first', (t) async {
      await show(t, width: 360);
      await wheel(t, const Offset(100, 0));
      expect(at(t, 'Name').dx, 0);
      expect(find.text('Hours'), findsNothing);
      await show(t, width: 200);
      expect(at(t, 'Name').dx, -100);
    });

    testWidgets('the columns at the end go even if only those at the start are '
        'too wide', (t) async {
      layout = const RawTableLayout(widths: {'name': 230});
      await show(t, width: 400);
      await wheel(t, const Offset(50, 0));
      expect(at(t, 'Name').dx, -50);
      expect(find.text('Hours'), findsNothing);
    });

    testWidgets('a grip is at the edge that people drag, at the start of a '
        'column that is pinned at the end', (t) async {
      await show(
        t,
        edge: (context) => const Align(
          alignment: AlignmentDirectional.centerEnd,
          child: SizedBox(width: 2, height: 10, child: ColoredBox(color: grip)),
        ),
      );
      final grips = find.byWidgetPredicate(
        (box) => box is ColoredBox && box.color == grip,
      );
      expect(t.getCenter(grips.first).dx, at(t, 'Column 1').dx - 1);
      expect(t.getCenter(grips.last).dx, at(t, 'Hours').dx + 1);
    });

    testWidgets('larger text makes the columns wider, but not those that '
        'people have set', (t) async {
      await show(t);
      expect(at(t, 'Column 3').dx, 120 + 200);
      await show(t, text: 1.5);
      expect(at(t, 'Column 3').dx, (120 + 200) * 1.5);
      await show(t);
      expect(at(t, 'Column 3').dx, 120 + 200);
      layout = const RawTableLayout(widths: {'c1': 130});
      await show(t, text: 1.5);
      expect(at(t, 'Column 2').dx, 120 * 1.5 + 130);
    });

    testWidgets('in a wide window the columns stand side by side', (t) async {
      layout = RawTableLayout(
        shown: {for (var i = 4; i < 49; i++) 'c$i': false},
      );
      await show(t);
      expect(at(t, 'Column 3').dx, 120 + 200);
      expect(at(t, 'Hours').dx, 120 + 300);
      expect(states['1 hours'], isEmpty);
      await t.tapAt(const Offset(430, 30), kind: PointerDeviceKind.mouse);
      await t.pump();
      expect(controller.range.value?.column, 'hours');
    });

    testWidgets('where a little is missing for all columns, those of text give '
        'it', (t) async {
      controller = grid(
        columns: [
          RawDataGridColumn.number(
            id: 'name',
            label: 'Name',
            width: 120,
            valueOf: (entry) => entry.id,
          ),
          for (final (i, least) in const [(1, 40.0), (2, 195.0)])
            RawDataGridColumn(
              id: 'c$i',
              label: 'Column $i',
              width: 200,
              minWidth: least,
              textOf: (entry) => '${entry.id}.$i',
            ),
          RawDataGridColumn.number(
            id: 'hours',
            label: 'Hours',
            width: 80,
            valueOf: (entry) => entry.hours,
          ),
        ],
      );
      List<double> starts() => [
        for (final label in const ['Column 1', 'Column 2', 'Hours'])
          at(t, label).dx,
      ];

      await show(t, width: 600);
      expect(starts(), [120, 320, 520]);
      // 17 less is all that they may give: 12, and 5 down to the least width.
      await show(t, width: 583);
      expect(starts(), [120, 308, 503]);
      await wheel(t, const Offset(100, 0));
      expect(starts(), [120, 308, 503]);
      // More is missing: they are as wide as they were, and scroll.
      await show(t, width: 582);
      expect(starts(), [120, 320, 520]);
      // People gave one a width.
      layout = const RawTableLayout(widths: {'c1': 200});
      await show(t, width: 590);
      expect(starts(), [120, 320, 520]);
    });

    testWidgets('it has the scroll bars of the app, which select nothing', (
      t,
    ) async {
      await show(t);
      expect(
        find.byWidgetPredicate(
          (bar) =>
              bar is RawScrollbar &&
              // Not the one of the field.
              find
                  .ancestor(
                    of: find.byWidget(bar),
                    matching: find.byType(EditableText),
                  )
                  .evaluate()
                  .isEmpty,
        ),
        findsNWidgets(2),
      );
      await wheel(t, const Offset(0, 10));
      await t.pump(const Duration(milliseconds: 400));
      // Under the headings, where the thumb begins.
      final mouse = await t.startGesture(
        const Offset(797, 24),
        kind: PointerDeviceKind.mouse,
      );
      await t.pump();
      await mouse.moveBy(const Offset(0, 100));
      await t.pump();
      await mouse.up();
      await t.pumpAndSettle();
      expect(controller.range.value, isNull);
      expect(find.text('0.1'), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('right to left', (t) async {
      await show(t, way: TextDirection.rtl);
      expect(t.getTopRight(find.text('Name')).dx, 800);
      expect(t.getTopRight(find.text('Column 1')).dx, 680);
      await wheel(t, const Offset(-50, 0));
      expect(t.getTopRight(find.text('Name')).dx, 800);
      expect(t.getTopRight(find.text('Column 2')).dx, 630);
    });

    testWidgets('a finger scrolls it', (t) async {
      await show(t);
      await t.dragFrom(const Offset(400, 300), const Offset(0, -290));
      await t.pumpAndSettle();
      expect(at(t, 'Column 1').dy, 0);
      expect(find.text('0.1'), findsNothing);
    });
  });

  group('columns', () {
    testWidgets('a press on a heading sorts', (t) async {
      await show(t);
      await t.tap(find.text('Hours'));
      await t.pump();
      expect(find.text('Hours up'), findsOneWidget);
      expect(at(t, '0.1').dy, 20);
      expect(at(t, '50.1').dy, 40);
      await t.tap(find.text('Hours up'));
      await t.pump();
      expect(at(t, '7.1').dy, 20);
    });

    testWidgets('the end of a heading makes it wider', (t) async {
      await show(t);
      final mouse = await t.startGesture(
        const Offset(218, 10),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(30, 0));
      await t.pump();
      expect(at(t, 'Column 2').dx, 250);
      await mouse.up();
      await t.pump();
      expect(layout.widths['c1'], 130);
      expect(at(t, '0.2').dx, 250);
    });

    testWidgets('a column at the end grows towards the start', (t) async {
      await show(t);
      final mouse = await t.startGesture(
        const Offset(722, 10),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(-20, 0));
      await mouse.up();
      await t.pump();
      expect(layout.widths['hours'], 100);
      expect(at(t, 'Hours').dx, 700);
    });

    testWidgets('a heading is moved with its cells, and not past a pinned '
        'one', (t) async {
      await show(t);
      final mouse = await t.startGesture(
        t.getCenter(find.text('Column 1')),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(-200, 0));
      await t.pump();
      expect(states['0 c1'], contains(WidgetState.dragged));
      expect(states['0 c2'], isEmpty);
      await mouse.moveBy(const Offset(320, 0));
      await t.pump();
      expect(at(t, '0.1').dx, 240);
      await mouse.up();
      await t.pumpAndSettle();
      expect(layout.order.take(3), ['name', 'c2', 'c1']);
      expect(at(t, '0.1').dx, 220);
      expect(states['0 c1'], isEmpty);
    });

    testWidgets('a right click on a heading and a held finger ask for the '
        'menu of columns', (t) async {
      await show(t);
      final heading = at(t, 'Column 2') + const Offset(20, 8);
      await t.tapAt(
        heading,
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      expect(asked, ['c2 of 50']);
      final finger = await t.startGesture(heading);
      await t.pump(const Duration(seconds: 1));
      expect(asked, hasLength(1));
      await finger.up();
      await t.pumpAndSettle();
      expect(asked, ['c2 of 50', 'c2 of 50']);
      expect(layout, const RawTableLayout());
      // One that moves takes the column along instead.
      final moving = await t.startGesture(heading);
      await t.pump(const Duration(seconds: 1));
      await moving.moveBy(const Offset(120, 0));
      await t.pump();
      await moving.up();
      await t.pumpAndSettle();
      expect(asked, hasLength(2));
      expect(
        layout.order.indexOf('c2'),
        greaterThan(layout.order.indexOf('c3')),
      );
    });

    testWidgets('a hidden column is gone', (t) async {
      layout = const RawTableLayout(shown: {'c1': false});
      await show(t);
      expect(find.text('Column 1'), findsNothing);
      expect(at(t, '0.2').dx, 120);
    });
  });

  testWidgets('only the row under the mouse is built again', (t) async {
    await show(t);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(400, 10));
    await t.pump();
    built = 0;
    await mouse.moveTo(const Offset(400, 50));
    await t.pump();
    expect(states['1 c1'], {WidgetState.hovered});
    expect(states['1 hours'], contains(WidgetState.hovered));
    expect(built, lessThanOrEqualTo(12));
    await wheel(t, const Offset(0, 20));
    await t.pump();
    expect(states['10 c1'], {WidgetState.hovered});
    await mouse.removePointer();
  });

  testWidgets('the row under a mouse that selects is hovered too', (t) async {
    await show(t);
    final mouse = await t.startGesture(
      const Offset(400, 50),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(const Offset(400, 110));
    await t.pump();
    expect(states['4 hours'], contains(WidgetState.hovered));
    await mouse.up();
    await t.pump();
    expect(states['1 hours'], isNot(contains(WidgetState.hovered)));
    expect(states['4 hours'], contains(WidgetState.hovered));
  });

  group('values', () {
    final one = [
      _Entry(
        1,
        hours: 1234.5,
        due: DateTime(2026, 3, 4),
        paid: const RawMoney(123450, 'EUR'),
        billed: true,
      ),
      const _Entry(2),
    ];
    List<RawDataGridColumn<_Entry>> kinds() => [
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        valueOf: (entry) => entry.hours,
      ),
      RawDataGridColumn.date(
        id: 'due',
        label: 'Due',
        valueOf: (entry) => entry.due,
      ),
      RawDataGridColumn.money(
        id: 'paid',
        label: 'Paid',
        valueOf: (entry) => entry.paid,
      ),
      RawDataGridColumn.yesNo(
        id: 'billed',
        label: 'Billed',
        valueOf: (entry) => entry.billed,
      ),
    ];

    testWidgets('are written in the language of the app', (t) async {
      controller = grid(rows: one, columns: kinds());
      await show(t);
      for (final text in ['1,234.5', 'Mar 4, 2026', '€1,234.50', 'Yes']) {
        expect(find.text(text), findsOneWidget);
      }
      await show(t, locale: const Locale('de'));
      await t.pump();
      for (final text in ['1.234,5', '4. März 2026', 'Ja']) {
        expect(find.text(text), findsOneWidget);
      }
    });

    test('nothing comes last', () {
      for (final column in kinds()) {
        final sorted = grid(rows: one.reversed.toList(), columns: kinds())
          ..sortBy(column.id);
        expect(sorted.rowAt(0)!.id, 1, reason: column.id);
      }
    });
  });

  testWidgets('a screen reader hears a table with its rows', (t) async {
    final handle = t.ensureSemantics();
    await show(t);
    SemanticsNode? found;
    bool visit(SemanticsNode node) {
      if (node.role == SemanticsRole.table) found = node;
      node.visitChildren(visit);
      return true;
    }

    visit(
      t.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
    );
    final table = found!;
    expect(table.label, 'Entries');
    List<SemanticsNode> inside(SemanticsNode node) {
      final all = <SemanticsNode>[];
      node.visitChildren((child) {
        all.add(child);
        return true;
      });
      return all;
    }

    final rows = inside(table);
    expect(rows.map((row) => row.role).toSet(), {SemanticsRole.row});
    expect(inside(rows.first).map((cell) => cell.role).toSet(), {
      SemanticsRole.columnHeader,
    });
    final first = inside(rows[1]);
    expect(first.map((cell) => cell.role).toSet(), {SemanticsRole.cell});
    expect(first.take(3).map((cell) => cell.label), ['0', '0.1', '0.2']);
    handle.dispose();
  });

  // Row and column of the cell with the keyboard, and the corners of the range.
  String where() {
    final range = controller.range.value;
    if (range == null) return 'nowhere';
    final cell = '${range.row} ${range.column}';
    return range.cellCount == 1
        ? cell
        : '$cell in ${range.firstRow} ${range.columns.first}'
              ' to ${range.lastRow} ${range.columns.last}';
  }

  Future<void> key(
    WidgetTester t,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? and,
    LogicalKeyboardKey? or,
  }) async {
    for (final held in [?and, ?or]) {
      await t.sendKeyDownEvent(held);
    }
    await t.sendKeyEvent(key);
    for (final held in [?or, ?and]) {
      await t.sendKeyUpEvent(held);
    }
    await t.pump();
  }

  const shift = LogicalKeyboardKey.shiftLeft;
  LogicalKeyboardKey command() =>
      debugDefaultTargetPlatformOverride == TargetPlatform.macOS
      ? LogicalKeyboardKey.metaLeft
      : LogicalKeyboardKey.controlLeft;
  const desktops = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
  });

  group('the keyboard', () {
    testWidgets('Tab comes once, and the arrows go from cell to cell', (
      t,
    ) async {
      await show(t);
      expect(where(), 'nowhere');
      await key(t, LogicalKeyboardKey.tab);
      expect(where(), '0 name');
      expect(states['0 name'], {WidgetState.focused});
      expect(find.byKey(const ValueKey('frame true')), findsOneWidget);
      await key(t, LogicalKeyboardKey.arrowDown);
      await key(t, LogicalKeyboardKey.arrowRight);
      expect(where(), '1 c1');
      expect(states['0 name'], isEmpty);
      await key(t, LogicalKeyboardKey.arrowLeft);
      await key(t, LogicalKeyboardKey.arrowLeft);
      expect(where(), '1 name');
      await key(t, LogicalKeyboardKey.tab);
      expect(after.hasFocus, isTrue);
      expect(states['1 name'], isEmpty);
      expect(find.byKey(const ValueKey('frame false')), findsOneWidget);
      await key(t, LogicalKeyboardKey.tab, and: shift);
      expect(where(), '1 name');
      expect(states['1 name'], {WidgetState.focused});
    });

    testWidgets('it goes to the ends, and the cell is seen there', (t) async {
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      await key(t, LogicalKeyboardKey.end);
      expect(where(), '0 hours');
      await key(t, LogicalKeyboardKey.arrowLeft);
      expect(where(), '0 c48');
      // Before the sum, which is pinned at the end.
      expect(at(t, '0.48'), const Offset(620, 20));
      await key(t, LogicalKeyboardKey.arrowDown, and: command());
      expect(where(), '9999 c48');
      expect(at(t, '9999.48'), const Offset(620, 400));
      await key(t, LogicalKeyboardKey.home);
      expect(where(), '9999 name');
      await key(t, LogicalKeyboardKey.home, and: command());
      expect(where(), '0 name');
      expect(at(t, '0.48'), const Offset(620, 20));
      await key(t, LogicalKeyboardKey.end, and: command());
      expect(where(), '9999 hours');
      await key(t, LogicalKeyboardKey.arrowUp, and: command());
      await key(t, LogicalKeyboardKey.arrowLeft, and: command());
      expect(where(), '0 name');
    }, variant: desktops);

    testWidgets('a page is what is seen', (t) async {
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      await key(t, LogicalKeyboardKey.pageDown);
      expect(where(), '20 name');
      await key(t, LogicalKeyboardKey.pageUp);
      await key(t, LogicalKeyboardKey.pageUp);
      expect(where(), '0 name');
    });

    testWidgets('from right to left the arrows change sides', (t) async {
      await show(t, way: TextDirection.rtl);
      await key(t, LogicalKeyboardKey.tab);
      await key(t, LogicalKeyboardKey.arrowLeft);
      expect(where(), '0 c1');
      await key(t, LogicalKeyboardKey.arrowRight);
      expect(where(), '0 name');
    });

    testWidgets('a key brings back a cell that was scrolled away', (t) async {
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      await wheel(t, const Offset(0, 5000));
      expect(find.text('0.1'), findsNothing);
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(where(), '1 name');
      expect(at(t, '1.1'), const Offset(120, 20));
    });

    testWidgets('Up from the first row goes to the headings', (t) async {
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      await key(t, LogicalKeyboardKey.arrowUp);
      await key(t, LogicalKeyboardKey.arrowRight);
      await key(t, LogicalKeyboardKey.end);
      await key(t, LogicalKeyboardKey.enter);
      expect(controller.sortColumn, 'hours');
      await key(t, LogicalKeyboardKey.arrowLeft);
      // It can't be sorted, and has the keyboard all the same.
      expect(at(t, 'Column 48'), const Offset(620, 0));
      await wheel(t, const Offset(-5000, 0));
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(where(), '0 c48');
      expect(at(t, 'Column 48'), const Offset(620, 0));
    });

    testWidgets('without rows Tab goes to the headings', (t) async {
      controller = grid(rows: []);
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      await key(t, LogicalKeyboardKey.enter);
      expect(controller.sortColumn, 'name');
      await key(t, LogicalKeyboardKey.tab);
      expect(after.hasFocus, isTrue);
    });
  });

  group('several cells', () {
    testWidgets('Shift goes on from the cell', (t) async {
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      await key(t, LogicalKeyboardKey.arrowDown);
      await key(t, LogicalKeyboardKey.arrowRight);
      await key(t, LogicalKeyboardKey.arrowDown, and: shift);
      await key(t, LogicalKeyboardKey.arrowRight, and: shift);
      expect(where(), '1 c1 in 1 c1 to 2 c2');
      expect(states['2 c2'], {WidgetState.selected});
      expect(states['1 c1'], {WidgetState.selected, WidgetState.focused});
      expect(states['3 c2'], isEmpty);
      await key(t, LogicalKeyboardKey.arrowUp, and: shift);
      await key(t, LogicalKeyboardKey.arrowUp, and: shift);
      expect(where(), '1 c1 in 0 c1 to 1 c2');
      await key(t, LogicalKeyboardKey.arrowUp);
      expect(where(), '0 c1');
      expect(states['1 c2'], isEmpty);
    });

    testWidgets('whole rows, whole columns and everything', (t) async {
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      await key(t, LogicalKeyboardKey.arrowDown);
      await key(t, LogicalKeyboardKey.arrowRight);
      await key(t, LogicalKeyboardKey.space, and: shift);
      expect(where(), '1 c1 in 1 name to 1 hours');
      await key(t, LogicalKeyboardKey.arrowDown, and: shift);
      expect(where(), '1 c1 in 1 name to 2 hours');
      // It hasn't gone to the far end of the rows.
      expect(at(t, '1.1').dx, 120);
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(where(), '2 c1');
      await key(
        t,
        LogicalKeyboardKey.space,
        and: LogicalKeyboardKey.controlLeft,
      );
      expect(where(), '2 c1 in 0 c1 to 9999 c1');
      await key(t, LogicalKeyboardKey.keyA, and: command());
      expect(where(), '2 c1 in 0 name to 9999 hours');
      expect(at(t, '2.1'), const Offset(120, 60));
    }, variant: desktops);

    testWidgets('the frame goes over pinned columns and the others', (t) async {
      await show(t);
      Rect frame() => t.getRect(
        find.byWidgetPredicate((widget) => '${widget.key}'.contains('frame')),
      );
      controller
        ..selectCell(1, 'name')
        ..selectCell(3, 'c2', extend: true);
      await t.pump();
      expect(frame(), const Rect.fromLTRB(0, 40, 320, 100));
      await wheel(t, const Offset(150, 20));
      expect(frame(), const Rect.fromLTRB(0, 20, 170, 80));
      // The others have gone under the pinned one.
      await wheel(t, const Offset(400, 0));
      expect(frame(), const Rect.fromLTRB(0, 20, 120, 80));
      controller.selectCell(9999, 'c2', extend: true);
      await t.pump();
      expect(frame().bottom, lessThan(500));
    });

    testWidgets('a mouse draws them, and the grid scrolls for it', (t) async {
      await show(t);
      final mouse = await t.startGesture(
        const Offset(130, 50),
        kind: PointerDeviceKind.mouse,
      );
      await t.pump();
      expect(where(), '1 c1');
      expect(states['1 c1'], contains(WidgetState.focused));
      await mouse.moveTo(const Offset(330, 90));
      await t.pump();
      expect(where(), '1 c1 in 1 c1 to 3 c3');
      await mouse.moveTo(const Offset(330, 520));
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      final range = controller.range.value!;
      expect(range.lastRow, greaterThan(40));
      expect(find.text('${range.lastRow}.3'), findsOneWidget);
      await mouse.up();
      await t.pump();
      // Shift and a click go on from the same cell.
      await t.sendKeyDownEvent(shift);
      await t.tapAt(const Offset(230, 50), kind: PointerDeviceKind.mouse);
      await t.sendKeyUpEvent(shift);
      expect(controller.range.value!.row, 1);
      expect(controller.range.value!.columns, ['c1', 'c2']);
    });

    testWidgets('the right button selects the cell, and leaves several be', (
      t,
    ) async {
      await show(t);
      Future<void> press(Offset at) =>
          t.tapAt(at, buttons: kSecondaryButton, kind: PointerDeviceKind.mouse);
      await press(const Offset(130, 50));
      expect(where(), '1 c1');
      controller.selectCell(3, 'c3', extend: true);
      await press(const Offset(230, 70));
      expect(where(), '1 c1 in 1 c1 to 3 c3');
      await press(const Offset(130, 150));
      expect(where(), '6 c1');
    });

    testWidgets('a finger scrolls, taps, holds and drags a corner', (t) async {
      await show(
        t,
        handle: (_) =>
            const SizedBox.square(key: ValueKey('dot'), dimension: 12),
      );
      await t.dragFrom(const Offset(230, 200), const Offset(0, -60));
      await t.pumpAndSettle();
      expect(where(), 'nowhere');
      await wheel(t, const Offset(0, -500));
      // The engine says where a finger comes down as if it hovered there.
      await t.sendEventToBinding(
        const PointerHoverEvent(position: Offset(230, 50)),
      );
      await t.tapAt(const Offset(230, 50));
      await t.pump();
      expect(where(), '1 c2');
      expect(states['1 c3'], isEmpty);
      final dots = find.byKey(const ValueKey('dot'));
      expect(t.getCenter(dots.first), const Offset(220, 40));
      expect(t.getCenter(dots.last), const Offset(320, 60));
      await t.dragFrom(const Offset(320, 60), const Offset(100, 40));
      await t.pump();
      expect(where(), '1 c2 in 1 c2 to 3 c3');
      await t.dragFrom(const Offset(220, 40), const Offset(-100, 20));
      await t.pump();
      expect(where(), '2 c2 in 2 c1 to 3 c3');
      final finger = await t.startGesture(const Offset(230, 200));
      await t.pump(const Duration(milliseconds: 600));
      expect(where(), '9 c2');
      await finger.up();
      await t.pump();
      // Under the pinned column, a dot goes with the corner it belongs to.
      await wheel(t, const Offset(130, 0));
      expect(
        t.getRect(dots.first).overlaps(const Rect.fromLTWH(0, 0, 800, 420)),
        isFalse,
      );
      expect(t.getCenter(dots.last), const Offset(190, 220));
      await wheel(t, const Offset(100, 0));
      expect(
        t.getRect(dots.last).overlaps(const Rect.fromLTWH(0, 0, 800, 420)),
        isFalse,
      );
      await wheel(t, const Offset(-230, 0));
      expect(t.getCenter(dots.first), const Offset(220, 200));
      // A mouse needs none.
      await t.tapAt(const Offset(230, 50), kind: PointerDeviceKind.mouse);
      await t.pump();
      expect(dots, findsNothing);
    });
  });

  group('copying', () {
    late List<String?> copied;
    setUp(() {
      copied = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copied.add((call.arguments as Map)['text'] as String?);
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
    });

    RawDataGridController<_Entry> few() => grid(
      rows: [
        _Entry(1, hours: 1234.5, due: DateTime(2026, 11, 26), billed: true),
        const _Entry(2),
      ],
      columns: [
        RawDataGridColumn(
          id: 'words',
          label: 'Words',
          textOf: (entry) => entry.id == 1 ? 'a\tb\n"c"' : 'plain',
        ),
        RawDataGridColumn.number(
          id: 'hours',
          label: 'Hours',
          valueOf: (entry) => entry.hours,
        ),
        RawDataGridColumn.date(
          id: 'due',
          label: 'Due',
          valueOf: (entry) => entry.due,
        ),
        RawDataGridColumn.yesNo(
          id: 'billed',
          label: 'Billed',
          valueOf: (entry) => entry.billed,
        ),
      ],
    );

    testWidgets('tabs and lines, and quotes where a cell has one', (t) async {
      controller = few();
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      await key(t, LogicalKeyboardKey.keyA, and: command());
      await key(t, LogicalKeyboardKey.keyC, and: command());
      expect(copied, ['"a\tb\n""c"""\t1,234.5\t11/26/2026\tYes\nplain\t\t\t']);
    }, variant: desktops);

    testWidgets('in the language of the app', (t) async {
      controller = few();
      await show(t, locale: const Locale('de'));
      controller
        ..selectCell(0, 'hours')
        ..selectCell(0, 'due', extend: true);
      await controller.copy();
      expect(copied, ['1.234,5\t26.11.2026']);
    });

    testWidgets('the columns as people see them', (t) async {
      controller = few();
      layout = const RawTableLayout(
        order: ['due', 'hours', 'words', 'billed'],
        shown: {'words': false},
      );
      await show(t);
      controller
        ..selectCell(0, 'due')
        ..selectCell(0, 'billed', extend: true);
      await controller.copy();
      expect(copied, ['11/26/2026\t1,234.5\tYes']);
    });
  });

  group('the keyboard stays with its row', () {
    testWidgets('when it is sorted, changed and taken away', (t) async {
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      for (var i = 0; i < 3; i++) {
        await key(t, LogicalKeyboardKey.arrowDown);
      }
      expect(controller.rowAt(3)!.id, 3);
      controller.sortBy('name', RawSortDirection.descending);
      await t.pump();
      expect(where(), '9996 name');
      controller.sortBy(null);
      controller.selectCell(3, 'c1');
      controller.selectCell(5, 'c2', extend: true);
      // Other values in the same rows leave the range.
      controller.rows = [
        for (final entry in entries) _Entry(entry.id, hours: 1),
      ];
      await t.pump();
      expect(where(), '3 c1 in 3 c1 to 5 c2');
      controller.rows = entries.sublist(0, 2);
      await t.pump();
      expect(where(), '1 c1');
      controller.rows = [];
      await t.pump();
      expect(where(), 'nowhere');
    });

    testWidgets('and with its column, when that is moved or hidden', (t) async {
      await show(t);
      controller
        ..selectCell(3, 'c2')
        ..selectCell(4, 'c3', extend: true);
      layout = const RawTableLayout(shown: {'c1': false});
      await show(t);
      await t.pump();
      expect(where(), '3 c2 in 3 c2 to 4 c3');
      layout = const RawTableLayout(shown: {'c2': false});
      await show(t);
      await t.pump();
      expect(where(), '3 c3');
    });
  });

  group('a screen reader', () {
    List<String> said(WidgetTester t) => [
      for (final one in t.takeAnnouncements()) one.message,
    ];

    testWidgets('hears where people go, and only what is another', (t) async {
      final semantics = t.ensureSemantics();
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      expect(said(t), ['Name, 0, 1 of 10000']);
      await key(t, LogicalKeyboardKey.arrowRight);
      expect(said(t), ['Column 1, 0.1']);
      await key(t, LogicalKeyboardKey.arrowDown);
      expect(said(t), ['1, 1.1, 2 of 10000']);
      await key(t, LogicalKeyboardKey.arrowRight, and: shift);
      expect(said(t), ['Column 2, 1.2, 2 items selected']);
      semantics.dispose();
    });

    testWidgets('hears nothing while an arrow is held, and then the end', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await show(t);
      await key(t, LogicalKeyboardKey.tab);
      said(t);
      await t.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
      expect(said(t), ['1, 2 of 10000']);
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 30));
        await t.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
      }
      expect(said(t), isEmpty);
      await t.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
      await t.pump(const Duration(milliseconds: 250));
      expect(said(t), ['21, 22 of 10000']);
      semantics.dispose();
    });

    testWidgets('finds the field beside the table', (t) async {
      final semantics = t.ensureSemantics();
      await show(t);
      final field = t.getSemantics(find.byType(EditableText));
      expect(field.getSemanticsData().label, 'Entries');
      expect(field.getSemanticsData().flagsCollection.isTextField, isTrue);
      var up = field.parent;
      while (up != null) {
        expect(up.role, isNot(SemanticsRole.table));
        up = up.parent;
      }
      semantics.dispose();
    }, variant: desktops);

    testWidgets('selects a cell with a press, on a phone without a field', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await show(t);
      final cell = t.getSemantics(find.text('1.1'));
      t.binding.performSemanticsAction(
        SemanticsActionEvent(
          type: SemanticsAction.tap,
          nodeId: cell.id,
          viewId: t.view.viewId,
        ),
      );
      await t.pump();
      expect(where(), '1 c1');
      expect(
        t
            .getSemantics(find.text('1.1'))
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      expect(find.semantics.byLabel('Entries'), findsOneWidget);
      semantics.dispose();
    });
  });
}
