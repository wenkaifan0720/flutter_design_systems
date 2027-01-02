import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/shape/content.dart';
import 'package:liquid_glass_design_ui/src/shape/flow.dart';
import 'package:liquid_glass_design_ui/src/shape/motion.dart';
import 'package:liquid_glass_design_ui/src/shape/pair.dart' as ways;
import 'package:liquid_glass_design_ui/src/shape/picture.dart';

import 'shapes.dart';

const _frame = Duration(milliseconds: 16);

TextContent _words(String text) => TextContent(
  text,
  style: const TextStyle(fontFamily: plex, fontSize: 32),
  direction: TextDirection.ltr,
);

void main() {
  setUpAll(loadFonts);

  Future<ShapeMotion> start(
    WidgetTester t, [
    String a = 'Good morning',
    String b = 'Back at noon',
    bool isSlow = true,
  ]) async {
    final motion = ShapeMotion(t);
    addTearDown(motion.dispose);
    final from = _words(a), to = _words(b);
    // Only the matching is left to do between frames.
    TextFigures.clear();
    Turns.isAlone = true;
    await t.runAsync(() async {
      await from.figures(.5, from);
      await to.figures(.5, to);
    });
    Turns.isAlone = false;
    // One at a time.
    if (isSlow) Turns.most = Duration.zero;
    addTearDown(() => Turns.most = const Duration(milliseconds: 4));
    ways.matches = 0;
    motion
      ..show(from)
      ..show(to, change: ShapeChange.flow);
    await t.idle();
    return motion;
  }

  testWidgets('a phrase stands still while its outlines take turns', (t) async {
    final motion = await start(t);
    final from = motion.now!;
    expect(from.parts.join(), 'Good morning');
    final places = await from.figures(.5, from);
    var count = 0;
    for (var i = 0; i < 40; i++) {
      expect(ways.matches - count, lessThanOrEqualTo(1));
      count = ways.matches;
      if (motion.flow?.isSettled == false) break;
      expect(motion.now, same(from));
      expect(motion.flow?.way ?? 0, 0);
      expect(motion.size, from.size);
      expect(motion.veils, isEmpty);
      await t.pump(_frame);
    }
    expect(count, greaterThan(4));
    final flow = motion.flow!, to = motion.now!;
    expect(to.parts.join(), 'Back at noon');
    final together = ShapeFlow(from.em)
      ..put(places)
      ..aim(await to.figures(.5, to), pairParts(from.parts, to.parts));
    expect(ways.matches, count);
    for (var i = 0; i < 90; i++) {
      expect(flow.stills, together.stills);
      expect(flow.way, together.way);
      expect(flow.isSettled, together.isSettled);
      if (flow.isSettled) break;
      if (i == 14) {
        await t.runAsync(() async {
          Future<List<int>> drawn(ShapeFlow one) => coverOf(
            (canvas) => one.draw(canvas..translate(160, 0), one.loose),
            320,
            64,
          );
          expect(await drawn(flow), await drawn(together));
        });
      }
      await t.pump(_frame);
      together.step(.016);
    }
    expect(flow.isSettled, isTrue);
    await t.pumpAndSettle(_frame);
  });

  testWidgets('a phrase that nobody wants gets no more turns', (t) async {
    final motion = await start(t);
    for (var i = 0; i < 12 && ways.matches < 2; i++) {
      await t.pump(_frame);
    }
    expect(ways.matches, 2);
    expect(motion.now!.parts.join(), 'Good morning');
    motion.show(_words('Good morning'), change: ShapeChange.flow);
    await t.pumpAndSettle(_frame);
    expect(ways.matches, 2);
    expect(motion.now!.parts.join(), 'Good morning');
    expect(motion.kept, 1);
  });

  testWidgets('a paragraph can take its time, then fade if interrupted', (
    t,
  ) async {
    final from = ('the quick brown fox jumps over a lazy dog ' * 16).substring(
      0,
      600,
    );
    final to = ('pack my jar with five dozen liquor jugs ' * 16).substring(
      0,
      600,
    );
    final motion = await start(t, from, to, false);
    for (var i = 0; i < 600 && motion.flow?.isSettled != false; i++) {
      await t.pump(_frame);
      expect(motion.veils, isEmpty);
    }
    final flow = motion.flow!, count = ways.matches;
    expect(count, greaterThan(64));
    for (var i = 0; i < 9; i++) {
      await t.pump(_frame);
    }
    motion.show(_words(from), change: ShapeChange.flow);
    await t.pump(_frame);
    expect(motion.veils.first.flow, same(flow));
    expect(ways.matches, count);
    motion.show(null);
  });

  for (final (a, b, c, turns) in const [
    (r'$12.49', r'$38.75', r'$56.20', true),
    ('Morning', 'Evening', 'Good night', true),
    ('Back at noon', 'See you soon', 'Good morning', false),
  ]) {
    testWidgets(
      '$b on its way from $a ${turns ? 'turns round' : 'fades'} where it is to be $c',
      (t) async {
        final motion = await start(t, a, b, false);
        final last = _words(c);
        Turns.isAlone = true;
        await t.runAsync(() => last.figures(.5, last));
        Turns.isAlone = false;
        for (var i = 0; i < 60 && motion.flow?.isSettled != false; i++) {
          await t.pump(_frame);
        }
        for (var i = 0; i < 12; i++) {
          await t.pump(_frame);
        }
        motion.show(last, change: ShapeChange.flow);
        await t.pump(_frame);
        await t.pump(_frame);
        expect(motion.veils, turns ? isEmpty : isNotEmpty);
        await t.pumpAndSettle(_frame);
        expect(motion.now!.parts.join(), c);
        expect(motion.isAtRest, isTrue);
      },
    );
  }
}
