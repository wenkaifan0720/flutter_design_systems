import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/data_grid.dart';

import 'support/host.dart';
import 'support/pixels.dart';

void main() {
  testDataGrid(
    app: (home) => CarbonApp(home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) =>
        CarbonDataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
    waiting: find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.color == CarbonColors.light.skeletonElement,
    ),
  );

  final picture = GlobalKey();

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    double width = 632,
    TextDirection direction = TextDirection.ltr,
    CarbonTableSize? size,
    bool zebra = false,
    CarbonStyle? style,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) {
    addTearDown(work.dispose);
    return pumpCarbon(
      tester,
      RepaintBoundary(
        key: picture,
        child: SizedBox(
          height: 400,
          child: CarbonDataGrid(
            controller: work,
            semanticLabel: 'Work',
            size: size,
            zebra: zebra,
            style: style,
            onRowsChanged: (_) {},
            cellBuilder: cellBuilder,
          ),
        ),
      ),
      width: width,
      direction: direction,
    );
  }

  Offset placeOf(WidgetTester tester) => tester.getTopLeft(find.byKey(picture));

  for (final (size, height) in [
    (null, 40.0),
    (CarbonTableSize.xs, 24.0),
    (CarbonTableSize.sm, 32.0),
    (CarbonTableSize.lg, 48.0),
    (CarbonTableSize.xl, 64.0),
  ]) {
    testWidgets('its rows are as high as those of a table, ${size?.name}', (
      tester,
    ) async {
      await show(tester, _list(), size: size);
      final first = tester.getRect(find.text('Task 1'));
      expect(tester.getTopLeft(find.text('Task 2')).dy - first.top, height);
      final top = placeOf(tester).dy + 2 * height;
      expect(
        first.center.dy - top,
        size == CarbonTableSize.xl ? 25 : height / 2,
        reason: 'In a tall row the texts stand at the top.',
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('a finger has rows of 48', (tester) async {
    await show(tester, _list());
    expect(
      tester.getTopLeft(find.text('Task 2')).dy -
          tester.getTopLeft(find.text('Task 1')).dy,
      48,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final direction in TextDirection.values) {
    testWidgets(
      'each check box is under its heading, ${direction.name}',
      (tester) async {
        await show(tester, _list(), direction: direction);
        final boxes = find.byType(CarbonCheckbox);
        // All, then those that select the first row and that say it is billed.
        final [all, first, billed] = [
          for (var i = 0; i < 3; i++) tester.getRect(boxes.at(i)),
        ];
        expect(first.center.dx, moreOrLessEquals(all.center.dx, epsilon: .1));
        final heading = tester.getRect(find.text('Billed'));
        // The box is in the middle of the room to press.
        final edge = direction == TextDirection.ltr
            ? billed.center.dx - 8 - heading.left
            : heading.right - billed.center.dx - 8;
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
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.iOS,
      }),
    );
  }

  testWidgets('every second row of a striped one is darker', (tester) async {
    await show(tester, _list(), zebra: true);
    final shot = await Shot.of(tester, picture);
    final c = CarbonTheme.of(tester.element(find.byType(CarbonDataGrid<_Work>)))
        .colors;
    // In the space before the words of the first rows.
    Color row(int index, [int y = 20]) => shot.at(52, 40 * (index + 1) + y);
    expect(apart(row(0), c.layer01), lessThan(2));
    expect(apart(row(1), c.layerAccent01), lessThan(2));
    expect(apart(row(2), c.layer01), lessThan(2));
    expect(apart(row(0, 39), c.layer01), lessThan(2), reason: 'No line.');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a pinned column has a line once others are under it', (
    tester,
  ) async {
    await show(tester, _list(), width: 380);
    final name = tester.getRect(find.text('Task 1'));
    // The last pixel of the names.
    const x = 48 + 120 - 1;
    final y = (name.center.dy - placeOf(tester).dy).round();
    final before = (await Shot.of(tester, picture)).at(x, y);
    await tester.drag(
      find.byType(CarbonDataGrid<_Work>),
      const Offset(-60, 0),
      kind: PointerDeviceKind.trackpad,
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Task 1')), name);
    final after = (await Shot.of(tester, picture)).at(x, y);
    expect(after.computeLuminance(), lessThan(before.computeLuminance()));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a cell of your own stands in place of the text', (tester) async {
    await show(
      tester,
      _list(),
      cellBuilder: (context, cell) => cell.column.id == 'name'
          ? CarbonTag(label: Text('${cell.index}!'))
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
      _list(),
      style: CarbonStyle.from(
        backgroundColor: yellow,
        foregroundColor: green,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
    final name = tester.getRect(find.text('Task 1'));
    expect(name.left - placeOf(tester).dx, 48 + 8);
    expect(tester.widget<Text>(find.text('Task 1')).style!.color, green);
    final shot = await Shot.of(tester, picture);
    expect(apart(shot.at(52, 100), yellow), lessThan(2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final withBoxes in [true, false]) {
    testWidgets(
      'the name of a group is ${withBoxes ? 'under the texts' : 'after the arrow'}',
      (tester) async {
        final work = _list(withBoxes: withBoxes)..groupBy = const ['billed'];
        await show(tester, work);
        final start = placeOf(tester).dx;
        expect(
          tester.getTopLeft(find.text('Yes').first).dx - start,
          withBoxes ? 48 + 16 : 16 + 16 + 16,
        );
        expect(
          tester.getTopLeft(find.text('Task 0')).dx - start,
          withBoxes ? 48 + 16 : 16,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  for (final direction in TextDirection.values) {
    testWidgets(
      'the arrow of a narrow heading leaves its words whole, ${direction.name}',
      (tester) async {
        final work = _list(width: 130);
        await show(tester, work, direction: direction);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        for (final (label, isNumeric) in [('Billed', false), ('Hours', true)]) {
          final words = find.text(label);
          bool isCut() =>
              tester.renderObject<RenderParagraph>(words).didExceedMaxLines;
          expect(isCut(), isFalse, reason: '$label at rest');
          final there = tester.getRect(words);
          await mouse.moveTo(there.center);
          await tester.pumpAndSettle();
          expect(isCut(), isFalse, reason: '$label under the mouse');
          expect(tester.getRect(words), there);
          final arrow = tester.getRect(find.byType(CarbonIcon).first);
          final isRight = isNumeric == (direction == TextDirection.rtl);
          expect(
            isRight ? arrow.left - there.right : there.left - arrow.right,
            greaterThanOrEqualTo(8),
          );
          expect(
            isRight
                ? there.left + 130 - 16 - arrow.right
                : arrow.left - (there.right + 16 - 130),
            greaterThanOrEqualTo(4),
          );
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets(
    'the arrow of a wide heading is as far from its end as the words',
    (tester) async {
      await show(tester, _list(width: 160)..sortBy('billed'));
      final arrow = tester.getRect(find.byType(CarbonIcon).first);
      final words = tester.getRect(find.text('Billed'));
      expect(arrow.right, words.left - 16 + 160 - 16);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('without rows it says so under the headings', (tester) async {
    await show(tester, _list(count: 0));
    final words = tester.getRect(find.text('No rows'));
    expect(words.top - placeOf(tester).dy, 40 + 48);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}

RawDataGridController<_Work> _list({
  int count = 40,
  bool withBoxes = true,
  double width = 120,
}) => RawDataGridController(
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
      width: 120,
      pinned: RawDataGridPin.start,
      valueOf: (work) => work.name,
    ),
    RawDataGridColumn.yesNo(
      id: 'billed',
      label: 'Billed',
      width: width,
      valueOf: (work) => work.isBilled,
      withValue: (work, isBilled) =>
          (name: work.name, hours: work.hours, isBilled: isBilled),
    ),
    RawDataGridColumn.number(
      id: 'hours',
      label: 'Hours',
      width: width,
      hasTotal: true,
      valueOf: (work) => work.hours,
    ),
  ],
);

typedef _Work = ({String name, double hours, bool isBilled});
