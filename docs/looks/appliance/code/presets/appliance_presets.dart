// Five ways to make Appliance an app's own, written with the look's public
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
    this.palettes = const [],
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

  /// The palettes drawn for it, its own first; empty where any palette suits
  /// it.
  final List<AppliancePresetPalette> palettes;

  /// The preset in its own colours.
  ApplianceThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the five presets.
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
  AppliancePreset(
    id: 'bakelite',
    name: 'Bakelite',
    description:
        'A 1940s radio: polished butterscotch in light mode and walnut in '
        'dark mode, an ivory dial plate, brass fittings, round shoulders and '
        'an amber dial.',
    style: bakeliteStyle,
    colors: bakeliteColors,
    palettes: bakelitePalettes,
  ),
];

/// A palette drawn for one preset.
class AppliancePresetPalette {
  /// A palette called [name].
  const AppliancePresetPalette({
    required this.id,
    required this.name,
    required this.colors,
  });

  /// A short id (`bakelite_green`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// Its colours in light or dark mode.
  final ApplianceColors Function(Brightness brightness) colors;
}

/// The colours of the palette [id] among every preset's own.
ApplianceColors appliancePresetPalette(String id, Brightness brightness) =>
    [for (final preset in appliancePresets) ...preset.palettes]
        .firstWhere((palette) => palette.id == id)
        .colors(brightness);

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
ApplianceThemeData calculatorStyle(ApplianceColors colors) =>
    ApplianceThemeData(
      colors: colors,
      texture: const ApplianceTexture(kind: ApplianceTextureKind.satin),
      moulding: const ApplianceMoulding(seamWidth: 1),
      lamp: const ApplianceLampStyle(form: ApplianceLampForm.square),
      display: ApplianceDisplayKind.eInk,
      buttonStyle: ApplianceButton.styleFrom(
        corners: const RawCorners.all(RawCorner.full),
      ),
      filledButtonStyle: ApplianceButton.styleFrom(
        corners: const RawCorners.all(RawCorner.full),
      ),
      iconButtonStyle: ApplianceIconButton.styleFrom(
        corners: const RawCorners.all(RawCorner.full),
      ),
    );

/// Pocket calculator's colours: putty plastic and a teal signal.
ApplianceColors calculatorColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFFE6DCC4),
  signal: const Color(0xFF0E8794),
);

/// Bakelite: polished plastic without a grain, round shoulders, pill lamps,
/// smooth knobs with a line and a dial that glows (its colours give it a dark
/// glass in light mode too).
ApplianceThemeData bakeliteStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  texture: ApplianceTexture.none,
  shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
    corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(1.4),
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.pill),
  knob: const ApplianceKnobStyle(form: ApplianceKnobForm.smooth),
  display: ApplianceDisplayKind.vfd,
);

/// Bakelite's colours: butterscotch in light mode, walnut in dark mode.
ApplianceColors bakeliteColors(Brightness brightness) => _cast(
  brightness,
  top: const Color(0xFFDDA85C),
  bottom: const Color(0xFFCB9142),
  signal: const Color(0xFFC4401F),
  darkTop: const Color(0xFF3B1B12),
  darkBottom: const Color(0xFF2C120B),
  darkPlate: const Color(0xFF52291B),
);

/// Bakelite in jade green, bottle green in dark mode.
ApplianceColors bakeliteGreenColors(Brightness brightness) => _cast(
  brightness,
  top: const Color(0xFF9DBE94),
  bottom: const Color(0xFF82A97B),
  signal: const Color(0xFFC4401F),
  darkTop: const Color(0xFF17291E),
  darkBottom: const Color(0xFF0F1E15),
  darkPlate: const Color(0xFF263F30),
);

/// Bakelite's palettes: what it is cast in.
const bakelitePalettes = <AppliancePresetPalette>[
  AppliancePresetPalette(
    id: 'bakelite',
    name: 'Butterscotch and walnut',
    colors: bakeliteColors,
  ),
  AppliancePresetPalette(
    id: 'bakelite_green',
    name: 'Jade',
    colors: bakeliteGreenColors,
  ),
];

/// A housing cast from [top] to [bottom] with ivory plates and brass, and in
/// dark mode the darker casting with its own plates and amber legends.
ApplianceColors _cast(
  Brightness brightness, {
  required Color top,
  required Color bottom,
  required Color signal,
  required Color darkTop,
  required Color darkBottom,
  required Color darkPlate,
}) {
  Color lit(Color c, double by) => Color.lerp(c, const Color(0xFFFFE9C9), by)!;
  Color dim(Color c, double by) => Color.lerp(c, const Color(0xFF140603), by)!;
  const amber = Color(0xFFFFC163);
  const brassLight = Color(0xFFE8C987), brassDark = Color(0xFFB08A45);
  if (brightness == Brightness.dark) {
    return ApplianceColors.dark.copyWith(
      housingTop: darkTop,
      housingBottom: darkBottom,
      surface: darkPlate,
      well: dim(darkTop, .35),
      trough: dim(darkTop, .2),
      slot: dim(darkBottom, .5),
      keyTop: lit(darkPlate, .16),
      keyBottom: lit(darkPlate, .06),
      keyDownTop: dim(darkPlate, .3),
      keyDownBottom: dim(darkPlate, .2),
      text: const Color(0xFFF6EAD0),
      textMuted: const Color(0xFFD9C6A4),
      textQuiet: const Color(0xFFBDA986),
      textDisabled: const Color(0xFF9A8768),
      signal: const Color(0xFFF2A73B),
      signalTop: const Color(0xFFFFC163),
      signalBottom: const Color(0xFFE09326),
      onSignal: const Color(0xFF241004),
      signalText: amber,
      focus: amber,
      lampOff: lit(darkPlate, .1),
      display: dim(darkBottom, .45),
      onDisplay: amber,
      displaySignal: const Color(0xFFFF9A52),
      metalLight: brassLight,
      metalDark: brassDark,
    );
  }
  return ApplianceColors.light.copyWith(
    housingTop: top,
    housingBottom: bottom,
    surface: const Color(0xFFFBF1DA),
    well: const Color(0xFFFFF9EA),
    trough: const Color(0xFFE9D9B6),
    slot: const Color(0xFF3A1D10),
    keyTop: const Color(0xFFFFF8E8),
    keyBottom: const Color(0xFFF0E2C2),
    keyDownTop: const Color(0xFFDFCDA6),
    keyDownBottom: const Color(0xFFE6D6B2),
    text: const Color(0xFF2A150B),
    textMuted: const Color(0xFF452A1B),
    textQuiet: const Color(0xFF6B4E3A),
    signal: signal,
    signalTop: lit(signal, .14),
    signalBottom: dim(signal, .14),
    onSignal: const Color(0xFFFFF3DF),
    signalText: dim(signal, .4),
    focus: dim(signal, .15),
    lampOff: const Color(0xFFD8C69F),
    display: const Color(0xFF2B1208),
    onDisplay: amber,
    displaySignal: const Color(0xFFFF9A52),
    metalLight: brassLight,
    metalDark: brassDark,
  );
}
