import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/data_grid.dart';

import 'support.dart' as support;

void main() {
  final colors = SpectrumThemeData.light().colors;

  testDataGrid(
    app: (home) => SpectrumApp(theme: SpectrumThemeData.light(), home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) =>
        SpectrumDataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
    waiting: find.byWidgetPredicate(
      (widget) => switch (widget) {
        Container(:final BoxDecoration decoration) =>
          decoration.color == colors.gray[100],
        _ => false,
      },
    ),
  );

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    double width = 632,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    SpectrumTableDensity density = SpectrumTableDensity.regular,
    bool quiet = false,
    SpectrumStyle? style,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) {
    addTearDown(work.dispose);
    return support.show(
      tester,
      SizedBox(
        height: 400,
        child: SpectrumDataGrid(
          controller: work,
          semanticLabel: 'Work',
          density: density,
          quiet: quiet,
          style: style,
          onLayoutChanged: (_) {},
          onRowsChanged: (_) {},
          cellBuilder: cellBuilder,
        ),
      ),
      width: width,
      scale: scale,
      direction: direction,
    );
  }

  Rect areaOf(WidgetTester tester) =>
      tester.getRect(find.byType(SpectrumDataGrid<_Work>));

  for (final (density, height) in [
    (SpectrumTableDensity.compact, 32.0),
    (SpectrumTableDensity.regular, 40.0),
    (SpectrumTableDensity.spacious, 48.0),
  ]) {
    testWidgets('its rows are as high as those of a table, ${density.name}', (
      tester,
    ) async {
      await show(tester, _list(), density: density);
      final first = tester.getRect(find.text('Task 1'));
      expect(tester.getTopLeft(find.text('Task 2')).dy - first.top, height);
      expect(
        first.center.dy - areaOf(tester).top,
        moreOrLessEquals(1 + 32 + 1.5 * height, epsilon: 1),
        reason: 'The headings are 32 high.',
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('a finger has rows of 50', (tester) async {
    await show(tester, _list());
    expect(
      tester.getTopLeft(find.text('Task 2')).dy -
          tester.getTopLeft(find.text('Task 1')).dy,
      50,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final direction in TextDirection.values) {
    testWidgets(
      'each check box is under its heading, ${direction.name}',
      (tester) async {
        await show(tester, _list(), direction: direction);
        final isLeft = direction == TextDirection.ltr;
        final boxes = find.byType(SpectrumCheckbox);
        // All, then those that select the first row and that say it is billed.
        final [all, first, billed] = [
          for (var i = 0; i < 3; i++) tester.getRect(boxes.at(i)),
        ];
        expect(first.center.dx, moreOrLessEquals(all.center.dx, epsilon: .1));
        final heading = tester.getRect(find.text('Billed'));
        // The box is in the middle of the room to press.
        final half = defaultTargetPlatform == TargetPlatform.iOS ? 10 : 8;
        final edge = isLeft
            ? billed.center.dx - half - heading.left
            : heading.right - billed.center.dx - half;
        expect(edge, moreOrLessEquals(0, epsilon: 1));
        final names = [
          for (final text in ['Name', 'Task 0', 'Total'])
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

  for (final scale in [1.0, 2.0]) {
    for (final withBoxes in [true, false]) {
      testWidgets(
        'the name of a group is ${withBoxes ? 'under the texts' : 'after the arrow'}, '
        'text at $scale',
        (tester) async {
          final work = _list(withBoxes: withBoxes)..groupBy = const ['billed'];
          await show(tester, work, scale: scale);
          final start = areaOf(tester).left + 1;
          expect(
            tester.getTopLeft(find.text('Yes').first).dx - start,
            withBoxes ? 40 + 16 : 16 + 28,
          );
          expect(
            tester.getTopLeft(find.text('Task 0')).dx - start,
            withBoxes ? 40 + 16 : 16,
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }

  testWidgets('the line where a column ends shows under the mouse', (
    tester,
  ) async {
    await show(tester, _list());
    final heading = tester.getRect(find.text('Billed'));
    final end = Offset(heading.left - 16 + 120 - .5, heading.center.dy);
    expect(
      await support.pixel(tester, end),
      isSameColorAs(colors.gray[75]),
      reason: 'At rest there is none.',
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: heading.center);
    await tester.pumpAndSettle();
    expect(await support.pixel(tester, end), isSameColorAs(colors.gray[300]));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final direction in TextDirection.values) {
    testWidgets(
      'the sign of a sorted column is before the words, ${direction.name}',
      (tester) async {
        final work = _list()..sortBy('hours');
        await show(tester, work, direction: direction);
        final isLeft = direction == TextDirection.ltr;
        final words = tester.getRect(find.text('Hours'));
        final sign = tester.getRect(find.byType(SpectrumIcon).first);
        expect(isLeft ? words.left - sign.right : sign.left - words.right, 8);
        // The words still end above the numbers.
        final number = tester.getRect(find.text('0.5'));
        expect(
          isLeft ? words.right : words.left,
          moreOrLessEquals(isLeft ? number.right : number.left, epsilon: .1),
        );
        expect(
          tester
              .renderObject<RenderParagraph>(find.text('Hours'))
              .didExceedMaxLines,
          isFalse,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets('a pinned column has a line once others are under it', (
    tester,
  ) async {
    await show(tester, _list(), width: 340);
    final name = tester.getRect(find.text('Task 1'));
    final end = Offset(areaOf(tester).left + 1 + 40 + 120 - .5, name.center.dy);
    expect(await support.pixel(tester, end), isSameColorAs(colors.gray[25]));
    await tester.drag(
      find.byType(SpectrumDataGrid<_Work>),
      const Offset(-60, 0),
      kind: PointerDeviceKind.trackpad,
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Task 1')), name);
    expect(await support.pixel(tester, end), isSameColorAs(colors.gray[300]));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a quiet one has no border at the sides, and one above', (
    tester,
  ) async {
    await show(tester, _list(), quiet: true);
    final area = areaOf(tester);
    expect(
      await support.pixel(tester, area.topLeft + const Offset(.5, 60)),
      isSameColorAs(colors.gray[25]),
    );
    expect(
      await support.pixel(tester, area.topCenter + const Offset(0, .5)),
      isSameColorAs(colors.gray[300]),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a cell of your own stands in place of the text', (tester) async {
    await show(
      tester,
      _list(),
      cellBuilder: (context, cell) => cell.column.id == 'name'
          ? SpectrumBadge(child: Text('${cell.index}!'))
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
      style: SpectrumStyle.from(
        backgroundColor: yellow,
        foregroundColor: green,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
    final name = tester.getRect(find.text('Task 1'));
    expect(name.left - areaOf(tester).left, 1 + 40 + 8);
    expect(tester.widget<Text>(find.text('Task 1')).style!.color, green);
    expect(
      await support.pixel(tester, name.centerLeft - const Offset(4, 0)),
      isSameColorAs(yellow),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('without rows it says so in the middle', (tester) async {
    await show(tester, _list(count: 0));
    final words = tester.getCenter(find.text('No rows')), area = areaOf(tester);
    expect(words.dx, moreOrLessEquals(area.center.dx, epsilon: 1));
    expect(words.dy, moreOrLessEquals(area.center.dy + 16, epsilon: 1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}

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
