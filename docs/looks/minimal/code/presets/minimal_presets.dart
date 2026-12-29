// Thirteen ways to make Minimal an app's own, written with the look's public API
// only (README "Make it yours"). Each preset is a style and its own colours,
// apart: the style (corners, lines, type, density, cards, dividers, depth,
// icon stroke and part themes) reads colours by role only, so it lays over
// any palette's theme (Minimal's own, an app's, a palette a demo offers), and
// the colours give its theme in light and dark mode. The later ones leave
// what the look itself keeps to where their idea asks for it: Bento's boxes
// are raised and its buttons are pills, Magazine's fields are a line, Swiss
// poster and Metro map draw in lines of two pixels and more, Pinboard in none.
// Every one keeps an icon stroke Lucide cuts (1.5 to 2). Copy the one nearest
// your brand and change what you like; none is part of the package's API.
//
// Magazine's headings are set in Bodoni Moda and Dairy's in Outfit, all of
// Swiss poster in Inter Tight, of Metro map in Cabin, of Pinboard in Plus
// Jakarta Sans, of Data centre in Open Sans and of E-reader in Literata, each
// under the SIL Open Font License: copy the file and its licence and list it
// under `fonts:` in your own pubspec.yaml. The Cabin here has figures of equal
// width, cut from its narrower widths, for clocks and columns, and the Plus
// Jakarta Sans a wider word space.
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
    this.side,
    this.bar,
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

  /// Its style for the app's sidebar and tab bar over a palette's theme, where
  /// they are not as the page is: an app wraps them in a [MinimalTheme] with it.
  final MinimalThemeData Function(MinimalThemeData palette)? side;

  /// Its style for a bar across the top of the window over a palette's theme,
  /// where it has one: the app's name, its search and the account stand in it.
  final MinimalThemeData Function(MinimalThemeData palette)? bar;

  /// The preset in its own colours.
  MinimalThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the thirteen presets.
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
        'A code review: lists in framed boxes under a grey head row, an orange '
        'line under the chosen tab, blue links, and green for the one button '
        'that finishes it.',
    colors: mergeColors,
    style: mergeStyle,
    side: mergeSide,
    palettes: mergePalettes,
  ),
  MinimalPreset(
    id: 'swiss_poster',
    name: 'Swiss poster',
    description:
        'A concert poster from Zürich: one heavy grotesque set very large, a '
        'whole side printed in one red, and a thick rule where others draw a '
        'box.',
    colors: swissPosterColors,
    style: swissPosterStyle,
    side: swissPosterSide,
    palettes: swissPosterPalettes,
  ),
  MinimalPreset(
    id: 'metro_map',
    name: 'Metro map',
    description:
        'The map in the station: one thick coloured line runs past every '
        'page, what stands on it is outlined in its colour, and a choice is a '
        'stop.',
    colors: metroMapColors,
    style: metroMapStyle,
    palettes: metroMapPalettes,
  ),
  MinimalPreset(
    id: 'pinboard',
    name: 'Pinboard',
    description:
        'A board of pins: soft boxes the colour of sand on white, no line '
        'anywhere, black where you are, and a single red.',
    colors: pinboardColors,
    style: pinboardStyle,
    palettes: pinboardPalettes,
  ),
  MinimalPreset(
    id: 'control_room',
    name: 'Control room',
    description:
        'Screens that are watched all day: a dark side, a grey page, white '
        'panels with small corners, and much on them.',
    colors: controlRoomColors,
    style: controlRoomStyle,
    side: controlRoomSide,
    palettes: controlRoomPalettes,
  ),
  MinimalPreset(
    id: 'data_centre',
    name: 'Data centre',
    description:
        'The console of a large computer service: a dark bar across the '
        'window, white panels with round corners, and pills drawn in blue.',
    colors: dataCentreColors,
    style: dataCentreStyle,
    bar: dataCentreBar,
    palettes: dataCentrePalettes,
  ),
  MinimalPreset(
    id: 'e_reader',
    name: 'E-reader',
    description:
        'A screen of paper and ink: a book typeface, firm outlines, no shadow and '
        'no motion, and what is chosen printed in reverse.',
    colors: eReaderColors,
    style: eReaderStyle,
    palettes: eReaderPalettes,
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
    this.inkOnly = false,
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

  /// Whether ink says every state too, with no green, amber or red.
  final bool inkOnly;

  /// Its theme: the accent and the neutral give every role
  /// ([MinimalThemeData.from]), then the page's own colours take their places.
  MinimalThemeData theme(Brightness brightness) {
    final page = brightness == Brightness.dark ? dark : light;
    final theme = MinimalThemeData.from(
      primary: page.primary,
      neutral: neutral,
      brightness: brightness,
    );
    final coloured = theme.copyWith(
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
        primaryText: page.primaryText ?? page.primary,
        destructive: page.danger,
        destructiveText: page.danger,
        success: page.success,
        onSuccess: page.success == null ? null : const Color(0xFFFFFFFF),
        successText: page.successText,
        warning: page.warning,
        warningText: page.warning,
        info: page.primary,
        ring: page.ring ?? page.primary,
        selection: page.muted,
      ),
    );
    if (!inkOnly) return coloured;
    return coloured.copyWith(
      colors: coloured.colors.copyWith(
        primaryForeground: page.page,
        primarySubtle: page.muted,
        success: page.ink,
        onSuccess: page.page,
        successSubtle: page.muted,
        successText: page.ink,
        warning: page.ink,
        warningSubtle: page.muted,
        warningText: page.ink,
        destructive: page.ink,
        destructiveForeground: page.page,
        destructiveSubtle: page.muted,
        destructiveText: page.ink,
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
    this.primaryText,
    this.warning,
    this.ring,
  });

  /// The accent.
  final Color primary;

  /// The accent as words on the page, where they need another shade.
  final Color? primaryText;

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

  /// The amber of work under way, where the one that would be drawn sits badly
  /// on the page.
  final Color? warning;

  /// The red of a destructive button and an error, where the one that would
  /// be drawn for the accent sits badly on the page.
  final Color? danger;

  /// The green that white words stand on, where the page has one of its own.
  final Color? success;

  /// That green as words on the page.
  final Color? successText;

  /// The ring round what the keyboard is on, where the accent would read as an
  /// error.
  final Color? ring;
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

/// The grey of Merge's bars and side, darker than the page in the dark.
Color _mergeGround(MinimalThemeData palette) =>
    palette.brightness == Brightness.dark
    ? const Color(0xFF010409)
    : palette.colors.sunken;

/// Merge, a code review: framed boxes on a dense page under a pale bar, an
/// orange line under the chosen tab, grey buttons with one green among them,
/// and words that lead somewhere in blue. [mergeSide] is its grey side.
MinimalThemeData mergeStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  final dark = palette.brightness == Brightness.dark;
  // Figures stand in the face of the words.
  const typeface = MinimalTypeface(mono: MinimalTypeface.geist);
  final text = palette.copyWith(typeface: typeface).text;
  WidgetStateProperty<Color?> unlessDisabled(Color color) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? null : color,
      );
  TextStyle head(TextStyle s, double size, double line) => s.copyWith(
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: line / size,
    letterSpacing: 0,
  );
  final edge = WidgetStatePropertyAll(BorderSide(color: colors.border));
  const low = WidgetStatePropertyAll(Size.fromHeight(32));
  const padding = WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12));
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
  final link = unlessDisabled(colors.primaryText);
  final frame = MinimalStyle(side: edge);
  const chosen = TextStyle(fontWeight: FontWeight.w600);
  // At least this tall: a text area grows past it.
  final field = MinimalStyle(
    side: edge,
    minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
    backgroundColor: WidgetStatePropertyAll(colors.background),
  );
  return palette.copyWith(
    typeface: typeface,
    shapeScheme: const MinimalShapes(radius: 6).scheme,
    elevation: MinimalElevation.of(palette.brightness).copyWith(sm: const []),
    cardTreatment: MinimalCardTreatment.raised,
    density: MinimalDensity.compact,
    iconStroke: 1.5,
    text: text.copyWith(
      hero: head(text.hero, 32, 40),
      display: head(text.display, 26, 32),
      h1: head(text.h1, 22, 28),
      h2: head(text.h2, 18, 24),
      h3: head(text.h3, 14, 20),
      // A label is a small heading here, not a caption in capitals' spacing.
      label: head(text.label, 12, 18).copyWith(color: colors.foreground),
    ),
    components: palette.components.copyWith(
      primaryButton: MinimalStyle(
        fixedSize: low,
        padding: padding,
        backgroundColor: unlessDisabled(colors.success),
        foregroundColor: finish,
        iconColor: finish,
      ),
      secondaryButton: MinimalStyle(
        fixedSize: low,
        padding: padding,
        side: edge,
        backgroundColor: WidgetStatePropertyAll(colors.muted),
      ),
      ghostButton: MinimalStyle(
        fixedSize: low,
        padding: padding,
        foregroundColor: link,
        iconColor: link,
      ),
      destructiveButton: MinimalStyle(
        fixedSize: low,
        padding: padding,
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
      card: frame,
      dialog: frame,
      menu: frame,
      textField: field,
      searchField: field,
      select: field,
      datePicker: field,
      composer: field,
      // The chosen half is a white key on a grey track.
      segmentedButton: MinimalStyle(
        fixedSize: low,
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? colors.borderStrong
                : colors.border,
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.background
              : colors.muted,
        ),
      ),
      // The line under the current tab is orange, its words in ink.
      tabBar: MinimalStyle(
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide(
                  color: Color(dark ? 0xFFF78166 : 0xFFE36209),
                  width: 2,
                )
              : null,
        ),
        textStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? chosen : null,
        ),
      ),
      appBar: MinimalStyle(
        side: edge,
        backgroundColor: WidgetStatePropertyAll(_mergeGround(palette)),
      ),
      // What is done is green, a day's bar as well as a week's.
      progress: MinimalStyle(
        foregroundColor: WidgetStatePropertyAll(colors.success),
      ),
      barChart: MinimalStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.success
              : Color.lerp(colors.success, colors.background, .55),
        ),
      ),
    ),
  );
}

/// Merge's side: its style on the grey of its bars, the current place on a
/// plate a shade darker.
MinimalThemeData mergeSide(MinimalThemeData palette) {
  final colors = palette.colors;
  final ground = _mergeGround(palette);
  final theme = mergeStyle(
    palette.copyWith(
      colors: colors.copyWith(background: ground, card: ground),
    ),
  );
  final here = MinimalStyle(
    side: WidgetStatePropertyAll(BorderSide(color: colors.border)),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.borderStrong.withValues(alpha: .2)
          : null,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ? colors.foreground : null,
    ),
  );
  final page = WidgetStatePropertyAll(colors.background);
  return theme.copyWith(
    components: theme.components.copyWith(
      searchField: theme.components.searchField?.copyWith(
        backgroundColor: page,
      ),
      menu: theme.components.menu?.copyWith(backgroundColor: page),
      navigationDrawer: here,
      navigationRail: here,
      navigationBar: MinimalStyle(
        side: WidgetStatePropertyAll(BorderSide(color: colors.border)),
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
      danger: Color(0xFFFA5B53),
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

/// The rule over what a Swiss poster holds together. Flutter's own
/// [LinearBorder] draws its top line from the left of the canvas, not of the
/// box, so this one moves the canvas to the box first.
class PosterRule extends LinearBorder {
  /// A rule of [side] along the top.
  const PosterRule({super.side}) : super(top: const LinearBorderEdge());

  @override
  PosterRule copyWith({
    BorderSide? side,
    LinearBorderEdge? start,
    LinearBorderEdge? end,
    LinearBorderEdge? top,
    LinearBorderEdge? bottom,
  }) => PosterRule(side: side ?? this.side);

  @override
  PosterRule scale(double t) => PosterRule(side: side.scale(t));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is PosterRule
      ? PosterRule(side: BorderSide.lerp(a.side, side, t))
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is PosterRule
      ? PosterRule(side: BorderSide.lerp(side, b.side, t))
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

/// Swiss poster's colours: black on white, and one red.
MinimalThemeData swissPosterColors(Brightness brightness) =>
    swissPosterPalettes.first.theme(brightness);

/// Swiss poster, after the concert posters of Zürich in the 1950s: headings
/// in one heavy grotesque, four times the text and set tight, a thick rule
/// over each part instead of a box round it, square corners, no shadow.
///
/// A poster's title is as wide as the poster, so its size follows the
/// [width] of the window: on a phone "Good morning," fills the line. Give
/// `MediaQuery.sizeOf(context).width`.
MinimalThemeData swissPosterStyle(
  MinimalThemeData palette, {
  double width = 402,
}) {
  // What a phone's page leaves between its edges, times what a line of a
  // dozen letters needs; a computer's title stops growing at 80.
  final title = ((width - 36) * .148).clamp(40.0, 80.0);
  final colors = palette.colors;
  final text = palette.text;
  final ink = colors.foreground;
  TextStyle face(TextStyle s) => s.copyWith(
    fontFamily: 'Inter Tight',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    letterSpacing: 0,
    wordSpacing: 0,
  );
  TextStyle head(TextStyle s, double size, double line) => face(s).copyWith(
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: line / size,
    letterSpacing: size * -.03,
  );
  final rule = WidgetStatePropertyAll(BorderSide(color: ink, width: 3));
  final line = WidgetStatePropertyAll(BorderSide(color: ink, width: 2));
  const tall = WidgetStatePropertyAll(Size.fromHeight(40));
  const button = MinimalStyle(
    fixedSize: tall,
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
  );
  // At least this tall: a text area grows past it.
  final field = MinimalStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
    side: line,
  );
  final panel = MinimalStyle(side: line);
  // What is chosen is printed in the ink, its words in the paper's colour.
  final chosen = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? ink : null,
  );
  final onChosen = WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? colors.background : null,
  );
  final delete = WidgetStatePropertyAll(colors.destructiveText);
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 0).scheme,
    elevation: MinimalElevation.none,
    iconStroke: 2,
    text: text.copyWith(
      hero: head(text.hero, title * 1.2, title * 1.16),
      display: head(text.display, title, title),
      h1: head(text.h1, 40, 42),
      h2: head(text.h2, 26, 28),
      h3: head(text.h3, 20, 24),
      bodyLarge: face(text.bodyLarge),
      body: face(text.body),
      bodySmall: face(text.bodySmall),
      caption: face(text.caption),
      mono: face(text.mono),
      figure: face(text.figure),
      control: face(text.control).copyWith(fontWeight: FontWeight.w700),
      label: face(text.label).copyWith(color: ink, fontWeight: FontWeight.w700),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(side: line),
      ghostButton: button,
      destructiveButton: button.copyWith(
        side: WidgetStatePropertyAll(
          BorderSide(color: colors.destructiveText, width: 2),
        ),
        backgroundColor: WidgetStatePropertyAll(colors.background),
        foregroundColor: delete,
        iconColor: delete,
      ),
      card: MinimalStyle(
        shape: const WidgetStatePropertyAll(PosterRule()),
        side: rule,
        backgroundColor: WidgetStatePropertyAll(colors.background),
      ),
      sectionHeader: MinimalStyle(
        side: rule,
        padding: const WidgetStatePropertyAll(
          EdgeInsets.only(top: 8, bottom: 12),
        ),
      ),
      textField: field,
      searchField: field,
      select: field,
      composer: panel,
      segmentedButton: MinimalStyle(
        fixedSize: tall,
        side: line,
        backgroundColor: chosen,
        foregroundColor: onChosen,
      ),
      chip: MinimalStyle(backgroundColor: chosen, foregroundColor: onChosen),
      filter: MinimalStyle(backgroundColor: chosen, foregroundColor: onChosen),
      checkbox: MinimalStyle(side: line),
      radio: MinimalStyle(side: line),
      datePicker: MinimalStyle(side: line),
      avatar: const MinimalStyle(
        shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
      ),
      board: MinimalStyle(
        shape: const WidgetStatePropertyAll(PosterRule()),
        side: line,
      ),
      // The bar read out is the one in colour.
      barChart: MinimalStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.primary : null,
        ),
      ),
      dialog: panel,
      menu: panel,
      bottomSheet: panel,
      sheet: panel,
      snackBar: panel,
    ),
  );
}

/// The field of colour beside the page, as on a poster: Swiss poster in the
/// palette's one ink, the current place cut out of it as paper.
MinimalThemeData swissPosterSide(MinimalThemeData palette) {
  final colors = palette.colors;
  final field = colors.primary, words = colors.primaryForeground;
  // Under the pointer the field turns a shade away from its words; black can
  // only grow lighter.
  final away = words.computeLuminance() > .5 && field.computeLuminance() > .01
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  final pressed = Color.lerp(field, away, .16)!;
  final theme = swissPosterStyle(
    palette.copyWith(
      colors: colors.copyWith(
        background: field,
        card: field,
        muted: pressed,
        sunken: pressed,
        foreground: words,
        mutedForeground: words,
        textTertiary: words,
        primary: words,
        primaryForeground: field,
        primaryText: words,
        destructiveText: words,
        warning: words,
        warningText: words,
        input: words,
        border: words,
        borderStrong: words,
        ring: words,
      ),
    ),
  );
  final here = MinimalStyle(
    side: const WidgetStatePropertyAll(BorderSide.none),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ? colors.background : null,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ? colors.foreground : null,
    ),
    overlayColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed)
          ? away.withValues(alpha: .24)
          : states.contains(WidgetState.hovered)
          ? away.withValues(alpha: .16)
          : null,
    ),
  );
  return theme.copyWith(
    components: theme.components.copyWith(
      navigationDrawer: here,
      navigationRail: here,
      navigationBar: here,
    ),
  );
}

/// Swiss poster's palettes: one ink beside the black.
const swissPosterPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'swiss_poster',
    name: 'Red',
    neutral: Color(0xFF707070),
    light: MinimalPresetPage(
      primary: Color(0xFFEB0000),
      primaryText: Color(0xFFD10000),
      ink: Color(0xFF0B0B0B),
      quiet: Color(0xFF5A5A5A),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF2F2F2),
      sunken: Color(0xFFF6F6F6),
      border: Color(0xFFD2D2D2),
      borderStrong: Color(0xFF0B0B0B),
      danger: Color(0xFFC60018),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFEB0000),
      primaryText: Color(0xFFFF5A4F),
      ink: Color(0xFFFFFFFF),
      quiet: Color(0xFFABABAB),
      page: Color(0xFF0D0C0F),
      card: Color(0xFF0D0C0F),
      muted: Color(0xFF29282C),
      sunken: Color(0xFF1C1B1F),
      border: Color(0xFF3D3C41),
      borderStrong: Color(0xFFFFFFFF),
      danger: Color(0xFFFF6A60),
    ),
  ),
  MinimalPresetPalette(
    id: 'swiss_poster_orange',
    name: 'Orange',
    neutral: Color(0xFF8A6A2A),
    light: MinimalPresetPage(
      primary: Color(0xFF0B0B0B),
      ink: Color(0xFF0B0B0B),
      quiet: Color(0xFF4A3505),
      page: Color(0xFFF7A823),
      card: Color(0xFFF7A823),
      muted: Color(0xFFFFC55C),
      sunken: Color(0xFFFFB944),
      border: Color(0xFFC57F08),
      borderStrong: Color(0xFF0B0B0B),
      danger: Color(0xFF8E0A0A),
      successText: Color(0xFF0C4A22),
      warning: Color(0xFF5C2E00),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFF7A823),
      ink: Color(0xFFFFFFFF),
      quiet: Color(0xFFB4ACA0),
      page: Color(0xFF0D0C0F),
      card: Color(0xFF0D0C0F),
      muted: Color(0xFF2B2926),
      sunken: Color(0xFF1E1C1A),
      border: Color(0xFF423E38),
      borderStrong: Color(0xFFFFFFFF),
      danger: Color(0xFFFF6A60),
    ),
  ),
  MinimalPresetPalette(
    id: 'swiss_poster_blue',
    name: 'Blue',
    neutral: Color(0xFF707070),
    light: MinimalPresetPage(
      primary: Color(0xFF0038B8),
      ink: Color(0xFF0B0B0B),
      quiet: Color(0xFF5A5A5A),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF2F2F2),
      sunken: Color(0xFFF6F6F6),
      border: Color(0xFFD2D2D2),
      borderStrong: Color(0xFF0B0B0B),
      danger: Color(0xFFC60018),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF3567F2),
      primaryText: Color(0xFF86A5FF),
      ink: Color(0xFFFFFFFF),
      quiet: Color(0xFFABABAB),
      page: Color(0xFF0D0C0F),
      card: Color(0xFF0D0C0F),
      muted: Color(0xFF29282C),
      sunken: Color(0xFF1C1B1F),
      border: Color(0xFF3D3C41),
      borderStrong: Color(0xFFFFFFFF),
      danger: Color(0xFFFF6A60),
    ),
  ),
];

/// Metro map's colours: a purple line on white.
MinimalThemeData metroMapColors(Brightness brightness) =>
    metroMapPalettes.first.theme(brightness);

/// Metro map, after Grommet and the map in every station: one thick line
/// beside the page and under its bar, everything else outlined thinly in its
/// colour, a check and a radio as the round stops on it, pills for what is
/// pressed, and signs' lettering in Cabin.
MinimalThemeData metroMapStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  final text = palette.text;
  TextStyle sign(TextStyle s) => s.copyWith(
    fontFamily: 'Cabin',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    letterSpacing: 0,
  );
  TextStyle head(TextStyle s, double size, double line) => sign(
    s,
  ).copyWith(fontWeight: FontWeight.w600, fontSize: size, height: line / size);
  WidgetStatePropertyAll<BorderSide> line(double width) =>
      WidgetStatePropertyAll(BorderSide(color: colors.primary, width: width));
  const pill = WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder());
  const tall = WidgetStatePropertyAll(Size.fromHeight(40));
  const button = MinimalStyle(
    shape: pill,
    fixedSize: tall,
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
  );
  // What stands on the map is drawn thin; only the line itself is thick, beside
  // the page and under its bar.
  final box = MinimalStyle(side: line(2));
  // At least this tall: a text area grows past it.
  final field = box.copyWith(
    minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
  );
  // The current place, or what is chosen, is the name plate of a station.
  final plate = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? colors.primary : null,
  );
  final onPlate = WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? colors.primaryForeground : null,
  );
  final here = MinimalStyle(
    side: line(6),
    backgroundColor: plate,
    foregroundColor: onPlate,
  );
  // A stop on the line: a white ring, filled where the train stands.
  final stop = MinimalStyle(
    fixedSize: const WidgetStatePropertyAll(Size.square(20)),
    shape: const WidgetStatePropertyAll(CircleBorder()),
    side: WidgetStatePropertyAll(
      BorderSide(color: colors.foreground, width: 3),
    ),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.foreground
          : colors.background,
    ),
    foregroundColor: WidgetStatePropertyAll(colors.background),
  );
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 8,
        small: 20,
        medium: 24,
        large: 24,
        extraLarge: 24,
      ),
    ),
    elevation: MinimalElevation.none,
    cardTreatment: MinimalCardTreatment.raised,
    iconStroke: 2,
    text: text.copyWith(
      hero: head(text.hero, 60, 64),
      display: head(text.display, 48, 52),
      h1: head(text.h1, 34, 40),
      h2: head(text.h2, 22, 28),
      h3: head(text.h3, 20, 24),
      bodyLarge: sign(text.bodyLarge),
      body: sign(text.body).copyWith(fontSize: 15),
      bodySmall: sign(text.bodySmall),
      control: sign(text.control).copyWith(fontSize: 15),
      caption: sign(text.caption),
      // Both ask for figures of equal width, which the file here has.
      mono: sign(text.mono).copyWith(wordSpacing: 0),
      figure: sign(text.figure).copyWith(wordSpacing: 0),
      label: sign(text.label).copyWith(
        color: colors.primaryText,
        fontWeight: FontWeight.w700,
        letterSpacing: .4,
      ),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(side: line(2)),
      ghostButton: button,
      destructiveButton: button,
      iconButton: const MinimalStyle(shape: pill),
      card: box,
      dialog: box,
      menu: box,
      snackBar: box,
      bottomSheet: box,
      sheet: box,
      composer: box,
      textField: field,
      searchField: field,
      select: field,
      checkbox: stop,
      radio: stop,
      segmentedButton: MinimalStyle(
        shape: pill,
        fixedSize: tall,
        // The chosen half is one piece with the frame: its line, in the same
        // colour, covers the seam between the two.
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide(
                  color: colors.primary,
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignCenter,
                )
              : BorderSide(color: colors.primary, width: 2),
        ),
        backgroundColor: plate,
        foregroundColor: onPlate,
      ),
      chip: const MinimalStyle(shape: pill),
      filter: const MinimalStyle(shape: pill),
      tag: const MinimalStyle(shape: pill),
      // The lettering's figures are of unequal width, the boxes are not.
      datePicker: field.copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(72, 40)),
      ),
      barChart: MinimalStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primary
              : Color.lerp(colors.primary, colors.background, .6),
        ),
      ),
      appBar: MinimalStyle(side: line(6)),
      // On a phone the line runs right over the places: no plate under it.
      navigationBar: MinimalStyle(
        side: line(6),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.primaryText : null,
        ),
      ),
      navigationRail: here,
      navigationDrawer: here,
    ),
  );
}

/// Metro map's palettes: the lines of the map.
const metroMapPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'metro_map',
    name: 'Purple line',
    neutral: Color(0xFF777777),
    light: MinimalPresetPage(
      primary: Color(0xFF7D4CDB),
      ink: Color(0xFF222222),
      quiet: Color(0xFF5E5E5E),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF5F0FD),
      sunken: Color(0xFFFAF7FE),
      border: Color(0xFFDADADA),
      borderStrong: Color(0xFF7D4CDB),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFA886F2),
      ink: Color(0xFFF8F8F8),
      quiet: Color(0xFFB3B0BA),
      page: Color(0xFF16141C),
      card: Color(0xFF16141C),
      muted: Color(0xFF2C2638),
      sunken: Color(0xFF211D2A),
      border: Color(0xFF3B3745),
      borderStrong: Color(0xFFA886F2),
    ),
  ),
  MinimalPresetPalette(
    id: 'metro_map_green',
    name: 'Green line',
    neutral: Color(0xFF777777),
    light: MinimalPresetPage(
      primary: Color(0xFF007A3D),
      ink: Color(0xFF222222),
      quiet: Color(0xFF5E5E5E),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFEAF6EF),
      sunken: Color(0xFFF4FAF6),
      border: Color(0xFFDADADA),
      borderStrong: Color(0xFF007A3D),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF4CC384),
      ink: Color(0xFFF8F8F8),
      quiet: Color(0xFFAEB5B0),
      page: Color(0xFF121A16),
      card: Color(0xFF121A16),
      muted: Color(0xFF1F3128),
      sunken: Color(0xFF19261F),
      border: Color(0xFF36433C),
      borderStrong: Color(0xFF4CC384),
    ),
  ),
  MinimalPresetPalette(
    id: 'metro_map_orange',
    name: 'Orange line',
    neutral: Color(0xFF777777),
    light: MinimalPresetPage(
      primary: Color(0xFFB84600),
      ink: Color(0xFF222222),
      quiet: Color(0xFF5E5E5E),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFFDF1E9),
      sunken: Color(0xFFFEF7F2),
      border: Color(0xFFDADADA),
      borderStrong: Color(0xFFB84600),
      danger: Color(0xFFA8123A),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFFF9452),
      ink: Color(0xFFF8F8F8),
      quiet: Color(0xFFB9B1AB),
      page: Color(0xFF1C1612),
      card: Color(0xFF1C1612),
      muted: Color(0xFF382A20),
      sunken: Color(0xFF2A2019),
      border: Color(0xFF473A31),
      borderStrong: Color(0xFFFF9452),
      danger: Color(0xFFFF7A93),
    ),
  ),
];

/// Pinboard's colours: sand and black on white, and one red.
MinimalThemeData pinboardColors(Brightness brightness) =>
    pinboardPalettes.first.theme(brightness);

/// Pinboard, after Gestalt: what belongs together lies in a soft box, a shade
/// off the page, and nothing has a line. What is chosen is black, and the one
/// colour is kept for the act that matters. Set in Plus Jakarta Sans.
MinimalThemeData pinboardStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  final text = palette.text;
  final dark = palette.brightness == Brightness.dark;
  TextStyle face(TextStyle s) => s.copyWith(
    fontFamily: 'Plus Jakarta Sans',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    letterSpacing: 0,
    wordSpacing: 0,
  );
  TextStyle head(TextStyle s, double size, double line) => face(s).copyWith(
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: line / size,
    letterSpacing: size * -.02,
  );
  const none = WidgetStatePropertyAll(BorderSide.none);
  WidgetStatePropertyAll<Color> fill(Color color) =>
      WidgetStatePropertyAll(color);
  WidgetStatePropertyAll<OutlinedBorder> corner(double radius) =>
      WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(radius)),
        ),
      );
  final button = MinimalStyle(
    shape: corner(16),
    side: none,
    fixedSize: const WidgetStatePropertyAll(Size.fromHeight(40)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
  );
  // At least this tall: a text area grows past it.
  final field = MinimalStyle(
    shape: corner(16),
    side: none,
    minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
    backgroundColor: fill(colors.muted),
  );
  // A plate in the text's colour: where one is, and what is chosen.
  final plate = WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? colors.foreground : null,
  );
  final onPlate = WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? colors.background : null,
  );
  final chosen = MinimalStyle(
    shape: corner(16),
    side: none,
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.foreground
          : colors.muted,
    ),
    foregroundColor: onPlate,
  );
  final here = MinimalStyle(
    side: none,
    backgroundColor: plate,
    foregroundColor: onPlate,
  );
  // The edge of a check or a radio button goes with its fill.
  final ticked = MinimalStyle(
    side: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? BorderSide(color: colors.foreground)
          : null,
    ),
    backgroundColor: plate,
    foregroundColor: onPlate,
  );
  // What floats over the page has no line either: a wide, soft shadow holds it.
  final soft = BoxShadow(
    color: Color(dark ? 0x99000000 : 0x24000000),
    blurRadius: 24,
  );
  const floating = MinimalStyle(side: none);
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 8,
        small: 16,
        medium: 20,
        large: 28,
        extraLarge: 32,
      ),
    ),
    elevation: MinimalElevation(md: [soft], lg: [soft]),
    cardTreatment: MinimalCardTreatment.raised,
    dividers: const MinimalDividers.none(gap: 12),
    hairline: 0,
    iconStroke: 2,
    text: text.copyWith(
      hero: head(text.hero, 52, 56),
      display: head(text.display, 40, 44),
      h1: head(text.h1, 32, 38),
      h2: head(text.h2, 22, 28),
      h3: head(text.h3, 17, 22),
      bodyLarge: face(text.bodyLarge),
      body: face(text.body),
      bodySmall: face(text.bodySmall),
      caption: face(text.caption),
      mono: face(text.mono),
      figure: face(text.figure).copyWith(fontWeight: FontWeight.w700),
      control: face(text.control).copyWith(fontWeight: FontWeight.w600),
      label: face(text.label)
          .copyWith(color: colors.foreground, fontWeight: FontWeight.w700),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(backgroundColor: fill(colors.muted)),
      ghostButton: button,
      destructiveButton: button.copyWith(
        backgroundColor: fill(colors.muted),
        foregroundColor: WidgetStatePropertyAll(colors.destructiveText),
        iconColor: WidgetStatePropertyAll(colors.destructiveText),
      ),
      iconButton: MinimalStyle(shape: corner(16)),
      card: MinimalStyle(side: none, backgroundColor: fill(colors.sunken)),
      textField: field,
      searchField: field,
      select: field,
      datePicker: field,
      composer: field.copyWith(shape: corner(20)),
      segmentedButton: MinimalStyle(
        shape: corner(16),
        side: none,
        fixedSize: const WidgetStatePropertyAll(Size.fromHeight(40)),
        backgroundColor: plate,
        foregroundColor: onPlate,
      ),
      chip: chosen,
      filter: chosen,
      checkbox: ticked.copyWith(shape: corner(6)),
      radio: ticked,
      switchTheme: MinimalStyle(
        backgroundColor: plate,
        foregroundColor: onPlate,
      ),
      slider: MinimalStyle(backgroundColor: fill(colors.foreground)),
      progress: MinimalStyle(foregroundColor: fill(colors.foreground)),
      calendar: here,
      dialog: floating,
      menu: floating,
      snackBar: floating,
      bottomSheet: floating,
      sheet: floating,
      // On a board the pins are white, on columns of sand.
      board: MinimalStyle(side: none, backgroundColor: fill(colors.background)),
      appBar: const MinimalStyle(side: none),
      tabBar: const MinimalStyle(side: none),
      navigationBar: MinimalStyle(
        side: none,
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.foreground : null,
        ),
      ),
      navigationRail: here,
      navigationDrawer: here,
    ),
  );
}

/// Pinboard's palettes: the one colour beside sand and black.
const pinboardPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'pinboard',
    name: 'Red',
    neutral: Color(0xFF7A7970),
    light: MinimalPresetPage(
      primary: Color(0xFFE60023),
      primaryText: Color(0xFFC4001E),
      ink: Color(0xFF111111),
      quiet: Color(0xFF5F5F58),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE5E4DC),
      sunken: Color(0xFFF4F3EC),
      border: Color(0xFFDFDED5),
      borderStrong: Color(0xFFC9C8BE),
      danger: Color(0xFFB3001B),
      successText: Color(0xFF00602F),
      warning: Color(0xFF855000),
      ring: Color(0xFF111111),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFE60023),
      primaryText: Color(0xFFFF8A97),
      ink: Color(0xFFF9F8F2),
      quiet: Color(0xFFB5B4AB),
      page: Color(0xFF000000),
      card: Color(0xFF292926),
      muted: Color(0xFF3A3A35),
      sunken: Color(0xFF242421),
      border: Color(0xFF3A3A35),
      borderStrong: Color(0xFF6B6B63),
      danger: Color(0xFFFF97A3),
      successText: Color(0xFF6FD08C),
      ring: Color(0xFFF9F8F2),
    ),
  ),
  MinimalPresetPalette(
    id: 'pinboard_blue',
    name: 'Blue',
    neutral: Color(0xFF7A7970),
    light: MinimalPresetPage(
      primary: Color(0xFF0A5FD6),
      ink: Color(0xFF111111),
      quiet: Color(0xFF5F5F58),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE5E4DC),
      sunken: Color(0xFFF4F3EC),
      border: Color(0xFFDFDED5),
      borderStrong: Color(0xFFC9C8BE),
      danger: Color(0xFFB3001B),
      successText: Color(0xFF00602F),
      warning: Color(0xFF855000),
      ring: Color(0xFF111111),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF1F71E6),
      primaryText: Color(0xFF8AB8FF),
      ink: Color(0xFFF9F8F2),
      quiet: Color(0xFFB5B4AB),
      page: Color(0xFF000000),
      card: Color(0xFF292926),
      muted: Color(0xFF3A3A35),
      sunken: Color(0xFF242421),
      border: Color(0xFF3A3A35),
      borderStrong: Color(0xFF6B6B63),
      danger: Color(0xFFFF97A3),
      successText: Color(0xFF6FD08C),
      ring: Color(0xFFF9F8F2),
    ),
  ),
  MinimalPresetPalette(
    id: 'pinboard_green',
    name: 'Green',
    neutral: Color(0xFF7A7970),
    light: MinimalPresetPage(
      primary: Color(0xFF006B4F),
      ink: Color(0xFF111111),
      quiet: Color(0xFF5F5F58),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE5E4DC),
      sunken: Color(0xFFF4F3EC),
      border: Color(0xFFDFDED5),
      borderStrong: Color(0xFFC9C8BE),
      danger: Color(0xFFB3001B),
      successText: Color(0xFF00602F),
      warning: Color(0xFF855000),
      ring: Color(0xFF111111),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF00875F),
      primaryText: Color(0xFF63D2A8),
      ink: Color(0xFFF9F8F2),
      quiet: Color(0xFFB5B4AB),
      page: Color(0xFF000000),
      card: Color(0xFF292926),
      muted: Color(0xFF3A3A35),
      sunken: Color(0xFF242421),
      border: Color(0xFF3A3A35),
      borderStrong: Color(0xFF6B6B63),
      danger: Color(0xFFFF97A3),
      successText: Color(0xFF6FD08C),
      ring: Color(0xFFF9F8F2),
    ),
  ),
];

/// Control room's colours: white panels on grey, and blue.
MinimalThemeData controlRoomColors(Brightness brightness) =>
    controlRoomPalettes.first.theme(brightness);

/// Control room, after Blueprint: panels with small corners close together on
/// a grey page, controls 30 high and semibold words on them, a deep shadow
/// under what floats and none under anything else. [controlRoomSide] is its
/// dark side.
MinimalThemeData controlRoomStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  final text = palette.text;
  final dark = palette.brightness == Brightness.dark;
  TextStyle head(TextStyle s, double size, double line) => s.copyWith(
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: line / size,
    letterSpacing: 0,
  );
  final line = WidgetStatePropertyAll(BorderSide(color: colors.borderStrong));
  final edge = WidgetStatePropertyAll(BorderSide(color: colors.border));
  const low = WidgetStatePropertyAll(Size.fromHeight(30));
  const button = MinimalStyle(
    fixedSize: low,
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
  );
  // At least this tall: a text area grows past it.
  final field = MinimalStyle(
    side: line,
    minimumSize: const WidgetStatePropertyAll(Size(0, 30)),
    backgroundColor: WidgetStatePropertyAll(dark ? colors.sunken : colors.card),
  );
  final panel = MinimalStyle(
    side: edge,
    backgroundColor: WidgetStatePropertyAll(colors.card),
  );
  final plate = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? colors.primary : null,
  );
  final onPlate = WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? colors.primaryForeground : null,
  );
  // One close shadow and one wide: what floats stands well above the panels.
  final deep = [
    BoxShadow(
      color: Color(dark ? 0x66000000 : 0x1A111418),
      offset: const Offset(0, 2),
      blurRadius: 4,
    ),
    BoxShadow(
      color: Color(dark ? 0x99000000 : 0x40111418),
      offset: const Offset(0, 12),
      blurRadius: 32,
    ),
  ];
  // On a dark track the accent's lighter shade is the one that shows.
  final mark = WidgetStatePropertyAll(
    dark ? colors.primaryText : colors.primary,
  );
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 4).scheme,
    elevation: MinimalElevation(md: deep, lg: deep),
    cardTreatment: MinimalCardTreatment.raised,
    density: MinimalDensity.compact,
    text: text.copyWith(
      hero: head(text.hero, 40, 44),
      display: head(text.display, 26, 32),
      h1: head(text.h1, 22, 28),
      h2: head(text.h2, 18, 24),
      h3: head(text.h3, 14, 20),
      control: text.control.copyWith(fontWeight: FontWeight.w600),
      label: head(text.label, 13, 18).copyWith(color: colors.foreground),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(
        side: line,
        backgroundColor: WidgetStatePropertyAll(
          dark ? colors.muted : colors.card,
        ),
      ),
      ghostButton: button,
      destructiveButton: button,
      card: panel,
      dialog: panel,
      menu: panel,
      textField: field,
      searchField: field,
      select: field,
      datePicker: field,
      composer: field,
      segmentedButton: MinimalStyle(
        fixedSize: low,
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide.none
              : BorderSide(color: colors.borderStrong),
        ),
        backgroundColor: plate,
        foregroundColor: onPlate,
      ),
      slider: MinimalStyle(backgroundColor: mark),
      progress: MinimalStyle(foregroundColor: mark),
      barChart: MinimalStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primary
              : colors.borderStrong,
        ),
      ),
    ),
  );
}

/// The dark side of a control room, in light mode too: Control room over slate,
/// the current place on a plate of the palette's colour, in a phone's bar in a
/// light shade of it.
MinimalThemeData controlRoomSide(MinimalThemeData palette) {
  final colors = palette.colors;
  final night = controlRoomColors(Brightness.dark);
  final dark = palette.brightness == Brightness.dark;
  final ground = Color(dark ? 0xFF0A0C0F : 0xFF252A31);
  final lit = dark
      ? colors.primaryText
      : Color.lerp(colors.primary, const Color(0xFFFFFFFF), .55)!;
  final theme = controlRoomStyle(
    night.copyWith(
      colors: night.colors.copyWith(
        background: ground,
        card: ground,
        primary: colors.primary,
        primaryForeground: colors.primaryForeground,
        primaryText: lit,
      ),
    ),
  );
  final here = MinimalStyle(
    side: const WidgetStatePropertyAll(BorderSide.none),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? colors.primary : null,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.primaryForeground
          : null,
    ),
  );
  return theme.copyWith(
    components: theme.components.copyWith(
      navigationDrawer: here,
      navigationRail: here,
      navigationBar: MinimalStyle(
        side: const WidgetStatePropertyAll(BorderSide.none),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? lit : null,
        ),
      ),
    ),
  );
}

/// Control room's palettes: the colour of what is lit.
const controlRoomPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'control_room',
    name: 'Blue',
    neutral: Color(0xFF5F6B7C),
    light: MinimalPresetPage(
      primary: Color(0xFF2D72D2),
      primaryText: Color(0xFF215DB0),
      ink: Color(0xFF1C2127),
      quiet: Color(0xFF5B6575),
      page: Color(0xFFEDEFF2),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE5E8EB),
      sunken: Color(0xFFF6F7F9),
      border: Color(0xFFD3D8DE),
      borderStrong: Color(0xFFABB3BF),
      danger: Color(0xFFAC2F33),
      successText: Color(0xFF0F6B43),
      warning: Color(0xFF85500A),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF2D72D2),
      primaryText: Color(0xFF8ABBFF),
      ink: Color(0xFFF6F7F9),
      quiet: Color(0xFFABB3BF),
      page: Color(0xFF15181D),
      card: Color(0xFF252A31),
      muted: Color(0xFF383E47),
      sunken: Color(0xFF1C2127),
      border: Color(0xFF404854),
      borderStrong: Color(0xFF5F6B7C),
      danger: Color(0xFFFA999C),
    ),
  ),
  MinimalPresetPalette(
    id: 'control_room_teal',
    name: 'Teal',
    neutral: Color(0xFF5F6B7C),
    light: MinimalPresetPage(
      primary: Color(0xFF007067),
      ink: Color(0xFF1C2127),
      quiet: Color(0xFF5B6575),
      page: Color(0xFFEDEFF2),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE5E8EB),
      sunken: Color(0xFFF6F7F9),
      border: Color(0xFFD3D8DE),
      borderStrong: Color(0xFFABB3BF),
      danger: Color(0xFFAC2F33),
      successText: Color(0xFF0F6B43),
      warning: Color(0xFF85500A),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF00837A),
      primaryText: Color(0xFF7AE1D8),
      ink: Color(0xFFF6F7F9),
      quiet: Color(0xFFABB3BF),
      page: Color(0xFF15181D),
      card: Color(0xFF252A31),
      muted: Color(0xFF383E47),
      sunken: Color(0xFF1C2127),
      border: Color(0xFF404854),
      borderStrong: Color(0xFF5F6B7C),
      danger: Color(0xFFFA999C),
    ),
  ),
  MinimalPresetPalette(
    id: 'control_room_indigo',
    name: 'Indigo',
    neutral: Color(0xFF5F6B7C),
    light: MinimalPresetPage(
      primary: Color(0xFF634DBF),
      primaryText: Color(0xFF5642A6),
      ink: Color(0xFF1C2127),
      quiet: Color(0xFF5B6575),
      page: Color(0xFFEDEFF2),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE5E8EB),
      sunken: Color(0xFFF6F7F9),
      border: Color(0xFFD3D8DE),
      borderStrong: Color(0xFFABB3BF),
      danger: Color(0xFFAC2F33),
      successText: Color(0xFF0F6B43),
      warning: Color(0xFF85500A),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF7961DB),
      primaryText: Color(0xFFBDADFF),
      ink: Color(0xFFF6F7F9),
      quiet: Color(0xFFABB3BF),
      page: Color(0xFF15181D),
      card: Color(0xFF252A31),
      muted: Color(0xFF383E47),
      sunken: Color(0xFF1C2127),
      border: Color(0xFF404854),
      borderStrong: Color(0xFF5F6B7C),
      danger: Color(0xFFFA999C),
    ),
  ),
];

/// Data centre's colours: blue on white, on near black in the dark.
MinimalThemeData dataCentreColors(Brightness brightness) =>
    dataCentrePalettes.first.theme(brightness);

/// Data centre, after Cloudscape: outlined panels with corners of 16 under
/// bold headings, fields with corners of 8, and buttons that are pills drawn
/// in the accent. [dataCentreBar] is the dark bar over it. Set in Open Sans.
MinimalThemeData dataCentreStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  final text = palette.text;
  final accent = colors.primaryText;
  TextStyle face(TextStyle s) => s.copyWith(
    fontFamily: 'Open Sans',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    letterSpacing: 0,
    wordSpacing: 0,
  );
  TextStyle head(TextStyle s, double size, double line) => face(
    s,
  ).copyWith(fontWeight: FontWeight.w700, fontSize: size, height: line / size);
  const pill = WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder());
  const tall = WidgetStatePropertyAll(Size.fromHeight(32));
  final drawn = WidgetStatePropertyAll(BorderSide(color: accent, width: 2));
  final edge = WidgetStatePropertyAll(BorderSide(color: colors.border));
  final line = WidgetStatePropertyAll(BorderSide(color: colors.borderStrong));
  const button = MinimalStyle(
    shape: pill,
    fixedSize: tall,
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
  );
  const eight = WidgetStatePropertyAll<OutlinedBorder>(
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
  );
  // At least this tall: a text area grows past it.
  final field = MinimalStyle(
    shape: eight,
    side: line,
    minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
  );
  // What is chosen is drawn in the accent on a breath of it.
  final tint = Color.alphaBlend(
    accent.withValues(alpha: .08),
    colors.background,
  );
  final chosen = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? tint : null,
  );
  final onChosen = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? accent : null,
  );
  final panel = MinimalStyle(side: edge);
  // The current place is said in the accent and in bold, on no plate.
  final here = MinimalStyle(
    side: edge,
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.background.withValues(alpha: 0)
          : null,
    ),
    foregroundColor: onChosen,
  );
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 4,
        small: 8,
        medium: 16,
        large: 16,
        extraLarge: 16,
      ),
    ),
    elevation: MinimalElevation.of(palette.brightness).copyWith(sm: const []),
    cardTreatment: MinimalCardTreatment.raised,
    iconStroke: 2,
    text: text.copyWith(
      hero: head(text.hero, 42, 48),
      display: head(text.display, 28, 36),
      h1: head(text.h1, 24, 30),
      h2: head(text.h2, 20, 24),
      h3: head(text.h3, 16, 20),
      bodyLarge: face(text.bodyLarge),
      body: face(text.body),
      bodySmall: face(text.bodySmall),
      caption: face(text.caption),
      mono: face(text.mono),
      figure: face(text.figure).copyWith(fontWeight: FontWeight.w700),
      control: face(text.control).copyWith(fontWeight: FontWeight.w700),
      label: head(text.label, 14, 20).copyWith(color: colors.foreground),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(
        side: drawn,
        foregroundColor: WidgetStatePropertyAll(accent),
        iconColor: WidgetStatePropertyAll(accent),
      ),
      ghostButton: button.copyWith(
        foregroundColor: WidgetStatePropertyAll(accent),
        iconColor: WidgetStatePropertyAll(accent),
      ),
      destructiveButton: button,
      card: panel,
      dialog: panel,
      menu: MinimalStyle(shape: eight, side: line),
      snackBar: panel,
      bottomSheet: panel,
      sheet: panel,
      textField: field,
      searchField: field,
      select: field,
      datePicker: field,
      composer: field,
      segmentedButton: MinimalStyle(
        fixedSize: tall,
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide(color: accent, width: 2)
              : BorderSide(color: colors.borderStrong),
        ),
        backgroundColor: chosen,
        foregroundColor: onChosen,
      ),
      chip: MinimalStyle(backgroundColor: chosen, foregroundColor: onChosen),
      filter: MinimalStyle(
        shape: pill,
        backgroundColor: chosen,
        foregroundColor: onChosen,
      ),
      progress: MinimalStyle(foregroundColor: WidgetStatePropertyAll(accent)),
      barChart: MinimalStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? accent
              : Color.lerp(accent, colors.background, .6),
        ),
      ),
      tabBar: MinimalStyle(foregroundColor: onChosen),
      navigationBar: here,
      navigationRail: here,
      navigationDrawer: here,
    ),
  );
}

/// The dark bar across the top of the window, in light mode too: the app's
/// name, the search and the account stand in it. On a phone it is the page's own
/// bar.
MinimalThemeData dataCentreBar(MinimalThemeData palette) {
  final night = dataCentreColors(Brightness.dark);
  const ground = Color(0xFF0F141A);
  final dark = palette.brightness == Brightness.dark;
  return dataCentreStyle(
    night.copyWith(
      colors: night.colors.copyWith(
        background: dark ? ground : const Color(0xFF161D26),
        card: dark ? ground : const Color(0xFF161D26),
        primary: dark ? palette.colors.primary : null,
        primaryText: dark ? palette.colors.primaryText : null,
      ),
    ),
  );
}

/// Data centre's palettes: the colour of what can be pressed.
const dataCentrePalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'data_centre',
    name: 'Blue',
    neutral: Color(0xFF656871),
    light: MinimalPresetPage(
      primary: Color(0xFF006CE0),
      ink: Color(0xFF0F141A),
      quiet: Color(0xFF565962),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFEBEBF0),
      sunken: Color(0xFFF6F6F9),
      border: Color(0xFFC6C6CD),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFC40000),
      successText: Color(0xFF00752B),
      warning: Color(0xFF8A5300),
      primaryText: Color(0xFF0064D0),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF42B4FF),
      ink: Color(0xFFEBEBF0),
      quiet: Color(0xFFB4B4BB),
      page: Color(0xFF161D26),
      card: Color(0xFF161D26),
      muted: Color(0xFF2B3442),
      sunken: Color(0xFF1B232D),
      border: Color(0xFF424650),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFFF7A7A),
    ),
  ),
  MinimalPresetPalette(
    id: 'data_centre_violet',
    name: 'Violet',
    neutral: Color(0xFF656871),
    light: MinimalPresetPage(
      primary: Color(0xFF7300E5),
      ink: Color(0xFF0F141A),
      quiet: Color(0xFF565962),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFEBEBF0),
      sunken: Color(0xFFF6F6F9),
      border: Color(0xFFC6C6CD),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFC40000),
      successText: Color(0xFF00752B),
      warning: Color(0xFF8A5300),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFBF80FF),
      ink: Color(0xFFEBEBF0),
      quiet: Color(0xFFB4B4BB),
      page: Color(0xFF161D26),
      card: Color(0xFF161D26),
      muted: Color(0xFF2B3442),
      sunken: Color(0xFF1B232D),
      border: Color(0xFF424650),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFFF7A7A),
    ),
  ),
  MinimalPresetPalette(
    id: 'data_centre_green',
    name: 'Green',
    neutral: Color(0xFF656871),
    light: MinimalPresetPage(
      primary: Color(0xFF00802F),
      ink: Color(0xFF0F141A),
      quiet: Color(0xFF565962),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFEBEBF0),
      sunken: Color(0xFFF6F6F9),
      border: Color(0xFFC6C6CD),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFC40000),
      successText: Color(0xFF00752B),
      warning: Color(0xFF8A5300),
      primaryText: Color(0xFF007A2C),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF2BB534),
      ink: Color(0xFFEBEBF0),
      quiet: Color(0xFFB4B4BB),
      page: Color(0xFF161D26),
      card: Color(0xFF161D26),
      muted: Color(0xFF2B3442),
      sunken: Color(0xFF1B232D),
      border: Color(0xFF424650),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFFF7A7A),
    ),
  ),
];

/// E-reader's colours: ink on the grey of electronic paper.
MinimalThemeData eReaderColors(Brightness brightness) =>
    eReaderPalettes.first.theme(brightness);

/// E-reader: a page of ink. Outlines of two pixels hold what belongs together
/// and what can be pressed, what is chosen is printed in reverse, and as the
/// paper redraws slowly nothing casts a shadow or moves. Set in Literata.
MinimalThemeData eReaderStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  final text = palette.text;
  final ink = colors.foreground;
  TextStyle face(TextStyle s) => s.copyWith(
    fontFamily: 'Literata',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    letterSpacing: 0,
    wordSpacing: 0,
  );
  TextStyle head(TextStyle s, double size, double line) => face(
    s,
  ).copyWith(fontWeight: FontWeight.w600, fontSize: size, height: line / size);
  final outline = WidgetStatePropertyAll(BorderSide(color: ink, width: 2));
  final paper = WidgetStatePropertyAll(colors.background);
  const tall = WidgetStatePropertyAll(Size.fromHeight(40));
  final plate = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? ink : null,
  );
  final onPlate = WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? colors.background : null,
  );
  final reversed = MinimalStyle(
    side: outline,
    backgroundColor: plate,
    foregroundColor: onPlate,
  );
  final box = MinimalStyle(side: outline, backgroundColor: paper);
  // At least this tall: a text area grows past it.
  final field = MinimalStyle(
    side: outline,
    minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
    backgroundColor: paper,
  );
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 10).scheme,
    elevation: const MinimalElevation(md: [], lg: []),
    motion: MinimalMotion.off,
    cardTreatment: MinimalCardTreatment.raised,
    iconStroke: 2,
    text: text.copyWith(
      hero: head(text.hero, 44, 52),
      display: head(text.display, 34, 42),
      h1: head(text.h1, 26, 34),
      h2: head(text.h2, 20, 28),
      h3: head(text.h3, 16, 22),
      bodyLarge: face(text.bodyLarge),
      body: face(text.body),
      bodySmall: face(text.bodySmall),
      caption: face(text.caption),
      mono: face(text.mono),
      figure: face(text.figure).copyWith(fontWeight: FontWeight.w600),
      control: face(text.control).copyWith(fontWeight: FontWeight.w600),
      label: face(text.label).copyWith(color: ink, fontWeight: FontWeight.w700),
    ),
    components: palette.components.copyWith(
      primaryButton: MinimalStyle(
        fixedSize: tall,
        backgroundColor: WidgetStatePropertyAll(ink),
        foregroundColor: paper,
        iconColor: paper,
      ),
      secondaryButton: MinimalStyle(
        fixedSize: tall,
        side: outline,
        backgroundColor: paper,
      ),
      ghostButton: const MinimalStyle(fixedSize: tall),
      destructiveButton: MinimalStyle(
        fixedSize: tall,
        side: outline,
        backgroundColor: paper,
        foregroundColor: WidgetStatePropertyAll(colors.destructiveText),
        iconColor: WidgetStatePropertyAll(colors.destructiveText),
      ),
      card: box,
      dialog: box,
      menu: box,
      snackBar: box,
      bottomSheet: box,
      sheet: box,
      board: box,
      textField: field,
      searchField: field,
      select: field,
      datePicker: field,
      composer: field,
      segmentedButton: MinimalStyle(
        fixedSize: tall,
        side: outline,
        backgroundColor: plate,
        foregroundColor: onPlate,
      ),
      chip: reversed,
      filter: reversed,
      checkbox: reversed,
      radio: reversed,
      calendar: MinimalStyle(backgroundColor: plate, foregroundColor: onPlate),
      switchTheme: MinimalStyle(
        backgroundColor: plate,
        foregroundColor: onPlate,
      ),
      slider: MinimalStyle(backgroundColor: WidgetStatePropertyAll(ink)),
      progress: MinimalStyle(foregroundColor: WidgetStatePropertyAll(ink)),
      appBar: MinimalStyle(side: outline),
      navigationBar: reversed,
      navigationRail: reversed,
      navigationDrawer: reversed,
    ),
  );
}

/// E-reader's palettes: the paper, and the lamp behind it. Ink is their one
/// colour, so what is late or wrong has to be said by weight and form.
const eReaderPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'e_reader',
    name: 'Paper',
    neutral: Color(0xFF6E6D67),
    inkOnly: true,
    light: MinimalPresetPage(
      primary: Color(0xFF1A1A1A),
      ink: Color(0xFF1A1A1A),
      quiet: Color(0xFF4C4B47),
      page: Color(0xFFDDDCD6),
      card: Color(0xFFDDDCD6),
      muted: Color(0xFFC9C8C0),
      sunken: Color(0xFFD2D1CA),
      border: Color(0xFF9C9B94),
      borderStrong: Color(0xFF1A1A1A),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFDDDCD6),
      ink: Color(0xFFDDDCD6),
      quiet: Color(0xFFABAAA3),
      page: Color(0xFF1A1A18),
      card: Color(0xFF1A1A18),
      muted: Color(0xFF35342F),
      sunken: Color(0xFF242421),
      border: Color(0xFF5A5953),
      borderStrong: Color(0xFFDDDCD6),
    ),
  ),
  MinimalPresetPalette(
    id: 'e_reader_lamp',
    name: 'Warm lamp',
    neutral: Color(0xFF756B58),
    inkOnly: true,
    light: MinimalPresetPage(
      primary: Color(0xFF2A1F12),
      ink: Color(0xFF2A1F12),
      quiet: Color(0xFF5A4B36),
      page: Color(0xFFEBDCBB),
      card: Color(0xFFEBDCBB),
      muted: Color(0xFFD9C79F),
      sunken: Color(0xFFE1D0AB),
      border: Color(0xFFAD9A74),
      borderStrong: Color(0xFF2A1F12),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFEBCF9A),
      ink: Color(0xFFEBCF9A),
      quiet: Color(0xFFB79F73),
      page: Color(0xFF1C150C),
      card: Color(0xFF1C150C),
      muted: Color(0xFF3A2E1C),
      sunken: Color(0xFF271E12),
      border: Color(0xFF655133),
      borderStrong: Color(0xFFEBCF9A),
    ),
  ),
  MinimalPresetPalette(
    id: 'e_reader_white',
    name: 'White',
    neutral: Color(0xFF6E6E6E),
    inkOnly: true,
    light: MinimalPresetPage(
      primary: Color(0xFF000000),
      ink: Color(0xFF000000),
      quiet: Color(0xFF4A4A4A),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE2E2E2),
      sunken: Color(0xFFF1F1F1),
      border: Color(0xFFA6A6A6),
      borderStrong: Color(0xFF000000),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFFFFFFF),
      ink: Color(0xFFFFFFFF),
      quiet: Color(0xFFB8B8B8),
      page: Color(0xFF000000),
      card: Color(0xFF000000),
      muted: Color(0xFF2E2E2E),
      sunken: Color(0xFF161616),
      border: Color(0xFF5E5E5E),
      borderStrong: Color(0xFFFFFFFF),
    ),
  ),
];
