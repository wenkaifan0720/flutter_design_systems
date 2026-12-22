import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;

import 'scene.dart';

// Glass of a tint that lets light through, as an accent at 16 percent: what is on it goes by the glass that makes, not by the colour alone.
void main() {
  SceneBinding.instance;
  const size = Size(420, 320),
      white = Color(0xFFFFFFFF),
      black = Color(0xFF000000),
      blue = Color(0xFF0088FF);
  const tints = {
    'blue': blue,
    'violet': Color(0xFF6A3FD0),
    'yellow': Color(0xFFFFD60A),
    'green': Color(0xFF1B5E20),
  };
  const words = ['Today', 'Places', 'You'];

  double contrast(List<int> a, List<int> b) {
    double lum(List<int> c) =>
        Color.fromARGB(255, c[0], c[1], c[2]).computeLuminance();
    final x = lum(a), y = lum(b);
    return (math.max(x, y) + .05) / (math.min(x, y) + .05);
  }

  List<int> bytes(Color c) => [
    for (final part in [c.r, c.g, c.b]) (part * 255).round(),
  ];

  Widget bar(String form, Color? tint, {Color? color}) {
    final tabs = [for (final word in words) GlassTab(label: word)];
    void chosen(int i) {}
    return KeyedSubtree(
      key: ValueKey((form, tint, color)),
      child: switch (form) {
        'rail' => GlassTabBar.rail(
          tabs: tabs,
          index: 1,
          onChanged: chosen,
          tint: tint,
          color: color,
        ),
        'strip' => GlassTabBar.strip(
          tabs: tabs,
          index: 1,
          onChanged: chosen,
          tint: tint,
          color: color,
        ),
        _ => GlassTabBar(
          tabs: tabs,
          index: 1,
          onChanged: chosen,
          tint: tint,
          color: color,
        ),
      },
    );
  }

  // The contrast of [word] with the glass just before it: the test's font fills the square of a letter.
  double of(WidgetTester t, Seen seen, String word) {
    final line = t.getRect(find.text(word).first),
        letter = t
            .renderObject<RenderParagraph>(find.text(word).first)
            .text
            .style!
            .fontSize!;
    return contrast(
      seen.colour(Offset(line.left + letter / 2, line.center.dy)),
      seen.colour(Offset(line.left - 3, line.center.dy)),
    );
  }

  for (final form in ['rail', 'strip', 'bar']) {
    for (final dark in [false, true]) {
      testWidgets(
        'the names of a $form read at 4.5:1 at every strength, ${dark ? 'dark' : 'light'}',
        (t) async {
          await ready(t, size: size);
          for (final MapEntry(key: name, value: tint) in tints.entries) {
            for (final a in [.08, .16, .3, .5, .8]) {
              await t.pumpWidget(
                stage(
                  bar(form, tint.withValues(alpha: a)),
                  color: dark ? black : white,
                  brightness: dark ? Brightness.dark : Brightness.light,
                  size: size,
                ),
              );
              await t.pumpAndSettle();
              final seen = await see(t);
              for (final word in words) {
                expect(
                  of(t, seen, word),
                  greaterThanOrEqualTo(4.5),
                  reason: '$word on $name at $a',
                );
              }
            }
          }
        },
      );
    }

    testWidgets(
      'a $form keeps the mark and the names of plain glass below half its tint\'s strength',
      (t) async {
        // A strip has its names twice, once in the chosen tab's colour.
        Iterable<Color?> inks(String word) => t
            .renderObjectList<RenderParagraph>(find.text(word))
            .map((name) => name.text.style!.color);
        await t.pumpWidget(stage(bar(form, null)));
        await t.pumpAndSettle();
        expect(inks('Today'), contains(black));
        for (final (a, plain) in [
          (.08, true),
          (.16, true),
          (.49, true),
          (.5, false),
          (1.0, false),
        ]) {
          await t.pumpWidget(stage(bar(form, blue.withValues(alpha: a))));
          await t.pumpAndSettle();
          final mark = t.widget<LensPane>(find.byType(LensPane));
          expect(mark.fill, plain ? isNull : isNotNull, reason: '$a');
          expect(mark.tinted, !plain, reason: '$a');
          if (plain) expect(inks('Today'), contains(black), reason: '$a');
        }
      },
    );
  }

  for (final photo in ['meadow', 'night', 'cliffs']) {
    testWidgets('a rail on a faint tint over a photo of $photo', (t) async {
      await ready(t, size: size);
      final image = MemoryImage(
        File('example/assets/$photo.jpg').readAsBytesSync(),
      );
      for (final MapEntry(key: name, value: tint) in tints.entries) {
        for (final a in [.08, .16, .3]) {
          Future<Seen> show({Color? color}) async {
            await t.pumpWidget(
              stage(
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Image(image: image, fit: BoxFit.cover),
                    ),
                    bar('rail', tint.withValues(alpha: a), color: color),
                  ],
                ),
                size: size,
              ),
            );
            await t.runAsync(
              () => precacheImage(image, t.element(find.byType(Image))),
            );
            await t.pumpAndSettle();
            return see(t);
          }

          final seen = await show(),
              // The same without the chosen name: the mark it lies on.
              under = await show(
                color: const Color(0x00000000),
              ),
              line = t.getRect(find.text('Places').first),
              name0 = Rect.fromCenter(
                center: line.center,
                width: line.width,
                height: line.height / 1.2,
              ).deflate(1);
          for (var y = name0.top; y < name0.bottom; y++) {
            for (var x = name0.left; x < name0.right; x++) {
              final p = Offset(x, y), mark = under.colour(p);
              expect(
                contrast(seen.colour(p), mark),
                // Over the darkest of a photo by day black itself has a little less than 4.5.
                greaterThanOrEqualTo(
                  math.min(4.5, contrast([0, 0, 0], mark) - .1),
                ),
                reason: '$name at $a',
              );
            }
          }
          for (final word in ['Today', 'You']) {
            expect(
              of(t, seen, word),
              greaterThanOrEqualTo(4.5),
              reason: '$word on $name at $a',
            );
          }
        }
      }
    });
  }

  testWidgets('buttons and chips go by it too', (t) async {
    Color ink(String word) => t
        .renderObject<RenderParagraph>(find.text(word).first)
        .text
        .style!
        .color!;
    for (final (tint, dark, words) in [
      (blue.withValues(alpha: .16), false, black),
      (blue.withValues(alpha: .16), true, white),
      (blue, false, white),
      (blue, true, white),
      (const Color(0x99FFD60A), true, black),
    ]) {
      await t.pumpWidget(
        stage(
          Column(
            key: ValueKey((tint, dark)),
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassButton(
                onPressed: () {},
                tint: tint,
                child: const Text('Save'),
              ),
              GlassButtonGroup(
                tint: tint,
                items: [
                  GlassBarItem(label: const Text('Go'), onPressed: () {}),
                ],
              ),
              GlassChip(
                label: const Text('Mine'),
                selected: true,
                onSelected: (_) {},
                tint: tint,
              ),
            ],
          ),
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
      );
      await t.pumpAndSettle();
      expect(ink('Save'), words, reason: '$tint, dark: $dark');
      expect(ink('Go'), words, reason: '$tint, dark: $dark');
      expect(
        t
            .renderObjectList<RenderParagraph>(find.text('Mine'))
            .last
            .text
            .style!
            .color,
        words,
        reason: '$tint, dark: $dark',
      );
    }
  });

  testWidgets('the chosen tab of an opaque bar has a mark in every colour', (
    t,
  ) async {
    for (final (tint, dark) in [
      // White reads on a lighter step of violet, black on one of yellow, and white on no lighter step of these blues and this orange.
      (tints['violet']!, false),
      (tints['yellow']!, false),
      (blue, true),
      (const Color(0xFF0A84FF), true),
      (const Color(0xFFE8590C), true),
    ]) {
      for (final form in ['rail', 'strip', 'bar']) {
        await t.pumpWidget(stage(bar(form, tint)));
        await t.pumpAndSettle();
        final mark = t.widget<LensPane>(find.byType(LensPane)).fill!;
        final names = t
            .renderObjectList<RenderParagraph>(find.text('Places'))
            .map((name) => name.text.style!.color!);
        expect(
          mark.computeLuminance(),
          dark
              ? lessThan(tint.computeLuminance() * .8)
              : greaterThan(tint.computeLuminance()),
          reason: '$tint, $form',
        );
        expect(
          names.map((ink) => contrast(bytes(ink), bytes(mark))),
          contains(greaterThanOrEqualTo(4.5)),
          reason: '$tint, $form',
        );
      }
    }
  });
}
