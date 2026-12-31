# Bento, a preset of Minimal

White boxes on a grey page, one for each group of rows, without lines, and buttons with round ends.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Based on: [HeroUI](https://heroui.com), Apache-2.0
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Border thickness: 1 px → none
- Cards: outlined → raised
- Corner radius: 8 px → 12 px
- Button shape: rounded → pills
- Tag shape: rounded → pills
- Between rows: a line → space

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `MinimalApp` the settings that `main` gives it.

```dart
// Bento, a preset of Minimal based on HeroUI (Apache-2.0).
// Add the package first: flutter pub add minimal_ui
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    bentoStyle(bentoColors(brightness));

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

/// Bento's colours: white on a grey tray, and one blue.
MinimalThemeData bentoColors(Brightness brightness) =>
    bentoPalettes.first.theme(brightness);

/// Bento, a lunch box: no rules and no frames. A box stands off the tray by its fill
/// and a small shadow, a group of rows shares one box, a field is a well in
/// it and everything pressed is a pill.
MinimalThemeData bentoStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  const none = WidgetStatePropertyAll(BorderSide.none);
  const pill = WidgetStatePropertyAll(RawCorners.all(RawCorner.full));
  const tall = WidgetStatePropertyAll(Size.fromHeight(36));
  const wide = WidgetStatePropertyAll<EdgeInsetsGeometry>(
    EdgeInsets.symmetric(horizontal: 16),
  );
  const button = MinimalStyle(corners: pill, fixedSize: tall, padding: wide);
  final quiet = WidgetStatePropertyAll(colors.muted);
  // At least this tall: a text area grows past it.
  final well = MinimalStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
    side: none,
    backgroundColor: WidgetStatePropertyAll(colors.sunken),
  );
  final small = MinimalStyle(
    corners: pill,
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
      iconButton: const MinimalStyle(corners: pill),
      textField: well,
      numberField: small,
      // A search stands on the tray, not in a box.
      searchField: well.copyWith(
        backgroundColor: WidgetStatePropertyAll(colors.card),
      ),
      chip: small,
      filter: small,
      segmentedButton: MinimalStyle(
        corners: pill,
        fixedSize: tall,
        side: none,
        backgroundColor: WidgetStatePropertyAll(colors.card),
      ),
      tag: const MinimalStyle(corners: pill, side: none),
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
```
