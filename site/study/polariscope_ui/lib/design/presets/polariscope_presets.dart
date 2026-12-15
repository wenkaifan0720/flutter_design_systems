// The site's styles for Polariscope: how much interference colour the
// material shows, on any palette. Each uses the public theme API
// (PolariscopeEffects).
import 'package:polariscope_ui/polariscope_ui.dart';

/// A style: an effects level and a line saying what it shows.
class PolariscopePreset {
  /// A style called [name].
  const PolariscopePreset({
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

  /// How strongly the material shows.
  final PolariscopeEffects effects;

  /// [base] with this style's effects.
  PolariscopeThemeData style(PolariscopeThemeData base) =>
      base.copyWith(effects: effects);
}

/// The default and the gallery styles.
const polariscopePresets = <PolariscopePreset>[
  PolariscopePreset(
    id: 'standard',
    name: 'Standard',
    description:
        'The look as it ships: a press shows about two and a half orders of '
        'interference colour; moulding stress traces every edge.',
    effects: PolariscopeEffects.standard,
  ),
  PolariscopePreset(
    id: 'vivid',
    name: 'Vivid',
    description:
        'Thick plastic: a press runs through five orders of colour, from '
        'first-order yellow to pale greens and pinks.',
    effects: PolariscopeEffects.vivid,
  ),
  PolariscopePreset(
    id: 'quiet',
    name: 'Quiet',
    description:
        'Thin plastic: first- and second-order colour only, and softer '
        'moulding stress.',
    effects: PolariscopeEffects.quiet,
  ),
  PolariscopePreset(
    id: 'plain',
    name: 'Plain',
    description:
        'Stress as greys of the first order: no interference colours; '
        'outlines and touches still show.',
    effects: PolariscopeEffects.plain,
  ),
];
