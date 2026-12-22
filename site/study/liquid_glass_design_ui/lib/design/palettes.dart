// Blue is the package's own accent. The five more are other accent colours of Apple's: indigo, purple, pink and brown, each the system
// colour as UIColor resolves it in light and dark mode, with and without Increase Contrast, and mint, which in light mode wears its Increase Contrast
// tone and in dark mode its own darkened in its hue, as its everyday tones are too pale for white words. Each reads as the system's blue does:
// its words at 3:1 on the page and its rows and white words at 3:1 on it, 4.5:1 with more contrast. Apple's orange, green and graphite
// don't in light mode; red looks the same as pink and as a destructive action's red. An app gives the one it wants to GlassApp or GlassHost as its
// accent.
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart';

/// The page under the cards (iOS's grouped background) and the cards, in light and dark mode: the second and third colours of a palette's
/// chip.
const _ground = (light: Color(0xFFF2F2F7), dark: Color(0xFF000000));
const _card = (light: Color(0xFFFFFFFF), dark: Color(0xFF1C1C1E));

/// One accent as a picker offers it.
@immutable
class LiquidGlassPalette {
  /// The [accent] named [label], stored as [id].
  const LiquidGlassPalette(this.id, this.label, this.accent);

  /// The id an app stores.
  final String id;

  /// The name a picker shows.
  final String label;

  /// The accent, for GlassApp or GlassHost.
  final GlassAccent accent;

  /// The palette as a picker names and draws it: the accent, the page and a card.
  RawNamedPalette get named => RawNamedPalette(id: id, label: label, swatches: [accent.light, _ground.light, _card.light], darkSwatches: [accent.dark, _ground.dark, _card.dark]);
}

/// Blue, the package's own, then the five more.
const List<LiquidGlassPalette> liquidGlassPalettes = [
  LiquidGlassPalette('blue', 'Blue', GlassAccent.blue),
  LiquidGlassPalette('indigo', 'Indigo', GlassAccent(light: Color(0xFF6155F5), dark: Color(0xFF6D7CFF), highContrastLight: Color(0xFF564ADE), highContrastDark: Color(0xFFA7AAFF))),
  LiquidGlassPalette('purple', 'Purple', GlassAccent(light: Color(0xFFCB30E0), dark: Color(0xFFDB34F2), highContrastLight: Color(0xFFB02FC2), highContrastDark: Color(0xFFEA8DFF))),
  LiquidGlassPalette('pink', 'Pink', GlassAccent(light: Color(0xFFFF2D55), dark: Color(0xFFFF375F), highContrastLight: Color(0xFFE7124D), highContrastDark: Color(0xFFFF8AC4))),
  LiquidGlassPalette('brown', 'Brown', GlassAccent(light: Color(0xFFAC7F5E), dark: Color(0xFFB78A66), highContrastLight: Color(0xFF956D51), highContrastDark: Color(0xFFDBA679))),
  LiquidGlassPalette('mint', 'Mint', GlassAccent(light: Color(0xFF008575), dark: Color(0xFF0BA493), highContrastLight: Color(0xFF008575), highContrastDark: Color(0xFF54DFCB))),
];
