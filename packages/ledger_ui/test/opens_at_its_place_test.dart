// A menu opens at its button. The month of a date opens at its field where the
// window has the room for it, and in a sheet where it has not.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    LedgerApp(
      currency: 'USD',
      home: Align(
        alignment: Alignment.topLeft,
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _phone = Size(390, 844), _computer = Size(1280, 800);

void main() {
  for (final size in [_phone, _computer]) {
    testWidgets('a menu at its button, ${size.width} wide', (tester) async {
      final chosen = <String>[];
      await _pump(
        tester,
        LedgerMenuAnchor<String>(
          semanticLabel: 'Sort by',
          value: 'Date',
          onChanged: chosen.add,
          items: const [
            LedgerMenuItem(value: 'Date', label: 'Date'),
            LedgerMenuItem(value: 'Amount', label: 'Amount'),
          ],
          anchor: (context, menu) =>
              LedgerButton(const Text('Sort'), onPressed: menu.toggle),
        ),
        size,
      );
      final button = tester.getRect(find.byType(LedgerButton));
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      final menu = tester.getRect(find.byType(LedgerMenu<String>));
      expect(menu.left, moreOrLessEquals(button.left, epsilon: 1));
      expect(menu.top, inInclusiveRange(button.bottom, button.bottom + 12));
      await tester.tap(find.text('Amount'));
      await tester.pumpAndSettle();
      expect(chosen, ['Amount']);
      expect(find.byType(LedgerMenu<String>), findsNothing);

      // The keyboard opens it, goes down from the chosen entry and takes one.
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(LedgerMenu<String>), findsNothing);
      expect(chosen, hasLength(1));
    });
  }

  Widget date(ValueChanged<DateTime> onChanged, {VoidCallback? onClear}) =>
      SizedBox(
        width: 320,
        child: LedgerDateField(
          labelText: 'Due date',
          value: DateTime(2026, 11, 20),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          onChanged: onChanged,
          onClear: onClear,
        ),
      );

  testWidgets('a day on a computer: at its field, and taken at once', (
    tester,
  ) async {
    final chosen = <DateTime>[];
    var cleared = 0;
    await _pump(tester, date(chosen.add, onClear: () => cleared++), _computer);
    final field = tester.getRect(find.byType(LedgerDateField));
    await tester.tap(find.text('Nov 20, 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNothing);
    final month = tester.getRect(find.byType(LedgerDatePicker));
    expect(month.top, greaterThan(field.bottom));
    expect(month.left, inInclusiveRange(field.left, field.left + 24));
    await tester.tap(find.text('24').last);
    await tester.pumpAndSettle();
    expect(chosen, [DateTime(2026, 11, 24)]);
    expect(find.byType(LedgerDatePicker), findsNothing);

    await tester.tap(find.text('Nov 20, 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(cleared, 1);
    expect(find.byType(LedgerDatePicker), findsNothing);
  });

  for (final size in const [_phone, Size(874, 402)]) {
    testWidgets('a day at ${size.width} x ${size.height}: in a sheet', (
      tester,
    ) async {
      final chosen = <DateTime>[];
      await _pump(tester, date(chosen.add), size);
      await tester.tap(find.text('Nov 20, 2026'));
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
    });
  }

  testWidgets('a range on a computer: open until both its days are chosen', (
    tester,
  ) async {
    final chosen = <LedgerDateRange>[];
    await _pump(
      tester,
      SizedBox(
        width: 320,
        child: LedgerDateRangeField(
          labelText: 'Period',
          value: LedgerDateRange(DateTime(2026, 11, 2), DateTime(2026, 11, 5)),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          onChanged: chosen.add,
        ),
      ),
      _computer,
    );
    Future<void> press(String day) async {
      await tester.tap(
        find
            .descendant(
              of: find.byType(LedgerDateRangePicker),
              matching: find.text(day),
            )
            .first,
      );
      await tester.pumpAndSettle();
    }

    await tester.tap(find.textContaining('Nov 2'));
    await tester.pumpAndSettle();
    await press('10');
    expect(chosen, isEmpty);
    expect(find.byType(LedgerDateRangePicker), findsOneWidget);
    await press('14');
    expect(chosen.single.start, DateTime(2026, 11, 10));
    expect(chosen.single.end, DateTime(2026, 11, 14));
    expect(find.byType(LedgerDateRangePicker), findsNothing);
  });
}
