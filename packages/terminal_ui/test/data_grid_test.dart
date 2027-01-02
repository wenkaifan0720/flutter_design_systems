import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/src/terminal/primitives/box.dart';
import 'package:terminal_ui/src/terminal/primitives/menu.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/data_grid.dart';

void main() {
  testDataGrid(
    app: (home) => TermApp(home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) => TermDataGrid(
      controller: controller,
      semanticLabel: 'Work',
      layout: layout,
      onLayoutChanged: onLayoutChanged,
      onRowsChanged: onRowsChanged,
    ),
    // The bar in a cell.
    waiting: find.byType(FractionallySizedBox),
    rowsAreLines: true,
  );

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<_Work> work, {
    double width = 632,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
    TermStyle? style,
    Widget? Function(BuildContext, RawDataGridCell<_Work>)? cellBuilder,
  }) async {
    addTearDown(work.dispose);
    await tester.pumpWidget(
      TermApp(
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
                  child: TermDataGrid(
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
      tester.getRect(find.byType(TermDataGrid<_Work>));

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets(
      'a row is a line, and names begin in whole cells, at $scale text',
      (tester) async {
        await show(tester, _list(), scale: scale);
        final grid = tester.element(find.byType(TermDataGrid<_Work>)).termGrid;
        final first = tester.getRect(find.text('Task 1'));
        expect(
          tester.getRect(find.text('Task 2')).top - first.top,
          moreOrLessEquals(grid.lineHeight, epsilon: .1),
        );
        final cells = (first.left - areaOf(tester).left) / grid.cellWidth;
        expect(cells, moreOrLessEquals(cells.roundToDouble(), epsilon: .05));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets(
    'a cell with the focus is the cursor, whose words are dark on it',
    (tester) async {
      await show(tester, _list());
      Finder cursor(String text) => find.ancestor(
        of: find.text(text),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint && widget.painter is TermCursorPainter,
        ),
      );
      await tester.tap(find.text('Task 1'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(cursor('Task 1'), findsNothing);
      expect(cursor('Task 2'), findsOneWidget);
      Color? ink(String text) =>
          tester.widget<Text>(find.text(text)).style!.color;
      expect(ink('Task 2'), isNot(ink('Task 1')));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('the cursor on a checkbox adds no brackets to those of the box', (
    tester,
  ) async {
    await show(tester, _list());
    await tester.tap(find.text('Task 0'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    final painter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<TermCursorPainter>()
        .single;
    expect(painter.brackets, TermBrackets.none);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'its own words are in lower case, and those of the app as they are',
    (tester) async {
      await show(tester, _list(withBoxes: false));
      await tester.tap(find.text('Hours'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('hide “Hours”'), findsOneWidget);
      expect(find.text('show all'), findsOneWidget);
      final row = find.ancestor(
        of: find.text('Billed').last,
        matching: find.byType(TermMenuRow),
      );
      expect(row, findsOneWidget);
      expect(
        tester.getSize(row).width,
        lessThan(300),
        reason: 'The menu is as wide as its words.',
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('its style has the colours and the space in a cell', (
    tester,
  ) async {
    const green = Color(0xFF24A148);
    await show(
      tester,
      _list(withBoxes: false),
      style: const TermStyle(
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
