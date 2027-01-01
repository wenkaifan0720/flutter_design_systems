import 'dart:ui' as ui;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/data_grid.dart';

void main() {
  final colors = Fluent2ThemeData.lapis().colors;

  testDataGrid(
    app: (home) => Fluent2App(
      brightness: Brightness.light,
      device: Fluent2Device.web,
      home: home,
    ),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) =>
        Fluent2TableView(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
    waiting: find.byWidgetPredicate(
      (widget) => switch (widget) {
        DecoratedBox(:final BoxDecoration decoration) =>
          decoration.color == colors.neutralStencil1,
        _ => false,
      },
    ),
  );

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    Fluent2Device device = Fluent2Device.web,
    Fluent2ThemeData? theme,
    double width = 640,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    Fluent2TableSize size = Fluent2TableSize.medium,
    Fluent2Style? style,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) async {
    addTearDown(work.dispose);
    await tester.pumpWidget(
      Fluent2App(
        brightness: Brightness.light,
        light: theme,
        device: device,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: Directionality(textDirection: direction, child: child!),
        ),
        home: RepaintBoundary(
          key: _page,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: Center(
              child: SizedBox(
                width: width,
                height: 400,
                child: Fluent2TableView(
                  controller: work,
                  semanticLabel: 'Work',
                  size: size,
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
      tester.getRect(find.byType(Fluent2TableView<_Work>));
  double stepOf(WidgetTester tester) =>
      tester.getTopLeft(find.text('Task 2')).dy -
      tester.getTopLeft(find.text('Task 1')).dy;

  for (final (device, size, height) in [
    (Fluent2Device.web, Fluent2TableSize.medium, 44.0),
    (Fluent2Device.web, Fluent2TableSize.small, 34.0),
    (Fluent2Device.web, Fluent2TableSize.extraSmall, 24.0),
    (Fluent2Device.windows, Fluent2TableSize.medium, 40.0),
    (Fluent2Device.windows, Fluent2TableSize.small, 32.0),
    (Fluent2Device.windows, Fluent2TableSize.extraSmall, 24.0),
  ]) {
    testWidgets('its rows are $height high, ${size.name} on ${device.name}', (
      tester,
    ) async {
      await show(tester, _list(), device: device, size: size);
      expect(stepOf(tester), height);
      expect(
        tester.getCenter(find.byType(Fluent2Checkbox).at(1)).dy -
            areaOf(tester).top,
        moreOrLessEquals(32 + height / 2, epsilon: 1.5),
        reason: 'The headings are 32 high.',
      );
      // A box is higher than the smallest rows with the room round it.
      final boxes = find.byType(Fluent2Checkbox);
      expect(tester.getSize(boxes.at(1)), tester.getSize(boxes.at(0)));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('a finger has rows and headings as high as the theme asks for', (
    tester,
  ) async {
    await show(tester, _list(), device: Fluent2Device.mobile);
    expect(stepOf(tester), 44);
    await show(
      tester,
      _list(),
      device: Fluent2Device.mobile,
      size: Fluent2TableSize.extraSmall,
      theme: Fluent2ThemeData.lapis().copyWith(
        tapTargets: RawTapTargets.material,
      ),
    );
    expect(stepOf(tester), 48);
    expect(
      tester.getCenter(find.byType(Fluent2Checkbox).first).dy -
          areaOf(tester).top,
      moreOrLessEquals(24, epsilon: 1),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final device in Fluent2Device.values) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'each check box is under its heading, ${device.name} ${direction.name}',
        (tester) async {
          await show(tester, _list(), device: device, direction: direction);
          final isLeft = direction == TextDirection.ltr;
          final boxes = find.byType(Fluent2Checkbox);
          // All, then those that select the first row and that say it is billed.
          final [all, first, billed] = [
            for (var i = 0; i < 3; i++) tester.getRect(boxes.at(i)),
          ];
          expect(first.center.dx, moreOrLessEquals(all.center.dx, epsilon: .1));
          final heading = tester.getRect(find.text('Billed'));
          // The box, of 16 or 20, is in the middle of the room to press.
          final edge = isLeft
              ? billed.center.dx - heading.left
              : heading.right - billed.center.dx;
          expect(edge, moreOrLessEquals(9, epsilon: 1.5));
          final names = [
            for (final text in ['Name', 'Task 0', 'Total'])
              tester.getRect(find.text(text)),
          ];
          expect(
            {
              for (final name in names)
                (isLeft ? name.left : name.right).round(),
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
  }

  for (final scale in [1.0, 2.0]) {
    for (final withBoxes in [true, false]) {
      testWidgets(
        'the name of a group is ${withBoxes ? 'under the texts' : 'after the arrow'}, '
        'text at $scale',
        (tester) async {
          final work = _list(withBoxes: withBoxes)..groupBy = const ['billed'];
          await show(tester, work, scale: scale);
          final start = areaOf(tester).left;
          expect(
            tester.getTopLeft(find.text('Yes').first).dx - start,
            withBoxes ? 44 + 8 : 8 + 20,
          );
          expect(
            tester.getTopLeft(find.text('Task 0')).dx - start,
            withBoxes ? 44 + 8 : 8,
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }

  testWidgets(
    'a heading has a background and a line at its end under the mouse',
    (tester) async {
      await show(tester, _list());
      final words = tester.getRect(find.text('Billed'));
      final end = Offset(words.left - 8 + 160 - .5, words.center.dy);
      final beside = words.centerRight + const Offset(8, 0);
      expect(
        await _pixel(tester, end),
        isSameColorAs(colors.neutralBackground1),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: words.center);
      await tester.pumpAndSettle();
      expect(
        await _pixel(tester, beside),
        isSameColorAs(colors.neutralBackground1Hover),
      );
      expect(await _pixel(tester, end), isSameColorAs(colors.neutralStroke1));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'a selected row is in the brand colour, and grey under the mouse',
    (tester) async {
      final work = _list();
      work.toggle(work.rows[1]);
      await show(tester, work);
      final at =
          tester.getRect(find.text('Task 1')).centerRight + const Offset(8, 0);
      final selected = await _pixel(tester, at);
      expect(selected.b, greaterThan(selected.r + .03));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(at);
      await tester.pumpAndSettle();
      expect(
        await _pixel(tester, at),
        isSameColorAs(colors.neutralBackground1Hover),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  for (final direction in TextDirection.values) {
    testWidgets(
      'the arrow of a sorted column of numbers is before the words, ${direction.name}',
      (tester) async {
        final work = _list()..sortBy('hours');
        await show(tester, work, direction: direction);
        final isLeft = direction == TextDirection.ltr;
        final words = tester.getRect(find.text('Hours'));
        final arrow = tester.getRect(find.byIcon(Fluent2Icons.arrowUp));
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
    final end = Offset(areaOf(tester).left + 44 + 160 - .5, name.center.dy);
    expect(await _pixel(tester, end), isSameColorAs(colors.neutralBackground1));
    await tester.drag(
      find.byType(Fluent2TableView<_Work>),
      const Offset(-60, 0),
      kind: PointerDeviceKind.trackpad,
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Task 1')), name);
    expect(await _pixel(tester, end), isSameColorAs(colors.neutralStroke1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('on Windows it has lines after the columns and round it all', (
    tester,
  ) async {
    for (final device in [Fluent2Device.web, Fluent2Device.windows]) {
      await show(tester, _list(), device: device);
      final area = areaOf(tester);
      final name = tester.getRect(find.text('Task 1'));
      final onWindows = device == Fluent2Device.windows;
      final paper = await _pixel(tester, name.centerRight + const Offset(9, 0));
      for (final (what, at) in [
        // The line after the check boxes is a pixel before the name's space.
        ('column', Offset(name.left - 12.5, name.center.dy)),
        ('outline', Offset(area.left + .5, name.center.dy)),
      ]) {
        expect(
          await _pixel(tester, at),
          onWindows ? isNot(isSameColorAs(paper)) : isSameColorAs(paper),
          reason: '$what on ${device.name}',
        );
      }
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Name'))
            .text
            .style!
            .fontWeight,
        onWindows ? FontWeight.w600 : FontWeight.w400,
      );
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the menu of the columns has all labels in a line', (
    tester,
  ) async {
    await show(tester, _list());
    await tester.tapAt(
      tester.getCenter(find.text('Hours')),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.textContaining('Hide')).left,
      tester.getRect(find.text('Billed').last).left,
    );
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
      style: const Fluent2Style(
        backgroundColor: WidgetStatePropertyAll(yellow),
        foregroundColor: WidgetStatePropertyAll(green),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
        minimumSize: WidgetStatePropertyAll(Size(0, 60)),
      ),
    );
    final name = tester.getRect(find.text('Task 1'));
    expect(name.left - areaOf(tester).left, 44 + 16);
    expect(stepOf(tester), 60);
    expect(tester.widget<Text>(find.text('Task 1')).style!.color, green);
    expect(
      await _pixel(tester, name.centerLeft - const Offset(4, 0)),
      isSameColorAs(yellow),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('without rows it says so in the middle', (tester) async {
    await show(tester, _list(count: 0));
    final words = tester.getCenter(find.text('No data')), area = areaOf(tester);
    expect(words.dx, moreOrLessEquals(area.center.dx, epsilon: 1));
    expect(words.dy, moreOrLessEquals(area.center.dy + 16, epsilon: 1));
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
