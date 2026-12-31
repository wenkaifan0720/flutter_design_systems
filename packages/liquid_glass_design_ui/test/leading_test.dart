import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/sizes.dart' show macLineHeight;

import 'roboto.dart';

// Every line of words shares what it has over its letters in one way. Flutter keeps the layout of the same words in the same font, size and
// height without a look at that, so with two ways a word stood where the first part that showed it had put it, a point off in the next. Letters
// are drawn on the whole point next to the baseline that Flutter reports.
void main() {
  test('every style of a part with a height shares it evenly', () {
    final off = <String>[];
    var seen = 0;
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final code = file.readAsStringSync().replaceAll(RegExp('//.*'), '');
      for (final start in RegExp(r'\bTextStyle\(').allMatches(code)) {
        // What the style itself says, without what stands in brackets in it.
        final own = StringBuffer();
        var deep = 1;
        for (var i = start.end; deep > 0; i++) {
          final c = code[i];
          if ('([{'.contains(c)) deep++;
          if (deep == 1) own.write(c);
          if (')]}'.contains(c)) deep--;
        }
        if (!RegExp(r'\bheight:').hasMatch('$own')) continue;
        seen++;
        if (!'$own'.contains('leadingDistribution:')) {
          off.add('${file.path}: ${'$own'.replaceAll(RegExp(r'\s+'), ' ')}');
        }
      }
    }
    expect(seen, greaterThan(90));
    expect(off, isEmpty);
  });

  testWidgets("an app's own words share it as the parts' do", (t) async {
    await t.pumpWidget(
      const GlassApp(
        home: Column(
          children: [
            Text('Plain'),
            Text('High', style: TextStyle(fontSize: 13, height: 1.6)),
            Text('Body', style: TextStyle(fontSize: 17, height: 22 / 17)),
            Text(
              'Another way',
              style: TextStyle(
                height: 2,
                leadingDistribution: TextLeadingDistribution.proportional,
              ),
            ),
          ],
        ),
      ),
    );
    TextLeadingDistribution? of(String words) => t
        .renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(words),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style
        ?.leadingDistribution;
    for (final words in ['Plain', 'High', 'Body']) {
      expect(of(words), TextLeadingDistribution.even, reason: words);
    }
    expect(of('Another way'), TextLeadingDistribution.proportional);
  });

  // A browser shows Roboto. In lines of 16 and 12, no more, its letters were drawn a point higher than Apple's.
  testWidgets("a Mac's words and a tab's name stand as Apple's in Roboto", (
    t,
  ) async {
    await t.runAsync(loadRoboto);
    for (final (size, high, box, under) in [
      (13.0, macLineHeight, 16, 13),
      (10.0, 1.22, 12, 10),
    ]) {
      for (final scale in [1.0, 2.0]) {
        final line = TextPainter(
          text: TextSpan(
            text: 'Words',
            style: TextStyle(
              fontFamily: roboto,
              fontSize: size,
              height: high,
              leadingDistribution: TextLeadingDistribution.even,
            ),
          ),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.linear(scale),
        )..layout();
        expect(line.height, box * scale, reason: '$size at $scale');
        if (scale == 1) {
          final told = line.computeDistanceToActualBaseline(
            TextBaseline.alphabetic,
          );
          expect(told.round(), under, reason: '$size');
        }
        line.dispose();
      }
    }
  });

  // The same words twice, in a style that says how it shares its height and in one that doesn't, whichever is laid out first.
  testWidgets('the same words stand at one height whatever came first', (
    t,
  ) async {
    const plain = TextStyle(
          fontSize: 13,
          height: 1.6,
          color: Color(0xFF000000),
        ),
        even = TextStyle(leadingDistribution: TextLeadingDistribution.even);
    // How far under its box's top the first dark pixel lies.
    Future<int> top(Key key) async {
      final box = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
      return (await t.runAsync(() async {
        final image = await box.toImage(pixelRatio: 4);
        final bytes = (await image.toByteData())!, wide = image.width;
        image.dispose();
        for (var p = 0; p < bytes.lengthInBytes; p += 4) {
          if (bytes.getUint8(p + 3) > 128) return p ~/ 4 ~/ wide;
        }
        return -1;
      }))!;
    }

    // One and Two are as high in a test's font, so all four stand alike.
    final tops = <int>[];
    for (final (words, styles) in [
      ('One', [plain, plain.merge(even)]),
      ('Two', [plain.merge(even), plain]),
    ]) {
      await t.pumpWidget(
        GlassApp(
          key: ValueKey(words),
          home: Column(
            children: [
              for (final (i, style) in styles.indexed)
                RepaintBoundary(
                  key: ValueKey(i),
                  child: Text(words, style: style),
                ),
            ],
          ),
        ),
      );
      tops.addAll([await top(const ValueKey(0)), await top(const ValueKey(1))]);
    }
    expect(tops.first, isNonNegative);
    expect(tops.toSet(), hasLength(1), reason: '$tops');
  });

  testWidgets('a field is as high without a hint as with one', (t) async {
    for (final lines in [1, 3]) {
      for (final desk in [false, true]) {
        Future<double> high(String? hint) async {
          final field = GlassTextField(
            hintText: hint,
            minLines: lines,
            maxLines: lines,
          );
          await t.pumpWidget(
            GlassApp(
              home: Center(
                child: SizedBox(
                  width: 300,
                  child: desk
                      ? GlassSizes.desktop(child: field)
                      : GlassSizes.touch(child: field),
                ),
              ),
            ),
          );
          return t.getSize(find.byType(GlassTextField)).height;
        }

        final named = await high('Name');
        expect(await high(null), named, reason: '$lines, $desk');
        expect(await high(''), named, reason: '$lines, $desk');
      }
    }
  });
}
