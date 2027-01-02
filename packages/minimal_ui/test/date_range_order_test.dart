// A date range in its field stands in the order of the reader's language, as
// the single date does.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  final start = DateTime(2026, 9, 7);
  final end = DateTime(2026, 12, 18);

  Future<RawWidgetsLocalizations> pump(
    WidgetTester tester,
    Locale locale, {
    required DateTime today,
    DateTime? until,
  }) async {
    late RawWidgetsLocalizations words;
    await tester.pumpWidget(
      MinimalApp(
        locale: locale,
        supportedLocales: [locale],
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 380,
            child: Builder(
              builder: (context) {
                words = RawWidgetsLocalizations.of(context);
                return MinimalDateRangePicker(
                  value: RawDateRange(start, until ?? end),
                  onChanged: (_) {},
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                  currentDate: today,
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return words;
  }

  for (final (locale, text) in [
    (const Locale('en', 'US'), 'Sep 7 – Dec 18, 2026'),
    (const Locale('en', 'GB'), '7 Sept – 18 Dec 2026'),
  ]) {
    testWidgets('a year both days share is written once in $locale', (
      tester,
    ) async {
      await pump(tester, locale, today: DateTime(2027, 2));
      expect(find.text(text), findsOneWidget);
    });
  }

  testWidgets('in Chinese the year comes first', (tester) async {
    await pump(tester, const Locale('zh'), today: DateTime(2027, 2));
    expect(find.text('2026年9月7日 – 12月18日'), findsOneWidget);
  });

  for (final locale in const [Locale('ar'), Locale('es')]) {
    testWidgets('the range follows $locale', (tester) async {
      final words = await pump(tester, locale, today: DateTime(2027, 2));
      expect(
        find.text(
          '${words.formatShortMonthDay(start)} – ${words.formatMediumDate(end)}',
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('two years are both written', (tester) async {
    await pump(
      tester,
      const Locale('en', 'US'),
      today: DateTime(2026, 9),
      until: DateTime(2027, 1, 3),
    );
    expect(find.text('Sep 7, 2026 – Jan 3, 2027'), findsOneWidget);
  });
}
