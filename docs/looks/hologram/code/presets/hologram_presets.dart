// The site's styles for Hologram: how much of the projection shows, on any
// palette. Each uses the public theme API (HologramEffects).
import 'package:hologram_ui/hologram_ui.dart';

import 'head_up_display.dart';

/// A style: an effects level, or a theme whole, and a line saying what it
/// shows.
class HologramPreset {
  /// A style called [name].
  const HologramPreset({
    required this.id,
    required this.name,
    required this.description,
    this.effects = HologramEffects.calm,
    this.theme,
  });

  /// A short id (`plain`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// How much of the projection shows.
  final HologramEffects effects;

  /// The theme, for a style with more of its own than its effects: in its
  /// own colours, or in those given.
  final HologramThemeData Function(
    Brightness brightness, {
    HologramColors? colors,
  })?
  theme;
}

/// The default and the gallery styles.
const hologramPresets = <HologramPreset>[
  HologramPreset(
    id: 'calm',
    name: 'Calm',
    description:
        'The look as it ships: a fine still raster, light rising from each '
        'emitter, a soft bloom.',
    effects: HologramEffects.calm,
  ),
  HologramPreset(
    id: 'full_projection',
    name: 'Full projection',
    description:
        'A deep raster, a cone of light under every surface, split edges and '
        'deeper parallax.',
    effects: HologramEffects.fullProjection,
  ),
  HologramPreset(
    id: 'plain',
    name: 'Plain',
    description:
        'The identity alone: light edges on faint planes over their emitters, '
        'no raster, no jitter.',
    effects: HologramEffects.plain,
  ),
  HologramPreset(
    id: 'head_up',
    name: 'Head-up display',
    description:
        "A pilot's instruments in light on the windscreen: thin green lines, "
        'square corners, one stroke for every word and nothing filled.',
    theme: headUpDisplay,
  ),
];
