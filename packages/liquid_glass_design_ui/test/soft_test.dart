import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/soft.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  final few = Soft.few;
  tearDown(() => Soft.few = few);

  // How many pixels to each side Skia reads for a blur, and which of its shaders does: one for each of these ends, one for all beyond.
  int? shader(double sigma) {
    final reach = (3 * sigma).ceil();
    if (reach == 0) return null;
    return const [
      1,
      2,
      3,
      7,
      11,
    ].firstWhere((most) => reach <= most, orElse: () => 12);
  }

  test('soft: a blur that clears goes through two shaders, not six', () {
    Set<int?> met() => {
      for (var sigma = 12.0; sigma > 0; sigma -= .01)
        shader(Soft.pixels(sigma)),
    };
    Soft.few = false;
    expect(met(), hasLength(6));
    Soft.few = true;
    expect(met(), {null, 7, 12});
  });

  test('soft: it is never far from what was asked for, and never grows as it clears', () {
    Soft.few = true;
    var last = double.infinity;
    for (var sigma = 12.0; sigma > 0; sigma -= .01) {
      final it = Soft.pixels(sigma);
      expect((it - sigma).abs(), lessThan(.7), reason: '$sigma');
      expect(it, lessThanOrEqualTo(math.max(last, sigma)));
      last = it;
    }
  });

  testWidgets('soft: it goes by the pixels of the screen', (t) async {
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    Soft.few = true;
    // One and a half points are four and a half pixels; half as large, two and a quarter.
    expect(Soft.points(1.5), 1.5);
    expect(Soft.points(1.5, .5), moreOrLessEquals(1.5));
    expect(Soft.points(.1), 0);
    expect(Soft.points(.3), moreOrLessEquals(1.02 / 3));
  });

  test(
    'soft: a smaller picture is without a blur of less than half a pixel',
    () {
      Soft.few = true;
      final half = Soft.filter(.5);
      // One and a half pixels, three quarters, and three eighths.
      expect(Soft.on(3, half), same(half));
      expect(Soft.on(1.5, half), Soft.filter(1.02 / 1.5));
      expect(Soft.on(.75, half), isNull);
      // What is drawn at half its size is as much less blurred.
      expect(Soft.on(1.5, Soft.filter(.5, .5)), isNull);
      // Nobody but the app knows how strong its own filters are.
      final other = ui.ImageFilter.blur(sigmaX: .1, sigmaY: .1);
      expect(Soft.on(.75, other), same(other));
    },
  );

  testWidgets('soft: glass sees what is as good as sharp where it is', (
    t,
  ) async {
    await ready(t);
    Future<Seen> seen({required bool few}) async {
      Soft.few = few;
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        stage(
          Stack(
            children: [
              Positioned(
                left: 90,
                top: 60,
                width: 120,
                height: 40,
                child: ImageFiltered(
                  imageFilter: Soft.filter(.1),
                  child: const ColoredBox(color: Color(0xFF3060E0)),
                ),
              ),
              const Positioned(
                left: 20,
                top: 40,
                width: 300,
                height: 80,
                child: Glass(child: SizedBox.expand()),
              ),
            ],
          ),
          color: const Color(0xFFE0E0E0),
        ),
      );
      return see(t, const Duration(milliseconds: 500));
    }

    final asked = await seen(few: false), kept = await seen(few: true);
    expect(kept.changed(asked, by: 3), Rect.zero);
  });

  test('soft: apps for phones and desktops blur as asked', () {
    expect(Soft.few, isFalse);
    for (final sigma in [.1, .3, 1.1, 3.0]) {
      expect(Soft.points(sigma), sigma);
      expect(Soft.pixels(sigma), sigma);
    }
  });
}
