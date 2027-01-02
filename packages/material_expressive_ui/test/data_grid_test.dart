import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/data_grid.dart';

void main() {
  final theme = ExpressiveThemeData.baseline();
  final colors = theme.colors;

  testDataGrid(
    app: (home) => ExpressiveApp(brightness: Brightness.light, home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) =>
        ExpressiveDataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
    waiting: find.byWidgetPredicate(
      (widget) => switch (widget) {
        DecoratedBox(:final ShapeDecoration decoration) =>
          decoration.color == colors.secondaryContainer,
        _ => false,
      },
    ),
  );

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    double width = 636,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    ExpressiveDensity? density,
    ExpressiveComponentThemeData? style,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) async {
    addTearDown(work.dispose);
    await tester.pumpWidget(
      ExpressiveApp(
        brightness: Brightness.light,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: Directionality(textDirection: direction, child: child!),
        ),
        home: RepaintBoundary(
          key: _page,
          child: ColoredBox(
            color: colors.surface,
            child: Center(
              child: SizedBox(
                width: width,
                height: 400,
                child: ExpressiveDataGrid(
                  controller: work,
                  semanticLabel: 'Work',
                  density: density,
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
    );
    await tester.pumpAndSettle();
  }

  Rect areaOf(WidgetTester tester) =>
      tester.getRect(find.byType(ExpressiveDataGrid<_Work>));
  // Words are painted on fractions of a pixel.
  double stepOf(WidgetTester tester) =>
      ((tester.getTopLeft(find.text('Task 2')).dy -
                  tester.getTopLeft(find.text('Task 1')).dy) *
              100)
          .round() /
      100;

  for (final (density, row, heading) in [
    (ExpressiveDensity.standard, 52.0, 56.0),
    (ExpressiveDensity.compact, 44.0, 48.0),
  ]) {
    testWidgets('its rows are $row high with the density $density', (
      tester,
    ) async {
      await show(tester, _list(), density: density);
      expect(stepOf(tester), row);
      expect(
        tester.getCenter(find.text('Name')).dy - areaOf(tester).top,
        moreOrLessEquals(1 + heading / 2, epsilon: 1),
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets(
    'without a density it is as tight as the theme, and never under a finger',
    (tester) async {
      await show(tester, _list());
      expect(
        stepOf(tester),
        defaultTargetPlatform == TargetPlatform.iOS ? 52 : 44,
      );
      await show(
        tester,
        _list(),
        density: const ExpressiveDensity(vertical: -4),
      );
      expect(
        stepOf(tester),
        defaultTargetPlatform == TargetPlatform.iOS ? 48 : 36,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
    }),
  );

  for (final direction in TextDirection.values) {
    testWidgets(
      'each checkbox is under its heading, ${direction.name}',
      (tester) async {
        await show(tester, _list(), direction: direction);
        final isLeft = direction == TextDirection.ltr;
        final boxes = find.byType(ExpressiveCheckbox);
        // All, then those that select the first row and that say it is billed.
        final [all, first, billed] = [
          for (var i = 0; i < 3; i++) tester.getRect(boxes.at(i)),
        ];
        expect(first.center.dx, moreOrLessEquals(all.center.dx, epsilon: .1));
        final heading = tester.getRect(find.text('Billed'));
        // The box of 20 is in the middle of the room to press.
        final edge = isLeft
            ? billed.center.dx - 10 - heading.left
            : heading.right - billed.center.dx - 10;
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
            withBoxes ? 44 + 16 : 16 + 28,
          );
          expect(
            tester.getTopLeft(find.text('Task 0')).dx - start,
            withBoxes ? 44 + 16 : 16,
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }

  testWidgets('a heading has an arrow and a line at its end under the mouse', (
    tester,
  ) async {
    await show(tester, _list());
    final words = tester.getRect(find.text('Billed'));
    final end = Offset(words.left - 16 + 160 - .5, words.center.dy);
    expect(await _pixel(tester, end), isSameColorAs(colors.surface));
    expect(find.byType(ExpressiveGlyph), findsNothing);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: words.center);
    await tester.pumpAndSettle();
    expect(await _pixel(tester, end), isSameColorAs(colors.outlineVariant));
    expect(find.byType(ExpressiveGlyph), findsOneWidget);
    expect(
      tester.getRect(find.text('Billed')),
      words,
      reason: 'The words stay where they are.',
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final direction in TextDirection.values) {
    testWidgets(
      'the arrow of a sorted column of numbers is before the words, ${direction.name}',
      (tester) async {
        final work = _list()..sortBy('hours');
        await show(tester, work, direction: direction);
        final isLeft = direction == TextDirection.ltr;
        final words = tester.getRect(find.text('Hours'));
        final arrow = tester.getRect(find.byType(ExpressiveGlyph).first);
        expect(isLeft ? words.left - arrow.right : arrow.left - words.right, 4);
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
    await show(tester, _list(), width: 460);
    final name = tester.getRect(find.text('Task 1'));
    final end = Offset(areaOf(tester).left + 1 + 44 + 160 - .5, name.center.dy);
    expect(await _pixel(tester, end), isSameColorAs(colors.surface));
    await tester.drag(
      find.byType(ExpressiveDataGrid<_Work>),
      const Offset(-60, 0),
      kind: PointerDeviceKind.trackpad,
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Task 1')), name);
    expect(await _pixel(tester, end), isSameColorAs(colors.outlineVariant));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the menu of the columns has check marks, without colours', (
    tester,
  ) async {
    await show(tester, _list());
    await tester.tapAt(
      tester.getCenter(find.text('Hours')),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    final billed = tester.getRect(find.text('Billed').last);
    final hide = tester.getRect(find.textContaining('Hide'));
    expect(hide.left, billed.left, reason: 'All labels stand in a line.');
    final paper = await _pixel(tester, hide.centerLeft - const Offset(40, 0));
    expect(
      await _pixel(tester, billed.centerLeft - const Offset(40, 0)),
      isSameColorAs(paper),
    );
    expect(paper, isNot(isSameColorAs(colors.tertiaryContainer)));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a cell of your own stands in place of the text', (tester) async {
    await show(
      tester,
      _list(),
      cellBuilder: (context, cell) =>
          cell.column.id == 'name' ? Text('${cell.index}!') : null,
    );
    expect(find.text('3!'), findsOneWidget);
    expect(find.text('Task 3'), findsNothing);
    expect(find.text('3.5'), findsOneWidget);
  });

  testWidgets('its style has the colours, the height and the space in a cell', (
    tester,
  ) async {
    const green = Color(0xFF24A148), yellow = Color(0xFFF1C21B);
    await show(
      tester,
      _list(),
      style: const ExpressiveComponentThemeData(
        backgroundColor: WidgetStatePropertyAll(yellow),
        foregroundColor: WidgetStatePropertyAll(green),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
        minimumSize: WidgetStatePropertyAll(Size(0, 60)),
      ),
    );
    final name = tester.getRect(find.text('Task 1'));
    expect(name.left - areaOf(tester).left, 1 + 44 + 8);
    expect(stepOf(tester), 60);
    expect(tester.widget<Text>(find.text('Task 1')).style!.color, green);
    expect(
      await _pixel(tester, name.centerLeft - const Offset(4, 0)),
      isSameColorAs(yellow),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('without rows it says so in the middle', (tester) async {
    await show(tester, _list(count: 0));
    final words = tester.getCenter(find.text('No rows')), area = areaOf(tester);
    expect(words.dx, moreOrLessEquals(area.center.dx, epsilon: 1));
    expect(words.dy, moreOrLessEquals(area.center.dy + 24, epsilon: 1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}

const _page = ValueKey('page');

/// The colour that is drawn at [at].
Future<Color> _pixel(WidgetTester tester, Offset at) async {
  final page = tester.renderObject<RenderRepaintBoundary>(find.byKey(_page));
  final data = await tester.runAsync(() async {
    final image = await page.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final width = image.width;
    image.dispose();
    return (bytes!, width);
  });
  final (bytes, width) = data!;
  final x = (at.dx * 2).floor(), y = (at.dy * 2).floor();
  final i = (y * width + x) * 4;
  return Color.fromARGB(
    bytes.getUint8(i + 3),
    bytes.getUint8(i),
    bytes.getUint8(i + 1),
    bytes.getUint8(i + 2),
  );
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
          width: 160,
          pinned: RawDataGridPin.start,
          valueOf: (work) => work.name,
        ),
        RawDataGridColumn.yesNo(
          id: 'billed',
          label: 'Billed',
          width: 160,
          valueOf: (work) => work.isBilled,
          withValue: (work, isBilled) =>
              (name: work.name, hours: work.hours, isBilled: isBilled),
        ),
        RawDataGridColumn.number(
          id: 'hours',
          label: 'Hours',
          width: 160,
          hasTotal: true,
          valueOf: (work) => work.hours,
        ),
      ],
    );

typedef _Work = ({String name, double hours, bool isBilled});
