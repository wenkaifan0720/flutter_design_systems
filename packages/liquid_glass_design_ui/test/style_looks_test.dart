import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What tells the package's two styles apart at a glance: Ice is milky, in an even tone of its own; Soap bubble is a clear film whose colours
// show only along its rim, while it is pressed.
void main() {
  SceneBinding.instance;
  const middle = Offset(220, 240);

  // How coloured the screen is at [p]: how far apart the most and the least of its red, green and blue are.
  int chroma(Seen seen, Offset p) {
    final [r, g, b] = seen.colour(p);
    return math.max(r, math.max(g, b)) - math.min(r, math.min(g, b));
  }

  testWidgets(
    "Soap bubble's film shows along its rim only while it is pressed, and never on a large pane",
    (t) async {
      await ready(t);
      // The most colour anywhere on the glass and around it, and in the middle of its face.
      Future<({int anywhere, int inside})> colours(
        Size size, {
        required bool pressed,
      }) async {
        await t.pumpWidget(
          stage(
            Glass(
              key: UniqueKey(),
              touch: const GlassTouch(),
              child: SizedBox.fromSize(size: size),
            ),
            style: GlassStyle.soapBubble,
          ),
        );
        await t.pumpAndSettle();
        final finger = pressed ? await t.startGesture(middle) : null;
        await t.pump(const Duration(milliseconds: 16));
        final seen = await see(t, const Duration(milliseconds: 400));
        await finger?.up();
        await t.pumpAndSettle();
        var anywhere = 0, inside = 0;
        final half = size / 2 + const Offset(12, 12);
        for (var y = -half.height; y <= half.height; y++) {
          for (var x = -half.width; x <= half.width; x++) {
            anywhere = math.max(anywhere, chroma(seen, middle + Offset(x, y)));
          }
        }
        for (var y = -4.0; y <= 4; y++) {
          for (var x = -size.width / 4; x <= size.width / 4; x++) {
            inside = math.max(inside, chroma(seen, middle + Offset(x, y)));
          }
        }
        return (anywhere: anywhere, inside: inside);
      }

      final rest = await colours(const Size(160, 44), pressed: false);
      expect(rest.anywhere, lessThanOrEqualTo(3), reason: 'at rest: $rest');
      final held = await colours(const Size(160, 44), pressed: true);
      expect(held.anywhere, greaterThanOrEqualTo(20), reason: 'pressed: $held');
      expect(
        held.inside,
        lessThanOrEqualTo(3),
        reason: 'pressed, its middle: $held',
      );
      final large = await colours(const Size(200, 200), pressed: true);
      expect(
        large.anywhere,
        lessThanOrEqualTo(3),
        reason: 'a large pane, pressed: $large',
      );
    },
  );

  testWidgets(
    'nothing behind Ice keeps an edge, and its tone is its own: light by day, grey by night',
    (t) async {
      await ready(t);
      Future<({double spread, double mean})> over(
        GlassStyle style,
        Brightness brightness,
      ) async {
        await t.pumpWidget(
          stage(
            Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(child: CustomPaint(painter: _Stripes())),
                Glass(
                  key: UniqueKey(),
                  child: const SizedBox(width: 200, height: 64),
                ),
              ],
            ),
            brightness: brightness,
            style: style,
          ),
        );
        final seen = await see(t, const Duration(milliseconds: 100));
        var lo = 255.0, hi = 0.0, sum = 0.0;
        for (var x = -60; x <= 60; x++) {
          final y = seen.at(middle + Offset(x.toDouble(), 0));
          lo = math.min(lo, y);
          hi = math.max(hi, y);
          sum += y;
        }
        return (spread: hi - lo, mean: sum / 121);
      }

      for (final brightness in Brightness.values) {
        final standard = await over(GlassStyle.standard, brightness),
            ice = await over(GlassStyle.ice, brightness);
        final reason = '${brightness.name}: Default $standard, Ice $ice';
        expect(ice.spread, lessThan(standard.spread / 3), reason: reason);
        if (brightness == Brightness.light) {
          expect(ice.mean, greaterThan(200), reason: reason);
        } else {
          expect(ice.mean, inInclusiveRange(40, 140), reason: reason);
        }
      }
    },
  );
}

// Upright stripes 24 points wide, black and white.
class _Stripes extends CustomPainter {
  const _Stripes();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (var x = 0.0; x < size.width; x += 48) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 24, size.height),
        Paint()..color = const Color(0xFF000000),
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => false;
}
