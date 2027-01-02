import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show ClipOp;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/shape/figure.dart';
import 'package:liquid_glass_design_ui/src/shape/flow.dart';
import 'package:liquid_glass_design_ui/src/shape/picture.dart';

import 'shapes.dart';

// One shape becomes another as a liquid does: the line doesn't fold, no pinprick
// opens, nothing jumps from one frame to the next, and it comes to rest once.
void main() {
  const size = 64.0, box = 96.0;

  Future<Figure> figure(String part, String font) => TextFigures.of(
    part,
    TextStyle(
      fontFamily: font,
      fontVariations: const [FontVariation('wght', 700)],
    ),
    TextDirection.ltr,
  );

  // In the middle of its box.
  Placed placed(Figure figure) {
    Rect? all;
    for (final piece in figure.pieces) {
      final line = piece.outer.places;
      for (var i = 0; i < line.length; i += 2) {
        final at = Rect.fromLTWH(line[i], line[i + 1], 0, 0);
        all = all?.expandToInclude(at) ?? at;
      }
    }
    return (
      figure: figure,
      at: const Offset(box / 2, box / 2) - all!.center * size,
      size: size,
      wide: size,
    );
  }

  Future<Uint8List> seen(ShapeFlow flow, int wide) => coverOf(
    (c) => flow.draw(c..scale(wide / box), size * .034 * flow.loose),
    wide,
    wide,
  );

  // All of it: what flows, and what stays as its own piece of the text at rest.
  void whole(
    ShapeFlow flow,
    Canvas canvas,
    Rect area,
    List<Placed> to,
    void Function(Canvas canvas) still,
  ) {
    if (flow.isSettled) return still(canvas);
    Rect room(int i) =>
        Rect.fromLTWH(to[i].at.dx, area.top, to[i].wide, area.height);
    flow.drawInto(canvas, area, (canvas) {
      for (final (i, _) in flow.stills) {
        canvas.clipRect(room(i), clipOp: ClipOp.difference);
      }
      still(canvas);
    });
    for (final (i, off) in flow.stills) {
      canvas
        ..save()
        ..translate(off.dx, off.dy)
        ..clipRect(room(i));
      still(canvas);
      canvas.restore();
    }
  }

  // Whether the line folds, a pinprick opens or the shape jumps on the way.
  Future<(bool, bool, bool)> faultsOf(Figure a, Figure b) async {
    final flow = ShapeFlow(size)..put([placed(a)]);
    var folds = false, pins = false, jumps = false;
    var before = await seen(flow, 96);
    flow.aim([placed(b)], [0]);
    for (var frame = 0; !flow.isSettled; frame++) {
      // Two seconds: a shape that never comes to rest is a fault as well.
      if (frame == 120) return (folds, pins, true);
      flow.step(1 / 60);
      folds |= flow.crossings > 0;
      pins |= pinpricksOf(await seen(flow, 288), 288, 40) > 0;
      final now = await seen(flow, 96);
      // How much changes in a frame, as a share of the shape.
      final whole = math.max(inkOf(now), 1);
      jumps |= apart(now, before) / whole / 6 > .04;
      before = now;
    }
    return (folds, pins, jumps);
  }

  const digits = '0123456789', letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  final small = letters.toLowerCase();
  final changes = {
    for (final font in const [plex, inter])
      'numerals in $font': (
        font,
        [
          for (var i = 0; i < 10; i++)
            for (final on
                in font == plex ? const [1, 3, 5, 7, 9] : const [1, 9])
              (digits[i], digits[(i + on) % 10]),
        ],
      ),
    'letters': (
      plex,
      [
        for (final row in [letters, small])
          for (var i = 0; i < 26; i += 2) (row[i], row[(i + 1) % 26]),
        for (var i = 1; i < 26; i += 2) (letters[i], small[i]),
      ],
    ),
  };

  for (final MapEntry(key: name, value: (font, pairs)) in changes.entries) {
    testWidgets('$name flow into each other', (t) async {
      await t.runAsync(() async {
        await loadFonts();
        final folds = <String>[], pins = <String>[], jumps = <String>[];
        for (final (a, b) in pairs) {
          final (fold, pin, jump) = await faultsOf(
            await figure(a, font),
            await figure(b, font),
          );
          if (fold) folds.add('$a>$b');
          if (pin) pins.add('$a>$b');
          if (jump) jumps.add('$a>$b');
        }
        expect(folds, isEmpty, reason: 'the line folds');
        expect(pins, isEmpty, reason: 'a pinprick opens');
        expect(jumps, isEmpty, reason: 'it jumps');
      });
    }, timeout: const Timeout(Duration(minutes: 5)));
  }

  testWidgets('a change comes to rest once', (t) async {
    await t.runAsync(() async {
      await loadFonts();
      const sharp = 2.0, em = 80.0;
      for (final (a, b) in const [
        ('3', '2'), ('1', '2'), ('5', '6'), ('9', '0'), ('8', '9'), //
        ('hello', 'bonjour'), ('bonjour', 'hola'), ('9:59', '10:00'),
      ]) {
        for (final font in const [plex, inter]) {
          final from = await Written.of(a, font: font);
          final to = await Written.of(b, font: font);
          const pad = 30.0;
          final area =
              Offset.zero &
              Size(
                math.max(from.words.width, to.words.width) + 2 * pad,
                to.words.height + 2 * pad,
              );
          final width = (area.width * sharp).ceil();
          final height = (area.height * sharp).ceil();
          // Both in the middle, as a text is laid out that stands there.
          List<Placed> middle(Written one) => [
            for (final part in one.parts)
              (
                figure: part.figure,
                at: part.at + Offset((area.width - one.words.width) / 2, pad),
                size: part.size,
                wide: part.wide,
              ),
          ];
          void still(Canvas c) =>
              to.words.paint(c, Offset((area.width - to.words.width) / 2, pad));
          final end = await coverOf(
            (c) => still(c..scale(sharp)),
            width,
            height,
          );
          final flow = ShapeFlow(em)
            ..put(middle(from))
            ..aim(middle(to), pairParts(partsOf(a), partsOf(b)));
          final ends = <double>[], steps = <double>[];
          Uint8List? last;
          while (!flow.isSettled && ends.length < 200) {
            flow.step(1 / 60);
            final now = await coverOf(
              (c) => whole(flow, c..scale(sharp), area, middle(to), still),
              width,
              height,
            );
            ends.add(apart(now, end));
            if (last != null) steps.add(apart(now, last));
            last = now;
          }
          // How much faster it gets again once half of the way is gone.
          final top = steps.reduce(math.max);
          final half = ends.indexWhere((one) => one < ends.first / 2);
          var least = double.infinity, again = 0.0;
          for (final one in steps.skip(half)) {
            least = math.min(least, one);
            again = math.max(again, one - least);
          }
          // How far it goes away from its end again in the last part.
          var near = double.infinity, back = 0.0;
          for (final one in ends.skip((ends.length * .6).floor())) {
            near = math.min(near, one);
            back = math.max(back, one - near);
          }
          final which = '$a to $b in $font';
          expect(ends.length, lessThan(60), reason: which);
          expect(back, lessThan(1), reason: '$which goes away from its end');
          expect(again, lessThan(top * .02), reason: '$which jiggles');
          expect(steps.last, lessThan(top * .015), reason: '$which snaps');
        }
      }
    });
  }, timeout: const Timeout(Duration(minutes: 3)));

  // A system that fits its letters to the pixels draws them higher than they
  // say they are. Flutter's tests do so on Linux, not on a Mac.
  testWidgets('no letter is cut off as it goes over into its text', (t) async {
    await t.runAsync(() async {
      await loadFonts();
      for (final font in const [plex, inter]) {
        for (final (size, sharp) in const [(24.0, 2.0), (80.0, 2.0)]) {
          final from = await Written.of('Ek3', font: font, size: size);
          final to = await Written.of('Hx2', font: font, size: size);
          final area = (Offset.zero & to.words.size).inflate(20);
          final width = (area.width * sharp).ceil();
          final height = (area.height * sharp).ceil();
          void at(Canvas c) => c
            ..scale(sharp)
            ..translate(20, 20);
          void still(Canvas c) => to.words.paint(c, Offset.zero);
          final flow = ShapeFlow(size)
            ..put(from.parts)
            ..aim(to.parts, const [0, 1, 2]);
          Uint8List? last;
          var steps = 0;
          while (true) {
            flow.step(1 / 60);
            expect(steps++, lessThan(200));
            if (flow.isSettled) break;
            last = await coverOf(
              (c) {
                at(c);
                flow.drawInto(c, area, still);
              },
              width,
              height,
            );
          }
          final end = await coverOf(
            (c) {
              at(c);
              still(c);
            },
            width,
            height,
          );
          expect(
            apart(last!, end) / inkOf(end),
            lessThan(.01),
            reason: '$font at $size',
          );
        }
      }
    });
  });

  // A clock whose seconds change would breathe as a whole otherwise.
  testWidgets('what is the same before and after takes no part', (t) async {
    await t.runAsync(() async {
      await loadFonts();
      for (final font in const [plex, inter]) {
        for (final (a, b, stays) in const [
          ('9:41:59', '9:42:00', [0, 1, 2, 4]),
          ('0:14', '0:13', [0, 1, 2]),
          ('1,204', '1,205', [0, 1, 2, 3]),
          ('Hello', 'Hella', [0, 1, 2, 3]),
          ('7', '8', <int>[]),
        ]) {
          final which = '$a to $b in $font';
          final from = await Written.of(a, font: font);
          final to = await Written.of(b, font: font);
          final flow = ShapeFlow(80)
            ..put(from.parts)
            ..aim(to.parts, pairParts(partsOf(a), partsOf(b)));
          // Only what changes is drawn, and its room is no larger.
          final changes = [
            for (var i = 0; i < to.parts.length; i++)
              if (!stays.contains(i)) i,
          ];
          for (var frame = 0; !flow.isSettled && frame < 120; frame++) {
            flow.step(1 / 60);
            if (flow.isSettled) break;
            expect([for (final (i, _) in flow.stills) i], stays, reason: which);
            for (final (i, off) in flow.stills) {
              expect(off.dy, 0, reason: which);
              // It never goes farther than it has to.
              expect(
                off.dx.abs(),
                lessThanOrEqualTo(
                  (from.parts[i].at.dx - to.parts[i].at.dx).abs() + 1e-6,
                ),
                reason: which,
              );
            }
            if (changes.isNotEmpty && stays.isNotEmpty) {
              expect(
                flow.bounds.left,
                greaterThan(to.parts[changes.first].at.dx - 80 * .2),
                reason: which,
              );
            }
          }
          expect(flow.isSettled, isTrue, reason: which);
          expect(
            flow.stills.every((one) => one.$2 == Offset.zero),
            isTrue,
            reason: which,
          );
        }
      }
    });
  });

  testWidgets('what has come to rest before the others stays from then on', (
    t,
  ) async {
    await t.runAsync(() async {
      await loadFonts();
      Future<List<Placed>> parts(String text) async =>
          (await Written.of(text)).parts;
      final flow = ShapeFlow(80)..put(await parts('18'));
      flow.aim(await parts('29'), [0, 1]);
      expect(flow.stills, isEmpty);
      // On its way it is no picture at rest, also where it goes back.
      flow
        ..step(1 / 60)
        ..aim(await parts('28'), [0, 1]);
      expect(flow.stills, isEmpty);
      for (var i = 0; i < 120 && !flow.isSettled; i++) {
        flow.step(1 / 60);
      }
      flow.aim(await parts('27'), [0, 1]);
      expect([for (final (i, _) in flow.stills) i], [0]);
    });
  });

  testWidgets('sent on halfway it goes on from where it is', (t) async {
    await t.runAsync(() async {
      await loadFonts();
      final flow = ShapeFlow(size)..put([placed(await figure('8', plex))]);
      flow.aim([placed(await figure('9', plex))], [0]);
      for (var i = 0; i < 14; i++) {
        flow.step(1 / 60);
      }
      final before = await seen(flow, 96);
      flow.aim([placed(await figure('0', plex))], [0]);
      final after = await seen(flow, 96);
      final whole = inkOf(before);
      // The line has other places now, and is the same line.
      expect(apart(before, after) / whole, lessThan(.03));
      expect(flow.isSettled, isFalse);
    });
  });

  testWidgets('a clock that runs through many numbers comes to rest', (
    t,
  ) async {
    await t.runAsync(() async {
      await loadFonts();
      final flow = ShapeFlow(size)..put([placed(await figure('0', plex))]);
      for (var i = 1; i < 200; i++) {
        flow
          ..aim([placed(await figure('${i % 10}', plex))], [0])
          ..step(1 / 60);
      }
      for (var i = 0; i < 120 && !flow.isSettled; i++) {
        flow.step(1 / 60);
      }
      expect(flow.isSettled, isTrue);
      final there = ShapeFlow(size)..put([placed(await figure('9', plex))]);
      expect(apart(await seen(flow, 96), await seen(there, 96)), lessThan(20));
    });
  });

  test('numbers go by place, letters that both have stay', () {
    List<int?> by(String a, String b) => pairParts(partsOf(a), partsOf(b));
    expect(by('9:59', '10:00'), [1, 2, 3, 4]);
    expect(by('10:00', '9:59'), [null, 0, 1, 2, 3]);
    expect(by('7', '18'), [1]);
    expect(by('Wed', 'Wednesday'), [0, 1, 2]);
    expect(by('Save', 'Saved'), [0, 1, 2, 3]);
    expect(by('', 'a'), isEmpty);
  });
}
