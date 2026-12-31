import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;

import 'points.dart';

/// How strong a blur is that comes or goes.
///
/// On the web Skia has a shader for each of six sizes of the patch it reads round a pixel, which goes by the blur's strength in pixels of the
/// screen, and an iPhone's browser stands still for a fifth of a second at the first use of each. What clears out of a blur goes through all of
/// them, two or three shaders each. So here it keeps to two sizes: a step of half a point that nobody sees in motion.
abstract final class Soft {
  /// Whether it keeps to them. A test may say so.
  static var few = kIsWeb;

  /// [sigma] in points, on what is drawn at [scale] of its size.
  static double points(double sigma, [double scale = 1]) {
    if (!few || sigma <= 0 || scale <= 0) return sigma;
    final by = scale * pixelsToAPoint();
    return pixels(sigma * by) / by;
  }

  // A patch of so many samples reaches three times the strength: up to 1 there are three sizes, then one up to 2 1/3, one up to 3 2/3, and one for
  // all beyond, for which the picture is made smaller. Less than half a pixel is none.
  static const _least = .5, _small = 1.02, _middle = 2.32, _large = 3.68;

  /// [sigma] in pixels of the screen.
  static double pixels(double sigma) => !few || sigma >= _large
      ? sigma
      : sigma < _least
      ? 0
      : sigma < _small
      ? _small
      : sigma <= _middle
      ? sigma
      : sigma < (_middle + _large) / 2
      ? _middle
      : _large;

  // How strong the filters made here are, and at what scale.
  static final _made = Expando<(double, double)>();

  /// The filter for a blur of [sigma] points, on what is drawn at [scale] of its size.
  static ui.ImageFilter filter(double sigma, [double scale = 1]) {
    final filter = ui.ImageFilter.blur(
      sigmaX: sigma,
      sigmaY: sigma,
      tileMode: ui.TileMode.decal,
    );
    if (few) _made[filter] = (sigma, scale);
    return filter;
  }

  /// What is left of [filter] on a picture of [scale] pixels to a point, as the page's is that glass sees: none, where it is less than one of
  /// those pixels.
  static ui.ImageFilter? on(double scale, ui.ImageFilter filter) {
    if (_made[filter] case (final sigma, final own)?) {
      final was = sigma * own * scale, its = pixels(was);
      if (its == 0) return null;
      if (its != was) return Soft.filter(its / (own * scale), own);
    }
    return filter;
  }
}
