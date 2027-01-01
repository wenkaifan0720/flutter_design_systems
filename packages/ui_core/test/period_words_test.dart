import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/period_texts.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  RawPeriodWords words(String language) =>
      RawPeriodWords.forLocale(switch (language.split('_')) {
        [final code, final country] => Locale(code, country),
        _ => Locale(language),
      });
  final monday = DateTime(2026, 12, 28);

  test('a quarter, and a week with the year it is counted in', () {
    expect(words('en').quarterLabel(monday), 'Q4');
    expect(words('en').quarterYearLabel(monday), 'Q4 2026');
    expect(words('fr').quarterYearLabel(monday), 'T4 2026');
    expect(words('ja').quarterYearLabel(monday), '2026/Q4');
    expect(words('zh').quarterYearLabel(monday), '2026年4季度');
    expect(words('fa').quarterYearLabel(monday), 'سه‌ماههٔ چهارم ۲۰۲۶');
    // A week begins on Monday in German, and on Sunday in American English.
    expect(words('de').weekYearLabel(monday), 'Woche 53 des Jahres 2026');
    expect(words('en').weekYearLabel(monday), 'Week 1 of 2027');
    expect(
      words('en').weekYearLabel(monday, firstWeekday: DateTime.monday),
      'Week 53 of 2026',
    );
    expect(words('sv').weekYearLabel(monday), 'Vecka 53, 2026');
  });

  test('a date in a field, and the week, month, quarter or year it is in', () {
    final date = DateTime(2026, 11, 18);
    String label(
      String language,
      RawCalendarUnit unit, [
      bool numbers = false,
    ]) => words(language).dateLabel(date, unit: unit, numbersWeeks: numbers);
    expect(words('en').dateLabel(date), 'Nov 18, 2026');
    // From Sunday in American English, from Monday in German or where it is said.
    expect(label('en', RawCalendarUnit.week), 'Nov 15 – Nov 21, 2026');
    expect(label('de', RawCalendarUnit.week), '16. Nov. – 22. Nov. 2026');
    expect(
      words('en').dateLabel(
        date,
        unit: RawCalendarUnit.week,
        firstWeekday: DateTime.monday,
        numbersWeeks: true,
      ),
      'Week 47 of 2026',
    );
    expect(label('en', RawCalendarUnit.month), 'November 2026');
    expect(label('ja', RawCalendarUnit.month), '2026年11月');
    expect(label('en', RawCalendarUnit.quarter), 'Q4 2026');
    expect(label('en', RawCalendarUnit.year), '2026');
  });

  test('a range in a field writes the year that both share once', () {
    String label(
      String language,
      String start,
      String? end,
      RawCalendarUnit unit,
    ) => words(language).rangeLabel(
      RawDateRange(
        DateTime.parse(start),
        end == null ? null : DateTime.parse(end),
      ),
      unit: unit,
    );
    const day = RawCalendarUnit.day, month = RawCalendarUnit.month;
    String weeks(String start, String end) => words('en').rangeLabel(
      RawDateRange(DateTime.parse(start), DateTime.parse(end)),
      unit: RawCalendarUnit.week,
      firstWeekday: DateTime.monday,
      numbersWeeks: true,
    );
    expect(
      weeks('2026-11-09', '2026-11-22'),
      'Week 46 of 2026 – Week 47 of 2026',
    );
    expect(weeks('2026-11-16', '2026-11-22'), 'Week 47 of 2026');
    expect(
      label('en', '2026-11-16', '2026-11-22', day),
      'Nov 16 – Nov 22, 2026',
    );
    expect(
      label('en', '2026-12-28', '2027-01-03', day),
      'Dec 28, 2026 – Jan 3, 2027',
    );
    expect(
      label('en', '2026-10-01', '2026-11-30', month),
      'October – November 2026',
    );
    expect(label('ja', '2026-10-01', '2026-11-30', month), '2026年10月 – 11月');
    // One month, also while the range has no end yet.
    expect(label('en', '2026-11-01', '2026-11-30', month), 'November 2026');
    expect(label('en', '2026-11-01', null, month), 'November 2026');
    expect(
      label('en', '2026-01-01', '2026-06-30', RawCalendarUnit.quarter),
      'Q1 – Q2 2026',
    );
  });

  group('each language has every name:', () {
    final names = {
      for (final name in rawPeriodTexts['en']!.keys)
        name.startsWith('quarter.') ? name : name.split('.').first,
    };
    for (final MapEntry(key: language, value: texts)
        in rawPeriodTexts.entries) {
      test(language, () {
        expect({
          for (final name in texts.keys)
            name.startsWith('quarter.') ? name : name.split('.').first,
        }, names);
        final own = words(language);
        expect({
          for (var month = 1; month <= 12; month++)
            own.quarterLabel(DateTime(2026, month)),
        }, hasLength(4));
        for (final text in [
          own.quarterYearLabel(monday),
          own.weekYearLabel(monday),
        ]) {
          expect(text, isNot(contains('{')));
        }
      });
    }
    test('and there are as many as of the others', () {
      expect(
        rawPeriodTexts.keys.toSet(),
        RawWidgetsLocalizations.supportedLocales.map((l) => '$l').toSet(),
      );
    });
  });
}
