// Six ways to make Clay an app's own, written with the look's public API only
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
    this.palettes = const [],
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

  /// The palettes drawn for it, its own first; empty where any palette suits
  /// it.
  final List<ClayPresetPalette> palettes;

  /// The preset in its own colours.
  ClayThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the six presets.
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
  ClayPreset(
    id: 'cushion',
    name: 'Cushion',
    description:
        'A stitched cushion: a crisp seam along the top and the bottom of '
        'every piece, a wide soft shadow under it, very round corners and '
        'pale colours with dark words.',
    style: cushionStyle,
    colors: cushionColors,
    palettes: cushionPalettes,
  ),
];

/// A palette drawn for one preset.
class ClayPresetPalette {
  /// A palette called [name].
  const ClayPresetPalette({
    required this.id,
    required this.name,
    required this.colors,
  });

  /// A short id (`cushion_lilac`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// Its colours in light or dark mode.
  final ClayColors Function(Brightness brightness) colors;
}

/// The colours of the palette [id] among every preset's own.
ClayColors clayPresetPalette(String id, Brightness brightness) =>
    [for (final preset in clayPresets) ...preset.palettes]
        .firstWhere((palette) => palette.id == id)
        .colors(brightness);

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
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
  ),
  buttonStyle: const ClayStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
  ),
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
        fullMaxRadius: 10,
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

/// Cushion: light from the top, and where other clay has a soft edge a crisp
/// one, the light above and the shade below like a cushion's seam, over a
/// wide soft shadow. Very round corners and matte pieces.
ClayThemeData cushionStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(
    depth: 0.6,
    corners: ClayThemeData.defaultShapeScheme.corners.scaled(1.35),
  ),
  light: ClayLight.top,
  relief: const ClayRelief(
    light: 0.9,
    shade: 1.4,
    shadow: 0.8,
    softness: 2.4,
    edgeSoftness: 0,
  ),
);

/// Cushion's colours: a mint key on a pale mint ground.
ClayColors cushionColors(Brightness brightness) => _stuffed(
  brightness,
  accent: const Color(0xFF9BE3C0),
  words: const Color(0xFF1F4637),
  wordsQuiet: const Color(0xFF476B5D),
  ground: const Color(0xFFE4F6ED),
  seam: const Color(0xFF3F9170),
  well: const Color(0xFFD2ECDF),
  darkGround: const Color(0xFF101815),
  darkPiece: const Color(0xFF1E2A25),
  darkWell: const Color(0xFF0B110F),
);

/// Cushion in lilac.
ClayColors cushionLilacColors(Brightness brightness) => _stuffed(
  brightness,
  accent: const Color(0xFFC9A8FF),
  words: const Color(0xFF3A2E5C),
  wordsQuiet: const Color(0xFF6A5C92),
  ground: const Color(0xFFF0E9FF),
  seam: const Color(0xFF7A5CC4),
  well: const Color(0xFFE4DAFA),
  darkGround: const Color(0xFF14121D),
  darkPiece: const Color(0xFF25222F),
  darkWell: const Color(0xFF0E0C15),
);

/// Cushion in peach.
ClayColors cushionPeachColors(Brightness brightness) => _stuffed(
  brightness,
  accent: const Color(0xFFFFB690),
  words: const Color(0xFF5A2F1C),
  wordsQuiet: const Color(0xFF835641),
  ground: const Color(0xFFFFEEE4),
  seam: const Color(0xFFC06B40),
  well: const Color(0xFFFADFCF),
  darkGround: const Color(0xFF1B1411),
  darkPiece: const Color(0xFF2D231E),
  darkWell: const Color(0xFF130D0B),
);

/// Cushion's palettes: what it is covered in.
const cushionPalettes = <ClayPresetPalette>[
  ClayPresetPalette(id: 'cushion', name: 'Mint', colors: cushionColors),
  ClayPresetPalette(
    id: 'cushion_lilac',
    name: 'Lilac',
    colors: cushionLilacColors,
  ),
  ClayPresetPalette(
    id: 'cushion_peach',
    name: 'Peach',
    colors: cushionPeachColors,
  ),
];

/// White pieces on [ground] with dark [words], also on the pale [accent].
ClayColors _stuffed(
  Brightness brightness, {
  required Color accent,
  required Color words,
  required Color wordsQuiet,
  required Color ground,
  required Color seam,
  required Color well,
  required Color darkGround,
  required Color darkPiece,
  required Color darkWell,
}) {
  final dark = brightness == Brightness.dark;
  final colors = ClayThemeData.from(
    accent: accent,
    brightness: brightness,
  ).colors.copyWith(onAccent: words);
  return dark
      ? colors.copyWith(
          background: darkGround,
          backgroundShade: const Color(0xFF000000),
          clay: darkPiece,
          clayShade: const Color(0xFF000000),
          well: darkWell,
          textSecondary: Color.lerp(accent, const Color(0xFFBDBDBD), 0.6),
          accentText: accent,
        )
      : colors.copyWith(
          background: ground,
          backgroundShade: seam,
          clay: const Color(0xFFFFFFFF),
          clayShade: Color.lerp(seam, words, 0.2),
          well: well,
          text: words,
          textSecondary: wordsQuiet,
        );
}
