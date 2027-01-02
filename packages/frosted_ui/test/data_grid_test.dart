import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/data_grid.dart';

void main() {
  testDataGrid(
    app: (home) => FrostedApp(home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) =>
        FrostedDataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
    // The bar in a cell.
    waiting: find.byType(FractionallySizedBox),
  );

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    double width = 632,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    FrostedStyle? style,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) async {
    addTearDown(work.dispose);
    await tester.pumpWidget(
      FrostedApp(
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
                  child: FrostedDataGrid(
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

  FrostedThemeData themeOf(WidgetTester tester) =>
      tester.element(find.byType(FrostedDataGrid<_Work>)).frostedTheme;

  testWidgets('numbers are as light as the words, and their sum is heavier', (
    tester,
  ) async {
    await show(tester, _list(count: 3));
    FontWeight? weight(String text) =>
        tester.widget<Text>(find.text(text)).style!.fontWeight;
    expect(weight('1.5'), weight('Task 1'));
    expect(weight('4.5')!.value, greaterThan(weight('1.5')!.value));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a cell lets the glass through, and the field over it does not', (
    tester,
  ) async {
    await show(tester, _list());
    expect(_groundOf(tester, find.text('Task 1')).color, isNull);
    await tester.tap(find.text('1.5'));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final field = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.byType(EditableText),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  (widget.decoration as BoxDecoration).boxShadow != null,
            ),
          )
          .first,
    );
    expect((field.decoration as BoxDecoration).color!.a, 1);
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
      themeOf(tester).colorScheme.accentSubtle,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('its style has the colours', (tester) async {
    const green = Color(0xFF24A148);
    await show(
      tester,
      _list(),
      style: const FrostedStyle(foregroundColor: WidgetStatePropertyAll(green)),
    );
    expect(tester.widget<Text>(find.text('Task 1')).style!.color, green);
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
          withValue: (work, hours) => (
            name: work.name,
            hours: (hours ?? 0).toDouble(),
            isBilled: work.isBilled,
          ),
        ),
      ],
    );

typedef _Work = ({String name, double hours, bool isBilled});
