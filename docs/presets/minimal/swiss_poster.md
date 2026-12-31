# Swiss poster, a preset of Minimal

Like a concert poster: very large, heavy letters, the navigation at the side on solid red, and thick lines in place of boxes.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Corner radius: 8 px → 0 px
- Shadows: On → Off
- Heading typeface: Geist → Inter Tight
- Icon line width: 1.75 px → 2 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, `App` and `Home`, and give your `MinimalApp` the themes as they do.

```dart
// Swiss poster, a preset of Minimal.
// Add the package first: flutter pub add minimal_ui
// It sets everything in Inter Tight: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/InterTight.ttf
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData colorsFor(Brightness brightness) =>
    swissPosterColors(brightness);

MinimalThemeData themeFor(Brightness brightness, double width) =>
    swissPosterStyle(colorsFor(brightness), width: width);

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return MinimalApp(
      light: themeFor(Brightness.light, width),
      dark: themeFor(Brightness.dark, width),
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
      data: swissPosterSide(colorsFor(page.brightness)),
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

/// The rule over what a Swiss poster holds together. Flutter's own
/// [LinearBorder] draws its top line from the left of the canvas, not of the
/// box, so this one moves the canvas to the box first.
class PosterRule extends LinearBorder {
  /// A rule of [side] along the top.
  const PosterRule({super.side}) : super(top: const LinearBorderEdge());

  @override
  PosterRule copyWith({
    BorderSide? side,
    LinearBorderEdge? start,
    LinearBorderEdge? end,
    LinearBorderEdge? top,
    LinearBorderEdge? bottom,
  }) => PosterRule(side: side ?? this.side);

  @override
  PosterRule scale(double t) => PosterRule(side: side.scale(t));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is PosterRule
      ? PosterRule(side: BorderSide.lerp(a.side, side, t))
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is PosterRule
      ? PosterRule(side: BorderSide.lerp(side, b.side, t))
      : super.lerpTo(b, t);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas
      ..save()
      ..translate(rect.left, 0);
    super.paint(
      canvas,
      rect.shift(Offset(-rect.left, 0)),
      textDirection: textDirection,
    );
    canvas.restore();
  }
}

/// Swiss poster's colours: black on white, and one red.
MinimalThemeData swissPosterColors(Brightness brightness) =>
    swissPosterPalettes.first.theme(brightness);

/// Swiss poster, after the concert posters of Zürich in the 1950s: headings
/// in one heavy grotesque, four times the text and set tight, a thick rule
/// over each part instead of a box round it, square corners, no shadow.
///
/// A poster's title is as wide as the poster, so its size follows the
/// [width] of the window: on a phone "Good morning," fills the line. Give
/// `MediaQuery.sizeOf(context).width`.
MinimalThemeData swissPosterStyle(
  MinimalThemeData palette, {
  double width = 402,
}) {
  // What a phone's page leaves between its edges, times what a line of a
  // dozen letters needs; a computer's title stops growing at 80.
  final title = ((width - 36) * .148).clamp(40.0, 80.0);
  final colors = palette.colors;
  final text = palette.text;
  final ink = colors.foreground;
  TextStyle face(TextStyle s) => s.copyWith(
    fontFamily: 'Inter Tight',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    letterSpacing: 0,
    wordSpacing: 0,
  );
  TextStyle head(TextStyle s, double size, double line) => face(s).copyWith(
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: line / size,
    letterSpacing: size * -.03,
  );
  final rule = WidgetStatePropertyAll(BorderSide(color: ink, width: 3));
  final line = WidgetStatePropertyAll(BorderSide(color: ink, width: 2));
  const tall = WidgetStatePropertyAll(Size.fromHeight(40));
  const button = MinimalStyle(
    fixedSize: tall,
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
  );
  // At least this tall: a text area grows past it.
  final field = MinimalStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
    side: line,
  );
  final panel = MinimalStyle(side: line);
  // What is chosen is printed in the ink, its words in the paper's colour.
  final chosen = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? ink : null,
  );
  final onChosen = WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? colors.background : null,
  );
  final delete = WidgetStatePropertyAll(colors.destructiveText);
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 0).scheme,
    elevation: MinimalElevation.none,
    iconStroke: 2,
    text: text.copyWith(
      hero: head(text.hero, title * 1.2, title * 1.16),
      display: head(text.display, title, title),
      h1: head(text.h1, 40, 42),
      h2: head(text.h2, 26, 28),
      h3: head(text.h3, 20, 24),
      bodyLarge: face(text.bodyLarge),
      body: face(text.body),
      bodySmall: face(text.bodySmall),
      caption: face(text.caption),
      mono: face(text.mono),
      figure: face(text.figure),
      control: face(text.control).copyWith(fontWeight: FontWeight.w700),
      label: face(text.label).copyWith(color: ink, fontWeight: FontWeight.w700),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(side: line),
      ghostButton: button,
      destructiveButton: button.copyWith(
        side: WidgetStatePropertyAll(
          BorderSide(color: colors.destructiveText, width: 2),
        ),
        backgroundColor: WidgetStatePropertyAll(colors.background),
        foregroundColor: delete,
        iconColor: delete,
      ),
      card: MinimalStyle(
        shape: const WidgetStatePropertyAll(PosterRule()),
        side: rule,
        backgroundColor: WidgetStatePropertyAll(colors.background),
      ),
      sectionHeader: MinimalStyle(
        side: rule,
        padding: const WidgetStatePropertyAll(
          EdgeInsets.only(top: 8, bottom: 12),
        ),
      ),
      textField: field,
      searchField: field,
      select: field,
      composer: panel,
      segmentedButton: MinimalStyle(
        fixedSize: tall,
        side: line,
        backgroundColor: chosen,
        foregroundColor: onChosen,
      ),
      chip: MinimalStyle(backgroundColor: chosen, foregroundColor: onChosen),
      filter: MinimalStyle(backgroundColor: chosen, foregroundColor: onChosen),
      checkbox: MinimalStyle(side: line),
      radio: MinimalStyle(side: line),
      datePicker: MinimalStyle(side: line),
      avatar: const MinimalStyle(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.none)),
      ),
      board: MinimalStyle(
        shape: const WidgetStatePropertyAll(PosterRule()),
        side: line,
      ),
      // The bar read out is the one in colour.
      barChart: MinimalStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.primary : null,
        ),
      ),
      dialog: panel,
      menu: panel,
      bottomSheet: panel,
      sheet: panel,
      snackBar: panel,
    ),
  );
}

/// The field of colour beside the page, as on a poster: Swiss poster in the
/// palette's one ink, the current place cut out of it as paper.
MinimalThemeData swissPosterSide(MinimalThemeData palette) {
  final colors = palette.colors;
  final field = colors.primary, words = colors.primaryForeground;
  // Under the pointer the field turns a shade away from its words; black can
  // only grow lighter.
  final away = words.computeLuminance() > .5 && field.computeLuminance() > .01
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  final pressed = Color.lerp(field, away, .16)!;
  final theme = swissPosterStyle(
    palette.copyWith(
      colors: colors.copyWith(
        background: field,
        card: field,
        muted: pressed,
        sunken: pressed,
        foreground: words,
        mutedForeground: words,
        textTertiary: words,
        primary: words,
        primaryForeground: field,
        primaryText: words,
        destructiveText: words,
        warning: words,
        warningText: words,
        input: words,
        border: words,
        borderStrong: words,
        ring: words,
      ),
    ),
  );
  final here = MinimalStyle(
    side: const WidgetStatePropertyAll(BorderSide.none),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ? colors.background : null,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ? colors.foreground : null,
    ),
    overlayColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed)
          ? away.withValues(alpha: .24)
          : states.contains(WidgetState.hovered)
          ? away.withValues(alpha: .16)
          : null,
    ),
  );
  return theme.copyWith(
    components: theme.components.copyWith(
      navigationDrawer: here,
      navigationRail: here,
      navigationBar: here,
    ),
  );
}

/// Swiss poster's palettes: one ink beside the black.
const swissPosterPalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'swiss_poster',
    name: 'Red',
    neutral: Color(0xFF707070),
    light: MinimalPresetPage(
      primary: Color(0xFFEB0000),
      primaryText: Color(0xFFD10000),
      ink: Color(0xFF0B0B0B),
      quiet: Color(0xFF5A5A5A),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF2F2F2),
      sunken: Color(0xFFF6F6F6),
      border: Color(0xFFD2D2D2),
      borderStrong: Color(0xFF0B0B0B),
      danger: Color(0xFFC60018),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFEB0000),
      primaryText: Color(0xFFFF5A4F),
      ink: Color(0xFFFFFFFF),
      quiet: Color(0xFFABABAB),
      page: Color(0xFF0D0C0F),
      card: Color(0xFF0D0C0F),
      muted: Color(0xFF29282C),
      sunken: Color(0xFF1C1B1F),
      border: Color(0xFF3D3C41),
      borderStrong: Color(0xFFFFFFFF),
      danger: Color(0xFFFF6A60),
    ),
  ),
  MinimalPresetPalette(
    id: 'swiss_poster_orange',
    name: 'Orange',
    neutral: Color(0xFF8A6A2A),
    light: MinimalPresetPage(
      primary: Color(0xFF0B0B0B),
      ink: Color(0xFF0B0B0B),
      quiet: Color(0xFF4A3505),
      page: Color(0xFFF7A823),
      card: Color(0xFFF7A823),
      muted: Color(0xFFFFC55C),
      sunken: Color(0xFFFFB944),
      border: Color(0xFFC57F08),
      borderStrong: Color(0xFF0B0B0B),
      danger: Color(0xFF8E0A0A),
      successText: Color(0xFF0C4A22),
      warning: Color(0xFF5C2E00),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFF7A823),
      ink: Color(0xFFFFFFFF),
      quiet: Color(0xFFB4ACA0),
      page: Color(0xFF0D0C0F),
      card: Color(0xFF0D0C0F),
      muted: Color(0xFF2B2926),
      sunken: Color(0xFF1E1C1A),
      border: Color(0xFF423E38),
      borderStrong: Color(0xFFFFFFFF),
      danger: Color(0xFFFF6A60),
    ),
  ),
  MinimalPresetPalette(
    id: 'swiss_poster_blue',
    name: 'Blue',
    neutral: Color(0xFF707070),
    light: MinimalPresetPage(
      primary: Color(0xFF0038B8),
      ink: Color(0xFF0B0B0B),
      quiet: Color(0xFF5A5A5A),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF2F2F2),
      sunken: Color(0xFFF6F6F6),
      border: Color(0xFFD2D2D2),
      borderStrong: Color(0xFF0B0B0B),
      danger: Color(0xFFC60018),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFF3567F2),
      primaryText: Color(0xFF86A5FF),
      ink: Color(0xFFFFFFFF),
      quiet: Color(0xFFABABAB),
      page: Color(0xFF0D0C0F),
      card: Color(0xFF0D0C0F),
      muted: Color(0xFF29282C),
      sunken: Color(0xFF1C1B1F),
      border: Color(0xFF3D3C41),
      borderStrong: Color(0xFFFFFFFF),
      danger: Color(0xFFFF6A60),
    ),
  ),
];
```
