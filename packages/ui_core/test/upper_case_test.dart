// upperCaseFor: capitals right for the language, else as toUpperCase.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  test('everything but Turkish, Azerbaijani and Greek as toUpperCase', () {
    for (final locale in const [
      null,
      Locale('en'),
      Locale('de'),
      Locale('fr'),
    ]) {
      for (final words in const [
        'Save',
        'Book now',
        'straße',
        'bilgi',
        'çağ',
      ]) {
        expect(
          upperCaseFor(words, locale),
          words.toUpperCase(),
          reason: '$words, $locale',
        );
      }
    }
    // Scripts without case, and what is not a letter, as they are.
    for (final words in const ['احجز', 'बुक करें', '预订', '예약', '3 × 4', '👍']) {
      expect(upperCaseFor(words, const Locale('tr')), words);
      expect(upperCaseFor(words, const Locale('el')), words);
    }
  });

  test('Turkish and Azerbaijani: i takes its dot in capitals, ı has none', () {
    for (final code in const ['tr', 'az']) {
      final locale = Locale(code);
      expect(upperCaseFor('bilgi', locale), 'BİLGİ');
      expect(upperCaseFor('ılık', locale), 'ILIK');
      expect(upperCaseFor('İstanbul', locale), 'İSTANBUL');
      expect(upperCaseFor('Kaydet', locale), 'KAYDET');
      expect(upperCaseFor('işıq 👍', locale), 'İŞIQ 👍');
    }
    expect(upperCaseFor('Yadda saxla', const Locale('az')), 'YADDA SAXLA');
    expect(
      upperCaseFor('Ayarlar', const Locale('tr', 'TR')),
      'AYARLAR',
      reason: 'a region does not change the language',
    );
  });

  test('Greek drops accents and breathings, keeps a diaeresis', () {
    const el = Locale('el');
    expect(upperCaseFor('Κράτηση', el), 'ΚΡΑΤΗΣΗ');
    expect(upperCaseFor('Ώρα', el), 'ΩΡΑ');
    expect(upperCaseFor('λόγος', el), 'ΛΟΓΟΣ');
    expect(upperCaseFor('ευφυΐα', el), 'ΕΥΦΥΪΑ');
    expect(upperCaseFor('Ϊ ϋ', el), 'Ϊ Ϋ');
    // An accent that kept two vowels apart becomes a diaeresis.
    expect(upperCaseFor('Μάιος', el), 'ΜΑΪΟΣ');
    expect(upperCaseFor('ρολόι', el), 'ΡΟΛΟΪ');
    expect(upperCaseFor('νεράιδα', el), 'ΝΕΡΑΪΔΑ');
    // ...but not one on the second vowel: a diphthong stays one.
    expect(upperCaseFor('παιδί', el), 'ΠΑΙΔΙ');
    expect(upperCaseFor('ναύτης', el), 'ΝΑΥΤΗΣ');
    // ή alone, "or", keeps its accent; in a word it drops it.
    expect(upperCaseFor('αυτή ή εκείνη', el), 'ΑΥΤΗ Ή ΕΚΕΙΝΗ');
    expect(upperCaseFor('ή', el), 'Ή');
    // Polytonic letters, an iota below, and marks set after the letter.
    expect(upperCaseFor('ᾠδή', el), 'ΩΙΔΗ');
    expect(upperCaseFor('ἄνθρωπος', el), 'ΑΝΘΡΩΠΟΣ');
    expect(upperCaseFor('Κράτηση', el), 'ΚΡΑΤΗΣΗ');
    expect(upperCaseFor('ευφυϊα', el), 'ΕΥΦΥΪΑ');
  });

  test('Greek words take Greek capitals in any language', () {
    for (final locale in const [null, Locale('en'), Locale('tr')]) {
      expect(upperCaseFor('Κράτηση', locale), 'ΚΡΑΤΗΣΗ', reason: '$locale');
    }
    expect(
      upperCaseFor('Ελληνικά · English', const Locale('en')),
      'ΕΛΛΗΝΙΚΑ · ENGLISH',
    );
  });
}
