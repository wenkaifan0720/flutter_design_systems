import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
import 'package:liquid_glass_design_ui/src/shape/picture.dart';
import 'package:liquid_glass_design_ui/src/silhouette.dart' show GlassShapeBox;
import 'package:liquid_glass_design_ui/src/tones.dart' show pageInk;

import 'scene.dart';
import 'shape_scene.dart';
import 'shapes.dart';

void main() {
  SceneBinding.instance;
  setUpAll(loadFonts);
  const style = TextStyle(fontFamily: plex, fontSize: 72);
  final words = find.byType(GlassText);

  for (final tight in [false, true]) {
    final how = tight ? 'tight' : 'loose';
    testWidgets('the words fit like Text in a $how box', (t) async {
      await readyForShapes(t, const Size(400, 320));
      const line = 'One day by the sea in the sun with the wind at our backs';
      const size = Size(176, 176);
      final room = tight
          ? BoxConstraints.tight(size)
          : BoxConstraints.loose(size);
      final levels = <double>[];
      for (final (text, lines, overflow, scale, way) in const [
        ('Day', null, TextOverflow.clip, 1.0, TextDirection.ltr),
        (line, null, TextOverflow.clip, 1.0, TextDirection.ltr),
        (line, 2, TextOverflow.clip, 1.0, TextDirection.ltr),
        (line, 1, TextOverflow.ellipsis, 1.0, TextDirection.ltr),
        ('May', null, TextOverflow.clip, 3.0, TextDirection.ltr),
        ('صباح الخير', null, TextOverflow.clip, 1.0, TextDirection.rtl),
      ]) {
        final sample = Text(text, maxLines: lines, overflow: overflow);
        final font = way == TextDirection.rtl ? arabic : plex;
        await t.pumpWidget(
          stage(sideBySide(sample, room, font), text: scale, way: way),
        );
        final plain = find.byType(Text);
        final a = t.renderObject<RenderBox>(plain), b = shapeOf(t);
        expect(measures(b, size.width), measures(a, size.width), reason: text);
        levels.add(t.getTopLeft(words).dy - t.getTopLeft(plain).dy);
      }
      expect(levels, everyElement(0), reason: 'aligned by their baselines');
    });
  }

  for (final (font, name) in const [(plex, 'Plex'), (inter, 'Inter')]) {
    testWidgets('9:4 stays still on a clock in $name', (t) async {
      await readyForShapes(t);
      await t.pumpWidget(stripes(const SizedBox()));
      final page = await see(t);
      final time = ValueNotifier('9:41:59');
      addTearDown(time.dispose);
      final face = style.copyWith(
        fontFamily: font,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
      final clock = changing(time, (s) => GlassText(s, style: face));
      await t.pumpWidget(stripes(clock));
      final motion = shapeOf(t).motion, first = await see(t);
      final rooms = motion.now!.rooms, at = t.getTopLeft(words);
      final prefix = rooms.first.expandToInclude(rooms[2]).shift(at);
      for (final room in rooms.take(3)) {
        expect(difference(first, page, room.shift(at)).pixels, greaterThan(50));
      }
      var changed = 0;
      void check(Seen frame) =>
          changed += difference(first, frame, prefix).pixels;
      time.value = '9:42:00';
      check(await see(t));
      await waitForFlow(t, check: check);
      for (var i = 0; i < 90 && !motion.isAtRest; i++) {
        check(await see(t));
      }
      final last = await see(t);
      check(last);
      expect(motion.isAtRest, isTrue);
      final seconds = difference(first, last, rooms.last.shift(at));
      expect(seconds.pixels, greaterThan(100));
      expect(changed, 0);
    });
  }

  testWidgets('a shared letter slides as a centred line grows', (t) async {
    await readyForShapes(t);
    Widget line(String text) => GlassText(
      text,
      textAlign: TextAlign.center,
      style: style.copyWith(
        fontFamily: inter,
        fontFeatures: const [FontFeature.proportionalFigures()],
      ),
    );
    await t.pumpWidget(stripes(line('H11')));
    final start = t.getTopLeft(words).dx;
    await t.pumpWidget(stripes(line('H88')));
    final frames = await sliding(t);
    final end = t.getTopLeft(words);
    final box = shapeOf(t).motion.now!.rooms.first.shift(end);
    var before = start - end.dx, worst = 0.0;
    expect(before, greaterThan(5));
    expect(frames.any((f) => (f.$2.dx - f.$2.dx.round()).abs() > .4), isTrue);
    for (final (frame, by) in frames) {
      expect(by.dy, 0);
      expect(by.dx, inInclusiveRange(0, before + .001));
      expect(before - by.dx, lessThan(2));
      before = by.dx;
      await t.pumpWidget(
        stripes(Transform.translate(offset: by, child: line('H88'))),
      );
      final error = difference(frame, await see(t), box.shift(by)).mean;
      worst = math.max(worst, error);
    }
    expect(before, 0);
    // A picture moved part of a pixel is softer than one drawn there.
    // The worst mean change was 1.625 out of 255. Allow a little more.
    expect(worst, lessThan(1.9));
  });

  const flow = GlassShapeChange.flow, fade = GlassShapeChange.fade;
  for (final change in [flow, fade]) {
    testWidgets('a second line comes without a jump in a ${change.name}', (
      t,
    ) async {
      const size = Size(320, 280);
      await readyForShapes(t, size);
      final text = ValueNotifier('Day');
      addTearDown(text.dispose);
      Widget line(String s) => GlassText(s, style: style, change: change);
      await t.pumpWidget(stripes(changing(text, line)));
      var before = await see(t);
      final steps = <double>[];
      void check(Seen now) {
        steps.add(difference(before, now, Offset.zero & size).mean);
        before = now;
      }

      text.value = 'Day\nNight';
      check(await see(t, Duration.zero));
      if (change == flow) await waitForFlow(t, check: check);
      final first = steps.length + 1;
      final motion = shapeOf(t).motion;
      for (var i = 0; i < 90 && !motion.isAtRest; i++) {
        check(await see(t));
      }
      expect(motion.isAtRest, isTrue);
      final begins = steps.take(first).reduce(math.max);
      expect(begins, lessThan(steps.reduce(math.max) / 2));
    });
  }

  for (final change in [flow, fade]) {
    testWidgets('a ${change.name} goes on from what is seen', (t) async {
      const size = Size(96, 112);
      await readyForShapes(t, size);
      final ordinary = await largestStep(t, style, change);
      final turned = await largestStep(t, style, change, first: change);
      if (change == flow) {
        // The first flow carries on while it fades out.
        final fading = await largestStep(t, style, fade, first: flow);
        expect(fading, lessThan(ordinary * 1.2));
      }
      // What was under way keeps its speed as the next one begins, so a step
      // of both is larger, and smaller than two.
      expect(turned, lessThan(ordinary * 1.5));
    });

    testWidgets('a ${change.name} keeps its time and curve', (t) async {
      await readyForShapes(t);
      Widget page(String s) => stage(
        GlassText(
          s,
          style: style,
          change: change,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeIn,
        ),
      );
      await t.pumpWidget(page('1'));
      final from = t.getSize(words).width;
      await t.pumpWidget(page('222'));
      if (change == flow) await waitForFlow(t);
      final motion = shapeOf(t).motion;
      final to = motion.now!.size.width;
      await pass(t, const Duration(microseconds: 1));
      for (var i = 1; i <= 20; i++) {
        await pass(t, const Duration(milliseconds: 20));
        final share = Curves.easeIn.transform(i / 20);
        final width = t.getSize(words).width;
        final expected = from + (to - from) * share;
        expect(width, closeTo(expected, .02), reason: 'step $i');
        if (i == 20) break;
        if (change == flow) {
          expect(motion.flow, isNotNull);
        } else {
          expect(motion.veils.last.strength, closeTo(share, .001));
        }
      }
      expect(motion.isAtRest, isTrue, reason: 'after 400 ms');
    });
  }

  testWidgets('a word beside one that changes isn\'t drawn on it', (t) async {
    await readyForShapes(t);
    final face = style.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final digit = ValueNotifier('8');
    addTearDown(digit.dispose);
    await t.pumpWidget(
      stripes(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            changing(digit, (value) => GlassText(value, style: face)),
            GlassText('1', style: face),
          ],
        ),
      ),
    );
    await pass(t);
    final count = PageLayer.captures;
    digit.value = '9';
    final motion = t.allRenderObjects.whereType<GlassShapeBox>().first.motion;
    for (var i = 0; i < 100 && motion.flow == null; i++) {
      await readPicture(t);
      await t.pump(const Duration(microseconds: 1));
    }
    expect(motion.flow, isNotNull);
    for (var i = 0; i < 90 && !motion.isAtRest; i++) {
      await pass(t);
    }
    // The page hasn't changed. A change may take more room, and look at it once
    // for that; lying on each other, both would look in each frame.
    expect(PageLayer.captures, lessThan(count + 3));
  });

  testWidgets('a running count reuses its figures and stops', (t) async {
    await readyForShapes(t);
    TextFigures.clear();
    Widget count(int n) => stage(GlassText('$n', style: style));
    await t.pumpWidget(count(0));
    final motion = shapeOf(t).motion;
    final shown = <String>{};
    for (var i = 1; i <= 60; i++) {
      await t.pumpWidget(
        count(i),
        duration: const Duration(microseconds: 16667),
      );
      await readPicture(t);
      shown.add(motion.now!.parts.join());
      expect(TextFigures.count, lessThanOrEqualTo(10));
    }
    await t.pumpAndSettle();
    // The count can keep up by taking a new number about ten times a second.
    expect(shown.length, inInclusiveRange(2, 12));
    expect(TextFigures.count, 10);
    expect(motion.isAtRest, isTrue);
    expect(motion.now!.parts.join(), '60');
    final end = await see(t);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(count(60));
    expect(end.rgba, (await see(t)).rgba);
  });

  testWidgets('a neighbour moves with the ends of the line', (t) async {
    await readyForShapes(t);
    const next = SizedBox.square(dimension: 24);
    Widget row(String s) {
      final number = GlassText(s, style: style);
      return stage(Row(children: [number, next]));
    }

    await t.pumpWidget(row('1'));
    for (final text in ['1000', '1']) {
      final from = t.getSize(words).width;
      await t.pumpWidget(row(text));
      await waitForFlow(t);
      final to = shapeOf(t).motion.now!.size.width;
      expect(to, isNot(from));
      var last = 0.0;
      for (var i = 0; i < 90; i++) {
        final width = t.getSize(words).width,
            share = (width - from) / (to - from);
        expect(share, inInclusiveRange(-.05, 1.05));
        expect(share, inInclusiveRange(last, last + .2));
        expect(t.getTopLeft(find.byWidget(next)).dx, width);
        last = share;
        await pass(t);
      }
      expect(last, 1);
    }
  });

  testWidgets('joined letters and long lines fade by themselves', (t) async {
    await readyForShapes(t);
    for (final (font, a, b) in [
      (arabic, 'صباح', 'مساء'),
      (plex, 'a' * 61, 'b' * 61),
    ]) {
      final face = TextStyle(fontFamily: font, fontSize: 16);
      Widget text(String s, [GlassShapeChange? change]) =>
          stage(GlassText(s, style: face, change: change));
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(text(a));
      await t.pumpWidget(text(b));
      final motion = shapeOf(t).motion;
      expect(motion.veils, isNotEmpty);
      expect(motion.flow, isNull);
      await t.pumpAndSettle();
      expect(motion.now!.parts.join(), b);
      if (font == arabic) {
        await t.pumpWidget(text(a, flow));
        await waitForFlow(t);
      }
    }
  });

  for (final (how, change, time, reduced) in const [
    ('change set to none', GlassShapeChange.none, null, false),
    ('zero time', null, Duration.zero, false),
    ('zero time on a fade', fade, Duration.zero, false),
    ('Reduce Motion', null, null, true),
  ]) {
    testWidgets('the next frame has the new words with $how', (t) async {
      await readyForShapes(t);
      t.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(reduceMotion: reduced);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      Widget line(String s) =>
          GlassText(s, style: style, change: change, duration: time);
      final text = ValueNotifier('Day');
      addTearDown(text.dispose);
      await t.pumpWidget(stage(changing(text, line)));
      text.value = 'Night';
      final next = await see(t);
      final motion = shapeOf(t).motion;
      expect(motion.isAtRest, isTrue);
      expect(motion.now!.parts.join(), 'Night');
      await t.pumpWidget(stage(line('Night')));
      expect(next.rgba, (await see(t)).rgba);
    });
  }

  for (final dense in [true, false]) {
    final how = dense ? 'with less transparency' : 'with glass off';
    testWidgets('letters take the ink or the tint $how', (t) async {
      await readyForShapes(t);
      final count = PageLayer.captures;
      for (final tint in [null, const Color(0xFF8234EB)]) {
        final letter = GlassText('I', style: style, tint: tint);
        await t.pumpWidget(
          stage(
            dense ? letter : GlassSettings(glass: false, child: letter),
            dense: dense,
          ),
        );
        final ink = tint ?? pageInk(t.element(words)).light;
        final frame = await see(t);
        expect(frame.colour(t.getCenter(words)), [
          for (final c in [ink.r, ink.g, ink.b]) (255 * c).round(),
        ]);
      }
      expect(PageLayer.captures, count);
    });
  }

  // Flutter's tests fit letters to the pixels on Linux, not on a Mac.
  testWidgets('with glass off no letter is cut off', (t) async {
    await readyForShapes(t, const Size(640, 256));
    t.view.devicePixelRatio = 2;
    // The first row that has ink.
    Future<int> top(Widget child) async {
      await t.pumpWidget(stage(child));
      final Seen(:rgba, :width) = await see(t);
      final reds = [for (var i = 0; i < rgba.length; i += 4) rgba[i]];
      return reds.indexWhere((red) => (red - reds.first).abs() > 120) ~/ width;
    }

    for (final size in const [24.0, 40.0, 80.0]) {
      for (final word in const ['H', '2']) {
        final style = TextStyle(
          fontFamily: inter,
          fontSize: size,
          color: const Color(0xFF000000),
        );
        final plain = await top(Text(word, style: style));
        final shape = await top(
          GlassSettings(
            glass: false,
            child: GlassText(word, style: style, tint: const Color(0xFF000000)),
          ),
        );
        // A device may draw dark letters a little bolder than white ones.
        expect(shape, lessThanOrEqualTo(plain + 1), reason: '$word at $size');
        expect(shape, greaterThan(plain - 3), reason: '$word at $size');
      }
    }
  });

  const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
  const clear = GlassKind.clear;
  const letter = GlassText('I', style: style, kind: clear);
  const bare = GlassText('I', style: style, kind: clear, legibility: 0);
  testWidgets('letters stand out on light, dark and grey pages', (t) async {
    await readyForShapes(t);
    for (final page in [white, black, const Color(0xFF808080)]) {
      Future<double> light(Widget child) async {
        await t.pumpWidget(stage(child, color: page));
        return (await see(t)).at(const Offset(160, 64));
      }

      final read = await light(letter), left = await light(bare);
      final glass = await light(
        const Glass(kind: clear, child: SizedBox.square(dimension: 48)),
      );
      expect(left, closeTo(glass, 8));
      final under = page.r * 255;
      expect((read - under).abs(), greaterThan(45));
    }
  });

  testWidgets('letters in a group go the same way', (t) async {
    await readyForShapes(t);
    final (left, right) = await pairOnHalves(t, bare);
    final (a, b) = await pairOnHalves(t, letter);
    final (x, y) = await pairOnHalves(t, letter, together: true);
    expect(a, lessThan(left - 25));
    expect(b, greaterThan(right + 25));
    expect((x - left).abs(), greaterThan(25));
    expect((y - right).abs(), greaterThan(25));
    expect((x - left).sign, (y - right).sign);
  });

  testWidgets('a reader hears just the new words or their name', (t) async {
    await readyForShapes(t);
    Widget page(String s, [String? label]) =>
        stage(GlassText(s, style: style, semanticsLabel: label));
    Iterable<String> heard() => find.semantics
        .byPredicate((n) => n.label.isNotEmpty)
        .evaluate()
        .map((n) => n.label);
    await t.pumpWidget(page('Day'));
    expect(heard(), ['Day']);
    await t.pumpWidget(page('Day', 'Today'));
    expect(heard(), ['Today']);
    await t.pumpWidget(page('Night'));
    expect(heard(), ['Night']);
    await waitForFlow(t);
    await pass(t);
    expect(heard(), ['Night']);
  });

  testWidgets('a tap anywhere in the box reaches the words', (t) async {
    await readyForShapes(t);
    var taps = 0;
    const line = GlassText('O O', style: style);
    await t.pumpWidget(
      stage(GestureDetector(onTap: () => taps++, child: line)),
    );
    final b = t.getRect(words).deflate(1);
    final corners = [b.topLeft, b.topRight, b.bottomLeft, b.bottomRight];
    for (final p in [b.center, ...corners]) {
      await t.tapAt(p);
    }
    expect(taps, 5);
  });

  testWidgets('an app test settles without real time', (t) async {
    TextFigures.clear();
    Turns.isAlone = false;
    Widget app(String s) => GlassApp(
      home: Center(child: GlassText(s, style: style)),
    );
    await t.pumpWidget(app('Early'));
    await t.pumpWidget(app('Late'));
    final motion = shapeOf(t).motion;
    expect(motion.isAtRest, isFalse);
    // The binding also fails the test if a timer is left behind.
    await t.pumpAndSettle(
      const Duration(milliseconds: 20),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 3),
    );
    expect(motion.isAtRest, isTrue);
    expect(motion.now!.parts.join(), 'Late');
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
