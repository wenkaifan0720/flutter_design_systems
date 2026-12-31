# Flip phone, a preset of Minimal

Like a phone’s menu from 2003: white square boxes with thin dark outlines on lavender, and lime for the second button.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Based on: [Astryx’s Y2K theme](https://astryx.atmeta.com), MIT
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Border thickness: 1 px → 0.5 px
- Corner radius: 8 px → square
- Tag shape: rounded → pills
- Icon line width: 1.8 px → 2 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `MinimalApp` the settings that `main` gives it.

```dart
// Flip phone, a preset of Minimal based on Astryx’s Y2K theme (MIT).
// Add the package first: flutter pub add minimal_ui
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    flipPhoneStyle(flipPhoneColors(brightness));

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
      tag: const MinimalStyle(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
      ),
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
```
