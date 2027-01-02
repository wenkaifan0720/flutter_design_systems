import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/underline.dart';
import 'package:civic_ui/src/civic/parts/glyph_slot.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/data_grid.dart';

void main() {
  testDataGrid(
    app: (home) => CivicApp(home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) => CivicDataGrid(
      controller: controller,
      semanticLabel: 'Work',
      layout: layout,
      onLayoutChanged: onLayoutChanged,
      onRowsChanged: onRowsChanged,
    ),
    waiting: find.byType(CivicSkeletonBlock),
    totalsRule: 2,
  );

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    double width = 632,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    CivicStyle? style,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) async {
    addTearDown(work.dispose);
    await tester.pumpWidget(
      CivicApp(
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
                  child: CivicDataGrid(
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
      tester.getRect(find.byType(CivicDataGrid<_Work>));

  CivicThemeData themeOf(WidgetTester tester) =>
      CivicTheme.of(tester.element(find.byType(CivicDataGrid<_Work>)));

  testWidgets('a heading is over rows of 48, and a heavy rule under it', (
    tester,
  ) async {
    await show(tester, _list());
    final first = tester.getRect(find.text('Task 1'));
    expect(tester.getRect(find.text('Task 2')).center.dy - first.center.dy, 48);
    final rule =
        _groundOf(tester, find.text('Hours')).border! as BorderDirectional;
    expect(rule.bottom.width, 2);
    expect(rule.bottom.color, themeOf(tester).border);
    final line =
        _groundOf(tester, find.text('Task 1')).border! as BorderDirectional;
    expect(line.bottom.width, 1);
    final total = _groundOf(tester, find.text('Total')).boxShadow!.single;
    expect(
      (total.color, total.offset),
      (rule.bottom.color, const Offset(0, -2)),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a heading that sorts is a link, any other is plain text', (
    tester,
  ) async {
    await show(tester, _list()..sortBy('hours'));
    Finder linkOf(String heading) => find.ancestor(
      of: find.text(heading),
      matching: find.byType(CivicUnderlined),
    );
    expect(linkOf('Name'), findsOneWidget);
    expect(linkOf('Hours'), findsOneWidget);
    expect(linkOf('Billed'), findsNothing);
    final arrow = tester.getRect(
      find
          .descendant(
            of: find.byType(CivicDataGrid<_Work>),
            matching: find.byType(CivicGlyph),
          )
          .first,
    );
    expect(arrow.left, greaterThan(tester.getRect(find.text('Hours')).right));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final direction in TextDirection.values) {
    testWidgets(
      'each check box is under its heading, ${direction.name}',
      (tester) async {
        await show(tester, _list(), direction: direction);
        final isLeft = direction == TextDirection.ltr;
        final heading = tester.getRect(find.text('Billed'));
        final box = tester.getRect(find.byType(CivicCheckbox).at(2));
        // A finger has room round the box.
        final edge = isLeft
            ? box.left - heading.left
            : heading.right - box.right;
        expect(edge, moreOrLessEquals(0, epsilon: 1.5));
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

  testWidgets('one cell with the focus has the yellow plate alone, several '
      'have a frame', (tester) async {
    final work = _list();
    await show(tester, work);
    final theme = themeOf(tester);
    int frames() => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(CivicDataGrid<_Work>),
            matching: find.byType(DecoratedBox),
          ),
        )
        .where(
          (box) => switch (box.decoration) {
            BoxDecoration(border: Border(:final top)) =>
              top.color == theme.action,
            _ => false,
          },
        )
        .length;
    await tester.tap(find.text('Task 1'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final plate = _groundOf(tester, find.text('Task 2'));
    expect(plate.color, theme.focus);
    expect((plate.border! as BorderDirectional).bottom.color, theme.focusBar);
    expect(
      tester.widget<Text>(find.text('Task 2')).style!.color,
      theme.onFocus,
    );
    expect(frames(), 0);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pumpAndSettle();
    expect(work.range.value!.lastRow - work.range.value!.firstRow, 1);
    expect(frames(), 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('"Try again" stands on the line of the words before it', (
    tester,
  ) async {
    final work = RawDataGridController<_Work>.lazy(
      rowKey: (work) => work.name,
      load: (_) async => throw Exception('offline'),
      columns: [
        RawDataGridColumn.text(
          id: 'name',
          label: 'Name',
          width: 700,
          valueOf: (work) => work.name,
        ),
      ],
    );
    await show(tester, work, width: 760);
    Rect lineOf(Finder text, int length) {
      final words = tester.renderObject<RenderParagraph>(text);
      return words
          .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: length),
          )
          .first
          .toRect()
          .shift(words.localToGlobal(Offset.zero));
    }

    final words = lineOf(
      find.text("Couldn't load results", findRichText: true).first,
      21,
    );
    final link = lineOf(find.text('Try again', findRichText: true).first, 3);
    expect(link.bottom, moreOrLessEquals(words.bottom, epsilon: 1));
    expect(link.left, greaterThan(words.right));
  });

  testWidgets('without rows it says so on white, as wide as the headings', (
    tester,
  ) async {
    await show(tester, _list(count: 0));
    final white = find.ancestor(
      of: find.text('No rows'),
      matching: find.byWidgetPredicate(
        (box) =>
            box is DecoratedBox &&
            box.decoration is BoxDecoration &&
            (box.decoration as BoxDecoration).color ==
                themeOf(tester).background,
      ),
    );
    final area = areaOf(tester), row = tester.getRect(white.first);
    expect((row.left, row.right), (area.left, area.right));
  });

  testWidgets('a phone has smaller text', (tester) async {
    await show(tester, _list());
    double size() => tester.widget<Text>(find.text('Task 1')).style!.fontSize!;
    final wide = size();
    tester.view
      ..physicalSize = const Size(390, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(tester, _list(), width: 390);
    expect(size(), lessThan(wide));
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
      style: const CivicStyle(
        backgroundColor: WidgetStatePropertyAll(yellow),
        foregroundColor: WidgetStatePropertyAll(green),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
      ),
    );
    final name = find.text('Task 1');
    expect(
      tester.getRect(name).left - areaOf(tester).left,
      moreOrLessEquals(20, epsilon: 1),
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
