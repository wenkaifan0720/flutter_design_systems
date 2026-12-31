# Magazine, a preset of Minimal

Like a printed page: large headings in Bodoni Moda, square corners, a lot of space, and fields that are only a line.

- Design system: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md)
- Based on: [shadcn/ui’s Sera](https://ui.shadcn.com), MIT
- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`

## What it changes

- Corner radius: 8 px → 0 px
- Shadows: On → Off
- Heading typeface: Geist → Bodoni Moda
- Control size: Standard → Roomy
- Icon line width: 1.75 px → 1.5 px

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `MinimalApp` the settings that `main` gives it.

```dart
// Magazine, a preset of Minimal based on shadcn/ui’s Sera (MIT).
// Add the package first: flutter pub add minimal_ui
// It sets its headings in Bodoni Moda: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/BodoniModa.ttf
import 'package:minimal_ui/minimal_ui.dart';

MinimalThemeData themeFor(Brightness brightness) =>
    magazineStyle(magazineColors(brightness));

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

/// The line under Magazine's fields. Flutter's own [LinearBorder] draws its
/// bottom line from the left of the canvas, not of the box, so this one moves
/// the canvas to the box first.
class MagazineLine extends LinearBorder {
  /// A line of [side] along the bottom.
  const MagazineLine({super.side}) : super(bottom: const LinearBorderEdge());

  @override
  MagazineLine copyWith({
    BorderSide? side,
    LinearBorderEdge? start,
    LinearBorderEdge? end,
    LinearBorderEdge? top,
    LinearBorderEdge? bottom,
  }) => MagazineLine(side: side ?? this.side);

  @override
  MagazineLine scale(double t) => MagazineLine(side: side.scale(t));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is MagazineLine
      ? MagazineLine(side: BorderSide.lerp(a.side, side, t))
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is MagazineLine
      ? MagazineLine(side: BorderSide.lerp(side, b.side, t))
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

/// Magazine's colours: ink on a white page.
MinimalThemeData magazineColors(Brightness brightness) =>
    magazinePalettes.first.theme(brightness);

/// Magazine, a printed page: large headings in Bodoni Moda, square corners,
/// wide air, tracked labels, and a field that is a line to write on.
MinimalThemeData magazineStyle(MinimalThemeData palette) {
  final text = palette.text;
  final ink = palette.colors.foreground;
  TextStyle head(TextStyle s, double size, double line) => s.copyWith(
    fontFamily: 'Bodoni Moda',
    fontFamilyFallback: [?s.fontFamily, ...?s.fontFamilyFallback],
    fontWeight: FontWeight.w500,
    fontSize: size,
    height: line / size,
    letterSpacing: 0,
  );
  const tall = WidgetStatePropertyAll(Size.fromHeight(40));
  const button = MinimalStyle(
    fixedSize: tall,
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
  );
  const line = MinimalStyle(
    shape: WidgetStatePropertyAll(MagazineLine()),
    backgroundColor: WidgetStatePropertyAll(Color(0x00000000)),
    // At least this tall: a text area grows past it.
    minimumSize: WidgetStatePropertyAll(Size(0, 40)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
  );
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 0).scheme,
    elevation: MinimalElevation.none,
    density: const MinimalDensity(vertical: 1),
    iconStroke: 1.5,
    text: text.copyWith(
      hero: head(text.hero, 44, 48),
      display: head(text.display, 40, 44),
      h1: head(text.h1, 30, 36),
      h2: head(text.h2, 22, 28),
      h3: head(text.h3, 20, 24),
      control: text.control.copyWith(letterSpacing: .6),
      label: text.label.copyWith(letterSpacing: 1.6),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button.copyWith(
        side: WidgetStatePropertyAll(BorderSide(color: ink)),
      ),
      ghostButton: const MinimalStyle(fixedSize: tall),
      destructiveButton: button,
      textField: line,
      searchField: line,
      segmentedButton: const MinimalStyle(fixedSize: tall),
      appBar: MinimalStyle(
        textStyle: WidgetStatePropertyAll(head(text.h2, 22, 28)),
      ),
    ),
  );
}

/// Magazine's palettes: black ink, or one spot colour beside it.
const magazinePalettes = <MinimalPresetPalette>[
  MinimalPresetPalette(
    id: 'magazine',
    name: 'Ink',
    neutral: Color(0xFF7B766E),
    light: MinimalPresetPage(
      primary: Color(0xFF141312),
      ink: Color(0xFF141312),
      quiet: Color(0xFF68635B),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF4F2EE),
      sunken: Color(0xFFF1EEE9),
      border: Color(0xFFCFCAC2),
      borderStrong: Color(0xFF8E877C),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFF6F4F0),
      ink: Color(0xFFF6F4F0),
      quiet: Color(0xFFA8A299),
      page: Color(0xFF100F0E),
      card: Color(0xFF100F0E),
      muted: Color(0xFF1E1C1A),
      sunken: Color(0xFF1E1C1A),
      border: Color(0xFF3A3733),
      borderStrong: Color(0xFF8A847B),
    ),
  ),
  MinimalPresetPalette(
    id: 'magazine_oxblood',
    name: 'Oxblood',
    neutral: Color(0xFF7B766E),
    light: MinimalPresetPage(
      primary: Color(0xFF7A1E2B),
      ink: Color(0xFF141312),
      quiet: Color(0xFF68635B),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF4F2EE),
      sunken: Color(0xFFF1EEE9),
      border: Color(0xFFCFCAC2),
      borderStrong: Color(0xFF8E877C),
      danger: Color(0xFFCC3D14),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFE8939F),
      ink: Color(0xFFF6F4F0),
      quiet: Color(0xFFA8A299),
      page: Color(0xFF100F0E),
      card: Color(0xFF100F0E),
      muted: Color(0xFF1E1C1A),
      sunken: Color(0xFF1E1C1A),
      border: Color(0xFF3A3733),
      borderStrong: Color(0xFF8A847B),
      danger: Color(0xFFE8694A),
    ),
  ),
  MinimalPresetPalette(
    id: 'magazine_navy',
    name: 'Navy',
    neutral: Color(0xFF7B766E),
    light: MinimalPresetPage(
      primary: Color(0xFF1F3470),
      ink: Color(0xFF141312),
      quiet: Color(0xFF68635B),
      page: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      muted: Color(0xFFF4F2EE),
      sunken: Color(0xFFF1EEE9),
      border: Color(0xFFCFCAC2),
      borderStrong: Color(0xFF8E877C),
    ),
    dark: MinimalPresetPage(
      primary: Color(0xFFA3B6F0),
      ink: Color(0xFFF6F4F0),
      quiet: Color(0xFFA8A299),
      page: Color(0xFF100F0E),
      card: Color(0xFF100F0E),
      muted: Color(0xFF1E1C1A),
      sunken: Color(0xFF1E1C1A),
      border: Color(0xFF3A3733),
      borderStrong: Color(0xFF8A847B),
    ),
  ),
];
```
