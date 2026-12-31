// The ring of the keyboard's focus goes round a whole day, a whole menu of a bar and a row of a split button's menu.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'support/host.dart';

final _ring = find.byWidgetPredicate((w) => w is CarbonFocusBorder && w.shown);

void _hasRoom(WidgetTester tester) {
  final ring = tester.getRect(_ring);
  final words = tester.getRect(
    find.descendant(of: _ring, matching: find.byType(Text)),
  );
  expect(words.left - ring.left, greaterThanOrEqualTo(4));
  expect(ring.right - words.right, greaterThanOrEqualTo(4));
  expect(words.top - ring.top, greaterThanOrEqualTo(4));
  expect(ring.bottom - words.bottom, greaterThanOrEqualTo(4));
}

void main() {
  // The test's own font is as wide as a day.
  setUpAll(() => loadFontManifest(package: 'carbon_ui'));

  testWidgets('a day of a calendar', (tester) async {
    await pumpCarbon(
      tester,
      CarbonCalendar(
        selectedDate: DateTime(2026, 11, 12),
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 11, 30),
        onDateChanged: (_) {},
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    // The chosen day, then one that isn't.
    _hasRoom(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    _hasRoom(tester);
  });

  testWidgets('a row of the menu of a split button', (tester) async {
    await pumpCarbon(
      tester,
      CarbonSplitButton(
        label: const Text('Save'),
        onPressed: () {},
        actions: [CarbonSplitAction(label: 'Save a copy', onPressed: () {})],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: _ring, matching: find.text('Save a copy')),
      findsOneWidget,
    );
  });

  testWidgets('a menu of a bar', (tester) async {
    await pumpCarbon(
      tester,
      CarbonMenuBar(
        menus: [
          CarbonMenuBarMenu(
            label: 'Edit',
            items: [CarbonMenuItem(label: 'Undo', onPressed: () {})],
          ),
        ],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    _hasRoom(tester);
  });
}
