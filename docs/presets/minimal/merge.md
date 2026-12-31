# Merge, a preset of Minimal

Like a code review: lists in boxes with a grey header, an orange line under the selected tab, blue links and one green button.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Based on: [GitHub Primer](https://primer.style), MIT
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Corner radius: 8 px → 6 px
- Main button: The accent → Green
- Delete button: Red → Red text
- Tag shape: Rounded → Pills
- Control size: Standard → Compact
- Icon line width: 1.75 px → 1.5 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, `App` and `Home`, and give your `MinimalApp` the themes as they do. Stint adds the grey head rows, the pills round its counts and the green New button.

```dart
// Merge, a preset of Minimal based on GitHub Primer (MIT).
// Stint adds the grey head rows, the pills round its counts and the green New button.
// Add the package first: flutter pub add minimal_ui
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData colorsFor(Brightness brightness) => mergeColors(brightness);

MinimalThemeData themeFor(Brightness brightness) =>
    mergeStyle(colorsFor(brightness));

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MinimalApp(
      light: themeFor(Brightness.light),
      dark: themeFor(Brightness.dark),
      home: const Home(),
    );
  }
}

/// The sidebar and the tab bar have a theme of their own, the page the app's.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final page = MinimalTheme.of(context);
    return MinimalTheme(
      data: mergeSide(colorsFor(page.brightness)),
      child: MinimalAppShell(
        destinations: const [
          MinimalNavItem(Icon(LucideIcons.calendar), 'Today'),
          MinimalNavItem(Icon(LucideIcons.folder), 'Projects'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (index) {},
        body: MinimalTheme(
          data: page,
          child: MinimalScaffold(
            body: Text('Good morning, Maya', style: page.text.display),
          ),
        ),
      ),
    );
  }
}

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
        corners: const WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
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
```
