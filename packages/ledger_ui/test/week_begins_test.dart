// The week in Ledger's calendar begins where it does in the reader's language, as in its range calendar: on Sunday in
// American English, on Monday in German.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  for (final (locale, heads) in const [
    (Locale('en', 'US'), ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA']),
    (Locale('de'), ['MO', 'DI', 'MI', 'DO', 'FR', 'SA', 'SO']),
  ]) {
    testWidgets('the week in $locale begins with ${heads.first}', (
      tester,
    ) async {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          locale: locale,
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          home: LedgerDatePicker(
            value: DateTime(2026, 11, 20),
            labelText: 'Starts',
            presentation: LedgerDatePickerPresentation.inline,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final lefts = [
        for (final head in heads) tester.getCenter(find.text(head)).dx,
      ];
      expect(lefts, orderedEquals([...lefts]..sort()));
      // 1 November 2026 is a Sunday.
      expect(
        tester.getCenter(find.text('1').first).dx,
        moreOrLessEquals(lefts[heads.first == 'SU' ? 0 : 6], epsilon: 1),
      );
    });
  }
}
