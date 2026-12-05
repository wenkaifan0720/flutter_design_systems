// The motion token a spring-driven part takes (RawMotionPolicy.springOf),
// and the deprecated dampingRatio and stiffness pairs it replaces: a pair
// still drives the part as before, and a token given wins over it.
// ignore_for_file: deprecated_member_use_from_same_package, the old pairs on purpose.
import 'dart:async' show unawaited;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// How long [spring] takes from rest at 0 to settle on 1, to a millisecond.
Duration _settling(SpringDescription spring) {
  final path = rawSpringSimulation(spring, from: 0, to: 1);
  var ms = 0;
  while (ms < 60000 && !path.isDone(ms / 1000)) {
    ms++;
  }
  return Duration(milliseconds: ms);
}

// The values a route's animation takes, a frame at a time, as it opens and
// as it closes.
Future<List<double>> _path(WidgetTester tester, PopupRoute<void> route) async {
  final key = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Navigator(
        key: key,
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          pageBuilder: (context, animation, secondary) => const SizedBox(),
        ),
      ),
    ),
  );
  final values = <double>[];
  unawaited(key.currentState!.push(route));
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    values.add(route.animation!.value);
  }
  key.currentState!.pop();
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    values.add(route.animation!.value);
  }
  await tester.pumpAndSettle();
  return values;
}

void main() {
  group('RawMotionPolicy.springOf', () {
    const policy = RawMotionPolicy();
    const spring = RawMotion.spring(dampingRatio: 0.6, stiffness: 900);

    test('a spring token runs as spatial or effects gives it', () {
      expect(
        policy.springOf(spring),
        _same(policy.spatial(dampingRatio: 0.6, stiffness: 900)),
      );
      const reduced = RawMotionPolicy(mode: RawMotionMode.reduced);
      expect(
        reduced.springOf(spring, effects: true),
        _same(reduced.effects(dampingRatio: 0.6, stiffness: 900)),
      );
    });

    test('a timed token runs as a critically damped spring that settles in '
        'about its duration', () {
      for (final ms in [150, 300, 600]) {
        final timed = RawMotion.timed(duration: Duration(milliseconds: ms));
        final settles = _settling(policy.springOf(timed)).inMilliseconds;
        expect(settles, inInclusiveRange(ms - 10, ms + 10), reason: '$ms ms');
      }
    });

    test('none, a zero duration and motion off land at once', () {
      const off = RawMotionPolicy(mode: RawMotionMode.off);
      for (final spring in [
        policy.springOf(RawMotion.none),
        policy.springOf(const RawMotion.timed(duration: Duration.zero)),
        off.springOf(spring),
      ]) {
        expect(_settling(spring), Duration.zero);
      }
    });
  });

  testWidgets('a route given the old pairs moves as one given the tokens', (
    tester,
  ) async {
    final old = await _path(
      tester,
      RawModalRoute<void>(
        dampingRatio: 0.5,
        stiffness: 900,
        closeStiffness: 2000,
        builder: (context, details) => const SizedBox(),
      ),
    );
    final tokens = await _path(
      tester,
      RawModalRoute<void>(
        motion: const RawMotion.spring(dampingRatio: 0.5, stiffness: 900),
        closeMotion: const RawMotion.spring(dampingRatio: 0.5, stiffness: 2000),
        builder: (context, details) => const SizedBox(),
      ),
    );
    expect(tokens, old);
  });

  testWidgets('a token given wins over the old pair', (tester) async {
    final both = await _path(
      tester,
      RawBottomSheetRoute<void>(
        motion: const RawMotion.timed(duration: Duration(milliseconds: 200)),
        dampingRatio: 0.3,
        stiffness: 100,
        builder: (context, details) => const SizedBox(height: 200),
      ),
    );
    final token = await _path(
      tester,
      RawBottomSheetRoute<void>(
        motion: const RawMotion.timed(duration: Duration(milliseconds: 200)),
        builder: (context, details) => const SizedBox(height: 200),
      ),
    );
    expect(both, token);
    expect(token[14], 1, reason: 'open within its 200 ms');
  });

  testWidgets('a tab controller given the old pair moves as one given the '
      'token', (tester) async {
    Future<List<double>> path(RawTabController controller) async {
      final values = <double>[];
      controller.animateTo(2);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        values.add(controller.animation.value);
      }
      controller.dispose();
      return values;
    }

    await tester.pumpWidget(const SizedBox());
    final old = await path(
      RawTabController(
        length: 3,
        vsync: tester,
        dampingRatio: 0.4,
        stiffness: 500,
      ),
    );
    final token = await path(
      RawTabController(
        length: 3,
        vsync: tester,
        motion: const RawMotion.spring(dampingRatio: 0.4, stiffness: 500),
      ),
    );
    expect(token, old);
    expect(
      old.reduce((a, b) => a > b ? a : b),
      greaterThan(2),
      reason: 'ζ 0.4 overshoots',
    );
  });
}

Matcher _same(SpringDescription spring) => isA<SpringDescription>()
    .having((s) => s.mass, 'mass', spring.mass)
    .having((s) => s.stiffness, 'stiffness', spring.stiffness)
    .having((s) => s.damping, 'damping', spring.damping);
