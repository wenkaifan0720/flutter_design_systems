import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/data_grid.dart';

import 'support.dart' as support;

void main() {
  setUpAll(support.loadFonts);

  testDataGrid(
    app: (home) => AntApp(theme: AntThemeData.light(), home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) => AntDataGrid(
      controller: controller,
      semanticLabel: 'Work',
      layout: layout,
      onLayoutChanged: onLayoutChanged,
      onRowsChanged: onRowsChanged,
    ),
    waiting: find.byType(FractionallySizedBox),
  );

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    double width = 600,
    AntFormFactor form = AntFormFactor.desktop,
    TextDirection direction = TextDirection.ltr,
    AntSize? size,
    ValueChanged<RawTableLayout>? onLayoutChanged,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) {
    addTearDown(work.dispose);
    return support.show(
      tester,
      SizedBox(
        height: 400,
        child: AntDataGrid(
          controller: work,
          semanticLabel: 'Work',
          size: size,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: (_) {},
          cellBuilder: cellBuilder,
        ),
      ),
      width: width,
      theme: AntThemeData.light(formFactor: form),
      direction: direction,
    );
  }

  for (final (size, height) in [
    (null, 39.0),
    (AntSize.middle, 47.0),
    (AntSize.large, 55.0),
  ]) {
    testWidgets('its rows are as high as those of a table, ${size?.name}', (
      tester,
    ) async {
      await show(tester, _list(), size: size);
      expect(
        tester.getTopLeft(find.text('Task 2')).dy -
            tester.getTopLeft(find.text('Task 1')).dy,
        height,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  for (final form in AntFormFactor.values) {
    for (final direction in TextDirection.values) {
      testWidgets('each check box is under its heading, ${form.name}, '
          '${direction.name}', (tester) async {
        await show(tester, _list(), form: form, direction: direction);
        final boxes = find.byType(AntCheckbox);
        // All, then those that select the first row and that say it is billed.
        final [all, first, billed] = [
          for (var i = 0; i < 3; i++) tester.getRect(boxes.at(i)),
        ];
        expect(first.center.dx, moreOrLessEquals(all.center.dx, epsilon: .1));
        final heading = tester.getRect(find.text('Billed'));
        final side = form == AntFormFactor.mobile ? 22.0 : 16.0;
        // The box is in the middle of the room to press.
        final edge = direction == TextDirection.ltr
            ? billed.center.dx - side / 2 - heading.left
            : heading.right - billed.center.dx - side / 2;
        expect(edge, moreOrLessEquals(0, epsilon: 1));
        final names = [
          for (final text in ['Name', 'Task 0', 'Total'])
            tester.getRect(find.text(text)),
        ];
        expect(
          {
            for (final name in names)
              (direction == TextDirection.ltr ? name.left : name.right).round(),
          },
          hasLength(1),
          reason: '"Total" is with the names.',
        );
      });
    }
  }

  testWidgets('a cell of your own stands in place of the text', (tester) async {
    await show(
      tester,
      _list(),
      cellBuilder: (context, cell) => cell.column.id == 'name'
          ? AntTag(child: Text('${cell.index}!'))
          : null,
    );
    expect(find.text('3!'), findsOneWidget);
    expect(find.text('Task 3'), findsNothing);
    expect(find.text('3.5'), findsOneWidget);
  });

  testWidgets('a pinned column has a shadow once others are under it', (
    tester,
  ) async {
    await show(tester, _list(), width: 340);
    final name = tester.getRect(find.text('Task 1'));
    final beside = Offset(
      tester.getTopLeft(find.byType(AntDataGrid<_Work>)).dx + 32 + 120 + 1,
      name.center.dy + 14,
    );
    final before = await support.pixel(tester, beside);
    await tester.drag(
      find.byType(AntDataGrid<_Work>),
      const Offset(-60, 0),
      kind: PointerDeviceKind.trackpad,
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Task 1')), name);
    final after = await support.pixel(tester, beside);
    expect(after.computeLuminance(), lessThan(before.computeLuminance()));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('without rows it is as far from the headings as a table', (
    tester,
  ) async {
    await show(tester, _list(0));
    final grid = tester.getTopLeft(find.byType(AntDataGrid<_Work>));
    final empty = tester.getRect(find.byType(AntEmpty));
    expect(empty.top - grid.dy, 39 + 16);
    final at = Offset(grid.dx + 60, empty.bottom);
    expect(
      await support.pixel(tester, at.translate(0, 16)),
      isNot(await support.pixel(tester, at.translate(0, 8))),
      reason: 'A line ends the part without rows.',
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a phone has the columns in a sheet with check boxes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    RawTableLayout? layout;
    await show(
      tester,
      _list(),
      form: AntFormFactor.mobile,
      onLayoutChanged: (now) => layout = now,
    );
    await tester.longPress(find.text('Hours'));
    await tester.pumpAndSettle();
    expect(find.text('Columns'), findsOneWidget);
    final row = find.descendant(
      of: find.byType(AntListItem),
      matching: find.text('Hours'),
    );
    expect(
      tester.getSemantics(row),
      isSemantics(label: 'Hours', isChecked: true, hasTapAction: true),
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Columns'), findsNothing);
    expect(layout!.shown, {'hours': false});
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}

RawDataGridController<_Work> _list([int count = 40]) => RawDataGridController(
  rows: [
    for (var i = 0; i < count; i++)
      (name: 'Task $i', hours: i + .5, isBilled: i.isEven),
  ],
  rowKey: (work) => work.name,
  columns: [
    const RawDataGridColumn.selection(),
    RawDataGridColumn.text(
      id: 'name',
      label: 'Name',
      width: 120,
      pinned: RawDataGridPin.start,
      valueOf: (work) => work.name,
    ),
    RawDataGridColumn.yesNo(
      id: 'billed',
      label: 'Billed',
      width: 120,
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
