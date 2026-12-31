// A clip that the web engine always cuts the same way.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/steady_round.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  tearDown(() => debugSteadyRounds = false);

  Widget app(Widget clip) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: SizedBox(width: 120, height: 44, child: clip)),
  );

  const box = Rect.fromLTWH(0, 0, 120, 44);

  testWidgets('its corners differ by a hair in a browser', (tester) async {
    debugSteadyRounds = true;
    for (final (radius, drawn) in [(18.0, 18.0), (22.0, 22.0), (99.0, 22.0)]) {
      await tester.pumpWidget(
        app(
          RawClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: const Text('Shown'),
          ),
        ),
      );
      // Round ends leave a hair between their corners.
      final high = math.min(drawn, 22 - 1 / 1024);
      final full = Radius.elliptical(drawn, high);
      final less = Radius.elliptical(drawn - 1 / 512, high);
      expect(
        find.byType(RawClipRRect),
        paints..clipRRect(
          rrect: RRect.fromRectAndCorners(
            box,
            topLeft: full,
            topRight: less,
            bottomLeft: full,
            bottomRight: less,
          ),
        ),
      );
    }
  });

  testWidgets('it is a ClipRRect everywhere else', (tester) async {
    const corners = BorderRadius.all(Radius.circular(18));
    for (final clip in const [
      RawClipRRect(borderRadius: corners, child: Text('Shown')),
      ClipRRect(borderRadius: corners, child: Text('Shown')),
    ]) {
      await tester.pumpWidget(app(clip));
      expect(
        find.byWidget(clip),
        paints..clipRRect(rrect: corners.toRRect(box)),
      );
    }
  });

  testWidgets('a corner of it can be pressed', (tester) async {
    debugSteadyRounds = true;
    var pressed = 0;
    await tester.pumpWidget(
      app(
        RawClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => pressed++,
          ),
        ),
      ),
    );
    await tester.tapAt(
      tester.getTopLeft(find.byType(RawClipRRect)) + const Offset(1, 1),
    );
    expect(pressed, 1);
  });

  test('corners that differ by a rounding error count as equal', () {
    debugSteadyRounds = true;
    const hair = 1e-6;
    final summed = RRect.fromRectAndCorners(
      box,
      topLeft: const Radius.circular(18),
      topRight: const Radius.elliptical(18 + hair, 18 - hair),
      bottomLeft: const Radius.elliptical(18 - hair, 18),
      bottomRight: const Radius.elliptical(18, 18 + hair),
    );
    expect(
      RawClipRRect.outlineOf(summed),
      RawClipRRect.outlineOf(
        RRect.fromRectAndRadius(box, const Radius.circular(18)),
      ),
    );
  });

  test('square and uneven corners stay as they are', () {
    debugSteadyRounds = true;
    for (final corners in const [
      BorderRadius.zero,
      BorderRadius.vertical(top: Radius.circular(18)),
      BorderRadius.horizontal(
        left: Radius.circular(18),
        right: Radius.circular(6),
      ),
    ]) {
      expect(steadyRound(corners.toRRect(box)), corners.toRRect(box));
    }
  });
}
