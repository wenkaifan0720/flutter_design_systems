import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/src/internal/phone_data.dart';
import 'package:ui_core/src/internal/phone_text.dart';

void main() {
  // The example numbers of every country, as libphonenumber writes them digit by
  // digit: see tool/PhoneExamples.java.
  final examples = [
    for (final line in File('test/data/phone_numbers.txt').readAsLinesSync())
      line.split(';'),
  ];

  // One can't see yet whether an 8 is what these dial at home or the number's
  // first digit. libphonenumber knows, as it is told.
  bool isOpen(String country, String digits) =>
      const ['BY', 'KZ', 'LT', 'RU'].contains(country) &&
          digits.startsWith('8') ||
      country == 'AR' && digits.startsWith('01115');

  test('every country has examples', () {
    // libphonenumber gives the numbers of these to Guadeloupe and Morocco.
    expect(
      phoneData.keys.toSet().difference({for (final e in examples) e[0]}),
      {'BL', 'EH', 'MF'},
    );
  });

  test('a number typed without its 0 is written as libphonenumber does', () {
    for (final [country, whole, formatted, steps, _] in examples) {
      final region = PhoneRegion.of(country)!;
      final code = region.callingCode;
      final digits = whole.substring(1 + code.length);
      final written = steps.split('|').skip(1 + code.length).toList();
      for (var i = 1; i <= digits.length; i++) {
        final typed = digits.substring(0, i);
        if (i < digits.length && isOpen(country, typed)) continue;
        expect(
          '+$code ${region.write(typed)}',
          written[i - 1].replaceFirst(RegExp('^\\+$code ?'), '+$code '),
          reason: '$country $typed',
        );
      }
      expect(
        RawPhoneNumber(whole).formatted.replaceFirst('+$code ', ''),
        written.last.replaceFirst(RegExp('^\\+$code ?'), ''),
      );
      expect(formatted.replaceAll(RegExp('[^0-9]'), ''), whole.substring(1));
    }
  });

  test('a number typed as at home is written as libphonenumber does, and read '
      'without its 0', () {
    for (final [country, whole, _, _, steps] in examples) {
      final region = PhoneRegion.of(country)!;
      final written = steps.split('|');
      final digits = written.last.replaceAll(RegExp('[^0-9]'), '');
      expect(
        RawPhoneNumber.tryParse(digits, country: country)?.number,
        whole,
        reason: '$country $digits',
      );
      if ('+${region.callingCode}$digits' == whole) continue;
      for (var i = 1; i <= digits.length; i++) {
        final typed = digits.substring(0, i);
        if (isOpen(country, typed)) continue;
        expect(region.write(typed), written[i - 1], reason: '$country $typed');
      }
    }
  });

  test('a number knows its country, and that it can be one', () {
    for (final [country, whole, _, _, _] in examples) {
      final number = RawPhoneNumber(whole);
      expect(number.country, country, reason: whole);
      expect(number.problem, isNull, reason: whole);
      expect(
        RawPhoneNumber('$whole${'0' * 12}').problem,
        RawPhoneProblem.tooLong,
        reason: whole,
      );
      expect(
        RawPhoneNumber(
          whole.substring(0, PhoneRegion.of(country)!.callingCode.length + 2),
        ).problem,
        RawPhoneProblem.tooShort,
        reason: whole,
      );
    }
  });

  test('what is wrong with a number', () {
    RawPhoneProblem? of(String number) => RawPhoneNumber(number).problem;
    expect(of('+442079460018'), isNull);
    expect(of('+44207946001'), RawPhoneProblem.tooShort);
    expect(of('+4420794600180'), RawPhoneProblem.tooLong);
    expect(of('+440079460018'), RawPhoneProblem.unknown);
    expect(of('+4'), RawPhoneProblem.tooShort);
    expect(of('+999123456'), RawPhoneProblem.unknown);
  });

  test('a number is found in a text', () {
    String? read(String text, [String? country = 'GB']) =>
        RawPhoneNumber.tryParse(text, country: country)?.number;
    const london = '+442079460018';
    for (final text in [
      'tel:+44-20-7946-0018',
      '+44 (0)20 7946 0018',
      '020 7946 0018',
      '(020) 7946.0018',
      '20 7946 0018',
      '0044 20 7946 0018',
      '44 20 7946 0018',
      'Tel. 020 7946 0018 ext. 12',
      '020 7946 0018 #12',
      'tel:+442079460018;ext=12',
      '\u{202A}+44 20 7946 0018\u{202C}',
      '＋４４ ２０ ７９４６ ００１８',
      '+٤٤ ٢٠ ٧٩٤٦ ٠٠١٨',
      '+۴۴ ۲۰ ۷۹۴۶ ۰۰۱۸',
    ]) {
      expect(read(text), london, reason: text);
    }
    expect(read('+44 20 7946 0018', null), london);
    expect(read('1 (212) 555-1234', 'US'), '+12125551234');
    expect(read('011 44 20 7946 0018', 'US'), london);
    expect(read('8 (912) 345-67-89', 'RU'), '+79123456789');
    expect(read('06 1234 5678', 'IT'), '+390612345678');
    expect(read('030/123456', 'DE'), '+4930123456');
    for (final text in ['', 'about ten', '+', '+999 1234']) {
      expect(read(text), isNull, reason: text);
    }
    expect(read('020 7946 0018', null), isNull);
  });

  test('two with the same digits are equal', () {
    expect(const RawPhoneNumber('+4420'), const RawPhoneNumber('+4420'));
    expect({
      const RawPhoneNumber('+4420'),
      const RawPhoneNumber('+4421'),
    }, hasLength(2));
    expect('${const RawPhoneNumber('+4420')}', '+4420');
  });
}
