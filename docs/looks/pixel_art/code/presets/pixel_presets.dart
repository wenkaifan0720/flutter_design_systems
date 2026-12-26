// Ways to make Pixel an app's own, written with the look's public API only
// (README, "Settings"). Each preset is a style and its own colours: the style
// sets everything but the colours (the size of a pixel, how far the parts
// stand out) on whatever colours it is given, so it can be worn in any
// palette. Copy the one nearest your app and change what you like; none is
// part of the package's API.
import 'package:pixel_art_ui/pixel_art_ui.dart';

/// A preset: a [style] and its own [colors].
class PixelPreset {
  /// A preset called [name].
  const PixelPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.colors,
  });

  /// A short id (`handheld`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// Everything but the colours, on the colours given.
  final PixelThemeData Function(PixelColors colors) style;

  /// Its own colours in light and in dark mode.
  final PixelColors Function(Brightness brightness) colors;

  /// The preset whole: its [style] in its own [colors].
  PixelThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the presets.
const pixelPresets = <PixelPreset>[
  PixelPreset(
    id: 'pixel',
    name: 'Pixel',
    description:
        'The look as it ships: keys on their bands, bevels lit from the top '
        'start, dithered light in windows.',
    style: pixelStyle,
    colors: pixelColors,
  ),
  PixelPreset(
    id: 'quiet',
    name: 'Quiet',
    description:
        'Keys keep their bands and bevels; windows are flat, with no light '
        'and no drop.',
    style: quietStyle,
    colors: pixelColors,
  ),
  PixelPreset(
    id: 'plain',
    name: 'Plain',
    description:
        'Flat faces and outlines on the pixel grid: no bands, bevels or '
        'light.',
    style: plainStyle,
    colors: pixelColors,
  ),
  PixelPreset(
    id: 'chunky',
    name: 'Chunky',
    description:
        'Pixels half as large again: lines, letters, icons and gaps all grow '
        'with them.',
    style: chunkyStyle,
    colors: pixelColors,
  ),
  PixelPreset(
    id: 'handheld',
    name: 'Handheld',
    description:
        "The four greens of a handheld console's screen, on flat windows.",
    style: handheldStyle,
    colors: handheldColors,
  ),
];

/// The look's own style.
PixelThemeData pixelStyle(PixelColors colors) => PixelThemeData(colors: colors);

/// The look's own colours.
PixelColors pixelColors(Brightness brightness) => brightness == Brightness.dark
    ? PixelThemeData.dark().colors
    : PixelThemeData.light().colors;

/// Quiet: keys keep their bands and bevels; windows are flat.
PixelThemeData quietStyle(PixelColors colors) =>
    PixelThemeData(colors: colors, effects: PixelEffects.quiet);

/// Plain: flat faces and outlines alone.
PixelThemeData plainStyle(PixelColors colors) =>
    PixelThemeData(colors: colors, effects: PixelEffects.plain);

/// Chunky: a pixel of 3 in place of 2, and the whole look on that grid.
PixelThemeData chunkyStyle(PixelColors colors) =>
    PixelThemeData(colors: colors, pixelSize: 3);

/// Handheld: keys on their bands and flat windows. What makes it a handheld
/// console is its colours, [handheldColors].
PixelThemeData handheldStyle(PixelColors colors) =>
    PixelThemeData(colors: colors, effects: PixelEffects.quiet);

/// Handheld's four greens, in every step of every ramp. Where a part is lit
/// or pressed it takes the next of them.
PixelColors handheldColors(Brightness brightness) {
  const palest = Color(0xFFC8D67A), pale = Color(0xFF9BBC0F);
  const deep = Color(0xFF1F4D1F), deepest = Color(0xFF0F380F);
  final light = brightness == Brightness.light;
  final edge = light ? deepest : pale;
  PixelRamp ramp(Color face, Color lit, Color shade, Color band, Color words) =>
      PixelRamp(
        light: lit,
        face: face,
        shade: shade,
        band: band,
        edge: edge,
        onFace: words,
      );
  final strong = light
      ? ramp(deep, deepest, deepest, deepest, palest)
      : ramp(pale, palest, pale, deep, deepest);
  return PixelColors.from(
    brightness: brightness,
    background: light ? pale : deepest,
    surface: light ? palest : deep,
    edge: edge,
    text: light ? deepest : palest,
    textMuted: light ? deep : pale,
    fill: light ? deepest : pale,
    onFill: light ? palest : deepest,
    focus: light ? deepest : palest,
    danger: light ? deepest : palest,
    success: light ? deep : pale,
    warning: light ? deep : pale,
    info: light ? deep : pale,
  ).copyWith(
    shadow: light ? deep : deepest,
    selection: light ? pale : deep,
    surface: light
        ? ramp(palest, pale, pale, pale, deepest)
        : ramp(deep, deepest, deepest, deepest, palest),
    well: light
        ? ramp(palest, palest, pale, pale, deepest)
        : ramp(deepest, deepest, deepest, deepest, palest),
    key: light
        ? ramp(palest, pale, pale, pale, deepest)
        : ramp(deep, deepest, deepest, deepest, palest),
    fill: strong,
    success: strong,
    warning: strong,
    info: strong,
    danger: light
        ? ramp(deepest, deep, deepest, deepest, palest)
        : ramp(palest, pale, pale, deep, deepest),
  );
}
