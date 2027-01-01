import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/src/internal/money_data.dart';
import 'package:ui_core/src/internal/phone_data.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  test('every language names every country and currency', () async {
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      final country = await const RawCountryNamesDelegate().load(locale);
      final currency = await const RawCurrencyNamesDelegate().load(locale);
      expect(country.names.keys.toSet(), phoneData.keys.toSet());
      expect(currency.names.keys.toSet(), moneyCurrencies);
      expect([
        ...country.names.values,
        ...currency.names.values,
      ], everyElement(isNotEmpty));
    }
  });

  test('a list is in the alphabetical order of its language', () async {
    Future<List<String>> first(String language) async => [
      ...(await const RawCountryNamesDelegate().load(Locale(language)))
          .names
          .values
          .take(3),
    ];
    expect(await first('de'), ['Afghanistan', 'Ägypten', 'Ålandinseln']);
    expect(
      (await const RawCountryNamesDelegate().load(const Locale('sv')))
          .names
          .values
          .last,
      'Östtimor',
    );
  });

  testWidgets('the app says which language, and English stands in', (t) async {
    late String country, currency;
    Future<void> show(Locale locale, {required bool named}) => t.pumpWidget(
      Localizations(
        locale: locale,
        delegates: [
          ...RawWidgetsLocalizations.delegates,
          if (named) ...const [
            RawCountryNamesDelegate(),
            RawCurrencyNamesDelegate(),
          ],
        ],
        child: Builder(
          builder: (context) {
            country = RawCountryNames.of(context).names['DE']!;
            currency = RawCurrencyNames.of(context).names['GBP']!;
            return const SizedBox();
          },
        ),
      ),
    );
    await show(const Locale('fr'), named: true);
    expect((country, currency), ('Allemagne', 'livre sterling'));
    await show(const Locale('fr'), named: false);
    await t.pumpAndSettle();
    expect((country, currency), ('Germany', 'British Pound'));
    await t.pumpWidget(const SizedBox());
    await show(const Locale('zh', 'HK'), named: true);
    expect(country, '德國');
  });
}
