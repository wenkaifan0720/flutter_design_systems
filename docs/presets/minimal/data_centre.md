# Data centre, a preset of Minimal

The console of a large computer service: a dark bar across the window, white panels with round corners, and pills drawn in blue.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- After: [Cloudscape](https://cloudscape.design), Apache-2.0
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Buttons: rounded → pills
- Headings: Geist → Open Sans
- Icon lines: 1.8 px → 2 px

## Its code

It runs as it is; in an app of your own, give the same settings to `MinimalApp`.

```dart
// Data centre, a preset of Minimal after Cloudscape (Apache-2.0).
// Add the package first: flutter pub add minimal_ui
// It sets everything in Open Sans: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/OpenSans.ttf
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';

MinimalThemeData colorsFor(Brightness brightness) =>
    dataCentreColors(brightness);

MinimalThemeData themeFor(Brightness brightness) =>
    dataCentreStyle(colorsFor(brightness));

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

/// The bar across the window has a theme of its own, the rest the app's.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final page = MinimalTheme.of(context);
    final bar = dataCentreBar(colorsFor(page.brightness));
    return Column(
      children: [
        MinimalTheme(
          data: bar,
          child: ColoredBox(
            color: bar.background,
            child: const SafeArea(
              bottom: false,
              child: MinimalAppBar(title: 'Studio', large: false),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: MinimalAppShell(
              destinations: const [
                MinimalNavItem(Icon(LucideIcons.calendar), 'Today'),
                MinimalNavItem(Icon(LucideIcons.folder), 'Projects'),
              ],
              selectedIndex: 0,
              onDestinationSelected: (index) {},
              body: MinimalScaffold(
                body: Text('Good morning, Maya', style: page.text.display),
              ),
            ),
          ),
        ),
      ],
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

/// Data centre's colours: blue on white, on near black in the dark.
MinimalThemeData dataCentreColors(Brightness brightness) =>
    dataCentrePalettes.first.theme(brightness);

/// Data centre, after Cloudscape: outlined panels with corners of 16 under
/// bold headings, fields with corners of 8, and buttons that are pills drawn
/// in the accent. [dataCentreBar] is the dark bar over it. Set in Open Sans.
MinimalThemeData dataCentreStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  final text = palette.text;
  final accent = colors.primaryText;
  TextStyle face(TextStyle s) => s.copyWith(
    fontFamily: 'Open Sans',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    letterSpacing: 0,
    wordSpacing: 0,
  );
  TextStyle head(TextStyle s, double size, double line) => face(
    s,
  ).copyWith(fontWeight: FontWeight.w700, fontSize: size, height: line / size);
  const pill = WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder());
  const tall = WidgetStatePropertyAll(Size.fromHeight(32));
  final drawn = WidgetStatePropertyAll(BorderSide(color: accent, width: 2));
  final edge = WidgetStatePropertyAll(BorderSide(color: colors.border));
  final line = WidgetStatePropertyAll(BorderSide(color: colors.borderStrong));
  const button = MinimalStyle(
    shape: pill,
    fixedSize: tall,
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
  );
  const eight = WidgetStatePropertyAll<OutlinedBorder>(
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
  );
  // At least this tall: a text area grows past it.
  final field = MinimalStyle(
    shape: eight,
    side: line,
    minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
  );
  // What is chosen is drawn in the accent on a breath of it.
  final tint = Color.alphaBlend(
    accent.withValues(alpha: .08),
    colors.background,
  );
  final chosen = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? tint : null,
  );
  final onChosen = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? accent : null,
  );
  final panel = MinimalStyle(side: edge);
  // The current place is said in the accent and in bold, on no plate.
  final here = MinimalStyle(
    side: edge,
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.background.withValues(alpha: 0)
          : null,
    ),
    foregroundColor: onChosen,
  );
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 4,
        small: 8,
        medium: 16,
        large: 16,
        extraLarge: 16,
      ),
    ),
    elevation: MinimalElevation.of(palette.brightness).copyWith(sm: const []),
    cardTreatment: MinimalCardTreatment.raised,
    iconStroke: 2,
    text: text.copyWith(
      hero: head(text.hero, 42, 48),
      display: head(text.display, 28, 36),
      h1: head(text.h1, 24, 30),
      h2: head(text.h2, 20, 24),
      h3: head(text.h3, 16, 20),
      bodyLarge: face(text.bodyLarge),
      body: face(text.body),
      bodySmall: face(text.bodySmall),
      caption: face(text.caption),
      mono: face(text.mono),
      figure: face(text.figure).copyWith(fontWeight: FontWeight.w700),
      control: face(text.control).copyWith(fontWeight: FontWeight.w700),
      label: head(text.label, 14, 20).copyWith(color: colors.foreground),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(
        side: drawn,
        foregroundColor: WidgetStatePropertyAll(accent),
        iconColor: WidgetStatePropertyAll(accent),
      ),
      ghostButton: button.copyWith(
        foregroundColor: WidgetStatePropertyAll(accent),
        iconColor: WidgetStatePropertyAll(accent),
      ),
      destructiveButton: button,
      card: panel,
      dialog: panel,
      menu: MinimalStyle(shape: eight, side: line),
      snackBar: panel,
      bottomSheet: panel,
      sheet: panel,
      textField: field,
      searchField: field,
      select: field,
      datePicker: field,
      composer: field,
      segmentedButton: MinimalStyle(
        fixedSize: tall,
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide(color: accent, width: 2)
              : BorderSide(color: colors.borderStrong),
        ),
        backgroundColor: chosen,
        foregroundColor: onChosen,
      ),
      chip: MinimalStyle(backgroundColor: chosen, foregroundColor: onChosen),
      filter: MinimalStyle(
        shape: pill,
        backgroundColor: chosen,
        foregroundColor: onChosen,
      ),
      progress: MinimalStyle(foregroundColor: WidgetStatePropertyAll(accent)),
      barChart: MinimalStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? accent
              : Color.lerp(accent, colors.background, .6),
        ),
      ),
      tabBar: MinimalStyle(foregroundColor: onChosen),
      navigationBar: here,
      navigationRail: here,
      navigationDrawer: here,
    ),
  );
}

/// The dark bar across the top of the window, in light mode too: the app's
/// name, the search and the account stand in it. On a phone it is the page's own
/// bar.
MinimalThemeData dataCentreBar(MinimalThemeData palette) {
  final night = dataCentreColors(Brightness.dark);
  const ground = Color(0xFF0F141A);
  final dark = palette.brightness == Brightness.dark;
  return dataCentreStyle(
    night.copyWith(
      colors: night.colors.copyWith(
        background: dark ? ground : const Color(0xFF161D26),
        card: dark ? ground : const Color(0xFF161D26),
        primary: dark ? palette.colors.primary : null,
        primaryText: dark ? palette.colors.primaryText : null,
      ),
    ),
  );
}

/// Data centre's palettes: the colour of what can be pressed.
const dataCentrePalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'data_centre',
    name: 'Blue',
    neutral: Color(0xFF656871),
    light: MinimalPresetPage(
      primary: Color(0xFF006CE0),
      ink: Color(0xFF0F141A),
      quiet: Color(0xFF565962),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFEBEBF0),
      sunken: Color(0xFFF6F6F9),
      border: Color(0xFFC6C6CD),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFC40000),
      successText: Color(0xFF00752B),
      warning: Color(0xFF8A5300),
      primaryText: Color(0xFF0064D0),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF42B4FF),
      ink: Color(0xFFEBEBF0),
      quiet: Color(0xFFB4B4BB),
      page: Color(0xFF161D26),
      card: Color(0xFF161D26),
      muted: Color(0xFF2B3442),
      sunken: Color(0xFF1B232D),
      border: Color(0xFF424650),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFFF7A7A),
    ),
  ),
  MinimalPresetPalette(
    id: 'data_centre_violet',
    name: 'Violet',
    neutral: Color(0xFF656871),
    light: MinimalPresetPage(
      primary: Color(0xFF7300E5),
      ink: Color(0xFF0F141A),
      quiet: Color(0xFF565962),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFEBEBF0),
      sunken: Color(0xFFF6F6F9),
      border: Color(0xFFC6C6CD),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFC40000),
      successText: Color(0xFF00752B),
      warning: Color(0xFF8A5300),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFBF80FF),
      ink: Color(0xFFEBEBF0),
      quiet: Color(0xFFB4B4BB),
      page: Color(0xFF161D26),
      card: Color(0xFF161D26),
      muted: Color(0xFF2B3442),
      sunken: Color(0xFF1B232D),
      border: Color(0xFF424650),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFFF7A7A),
    ),
  ),
  MinimalPresetPalette(
    id: 'data_centre_green',
    name: 'Green',
    neutral: Color(0xFF656871),
    light: MinimalPresetPage(
      primary: Color(0xFF00802F),
      ink: Color(0xFF0F141A),
      quiet: Color(0xFF565962),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFEBEBF0),
      sunken: Color(0xFFF6F6F9),
      border: Color(0xFFC6C6CD),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFC40000),
      successText: Color(0xFF00752B),
      warning: Color(0xFF8A5300),
      primaryText: Color(0xFF007A2C),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF2BB534),
      ink: Color(0xFFEBEBF0),
      quiet: Color(0xFFB4B4BB),
      page: Color(0xFF161D26),
      card: Color(0xFF161D26),
      muted: Color(0xFF2B3442),
      sunken: Color(0xFF1B232D),
      border: Color(0xFF424650),
      borderStrong: Color(0xFF8C8C94),
      danger: Color(0xFFFF7A7A),
    ),
  ),
];
```
