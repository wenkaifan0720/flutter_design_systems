// Gallery styles from the package example. Each recipe uses the public theme API.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCorner, RawCorners;

/// A preset: its name, a line on what it is, its style and its own colours.
class BrutalPreset {
  /// A preset called [name].
  const BrutalPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.colors,
    this.palettes = const [],
  });

  /// A short id (`ledger`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line. A preset whose identity is its colours says so,
  /// and is shown in them first.
  final String description;

  /// Its style on [colors]: everything but the colours.
  final BrutalThemeData Function(BrutalColors colors) style;

  /// Its own colours in light and dark mode.
  final BrutalColors Function(Brightness brightness) colors;

  /// The palettes drawn for it, its own first; empty where any palette suits
  /// it.
  final List<BrutalPresetPalette> palettes;

  /// The preset in its own colours.
  BrutalThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The default and the gallery styles.
const brutalPresets = <BrutalPreset>[
  BrutalPreset(
    id: 'brutal',
    name: 'Brutal',
    description:
        'The look as it ships: square, a 2 px rule, a hard ink shadow.',
    style: brutalStyle,
    colors: brutalColors,
  ),
  BrutalPreset(
    id: 'ledger',
    name: 'Ledger',
    description:
        "A quiet working tool: a short shadow in the blue block, compact "
        "controls that don't move when pressed, a focus outline.",
    style: ledgerStyle,
    colors: ledgerColors,
  ),
  BrutalPreset(
    id: 'billboard',
    name: 'Billboard',
    description:
        'Louder than the default: capitals tracked wide, a 4 px rule, a 10 px '
        'striped shadow.',
    style: billboardStyle,
    colors: billboardColors,
  ),
  BrutalPreset(
    id: 'newsprint',
    name: 'Newsprint',
    description:
        'Ink and paper only, its identity in its colours (shown in them '
        'first): a 3 px double rule and a halftone shadow.',
    style: newsprintStyle,
    colors: newsprintColors,
  ),
  BrutalPreset(
    id: 'sticker',
    name: 'Pop sticker',
    description:
        '16 px corners and pill buttons and chips, a heavy hatched shadow, '
        'controls that lift.',
    style: stickerStyle,
    colors: stickerColors,
  ),
  BrutalPreset(
    id: 'building_blocks',
    name: 'Building blocks',
    description:
        'A box of toy bricks: pieces with small round corners and a short '
        'black shadow on a pale coloured page.',
    style: buildingBlocksStyle,
    colors: buildingBlocksColors,
    palettes: buildingBlocksPalettes,
  ),
];

/// A palette drawn for one preset.
class BrutalPresetPalette {
  /// A palette called [name].
  const BrutalPresetPalette({
    required this.id,
    required this.name,
    required this.colors,
  });

  /// A short id (`building_blocks_green`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// Its colours in light or dark mode.
  final BrutalColors Function(Brightness brightness) colors;
}

/// The colours of the palette [id] among every preset's own.
BrutalColors brutalPresetPalette(String id, Brightness brightness) =>
    [for (final preset in brutalPresets) ...preset.palettes]
        .firstWhere((palette) => palette.id == id)
        .colors(brightness);

/// The look's style untouched.
BrutalThemeData brutalStyle(BrutalColors colors) =>
    BrutalThemeData(colors: colors);

/// The look's own colours.
BrutalColors brutalColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? const BrutalColors.dark()
    : const BrutalColors.light();

/// Ledger: square, a 2 px rule, a short solid shadow in the blue block,
/// compact controls that don't move when pressed, words as written and a
/// focus outline.
BrutalThemeData ledgerStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  density: BrutalDensity.compact,
  shadow: BrutalShadow(offset: const Offset(3, 3), color: colors.blue),
  press: BrutalPress.none,
  lettering: BrutalLettering.asWritten,
  focusStyle: const BrutalFocusStyle(form: BrutalFocusForm.outline),
);

/// Ledger's colours: a deep blue signal, cool pastel blocks.
BrutalColors ledgerColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        signal: dark ? const Color(0xFF8EA6FF) : const Color(0xFF1D3FBF),
        onSignal: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
        lead: const Color(0xFFC9D3FF),
        blue: const Color(0xFF7C9CFF),
        pink: const Color(0xFFB8E8D2),
        violet: const Color(0xFFD9CCFF),
      );
}

/// Billboard: capitals tracked wide, a 4 px rule, a 10 px striped shadow.
/// Give it a poster face of your own through `typeface:`.
BrutalThemeData billboardStyle(BrutalColors colors) {
  final words = BrutalTextTheme.from(colors);
  return BrutalThemeData(
    colors: colors,
    textTheme: words.copyWith(
      headline: words.headline.copyWith(fontSize: 34, letterSpacing: -1),
      title: words.title.copyWith(fontSize: 22),
      label: words.label.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    ),
    borderWidth: 4,
    shadow: const BrutalShadow(
      offset: Offset(10, 10),
      fill: BrutalShadowFill.striped,
    ),
  );
}

/// Billboard's colours: a hot pink signal over yellow, cyan and pink blocks.
BrutalColors billboardColors(Brightness brightness) =>
    (brightness == Brightness.dark
            ? const BrutalColors.dark()
            : const BrutalColors.light())
        .copyWith(
          signal: const Color(0xFFFF2E88),
          onSignal: const Color(0xFF000000),
          lead: const Color(0xFFFFE14D),
          blue: const Color(0xFF3DE0FF),
          pink: const Color(0xFFFF8AD8),
          violet: const Color(0xFFFFB238),
        );

/// Newsprint: a 3 px double rule and a halftone (dotted) shadow.
BrutalThemeData newsprintStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  borderWidth: 3,
  borderLine: BrutalBorderLine.double,
  shadow: const BrutalShadow(
    offset: Offset(6, 6),
    fill: BrutalShadowFill.dotted,
    weight: 1.5,
  ),
);

/// Newsprint's colours, its identity: cream stock, newsprint greys for every
/// block, the ink as the signal.
BrutalColors newsprintColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final paper = dark ? const Color(0xFF1B1915) : const Color(0xFFF3EBD8);
  final ink = dark ? const Color(0xFFF3EBD8) : const Color(0xFF15130F);
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        paper: paper,
        surface: dark ? const Color(0xFF25221C) : const Color(0xFFFBF6EA),
        foreground: ink,
        textMuted: dark ? const Color(0xFFBDB29C) : const Color(0xFF5A5346),
        signal: ink,
        onSignal: paper,
        lead: const Color(0xFFE4DCC8),
        blue: const Color(0xFFD3CAB4),
        pink: const Color(0xFFEDE6D4),
        violet: const Color(0xFFC9C0A9),
      );
}

/// Pop sticker: 16 px corners and pill buttons and chips, a heavy hatched
/// shadow, controls that lift as they are pressed, words as written.
BrutalThemeData stickerStyle(BrutalColors colors) {
  const pill = BrutalStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
  );
  return BrutalThemeData(
    colors: colors,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    shadow: const BrutalShadow(
      offset: Offset(6, 6),
      fill: BrutalShadowFill.hatched,
      weight: 3,
    ),
    press: BrutalPress.lift,
    lettering: BrutalLettering.asWritten,
    filledButtonStyle: pill,
    framedButtonStyle: pill,
    chipStyle: pill,
  );
}

/// Pop sticker's colours: a magenta signal, pink and yellow blocks.
BrutalColors stickerColors(Brightness brightness) =>
    (brightness == Brightness.dark
            ? const BrutalColors.dark()
            : const BrutalColors.light())
        .copyWith(
          signal: const Color(0xFFD6246E),
          onSignal: const Color(0xFFFFFFFF),
          lead: const Color(0xFFFFE14D),
          blue: const Color(0xFFFF9AD5),
          pink: const Color(0xFFFFC94D),
          violet: const Color(0xFFFFB3E0),
        );

/// Building blocks: 5 px corners, a 2 px rule, a short solid shadow and words
/// as written.
BrutalThemeData buildingBlocksStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
  shadow: const BrutalShadow(offset: Offset(4, 4)),
  lettering: BrutalLettering.asWritten,
);

/// Building blocks' colours: a sky blue page, a blue signal, and red, yellow
/// and green blocks; a deep blue page in dark mode.
BrutalColors buildingBlocksColors(Brightness brightness) => _blocks(
  brightness,
  page: const Color(0xFFDBEAFE),
  signal: const Color(0xFF5294FF),
  darkPage: const Color(0xFF14203F),
  darkSurface: const Color(0xFF1E2D57),
);

/// Building blocks on a green page.
BrutalColors buildingBlocksGreenColors(Brightness brightness) => _blocks(
  brightness,
  page: const Color(0xFFD9F5E3),
  signal: const Color(0xFF2FCB7A),
  darkPage: const Color(0xFF10291F),
  darkSurface: const Color(0xFF183C2D),
);

/// Building blocks on a yellow page.
BrutalColors buildingBlocksYellowColors(Brightness brightness) => _blocks(
  brightness,
  page: const Color(0xFFFFF1C2),
  signal: const Color(0xFFFF9F1C),
  darkPage: const Color(0xFF2B2210),
  darkSurface: const Color(0xFF3F3218),
);

/// Building blocks' palettes: the page, and the piece to press.
const buildingBlocksPalettes = <BrutalPresetPalette>[
  BrutalPresetPalette(
    id: 'building_blocks',
    name: 'Blue',
    colors: buildingBlocksColors,
  ),
  BrutalPresetPalette(
    id: 'building_blocks_green',
    name: 'Green',
    colors: buildingBlocksGreenColors,
  ),
  BrutalPresetPalette(
    id: 'building_blocks_yellow',
    name: 'Yellow',
    colors: buildingBlocksYellowColors,
  ),
];

/// White pieces on [page], the one to press in [signal].
BrutalColors _blocks(
  Brightness brightness, {
  required Color page,
  required Color signal,
  required Color darkPage,
  required Color darkSurface,
}) {
  final dark = brightness == Brightness.dark;
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        paper: dark ? darkPage : page,
        surface: dark ? darkSurface : const Color(0xFFFFFFFF),
        signal: signal,
        onSignal: const Color(0xFF000000),
        lead: const Color(0xFFFACC00),
        blue: const Color(0xFF7DB2FF),
        pink: const Color(0xFFFF8A8C),
        violet: const Color(0xFF05E17A),
      );
}
