# Metro map, a preset of Minimal

The map in the station: one thick coloured line runs past every page, what stands on it is outlined in its colour, and a choice is a stop.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- After: [Grommet](https://grommet.io), Apache-2.0
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Corners: 8 px → 20 px
- Buttons: rounded → pills
- Labels: rounded → pills
- Headings: Geist → Cabin
- Icon lines: 1.8 px → 2 px

## Its code

It runs as it is; in an app of your own, give the same settings to `MinimalApp`.

```dart
// Metro map, a preset of Minimal after Grommet (Apache-2.0).
// Add the package first: flutter pub add minimal_ui
// It sets everything in Cabin: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Cabin.ttf
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    metroMapStyle(metroMapColors(brightness));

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
```
