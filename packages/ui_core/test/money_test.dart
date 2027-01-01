import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
// The languages that have texts have a way to write money.
import 'package:ui_core/src/internal/localizations_data.dart';
import 'package:ui_core/src/internal/money_data.dart';

void main() {
  test('an amount is equal by its cents and its currency', () {
    final read = RawMoney(int.parse('8500'), 'EUR');
    expect(const RawMoney(8500, 'EUR'), read);
    expect(const RawMoney(8500, 'EUR').hashCode, read.hashCode);
    expect(const RawMoney(8500, 'EUR'), isNot(const RawMoney(8501, 'EUR')));
    expect(const RawMoney(8500, 'EUR'), isNot(const RawMoney(8500, 'GBP')));
  });

  test('it goes through JSON', () {
    const owed = RawMoney(-8550, 'KWD');
    final json = jsonDecode(jsonEncode(owed)) as Map<String, Object?>;
    expect(json, {'minorUnits': -8550, 'currency': 'KWD'});
    expect(RawMoney.fromJson(json), owed);
  });

  test('the decimals are those of ISO 4217, not those that are shown', () {
    final digits = {
      for (final code in ['EUR', 'JPY', 'KWD', 'CLF', 'HUF', 'IQD', 'XYZ'])
        code: RawMoney(0, code).fractionDigits,
    };
    expect(digits, {
      'EUR': 2,
      'JPY': 0,
      'KWD': 3,
      'CLF': 4,
      'HUF': 2,
      'IQD': 3,
      'XYZ': 2,
    });
  });

  test('each language has its way of writing it', () {
    expect(moneyFormats.keys, rawLocaleData.keys);
  });

  group('formatMoney', () {
    String write(String language, int minorUnits, String currency) {
      final [code, ...region] = language.split('_');
      return RawWidgetsLocalizations.forLocale(Locale(code, region.firstOrNull))
          .formatMoney(RawMoney(minorUnits, currency))
          .replaceAll('\u{A0}', ' ');
    }

    test('puts the sign where the language has it', () {
      expect(write('en', 123450, 'EUR'), '€1,234.50');
      expect(write('de', 123450, 'EUR'), '1.234,50 €');
      expect(write('nl', 123450, 'EUR'), '€ 1.234,50');
      expect(write('ja', 8500, 'JPY'), '￥8,500');
      expect(write('en_IN', 10000000, 'INR'), '₹1,00,000.00');
      expect(write('en', 123450, 'USD'), r'$1,234.50');
      expect(write('fr', 8500, 'USD'), r'85,00 $US');
    });

    test('keeps letters apart from the number', () {
      expect(write('en', 8500, 'CHF'), 'CHF 85.00');
      expect(write('en', 8500, 'XYZ'), 'XYZ 85.00');
      expect(write('bn', 8500, 'CHF'), '৮৫.০০ CHF');
      expect(write('id', 8500000, 'IDR'), 'Rp 85.000');
    });

    test('writes what is owed', () {
      expect(write('en', -8500, 'EUR'), '-€85.00');
      expect(write('nl', -8500, 'EUR'), '€ -85,00');
      expect(write('de', -5, 'EUR'), '-0,05 €');
      expect(write('en', 0, 'EUR'), '€0.00');
    });

    test(
      'leaves out the decimals that people leave out, unless they count',
      () {
        expect(write('de', 8500, 'HUF'), '85 HUF');
        expect(write('de', 8550, 'HUF'), '85,50 HUF');
        expect(write('en', 8500000, 'IQD'), 'IQD 8,500');
        expect(write('en', 8500, 'KWD'), 'KWD 8.500');
      },
    );

    test('writes the digits of the language, and its marks for the order', () {
      expect(write('ar', 8500, 'EUR'), '\u{200F}٨٥٫٠٠ €');
      expect(write('fa', 8500, 'EUR'), startsWith('\u{200E}€'));
      expect(write('fa', 8500, 'EUR'), contains('۸۵٫۰۰'));
      expect(write('he', 8500, 'ILS'), contains('85.00'));
    });

    test('loses nothing of a large amount', () {
      expect(write('en', 9007199254740991, 'EUR'), '€90,071,992,547,409.91');
    });

    testWidgets('is that of the app', (t) async {
      late String text;
      await t.pumpWidget(
        Localizations(
          locale: const Locale('sv'),
          delegates: RawWidgetsLocalizations.delegates,
          child: Builder(
            builder: (context) {
              text = RawWidgetsLocalizations.of(context)
                  .formatMoney(const RawMoney(8500, 'SEK'));
              return const SizedBox();
            },
          ),
        ),
      );
      expect(text, '85,00\u{A0}kr');
    });
  });
}
