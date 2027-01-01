import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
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
  late RawDataGridController<_Entry> controller;
  late RawTableLayout layout;
  late int built;
  late Map<String, Set<WidgetState>> states;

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
  });

  Future<void> show(
    WidgetTester t, {
    double width = 800,
    double height = 420,
    TextDirection way = TextDirection.ltr,
    Locale locale = const Locale('en'),
    bool changes = true,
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
          data: const MediaQueryData(size: Size(800, 600)),
          child: Align(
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
                    states['${cell.index} ${cell.column.id}'] = cell.states;
                    return Text(cell.text, softWrap: false);
                  },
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

    testWidgets('a narrow window lets the pinned columns go too', (t) async {
      await show(t, width: 360);
      await wheel(t, const Offset(100, 0));
      expect(at(t, 'Name').dx, -100);
    });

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
    expect(states['1 hours'], {WidgetState.hovered});
    expect(built, lessThanOrEqualTo(12));
    await wheel(t, const Offset(0, 20));
    await t.pump();
    expect(states['10 c1'], {WidgetState.hovered});
    await mouse.removePointer();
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
        expect(sorted.rowAt(0).id, 1, reason: column.id);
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
}
