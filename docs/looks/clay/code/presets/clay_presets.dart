// Five ways to make Clay an app's own, written with the look's public API only
// (README "Make it yours"). Each preset is a style (its corners, relief, sheen,
// light, press, type, density and motion, with no colours of its own) and its
// own colours in light and dark mode: `preset.theme(brightness)` draws it in
// its own colours, and `preset.style(colors)` draws the same style in any
// others, such as a brand's (`ClayThemeData.from(accent: brand).colors`). Copy
// the one nearest your brand and change what you like; none is part of the
// package's API.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A preset: its name, a line on what it is, its style and its own colours.
class ClayPreset {
  /// A preset called [name].
  const ClayPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.colors,
  });

  /// A short id (`stone`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line. A preset whose identity is its colours says so,
  /// and is shown in them first.
  final String description;

  /// Its style on [colors]: everything but the colours.
  final ClayThemeData Function(ClayColors colors) style;

  /// Its own colours in light and dark mode.
  final ClayColors Function(Brightness brightness) colors;

  /// The preset in its own colours.
  ClayThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the five presets.
const clayPresets = <ClayPreset>[
  ClayPreset(
    id: 'clay',
    name: 'Clay',
    description:
        'The look as it ships: soft raised clay lit from the top start, '
        'continuous corners, a coral key on lavender.',
    style: clayStyle,
    colors: clayColors,
  ),
  ClayPreset(
    id: 'stone',
    name: 'Matte stone',
    description:
        'A calm tool: chalky matte pieces in a low relief with grey shadows, '
        'tighter corners, compact controls.',
    style: stoneStyle,
    colors: stoneColors,
  ),
  ClayPreset(
    id: 'toy',
    name: 'Puffy toy',
    description:
        'A toy box: the roundest, deepest clay, a strong light and a soft '
        'shadow, keys that squash under a finger.',
    style: toyStyle,
    colors: toyColors,
  ),
  ClayPreset(
    id: 'studio',
    name: 'Studio lavender',
    description:
        'A design tool: light straight from the top, a lighter shadow, wider '
        'filled keys with tracked words.',
    style: studioStyle,
    colors: studioColors,
  ),
  ClayPreset(
    id: 'candy',
    name: 'Glossy candy',
    description:
        'A sweet shop: glazed pieces with a bright streak, shadows in the '
        "key's own hue, pill keys, a deeper relief.",
    style: candyStyle,
    colors: candyColors,
  ),
  ClayPreset(
    id: 'paper',
    name: 'Paper cut',
    description:
        'Layers of card: a thin relief with crisp dark shadows, light from '
        'the top, small corners, a hairline round every piece, keys that '
        'stay put.',
    style: paperStyle,
    colors: paperColors,
  ),
];

/// The look's style untouched.
ClayThemeData clayStyle(ClayColors colors) => ClayThemeData(colors: colors);

/// The look's own colours.
ClayColors clayColors(Brightness brightness) => brightness == Brightness.dark
    ? const ClayColors.dark()
    : const ClayColors.light();

/// Matte stone: chalky matte pieces, a low relief with grey shadows,
/// tighter corners and compact controls.
ClayThemeData stoneStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  density: ClayDensity.compact,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(
    depth: 0.6,
    corners: ClayThemeData.defaultShapeScheme.corners.scaled(0.8),
  ),
  sheen: ClaySheen.matte,
  shadowTint: ClayShadowTint.neutral,
  relief: const ClayRelief(light: 0.7, shade: 0.8, shadow: 0.7),
);

/// Matte stone's colours: a slate key on a warm grey stone ground, pieces a
/// shade lighter.
ClayColors stoneColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: night ? const Color(0xFF8FA6BF) : const Color(0xFF4A6178),
    brightness: brightness,
  ).colors.copyWith(
    background: night ? const Color(0xFF1E1C1A) : const Color(0xFFE4E0D9),
    backgroundShade: night ? const Color(0xFF080706) : const Color(0xFF6E655A),
    clay: night ? const Color(0xFF2F2C29) : const Color(0xFFF1EEE9),
    clayShade: night ? const Color(0xFF0C0B0A) : const Color(0xFF746A5E),
    well: night ? const Color(0xFF161513) : const Color(0xFFD9D4CC),
    text: night ? const Color(0xFFF1EDE7) : const Color(0xFF2B2722),
    textSecondary: night ? const Color(0xFFBDB5AA) : const Color(0xFF5F5850),
  );
}

/// Puffy toy: the roundest and deepest clay with a strong light and a soft
/// shadow, and keys that squash under a finger.
ClayThemeData toyStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(
    depth: 1.6,
    corners: ClayThemeData.defaultShapeScheme.corners.scaled(1.5),
  ),
  relief: const ClayRelief(light: 1.25, shadow: 1.2, softness: 1.3),
  press: ClayPress.squash,
);

/// Puffy toy's colours: a royal blue key on a sky ground.
ClayColors toyColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: night ? const Color(0xFF5C9BFF) : const Color(0xFF2A73F5),
    brightness: brightness,
  ).colors.copyWith(
    background: night ? const Color(0xFF0F1A2E) : const Color(0xFFE2EEFF),
    backgroundShade: night ? const Color(0xFF03070F) : const Color(0xFF3A5A9A),
    clay: night ? const Color(0xFF1F2E4C) : const Color(0xFFFCFDFF),
    clayShade: night ? const Color(0xFF050B18) : const Color(0xFF4A6CB0),
    well: night ? const Color(0xFF0A1424) : const Color(0xFFD3E3FA),
  );
}

/// Studio lavender: light falling straight from the top, a lighter shadow,
/// wider filled keys with tracked words.
ClayThemeData studioStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  light: ClayLight.top,
  relief: const ClayRelief(shadow: 0.85),
  filledButtonStyle: const ClayStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)),
    textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 0.6)),
  ),
  buttonStyle: const ClayStyle(
    textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 0.6)),
  ),
);

/// Studio lavender's colours: a lavender key on Clay's own ground.
ClayColors studioColors(Brightness brightness) => ClayThemeData.from(
  accent: const Color(0xFF8E7CF0),
  brightness: brightness,
).colors;

/// Glossy candy: pieces glazed with a bright streak, shadows in the key's
/// own hue (deepened), pill keys and a deeper relief.
ClayThemeData candyStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(depth: 1.2),
  sheen: const ClaySheen(kind: ClaySheenKind.gloss, strength: 1),
  shadowTint: ClayShadowTint.color(
    RawHct.fromColor(colors.accent)
        .withTone(colors.brightness == Brightness.dark ? 19 : 42)
        .toColor(),
  ),
  filledButtonStyle: const ClayStyle(
    shape: WidgetStatePropertyAll(StadiumBorder()),
  ),
  buttonStyle: const ClayStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
);

/// Glossy candy's colours: a strawberry key, sugar-pink pieces on a pale
/// pink ground.
ClayColors candyColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: const Color(0xFFFF4F8B),
    brightness: brightness,
  ).colors.copyWith(
    background: night ? const Color(0xFF26101B) : const Color(0xFFFCEEF3),
    backgroundShade: night ? const Color(0xFF0A0206) : const Color(0xFFA23A63),
    clay: night ? const Color(0xFF45192E) : const Color(0xFFF8D3E1),
    clayShade: night ? const Color(0xFF13040B) : const Color(0xFFB0436E),
    well: night ? const Color(0xFF1D0913) : const Color(0xFFF5DCE6),
  );
}

/// Paper cut: a thin relief with crisp dark shadows and light from the top,
/// small even corners, a hairline round every piece in the ground's shade,
/// and keys that stay put when pressed.
ClayThemeData paperStyle(ClayColors colors) {
  const own = ClayThemeData.defaultShapeScheme;
  final night = colors.brightness == Brightness.dark;
  return ClayThemeData(
    colors: colors,
    shapeScheme: own.copyWith(
      depth: 0.4,
      corners: own.corners.copyWith(
        extraSmall: 4,
        small: 6,
        medium: 6,
        large: 8,
        extraLarge: 10,
      ),
    ),
    light: ClayLight.top,
    sheen: ClaySheen.matte,
    shadowTint: ClayShadowTint.color(
      Color.lerp(colors.backgroundShade, const Color(0xFF000000), 0.4)!,
    ),
    relief: const ClayRelief(softness: 0.45, shadow: 1.6),
    press: ClayPress.none,
    edge: BorderSide(
      color: colors.backgroundShade.withValues(alpha: night ? 0.5 : 0.25),
    ),
  );
}

/// Paper cut's colours: a teal key, white card on a cream paper ground.
ClayColors paperColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: night ? const Color(0xFF4FC3B5) : const Color(0xFF1F8A7E),
    brightness: brightness,
  ).colors.copyWith(
    background: night ? const Color(0xFF1F1C17) : const Color(0xFFF4EEE1),
    backgroundShade: night ? const Color(0xFF060504) : const Color(0xFF4A4234),
    clay: night ? const Color(0xFF2D2922) : const Color(0xFFFFFEFA),
    clayShade: night ? const Color(0xFF0A0907) : const Color(0xFF5E5546),
    well: night ? const Color(0xFF18160F) : const Color(0xFFEAE2D1),
    text: night ? const Color(0xFFF4F0E8) : const Color(0xFF29251E),
    textSecondary: night ? const Color(0xFFBDB6A8) : const Color(0xFF5E574B),
  );
}
