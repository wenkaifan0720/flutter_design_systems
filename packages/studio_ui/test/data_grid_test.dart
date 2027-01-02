import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/src/studio/select.dart';
import 'package:studio_ui/src/studio/parts/wedge.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/data_grid.dart';

void main() {
  testDataGrid(
    app: (home) => StudioApp(home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) =>
        StudioDataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
    // The bar in a cell.
    waiting: find.byWidgetPredicate(
      (box) =>
          box is Container &&
          box.decoration is BoxDecoration &&
          (box.decoration! as BoxDecoration).borderRadius ==
              BorderRadius.circular(3),
    ),
  );

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    double width = 632,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    StudioStyle? style,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) async {
    addTearDown(work.dispose);
    await tester.pumpWidget(
      StudioApp(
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
                  child: StudioDataGrid(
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
      tester.getRect(find.byType(StudioDataGrid<_Work>));

  StudioColors colorsOf(WidgetTester tester) =>
      StudioTheme.of(tester.element(find.byType(StudioDataGrid<_Work>))).colors;

  testWidgets('rows of 40 lie on glass, and the totals in a readout', (
    tester,
  ) async {
    await show(tester, _list());
    final colors = colorsOf(tester),
        first = tester.getRect(find.text('Task 1'));
    expect(tester.getRect(find.text('Task 2')).center.dy - first.center.dy, 40);
    expect(_groundOf(tester, find.text('Task 1')).color, colors.display);
    expect(_groundOf(tester, find.text('Total')).color, colors.readout);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a lamp selects its row, which is lit', (tester) async {
    final work = _list();
    await show(tester, work);
    Iterable<bool> lamps() => tester
        .widgetList<StudioLamp>(find.byType(StudioLamp))
        .map((lamp) => lamp.on);
    expect(lamps(), everyElement(false));
    final dark = _groundOf(tester, find.text('Task 1')).color;
    // All, then the first two rows.
    await tester.tap(find.byType(StudioLamp).at(2));
    await tester.pumpAndSettle();
    expect(work.selectedKeys, {'Task 1'});
    expect(lamps().where((on) => on), hasLength(1));
    expect(_groundOf(tester, find.text('Task 1')).color, isNot(dark));
    // The lamp of the heading is a dash while some are selected.
    expect(
      tester.getRect(find.byType(StudioLamp).first).top,
      greaterThan(tester.getRect(find.text('NAME')).bottom),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final direction in TextDirection.values) {
    testWidgets(
      'each check box is under its heading, ${direction.name}',
      (tester) async {
        await show(tester, _list(), direction: direction);
        final isLeft = direction == TextDirection.ltr;
        final heading = tester.getRect(find.text('BILLED'));
        final box = tester.getRect(find.byType(StudioCheckbox).first);
        // A finger has room round the box.
        final edge = isLeft
            ? box.center.dx - StudioCheckbox.size / 2 - heading.left
            : heading.right - box.center.dx - StudioCheckbox.size / 2;
        expect(edge, moreOrLessEquals(0, epsilon: 1.5));
        final names = [
          for (final text in ['NAME', 'Task 0', 'Total'])
            tester.getRect(find.text(text)),
        ];
        expect(
          {for (final name in names) (isLeft ? name.left : name.right).round()},
          hasLength(1),
          reason: '"Total" is with the names.',
        );
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.iOS,
      }),
    );
  }

  testWidgets('a cell with the focus is a slot whose light stays in it', (
    tester,
  ) async {
    await show(tester, _list());
    await tester.tap(find.text('Task 1'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final slot = find.ancestor(
      of: find.text('Task 2'),
      matching: find.byType(StudioSurface),
    );
    final decoration = tester.widget<StudioSurface>(slot.first).decoration;
    expect(decoration.depth, StudioDepth.sunk);
    expect(decoration.focus, colorsOf(tester).focusRing);
    expect(
      tester.getSize(
        find.ancestor(of: slot.first, matching: find.byType(ClipRRect)).first,
      ),
      tester.getSize(slot.first),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('in the menu of the columns only these have a lamp', (
    tester,
  ) async {
    await show(tester, _list(withBoxes: false));
    await tester.tap(find.text('HOURS'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    Finder rowOf(String words) => find.ancestor(
      of: find.text(words),
      matching: find.byType(StudioMenuRow),
    );
    final lamp = find.byType(StudioLamp);
    expect(find.descendant(of: rowOf('Hours'), matching: lamp), findsOneWidget);
    expect(
      find.descendant(of: rowOf('Show All'), matching: lamp),
      findsNothing,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the wedge of a group grows with the text', (tester) async {
    await show(tester, _list()..groupBy = const ['billed']);
    final wedge = find.byType(StudioWedge).first;
    final size = tester.getSize(wedge).height;
    await show(tester, _list()..groupBy = const ['billed'], scale: 2);
    expect(tester.getSize(wedge).height, 2 * size);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('without rows the words are under the headings', (tester) async {
    await show(tester, _list(count: 0, withBoxes: false));
    expect(
      tester.getRect(find.text('No rows')).left,
      moreOrLessEquals(tester.getRect(find.text('NAME')).left, epsilon: 1),
    );
  });

  testWidgets('a cell of your own stands in place of the text', (tester) async {
    await show(
      tester,
      _list(),
      cellBuilder: (context, cell) => cell.column.id == 'name'
          ? Text('${cell.index}!', key: const ValueKey('own'))
          : null,
    );
    expect(find.text('3!'), findsOneWidget);
    expect(find.text('Task 3'), findsNothing);
    expect(find.text('3.5'), findsOneWidget);
  });

  testWidgets('its style has the colours and the space in a cell', (
    tester,
  ) async {
    const green = Color(0xFF24A148), yellow = Color(0xFFF1C21B);
    await show(
      tester,
      _list(withBoxes: false),
      style: const StudioStyle(
        backgroundColor: WidgetStatePropertyAll(yellow),
        foregroundColor: WidgetStatePropertyAll(green),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
      ),
    );
    final name = find.text('Task 1');
    expect(
      tester.getRect(name).left - areaOf(tester).left,
      moreOrLessEquals(20 + StudioMetrics.recessInset, epsilon: 1),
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
