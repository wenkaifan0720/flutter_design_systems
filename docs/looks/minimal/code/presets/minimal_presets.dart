// Seven ways to make Minimal an app's own, written with the look's public API
// only (README "Make it yours"). Each preset is a style and its own colours,
// apart: the style (corners, lines, type, density, cards, dividers, depth,
// icon stroke and part themes) reads colours by role only, so it lays over
// any palette's theme (Minimal's own, an app's, a palette a demo offers), and
// the colours give its theme in light and dark mode. The later ones leave
// what the look itself keeps to where their idea asks for it: Bento's boxes
// are raised and its buttons are pills, Magazine's fields are a line. Every
// one keeps the same corner on each side, lines no heavier than 1, an icon
// stroke Lucide cuts (1.5 to 2) and a 40 px target. Copy the one nearest your
// brand and change what you like; none is part of the package's API.
//
// Magazine's headings are set in Bodoni Moda and Dairy's in Outfit, both under
// the SIL Open Font License: copy the file and its licence from this example's
// assets/fonts and list it under `fonts:` in your own pubspec.yaml, as this
// example's does.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A preset: a style and its own colours.
class MinimalPreset {
  /// A preset called [name], [description] in a line, drawn by [style] over
  /// its own [colors] or any palette's theme.
  const MinimalPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.colors,
    required this.style,
    this.palettes = const [],
  });

  /// A short id (`console`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in one line.
  final String description;

  /// Its own colours in light or dark mode: a theme whose colours are the
  /// preset's, everything else the look's.
  final MinimalThemeData Function(Brightness brightness) colors;

  /// Its style over [palette], a theme in any palette's colours: corners,
  /// lines, type, density, cards, dividers, depth and part themes, the
  /// palette's colours kept.
  final MinimalThemeData Function(MinimalThemeData palette) style;

  /// The palettes drawn for it, its own first; empty where any palette suits
  /// it.
  final List<MinimalPresetPalette> palettes;

  /// The preset in its own colours.
  MinimalThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the seven presets.
const minimalPresets = <MinimalPreset>[
  MinimalPreset(
    id: 'minimal',
    name: 'Minimal',
    description:
        'The look as it ships: its own palette, hairlines, 8 px corners and '
        'Geist.',
    colors: MinimalThemeData.standard,
    style: minimalStyle,
  ),
  MinimalPreset(
    id: 'console',
    name: 'Console',
    description:
        'A terminal of a tool: cyan on slate, Geist Mono for every word, '
        'square corners, 28 px controls, 14 px checks and cards set into '
        'the page.',
    colors: consoleColors,
    style: consoleStyle,
  ),
  MinimalPreset(
    id: 'paper',
    name: 'Paper',
    description:
        'A sheet of warm paper: a cream page, terracotta, 12 px corners, roomy '
        '44 px controls, 22 px choices and rows apart by space.',
    colors: paperColors,
    style: paperStyle,
    palettes: paperPalettes,
  ),
  MinimalPreset(
    id: 'bento',
    name: 'Bento',
    description:
        'A lunch box: no lines, white boxes on a grey tray, every group of '
        'rows in its own box, and buttons as pills.',
    colors: bentoColors,
    style: bentoStyle,
    palettes: bentoPalettes,
  ),
  MinimalPreset(
    id: 'magazine',
    name: 'Magazine',
    description:
        'A printed page: large headings in Bodoni Moda, square corners, wide '
        'air, black ink, and fields that are a line to write on.',
    colors: magazineColors,
    style: magazineStyle,
    palettes: magazinePalettes,
  ),
  MinimalPreset(
    id: 'flip_phone',
    name: 'Flip phone',
    description:
        'A phone menu from 2003: square white boxes in thin dark outlines on '
        'lavender, with lime for the second button.',
    colors: flipPhoneColors,
    style: flipPhoneStyle,
    palettes: flipPhonePalettes,
  ),
  MinimalPreset(
    id: 'dairy',
    name: 'Dairy',
    description:
        'A milk carton: one ink prints every heading, label and button in '
        'round Outfit on butter.',
    colors: dairyColors,
    style: dairyStyle,
    palettes: dairyPalettes,
  ),
  MinimalPreset(
    id: 'merge',
    name: 'Merge',
    description:
        'A code review: green for the one button that finishes it, grey for '
        'the others, blue links, 6 px corners and labels as outlined pills.',
    colors: mergeColors,
    style: mergeStyle,
    palettes: mergePalettes,
  ),
];

/// A palette drawn for one preset, in light and in dark mode.
class MinimalPresetPalette {
  /// A palette called [name].
  const MinimalPresetPalette({
    required this.id,
    required this.name,
    required this.neutral,
    required this.light,
    required this.dark,
  });

  /// A short id (`bento_nori`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// The grey its other roles are tinted toward.
  final Color neutral;

  /// Its colours in light mode.
  final MinimalPresetPage light;

  /// Its colours in dark mode.
  final MinimalPresetPage dark;

  /// Its theme: the accent and the neutral give every role
  /// ([MinimalThemeData.from]), then the page's own colours take their places.
  MinimalThemeData theme(Brightness brightness) {
    final page = brightness == Brightness.dark ? dark : light;
    final theme = MinimalThemeData.from(
      primary: page.primary,
      neutral: neutral,
      brightness: brightness,
    );
    return theme.copyWith(
      id: id,
      colors: theme.colors.copyWith(
        background: page.page,
        card: page.card,
        muted: page.muted,
        sunken: page.sunken,
        border: page.border,
        borderStrong: page.borderStrong,
        input: page.quiet,
        foreground: page.ink,
        mutedForeground: page.quiet,
        textTertiary: page.quiet,
        surfaceInverse: page.ink,
        textInverse: page.page,
        primaryText: page.primary,
        destructive: page.danger,
        destructiveText: page.danger,
        success: page.success,
        onSuccess: page.success == null ? null : const Color(0xFFFFFFFF),
        successText: page.successText,
        info: page.primary,
        ring: page.primary,
        selection: page.muted,
      ),
    );
  }
}

/// The colours of a page that is not white: the page, what stands on it, the
/// lines and the words.
class MinimalPresetPage {
  /// Every colour, as given.
  const MinimalPresetPage({
    required this.primary,
    required this.ink,
    required this.quiet,
    required this.page,
    required this.card,
    required this.muted,
    required this.sunken,
    required this.border,
    required this.borderStrong,
    this.danger,
    this.success,
    this.successText,
  });

  /// The accent.
  final Color primary;

  /// Titles and values.
  final Color ink;

  /// Captions, idle glyphs and the edge of an empty checkbox.
  final Color quiet;

  /// The page.
  final Color page;

  /// Cards, menus and the bars.
  final Color card;

  /// The quiet fill.
  final Color muted;

  /// A well below the page.
  final Color sunken;

  /// The hairlines.
  final Color border;

  /// A firmer line.
  final Color borderStrong;

  /// The red of a destructive button and an error, where the one that would
  /// be drawn for the accent sits badly on the page.
  final Color? danger;

  /// The green that white words stand on, where the page has one of its own.
  final Color? success;

  /// That green as words on the page.
  final Color? successText;
}

/// The theme of the palette [id] among every preset's own.
MinimalThemeData minimalPresetPalette(String id, Brightness brightness) =>
    [for (final preset in minimalPresets) ...preset.palettes]
        .firstWhere((palette) => palette.id == id)
        .theme(brightness);

/// The look untouched: any palette as it is.
MinimalThemeData minimalStyle(MinimalThemeData palette) => palette;

/// Console's colours: cyan on slate greys.
MinimalThemeData consoleColors(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFF0891B2),
  neutral: const Color(0xFF64748B),
  brightness: brightness,
);

/// Console, a terminal of a tool: Geist Mono for every word, square corners
/// (chips and segments too), two density steps closer (28 px controls),
/// 14 px checks, a 28 × 16 switch, tight buttons, the finer icon cut and
/// cards set into the page.
MinimalThemeData consoleStyle(MinimalThemeData palette) {
  const choice = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(14)),
  );
  const button = MinimalStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
  );
  return palette.copyWith(
    typeface: const MinimalTypeface(sans: MinimalTypeface.geistMono),
    density: MinimalDensity.compact,
    shapeScheme: const MinimalShapes(radius: 0).scheme,
    cardTreatment: MinimalCardTreatment.inset,
    iconStroke: 1.5,
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button,
      ghostButton: button,
      destructiveButton: button,
      checkbox: choice,
      radio: choice,
      switchTheme: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size(28, 16)),
      ),
    ),
  );
}

/// Paper's colours: terracotta on a cream page.
MinimalThemeData paperColors(Brightness brightness) =>
    paperPalettes.first.theme(brightness);

/// Paper, warm and soft: 12 px corners and a soft 6 px check, roomy 44 px
/// controls with wide buttons, 40 px chips, 22 px choices on a 44 × 26
/// switch, medium-weight headings, airy reading lines and rows set apart
/// by space, not rules.
MinimalThemeData paperStyle(MinimalThemeData palette) {
  final text = palette.text;
  TextStyle medium(TextStyle s) => s.copyWith(fontWeight: FontWeight.w500);
  // At least this tall: a text area grows past it.
  const field = MinimalStyle(minimumSize: WidgetStatePropertyAll(Size(0, 44)));
  const control = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(44)),
  );
  const button = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(44)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 22)),
  );
  const pill = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
  );
  const choice = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(22)),
  );
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 6,
        small: 12,
        medium: 14,
        large: 20,
        extraLarge: 24,
      ),
    ),
    density: const MinimalDensity(horizontal: 1, vertical: 2),
    dividers: const MinimalDividers.none(gap: 8),
    text: text.copyWith(
      hero: medium(text.hero),
      display: medium(text.display),
      h1: medium(text.h1),
      h2: medium(text.h2),
      h3: medium(text.h3),
      body: text.body.copyWith(height: 22 / 14),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button,
      ghostButton: button,
      destructiveButton: button,
      iconButton: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(44)),
      ),
      textField: field,
      select: control,
      segmentedButton: control,
      filter: pill,
      chip: pill,
      checkbox: choice,
      radio: choice,
      switchTheme: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size(44, 26)),
      ),
    ),
  );
}

/// Paper's palettes: three inks on one cream page.
const paperPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'paper',
    name: 'Terracotta',
    neutral: Color(0xFF8B7355),
    light: MinimalPresetPage(
      primary: Color(0xFFA84A23),
      ink: Color(0xFF2A2018),
      quiet: Color(0xFF6B5B47),
      page: Color(0xFFF6EFE3),
      card: Color(0xFFFFFCF6),
      muted: Color(0xFFEDE3D2),
      sunken: Color(0xFFF0E7D8),
      border: Color(0xFFE2D5BF),
      borderStrong: Color(0xFFCBB999),
      danger: Color(0xFFA11D33),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFD9794E),
      ink: Color(0xFFF0E6D8),
      quiet: Color(0xFFB8A78F),
      page: Color(0xFF1C1713),
      card: Color(0xFF262019),
      muted: Color(0xFF322A21),
      sunken: Color(0xFF2C251D),
      border: Color(0xFF3B3228),
      borderStrong: Color(0xFF5A4D3E),
      danger: Color(0xFFE0566B),
    ),
  ),
  MinimalPresetPalette(
    id: 'paper_ink',
    name: 'Blue ink',
    neutral: Color(0xFF8B7355),
    light: MinimalPresetPage(
      primary: Color(0xFF2B4A8F),
      ink: Color(0xFF2A2018),
      quiet: Color(0xFF6B5B47),
      page: Color(0xFFF6EFE3),
      card: Color(0xFFFFFCF6),
      muted: Color(0xFFEDE3D2),
      sunken: Color(0xFFF0E7D8),
      border: Color(0xFFE2D5BF),
      borderStrong: Color(0xFFCBB999),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF8FAAE8),
      ink: Color(0xFFF0E6D8),
      quiet: Color(0xFFB8A78F),
      page: Color(0xFF1C1713),
      card: Color(0xFF262019),
      muted: Color(0xFF322A21),
      sunken: Color(0xFF2C251D),
      border: Color(0xFF3B3228),
      borderStrong: Color(0xFF5A4D3E),
    ),
  ),
  MinimalPresetPalette(
    id: 'paper_moss',
    name: 'Moss',
    neutral: Color(0xFF8B7355),
    light: MinimalPresetPage(
      primary: Color(0xFF46632F),
      ink: Color(0xFF2A2018),
      quiet: Color(0xFF6B5B47),
      page: Color(0xFFF6EFE3),
      card: Color(0xFFFFFCF6),
      muted: Color(0xFFEDE3D2),
      sunken: Color(0xFFF0E7D8),
      border: Color(0xFFE2D5BF),
      borderStrong: Color(0xFFCBB999),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFA5C182),
      ink: Color(0xFFF0E6D8),
      quiet: Color(0xFFB8A78F),
      page: Color(0xFF1C1713),
      card: Color(0xFF262019),
      muted: Color(0xFF322A21),
      sunken: Color(0xFF2C251D),
      border: Color(0xFF3B3228),
      borderStrong: Color(0xFF5A4D3E),
    ),
  ),
];

/// Bento's colours: white on a grey tray, and one blue.
MinimalThemeData bentoColors(Brightness brightness) =>
    bentoPalettes.first.theme(brightness);

/// Bento, a lunch box: no rules and no frames. A box stands off the tray by its fill
/// and a small shadow, a group of rows shares one box, a field is a well in
/// it and everything pressed is a pill.
MinimalThemeData bentoStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  const none = WidgetStatePropertyAll(BorderSide.none);
  const pill = WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder());
  const tall = WidgetStatePropertyAll(Size.fromHeight(36));
  const wide = WidgetStatePropertyAll<EdgeInsetsGeometry>(
    EdgeInsets.symmetric(horizontal: 16),
  );
  const button = MinimalStyle(shape: pill, fixedSize: tall, padding: wide);
  final quiet = WidgetStatePropertyAll(colors.muted);
  // At least this tall: a text area grows past it.
  final well = MinimalStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
    side: none,
    backgroundColor: WidgetStatePropertyAll(colors.sunken),
  );
  final small = MinimalStyle(
    shape: pill,
    // The chosen one alone has a line.
    side: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? BorderSide(color: colors.foreground)
          : BorderSide.none,
    ),
    backgroundColor: quiet,
  );
  return palette.copyWith(
    hairline: 0,
    cardTreatment: MinimalCardTreatment.raised,
    dividers: const MinimalDividers.none(gap: 2),
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 6,
        small: 12,
        medium: 20,
        large: 20,
        extraLarge: 24,
      ),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(side: none, backgroundColor: quiet),
      ghostButton: button,
      destructiveButton: button,
      iconButton: const MinimalStyle(shape: pill),
      textField: well,
      numberField: small,
      // A search stands on the tray, not in a box.
      searchField: well.copyWith(
        backgroundColor: WidgetStatePropertyAll(colors.card),
      ),
      chip: small,
      filter: small,
      segmentedButton: MinimalStyle(
        shape: pill,
        fixedSize: tall,
        side: none,
        backgroundColor: WidgetStatePropertyAll(colors.card),
      ),
      tag: const MinimalStyle(shape: pill, side: none),
    ),
  );
}

/// Bento's palettes: one tray, and the one colour in it.
const bentoPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'bento',
    name: 'Blue',
    neutral: Color(0xFF71717A),
    light: MinimalPresetPage(
      primary: Color(0xFF0B63D1),
      ink: Color(0xFF18181B),
      quiet: Color(0xFF5F5F69),
      page: Color(0xFFF1F1F3),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE4E4E8),
      sunken: Color(0xFFE9E9ED),
      border: Color(0xFFE4E4E8),
      borderStrong: Color(0xFFD0D0D7),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF5A9EF5),
      ink: Color(0xFFF4F4F5),
      quiet: Color(0xFFA1A1AA),
      page: Color(0xFF09090B),
      card: Color(0xFF1A1A1E),
      muted: Color(0xFF2A2A30),
      sunken: Color(0xFF26262B),
      border: Color(0xFF2A2A30),
      borderStrong: Color(0xFF44444D),
    ),
  ),
  MinimalPresetPalette(
    id: 'bento_tomato',
    name: 'Tomato',
    neutral: Color(0xFF71717A),
    light: MinimalPresetPage(
      primary: Color(0xFFB8341A),
      ink: Color(0xFF18181B),
      quiet: Color(0xFF5F5F69),
      page: Color(0xFFF1F1F3),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE4E4E8),
      sunken: Color(0xFFE9E9ED),
      border: Color(0xFFE4E4E8),
      borderStrong: Color(0xFFD0D0D7),
      danger: Color(0xFF9E1B3C),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFFF7A5C),
      ink: Color(0xFFF4F4F5),
      quiet: Color(0xFFA1A1AA),
      page: Color(0xFF09090B),
      card: Color(0xFF1A1A1E),
      muted: Color(0xFF2A2A30),
      sunken: Color(0xFF26262B),
      border: Color(0xFF2A2A30),
      borderStrong: Color(0xFF44444D),
      danger: Color(0xFFE0566B),
    ),
  ),
  MinimalPresetPalette(
    id: 'bento_nori',
    name: 'Nori',
    neutral: Color(0xFF71717A),
    light: MinimalPresetPage(
      primary: Color(0xFF1F6B4A),
      ink: Color(0xFF18181B),
      quiet: Color(0xFF5F5F69),
      page: Color(0xFFF1F1F3),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE4E4E8),
      sunken: Color(0xFFE9E9ED),
      border: Color(0xFFE4E4E8),
      borderStrong: Color(0xFFD0D0D7),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF5CC795),
      ink: Color(0xFFF4F4F5),
      quiet: Color(0xFFA1A1AA),
      page: Color(0xFF09090B),
      card: Color(0xFF1A1A1E),
      muted: Color(0xFF2A2A30),
      sunken: Color(0xFF26262B),
      border: Color(0xFF2A2A30),
      borderStrong: Color(0xFF44444D),
    ),
  ),
];

/// The line under Magazine's fields. Flutter's own [LinearBorder] draws its
/// bottom line from the left of the canvas, not of the box, so this one moves
/// the canvas to the box first.
class MagazineLine extends LinearBorder {
  /// A line of [side] along the bottom.
  const MagazineLine({super.side}) : super(bottom: const LinearBorderEdge());

  @override
  MagazineLine copyWith({
    BorderSide? side,
    LinearBorderEdge? start,
    LinearBorderEdge? end,
    LinearBorderEdge? top,
    LinearBorderEdge? bottom,
  }) => MagazineLine(side: side ?? this.side);

  @override
  MagazineLine scale(double t) => MagazineLine(side: side.scale(t));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is MagazineLine
      ? MagazineLine(side: BorderSide.lerp(a.side, side, t))
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is MagazineLine
      ? MagazineLine(side: BorderSide.lerp(side, b.side, t))
      : super.lerpTo(b, t);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas
      ..save()
      ..translate(rect.left, 0);
    super.paint(
      canvas,
      rect.shift(Offset(-rect.left, 0)),
      textDirection: textDirection,
    );
    canvas.restore();
  }
}

/// Magazine's colours: ink on a white page.
MinimalThemeData magazineColors(Brightness brightness) =>
    magazinePalettes.first.theme(brightness);

/// Magazine, a printed page: large headings in Bodoni Moda, square corners,
/// wide air, tracked labels, and a field that is a line to write on.
MinimalThemeData magazineStyle(MinimalThemeData palette) {
  final text = palette.text;
  final ink = palette.colors.foreground;
  TextStyle head(TextStyle s, double size, double line) => s.copyWith(
    fontFamily: 'Bodoni Moda',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    fontWeight: FontWeight.w500,
    fontSize: size,
    height: line / size,
    letterSpacing: 0,
  );
  const tall = WidgetStatePropertyAll(Size.fromHeight(40));
  const button = MinimalStyle(
    fixedSize: tall,
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
  );
  const line = MinimalStyle(
    shape: WidgetStatePropertyAll(MagazineLine()),
    backgroundColor: WidgetStatePropertyAll(Color(0x00000000)),
    // At least this tall: a text area grows past it.
    minimumSize: WidgetStatePropertyAll(Size(0, 40)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
  );
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 0).scheme,
    elevation: MinimalElevation.none,
    density: const MinimalDensity(vertical: 1),
    iconStroke: 1.5,
    text: text.copyWith(
      hero: head(text.hero, 44, 48),
      display: head(text.display, 40, 44),
      h1: head(text.h1, 30, 36),
      h2: head(text.h2, 22, 28),
      h3: head(text.h3, 20, 24),
      control: text.control.copyWith(letterSpacing: .6),
      label: text.label.copyWith(letterSpacing: 1.6),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(
        side: WidgetStatePropertyAll(BorderSide(color: ink)),
      ),
      ghostButton: const MinimalStyle(fixedSize: tall),
      destructiveButton: button,
      textField: line,
      searchField: line,
      segmentedButton: const MinimalStyle(fixedSize: tall),
      appBar: MinimalStyle(
        textStyle: WidgetStatePropertyAll(head(text.h2, 22, 28)),
      ),
    ),
  );
}

/// Magazine's palettes: black ink, or one spot colour beside it.
const magazinePalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'magazine',
    name: 'Ink',
    neutral: Color(0xFF7B766E),
    light: MinimalPresetPage(
      primary: Color(0xFF141312),
      ink: Color(0xFF141312),
      quiet: Color(0xFF68635B),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF4F2EE),
      sunken: Color(0xFFF1EEE9),
      border: Color(0xFFCFCAC2),
      borderStrong: Color(0xFF8E877C),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFF6F4F0),
      ink: Color(0xFFF6F4F0),
      quiet: Color(0xFFA8A299),
      page: Color(0xFF100F0E),
      card: Color(0xFF100F0E),
      muted: Color(0xFF1E1C1A),
      sunken: Color(0xFF1E1C1A),
      border: Color(0xFF3A3733),
      borderStrong: Color(0xFF8A847B),
    ),
  ),
  MinimalPresetPalette(
    id: 'magazine_oxblood',
    name: 'Oxblood',
    neutral: Color(0xFF7B766E),
    light: MinimalPresetPage(
      primary: Color(0xFF7A1E2B),
      ink: Color(0xFF141312),
      quiet: Color(0xFF68635B),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF4F2EE),
      sunken: Color(0xFFF1EEE9),
      border: Color(0xFFCFCAC2),
      borderStrong: Color(0xFF8E877C),
      danger: Color(0xFFCC3D14),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFE8939F),
      ink: Color(0xFFF6F4F0),
      quiet: Color(0xFFA8A299),
      page: Color(0xFF100F0E),
      card: Color(0xFF100F0E),
      muted: Color(0xFF1E1C1A),
      sunken: Color(0xFF1E1C1A),
      border: Color(0xFF3A3733),
      borderStrong: Color(0xFF8A847B),
      danger: Color(0xFFE8694A),
    ),
  ),
  MinimalPresetPalette(
    id: 'magazine_navy',
    name: 'Navy',
    neutral: Color(0xFF7B766E),
    light: MinimalPresetPage(
      primary: Color(0xFF1F3470),
      ink: Color(0xFF141312),
      quiet: Color(0xFF68635B),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF4F2EE),
      sunken: Color(0xFFF1EEE9),
      border: Color(0xFFCFCAC2),
      borderStrong: Color(0xFF8E877C),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFA3B6F0),
      ink: Color(0xFFF6F4F0),
      quiet: Color(0xFFA8A299),
      page: Color(0xFF100F0E),
      card: Color(0xFF100F0E),
      muted: Color(0xFF1E1C1A),
      sunken: Color(0xFF1E1C1A),
      border: Color(0xFF3A3733),
      borderStrong: Color(0xFF8A847B),
    ),
  ),
];

/// Flip phone's colours: dark outlines on lavender.
MinimalThemeData flipPhoneColors(Brightness brightness) =>
    flipPhonePalettes.first.theme(brightness);

/// Flip phone, a phone menu from 2003: square boxes in thin dark outlines,
/// lime for the second button, tags as pills.
MinimalThemeData flipPhoneStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  const lime = Color(0xFFC5E17A),
      ink = WidgetStatePropertyAll(Color(0xFF2D241B));
  const box = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
  );
  // The chosen chip is lime, as every box here has the same dark line.
  final chip = MinimalStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? lime : colors.card,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ? ink.value : colors.foreground,
    ),
  );
  // At least this tall: a text area grows past it.
  const field = MinimalStyle(minimumSize: WidgetStatePropertyAll(Size(0, 40)));
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 0).scheme,
    // The boxes keep their outline; the rules between rows stay finer.
    hairline: .5,
    iconStroke: 2,
    components: palette.components.copyWith(
      primaryButton: box,
      secondaryButton: box.copyWith(
        backgroundColor: const WidgetStatePropertyAll(lime),
        foregroundColor: ink,
        iconColor: ink,
      ),
      ghostButton: box,
      destructiveButton: box,
      textField: field,
      searchField: box,
      select: box,
      chip: chip,
      filter: chip,
      segmentedButton: box.copyWith(
        backgroundColor: WidgetStatePropertyAll(colors.card),
      ),
      stat: MinimalStyle(
        side: WidgetStatePropertyAll(BorderSide(color: colors.border)),
      ),
      tag: const MinimalStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
    ),
  );
}

/// Flip phone's palettes: the colours of its shell.
const flipPhonePalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'flip_phone',
    name: 'Lavender',
    neutral: Color(0xFF6A6796),
    light: MinimalPresetPage(
      primary: Color(0xFF2D241B),
      ink: Color(0xFF2D241B),
      quiet: Color(0xFF4E4A66),
      page: Color(0xFFCCCFFA),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFDFE1FD),
      sunken: Color(0xFFEDEEFE),
      border: Color(0xFF2D241B),
      borderStrong: Color(0xFF2D241B),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFEDEFFC),
      ink: Color(0xFFEDEFFC),
      quiet: Color(0xFFA9AED0),
      page: Color(0xFF0E0F1A),
      card: Color(0xFF16182B),
      muted: Color(0xFF242842),
      sunken: Color(0xFF1F2238),
      border: Color(0xFF636889),
      borderStrong: Color(0xFFA6ACD6),
    ),
  ),
  MinimalPresetPalette(
    id: 'flip_phone_pink',
    name: 'Pink',
    neutral: Color(0xFF6A6796),
    light: MinimalPresetPage(
      primary: Color(0xFF2D241B),
      ink: Color(0xFF2D241B),
      quiet: Color(0xFF5C4450),
      page: Color(0xFFFBC9DB),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFFDDFEA),
      sunken: Color(0xFFFDECF2),
      border: Color(0xFF2D241B),
      borderStrong: Color(0xFF2D241B),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFFCEDF3),
      ink: Color(0xFFFCEDF3),
      quiet: Color(0xFFD0A9BA),
      page: Color(0xFF1A0E14),
      card: Color(0xFF2B1620),
      muted: Color(0xFF42242F),
      sunken: Color(0xFF381F29),
      border: Color(0xFF895F70),
      borderStrong: Color(0xFFD6A6B8),
    ),
  ),
  MinimalPresetPalette(
    id: 'flip_phone_ice',
    name: 'Ice',
    neutral: Color(0xFF6A6796),
    light: MinimalPresetPage(
      primary: Color(0xFF2D241B),
      ink: Color(0xFF2D241B),
      quiet: Color(0xFF40535C),
      page: Color(0xFFBFE6F2),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFD8F0F8),
      sunken: Color(0xFFE9F7FB),
      border: Color(0xFF2D241B),
      borderStrong: Color(0xFF2D241B),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFEAF7FC),
      ink: Color(0xFFEAF7FC),
      quiet: Color(0xFFA3C2CE),
      page: Color(0xFF0B1419),
      card: Color(0xFF132129),
      muted: Color(0xFF20343F),
      sunken: Color(0xFF1B2D36),
      border: Color(0xFF577482),
      borderStrong: Color(0xFF9BC3D3),
    ),
  ),
];

/// Dairy's colours: blue print on butter, butter on chocolate in dark mode.
MinimalThemeData dairyColors(Brightness brightness) =>
    dairyPalettes.first.theme(brightness);

/// Dairy, a milk carton: one ink prints every heading, label and button.
MinimalThemeData dairyStyle(MinimalThemeData palette) {
  final text = palette.text;
  final ink = palette.colors.primaryText;
  TextStyle head(TextStyle s, double grow) => s.copyWith(
    fontFamily: 'Outfit',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    fontWeight: FontWeight.w600,
    fontSize: s.fontSize! + grow,
    letterSpacing: 0,
    color: ink,
  );
  const tall = WidgetStatePropertyAll(Size.fromHeight(40));
  const box = MinimalStyle(fixedSize: tall);
  // At least this tall: a text area grows past it.
  const field = MinimalStyle(minimumSize: WidgetStatePropertyAll(Size(0, 40)));
  final printed = MinimalStyle(
    fixedSize: tall,
    foregroundColor: WidgetStatePropertyAll(ink),
    iconColor: WidgetStatePropertyAll(ink),
  );
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 10).scheme,
    iconStroke: 2,
    text: text.copyWith(
      hero: head(text.hero, 4),
      display: head(text.display, 6),
      h1: head(text.h1, 3),
      h2: head(text.h2, 1),
      h3: head(text.h3, 1),
      label: text.label.copyWith(color: ink),
      control: text.control.copyWith(fontWeight: FontWeight.w600),
    ),
    components: palette.components.copyWith(
      primaryButton: box,
      secondaryButton: printed.copyWith(
        side: WidgetStatePropertyAll(BorderSide(color: ink)),
      ),
      ghostButton: printed,
      destructiveButton: box,
      textField: field,
      searchField: box,
      select: box,
      segmentedButton: box,
      appBar: MinimalStyle(textStyle: WidgetStatePropertyAll(head(text.h3, 2))),
    ),
  );
}

/// Dairy's palettes: the flavour on the shelf.
const dairyPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'dairy',
    name: 'Butter',
    neutral: Color(0xFF8A7F4A),
    light: MinimalPresetPage(
      primary: Color(0xFF1F4FE0),
      ink: Color(0xFF2B2614),
      quiet: Color(0xFF635A34),
      page: Color(0xFFFEF9D9),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF7ECA9),
      sunken: Color(0xFFFBF3CF),
      border: Color(0xFFE9DD9A),
      borderStrong: Color(0xFFCFC070),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFFDEE8C),
      ink: Color(0xFFFBF3DC),
      quiet: Color(0xFFC9B391),
      page: Color(0xFF261A13),
      card: Color(0xFF35261C),
      muted: Color(0xFF453328),
      sunken: Color(0xFF3F2E23),
      border: Color(0xFF5A4536),
      borderStrong: Color(0xFF8A7050),
    ),
  ),
  MinimalPresetPalette(
    id: 'dairy_strawberry',
    name: 'Strawberry',
    neutral: Color(0xFF8A7F4A),
    light: MinimalPresetPage(
      primary: Color(0xFFB81F48),
      ink: Color(0xFF2E1A1F),
      quiet: Color(0xFF74525B),
      page: Color(0xFFFDEBEE),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF9D3DA),
      sunken: Color(0xFFFBE3E7),
      border: Color(0xFFF1C2CB),
      borderStrong: Color(0xFFDD9AA8),
      danger: Color(0xFFC93C0F),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFFFB3C3),
      ink: Color(0xFFFBE9EC),
      quiet: Color(0xFFCFA3AC),
      page: Color(0xFF2A151B),
      card: Color(0xFF3A2027),
      muted: Color(0xFF4B2C34),
      sunken: Color(0xFF44272F),
      border: Color(0xFF5F3A44),
      borderStrong: Color(0xFF936070),
      danger: Color(0xFFE8694A),
    ),
  ),
  MinimalPresetPalette(
    id: 'dairy_mint',
    name: 'Mint chocolate',
    neutral: Color(0xFF8A7F4A),
    light: MinimalPresetPage(
      primary: Color(0xFF0E6B50),
      ink: Color(0xFF17271F),
      quiet: Color(0xFF4B6457),
      page: Color(0xFFE3F5EA),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFC9E9D6),
      sunken: Color(0xFFDAF0E3),
      border: Color(0xFFB2DBC3),
      borderStrong: Color(0xFF84BD9D),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFA9E9CB),
      ink: Color(0xFFEAF6EF),
      quiet: Color(0xFFB5B09A),
      page: Color(0xFF231A14),
      card: Color(0xFF32271F),
      muted: Color(0xFF42352B),
      sunken: Color(0xFF3C2F26),
      border: Color(0xFF554639),
      borderStrong: Color(0xFF857059),
    ),
  ),
];

/// Merge's colours: green and blue on white, or on near black.
MinimalThemeData mergeColors(Brightness brightness) =>
    mergePalettes.first.theme(brightness);

/// Merge, a code review: one green button among grey ones.
MinimalThemeData mergeStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  final text = palette.text;
  WidgetStateProperty<Color?> unlessDisabled(Color color) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? null : color,
      );
  final edge = WidgetStatePropertyAll(BorderSide(color: colors.border));
  // Red words on grey, which turn to white on red under the pointer.
  WidgetStateProperty<Color?> danger(Color rest, Color hovered) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? null
            : states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed)
            ? hovered
            : rest,
      );
  final delete = danger(colors.destructiveText, colors.destructiveForeground);
  final finish = unlessDisabled(colors.onSuccess);
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 6).scheme,
    iconStroke: 1.5,
    text: text.copyWith(
      h1: text.h1.copyWith(fontSize: 24, letterSpacing: 0),
      h2: text.h2.copyWith(fontSize: 18),
      h3: text.h3.copyWith(fontSize: 16),
      // A label is a small heading here, not a caption in capitals' spacing.
      label: text.label.copyWith(
        fontSize: 12,
        letterSpacing: 0,
        color: colors.foreground,
      ),
    ),
    components: palette.components.copyWith(
      primaryButton: MinimalStyle(
        backgroundColor: unlessDisabled(colors.success),
        foregroundColor: finish,
        iconColor: finish,
      ),
      secondaryButton: MinimalStyle(
        side: edge,
        backgroundColor: WidgetStatePropertyAll(colors.muted),
      ),
      destructiveButton: MinimalStyle(
        side: edge,
        backgroundColor: danger(colors.muted, colors.destructive),
        foregroundColor: delete,
        iconColor: delete,
      ),
      tag: MinimalStyle(
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        side: edge,
        backgroundColor: WidgetStatePropertyAll(colors.background),
      ),
    ),
  );
}

/// Merge's palettes, three themes of GitHub's Primer: its own, the one for
/// people who don't tell red from green, and the one in high contrast.
const mergePalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'merge',
    name: 'Green',
    neutral: Color(0xFF59636E),
    light: MinimalPresetPage(
      primary: Color(0xFF0969DA),
      ink: Color(0xFF1F2328),
      quiet: Color(0xFF59636E),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF6F8FA),
      sunken: Color(0xFFF6F8FA),
      border: Color(0xFFD1D9E0),
      borderStrong: Color(0xFF818B98),
      danger: Color(0xFFD1242F),
      success: Color(0xFF1F883D),
      successText: Color(0xFF1A7F37),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF4493F8),
      ink: Color(0xFFF0F6FC),
      quiet: Color(0xFF9198A1),
      page: Color(0xFF0D1117),
      card: Color(0xFF0D1117),
      muted: Color(0xFF212830),
      sunken: Color(0xFF151B23),
      border: Color(0xFF3D444D),
      borderStrong: Color(0xFF656C76),
      danger: Color(0xFFF85149),
      success: Color(0xFF238636),
      successText: Color(0xFF3FB950),
    ),
  ),
  MinimalPresetPalette(
    id: 'merge_colour_blind',
    name: 'Colour-blind',
    neutral: Color(0xFF59636E),
    light: MinimalPresetPage(
      primary: Color(0xFF0969DA),
      ink: Color(0xFF1F2328),
      quiet: Color(0xFF59636E),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF6F8FA),
      sunken: Color(0xFFF6F8FA),
      border: Color(0xFFD1D9E0),
      borderStrong: Color(0xFF818B98),
      danger: Color(0xFFBC4C00),
      success: Color(0xFF0969DA),
      successText: Color(0xFF0969DA),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF4493F8),
      ink: Color(0xFFF0F6FC),
      quiet: Color(0xFF9198A1),
      page: Color(0xFF0D1117),
      card: Color(0xFF0D1117),
      muted: Color(0xFF212830),
      sunken: Color(0xFF151B23),
      border: Color(0xFF3D444D),
      borderStrong: Color(0xFF656C76),
      danger: Color(0xFFF0883E),
      success: Color(0xFF1F6FEB),
      successText: Color(0xFF58A6FF),
    ),
  ),
  MinimalPresetPalette(
    id: 'merge_contrast',
    name: 'High contrast',
    neutral: Color(0xFF59636E),
    light: MinimalPresetPage(
      primary: Color(0xFF023B95),
      ink: Color(0xFF010409),
      quiet: Color(0xFF454C54),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE0E6EB),
      sunken: Color(0xFFE6EAEF),
      border: Color(0xFF454C54),
      borderStrong: Color(0xFF454C54),
      danger: Color(0xFF960D1E),
      success: Color(0xFF055D20),
      successText: Color(0xFF04591F),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF74B9FF),
      ink: Color(0xFFFFFFFF),
      quiet: Color(0xFFB7BDC8),
      page: Color(0xFF010409),
      card: Color(0xFF010409),
      muted: Color(0xFF262C36),
      sunken: Color(0xFF151B23),
      border: Color(0xFFB7BDC8),
      borderStrong: Color(0xFFB7BDC8),
      danger: Color(0xFFFF9492),
      success: Color(0xFF006222),
      successText: Color(0xFF2BD853),
    ),
  ),
];
