# Merge, a preset of Minimal

A code review: green for the one button that finishes it, grey for the others, blue links, 6 px corners and labels as outlined pills.

- Look: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- After: [GitHub Primer](https://primer.style), MIT
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Corners: 8 px → 6 px
- Main button: the accent → green
- Delete button: red → red words
- Labels: rounded → pills
- Icon lines: 1.8 px → 1.5 px

## Its code

It runs as it is; in an app of your own, give the same settings to `MinimalApp`.

```dart
// Merge, a preset of Minimal after GitHub Primer (MIT).
// Add the package first: flutter pub add minimal_ui
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    mergeStyle(mergeColors(brightness));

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
        primaryText: page.primaryText ?? page.primary,
        destructive: page.danger,
        destructiveText: page.danger,
        success: page.success,
        onSuccess: page.success == null ? null : const Color(0xFFFFFFFF),
        successText: page.successText,
        warning: page.warning,
        warningText: page.warning,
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
    this.primaryText,
    this.warning,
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
}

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
```
