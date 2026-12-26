// Four ways to make Appliance an app's own, written with the look's public
// API only (README "Make it yours"). Each preset is a style (its texture,
// moulding, corners, lamps, knobs, display, keys and density, with no
// colours of its own) and its own colours in light and dark mode:
// `preset.theme(brightness)` draws it in its own colours, and
// `preset.style(colors)` draws the same style in any others, such as a
// brand's (`ApplianceColors.from(brightness: b, signal: brand)`). Copy the
// one nearest your product and change what you like; none is part of the
// package's API.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A preset: its name, a line on what it is, its style and its own colours.
class AppliancePreset {
  /// A preset called [name].
  const AppliancePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.colors,
  });

  /// A short id (`lab`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// Its style on [colors]: everything but the colours.
  final ApplianceThemeData Function(ApplianceColors colors) style;

  /// Its own colours in light and dark mode.
  final ApplianceColors Function(Brightness brightness) colors;

  /// The preset in its own colours.
  ApplianceThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the four presets.
const appliancePresets = <AppliancePreset>[
  AppliancePreset(
    id: 'appliance',
    name: 'Appliance',
    description:
        'The look as it ships: warm-white grained plastic, an orange signal, '
        'moulded corners, round lamps, a green LCD.',
    style: applianceStyle,
    colors: applianceColors,
  ),
  AppliancePreset(
    id: 'lab',
    name: 'Lab bench',
    description:
        'An instrument: smooth cool-white plastic, a cobalt signal, tighter '
        'corners, ring lamps, compact controls.',
    style: labStyle,
    colors: labColors,
  ),
  AppliancePreset(
    id: 'toy',
    name: 'Toy radio',
    description:
        "A child's radio: stippled buttercup plastic, a violet signal, the "
        'roundest corners, pill lamps, smooth knobs marked with a dot.',
    style: toyStyle,
    colors: toyColors,
  ),
  AppliancePreset(
    id: 'desk',
    name: 'Mixing desk',
    description:
        'A studio console: graphite plastic behind a perforated grille, a red '
        'signal, bar lamps, knurled knobs, a short key travel, compact '
        'controls.',
    style: deskStyle,
    colors: deskColors,
  ),
  AppliancePreset(
    id: 'calculator',
    name: 'Pocket calculator',
    description:
        'A calculator: satin putty plastic, round keys, fine parting lines, '
        'square lamps, an e-ink readout.',
    style: calculatorStyle,
    colors: calculatorColors,
  ),
];

/// The look's style untouched.
ApplianceThemeData applianceStyle(ApplianceColors colors) =>
    ApplianceThemeData(colors: colors);

/// The look's own colours.
ApplianceColors applianceColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? ApplianceColors.dark
    : ApplianceColors.light;

/// Lab bench: smooth plastic, tighter corners, ring lamps, compact controls.
ApplianceThemeData labStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  density: RawDensity.compact,
  texture: ApplianceTexture.none,
  shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
    corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(0.75),
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.ring),
);

/// Lab bench's colours: cool-white plastic and a cobalt signal.
ApplianceColors labColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFFE3EAF2),
  signal: const Color(0xFF2160D6),
);

/// Toy radio: stippled plastic, the roundest corners, pill lamps, smooth
/// knobs marked with a dot.
ApplianceThemeData toyStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  texture: const ApplianceTexture(kind: ApplianceTextureKind.stipple),
  shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
    corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(1.4),
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.pill),
  knob: const ApplianceKnobStyle(
    form: ApplianceKnobForm.smooth,
    mark: ApplianceKnobMark.dot,
  ),
);

/// Toy radio's colours: buttercup plastic (in light mode each part at its own
/// tone in the buttercup, more of its colour than `finish` gives) and a violet
/// signal.
ApplianceColors toyColors(Brightness brightness) {
  const buttercup = Color(0xFFFFD34D);
  final colors = ApplianceColors.from(
    brightness: brightness,
    finish: buttercup,
    signal: const Color(0xFF6B45D8),
  );
  if (brightness == Brightness.dark) return colors;
  final plastic = RawHct.fromColor(buttercup).withChroma(34);
  Color at(Color c) => plastic.withTone(RawHct.fromColor(c).tone).toColor();
  return colors.copyWith(
    housingTop: at(colors.housingTop),
    housingBottom: at(colors.housingBottom),
    surface: at(colors.surface),
    well: at(colors.well),
    trough: at(colors.trough),
    keyTop: at(colors.keyTop),
    keyBottom: at(colors.keyBottom),
    keyDownTop: at(colors.keyDownTop),
    keyDownBottom: at(colors.keyDownBottom),
  );
}

/// Mixing desk: a perforated grille, bar lamps, a short key travel, compact
/// controls.
ApplianceThemeData deskStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  density: RawDensity.compact,
  texture: const ApplianceTexture(
    kind: ApplianceTextureKind.perforated,
    strength: 0.6,
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.bar),
  moulding: const ApplianceMoulding(travel: 1),
);

/// Mixing desk's colours: graphite plastic and a red signal (the danger
/// lamp turns away from it).
ApplianceColors deskColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFF3B3F46),
  signal: const Color(0xFFE0352B),
);

/// Pocket calculator: satin plastic, round keys, fine parting lines, square
/// lamps, an e-ink readout.
ApplianceThemeData calculatorStyle(
  ApplianceColors colors,
) => ApplianceThemeData(
  colors: colors,
  texture: const ApplianceTexture(kind: ApplianceTextureKind.satin),
  moulding: const ApplianceMoulding(seamWidth: 1),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.square),
  display: ApplianceDisplayKind.eInk,
  buttonStyle: ApplianceButton.styleFrom(shape: const StadiumBorder()),
  filledButtonStyle: ApplianceButton.styleFrom(shape: const StadiumBorder()),
  iconButtonStyle: ApplianceIconButton.styleFrom(shape: const CircleBorder()),
);

/// Pocket calculator's colours: putty plastic and a teal signal.
ApplianceColors calculatorColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFFE6DCC4),
  signal: const Color(0xFF0E8794),
);
