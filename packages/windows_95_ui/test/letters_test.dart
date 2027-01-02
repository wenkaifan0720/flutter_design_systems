import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:windows_95_ui/src/theme/fonts.dart';
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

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
    for (final face in const ['400', '700', '400-italic', '700-italic']) {
      test('the font of $size, $face, has every letter it is used for', () {
        final name = size == win95FontSize ? '' : '$size';
        final letters = _lettersIn('assets/fonts/Win95Sans$name-$face.ttf');
        expect(letters, contains(0x41));
        expect([
          for (var unit = 0x20; unit < 0x10000; unit++)
            if (win95HasLetters(String.fromCharCode(unit)) &&
                !win95IsMark(unit) &&
                !letters.contains(unit))
              unit.toRadixString(16),
        ], isEmpty);
      });
    }
  }

  // How many pixels of each row [style] makes dark in [words].
  Future<List<int>> rows(
    WidgetTester tester,
    String words,
    TextStyle style,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final picture = GlobalKey();
    await tester.pumpWidget(
      Win95App(
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: picture,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Win95ListTile(title: Text(words, style: style)),
            ),
          ),
        ),
      ),
    );
    final box =
        picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final data = (await tester.runAsync(() async {
      final image = await box.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data;
    }))!;
    final width = box.size.width.round();
    return [
      for (var y = 0; y < box.size.height.round(); y++)
        [
          for (var x = 0; x < width; x++)
            if (data.getUint32(4 * (y * width + x)) == 0x000000ff) x,
        ].length,
    ];
  }

  for (final words in const ['IIII', 'the lid']) {
    testWidgets('no row of "$words" is lost when it leans', (tester) async {
      final upright = await rows(tester, words, const TextStyle());
      final leaning = await rows(
        tester,
        words,
        const TextStyle(fontStyle: FontStyle.italic),
      );
      expect(upright.reduce(math.max), greaterThan(3));
      expect(leaning, upright);
    }, variant: both);
  }

  for (final (name, line) in const [
    ('under', TextDecoration.underline),
    ('through', TextDecoration.lineThrough),
  ]) {
    testWidgets('a line $name a text is one whole pixel high', (tester) async {
      final plain = await rows(tester, 'moon', const TextStyle());
      final lined = await rows(tester, 'moon', TextStyle(decoration: line));
      final wide = lined.reduce(math.max);
      expect(wide, greaterThan(plain.reduce(math.max)));
      expect(lined.where((dark) => dark == wide), hasLength(1));
      expect([
        for (final (y, dark) in lined.indexed)
          if (dark != wide && dark != plain[y]) y,
      ], isEmpty);
    }, variant: both);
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
