// CIEDE2000 colour difference (Sharma, Wu and Dalal, 2005) between two
// sRGB colours, for the tests: sRGB to CIELAB under D65, then ΔE00 with
// kL = kC = kH = 1. ciede2000_reference_test checks it against the paper's
// reference pairs.
import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// CIELAB (L*, a*, b*) of [c] under D65.
(double, double, double) labOf(Color c) {
  double lin(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  final r = lin(c.r), g = lin(c.g), b = lin(c.b);
  final x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047;
  final y = 0.2126729 * r + 0.7151522 * g + 0.0721750 * b;
  final z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883;
  double f(double t) => t > 216 / 24389
      ? math.pow(t, 1 / 3).toDouble()
      : (24389 / 27 * t + 16) / 116;
  final fx = f(x), fy = f(y), fz = f(z);
  return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
}

/// ΔE00 between two CIELAB colours.
double deltaE2000Lab((double, double, double) p, (double, double, double) q) {
  final (l1, a1, b1) = p;
  final (l2, a2, b2) = q;
  double rad(double d) => d * math.pi / 180;
  double deg(double r) => r * 180 / math.pi;
  final c1 = math.sqrt(a1 * a1 + b1 * b1), c2 = math.sqrt(a2 * a2 + b2 * b2);
  final cb = (c1 + c2) / 2;
  final cb7 = math.pow(cb, 7);
  final g = 0.5 * (1 - math.sqrt(cb7 / (cb7 + math.pow(25, 7))));
  final a1p = (1 + g) * a1, a2p = (1 + g) * a2;
  final c1p = math.sqrt(a1p * a1p + b1 * b1);
  final c2p = math.sqrt(a2p * a2p + b2 * b2);
  double hue(double b, double a) =>
      (b == 0 && a == 0) ? 0 : (deg(math.atan2(b, a)) + 360) % 360;
  final h1p = hue(b1, a1p), h2p = hue(b2, a2p);
  final dl = l2 - l1, dc = c2p - c1p;
  var dh = 0.0;
  if (c1p * c2p != 0) {
    dh = h2p - h1p;
    if (dh > 180) dh -= 360;
    if (dh < -180) dh += 360;
  }
  final dH = 2 * math.sqrt(c1p * c2p) * math.sin(rad(dh / 2));
  final lb = (l1 + l2) / 2, cbp = (c1p + c2p) / 2;
  double hb;
  if (c1p * c2p == 0) {
    hb = h1p + h2p;
  } else if ((h1p - h2p).abs() > 180) {
    hb = h1p + h2p < 360 ? (h1p + h2p + 360) / 2 : (h1p + h2p - 360) / 2;
  } else {
    hb = (h1p + h2p) / 2;
  }
  final t =
      1 -
      0.17 * math.cos(rad(hb - 30)) +
      0.24 * math.cos(rad(2 * hb)) +
      0.32 * math.cos(rad(3 * hb + 6)) -
      0.20 * math.cos(rad(4 * hb - 63));
  final dTheta = 30 * math.exp(-math.pow((hb - 275) / 25, 2));
  final cbp7 = math.pow(cbp, 7);
  final rc = 2 * math.sqrt(cbp7 / (cbp7 + math.pow(25, 7)));
  final sl =
      1 + 0.015 * math.pow(lb - 50, 2) / math.sqrt(20 + math.pow(lb - 50, 2));
  final sc = 1 + 0.045 * cbp, sh = 1 + 0.015 * cbp * t;
  final rt = -math.sin(rad(2 * dTheta)) * rc;
  return math.sqrt(
    math.pow(dl / sl, 2) +
        math.pow(dc / sc, 2) +
        math.pow(dH / sh, 2) +
        rt * (dc / sc) * (dH / sh),
  );
}

/// ΔE00 between two sRGB colours.
double deltaE2000(Color a, Color b) => deltaE2000Lab(labOf(a), labOf(b));
