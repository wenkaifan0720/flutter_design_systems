/// A test for `fullMaxRadius` of a design system's corner scale: it must limit
/// every control with full corners, and leave shapes that are always round.
///
/// ```dart
/// testRoundEnds(
///   app: (most, home) => PlannerCorners(
///     corners: RawCornerScale(fullMaxRadius: most),
///     child: PlannerApp(home: home),
///   ),
///   ends: {'a chip': () => PlannerChip(label: 'Draft', onPressed: () {})},
///   always: {'a switch': () => PlannerSwitch(value: true, onChanged: (_) {})},
/// );
/// ```
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/drawn_corners.dart';
import 'src/internal/opened.dart';

/// Tests that no round corner in a design system is larger than ui_core's
/// `RawCornerScale.fullMaxRadius`.
///
/// [app] puts a page in the design system's app, with this `fullMaxRadius` in
/// its theme; null doesn't change the theme.
///
/// [ends] builds the controls that are round because their corners are full,
/// such as buttons, chips and tags. [always] builds those that must stay round,
/// such as a radio button, a switch or an avatar.
///
/// It doesn't look at shapes less than 7 pixels wide or high, nor in [ends] at
/// those less than half as high as the control.
void testRoundEnds({
  required Widget Function(double? fullMaxRadius, Widget home) app,
  required Map<String, Widget Function()> ends,
  Map<String, Widget Function()> always = const {},
}) {
  const part = ValueKey<String>('ui_core_test round end');

  Future<List<DrawnCorner>> draw(
    WidgetTester tester,
    double? most,
    Widget Function() make,
  ) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      app(
        most,
        Center(
          child: SizedBox(
            width: 320,
            child: Center(
              child: KeyedSubtree(key: part, child: make()),
            ),
          ),
        ),
      ),
    );
    await restOf(tester);
    return drawnCorners(tester.renderObject(find.byKey(part)));
  }

  for (final MapEntry(key: name, value: make) in ends.entries) {
    testWidgets("$name has round ends up to its scale's fullMaxRadius", (
      tester,
    ) async {
      final own = await draw(tester, null, make);
      expect(
        own.where((c) => c.radius > c.rect.shortestSide / 2 - 1),
        isNotEmpty,
        reason: 'It has no round end to begin with.',
      );
      for (final most in [6.0, 0.0]) {
        final drawn = await draw(tester, most, make);
        final height = drawn.fold(0.0, (h, c) => math.max(h, c.rect.height));
        expect(
          [
            for (final c in drawn)
              // A path's corner is read to within 0.5. A border drawn outside
              // a round corner is rounder by its own width; outside a square
              // one it is square.
              if (c.rect.height >= height / 2 &&
                  c.radius > (most == 0 ? 0 : most + c.border) + 1)
                '${c.rect.width.toStringAsFixed(1)} x '
                    '${c.rect.height.toStringAsFixed(1)}: '
                    '${c.radius.toStringAsFixed(1)}',
          ],
          isEmpty,
          reason: 'With a fullMaxRadius of $most these are rounder.',
        );
      }
    });
  }

  for (final MapEntry(key: name, value: make) in always.entries) {
    testWidgets("$name keeps its shape whatever its scale's fullMaxRadius", (
      tester,
    ) async {
      final own = await draw(tester, null, make);
      expect(own, isNotEmpty);
      expect(await draw(tester, 6, make), own);
    });
  }
}
