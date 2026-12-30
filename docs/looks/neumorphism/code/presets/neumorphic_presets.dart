// Six ways to make Neumorphism an app's own, written with the look's public API only (README "Make it yours"). Each
// preset is a style (its relief, corners, depth, density, motion and part shapes, with no colours) and its own colours
// in light and dark mode: `preset.theme(brightness)` draws it in its own colours, and `preset.style(colors)` draws the
// same style in any others, such as a brand's (`NeumorphicThemeData.from(background: wall, pigment: brand).colors`).
// Every one keeps the look's laws: round, symmetric corners, one soft extruded material, focus as a deeper shadow with
// no stroke, and one light at the top start (the top right in a right-to-left app).
// Copy the one nearest your brand and change what you like; none is part of the package's API.
import 'package:neumorphism_ui/neumorphism_ui.dart';

/// A preset: its name, a line on what it is, its style and its own colours.
class NeumorphicPreset {
  /// A preset called [name].
  const NeumorphicPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.colors,
  });

  /// A short id (`pillow`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// Its style on [colors]: everything but the colours.
  final NeumorphicThemeData Function(NeumorphicColors colors) style;

  /// Its own colours in light and dark mode.
  final NeumorphicColors Function(Brightness brightness) colors;

  /// The preset in its own colours.
  NeumorphicThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the six presets.
const neumorphicPresets = <NeumorphicPreset>[
  NeumorphicPreset(
    id: 'neumorphism',
    name: 'Neumorphism',
    description:
        'The look as it ships: Porcelain, one-tone faces raised by their '
        'shadows, 12 px controls.',
    style: neumorphismStyle,
    colors: neumorphismColors,
  ),
  NeumorphicPreset(
    id: 'pillow',
    name: 'Pillow',
    description:
        'Soft and round: capsule keys, chips and fields, swelling faces, a '
        'wider blur, roomy controls and an unhurried press.',
    style: pillowStyle,
    colors: pillowColors,
  ),
  NeumorphicPreset(
    id: 'console',
    name: 'Console',
    description:
        'A working instrument: compact controls, tight corners, a shallow '
        'crisp relief and quick motion.',
    style: consoleStyle,
    colors: consoleColors,
  ),
  NeumorphicPreset(
    id: 'pebble',
    name: 'Pebble',
    description:
        'Smooth stones: round domed checks and radios, tall domed keys, '
        'convex chips, a deep relief.',
    style: pebbleStyle,
    colors: pebbleColors,
  ),
  NeumorphicPreset(
    id: 'linen',
    name: 'Linen',
    description:
        'Quiet print, calm and roomy: tall controls, small corners, a low '
        'relief in soft light, slim checks and switch.',
    style: linenStyle,
    colors: linenColors,
  ),
  NeumorphicPreset(
    id: 'moonstone',
    name: 'Moonstone',
    description:
        'Dark-first: keys, fields and round icon keys dished into the '
        'stone, under a cool blue accent.',
    style: moonstoneStyle,
    colors: moonstoneColors,
  ),
  NeumorphicPreset(
    id: 'hairline',
    name: 'Hairline',
    description:
        'The relief let down until almost nothing is left of it, and a fine '
        'line round every part in its place.',
    style: hairlineStyle,
    colors: neumorphismColors,
  ),
];

/// The look's style untouched.
NeumorphicThemeData neumorphismStyle(NeumorphicColors colors) =>
    NeumorphicThemeData(colors: colors);

/// The look's own colours, Porcelain's.
NeumorphicColors neumorphismColors(Brightness brightness) =>
    NeumorphicThemeData.porcelain(brightness).colors;

/// [theme] with the shapes its buttons and fields name, Pillow's capsules and Pebble's stones, as round as its scale: a
/// capsule's end is the most a round end reaches, a stone's corner a control's. A shape rather than corners, as the
/// words of a button keep clear of its shape alone.
NeumorphicThemeData shapedKeys(NeumorphicThemeData theme) {
  final shapes = theme.shapes;
  NeumorphicStyle? cut(NeumorphicStyle? style) {
    final OutlinedBorder shape;
    switch (style?.shape?.resolve(const {})) {
      case NeumorphicStadiumBorder():
        shape = NeumorphicStadiumBorder(
          maxRadius: shapes.corners.fullMaxRadius ?? 24,
        );
      case NeumorphicRoundedBorder():
        shape = shapes.corner(shapes.control);
      default:
        return style;
    }
    return style!.copyWith(shape: WidgetStatePropertyAll(shape));
  }

  return theme.copyWith(
    buttonStyle: cut(theme.buttonStyle),
    filledButtonStyle: cut(theme.filledButtonStyle),
    textButtonStyle: cut(theme.textButtonStyle),
    textFieldStyle: cut(theme.textFieldStyle),
  );
}

/// Pillow: capsule keys, chips and fields; swelling (convex) faces; 18 px controls and 28 px slabs; a wider blur; one
/// density step out (controls 52 high); a slower press.
NeumorphicThemeData pillowStyle(NeumorphicColors colors) {
  const capsule = NeumorphicStyle(
    shape: WidgetStatePropertyAll(NeumorphicStadiumBorder()),
  );
  return shapedKeys(
    NeumorphicThemeData(
      colors: colors,
      density: const NeumorphicDensity(horizontal: 1, vertical: 1),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 8,
          small: 12,
          medium: 18,
          large: 28,
          extraLarge: 32,
          fullMaxRadius: 40,
        ),
        depth: 1.1,
      ),
      relief: NeumorphicReliefStyle.standard.copyWith(
        form: NeumorphicForm.convex,
        blur: 1.35,
        intensity: .95,
      ),
      motion: const NeumorphicMotion(
        press: Duration(milliseconds: 220),
        state: Duration(milliseconds: 200),
        move: Duration(milliseconds: 240),
        raise: Duration(milliseconds: 300),
        travel: Duration(milliseconds: 340),
        leave: Duration(milliseconds: 160),
      ),
      buttonStyle: capsule,
      filledButtonStyle: capsule,
      textButtonStyle: capsule,
      textFieldStyle: capsule,
    ),
  );
}

/// Pillow's colours: a blush stone wall and coral.
NeumorphicColors pillowColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFFE9E1DA),
      pigment: const Color(0xFFD0604A),
      brightness: brightness,
    ).colors;

/// Console: compact controls, 4 to 14 px corners, a shallow crisp relief (depth 0.8, blur 0.7, intensity 1.1), a
/// focus that lifts a little further, quick motion.
NeumorphicThemeData consoleStyle(NeumorphicColors colors) =>
    NeumorphicThemeData(
      colors: colors,
      density: NeumorphicDensity.compact,
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 4,
          small: 6,
          medium: 8,
          large: 12,
          extraLarge: 14,
          fullMaxRadius: 12,
        ),
        depth: .8,
      ),
      relief: NeumorphicReliefStyle.standard.copyWith(
        form: NeumorphicForm.flat,
        blur: .7,
        intensity: 1.1,
        focusLift: 1.2,
      ),
      motion: const NeumorphicMotion(
        press: Duration(milliseconds: 100),
        state: Duration(milliseconds: 100),
        move: Duration(milliseconds: 120),
        raise: Duration(milliseconds: 150),
        travel: Duration(milliseconds: 200),
        leave: Duration(milliseconds: 90),
      ),
    );

/// Console's colours: a cool grey panel and a signal orange.
NeumorphicColors consoleColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFFD3D8DE),
      pigment: const Color(0xFFD9601C),
      brightness: brightness,
    ).colors;

/// Pebble: smooth stones. Round domed checks and radios at 32, domed keys 52 high with 22 px corners and round icon
/// keys, convex chips, 56 high fields, a bigger switch, and a deep relief (depth 1.35, intensity 1.1).
NeumorphicThemeData pebbleStyle(NeumorphicColors colors) {
  const domed = {
    NeumorphicReliefStyle.slot: WidgetStatePropertyAll(
      NeumorphicReliefStyle(form: NeumorphicForm.dome),
    ),
  };
  const stone = NeumorphicStyle(
    shape: WidgetStatePropertyAll(NeumorphicRoundedBorder()),
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(52)),
    slots: domed,
  );
  return shapedKeys(
    NeumorphicThemeData(
      colors: colors,
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 10,
          small: 14,
          medium: 22,
          large: 30,
          extraLarge: 34,
          fullMaxRadius: 28,
        ),
        depth: 1.35,
      ),
      relief: NeumorphicReliefStyle.standard.copyWith(intensity: 1.1),
      buttonStyle: stone,
      filledButtonStyle: stone,
      iconButtonStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(52)),
        slots: domed,
      ),
      checkboxStyle: const NeumorphicStyle(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
        fixedSize: WidgetStatePropertyAll(Size.square(32)),
        slots: domed,
      ),
      radioStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(32)),
        slots: domed,
      ),
      switchStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size(64, 36)),
      ),
      chipStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(44)),
        slots: {
          NeumorphicReliefStyle.slot: WidgetStatePropertyAll(
            NeumorphicReliefStyle(form: NeumorphicForm.convex),
          ),
        },
      ),
      segmentedButtonStyle: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(52)),
      ),
      // At least this tall: it grows with its lines and with the reader's letters.
      textFieldStyle: const NeumorphicStyle(
        shape: WidgetStatePropertyAll(NeumorphicRoundedBorder()),
        minimumSize: WidgetStatePropertyAll(Size(0, 56)),
      ),
    ),
  );
}

/// Pebble's colours: a sage stone wall and jade, its marks a lighter jade in dark mode.
NeumorphicColors pebbleColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFFD8DDD5),
      pigment: const Color(0xFF3B7A63),
      brightness: brightness,
    ).colors.copyWith(
      pigmentMark: brightness == Brightness.dark
          ? const Color(0xFF6BB598)
          : null,
    );

/// Linen: quiet print, calm and roomy. Two density steps taller (controls 56 high, at the look's own widths), small
/// squared corners (8 px controls), a low relief (depth 0.6, intensity 0.7) in a softer light (blur 1.2) on one-tone faces,
/// fields sunk half as deep again as its keys stand, slim 24 px checks and a slim switch, unhurried motion, and a
/// focus that lifts half as far again so it still shows on the shallow faces.
NeumorphicThemeData linenStyle(NeumorphicColors colors) => NeumorphicThemeData(
  colors: colors,
  density: const NeumorphicDensity(vertical: 2),
  shapeScheme: const RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 4,
      small: 6,
      medium: 8,
      large: 12,
      extraLarge: 16,
      fullMaxRadius: 24,
    ),
    depth: .6,
  ),
  relief: NeumorphicReliefStyle.standard.copyWith(
    form: NeumorphicForm.flat,
    intensity: .7,
    blur: 1.2,
    focusLift: 1.5,
  ),
  motion: const NeumorphicMotion(
    press: Duration(milliseconds: 200),
    state: Duration(milliseconds: 220),
    move: Duration(milliseconds: 260),
    raise: Duration(milliseconds: 280),
    travel: Duration(milliseconds: 320),
  ),
  textFieldStyle: const NeumorphicStyle(depth: WidgetStatePropertyAll(.5)),
  checkboxStyle: const NeumorphicStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(24)),
  ),
  switchStyle: const NeumorphicStyle(
    fixedSize: WidgetStatePropertyAll(Size(52, 26)),
  ),
);

/// Linen's colours: a warm linen wall and ink blue, its marks a lighter blue in dark mode.
NeumorphicColors linenColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFFEEEAE2),
      pigment: const Color(0xFF2F4A7A),
      brightness: brightness,
    ).colors.copyWith(
      pigmentMark: brightness == Brightness.dark
          ? const Color(0xFF86A2DA)
          : null,
    );

/// Moonstone: dished. Keys, icon keys and fields are concave in their own tones, so each reads pressed into the stone
/// at a glance, while the act stays a raised face of the cool blue; round icon keys and radios, 30 px squircle checks,
/// 16 px controls and 24 px slabs, a slightly stronger light (intensity 1.15).
NeumorphicThemeData moonstoneStyle(NeumorphicColors colors) {
  final dished = <RawStyleSlot<Object?>, WidgetStateProperty<Object?>>{
    NeumorphicReliefStyle.slot: const WidgetStatePropertyAll(
      NeumorphicReliefStyle(form: NeumorphicForm.concave),
    ),
  };
  final ground = WidgetStatePropertyAll(colors.background);
  return NeumorphicThemeData(
    colors: colors,
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 8,
        small: 10,
        medium: 16,
        large: 24,
        extraLarge: 24,
        fullMaxRadius: 24,
      ),
      depth: 1,
    ),
    relief: NeumorphicReliefStyle.standard.copyWith(
      form: NeumorphicForm.concave,
      intensity: 1.15,
    ),
    buttonStyle: NeumorphicStyle(backgroundColor: ground, slots: dished),
    // buttonStyle is every button's, the act's too: the act keeps the accent, undished, its words in the accent's ink.
    filledButtonStyle: NeumorphicStyle(
      backgroundColor: WidgetStatePropertyAll(colors.accent),
      slots: const {
        NeumorphicReliefStyle.slot: WidgetStatePropertyAll(
          NeumorphicReliefStyle(form: NeumorphicForm.flat),
        ),
      },
    ),
    iconButtonStyle: NeumorphicStyle(backgroundColor: ground, slots: dished),
    textFieldStyle: NeumorphicStyle(backgroundColor: ground, slots: dished),
    checkboxStyle: const NeumorphicStyle(
      corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.small)),
      fixedSize: WidgetStatePropertyAll(Size.square(30)),
    ),
    radioStyle: const NeumorphicStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(30)),
    ),
  );
}

/// Moonstone's colours: a blue slate wall (pale in light mode) and a cool blue.
NeumorphicColors moonstoneColors(Brightness brightness) =>
    NeumorphicThemeData.from(
      background: const Color(0xFF2A3140),
      pigment: const Color(0xFF5E9BF0),
      brightness: brightness,
    ).colors;

/// Hairline: a tenth of the relief. Below a fifth the look draws a fine line round every part in place of the shadows.
/// Its colours are the look's own.
NeumorphicThemeData hairlineStyle(NeumorphicColors colors) =>
    NeumorphicThemeData(
      colors: colors,
      relief: NeumorphicReliefStyle.standard.copyWith(intensity: .1),
    );
