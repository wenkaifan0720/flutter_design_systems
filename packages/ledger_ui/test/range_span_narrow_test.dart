// The two dates over a range's calendar are never cut: on a narrow phone days go
// without their weekday, and the name of a week or a month goes on in a second
// line.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  setUpAll(() => loadFontManifest(package: 'ledger_ui'));

  for (final (width, end, shown) in [
    (320.0, DateTime(2027, 1, 23), ['Jan 3', 'Jan 23']),
    (320.0, null, ['Jan 3']),
    (390.0, DateTime(2027, 1, 23), ['Sun, Jan 3', 'Sat, Jan 23']),
  ]) {
    testWidgets('${shown.join(' and ')} on a phone ${width.round()} wide', (
      tester,
    ) async {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          home: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LedgerDateRangePicker(
              firstDate: DateTime(2026),
              lastDate: DateTime(2027, 12, 31),
              currentDate: DateTime(2027, 1, 15),
              value: LedgerDateRange(DateTime(2027, 1, 3), end),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final date in shown) {
        final text = tester.renderObject<RenderParagraph>(find.text(date));
        expect(text.didExceedMaxLines, isFalse, reason: date);
      }
    });
  }

  for (final (locale, unit, year) in const [
    (Locale('en'), RawCalendarUnit.month, '2027'),
    (Locale('de'), RawCalendarUnit.week, '2027'),
  ]) {
    testWidgets('a ${unit.name} in ${locale.languageCode} shows its year', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          locale: locale,
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          home: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LedgerDateRangePicker(
              calendarUnit: unit,
              firstDate: DateTime(2026),
              lastDate: DateTime(2027, 12, 31),
              currentDate: DateTime(2027, 1, 15),
              value: LedgerDateRange(
                DateTime(2026, 9, 6),
                DateTime(2027, 9, 24),
              ),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final last = tester.renderObject<RenderParagraph>(
        find.textContaining(year).first,
      );
      expect(last.didExceedMaxLines, isFalse);
      // No word is broken: the year stands whole in the last line.
      final text = last.text.toPlainText();
      final at = text.indexOf(year);
      expect(
        last.getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + year.length),
        ),
        hasLength(1),
      );
    });
  }
}
