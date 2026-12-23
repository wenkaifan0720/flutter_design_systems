import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart' show GlassAccent, GlassStyle;
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;

/// The palettes the site and Stint offer, blue first.
final sitePalettes = <RawNamedPalette>[for (final accent in colors.liquidGlassPalettes) accent.named];

/// The glass styles the site offers: Apple's glass, then the package's three.
const siteStyles = <String, String>{'default': 'Default', 'ice': 'Ice', 'soap': 'Soap bubble', 'crystal': 'Crystal'};

/// The glass style [style] names among [siteStyles]; Apple's for any other.
GlassStyle siteGlassStyle(String? style) => switch (style) {
  'ice' => GlassStyle.ice,
  'soap' => GlassStyle.soapBubble,
  'crystal' => GlassStyle.crystal,
  _ => GlassStyle.standard,
};

colors.LiquidGlassPalette _palette(String? palette) => colors.liquidGlassPalettes.firstWhere((a) => a.id == palette, orElse: () => colors.liquidGlassPalettes.first);

/// The accent of [palette]; blue when [palette] is none of them.
GlassAccent siteAccent(String? palette) => _palette(palette).accent;

/// The colours a Palette chip draws for [palette]: the accent, the page and a card.
List<Color> siteSwatches(String? style, String? palette, Brightness brightness) {
  final named = _palette(palette).named;
  return brightness == Brightness.dark ? named.darkSwatches : named.swatches;
}
