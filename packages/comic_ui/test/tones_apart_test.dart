// Every palette keeps its inks apart, by day and by night: the danger from the act's fill and the act's words, so a
// Save never reads as a failure; and each speaker's tag from every other, by its fill or by its letters.
import 'dart:math' as math;

import 'package:comic_ui/comic_parts.dart' show comicToneColors;
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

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
  test("the danger stands apart from the act's fill and its words", () {
    for (final p in printRunPalettes) {
      for (final b in Brightness.values) {
        final c = printRunTheme(p.id, b).colors;
        for (final (name, act) in [
          ('fill', c.primary),
          ('words', c.primaryText),
        ]) {
          expect(
            _apart(c.tones.danger, act),
            isTrue,
            reason:
                "${p.id} ${b.name}: danger against the act's $name, ${_say(c.tones.danger, act)}",
          );
        }
      }
    }
  });

  test('each speaker stands apart from every other', () {
    for (final p in printRunPalettes) {
      for (final b in Brightness.values) {
        final c = printRunTheme(p.id, b).colors;
        const speakers = ComicSpeaker.values;
        for (var i = 0; i < speakers.length; i++) {
          for (var j = i + 1; j < speakers.length; j++) {
            final (fillA, inkA) = comicToneColors(speakers[i], c);
            final (fillB, inkB) = comicToneColors(speakers[j], c);
            expect(
              _apart(fillA, fillB) || _apart(inkA, inkB),
              isTrue,
              reason:
                  '${p.id} ${b.name}: ${speakers[i].name} and ${speakers[j].name}, ${_say(fillA, fillB)}',
            );
          }
        }
      }
    }
  });
}
