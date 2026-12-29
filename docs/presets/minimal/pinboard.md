# Pinboard, a preset of Minimal

A board of pins: soft boxes the colour of sand on white, no line anywhere, black where you are, and a single red.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- After: [Gestalt](https://gestalt.pinterest.systems), Apache-2.0
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Lines: 1 px → none
- Cards: outlined → filled
- Corners: 8 px → 16 px
- Delete button: red → red words
- Headings: Geist → Plus Jakarta Sans
- Between rows: a line → space

## Its code

It runs as it is; in an app of your own, give the same settings to `MinimalApp`.

```dart
// Pinboard, a preset of Minimal after Gestalt (Apache-2.0).
// Add the package first: flutter pub add minimal_ui
// It sets everything in Plus Jakarta Sans: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/PlusJakartaSans.ttf
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    pinboardStyle(pinboardColors(brightness));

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
```
