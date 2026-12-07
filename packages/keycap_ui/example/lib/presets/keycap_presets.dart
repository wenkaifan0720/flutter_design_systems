// Six ways to make Keycap an app's own, written with the look's public API
// only (README "Make it yours"). Each preset is a style and a palette: its
// style sets everything but the colours (the caps' profile, legends, finish,
// backlight, corners, density and the parts' sizes) on whatever colours it
// is given, by day or by night, and its palette gives its own colours, its
// case and its light among them, so a style can be worn in any palette. Between them every
// profile's dish, legend placement, finish and backlight shows. Copy the one
// nearest your brand and change what you like; none is part of the
// package's API.
import 'package:ui_core/ui_core.dart';
import 'package:keycap_ui/keycap_ui.dart';

/// A preset: a [style] and its own [palette].
class KeycapPreset {
  /// A preset called [name].
  const KeycapPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.palette,
  });

  /// A short id (`low_profile`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// Everything but the colours, on the colours given, by day or by night:
  /// the caps' profile, legends, finish, backlight, corners and density.
  final KeycapThemeData Function(KeycapColors colors, Brightness brightness)
  style;

  /// Its own colours by day or by night, its case and its light among them.
  final KeycapColors Function(Brightness brightness) palette;

  /// The preset whole: its [style] in its [palette].
  KeycapThemeData theme(Brightness brightness) =>
      style(palette(brightness), brightness);
}

/// The look as it ships, then the six presets.
const keycapPresets = <KeycapPreset>[
  KeycapPreset(
    id: 'keycap',
    name: 'Keycap',
    description: 'The look as it ships: sculpted caps on a cool grey case.',
    style: keycapStyle,
    palette: keycapPalette,
  ),
  KeycapPreset(
    id: 'studio',
    name: 'Studio',
    description:
        'A quiet desk: a graphite key among warm-white caps on a stone case, '
        'wide low caps, no backlight.',
    style: studioStyle,
    palette: studioPalette,
  ),
  KeycapPreset(
    id: 'arcade',
    name: 'Arcade',
    description:
        'A gaming board, dark by day and by night: a magenta key and a '
        'magenta light through the legends.',
    style: arcadeStyle,
    palette: arcadePalette,
  ),
  KeycapPreset(
    id: 'console',
    name: 'Console',
    description:
        'An amber key on cool-grey caps in a slate case, tight, bevelled, '
        'its words at the foot.',
    style: consoleStyle,
    palette: consolePalette,
  ),
  KeycapPreset(
    id: 'retro',
    name: 'Retro',
    description:
        "An early computer's board: beige keys in a putty case, tall "
        'round-topped caps, words at the top.',
    style: retroStyle,
    palette: retroPalette,
  ),
  KeycapPreset(
    id: 'low_profile',
    name: 'Low profile',
    description:
        "A laptop's flat keys in a silver case, a green key and, by night, "
        'every legend lit through in white.',
    style: lowProfileStyle,
    palette: lowProfilePalette,
  ),
  KeycapPreset(
    id: 'typewriter',
    name: 'Typewriter',
    description:
        'Round keys and bars of cream enamel in nickel rings on a sand case, '
        'a red key.',
    style: typewriterStyle,
    palette: typewriterPalette,
  ),
];

/// The look's own style.
KeycapThemeData keycapStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(colors: colors);

/// The look's own colourway, classic.
KeycapColors keycapPalette(Brightness brightness) =>
    KeycapThemeData.of(brightness).colors;

/// Studio: a quiet desk. Wide, low caps with a shallow bowl, a fine matte
/// grain, smooth continuous corners and no backlight. Slender parts: 44 high
/// keys, a 22 checkbox and radio and a 48 by 24 switch.
KeycapThemeData studioStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      density: RawDensity.comfortable,
      profile: KeycapProfile.xda,
      finish: KeycapFinish.pbt,
      backlight: KeycapBacklight.off,
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(48, 24)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          style: RawCornerStyle.continuous,
          extraSmall: 7,
          small: 10,
          medium: 14,
          large: 18,
          extraLarge: 18,
        ),
      ),
    );

/// Studio's graphite key among warm-white caps on a stone case.
KeycapColors studioPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFD8D2C6) : const Color(0xFF34373C),
    alpha: const Color(0xFFF4EFE6),
    modifier: const Color(0xFFB9B2A6),
    background: night ? const Color(0xFF25231F) : const Color(0xFFD8D2C6),
  );
}

/// Arcade: a gaming board. Round-topped caps alike on every side, a gloss,
/// roomy controls; the light through every legend, and by night in the seam
/// under every key, the accent key brightest. Big buttons: a 28 checkbox
/// rounded as an arcade button is, a 28 radio and a 64 by 32 switch.
KeycapThemeData arcadeStyle(KeycapColors colors, Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapThemeData(
    colors: colors,
    density: RawDensity.comfortable,
    profile: KeycapProfile.dsa,
    finish: KeycapFinish.abs,
    backlight: KeycapBacklight(
      mode: night ? KeycapBacklightMode.full : KeycapBacklightMode.legends,
      strength: night ? 0.85 : 0.6,
      glow: KeycapGlow.seam,
    ),
    checkboxStyle: const KeycapStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(28)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    ),
    radioStyle: const KeycapStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(28)),
    ),
    switchStyle: const KeycapStyle(
      fixedSize: WidgetStatePropertyAll(Size(64, 32)),
    ),
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 8,
        small: 12,
        medium: 16,
        large: 20,
        extraLarge: 24,
      ),
    ),
  );
}

/// Arcade's colours, its identity, dark by day and by night: charcoal caps
/// and black modifiers on a near-black case, a magenta key and a magenta
/// light.
KeycapColors arcadePalette(Brightness brightness) =>
    KeycapColors.from(
      brightness: Brightness.dark,
      accent: const Color(0xFFD81B7A),
    ).copyWith(
      background: const Color(0xFF121318),
      well: const Color(0xFF0B0C10),
      page: const Color(0xFF0F1014),
      pagePressed: const Color(0xFF1B1D23),
      pageSelected: const Color(0xFF26282F),
      panel: const Color(0xFF1D1F25),
      backlight: const Color(0xFFFF3FB4),
      alpha: const KeycapCapColors(
        top: Color(0xFF2B2D33),
        wall: Color(0xFF212328),
        front: Color(0xFF17181C),
        legend: Color(0xFFF2F3F6),
      ),
      modifier: const KeycapCapColors(
        top: Color(0xFF1A1B1F),
        wall: Color(0xFF141518),
        front: Color(0xFF0D0E10),
        legend: Color(0xFFD8DAE0),
      ),
    );

/// Console: tight controls, low sculpted caps with their words at the
/// foot's start as a keyboard's modifiers, bevelled corners and, by night,
/// the accent key lit round its foot. 40 high keys, a 20 checkbox and radio
/// and a 44 by 22 switch.
KeycapThemeData consoleStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      density: RawDensity.compact,
      profile: KeycapProfile.lowSculpted,
      legend: KeycapLegendPlacement.bottomStart,
      finish: const KeycapFinish(sheen: 0.3, grain: 0.3),
      backlight: brightness == Brightness.dark
          ? const KeycapBacklight(strength: 0.8)
          : KeycapBacklight.off,
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(20)),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(20)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(44, 22)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          style: RawCornerStyle.bevel,
          extraSmall: 4,
          small: 5,
          medium: 8,
          large: 10,
          extraLarge: 10,
        ),
      ),
    );

/// Console's amber key and amber light on cool-grey caps in a slate case.
KeycapColors consolePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final amber = night ? const Color(0xFFFFB238) : const Color(0xFFE08A00);
  return KeycapColors.from(
    brightness: brightness,
    accent: amber,
    alpha: const Color(0xFFE3E7EC),
    modifier: const Color(0xFF56606B),
    background: night ? const Color(0xFF15191E) : const Color(0xFFB8C0CA),
  ).copyWith(backlight: amber);
}

/// Retro: tall round-topped caps with their words at the top's start, a
/// matte grain, small corners and no backlight. Tall parts: 52 high keys, a
/// 26 checkbox and radio and a 60 by 30 switch.
KeycapThemeData retroStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      density: const RawDensity(vertical: 1),
      profile: KeycapProfile.sa,
      legend: KeycapLegendPlacement.topStart,
      finish: KeycapFinish.pbt,
      backlight: KeycapBacklight.off,
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(26)),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(26)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(60, 30)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 3,
          small: 4,
          medium: 6,
          large: 8,
          extraLarge: 8,
        ),
      ),
    );

/// Retro's early computer: beige letter keys, warm grey modifiers and a
/// brick-red key in a putty case.
KeycapColors retroPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFE07A5F) : const Color(0xFFB4452F),
    alpha: const Color(0xFFE9DFC8),
    modifier: const Color(0xFF8C8478),
    background: night ? const Color(0xFF2A2722) : const Color(0xFFD6CCB5),
  );
}

/// Low profile: a laptop's flat keys, a gloss, rounder corners and every
/// legend lit through. A 22 checkbox in a laptop key's smooth squircle, a 22
/// radio and a 50 by 26 switch.
KeycapThemeData lowProfileStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      profile: KeycapProfile.chiclet,
      finish: KeycapFinish.abs,
      backlight: const KeycapBacklight(
        mode: KeycapBacklightMode.legends,
        strength: 0.9,
      ),
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
        shape: WidgetStatePropertyAll(
          RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(7)),
          ),
        ),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(50, 26)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 8,
          small: 10,
          medium: 14,
          large: 18,
          extraLarge: 18,
        ),
      ),
    );

/// Low profile's laptop: white keys in a silver case by day, a graphite one
/// by night, a green key and, by night, a white light.
KeycapColors lowProfilePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final colors = KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF23864F) : const Color(0xFF1E8A4C),
    alpha: const Color(0xFFF4F5F7),
    background: night ? const Color(0xFF2B2E33) : const Color(0xFFE2E5E9),
  );
  return night ? colors.copyWith(backlight: const Color(0xFFFFFFFF)) : colors;
}

/// Typewriter: round keys and rimmed bars in a nickel ring, flat printed
/// tops, shallow travel and no backlight. The ring is metal in any palette.
KeycapThemeData typewriterStyle(KeycapColors colors, Brightness brightness) {
  final night = brightness == Brightness.dark;
  // Every key sits in a nickel ring: metal walls round an enamel top, the
  // back catching the light.
  final ring = night ? const Color(0xFF7E8186) : const Color(0xFFB4B6B9);
  final ringBack = night ? const Color(0xFF9A9DA2) : const Color(0xFFD2D4D7);
  final ringFront = night ? const Color(0xFF5F6267) : const Color(0xFF8F9296);
  KeycapCapColors rimmed(KeycapCapColors cap) =>
      cap.copyWith(wall: ring, back: ringBack, front: ringFront);
  const key = KeycapStyle(shape: WidgetStatePropertyAll(TypewriterKeyBorder()));
  return KeycapThemeData(
    colors: colors.copyWith(
      alpha: rimmed(colors.alpha),
      modifier: rimmed(colors.modifier),
      accent: rimmed(colors.accent),
      danger: rimmed(colors.danger),
    ),
    // The ring as wide all round, shallow, the top flat.
    profile: const KeycapProfile(
      side: 0.08,
      back: 0.08,
      front: 0.1,
      most: (side: 3.5, back: 3.5, front: 4.5),
      dish: KeycapDish.flat,
    ),
    backlight: KeycapBacklight.off,
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        style: RawCornerStyle.round,
        extraSmall: 8,
        small: 10,
        medium: 12,
        large: 16,
        extraLarge: 16,
      ),
    ),
    buttonStyle: key,
    modifierButtonStyle: key,
    accentButtonStyle: key,
    iconButtonStyle: key,
    toggleStyle: key,
  );
}

/// Typewriter's cream enamel keys, sepia modifiers and a red key on a sand
/// case.
KeycapColors typewriterPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFE5675C) : const Color(0xFFB3261E),
    alpha: const Color(0xFFF3E9D2),
    modifier: const Color(0xFF6B5B4B),
    background: night ? const Color(0xFF2E271D) : const Color(0xFFD5C4A1),
  );
}

/// A typewriter's key: round where the key is about square (an icon, a
/// latch, a switch's knob), a bar with rounded ends where it is wider.
class TypewriterKeyBorder extends OutlinedBorder {
  /// A typewriter key whose bars round their ends by [radius].
  const TypewriterKeyBorder({super.side, this.radius = 10});

  /// The bars' corner radius.
  final double radius;

  OutlinedBorder _at(Rect rect) => rect.width <= rect.height * 1.45
      ? CircleBorder(side: side)
      : RoundedRectangleBorder(
          side: side,
          borderRadius: BorderRadius.circular(radius),
        );

  @override
  TypewriterKeyBorder copyWith({BorderSide? side}) =>
      TypewriterKeyBorder(side: side ?? this.side, radius: radius);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _at(rect).getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _at(rect).getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      _at(rect).paint(canvas, rect, textDirection: textDirection);

  @override
  TypewriterKeyBorder scale(double t) =>
      TypewriterKeyBorder(side: side.scale(t), radius: radius * t);

  @override
  bool operator ==(Object other) =>
      other is TypewriterKeyBorder &&
      other.side == side &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(side, radius);
}
