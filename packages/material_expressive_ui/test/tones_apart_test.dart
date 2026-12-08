// Every palette keeps its error apart from its primary, and its tags'
// fills apart from one another, by day and by night: apart means a
// CIEDE2000 difference of 10 or more, with 15° of hue between them under
// 15. Ember's error is a crimson (its burnt orange stood beside Material's
// red) and grove's success green is its own, not turned onto the seed.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palette_fixtures.dart';
import 'support/plain_page.dart';

// CIE Lab (D65) and CIEDE2000, so a pair is told apart as a reader tells it: by the difference, and by the hue.
List<double> _lab(Color c) {
  double lin(double v) =>
      v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
  final r = lin(c.r), g = lin(c.g), b = lin(c.b);
  final x = (.4124564 * r + .3575761 * g + .1804375 * b) / .95047;
  final y = .2126729 * r + .7151522 * g + .072175 * b;
  final z = (.0193339 * r + .119192 * g + .9503041 * b) / 1.08883;
  double f(double t) => t > 216 / 24389
      ? math.pow(t, 1 / 3).toDouble()
      : (24389 / 27 * t + 16) / 116;
  return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
}

double _hue(double a, double b) {
  if (a == 0 && b == 0) return 0;
  final h = math.atan2(b, a) * 180 / math.pi;
  return h < 0 ? h + 360 : h;
}

double _deltaE(Color p, Color q) {
  const rad = math.pi / 180;
  final [l1, a1, b1] = _lab(p);
  final [l2, a2, b2] = _lab(q);
  final c7 = math.pow(
    (math.sqrt(a1 * a1 + b1 * b1) + math.sqrt(a2 * a2 + b2 * b2)) / 2,
    7,
  );
  final g = .5 * (1 - math.sqrt(c7 / (c7 + math.pow(25, 7))));
  final a1p = (1 + g) * a1, a2p = (1 + g) * a2;
  final c1 = math.sqrt(a1p * a1p + b1 * b1),
      c2 = math.sqrt(a2p * a2p + b2 * b2);
  final h1 = _hue(a1p, b1), h2 = _hue(a2p, b2);
  var dh = 0.0;
  if (c1 * c2 != 0) {
    dh = h2 - h1;
    if (dh > 180) dh -= 360;
    if (dh < -180) dh += 360;
  }
  final dH = 2 * math.sqrt(c1 * c2) * math.sin(dh * rad / 2);
  final lb = (l1 + l2) / 2, cb = (c1 + c2) / 2;
  var hb = h1 + h2;
  if (c1 * c2 != 0) {
    if ((h1 - h2).abs() > 180) hb += hb < 360 ? 360 : -360;
    hb /= 2;
  }
  final t =
      1 -
      .17 * math.cos((hb - 30) * rad) +
      .24 * math.cos(2 * hb * rad) +
      .32 * math.cos((3 * hb + 6) * rad) -
      .2 * math.cos((4 * hb - 63) * rad);
  final dTh = 30 * math.exp(-math.pow((hb - 275) / 25, 2));
  final cb7 = math.pow(cb, 7);
  final rc = 2 * math.sqrt(cb7 / (cb7 + math.pow(25, 7)));
  final sl =
      1 + .015 * math.pow(lb - 50, 2) / math.sqrt(20 + math.pow(lb - 50, 2));
  final sc = 1 + .045 * cb, sh = 1 + .015 * cb * t;
  final rt = -math.sin(2 * dTh * rad) * rc;
  final x = (l2 - l1) / sl, y = (c2 - c1) / sc, z = dH / sh;
  return math.sqrt(x * x + y * y + z * z + rt * y * z);
}

/// The gap between two colours' hues in CIE LCh, in degrees.
double _hueGap(Color p, Color q) {
  final [_, a1, b1] = _lab(p);
  final [_, a2, b2] = _lab(q);
  final d = (_hue(a1, b1) - _hue(a2, b2)).abs();
  return math.min(d, 360 - d);
}

/// Told apart at a glance: a difference of 10 or more, and 15 or more when the hues stand within 15 degrees.
bool _apart(Color p, Color q) {
  final e = _deltaE(p, q);
  return e >= 10 && (e >= 15 || _hueGap(p, q) >= 15);
}

String _say(Color p, Color q) =>
    'ΔE ${_deltaE(p, q).toStringAsFixed(1)}, hues ${_hueGap(p, q).toStringAsFixed(0)}° apart';

void main() {
  for (final palette in testPalettes) {
    for (final b in Brightness.values) {
      final where = '${palette.id} ${b.name}';

      test('$where: the error stays apart from the primary', () {
        final colors = testTheme(palette.id, b).colors;
        expect(
          _apart(colors.primary, colors.error),
          isTrue,
          reason:
              '$where: error against primary, ${_say(colors.primary, colors.error)}',
        );
      });

      testWidgets('$where: the filled tags stay apart', (tester) async {
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            pageRouteBuilder: expressivePages,
            debugShowCheckedModeBanner: false,
            builder: (context, child) => ExpressiveHost(
              brightness: b,
              theme: testPaletteTheme(palette, Brightness.light),
              darkTheme: testPaletteTheme(palette, Brightness.dark),
              child: child!,
            ),
            home: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final tone in ExpressiveTone.values)
                  ExpressiveTag(
                    Text(tone.name),
                    tone: tone,
                    key: ValueKey<Object>(tone),
                  ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        Color fill(ExpressiveTone tone) => tester
            .widget<ExpressiveSurface>(
              find.descendant(
                of: find.byKey(ValueKey<Object>(tone)),
                matching: find.byType(ExpressiveSurface),
              ),
            )
            .color;
        final filled = [
          for (final tone in ExpressiveTone.values)
            if (tone != ExpressiveTone.neutral) (tone, fill(tone)),
        ];
        for (var i = 0; i < filled.length; i++) {
          for (var j = i + 1; j < filled.length; j++) {
            final (one, p) = filled[i];
            final (two, q) = filled[j];
            expect(
              _apart(p, q),
              isTrue,
              reason: '$where: ${one.name} against ${two.name}, ${_say(p, q)}',
            );
          }
        }
      });
    }
  }
}
