// The five accents beside the system's blue that the docs site gives to copy, built on the public API as an app builds its own: Apple's
// indigo, purple, pink and brown, each as UIColor resolves it by day and by night, with and without Increase Contrast, and Apple's mint,
// whose everyday tones are too pale for white words: by day it wears its Increase Contrast tone, by night its own darkened in its hue until
// white reads at 3.1:1. The suite keeps checking them, so an accent built this way keeps its contrast.
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// Indigo.
const indigo = GlassAccent(
  light: Color(0xFF6155F5),
  dark: Color(0xFF6D7CFF),
  highContrastLight: Color(0xFF564ADE),
  highContrastDark: Color(0xFFA7AAFF),
);

/// Purple.
const purple = GlassAccent(
  light: Color(0xFFCB30E0),
  dark: Color(0xFFDB34F2),
  highContrastLight: Color(0xFFB02FC2),
  highContrastDark: Color(0xFFEA8DFF),
);

/// Pink.
const pink = GlassAccent(
  light: Color(0xFFFF2D55),
  dark: Color(0xFFFF375F),
  highContrastLight: Color(0xFFE7124D),
  highContrastDark: Color(0xFFFF8AC4),
);

/// Brown.
const brown = GlassAccent(
  light: Color(0xFFAC7F5E),
  dark: Color(0xFFB78A66),
  highContrastLight: Color(0xFF956D51),
  highContrastDark: Color(0xFFDBA679),
);

/// Mint.
const mint = GlassAccent(
  light: Color(0xFF008575),
  dark: Color(0xFF0BA493),
  highContrastLight: Color(0xFF008575),
  highContrastDark: Color(0xFF54DFCB),
);

/// The system's blue, then the five.
const glassAccents = {
  'blue': GlassAccent.blue,
  'indigo': indigo,
  'purple': purple,
  'pink': pink,
  'brown': brown,
  'mint': mint,
};
