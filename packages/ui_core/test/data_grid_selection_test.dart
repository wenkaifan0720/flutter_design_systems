import 'dart:ui' as ui;
import 'dart:ui' show CheckedState;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _Row {
  const _Row(this.id, this.client, [this.parts = const []]);

  final int id;
  final String client;
  final List<_Row> parts;
}

void main() {
  late RawDataGridController<_Row> controller;
  late Map<String, RawDataGridCell<_Row>> cells;
  late RawDataGridHeading<_Row> box;
  late List<List<RawDataGridChange<_Row>>> changes;
  late int menu;

  _Row row(int id, {List<_Row> parts = const []}) =>
      _Row(id, id.isEven ? 'Museum' : 'Harbour', parts);

  List<RawDataGridColumn<_Row>> columns() => [
    const RawDataGridColumn.selection(),
    RawDataGridColumn.text(
      id: 'name',
      label: 'Name',
      width: 100,
      pinned: RawDataGridPin.start,
      valueOf: (row) => 'Row ${row.id}',
    ),
    RawDataGridColumn.text(
      id: 'client',
      label: 'Client',
      width: 300,
      valueOf: (row) => row.client,
      withValue: (row, client) => _Row(row.id, client, row.parts),
    ),
    RawDataGridColumn.number(
      id: 'number',
      label: 'Number',
      width: 300,
      hasTotal: true,
      valueOf: (row) => row.id,
    ),
  ];

  setUp(() {
    controller = RawDataGridController(
      rows: [for (var i = 0; i < 100; i++) row(i)],
      rowKey: (row) => row.id,
      columns: columns(),
    );
    addTearDown(() => controller.dispose());
    cells = {};
    changes = [];
    menu = 0;
  });

  Future<void> show(WidgetTester t, {Color? shadow}) => t.pumpWidget(
    Localizations(
      locale: const Locale('en'),
      delegates: const [
        RawWidgetsLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(
                autofocus: true,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: RepaintBoundary(
                    child: SizedBox(
                      width: 400,
                      height: 420,
                      child: RawDataGrid<_Row>(
                        controller: controller,
                        semanticLabel: 'Rows',
                        rowExtent: 20,
                        selectionExtent: 40,
                        onLayoutChanged: (_) {},
                        onRowsChanged: changes.add,
                        onChooseColumns: (heading, _) =>
                            menu = RawTableColumns.choicesOf(heading).length,
                        headingBuilder: (context, heading) {
                          if (heading.column.selectsRows) box = heading;
                          return Text(heading.column.label);
                        },
                        summaryBuilder: (context, summary) =>
                            Text(summary.label ?? summary.text),
                        cellBuilder: (context, cell) {
                          cells['${cell.index} ${cell.column.id}'] = cell;
                          final text = Text(cell.text, softWrap: false);
                          return shadow == null ||
                                  !cell.states.contains(
                                    WidgetState.scrolledUnder,
                                  )
                              ? text
                              : CustomPaint(
                                  painter: _Shadow(shadow),
                                  child: text,
                                );
                        },
                      ),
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

  List<int> selected() => [for (final row in controller.selectedRows) row.id];

  // In the middle of a row's check box.
  Offset boxOf(int row) => Offset(20, 20.0 + 20 * row + 10);

  Future<void> press(WidgetTester t, Offset at, PointerDeviceKind kind) async {
    await t.tapAt(at, kind: kind);
    await t.pumpAndSettle();
  }

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a press anywhere in the cell selects the row, by '
        '${kind.name}', (t) async {
      await show(t);
      await press(t, boxOf(2) + const Offset(-15, 6), kind);
      await press(t, boxOf(4), kind);
      expect(selected(), [2, 4]);
      expect(cells['2 selection']!.value, true);
      expect(cells['3 selection']!.value, false);
      expect(cells['2 client']!.states, contains(WidgetState.selected));
      expect(cells['2 client']!.isRowSelected, isTrue);
      expect(controller.range.value?.row, 4);
      expect(controller.range.value?.column, 'selection');
      await press(t, boxOf(2), kind);
      expect(selected(), [4]);
    });
  }

  testWidgets('with Shift all rows up to this one, and still one cell', (
    t,
  ) async {
    await show(t);
    await press(t, boxOf(2), PointerDeviceKind.mouse);
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await press(t, boxOf(5), PointerDeviceKind.mouse);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(selected(), [2, 3, 4, 5]);
    expect(controller.range.value?.cellCount, 1);
  });

  testWidgets('a control in the cell selects it once', (t) async {
    await show(t);
    cells['3 selection']!.onChanged!(true);
    await t.pumpAndSettle();
    expect(selected(), [3]);
  });

  testWidgets('Space and Enter turn all the selected boxes over', (t) async {
    await show(t);
    controller
      ..toggle(controller.rows[1])
      ..selectCell(1, 'selection')
      ..selectCell(4, 'selection', extend: true);
    FocusScope.of(t.element(find.text('Name'))).nextFocus();
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(selected(), isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(selected(), [1, 2, 3, 4]);
    await t.sendKeyDownEvent(LogicalKeyboardKey.control);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.sendKeyUpEvent(LogicalKeyboardKey.control);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(controller.selectedCount, 0);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(controller.selectedCount, 100);
  });

  testWidgets('the keyboard comes to the name first', (t) async {
    await show(t);
    FocusScope.of(t.element(find.text('Name'))).nextFocus();
    await t.pumpAndSettle();
    expect(controller.range.value?.column, 'name');
  });

  testWidgets('the one in the heading has all of them', (t) async {
    await show(t);
    expect(box.selection, RawDataTableSelection.none);
    await press(t, const Offset(20, 10), PointerDeviceKind.mouse);
    expect(controller.selectedCount, 100);
    expect(box.selection, RawDataTableSelection.all);
    await press(t, boxOf(0), PointerDeviceKind.mouse);
    expect(box.selection, RawDataTableSelection.some);
    await press(t, const Offset(20, 10), PointerDeviceKind.mouse);
    await press(t, const Offset(20, 10), PointerDeviceKind.mouse);
    expect(controller.selectedCount, 0);
    controller.rows = const [];
    await t.pumpAndSettle();
    expect(box.onSelectAll, isNull);
  });

  testWidgets('rows of a server have none in the heading', (t) async {
    controller = RawDataGridController.lazy(
      rowKey: (row) => row.id,
      load: (request) async => RawDataGridResponse(
        rows: [
          for (var i = request.first; i < request.first + request.count; i++)
            row(request.sortColumn == null ? i : 999 - i),
        ],
        rowCount: 1000,
      ),
      columns: columns(),
    );
    await show(t);
    await t.pumpAndSettle();
    expect((box.selection, box.onSelectAll), (null, null));
    await press(t, boxOf(2), PointerDeviceKind.mouse);
    expect(selected(), [2]);
    // By the name of its column the server gives others first.
    controller.sort('name');
    await t.pumpAndSettle();
    expect(cells['2 name']!.row.id, 997);
    expect(controller.selectedKeys, {2});
  });

  testWidgets('it is neither copied nor pasted over', (t) async {
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return call.method == 'Clipboard.getData'
            ? {'text': 'Row 9\tCity\nRow 8\tPort'}
            : null;
      },
    );
    await show(t);
    controller
      ..selectCell(0, 'selection')
      ..selectCell(1, 'client', extend: true);
    await controller.copy();
    expect(copied, 'Row 0\tMuseum\nRow 1\tHarbour');
    copied = null;
    controller.selectCell(3, 'selection');
    await controller.copy();
    expect(copied, isNull);
    await controller.paste();
    await t.pumpAndSettle();
    expect(
      [for (final change in changes.single) change.after.client],
      ['City', 'Port'],
    );
  });

  testWidgets('a screen reader has a check box for each row', (t) async {
    final handle = t.ensureSemantics();
    await show(t);
    await press(t, boxOf(1), PointerDeviceKind.touch);
    expect(
      find.semantics.byLabel('Select Row 1').evaluate().single,
      isSemantics(
        label: 'Select Row 1',
        hasCheckedState: true,
        isChecked: true,
        hasTapAction: true,
      ),
    );
    final all = find.semantics.byLabel('Select all').evaluate().single;
    expect(all.flagsCollection.isChecked, CheckedState.mixed);
    handle.dispose();
  });

  testWidgets('in a tree the arrow stays with the name', (t) async {
    controller = RawDataGridController.tree(
      roots: [
        row(1, parts: [row(2), row(3)]),
        row(4),
      ],
      childrenOf: (row) => row.parts,
      rowKey: (row) => row.id,
      columns: columns(),
    );
    await show(t);
    expect(cells['0 selection']!.onToggle, isNull);
    cells['0 name']!.onToggle!();
    await t.pumpAndSettle();
    expect(cells['1 name']!.row.id, 2);
    expect(cells['1 name']!.depth, 1);
    controller.selectCell(0, 'selection');
    await press(t, boxOf(1), PointerDeviceKind.mouse);
    expect(selected(), [2]);
  });

  testWidgets('the line of a group begins at its start', (t) async {
    controller.groupBy = ['client'];
    await show(t);
    expect(t.getTopLeft(find.text('Museum').first).dx, 0);
    await press(t, boxOf(0), PointerDeviceKind.mouse);
    expect(selected(), isEmpty);
    await press(t, boxOf(1), PointerDeviceKind.mouse);
    expect(selected(), [0]);
  });

  testWidgets('people can not hide it, and no menu names it', (t) async {
    await show(t);
    await t.tapAt(
      const Offset(20, 10),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    expect(menu, 3);
  });

  test('100,000 selected rows come at once', () {
    final many = RawDataGridController(
      rows: [for (var i = 0; i < 100000; i++) row(i)],
      rowKey: (row) => row.id,
      columns: columns(),
    );
    addTearDown(many.dispose);
    many
      ..selectAll()
      ..query = '1'
      ..toggle(many.rows.first);
    expect(many.selectedRows, hasLength(99999));
  }, timeout: const Timeout(Duration(seconds: 10)));

  testWidgets('what a pinned cell draws beside itself lies over the others', (
    t,
  ) async {
    await show(t, shadow: const Color(0xFF00FF00));
    final mouse = TestPointer(7, PointerDeviceKind.mouse);
    await t.sendEventToBinding(mouse.hover(const Offset(300, 200)));
    await t.sendEventToBinding(mouse.scroll(const Offset(50, 0)));
    await t.pumpAndSettle();
    final picture = t.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(
            of: find.byType(RawDataGrid<_Row>),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    await t.runAsync(() async {
      final image = await picture.toImage();
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      ))!;
      int at(int x, int y) => bytes.getUint32((y * image.width + x) * 4);
      expect(at(145, 50), 0x00FF00FF);
      // Not over the headings, and no further than it is drawn.
      expect(at(145, 5), isNot(0x00FF00FF));
      expect(at(155, 50), isNot(0x00FF00FF));
      image.dispose();
    });
  });
}

// A band of 10 beside the cell, which is 100 wide.
class _Shadow extends CustomPainter {
  const _Shadow(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTWH(size.width, 0, 10, size.height),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Shadow old) => color != old.color;
}
