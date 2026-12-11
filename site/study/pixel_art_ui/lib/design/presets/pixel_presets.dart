// The site's styles for Pixel: how much decoration shows, on any palette.
// Each uses the public theme API (PixelEffects).
import 'package:pixel_art_ui/pixel_art_ui.dart';

/// A style: an effects level and a line saying what it shows.
class PixelPreset {
  /// A style called [name].
  const PixelPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.effects,
  });

  /// A short id (`quiet`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// How much decoration shows.
  final PixelEffects effects;

  /// [base] with this style's effects.
  PixelThemeData style(PixelThemeData base) => base.copyWith(effects: effects);
}

/// The default and the gallery styles.
const pixelPresets = <PixelPreset>[
  PixelPreset(
    id: 'pixel',
    name: 'Pixel',
    description:
        'The look as it ships: keys on their bands, bevels lit from the top '
        'start, dithered light in windows.',
    effects: PixelEffects.full,
  ),
  PixelPreset(
    id: 'quiet',
    name: 'Quiet',
    description:
        'Keys keep their bands and bevels; windows are flat, with no light '
        'and no drop.',
    effects: PixelEffects.quiet,
  ),
  PixelPreset(
    id: 'plain',
    name: 'Plain',
    description:
        'Flat faces and outlines on the pixel grid: no bands, bevels or '
        'light.',
    effects: PixelEffects.plain,
  ),
];
