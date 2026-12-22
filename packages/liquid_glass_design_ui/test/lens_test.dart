import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/lens.dart';
import 'package:flutter/widgets.dart';

const _feel = LensFeel(
  growth: Size(24, 15),
  squash: 1.2,
  follow: (rate: 29.5, damping: .86),
  go: (rate: 16.1, damping: .83),
  call: (rate: 17, damping: .89),
  rise: (rate: 26.8, damping: .99),
  fall: (rate: 23, damping: .99),
  swing: .0072,
  swings: (rate: 10.2, damping: .345),
  lag: .26,
  top: 880,
  stay: .21,
  clear: .012,
  fade: .1,
  trace: .31,
  rim: LensRim(
    reach: 36,
    back: 1.25,
    backReach: 4.7,
    step: 1,
    fringe: 9.3,
    side: .57,
    ends: .78,
  ),
);
const _room = LensRoom(
  size: Size(320, 32),
  rest: Size(102.7, 28),
  margin: 0,
  pitch: 320 / 3,
  count: 3,
  feel: _feel,
  rtl: false,
);

void main() {
  const frame = Duration(milliseconds: 8);

  Future<LensMotion> start(WidgetTester t) async {
    final motion = LensMotion(t)..settle(_room, 0);
    addTearDown(motion.dispose);
    return motion;
  }

  testWidgets('pulled fast it gets longer and flatter, and rests as it was', (
    t,
  ) async {
    final motion = await start(t), rest = motion.rect;
    motion.lift();
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    final held = motion.rect.size;
    // It is longest a fifth of a second after the pull began.
    for (var i = 0; i < 25; i++) {
      motion.follow(_room.middle(0) + 18.0 * i.clamp(0, 11));
      await t.pump(frame);
    }
    expect(motion.rect.width, greaterThan(held.width + 10));
    expect(motion.rect.height, lessThan(held.height - 4));
    motion
      ..go(_room.middle(0))
      ..drop();
    await t.pumpAndSettle(frame);
    expect(motion.rect, rectMoreOrLessEquals(rest));
    expect(motion.glass, 0);
  });

  testWidgets('touched again while its fill comes back, nothing jumps', (
    t,
  ) async {
    for (final wait in [40, 90, 160, 240]) {
      final motion = await start(t);
      motion.lift();
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      motion.drop();
      await t.pump(Duration(milliseconds: wait));
      motion.lift();
      var before = motion.glass;
      for (var i = 0; i < 40; i++) {
        await t.pump(frame);
        expect(
          (motion.glass - before).abs(),
          lessThan(.2),
          reason: 'after $wait ms, frame $i',
        );
        before = motion.glass;
      }
      expect(before, greaterThan(.97));
      motion.drop();
      await t.pumpAndSettle(frame);
    }
  });

  testWidgets(
    'called to a place it waits a moment, and called elsewhere on the way nothing jumps',
    (t) async {
      const feel = LensFeel(
        growth: Size(16, 16),
        squash: 1.45,
        sway: .8,
        follow: (rate: 29.5, damping: .86),
        go: (rate: 16.1, damping: .83),
        call: (rate: 21, damping: .87),
        wait: .02,
        jolt: .05,
        rise: (rate: 26.8, damping: .99),
        fall: (rate: 17, damping: .99),
        swing: .0072,
        swings: (rate: 10.2, damping: .345),
        lag: .26,
        top: 880,
        stay: .23,
        clear: .025,
        fade: 0,
        trace: .26,
        rim: LensRim(
          reach: 27,
          back: 2.2,
          backReach: 8.5,
          step: 2.2,
          fringe: 16.5,
          side: .3,
          ends: .7,
        ),
      );
      const room = LensRoom(
        size: Size(400, 54),
        rest: Size(109.75, 54),
        margin: 6.5,
        pitch: 96.75,
        count: 4,
        feel: feel,
        rtl: false,
      );
      for (final wait in [16, 64, 104, 160]) {
        final motion = LensMotion(t)..settle(room, 0), rest = motion.rect;
        motion
          ..lift()
          ..call(room.middle(3));
        await t.pump();
        await t.pump(frame);
        expect(
          motion.rect.center.dx,
          moreOrLessEquals(rest.center.dx, epsilon: .5),
        );
        for (var i = 8; i < wait; i += 8) {
          await t.pump(frame);
        }
        motion
          ..drop()
          ..lift()
          ..call(room.middle(1));
        var before = motion.rect, speed = 0.0;
        for (var i = 0; i < 60; i++) {
          await t.pump(frame);
          final now = motion.rect, step = now.width - before.width;
          expect(
            (step - speed).abs(),
            lessThan(2.5),
            reason: 'after $wait ms, frame $i',
          );
          before = now;
          speed = step;
        }
        motion
          ..go(room.middle(1))
          ..drop();
        await t.pumpAndSettle(frame);
        expect(
          motion.rect.center.dx,
          moreOrLessEquals(room.middle(1), epsilon: .01),
        );
        motion.dispose();
      }
    },
  );
}
