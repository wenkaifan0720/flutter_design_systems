import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text colour act's word ([style], coloured: a button's label, a chosen day's
/// figure) as it sets on its pill or disc. In dark mode, where the word is dark
/// on a light pill, one cut heavier (700 for 600): light words on the night
/// glass beside it (Cancel's) spread into the dark and read a cut heavier
/// than a dark word on light, so the act's word read lighter than its
/// neighbour's. An optical match, not more emphasis. Otherwise [style].
TextStyle frostedInkWord(FrostedThemeData t, TextStyle style) {
  final ink = style.color;
  if (!t.isDark || ink == null || ink.computeLuminance() >= .2) return style;
  final weight = math.min(
    900,
    (style.fontWeight ?? FontWeight.w400).value + 100,
  );
  return style.copyWith(
    fontWeight: FontWeight(weight),
    fontVariations: [
      for (final v in style.fontVariations ?? const <FontVariation>[])
        if (v.axis != 'wght') v,
      FontVariation.weight(weight.toDouble()),
    ],
  );
}

/// The text colour on an opaque [fill] (a count's words on the unread dot, a tone's
/// glyph on its disc): whichever of [preferred], white and the theme's dark
/// text colour reads best on it. Plumbing of the components.
Color frostedForegroundOn(FrostedThemeData t, Color fill, {Color? preferred}) {
  const white = Color(0xFFFFFFFF);
  final dark = t.isDark ? t.colorScheme.background : t.colorScheme.textPrimary;
  var best = preferred ?? white;
  for (final ink in [white, dark]) {
    if (FrostedThemeData.contrast(ink, fill) >
        FrostedThemeData.contrast(best, fill)) {
      best = ink;
    }
  }
  return best;
}

/// The same as [frostedForegroundOn].
@Deprecated('Use frostedForegroundOn. This was deprecated in frosted_ui 4.1.0.')
Color frostedInkOn(FrostedThemeData t, Color fill, {Color? preferred}) =>
    frostedForegroundOn(t, fill, preferred: preferred);
