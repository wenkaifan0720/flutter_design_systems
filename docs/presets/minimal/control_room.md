# Control room, a preset of Minimal

For screens that people watch all day: a dark side, white panels with small corners on grey, and a lot on each page.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Based on: [Blueprint](https://blueprintjs.com), Apache-2.0
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Corner radius: 8 px → 4 px
- Control size: standard → compact

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, `App` and `Home`, and give your `MinimalApp` the themes as they do.

```dart
// Control room, a preset of Minimal based on Blueprint (Apache-2.0).
// Add the package first: flutter pub add minimal_ui
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData colorsFor(Brightness brightness) =>
    controlRoomColors(brightness);

MinimalThemeData themeFor(Brightness brightness) =>
    controlRoomStyle(colorsFor(brightness));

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
      data: controlRoomSide(colorsFor(page.brightness)),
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

/// Control room's colours: white panels on grey, and blue.
MinimalThemeData controlRoomColors(Brightness brightness) =>
    controlRoomPalettes.first.theme(brightness);

/// Control room, after Blueprint: panels with small corners close together on
/// a grey page, controls 30 high and semibold words on them, a deep shadow
/// under what floats and none under anything else. [controlRoomSide] is its
/// dark side.
MinimalThemeData controlRoomStyle(MinimalThemeData palette) {
  final colors = palette.colors;
  final text = palette.text;
  final dark = palette.brightness == Brightness.dark;
  TextStyle head(TextStyle s, double size, double line) => s.copyWith(
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: line / size,
    letterSpacing: 0,
  );
  final line = WidgetStatePropertyAll(BorderSide(color: colors.borderStrong));
  final edge = WidgetStatePropertyAll(BorderSide(color: colors.border));
  const low = WidgetStatePropertyAll(Size.fromHeight(30));
  const button = MinimalStyle(
    fixedSize: low,
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
  );
  // At least this tall: a text area grows past it.
  final field = MinimalStyle(
    side: line,
    minimumSize: const WidgetStatePropertyAll(Size(0, 30)),
    backgroundColor: WidgetStatePropertyAll(dark ? colors.sunken : colors.card),
  );
  final panel = MinimalStyle(
    side: edge,
    backgroundColor: WidgetStatePropertyAll(colors.card),
  );
  final plate = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? colors.primary : null,
  );
  final onPlate = WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? colors.primaryForeground : null,
  );
  // One close shadow and one wide: what floats stands well above the panels.
  final deep = [
    BoxShadow(
      color: Color(dark ? 0x66000000 : 0x1A111418),
      offset: const Offset(0, 2),
      blurRadius: 4,
    ),
    BoxShadow(
      color: Color(dark ? 0x99000000 : 0x40111418),
      offset: const Offset(0, 12),
      blurRadius: 32,
    ),
  ];
  // On a dark track the accent's lighter shade is the one that shows.
  final mark = WidgetStatePropertyAll(
    dark ? colors.primaryText : colors.primary,
  );
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 4).scheme,
    elevation: MinimalElevation(md: deep, lg: deep),
    cardTreatment: MinimalCardTreatment.raised,
    density: MinimalDensity.compact,
    text: text.copyWith(
      hero: head(text.hero, 40, 44),
      display: head(text.display, 26, 32),
      h1: head(text.h1, 22, 28),
      h2: head(text.h2, 18, 24),
      h3: head(text.h3, 14, 20),
      control: text.control.copyWith(fontWeight: FontWeight.w600),
      label: head(text.label, 13, 18).copyWith(color: colors.foreground),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(
        side: line,
        backgroundColor: WidgetStatePropertyAll(
          dark ? colors.muted : colors.card,
        ),
      ),
      ghostButton: button,
      destructiveButton: button,
      card: panel,
      dialog: panel,
      menu: panel,
      textField: field,
      searchField: field,
      select: field,
      datePicker: field,
      composer: field,
      segmentedButton: MinimalStyle(
        fixedSize: low,
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide.none
              : BorderSide(color: colors.borderStrong),
        ),
        backgroundColor: plate,
        foregroundColor: onPlate,
      ),
      slider: MinimalStyle(backgroundColor: mark),
      progress: MinimalStyle(foregroundColor: mark),
      barChart: MinimalStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primary
              : colors.borderStrong,
        ),
      ),
    ),
  );
}

/// The dark side of a control room, in light mode too: Control room over slate,
/// the current place on a plate of the palette's colour, in a phone's bar in a
/// light shade of it.
MinimalThemeData controlRoomSide(MinimalThemeData palette) {
  final colors = palette.colors;
  final night = controlRoomColors(Brightness.dark);
  final dark = palette.brightness == Brightness.dark;
  final ground = Color(dark ? 0xFF0A0C0F : 0xFF252A31);
  final lit = dark
      ? colors.primaryText
      : Color.lerp(colors.primary, const Color(0xFFFFFFFF), .55)!;
  final theme = controlRoomStyle(
    night.copyWith(
      colors: night.colors.copyWith(
        background: ground,
        card: ground,
        primary: colors.primary,
        primaryForeground: colors.primaryForeground,
        primaryText: lit,
      ),
    ),
  );
  final here = MinimalStyle(
    side: const WidgetStatePropertyAll(BorderSide.none),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? colors.primary : null,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.primaryForeground
          : null,
    ),
  );
  return theme.copyWith(
    components: theme.components.copyWith(
      navigationDrawer: here,
      navigationRail: here,
      navigationBar: MinimalStyle(
        side: const WidgetStatePropertyAll(BorderSide.none),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? lit : null,
        ),
      ),
    ),
  );
}

/// Control room's palettes: the colour of what is lit.
const controlRoomPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'control_room',
    name: 'Blue',
    neutral: Color(0xFF5F6B7C),
    light: MinimalPresetPage(
      primary: Color(0xFF2D72D2),
      primaryText: Color(0xFF215DB0),
      ink: Color(0xFF1C2127),
      quiet: Color(0xFF5B6575),
      page: Color(0xFFEDEFF2),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE5E8EB),
      sunken: Color(0xFFF6F7F9),
      border: Color(0xFFD3D8DE),
      borderStrong: Color(0xFFABB3BF),
      danger: Color(0xFFAC2F33),
      successText: Color(0xFF0F6B43),
      warning: Color(0xFF85500A),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF2D72D2),
      primaryText: Color(0xFF8ABBFF),
      ink: Color(0xFFF6F7F9),
      quiet: Color(0xFFABB3BF),
      page: Color(0xFF15181D),
      card: Color(0xFF252A31),
      muted: Color(0xFF383E47),
      sunken: Color(0xFF1C2127),
      border: Color(0xFF404854),
      borderStrong: Color(0xFF5F6B7C),
      danger: Color(0xFFFA999C),
    ),
  ),
  MinimalPresetPalette(
    id: 'control_room_teal',
    name: 'Teal',
    neutral: Color(0xFF5F6B7C),
    light: MinimalPresetPage(
      primary: Color(0xFF007067),
      ink: Color(0xFF1C2127),
      quiet: Color(0xFF5B6575),
      page: Color(0xFFEDEFF2),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE5E8EB),
      sunken: Color(0xFFF6F7F9),
      border: Color(0xFFD3D8DE),
      borderStrong: Color(0xFFABB3BF),
      danger: Color(0xFFAC2F33),
      successText: Color(0xFF0F6B43),
      warning: Color(0xFF85500A),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF00837A),
      primaryText: Color(0xFF7AE1D8),
      ink: Color(0xFFF6F7F9),
      quiet: Color(0xFFABB3BF),
      page: Color(0xFF15181D),
      card: Color(0xFF252A31),
      muted: Color(0xFF383E47),
      sunken: Color(0xFF1C2127),
      border: Color(0xFF404854),
      borderStrong: Color(0xFF5F6B7C),
      danger: Color(0xFFFA999C),
    ),
  ),
  MinimalPresetPalette(
    id: 'control_room_indigo',
    name: 'Indigo',
    neutral: Color(0xFF5F6B7C),
    light: MinimalPresetPage(
      primary: Color(0xFF634DBF),
      primaryText: Color(0xFF5642A6),
      ink: Color(0xFF1C2127),
      quiet: Color(0xFF5B6575),
      page: Color(0xFFEDEFF2),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFE5E8EB),
      sunken: Color(0xFFF6F7F9),
      border: Color(0xFFD3D8DE),
      borderStrong: Color(0xFFABB3BF),
      danger: Color(0xFFAC2F33),
      successText: Color(0xFF0F6B43),
      warning: Color(0xFF85500A),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF7961DB),
      primaryText: Color(0xFFBDADFF),
      ink: Color(0xFFF6F7F9),
      quiet: Color(0xFFABB3BF),
      page: Color(0xFF15181D),
      card: Color(0xFF252A31),
      muted: Color(0xFF383E47),
      sunken: Color(0xFF1C2127),
      border: Color(0xFF404854),
      borderStrong: Color(0xFF5F6B7C),
      danger: Color(0xFFFA999C),
    ),
  ),
];
```
