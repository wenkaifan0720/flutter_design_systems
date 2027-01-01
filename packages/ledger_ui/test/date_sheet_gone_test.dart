// The sheets of the date pickers let go of the day they hold also when the app
// under them is taken away: the leaks this directory's tests are watched for say
// so.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  final day = DateTime(2026, 6, 18, 9, 30);
  for (final (name, press, part) in <(String, Finder, Widget)>[
    (
      'the day',
      find.textContaining('18'),
      LedgerDatePicker(
        value: day,
        mode: LedgerDatePickerMode.date,
        onChanged: (_) {},
      ),
    ),
    (
      'the time',
      find.textContaining('30'),
      LedgerDatePicker(
        value: day,
        mode: LedgerDatePickerMode.time,
        onChanged: (_) {},
      ),
    ),
    (
      'the date field',
      find.textContaining('18'),
      LedgerDateField(
        value: day,
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onChanged: (_) {},
      ),
    ),
    (
      'the date range field',
      find.textContaining('18'),
      LedgerDateRangeField(
        value: LedgerDateRange(day, DateTime(2026, 6, 20)),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onChanged: (_) {},
      ),
    ),
  ]) {
    testWidgets('the sheet of $name goes with the app', (tester) async {
      // A phone's window: in a larger one a field has no sheet.
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          home: Center(child: SizedBox(width: 320, child: part)),
        ),
      );
      await tester.tap(press.first);
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }
}
