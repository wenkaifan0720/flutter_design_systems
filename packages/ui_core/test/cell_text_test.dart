// What is typed into a cell or pasted from a spreadsheet, and what is read.
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/cell_text.dart';
import 'package:ui_core/ui_core.dart';

RawWidgetsLocalizations words(String language) =>
    RawWidgetsLocalizations.forLocale(Locale(language));

void main() {
  group('cells', () {
    test('a tab parts two, a line two rows', () {
      expect(readCells('a\tb\nc\td'), [
        ['a', 'b'],
        ['c', 'd'],
      ]);
    });

    test('Excel ends every row with a line, also the last', () {
      expect(readCells('a\tb\r\nc\td\r\n'), [
        ['a', 'b'],
        ['c', 'd'],
      ]);
      expect(readCells('a\r\n'), [
        ['a'],
      ]);
    });

    test('Google Sheets and Numbers end the last row with nothing', () {
      expect(readCells('a\n\nb'), [
        ['a'],
        [''],
        ['b'],
      ]);
      expect(readCells('a\rb'), [
        ['a'],
        ['b'],
      ]);
    });

    test('quotes round a cell with a line, a tab or a quote', () {
      expect(readCells('"two\nlines"\tb\r\n"a ""word"""\t"x\ty"\r\n'), [
        ['two\nlines', 'b'],
        ['a "word"', 'x\ty'],
      ]);
    });

    test('quotes that are only part of the text stay', () {
      expect(readCells('"Ten" Downing St\t5" pipe\n"open'), [
        ['"Ten" Downing St', '5" pipe'],
        ['"open'],
      ]);
    });

    test('empty cells at the start, in between and at the end', () {
      expect(readCells('\ta\t\t'), [
        ['', 'a', '', ''],
      ]);
      expect(readCells(''), [
        [''],
      ]);
    });
  });

  group('a date', () {
    final today = DateTime(2027);
    DateTime? read(String text, [String language = 'en']) =>
        readDate(text, words(language), today: today);

    test('in the order of the language', () {
      expect(read('3/4/2026'), DateTime(2026, 3, 4));
      expect(read('3.4.2026', 'de'), DateTime(2026, 4, 3));
      expect(read('04/03/26', 'fr'), DateTime(2026, 3, 4));
      expect(read('2026/3/4', 'ja'), DateTime(2026, 3, 4));
    });

    test('beginning with the year in every language', () {
      for (final language in ['en', 'de', 'ar']) {
        expect(read('2026-03-04', language), DateTime(2026, 3, 4));
      }
    });

    test('with the name of the month', () {
      expect(read('Mar 4, 2026'), DateTime(2026, 3, 4));
      expect(read('4 March 2026'), DateTime(2026, 3, 4));
      expect(read('4. März 2026', 'de'), DateTime(2026, 3, 4));
      expect(read('4 de marzo de 2026', 'es'), DateTime(2026, 3, 4));
    });

    test('a year of two digits is near today', () {
      expect(read('1/1/40'), DateTime(2040));
      expect(read('1/1/60'), DateTime(1960));
    });

    test("one that isn't there", () {
      for (final text in ['', 'soon', '31/31/2026', '2/30/2026', '5', '1/2']) {
        expect(read(text), isNull, reason: text);
      }
    });

    test('as the app writes it, in every language', () {
      final wrong = <String>[];
      for (final locale in RawWidgetsLocalizations.supportedLocales) {
        final own = RawWidgetsLocalizations.forLocale(locale);
        for (var month = 1; month <= 12; month++) {
          final date = DateTime(2026, month, 24);
          for (final text in [
            own.formatMediumDate(date),
            own.formatMediumDate(date).toUpperCase(),
          ]) {
            final read = readDate(text, own, today: today);
            if (read != date) wrong.add('$locale $text: $read');
          }
        }
      }
      expect(wrong, isEmpty);
    });
  });

  group('a number', () {
    test('in the language of the app', () {
      expect(readNumber('1,234.50', words('en')), 1234.5);
      expect(readNumber('1.234,50', words('de')), 1234.5);
      expect(readNumber('1.234,50', words('en')), isNull);
      expect(readNumber(' -7 ', words('en')), -7);
      expect(readNumber('(7.5)', words('en')), -7.5);
      expect(readNumber('(-7)', words('en')), isNull);
      expect(readNumber('seven', words('en')), isNull);
    });

    test('a whole one is an int', () {
      expect(readNumber('7.0', words('en')), isA<int>());
      expect(readNumber('7.5', words('en')), isA<double>());
    }, skip: identical(0, 0.0));

    test('to be typed over, with all that it has', () {
      expect(writeNumberPlain(1234.5678, words('en')), '1234.5678');
      expect(writeNumberPlain(-1234.5, words('de')), '-1234,5');
      expect(writeNumberPlain(.1 + .2, words('en')), '0.3');
      expect(writeNumberPlain(12, words('en')), '12');
    });
  });

  group('an amount', () {
    test('with the sign, the code or neither', () {
      for (final text in [
        '1,234.50',
        '€1,234.50',
        '1234.5 EUR',
        ' €1234.50 ',
      ]) {
        expect(
          readMoney(text, 'EUR', words('en')),
          const RawMoney(123450, 'EUR'),
          reason: text,
        );
      }
      expect(
        readMoney('1.234,50 €', 'EUR', words('de')),
        const RawMoney(123450, 'EUR'),
      );
    });

    test('below zero, without decimals and with three', () {
      expect(readMoney('-5', 'EUR', words('en')), const RawMoney(-500, 'EUR'));
      expect(
        readMoney('1,200', 'JPY', words('en')),
        const RawMoney(1200, 'JPY'),
      );
      expect(readMoney('1.5', 'KWD', words('en')), const RawMoney(1500, 'KWD'));
    });

    test('in another currency, or none at all', () {
      expect(readMoney(r'$5', 'EUR', words('en')), isNull);
      expect(readMoney('five', 'EUR', words('en')), isNull);
      expect(readMoney('', 'EUR', words('en')), isNull);
    });

    test('to be typed over, without the sign', () {
      const amount = RawMoney(-123450, 'EUR');
      expect(writeMoneyPlain(amount, words('en')), '-1234.50');
      expect(writeMoneyPlain(const RawMoney(5, 'EUR'), words('de')), '0,05');
      expect(writeMoneyPlain(const RawMoney(1200, 'JPY'), words('en')), '1200');
      expect(
        readMoney(writeMoneyPlain(amount, words('de')), 'EUR', words('de')),
        amount,
      );
    });
  });

  test('yes and no', () {
    bool? read(String text) => readYesNo(text, yes: 'Ja', no: 'Nein');
    expect([read('TRUE'), read('ja'), read('1')], [true, true, true]);
    expect([read('false'), read('NEIN'), read('0')], [false, false, false]);
    expect([read('x'), read('')], [null, null]);
  });
}
