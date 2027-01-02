import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/data_grid.dart';

void main() {
  testDataGrid(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) =>
        LedgerDataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
    // The bar in a cell.
    waiting: find.byType(FractionallySizedBox),
    // Two lines.
    totalsRule: 2,
  );

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    double width = 632,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    LedgerStyle? style,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) async {
    addTearDown(work.dispose);
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: Directionality(
              textDirection: direction,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  height: 400,
                  child: LedgerDataGrid(
                    controller: work,
                    semanticLabel: 'Work',
                    style: style,
                    onLayoutChanged: (_) {},
                    onRowsChanged: (_) {},
                    cellBuilder: cellBuilder,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Rect areaOf(WidgetTester tester) =>
      tester.getRect(find.byType(LedgerDataGrid<_Work>));

  LedgerThemeData themeOf(WidgetTester tester) =>
      tester.element(find.byType(LedgerDataGrid<_Work>)).ledgerTheme;

  testWidgets('numbers are as light as the words, and their sum is heavier', (
    tester,
  ) async {
    await show(tester, _list(count: 3));
    FontWeight? weight(String text) =>
        tester.widget<Text>(find.text(text)).style!.fontWeight;
    expect(weight('1.5'), weight('Task 1'));
    expect(weight('4.5')!.value, greaterThan(weight('1.5')!.value));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a cell with the focus is ruled twice at its foot', (
    tester,
  ) async {
    await show(tester, _list());
    final ink = themeOf(tester).textPrimary;
    Iterable<Border> lines(String text) => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find
                .ancestor(of: find.text(text), matching: find.byType(Stack))
                .first,
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => (box.decoration as BoxDecoration).border)
        .whereType<Border>()
        .where((border) => border.top.color == ink);
    await tester.tap(find.text('Task 1'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final twice = lines('Task 2').single;
    expect(twice.bottom.color, ink);
    expect(twice.bottom.width, greaterThan(twice.top.width));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a selected row keeps its colour under the mouse', (
    tester,
  ) async {
    final work = _list();
    await show(tester, work);
    work.toggle(work.rows[1]);
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('Task 1')));
    await tester.pumpAndSettle();
    expect(
      _groundOf(tester, find.text('Task 1')).color,
      themeOf(tester).selectedFill,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('its style has the colours and the space in a cell', (
    tester,
  ) async {
    const green = Color(0xFF24A148), yellow = Color(0xFFF1C21B);
    await show(
      tester,
      _list(withBoxes: false),
      style: const LedgerStyle(
        backgroundColor: WidgetStatePropertyAll(yellow),
        foregroundColor: WidgetStatePropertyAll(green),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
      ),
    );
    final name = find.text('Task 1');
    expect(
      tester.getRect(name).left,
      moreOrLessEquals(areaOf(tester).left + 20),
    );
    expect(tester.widget<Text>(name).style!.color, green);
    expect(_groundOf(tester, name).color, yellow);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}

// The background of the cell that [inside] is in.
BoxDecoration _groundOf(WidgetTester tester, Finder inside) =>
    tester
            .widgetList<DecoratedBox>(
              find.ancestor(of: inside, matching: find.byType(DecoratedBox)),
            )
            .map((box) => box.decoration)
            .firstWhere(
              (decoration) =>
                  decoration is BoxDecoration &&
                  decoration.border is BorderDirectional,
            )
        as BoxDecoration;

RawDataGridController<_Work> _list({int count = 40, bool withBoxes = true}) =>
    RawDataGridController(
      rows: [
        for (var i = 0; i < count; i++)
          (name: 'Task $i', hours: i + .5, isBilled: i.isEven),
      ],
      rowKey: (work) => work.name,
      columns: [
        if (withBoxes) const RawDataGridColumn.selection(),
        RawDataGridColumn.text(
          id: 'name',
          label: 'Name',
          width: 140,
          pinned: RawDataGridPin.start,
          valueOf: (work) => work.name,
        ),
        RawDataGridColumn.yesNo(
          id: 'billed',
          label: 'Billed',
          width: 120,
          sortable: false,
          valueOf: (work) => work.isBilled,
          withValue: (work, isBilled) =>
              (name: work.name, hours: work.hours, isBilled: isBilled),
        ),
        RawDataGridColumn.number(
          id: 'hours',
          label: 'Hours',
          width: 120,
          hasTotal: true,
          valueOf: (work) => work.hours,
        ),
      ],
    );

typedef _Work = ({String name, double hours, bool isBilled});
