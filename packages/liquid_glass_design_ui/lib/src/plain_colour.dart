import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'built_in_words.dart';

/// The colours a screen reader names, in the order of [BuiltInWords.colours].
//
// Ours. Apple's picker has names of its own ("azure"); these are fewer and plain, and the code said after them tells two blues apart.
enum PlainColour {
  /// White.
  white,

  /// Light grey.
  lightGrey,

  /// Grey.
  grey,

  /// Dark grey.
  darkGrey,

  /// Black.
  black,

  /// Red.
  red,

  /// Dark red.
  darkRed,

  /// Pink.
  pink,

  /// Orange.
  orange,

  /// Brown.
  brown,

  /// Beige.
  beige,

  /// Yellow.
  yellow,

  /// Light green.
  lightGreen,

  /// Green.
  green,

  /// Dark green.
  darkGreen,

  /// Turquoise.
  turquoise,

  /// Light blue.
  lightBlue,

  /// Blue.
  blue,

  /// Dark blue.
  darkBlue,

  /// Light purple.
  lightPurple,

  /// Purple.
  purple,

  /// Dark purple.
  darkPurple;

  /// What [colour] is called, whatever its opacity.
  //
  // By how light it is, how colourful and which hue, as the eye takes them (OKLab), the bounds set by looking at Apple's grid of 120, the
  // system's colours and some forty others.
  factory PlainColour.of(Color colour) {
    final (light, much, hue) = _seen(colour);
    if (light < .22 && much < .05) return black;
    if (much < (light > .85 ? .02 : .032)) {
      return light > .97
          ? white
          : light > .8
          ? lightGrey
          : light > .5
          ? grey
          : darkGrey;
    }
    return switch (hue) {
      >= 345 || < 18 => light < .48 ? darkRed : pink,
      < 38 =>
        light > .72
            ? pink
            : light < .45
            ? darkRed
            : red,
      < 80 =>
        light > .84 && much < .09
            ? beige
            : light < .6 || much < .1
            ? brown
            : orange,
      < 120 =>
        light > .9 && much < .07
            ? beige
            : light >= .62
            ? yellow
            : hue < 95
            ? brown
            : darkGreen,
      < 165 =>
        light > .82 && much < .2
            ? lightGreen
            : light < .52
            ? darkGreen
            : green,
      < 212 =>
        light < .42
            ? darkGreen
            : light > .9
            ? lightBlue
            : turquoise,
      < 279 =>
        light > .74
            ? lightBlue
            : light < .42
            ? darkBlue
            : blue,
      < 330 =>
        light > .8 || light > .7 && much < .2
            ? lightPurple
            : light < .4
            ? darkPurple
            : purple,
      _ =>
        light < .42
            ? darkPurple
            : light > .62
            ? pink
            : purple,
    };
  }

  /// Its name in the app's language.
  String called(BuildContext context) =>
      BuiltInWords.of(context).colours[index];
}

// How light [c] is, 0 to 1, how colourful and its hue in degrees, in OKLab.
(double, double, double) _seen(Color c) {
  double linear(double v) =>
      v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
  double root(double v) => math.pow(v, 1 / 3).toDouble();
  final r = linear(c.r), g = linear(c.g), b = linear(c.b);
  final l = root(.4122214708 * r + .5363325363 * g + .0514459929 * b),
      m = root(.2119034982 * r + .6806995451 * g + .1073969566 * b),
      s = root(.0883024619 * r + .2817188376 * g + .6299787005 * b);
  final redness = 1.9779984951 * l - 2.428592205 * m + .4505937099 * s,
      yellowness = .0259040371 * l + .7827717662 * m - .808675766 * s;
  return (
    .2104542553 * l + .793617785 * m - .0040720468 * s,
    math.sqrt(redness * redness + yellowness * yellowness),
    (math.atan2(yellowness, redness) * 180 / math.pi + 360) % 360,
  );
}
