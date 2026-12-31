# E-reader, a preset of Minimal

Like an e-reader: a book typeface, dark outlines, no shadows, no animation, and light on dark for what is selected.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Corner radius: 8 px → 10 px
- Shadows: On → Off
- Heading typeface: Geist → Literata
- Icon line width: 1.75 px → 2 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `MinimalApp` the settings that `main` gives it. Stint adds the bold, underlined words and the thicker bar where something is late.

```dart
// E-reader, a preset of Minimal.
// Stint adds the bold, underlined words and the thicker bar where something is late.
// Add the package first: flutter pub add minimal_ui
// It sets everything in Literata: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Literata.ttf
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    eReaderStyle(eReaderColors(brightness));

void main() => runApp(
  MinimalApp(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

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
```
