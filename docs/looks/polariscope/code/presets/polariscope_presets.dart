// Ways to make Polariscope an app's own, written with the look's public API
// only (README, "The material" and "An accent dye"). Each preset is a style
// and its own colours: the style sets everything but the colours (how much
// interference colour the plastic shows, its bands at rest, its dye) on
// whatever colours it is given, so it can be worn in any palette. Copy the one
// nearest your app and change what you like; none is part of the package's
// API.
import 'package:polariscope_ui/polariscope_ui.dart';

/// A preset: a [style] and its own [colors].
class PolariscopePreset {
  /// A preset called [name].
  const PolariscopePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.colors,
  });

  /// A short id (`amber`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// Everything but the colours, on the colours given.
  final PolariscopeThemeData Function(PolariscopeColors colors) style;

  /// Its own colours in light and in dark mode.
  final PolariscopeColors Function(Brightness brightness) colors;

  /// The preset whole: its [style] in its own [colors].
  PolariscopeThemeData theme(Brightness brightness) =>
      style(colors(brightness));
}

/// The look as it ships, then the presets.
const polariscopePresets = <PolariscopePreset>[
  PolariscopePreset(
    id: 'standard',
    name: 'Standard',
    description:
        'The look as it ships: a press shows about two and a half orders of '
        'interference colour; moulding stress traces every edge.',
    style: standardStyle,
    colors: polariscopeColors,
  ),
  PolariscopePreset(
    id: 'vivid',
    name: 'Vivid',
    description:
        'Thick plastic: a press runs through five orders of colour, from '
        'first-order yellow to pale greens and pinks.',
    style: vividStyle,
    colors: polariscopeColors,
  ),
  PolariscopePreset(
    id: 'quiet',
    name: 'Quiet',
    description:
        'Thin plastic: first- and second-order colour only, and softer '
        'moulding stress.',
    style: quietStyle,
    colors: polariscopeColors,
  ),
  PolariscopePreset(
    id: 'plain',
    name: 'Plain',
    description:
        'Stress as greys of the first order: no interference colours; '
        'outlines and touches still show.',
    style: plainStyle,
    colors: polariscopeColors,
  ),
  PolariscopePreset(
    id: 'amber',
    name: 'Amber',
    description:
        'Amber resin in the main action, the chosen item and the focus, and '
        'calm bands at rest.',
    style: amberStyle,
    colors: polariscopeColors,
  ),
];

/// The look's own style.
PolariscopeThemeData standardStyle(PolariscopeColors colors) =>
    PolariscopeThemeData(colors: colors);

/// The look's own colours.
PolariscopeColors polariscopeColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? PolariscopeThemeData.dark().colors
    : PolariscopeThemeData.light().colors;

/// Vivid: thick plastic, five orders of colour under a press.
PolariscopeThemeData vividStyle(PolariscopeColors colors) =>
    PolariscopeThemeData(colors: colors, effects: PolariscopeEffects.vivid);

/// Quiet: thin plastic, softer moulding stress.
PolariscopeThemeData quietStyle(PolariscopeColors colors) =>
    PolariscopeThemeData(colors: colors, effects: PolariscopeEffects.quiet);

/// Plain: stress as greys, with no interference colours.
PolariscopeThemeData plainStyle(PolariscopeColors colors) =>
    PolariscopeThemeData(colors: colors, effects: PolariscopeEffects.plain);

/// Amber: the parts that carry meaning moulded in amber resin, and fewer
/// bands at rest. The dye brings the main action's amber into any colours.
PolariscopeThemeData amberStyle(PolariscopeColors colors) =>
    PolariscopeThemeData(colors: colors).copyWith(
      dye: PolariscopeDye.amber,
      effects: PolariscopeEffects.standard.copyWith(
        bands: PolariscopeBands.calm,
      ),
    );
