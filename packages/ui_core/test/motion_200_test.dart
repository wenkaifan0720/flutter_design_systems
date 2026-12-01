// ui_core 2.0.0 step 5: RawMotion tokens and their drive, RawMotionScope's
// off switch (the stricter of an app's mode and the reader's Reduce
// Motion), RawMotionPolicy(mode:), RawStyle.motion, and the parts that move
// on them: the carousel's turn and the shell's branch change.
import 'dart:async' show unawaited;

import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// SpringDescription has no ==: its three numbers.
Matcher _isSpring(SpringDescription expected) => isA<SpringDescription>()
    .having((s) => s.mass, 'mass', expected.mass)
    .having((s) => s.stiffness, 'stiffness', expected.stiffness)
    .having((s) => s.damping, 'damping', expected.damping);

Widget _off(BuildContext context, Widget? navigator) =>
    RawMotionScope(mode: RawMotionMode.off, child: navigator!);

// A controller on the test's vsync, disposed after the test.
AnimationController _controller(WidgetTester tester, {double value = 0}) {
  final c = AnimationController(vsync: tester, value: value);
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('RawMotion', () {
    test('tokens compare by value', () {
      expect(
        const RawMotion.spring(dampingRatio: 0.8, stiffness: 1400),
        const RawSpringMotion(dampingRatio: 0.8, stiffness: 1400),
      );
      expect(
        const RawMotion.timed(duration: Duration(milliseconds: 150)),
        const RawTimedMotion(duration: Duration(milliseconds: 150)),
      );
      expect(RawMotion.none, isA<RawNoMotion>());
      expect(
        const RawMotion.spring(dampingRatio: 0.8, stiffness: 1400).hashCode,
        const RawSpringMotion(dampingRatio: 0.8, stiffness: 1400).hashCode,
      );
      expect(
        const RawMotion.spring(dampingRatio: 0.8, stiffness: 1400),
        isNot(const RawMotion.spring(dampingRatio: 0.8, stiffness: 1500)),
      );
    });

    test("Flutter's AnimationStyle maps to a token", () {
      expect(
        RawMotion.fromAnimationStyle(AnimationStyle.noAnimation),
        RawMotion.none,
      );
      expect(
        RawMotion.fromAnimationStyle(
          const AnimationStyle(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            reverseDuration: Duration(milliseconds: 100),
          ),
        ),
        const RawMotion.timed(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          reverseDuration: Duration(milliseconds: 100),
        ),
      );
      expect(
        RawMotion.fromAnimationStyle(const AnimationStyle()),
        const RawMotion.timed(duration: Duration(milliseconds: 200)),
      );
      final style = const RawTimedMotion(
        duration: Duration(milliseconds: 120),
        curve: Curves.linear,
      ).style;
      expect(style.duration, const Duration(milliseconds: 120));
      expect(style.curve, Curves.linear);
      expect(
        const RawSpringMotion(dampingRatio: 1, stiffness: 400).spring,
        _isSpring(rawSpring(dampingRatio: 1, stiffness: 400)),
      );
    });

    test('lerp blends like with like and steps otherwise', () {
      const soft = RawMotion.spring(dampingRatio: 0.6, stiffness: 400);
      const firm = RawMotion.spring(dampingRatio: 1, stiffness: 800);
      expect(
        RawMotion.lerp(soft, firm, 0.5),
        const RawMotion.spring(dampingRatio: 0.8, stiffness: 600),
      );
      const quick = RawMotion.timed(
        duration: Duration(milliseconds: 100),
        curve: Curves.linear,
      );
      const slow = RawMotion.timed(duration: Duration(milliseconds: 300));
      final mid = RawMotion.lerp(quick, slow, 0.25)! as RawTimedMotion;
      expect(mid.duration, const Duration(milliseconds: 150));
      expect(mid.curve, Curves.linear);
      expect(RawMotion.lerp(quick, soft, 0.4), quick);
      expect(RawMotion.lerp(quick, soft, 0.6), soft);
      expect(RawMotion.lerp(null, soft, 0.6), soft);
      expect(RawMotion.lerp(null, null, 0.6), isNull);
      // A curve past either end keeps a spring a spring and a time a time.
      final past = RawMotion.lerp(soft, firm, -2)! as RawSpringMotion;
      expect(past.dampingRatio, 0.6);
      expect(past.stiffness, 400);
      final early = RawMotion.lerp(quick, slow, -1)! as RawTimedMotion;
      expect(early.duration, Duration.zero);
    });

    test('diagnostics name the token', () {
      expect(
        const RawMotion.spring(
          dampingRatio: 0.8,
          stiffness: 1400,
        ).toDiagnosticsNode().toStringDeep(),
        allOf(contains('dampingRatio: 0.8'), contains('stiffness: 1400.0')),
      );
      expect(
        const RawMotion.timed(duration: Duration(milliseconds: 150))
            .toDiagnosticsNode()
            .toStringDeep(),
        contains('duration: 0:00:00.150000'),
      );
    });
  });

  group('RawMotion.drive', () {
    testWidgets('a timed token runs its curve over its duration', (
      tester,
    ) async {
      final c = _controller(tester);
      unawaited(
        const RawMotion.timed(
          duration: Duration(milliseconds: 200),
          curve: Curves.easeIn,
        ).drive(c, 1),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.value, closeTo(Curves.easeIn.transform(0.5), 1e-9));
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.value, 1);
      await tester.pumpAndSettle();
      expect(c.status, AnimationStatus.completed);
    });

    testWidgets('back, it runs the reverse time and ends dismissed', (
      tester,
    ) async {
      final c = _controller(tester, value: 1);
      unawaited(
        const RawMotion.timed(
          duration: Duration(milliseconds: 200),
          reverseDuration: Duration(milliseconds: 100),
          curve: Curves.linear,
        ).drive(c, 0),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(c.value, closeTo(0.5, 1e-9));
      await tester.pump(const Duration(milliseconds: 50));
      expect(c.value, 0);
      await tester.pumpAndSettle();
      expect(c.status, AnimationStatus.dismissed);
    });

    testWidgets('part of a travel takes its share of the time', (tester) async {
      final c = _controller(tester, value: 0.5);
      unawaited(
        const RawMotion.timed(
          duration: Duration(milliseconds: 200),
          curve: Curves.linear,
        ).drive(c, 1),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.value, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('reduced: a move keeps its time without overshoot; an '
        'effect ends within 150 ms', (tester) async {
      final c = _controller(tester);
      const bouncy = RawMotion.timed(
        duration: Duration(milliseconds: 400),
        curve: Curves.elasticOut,
      );
      unawaited(bouncy.drive(c, 1, mode: RawMotionMode.reduced));
      await tester.pump();
      var most = 0.0;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        most = c.value > most ? c.value : most;
      }
      expect(most, lessThanOrEqualTo(1));
      expect(c.value, 1);
      final fade = _controller(tester);
      unawaited(
        bouncy.drive(fade, 1, mode: RawMotionMode.reduced, effects: true),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(fade.value, 1);
      // In full, the elastic curve overshoots.
      final full = _controller(tester);
      final unbounded = AnimationController.unbounded(vsync: tester);
      addTearDown(unbounded.dispose);
      unawaited(bouncy.drive(unbounded, 1));
      await tester.pump();
      var over = 0.0;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        over = unbounded.value > over ? unbounded.value : over;
      }
      expect(over, greaterThan(1));
      expect(full.value, 0);
      await tester.pumpAndSettle();
    });

    testWidgets('a spring runs as springTo does, keeping the velocity', (
      tester,
    ) async {
      const token = RawMotion.spring(dampingRatio: 0.7, stiffness: 300);
      final a = AnimationController.unbounded(vsync: tester);
      final b = AnimationController.unbounded(vsync: tester);
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      unawaited(token.drive(a, 1));
      unawaited(b.springTo(1, rawSpring(dampingRatio: 0.7, stiffness: 300)));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(a.value, b.value);
      }
      await tester.pumpAndSettle();
      expect(a.value, 1);
    });

    testWidgets('none, or mode off, lands at once', (tester) async {
      for (final (motion, mode) in [
        (RawMotion.none, RawMotionMode.full),
        (
          const RawMotion.timed(duration: Duration(seconds: 1)),
          RawMotionMode.off,
        ),
        (
          const RawMotion.spring(dampingRatio: 0.5, stiffness: 100),
          RawMotionMode.off,
        ),
      ]) {
        final c = _controller(tester);
        var done = false;
        unawaited(motion.drive(c, 1, mode: mode).then((_) => done = true));
        expect(c.value, 1, reason: '$motion $mode');
        expect(c.status, AnimationStatus.completed);
        await tester.pump();
        expect(done, isTrue);
        expect(c.isAnimating, isFalse);
      }
    });

    testWidgets('a controller at rest on its target stays as it was', (
      tester,
    ) async {
      final c = _controller(tester);
      var changes = 0;
      c.addStatusListener((_) => changes++);
      await const RawMotion.spring(dampingRatio: 1, stiffness: 400).drive(c, 0);
      await tester.pump(const Duration(milliseconds: 16));
      expect(changes, 0);
      expect(c.status, AnimationStatus.dismissed);
    });
  });

  group('RawMotion.durationOf and curveOf', () {
    // How long drive runs [motion] from 0 to 1 under [mode], to a
    // millisecond, and the controller's value at each millisecond.
    Future<(Duration, List<double>)> driven(
      WidgetTester tester,
      RawMotion motion, {
      RawMotionMode mode = RawMotionMode.full,
    }) async {
      final c = AnimationController.unbounded(vsync: tester);
      addTearDown(c.dispose);
      unawaited(motion.drive(c, 1, mode: mode));
      await tester.pump();
      final values = <double>[c.value];
      var ms = 0;
      while (c.isAnimating) {
        await tester.pump(const Duration(milliseconds: 1));
        ms++;
        values.add(c.value);
      }
      return (Duration(milliseconds: ms), values);
    }

    testWidgets("a spring gives its settling time, and its own path as the "
        "curve: a part that animates by time moves as drive does", (
      tester,
    ) async {
      for (final (spring, mode) in [
        (
          const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
          RawMotionMode.full,
        ),
        (
          const RawMotion.spring(dampingRatio: 0.6, stiffness: 800),
          RawMotionMode.full,
        ),
        (
          const RawMotion.spring(dampingRatio: 0.6, stiffness: 800),
          RawMotionMode.reduced,
        ),
      ]) {
        final (time, values) = await driven(tester, spring, mode: mode);
        final duration = RawMotion.durationOf(spring, mode: mode);
        final curve = RawMotion.curveOf(spring, mode: mode);
        expect(duration, time, reason: '$spring $mode');
        final ms = duration.inMilliseconds;
        for (var i = 0; i <= ms; i += 7) {
          expect(
            curve.transform(i / ms),
            closeTo(values[i], 1e-9),
            reason: '$spring $mode at $i ms',
          );
        }
        expect(curve.transform(1), 1);
        // The same spring gives an equal curve.
        expect(RawMotion.curveOf(spring, mode: mode), curve);
      }
      // Underdamped, its path overshoots; reduced, it is critically damped
      // at the same stiffness, so it takes the same time as ζ = 1.
      const bouncy = RawMotion.spring(dampingRatio: 0.6, stiffness: 800);
      final path = RawMotion.curveOf(bouncy);
      final most = [for (var i = 0; i <= 100; i++) path.transform(i / 100)]
          .reduce((a, b) => a > b ? a : b);
      expect(most, greaterThan(1.05));
      expect(
        RawMotion.durationOf(bouncy, mode: RawMotionMode.reduced),
        RawMotion.durationOf(
          const RawMotion.spring(dampingRatio: 1, stiffness: 800),
        ),
      );
      expect(
        RawMotion.curveOf(bouncy, mode: RawMotionMode.reduced),
        RawMotion.curveOf(
          const RawMotion.spring(dampingRatio: 1, stiffness: 800),
        ),
      );
      // An effect, reduced, runs at no less than the policy's stiffness.
      expect(
        RawMotion.durationOf(
          const RawMotion.spring(dampingRatio: 1, stiffness: 400),
          mode: RawMotionMode.reduced,
          effects: true,
        ),
        RawMotion.durationOf(
          const RawMotion.spring(
            dampingRatio: 1,
            stiffness: RawMotionPolicy.reducedEffectsStiffness,
          ),
        ),
      );
    });

    test('a timed token gives its duration and curve; reduced, an effect '
        'ends within 150 ms and a move does not overshoot', () {
      const fade = RawMotion.timed(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        reverseDuration: Duration(milliseconds: 100),
      );
      expect(RawMotion.durationOf(fade), const Duration(milliseconds: 300));
      expect(RawMotion.curveOf(fade), Curves.easeOutBack);
      expect(
        RawMotion.durationOf(fade, mode: RawMotionMode.reduced),
        const Duration(milliseconds: 300),
      );
      expect(
        RawMotion.curveOf(fade, mode: RawMotionMode.reduced),
        Curves.easeInOut,
      );
      expect(
        RawMotion.durationOf(fade, mode: RawMotionMode.reduced, effects: true),
        const Duration(milliseconds: 150),
      );
      expect(
        RawMotion.curveOf(fade, mode: RawMotionMode.reduced, effects: true),
        Curves.easeOutBack,
      );
      const quick = RawMotion.timed(
        duration: Duration(milliseconds: 90),
        curve: Curves.easeIn,
      );
      expect(
        RawMotion.durationOf(quick, mode: RawMotionMode.reduced, effects: true),
        const Duration(milliseconds: 90),
      );
      expect(
        RawMotion.curveOf(quick, mode: RawMotionMode.reduced),
        Curves.easeIn,
      );
    });

    test('none, or motion off, lands at once', () {
      for (final (motion, mode) in [
        (RawMotion.none, RawMotionMode.full),
        (RawMotion.none, RawMotionMode.reduced),
        (
          const RawMotion.timed(duration: Duration(seconds: 1)),
          RawMotionMode.off,
        ),
        (
          const RawMotion.spring(dampingRatio: 0.5, stiffness: 100),
          RawMotionMode.off,
        ),
      ]) {
        expect(
          RawMotion.durationOf(motion, mode: mode),
          Duration.zero,
          reason: '$motion $mode',
        );
        expect(RawMotion.curveOf(motion, mode: mode), Curves.linear);
      }
    });
  });

  group('RawMotionScope', () {
    Future<RawMotionMode> modeUnder(
      WidgetTester tester, {
      RawMotionMode? app,
      bool reader = false,
    }) async {
      late RawMotionMode mode;
      late bool reduced;
      Widget probe = Builder(
        builder: (context) {
          mode = RawMotionScope.of(context);
          reduced = rawReduceMotionOf(context);
          return const SizedBox();
        },
      );
      if (app != null) probe = RawMotionScope(mode: app, child: probe);
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reader),
          child: probe,
        ),
      );
      expect(reduced, mode != RawMotionMode.full);
      return mode;
    }

    testWidgets('the stricter of the app and the reader holds', (tester) async {
      expect(await modeUnder(tester), RawMotionMode.full);
      expect(
        await modeUnder(tester, app: RawMotionMode.off),
        RawMotionMode.off,
      );
      expect(
        await modeUnder(tester, app: RawMotionMode.reduced),
        RawMotionMode.reduced,
      );
      expect(await modeUnder(tester, reader: true), RawMotionMode.reduced);
      expect(
        await modeUnder(tester, app: RawMotionMode.full, reader: true),
        RawMotionMode.reduced,
        reason: "an app's full never undoes the reader's Reduce Motion",
      );
      expect(
        await modeUnder(tester, app: RawMotionMode.off, reader: true),
        RawMotionMode.off,
      );
    });

    testWidgets("iOS's Reduce Motion counts as the reader's", (tester) async {
      iosReduceMotion(tester);
      expect(await modeUnder(tester), RawMotionMode.reduced);
    });

    test('notifies when its mode changes; diagnostics name it', () {
      const a = RawMotionScope(mode: RawMotionMode.off, child: SizedBox());
      expect(
        a.updateShouldNotify(
          const RawMotionScope(mode: RawMotionMode.off, child: SizedBox()),
        ),
        isFalse,
      );
      expect(
        a.updateShouldNotify(
          const RawMotionScope(mode: RawMotionMode.full, child: SizedBox()),
        ),
        isTrue,
      );
      expect(a.toStringShallow(), contains('off'));
    });
  });

  group('RawMotionPolicy(mode:)', () {
    test('full and reduced as in 1.x; off lands at once', () {
      const full = RawMotionPolicy();
      const reduced = RawMotionPolicy(mode: RawMotionMode.reduced);
      const off = RawMotionPolicy(mode: RawMotionMode.off);
      expect(full.reduceMotion, isFalse);
      expect(reduced.reduceMotion, isTrue);
      expect(off.reduceMotion, isTrue);
      expect(
        full.spatial(dampingRatio: 0.5, stiffness: 300),
        _isSpring(rawSpring(dampingRatio: 0.5, stiffness: 300)),
      );
      expect(
        reduced.spatial(dampingRatio: 0.5, stiffness: 300),
        _isSpring(rawSpring(dampingRatio: 1, stiffness: 300)),
      );
      expect(
        reduced.effects(dampingRatio: 0.5, stiffness: 300),
        _isSpring(
          rawSpring(
            dampingRatio: 1,
            stiffness: RawMotionPolicy.reducedEffectsStiffness,
          ),
        ),
      );
      for (final spring in [
        off.spatial(dampingRatio: 0.5, stiffness: 300),
        off.effects(dampingRatio: 0.5, stiffness: 300),
      ]) {
        final simulation = rawSpringSimulation(spring, from: 0, to: 1);
        expect(simulation.x(0), 1);
        expect(simulation.isDone(0), isTrue);
        // Flutter's own physics on it land within a frame.
        expect(SpringSimulation(spring, 0, 1, 0).x(1 / 60), closeTo(1, 1e-9));
      }
      expect(off, const RawMotionPolicy(mode: RawMotionMode.off));
      expect(off, isNot(reduced));
    });

    testWidgets('of reads the scope', (tester) async {
      late RawMotionPolicy policy;
      await tester.pumpWidget(
        RawMotionScope(
          mode: RawMotionMode.off,
          child: Builder(
            builder: (context) {
              policy = RawMotionPolicy.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(policy.mode, RawMotionMode.off);
    });
  });

  group('RawStyle.motion', () {
    const spring = RawMotion.spring(dampingRatio: 0.8, stiffness: 1400);
    const timed = RawMotion.timed(duration: Duration(milliseconds: 100));

    test('copies, merges, lerps, compares and layers', () {
      const style = RawStyle(motion: spring);
      expect(style.copyWith(motion: timed).motion, timed);
      expect(const RawStyle().merge(style).motion, spring);
      expect(style.merge(const RawStyle(motion: timed)).motion, spring);
      expect(
        RawStyle.lerp(
          const RawStyle(
            motion: RawMotion.spring(dampingRatio: 0.6, stiffness: 1000),
          ),
          style,
          0.5,
        )!.motion,
        const RawMotion.spring(dampingRatio: 0.7, stiffness: 1200),
      );
      expect(style, const RawStyle(motion: spring));
      expect(style, isNot(const RawStyle(motion: timed)));
      expect(RawStyle.layered(const [RawStyle(), style]).motion, spring);
      expect(
        const RawStyleOf([null, RawStyle(motion: timed), style], {}).motion,
        timed,
      );
      expect(const RawStyleOf([style], {}).freeze().motion, spring);
      expect(style.toString(), contains('motion'));
    });
  });

  group('parts', () {
    RawCarouselDetails? controls;

    Future<void> carousel(
      WidgetTester tester,
      RawMotion motion, {
      RawMotionMode? mode,
    }) async {
      // A fresh carousel each time, on its first slide.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              height: 200,
              child: RawCarousel(
                itemCount: 3,
                motion: motion,
                itemBuilder: (context, i) => Center(child: Text('slide $i')),
                layoutBuilder: (context, viewport, details) {
                  controls = details;
                  return Column(
                    children: [
                      Expanded(child: viewport),
                      GestureDetector(
                        onTap: details.next,
                        child: const Text('next'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          wrap: mode == null
              ? null
              : (context, navigator) =>
                    RawMotionScope(mode: mode, child: navigator!),
        ),
      );
    }

    double at() => controls!.position.value;

    Future<void> next(WidgetTester tester) async {
      await tester.tap(find.text('next'));
      await tester.pump();
    }

    testWidgets("a carousel turns on its motion: none, none under an app's "
        "off, a time's, a spring's", (tester) async {
      await carousel(tester, RawMotion.none);
      await next(tester);
      expect(at(), 1, reason: 'none lands at once');

      await carousel(
        tester,
        const RawMotion.timed(duration: Duration(seconds: 1)),
        mode: RawMotionMode.off,
      );
      await next(tester);
      expect(at(), 1, reason: 'off lands at once');

      await carousel(
        tester,
        const RawMotion.timed(
          duration: Duration(milliseconds: 400),
          curve: Curves.linear,
        ),
      );
      await next(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(at(), closeTo(0.5, 0.01));
      await tester.pumpAndSettle();
      expect(at(), 1);

      await carousel(
        tester,
        const RawMotion.spring(dampingRatio: 1, stiffness: 300),
      );
      await next(tester);
      await tester.pump(const Duration(milliseconds: 50));
      expect(at(), allOf(greaterThan(0), lessThan(1)));
      await tester.pumpAndSettle();
      expect(at(), closeTo(1, 1e-6));
    });

    testWidgets("a dialog route opens and closes at once under an app's off", (
      tester,
    ) async {
      await tester.pumpWidget(harness(const SizedBox.expand(), wrap: _off));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      final route = RawModalDialogRoute<void>(
        builder: (context, details) => const Center(child: Text('dialog')),
      );
      unawaited(navigator.push(route));
      await tester.pump();
      await tester.pump();
      expect(route.animation!.status, AnimationStatus.completed);
      navigator.pop();
      await tester.pump();
      await tester.pump();
      expect(route.animation!.status, AnimationStatus.dismissed);
    });

    test('timeDilation is left alone', () {
      expect(timeDilation, 1);
    });
  });
}
