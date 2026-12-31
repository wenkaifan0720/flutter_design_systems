/// A test for the rows of a design system's data table ([testTableRows]): choosing them with a mouse, and Page Up and
/// Page Down.
///
/// ```dart
/// testTableRows(
///   app: (home) => PlannerApp(home: home),
///   table: (rows) => PlannerTable(rows: rows),
/// );
/// ```
library;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawDataTable;

/// Tests that a click with Shift selects all rows from the last one to this one, that a click with Control, or with
/// Command on a Mac, adds a row or takes it out, and that Page Down, Page Up, Home and End move the focus in a table that
/// is longer than its window, with the focused row in view.
///
/// [app] puts a home page in the design system's app. [table] builds a table of the rows whose rows can be selected. It
/// shows all of them on one page, and the text of a row in its first column.
void testTableRows({
  required Widget Function(Widget home) app,
  required Widget Function(List<String> rows) table,
}) {
  Future<void> show(WidgetTester tester, int rows, Size window) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        SingleChildScrollView(
          child: table([for (var i = 0; i < rows; i++) '${_first + i}']),
        ),
      ),
    );
    await _rest(tester);
  }

  testWidgets(
    'Shift, Control and Command with a click choose rows in a table',
    (tester) async {
      await show(tester, 8, const Size(1000, 900));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      Future<List<int>> click(int row, [LogicalKeyboardKey? held]) async {
        if (held != null) await tester.sendKeyDownEvent(held);
        await mouse.moveTo(tester.getCenter(find.text('${_first + row}')));
        await mouse.down(tester.getCenter(find.text('${_first + row}')));
        await mouse.up();
        if (held != null) await tester.sendKeyUpEvent(held);
        await _rest(tester);
        return _selected(tester);
      }

      const shift = LogicalKeyboardKey.shiftLeft;
      final add = defaultTargetPlatform == TargetPlatform.macOS
          ? LogicalKeyboardKey.metaLeft
          : LogicalKeyboardKey.controlLeft;
      expect(await click(1), [1]);
      expect(await click(3, add), [1, 3], reason: 'It did not add the row.');
      expect(await click(6, shift), [
        1,
        3,
        4,
        5,
        6,
      ], reason: 'Shift did not select the rows between.');
      expect(await click(4, add), [
        1,
        3,
        5,
        6,
      ], reason: 'It did not take the row out.');
      await mouse.removePointer();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('Page Down and Page Up move the focus in a long table', (
    tester,
  ) async {
    const window = Size(1000, 480);
    await show(tester, 40, window);
    int? focused() {
      final focus = FocusManager.instance.primaryFocus;
      // The page as a whole, at first.
      if (focus == null || focus is FocusScopeNode) return null;
      for (var i = 0; i < 40; i++) {
        final row = find.text('${_first + i}');
        if (focus.rect.contains(tester.getCenter(row))) return i;
      }
      return null;
    }

    Future<int> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await _rest(tester);
      final row = focused();
      expect(row, isNotNull, reason: 'No row has the focus.');
      final rect = tester.getRect(find.text('${_first + row!}'));
      expect(
        rect.top >= 0 && rect.bottom <= window.height,
        isTrue,
        reason: 'The row with the focus is out of sight.',
      );
      return row;
    }

    for (var i = 0; i < 24 && focused() == null; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _rest(tester);
    }
    expect(focused(), 0, reason: 'Tab did not reach the first row.');
    final page = await press(LogicalKeyboardKey.pageDown);
    expect(page, inInclusiveRange(2, 38), reason: 'Page Down moved one row.');
    expect(await press(LogicalKeyboardKey.pageDown), greaterThan(page + 1));
    expect(await press(LogicalKeyboardKey.end), 39);
    expect(await press(LogicalKeyboardKey.pageUp), inInclusiveRange(1, 37));
    expect(await press(LogicalKeyboardKey.home), 0);
  });
}

// The rows are numbers, which every design system shows as they are.
const int _first = 101;

List<int> _selected(WidgetTester tester) {
  final table = tester.widget<RawDataTable<dynamic>>(
    find.byWidgetPredicate((widget) => widget is RawDataTable),
  );
  final all = table.controller.pageRows;
  return [
    for (final (i, row) in all.indexed)
      if (table.controller.selectedRows.contains(row)) i,
  ];
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}
