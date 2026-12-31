# Dairy, a preset of Minimal

Like a milk carton: headings, labels and buttons in blue on butter yellow, or in butter yellow on dark brown in dark mode.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Based on: [Astryx’s Butter theme](https://astryx.atmeta.com), MIT
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Corner radius: 8 px → 10 px
- Heading typeface: Geist → Outfit
- Icon line width: 1.75 px → 2 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `MinimalApp` the settings that `main` gives it.

```dart
// Dairy, a preset of Minimal based on Astryx’s Butter theme (MIT).
// Add the package first: flutter pub add minimal_ui
// It sets its headings in Outfit: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Outfit.ttf
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    dairyStyle(dairyColors(brightness));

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
```
