# Paper, a preset of Minimal

A cream page with terracotta as the accent, round corners, tall controls, and space in place of lines between rows.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Corner radius: 8 px → 12 px
- Control size: Standard → Large
- Between rows: A line → Space

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `MinimalApp` the settings that `main` gives it.

```dart
// Paper, a preset of Minimal.
// Add the package first: flutter pub add minimal_ui
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    paperStyle(paperColors(brightness));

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
```
