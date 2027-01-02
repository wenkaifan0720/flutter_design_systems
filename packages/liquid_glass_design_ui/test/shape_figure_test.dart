import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/shape/content.dart';
import 'package:liquid_glass_design_ui/src/shape/figure.dart';
import 'package:liquid_glass_design_ui/src/shape/flow.dart';
import 'package:liquid_glass_design_ui/src/shape/picture.dart';

import 'shapes.dart';

// A shape is found in a picture of it: its outline is where the picture has it, a
// hole is a hole, and a text lies where Flutter draws it.
void main() {
  setUpAll(() => Turns.isAlone = true);

  const box = Rect.fromLTWH(0, 0, 1, 1);
  final white = Paint()..color = const Color(0xFFFFFFFF);

  Future<Figure> traced(void Function(Canvas canvas) draw) =>
      figureOf(draw, box, 1);

  testWidgets('a ring is one piece with a hole', (t) async {
    final ring = (await t.runAsync(
      () => traced(
        (c) => c.drawDRRect(
          RRect.fromRectXY(box.deflate(.1), .4, .4),
          RRect.fromRectXY(box.deflate(.3), .2, .2),
          white,
        ),
      ),
    ))!;
    expect(ring.pieces, hasLength(1));
    final piece = ring.pieces.single;
    expect(piece.outer.area, closeTo(math.pi * .16, .002));
    expect(piece.holes, hasLength(1));
    expect(piece.holes.single.area, closeTo(-math.pi * .04, .002));
    expect(piece.outer.middle.$1, closeTo(.5, .002));
    expect(piece.outer.middle.$2, closeTo(.5, .002));
  });

  testWidgets('corners stay sharp', (t) async {
    const drawn = Rect.fromLTRB(.2, .3, .9, .7);
    final found = (await t.runAsync(
      () => traced((c) => c.drawRect(drawn, white)),
    ))!;
    final line = found.pieces.single.outer.places;
    for (final corner in [
      drawn.topLeft,
      drawn.topRight,
      drawn.bottomLeft,
      drawn.bottomRight,
    ]) {
      final off = [
        for (var i = 0; i < line.length; i += 2)
          (Offset(line[i], line[i + 1]) - corner).distance,
      ].reduce(math.min);
      // Half the way from one of its places to the next.
      expect(off, lessThan(.5 * 2.2 / Ring.many + .001), reason: '$corner');
    }
  });

  testWidgets(
    'pieces that lie in the hole of another are pieces of their own',
    (t) async {
      final target = (await t.runAsync(
        () => traced(
          (c) => c
            ..drawDRRect(
              RRect.fromRectXY(box.deflate(.05), .45, .45),
              RRect.fromRectXY(box.deflate(.2), .3, .3),
              white,
            )
            ..drawCircle(box.center, .1, white),
        ),
      ))!;
      expect(target.pieces, hasLength(2));
      expect(target.pieces.first.holes, hasLength(1));
      expect(target.pieces.last.holes, isEmpty);
    },
  );

  // The glass goes over from the outlines to the text itself as they come to rest.
  // Where they don't lie on each other that is seen as a jiggle.
  for (final font in const [plex, inter]) {
    testWidgets('at rest the outlines of $font lie on the text', (t) async {
      await t.runAsync(() async {
        await loadFonts();
        for (final text in ['9:59', '12:05', 'Hey, you', '-3.5%', 'Ångström']) {
          for (final size in const [80.0, 61.0]) {
            final written = await Written.of(text, font: font, size: size);
            final words = written.words;
            final width = (words.width * 2).ceil() + 40;
            final height = (words.height * 2).ceil() + 40;
            void at(Canvas c) => c
              ..translate(20, 20)
              ..scale(2);
            final real = await coverOf(
              (c) {
                at(c);
                words.paint(c, Offset.zero);
              },
              width,
              height,
            );
            final shapes = await coverOf(
              (c) {
                at(c);
                (ShapeFlow(size)..put(written.parts)).draw(c, 0);
              },
              width,
              height,
            );
            final ink = inkOf(real);
            final share = apart(real, shapes) / ink;
            // More where the system fits letters to the pixels, as on Linux.
            expect(
              share,
              lessThan(Platform.isMacOS ? .04 : .08),
              reason: '$text at $size',
            );
          }
        }
      });
    });
  }

  for (final (font, name, text) in const [
    (plex, 'Plex', 'Ex\nHg'),
    (inter, 'Inter', 'Ex\nHg'),
    (arabic, 'Arabic', 'سلام\nنور'),
  ]) {
    testWidgets('letters in $name are on their way where they are at rest', (
      t,
    ) async {
      await t.runAsync(() async {
        await loadFonts();
        for (var size = 13.0; size < 110; size += 5) {
          final content = TextContent(
            text,
            style: TextStyle(fontFamily: font, fontSize: size),
            direction: font == arabic ? TextDirection.rtl : TextDirection.ltr,
          );
          final width = content.size.width.ceil() + 40;
          final height = content.size.height.ceil();
          // The middles of both lines in what is drawn.
          Future<List<Offset>> middles(
            void Function(Canvas canvas) draw,
          ) async {
            final cover = await coverOf(
              (canvas) => draw(canvas..translate(20, 0)),
              width,
              height,
            );
            return [
              for (final line in [0, 1])
                () {
                  var x = 0, y = 0, all = 0;
                  for (
                    var i = line * (height ~/ 2) * width;
                    i < (line + 1) * (height ~/ 2) * width;
                    i++
                  ) {
                    x += cover[i] * (i % width);
                    y += cover[i] * (i ~/ width);
                    all += cover[i];
                  }
                  return Offset(x / all, y / all);
                }(),
            ];
          }

          final flow = ShapeFlow(content.em)
            ..put(await content.figures(0, content));
          final rest = await middles(content.paint);
          final moves = await middles((canvas) => flow.draw(canvas, 0));
          for (final line in [0, 1]) {
            final off = moves[line] - rest[line];
            final where = 'line ${line + 1} at a size of $size';
            expect(off.dy, closeTo(0, .5), reason: where);
            expect(off.dx, closeTo(0, 1), reason: where);
          }
          content.dispose();
        }
      });
    });
  }

  testWidgets('words whose letters join are traced whole', (t) async {
    expect(partsOf('مرحبا 12'), ['مرحبا', ' ', '1', '2']);
    await t.runAsync(() async {
      await loadFonts();
      final word = await TextFigures.of(
        'لا',
        const TextStyle(fontFamily: arabic),
        TextDirection.rtl,
      );
      expect(word.pieces, hasLength(1));
    });
  });

  testWidgets('a text that goes on changing keeps only the last shapes', (
    t,
  ) async {
    TextFigures.clear();
    await t.runAsync(() async {
      for (var i = 0; i < 260; i++) {
        await TextFigures.of(
          String.fromCharCode(0x4E00 + i),
          const TextStyle(),
          TextDirection.ltr,
        );
      }
    });
    expect(TextFigures.count, 200);
  });

  test('a speck of a picture is no piece', () {
    final cover = Uint8List(100)..[44] = 255;
    expect(Figure.traced(cover, 10, 10, scale: 1).pieces, isEmpty);
  });
}
