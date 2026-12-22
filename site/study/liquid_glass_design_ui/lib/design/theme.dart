import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart' show GlassAccent;
import 'package:ui_core/ui_core.dart';

import 'palettes.dart' as colors;

/// The palettes the site and Stint offer, blue first.
final sitePalettes = <RawNamedPalette>[for (final accent in colors.liquidGlassPalettes) accent.named];

/// Liquid Glass has one style.
const siteStyles = <String, String>{'default': 'Default'};

colors.LiquidGlassPalette _palette(String? palette) => colors.liquidGlassPalettes.firstWhere((a) => a.id == palette, orElse: () => colors.liquidGlassPalettes.first);

/// The accent of [palette]; blue when [palette] is none of them.
GlassAccent siteAccent(String? palette) => _palette(palette).accent;

/// The colours a Palette chip draws for [palette]: the accent, the page and a card.
List<Color> siteSwatches(String? style, String? palette, Brightness brightness) {
  final named = _palette(palette).named;
  return brightness == Brightness.dark ? named.darkSwatches : named.swatches;
}
