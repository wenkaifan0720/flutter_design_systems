import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart'
    show GlassShare, GlassShared;

import 'scene.dart';

void main() {
  SceneBinding.instance;

  const left = Offset(180, 240), right = Offset(260, 240);

  /// Two round pieces of glass, 8 points apart, that flow into each other.
  Widget pair() => Directionality(
    textDirection: TextDirection.ltr,
    child: GlassScope(
      child: ColoredBox(
        color: const Color(0xFF808080),
        child: GlassGroup(
          spacing: 24,
          child: Stack(
            children: [
              for (final at in [left, right])
                Positioned.fromRect(
                  rect: Rect.fromCircle(center: at, radius: 36),
                  child: const Glass(
                    shape: GlassShape.capsule(),
                    touch: GlassTouch(),
                    child: SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  testWidgets('a touched piece lights up within its own outline', (t) async {
    await ready(t);
    await t.pumpWidget(pair());
    final rest = await see(t);
    expect(
      rest.at(const Offset(220, 240)),
      closeTo(rest.at(left), 6),
      reason: 'the two are one',
    );
    final finger = await t.startGesture(left);
    final held = (await film(t, 40)).last;
    expect(held.at(left), greaterThan(rest.at(left) + 15));
    // It has grown to 224, and the line around the neck has moved with it.
    expect(held.at(const Offset(222, 240)), greaterThan(rest.at(left) + 15));
    for (final x in [227.0, 240.0, 260.0, 290.0]) {
      expect(
        held.at(Offset(x, 240)),
        closeTo(rest.at(Offset(x, 240)), 4),
        reason: 'at $x',
      );
    }
    expect(held.changed(rest).right, lessThan(245));
    await finger.up();
  });

  testWidgets(
    'the dark line around glass fades out in the neck between two pieces',
    (t) async {
      await ready(t);
      t.view
        ..devicePixelRatio = 3
        ..physicalSize = const Size(1320, 1440);
      const small = Rect.fromLTWH(60, 182, 36, 36),
          large = Rect.fromLTWH(104, 120, 160, 160);
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScope(
            child: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: GlassGroup(
                spacing: 40,
                child: Stack(
                  children: [
                    for (final (rect, radius) in [(small, 18.0), (large, 32.0)])
                      Positioned.fromRect(
                        rect: rect,
                        child: Glass(
                          brightness: Brightness.dark,
                          shape: GlassShape.rounded(radius),
                          child: const SizedBox.expand(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final seen = await see(t);
      double darkest(Rect r) => [
        for (var y = r.top * 3; y < r.bottom * 3; y++)
          for (var x = r.left * 3; x < r.right * 3; x++) seen.at(Offset(x, y)),
      ].reduce(math.min);
      final inside = seen.at(const Offset(190 * 3, 200 * 3));
      expect(
        darkest(const Rect.fromLTRB(55, 195, 65, 205)),
        lessThan(inside - 30),
        reason: 'a line at the side of the small piece',
      );
      for (final side in const [
        Rect.fromLTRB(92, 170, 102.5, 190),
        Rect.fromLTRB(92, 210, 102.5, 230),
      ]) {
        expect(
          darkest(side),
          greaterThan(inside - 12),
          reason: 'none in the neck',
        );
      }
    },
  );

  testWidgets('two touched pieces each have their own light', (t) async {
    await ready(t);
    await t.pumpWidget(pair());
    final rest = await see(t), first = await t.startGesture(left, pointer: 1);
    final one = (await film(t, 40)).last,
        second = await t.startGesture(right, pointer: 2);
    final both = await film(t, 40);
    for (final f in both) {
      expect(
        f.at(left),
        closeTo(one.at(left), 2),
        reason: 'the second finger takes nothing from the first',
      );
    }
    expect(both.last.at(right), closeTo(both.last.at(left), 2));
    await first.up();
    final after = await film(t, 90);
    expect(after.last.at(left), closeTo(rest.at(left), 2));
    expect(after.last.at(right), closeTo(one.at(left), 2));
    await second.up();
    expect((await film(t, 90)).last.at(right), closeTo(rest.at(right), 2));
  });

  testWidgets(
    'new glass flows out of its neighbours, what is further away fades in and joins then',
    (t) async {
      await ready(t);
      Widget row({required bool more}) => Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: ColoredBox(
            color: const Color(0xFF000000),
            child: GlassGroup(
              spacing: 40,
              child: Stack(
                children: [
                  for (var i = 0; i < 4; i++)
                    Positioned(
                      left: 80 + 60.0 * i,
                      top: 200,
                      child: Glass(
                        shown: more || i == 0,
                        child: const SizedBox(width: 48, height: 48),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      Offset middle(int i) => Offset(104 + 60.0 * i, 224);
      Offset between(int i) => Offset(134 + 60.0 * i, 224);
      await t.pumpWidget(row(more: false));
      await see(t);
      await t.pumpWidget(row(more: true));
      final seen = await film(t, 110), full = seen.last.at(middle(0));
      expect(seen.last.at(middle(3)), closeTo(full, 2));
      expect(
        seen.last.at(between(2)),
        closeTo(full, 8),
        reason: 'they end up joined',
      );
      // It comes evenly: at no moment does it take on the light of the others.
      for (var i = 1; i < seen.length; i++) {
        expect(
          seen[i].at(middle(3)) - seen[i - 1].at(middle(3)),
          inInclusiveRange(-3, full / 8),
          reason: 'in frame $i',
        );
      }
      for (final f in seen.where((f) => f.at(middle(3)) < full * .9)) {
        expect(
          f.at(between(2)),
          lessThan(40),
          reason: 'nothing joins it while it fades in',
        );
      }
      // The one before it has come out of the first, at full strength.
      expect(
        seen
            .where((f) => f.at(middle(2)) > 10 && f.at(middle(2)) < full * .8)
            .length,
        lessThan(4),
      );
      await t.pumpWidget(row(more: false));
      final gone = await film(t, 60);
      for (final f in gone.where((f) => f.at(middle(3)) < full * .9)) {
        expect(f.at(between(2)), lessThan(40));
      }
      expect(gone.last.at(middle(3)), lessThan(3));
    },
  );

  testWidgets('glass and what lies on it come and go apart, as a share says', (
    t,
  ) async {
    await ready(t);
    Widget pair(GlassShare? share) => Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: ColoredBox(
          color: const Color(0xFF808080),
          child: GlassGroup(
            spacing: 12,
            child: Stack(
              children: [
                for (final (at, share) in [(left, share), (right, null)])
                  Positioned.fromRect(
                    rect: Rect.fromCircle(center: at, radius: 28),
                    child: GlassShared(
                      share: share,
                      child: const Glass(
                        shape: GlassShape.capsule(),
                        child: Center(
                          child: SizedBox.square(
                            dimension: 10,
                            child: ColoredBox(color: Color(0xFF000000)),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    Future<(double, double, double)> shown(GlassShare? share) async {
      await t.pumpWidget(pair(share));
      final seen = await see(t);
      return (
        seen.at(left),
        seen.at(left + const Offset(0, 16)),
        seen.at(right + const Offset(0, 16)),
      );
    }

    // As measured before a group knew shares.
    final (words, glass, other) = await shown(null);
    expect(words, 0);
    expect(glass, closeTo(195, 1));
    expect(other, closeTo(195, 1));
    expect(await shown((glass: 1, words: 1)), (words, glass, other));
    final (stays, gone, same) = await shown((glass: 0, words: 1));
    expect(stays, words);
    expect(gone, closeTo(0x80, 1));
    expect(same, closeTo(other, 1));
    final (faint, half, _) = await shown((glass: .5, words: 0));
    expect(half, closeTo((glass + 0x80) / 2, 2));
    expect(faint, closeTo(half, 2));
  });
}
