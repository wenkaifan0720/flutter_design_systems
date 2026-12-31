import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Whether [steadyRound] does anything: in a browser.
@visibleForTesting
bool debugSteadyRounds = kIsWeb;

/// [box] with corners that differ by a five hundredth of a pixel, for a clip.
///
/// The web engine has one shader program for a clip with four equal round corners and
/// another for one with different corners, and the page stops while they are compiled.
/// Between two pixels, equal corners come out different by a rounding error, so a page
/// that scrolls needs both. With this it needs only the second. You can't see it.
RRect steadyRound(RRect box) {
  if (!debugSteadyRounds) return box;
  final fits = box.scaleRadii(), r = fits.tlRadius;
  // Sums of fractions differ a little and count as equal. If all four differed,
  // the engine would draw a picture of the clip, with three programs more.
  bool isAsRound(Radius other) =>
      (other.x - r.x).abs() < 1 / 256 && (other.y - r.y).abs() < 1 / 256;
  if (r.x <= 1 ||
      r.y <= 1 ||
      !isAsRound(fits.trRadius) ||
      !isAsRound(fits.blRadius) ||
      !isAsRound(fits.brRadius)) {
    return box;
  }
  // A round end between two pixels has four different corners too, unless they
  // leave a hair between them.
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
