import 'dart:io';
import 'dart:typed_data';

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// The letters that the font in [file] has, from its table of characters.
Set<int> _lettersIn(String file) {
  final data = ByteData.sublistView(File(file).readAsBytesSync());
  var table = 12;
  while (data.getUint32(table) != 0x636d6170) {
    table += 16;
  }
  final cmap = data.getUint32(table + 8);
  final letters = <int>{};
  for (var i = 0; i < data.getUint16(cmap + 2); i++) {
    final part = cmap + data.getUint32(cmap + 8 + 8 * i);
    if (data.getUint16(part) != 4) continue;
    final ranges = data.getUint16(part + 6);
    for (var at = part + 14; at < part + 14 + ranges; at += 2) {
      final (last, first) = (
        data.getUint16(at),
        data.getUint16(at + 2 + ranges),
      );
      for (var unit = first; unit <= last && unit != 0xffff; unit++) {
        letters.add(unit);
      }
    }
  }
  return letters;
}

void main() {
  for (final size in win95LetterSizes.keys) {
    for (final weight in const [400, 700]) {
      test('the font of $size, $weight, has every letter it is used for', () {
        final name = size == win95FontSize ? '' : '$size';
        final letters = _lettersIn('assets/fonts/Win95Sans$name-$weight.ttf');
        expect(letters, contains(0x41));
        expect([
          for (var unit = 0x20; unit < 0x10000; unit++)
            if (win95HasLetters(String.fromCharCode(unit)) &&
                !letters.contains(unit))
              unit.toRadixString(16),
        ], isEmpty);
      });
    }
  }

  test('the letters of European languages are its own', () {
    for (final words in const [
      'Übergröße',
      'Où est le garçon, cœur',
      'Zażółć gęślą jaźń',
      'Příliš žluťoučký kůň',
      '¿Señor? «Ağaç, ışık»',
      'Őrült űr, ță, Ķīļņ',
      'Καλημέρα, Άνθρωπος',
      'Съешь ещё, їжак, Ґанок',
    ]) {
      expect(win95HasLetters(words), isTrue, reason: words);
    }
    expect(win95HasLetters('أضف'), isFalse);
    expect(win95HasLetters('追加'), isFalse);
  });
}
