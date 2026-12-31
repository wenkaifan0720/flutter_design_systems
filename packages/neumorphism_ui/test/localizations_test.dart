// The shipped words in another language: a picker's titles are ui_core's (RawPickerWords) and numbers are written in
// the reader's digits and separators through ui_core's formatDecimal and formatPercent, Arabic's in Arabic-Indic
// digits. English reads as it did.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core/ui_core.dart';

Future<NeumorphicLocalizations> _words(
  WidgetTester tester,
  Locale locale,
) async {
  late NeumorphicLocalizations words;
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        NeumorphicLocalizations.delegate,
        RawWidgetsLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      builder: (context, _) => Builder(
        builder: (context) {
          words = NeumorphicLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return words;
}

void main() {
  for (final lang in const ['ar', 'de', 'ja']) {
    testWidgets("$lang: a picker's titles are ui_core's words", (tester) async {
      final words = await _words(tester, Locale(lang));
      final shared = RawWidgetsLocalizations.forLocale(Locale(lang));
      expect(words.chooseDate, shared.datePickerHelpText);
      expect(words.chooseDates, shared.dateRangePickerHelpText);
      expect(words.startDate, shared.dateRangeStartLabel);
      expect(words.endDate, shared.dateRangeEndLabel);
      expect(words.chooseTime, shared.timePickerDialHelpText);
      expect(words.chooseDate, isNot('Choose a date'));
      expect(words.chooseTime, isNot('Choose a time'));
    });
  }

  for (final lang in const ['ar', 'de', 'ja']) {
    testWidgets("$lang: a carousel's steps are ui_core's page words", (
      tester,
    ) async {
      final words = await _words(tester, Locale(lang));
      final shared = RawWidgetsLocalizations.forLocale(Locale(lang));
      expect(words.previous, shared.previousPageTooltip);
      expect(words.next, shared.nextPageTooltip);
      expect(words.previous, isNot('Previous'));
      expect(words.next, isNot('Next'));
    });
  }

  testWidgets("ar: numbers are in the reader's digits", (tester) async {
    final words = await _words(tester, const Locale('ar'));
    final shared = RawWidgetsLocalizations.forLocale(const Locale('ar'));
    expect(words.formatNumber(1240.54), shared.formatDecimal(1240.5));
    expect(words.formatNumber(3), shared.formatDecimal(3));
    expect(
      words.formatNumber(2.5, maximumFractionDigits: 0),
      shared.formatDecimal(3, fractionDigits: 0),
    );
    expect(words.formatPercent(.4), shared.formatPercent(.4));
    expect(words.formatNumber(1240.54), isNot(contains(RegExp('[0-9]'))));
    expect(words.pageOf(3, 12), isNot(contains(RegExp('[0-9]'))));
  });

  testWidgets("de: numbers take the reader's separators", (tester) async {
    final words = await _words(tester, const Locale('de'));
    expect(words.formatNumber(1240.54), '1.240,5');
  });

  testWidgets(
    "de: the weekday heads, the months and an error are the reader's",
    (tester) async {
      final words = await _words(tester, const Locale('de'));
      expect(words.weekdaysShort, ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So']);
      expect(words.months, hasLength(12));
      expect(words.months[2], 'März');
      expect(words.error, 'Fehler');
      final english = await _words(tester, const Locale('en'));
      expect(english.weekdaysShort.first, 'Mo');
      expect(english.weekdaysShort[1], 'Tu');
      expect(english.error, 'Error');
    },
  );

  testWidgets('en: the words and numbers read as they did', (tester) async {
    final words = await _words(tester, const Locale('en'));
    expect(words.chooseDate, 'Choose a date');
    expect(words.chooseDates, 'Choose dates');
    expect(words.chooseTime, 'Choose a time');
    expect(words.previous, 'Previous');
    expect(words.next, 'Next');
    expect(words.formatNumber(1240.54), '1,240.5');
    expect(words.formatNumber(3.0), '3');
    expect(words.formatPercent(.4), '40%');
  });

  testWidgets(
    "without the package's delegate, dates and numbers are in the app's language",
    (tester) async {
      Future<NeumorphicLocalizations> read(
        Locale locale, {
        bool texts = true,
      }) async {
        late NeumorphicLocalizations words;
        await tester.pumpWidget(
          Localizations(
            key: UniqueKey(),
            locale: locale,
            delegates: texts
                ? RawWidgetsLocalizations.delegates
                : const [DefaultWidgetsLocalizations.delegate],
            child: Builder(
              builder: (context) {
                words = NeumorphicLocalizations.of(context);
                return const SizedBox();
              },
            ),
          ),
        );
        return words;
      }

      final day = DateTime(2026, 11, 6);
      final german = await read(const Locale('de'));
      expect(german.localeName, 'de');
      expect(german.formatFullDate(day), 'Freitag, 6. November 2026');
      expect(german.formatNumber(1234.5), '1.234,5');
      final british = await read(const Locale('en', 'GB'));
      expect(british.formatFullDate(day), 'Friday, 6 November 2026');
      // Without ui_core's delegate the texts are in English, and so are the dates.
      final none = await read(const Locale('de'), texts: false);
      expect(none.formatFullDate(day), 'Friday, November 6, 2026');
    },
  );
}
