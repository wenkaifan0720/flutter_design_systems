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
