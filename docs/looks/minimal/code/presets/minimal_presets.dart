// Five ways to make Minimal an app's own, written with the look's public API
// only (README "Make it yours"). Each preset is a style and its own colours,
// apart: the style (corners, lines, type, density, cards, dividers, depth,
// icon stroke and part themes) reads colours by role only, so it lays over
// any palette's theme (Minimal's own, an app's, a palette a demo offers), and
// the colours (an accent and a neutral grey through MinimalThemeData.from)
// give its theme in light and dark mode. Each keeps the look's laws: corners
// inside its shape ranges and the same on every side, hairlines no heavier
// than 1, an icon stroke Lucide cuts (1.5 to 2), one accent, a choice said
// in ink, nothing on the page casting a shadow. The options that leave them
// (corners past the ranges or uneven, heavier lines, raised or tinted cards)
// are an app's to take: the options sheet draws them and the rebrand takes
// some. Copy the
// one nearest your brand and change what you like; none is part of the
// package's API.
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

  /// The preset in its own colours.
  MinimalThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the five presets.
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
        'Warm and soft: terracotta, 12 px corners, roomy 44 px controls, '
        '22 px choices, medium headings and rows apart by space.',
    colors: paperColors,
    style: paperStyle,
  ),
  MinimalPreset(
    id: 'studio',
    name: 'Studio',
    description:
        'A confident maker\'s tool: indigo, 6 px corners, a 2 px icon '
        'stroke, semibold labels, flat cards, 40 px controls and 20 px '
        'choices.',
    colors: studioColors,
    style: studioStyle,
  ),
  MinimalPreset(
    id: 'print',
    name: 'Print',
    description:
        'Ink on paper: an ink accent, half-pixel rules, 2 px corners, '
        '36 px controls, flat cards and rows set apart by space, not rules.',
    colors: printColors,
    style: printStyle,
  ),
  MinimalPreset(
    id: 'folio',
    name: 'Folio',
    description:
        'An editorial reader: teal on stone, the roundest corners the look '
        'keeps, large light headings, roomy lines, 18 px choices and rules '
        'set in past the rows\' glyphs.',
    colors: folioColors,
    style: folioStyle,
  ),
];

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

/// Paper's colours: terracotta on warm greys.
MinimalThemeData paperColors(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFFB4532A),
  neutral: const Color(0xFF8B7355),
  brightness: brightness,
);

/// Paper, warm and soft: 12 px corners and a soft 6 px check, roomy 44 px
/// controls with wide buttons, 40 px chips, 22 px choices on a 44 × 26
/// switch, medium-weight headings, airy reading lines and rows set apart
/// by space, not rules.
MinimalThemeData paperStyle(MinimalThemeData palette) {
  final text = palette.text;
  TextStyle medium(TextStyle s) => s.copyWith(fontWeight: FontWeight.w500);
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
      textField: control,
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

/// Studio's colours: indigo on Minimal's neutral greys.
MinimalThemeData studioColors(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFF4F46E5),
  brightness: brightness,
);

/// Studio, a confident maker's tool: 6 px corners, the heavier icon cut,
/// semibold control labels, flat cards, and a bigger hand: buttons,
/// fields, selects, segments and icon buttons 40 px, filters and chips 36,
/// checkboxes and radios 20, a 40 × 24 switch.
MinimalThemeData studioStyle(MinimalThemeData palette) {
  final text = palette.text;
  const control = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
  );
  const pill = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(36)),
  );
  const choice = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(20)),
  );
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 6).scheme,
    iconStroke: 2,
    cardTreatment: MinimalCardTreatment.flat,
    text: text.copyWith(
      control: text.control.copyWith(fontWeight: FontWeight.w600),
    ),
    components: palette.components.copyWith(
      primaryButton: control,
      secondaryButton: control,
      ghostButton: control,
      destructiveButton: control,
      iconButton: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(40)),
      ),
      textField: control,
      select: control,
      segmentedButton: control,
      filter: pill,
      chip: pill,
      checkbox: choice,
      radio: choice,
      switchTheme: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size(40, 24)),
      ),
    ),
  );
}

/// Print's colours: ink on Minimal's neutral greys, near-black in light mode
/// and near-white in dark mode.
MinimalThemeData printColors(Brightness brightness) => MinimalThemeData.from(
  primary: brightness == Brightness.light
      ? const Color(0xFF18181B)
      : const Color(0xFFF4F4F5),
  brightness: brightness,
);

/// Print, ink on paper: rules half a pixel (a control's rim keeps a whole
/// one, so an empty check reads in dark mode), 2 px corners, 36 px controls,
/// the finer icon cut, flat cards, no shadows, and rows set apart by a gap
/// rather than ruled.
MinimalThemeData printStyle(MinimalThemeData palette) {
  const control = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(36)),
  );
  return palette.copyWith(
    hairline: .5,
    shapeScheme: const MinimalShapes(radius: 2).scheme,
    cardTreatment: MinimalCardTreatment.flat,
    elevation: MinimalElevation.none,
    dividers: const MinimalDividers.none(gap: 4),
    iconStroke: 1.5,
    components: palette.components.copyWith(
      primaryButton: control,
      secondaryButton: control,
      ghostButton: control,
      destructiveButton: control,
      textField: control,
      select: control,
      segmentedButton: control,
      switchTheme: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size(36, 20)),
      ),
    ),
  );
}

/// Folio's colours: teal on stone greys.
MinimalThemeData folioColors(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFF0F766E),
  neutral: const Color(0xFF78716C),
  brightness: brightness,
);

/// Folio, an editorial reader: the roundest corners the look's ranges keep,
/// large light headings drawn tight, roomy reading lines, 40 px controls,
/// 18 px choices and rules set in past a row's leading glyph.
MinimalThemeData folioStyle(MinimalThemeData palette) {
  final text = palette.text;
  TextStyle light(TextStyle s, double grow) => s.copyWith(
    fontWeight: FontWeight.w400,
    fontSize: s.fontSize! + grow,
    letterSpacing: -.5,
  );
  const control = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
  );
  const choice = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(18)),
  );
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 6,
        small: 10,
        medium: 14,
        large: 20,
        extraLarge: 24,
      ),
    ),
    dividers: const MinimalDividers.rules(
      indent: EdgeInsetsDirectional.only(start: 52),
    ),
    text: text.copyWith(
      hero: light(text.hero, 4),
      display: light(text.display, 4),
      h1: light(text.h1, 3),
      h2: light(text.h2, 2),
      bodyLarge: text.bodyLarge.copyWith(height: 26 / 15),
      body: text.body.copyWith(height: 22 / 14),
    ),
    components: palette.components.copyWith(
      primaryButton: control,
      secondaryButton: control,
      ghostButton: control,
      destructiveButton: control,
      textField: control,
      select: control,
      segmentedButton: control,
      checkbox: choice,
      radio: choice,
    ),
  );
}
