// The site's styles for Hologram: how much of the projection shows, on any
// palette. Each uses the public theme API (HologramEffects).
import 'package:hologram_ui/hologram_ui.dart';

/// A style: an effects level and a line saying what it shows.
class HologramPreset {
  /// A style called [name].
  const HologramPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.effects,
  });

  /// A short id (`plain`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// How much of the projection shows.
  final HologramEffects effects;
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
];
