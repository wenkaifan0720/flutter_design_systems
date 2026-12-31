import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Whether [steadyRound] does anything: in a browser.
@visibleForTesting
bool debugSteadyRounds = kIsWeb;

/// [box] with corners that differ by a five hundredth of a pixel, for a clip.
///
/// The web engine has one shader program for a clip with four equal round corners and
/// another for one with different corners. Where a clip lies between two pixels, its
/// equal corners come out different by a rounding error, so a page that scrolls needs
/// both, for each kind of thing in the clip. The page stops while they are compiled.
/// With this it always needs the second one. You can't see the difference.
///
/// It has none for corners that all differ a little: it draws a picture of such a clip,
/// with three programs more. Sums of fractions differ so, and count as equal here. The
/// corners of a round end become so where it lies between two pixels, unless they leave
/// a hair between them.
RRect steadyRound(RRect box) {
  if (!debugSteadyRounds) return box;
  final fits = box.scaleRadii(), r = fits.tlRadius;
  bool isAsRound(Radius other) =>
      (other.x - r.x).abs() < 1 / 256 && (other.y - r.y).abs() < 1 / 256;
  if (r.x <= 1 ||
      r.y <= 1 ||
      !isAsRound(fits.trRadius) ||
      !isAsRound(fits.blRadius) ||
      !isAsRound(fits.brRadius)) {
    return box;
  }
  final high = math.min(r.y, fits.height / 2 - 1 / 1024);
  final full = Radius.elliptical(r.x, high);
  final less = Radius.elliptical(r.x - 1 / 512, high);
  return RRect.fromRectAndCorners(
    fits.outerRect,
    topLeft: full,
    topRight: less,
    bottomLeft: full,
    bottomRight: less,
  );
}
