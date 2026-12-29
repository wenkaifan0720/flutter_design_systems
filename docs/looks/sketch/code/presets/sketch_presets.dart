// Six ways to make Sketch an app's own, written with the look's public API
// only (README "Make it yours"). Each preset is a style and a palette: its
// style sets everything but the colours (the paper, the pen, the hatching,
// how the hand wobbles and bows, the corners, a raised part's shadow, the
// hands and the parts' sizes) on whatever colours it is given, and its
// palette gives its own colours in light and dark mode, so a style can be worn
// in any palette. Each keeps Sketch's laws: a hand-drawn line round a
// regular, symmetric shape, paper and ink surfaces, handwritten labels apart
// from the words to read, focus inside the part and the 40 dp touch floor.
// Copy the one nearest your brand and change what you like; none is part of
// the package's API.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A preset: a [style] and its own [palette].
class SketchPreset {
  /// A preset called [name].
  const SketchPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.palette,
    this.palettes = const [],
  });

  /// A short id (`print_hand`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// Everything but the colours, on the colours given: paper, pen, hatching,
  /// the hand, corners, shadow, hands and sizes.
  final SketchThemeData Function(SketchColors colors) style;

  /// Its own colours in light or dark mode.
  final SketchColors Function(Brightness brightness) palette;

  /// The palettes drawn for it, its own first; empty where any palette suits
  /// it.
  final List<SketchPresetPalette> palettes;

  /// The preset whole: its [style] in its [palette].
  SketchThemeData theme(Brightness brightness) => style(palette(brightness));
}

/// The look as it ships, then the six presets.
const sketchPresets = <SketchPreset>[
  SketchPreset(
    id: 'sketch',
    name: 'Sketch',
    description:
        'The look as it ships: a pencil on plain paper, dense hatching.',
    style: sketchStyle,
    palette: sketchPalette,
  ),
  SketchPreset(
    id: 'marker',
    name: 'Marker',
    description:
        'A felt marker on white: broad see-through lines, flat fills, round '
        'corners, big friendly parts.',
    style: markerStyle,
    palette: markerPalette,
  ),
  SketchPreset(
    id: 'draftsman',
    name: 'Draftsman',
    description:
        'A fine pen on squared paper: a steady hand, square corners met '
        'exactly, cross-hatching, compact parts.',
    style: draftsmanStyle,
    palette: draftsmanPalette,
  ),
  SketchPreset(
    id: 'print_hand',
    name: 'Print hand',
    description:
        'Neat printed letters in ballpoint on dotted paper: rounded corners, '
        'dotted fills, lines that bow a little.',
    style: printHandStyle,
    palette: printHandPalette,
  ),
  SketchPreset(
    id: 'notebook',
    name: 'Notebook',
    description:
        'A school notebook: ruled lines and a margin, ballpoint, steep '
        'hachures, cards that cast a hatched shadow.',
    style: notebookStyle,
    palette: notebookPalette,
  ),
  SketchPreset(
    id: 'blueprint',
    name: 'Blueprint',
    description:
        'A whiteprint in light mode, chalk on a blueprint in dark mode: a grid, '
        'long runs past the corners, dashed fills.',
    style: blueprintStyle,
    palette: blueprintPalette,
  ),
  SketchPreset(
    id: 'charcoal',
    name: 'Charcoal',
    description:
        'Charcoal on toned paper, white chalk on black paper in dark mode: '
        'soft broad lines and an open hatch.',
    style: charcoalStyle,
    palette: charcoalPalette,
  ),
  SketchPreset(
    id: 'screen_print',
    name: 'Screen print',
    description:
        'A poster pulled in three inks: cobalt lines and words, flat yellow '
        'keys and mint tags, and a solid shadow a little out of register.',
    style: screenPrintStyle,
    palette: screenPrintPalette,
    palettes: screenPrintPalettes,
  ),
];

/// A palette drawn for one preset.
class SketchPresetPalette {
  /// A palette called [name].
  const SketchPresetPalette({
    required this.id,
    required this.name,
    required this.colors,
  });

  /// A short id (`screen_print_red`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// Its colours in light or dark mode.
  final SketchColors Function(Brightness brightness) colors;
}

/// The theme colours of the palette [id] among every preset's own.
SketchColors sketchPresetPalette(String id, Brightness brightness) =>
    [for (final preset in sketchPresets) ...preset.palettes]
        .firstWhere((palette) => palette.id == id)
        .colors(brightness);

/// The look's own style.
SketchThemeData sketchStyle(SketchColors colors) =>
    SketchThemeData(colors: colors);

/// The look's own blue ink.
SketchColors sketchPalette(Brightness brightness) =>
    SketchThemeData.of(brightness).colors;

/// Marker: a felt marker on plain paper. A broad, see-through line in a
/// calmer hand, barely past its corners, the emphasis drawn close, flat
/// fills and round corners. Big friendly parts: 48 high keys, 52 high
/// fields, a 24 checkbox and a 56 by 32 switch.
SketchThemeData markerStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.marker,
  effects: const SketchEffects(
    wobble: 0.6,
    overshoot: 0.4,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch.flat,
  ),
  shapes: SketchShapes.scheme.copyWith(
    corners: const RawCornerScale(
      extraSmall: 4,
      small: 6,
      medium: 10,
      large: 14,
      extraLarge: 16,
    ),
  ),
  metrics: const SketchMetrics(
    buttonHeight: 48,
    smallButtonHeight: 40,
    fieldHeight: 52,
    tagHeight: 28,
    checkSide: 24,
    switchSize: Size(56, 32),
    switchThumb: 24,
    sliderThumb: 22,
    segmentedHeight: 44,
    chipHeight: 40,
  ),
);

/// Marker's black and red-orange inks on white.
SketchColors markerPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFFF8A5B) : const Color(0xFFC2410C),
  ).copyWith(
    paper: night ? const Color(0xFF18181A) : const Color(0xFFFFFFFF),
    surface: night ? const Color(0xFF1E1E21) : const Color(0xFFFFFFFF),
    pencil: night ? const Color(0xFFE6E3DC) : const Color(0xFF2B2B2B),
    text: night ? const Color(0xFFF4F2EE) : const Color(0xFF161616),
  );
}

/// Draftsman: a fine pen on squared paper. A steady hand whose lines meet
/// square corners exactly, the emphasis drawn close, cross-hatching a little
/// open. Compact parts: 36 high keys, 40 high fields, a 16 checkbox and a 40
/// by 22 switch.
SketchThemeData draftsmanStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.fineliner,
  paper: const SketchPaper.grid(gap: 16),
  effects: const SketchEffects(
    wobble: 0.35,
    overshoot: 0,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch(pattern: SketchHatchPattern.crossHatch, spacing: 1.3),
  ),
  metrics: const SketchMetrics(
    buttonHeight: 36,
    smallButtonHeight: 32,
    fieldHeight: 40,
    tagHeight: 22,
    checkSide: 16,
    switchSize: Size(40, 22),
    switchThumb: 16,
    sliderThumb: 14,
    segmentedHeight: 36,
    chipHeight: 32,
    tabHeight: 44,
  ),
);

/// Draftsman's graphite and drafting-blue inks on a pale film.
SketchColors draftsmanPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF7FB0F0) : const Color(0xFF1F5AA6),
  ).copyWith(
    paper: night ? const Color(0xFF15191D) : const Color(0xFFF4F6F3),
    surface: night ? const Color(0xFF1A1F24) : const Color(0xFFFAFBF9),
    hairline: night ? const Color(0xFF27313B) : const Color(0xFFDCE3E6),
    pencil: night ? const Color(0xFFA9B4BF) : const Color(0xFF3D4650),
  );
}

/// Print hand: neat printed letters. The labels in Shantell Sans's hand
/// (not Caveat's script), a ballpoint whose strokes ease off at their ends
/// on dotted paper, lines that bow a little, dotted fills and gently rounded
/// corners. Standard sizes: 44 high keys and fields, a 20 checkbox.
SketchThemeData printHandStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  textTheme: SketchTextTheme.from(
    colors,
    handTypeface: SketchTextTheme.shantellSans,
  ),
  pen: SketchPen.ballpoint,
  paper: const SketchPaper.dots(gap: 18),
  effects: const SketchEffects(
    wobble: 0.8,
    bowing: 0.6,
    hatch: SketchHatch(pattern: SketchHatchPattern.dots, spacing: 1.2),
  ),
  shapes: SketchShapes.scheme.copyWith(
    corners: const RawCornerScale(
      extraSmall: 3,
      small: 4,
      medium: 6,
      large: 8,
      extraLarge: 10,
    ),
  ),
  metrics: const SketchMetrics(
    fieldHeight: 44,
    switchSize: Size(48, 26),
    switchThumb: 18,
  ),
);

/// Print hand's ballpoint blue on warm paper.
SketchColors printHandPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF8FA6FF) : const Color(0xFF2340A8),
  ).copyWith(
    paper: night ? const Color(0xFF1B1C22) : const Color(0xFFFBF8F1),
    hairline: night ? const Color(0xFF3A3C48) : const Color(0xFFCFC9BC),
  );
}

/// Notebook: a school notebook. Ruled lines 28 apart and a margin line, a
/// ballpoint, lines that bow along their length, steep hachures, and cards,
/// dialogs, sheets, menus and toasts casting a hatched shadow. Slimmer
/// parts: 40 high keys, 44 high fields, an 18 checkbox and a 46 by 26
/// switch.
SketchThemeData notebookStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.ballpoint,
  paper: const SketchPaper.ruled(gap: 28, margin: 56),
  effects: const SketchEffects(bowing: 1, hatch: SketchHatch(angle: 60)),
  shadow: const SketchShadow(
    offset: Offset(4, 5),
    hatch: SketchHatch(spacing: 1.2),
  ),
  metrics: const SketchMetrics(
    buttonHeight: 40,
    smallButtonHeight: 32,
    fieldHeight: 44,
    checkSide: 18,
    switchSize: Size(46, 26),
    switchThumb: 18,
    segmentedHeight: 36,
    chipHeight: 32,
    tabHeight: 44,
  ),
);

/// Notebook's blue ink on cream, its rules a pale blue.
SketchColors notebookPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF8EA9F5) : const Color(0xFF2B59C3),
  ).copyWith(
    paper: night ? const Color(0xFF1A1C22) : const Color(0xFFFDFBF3),
    hairline: night ? const Color(0xFF2E3A52) : const Color(0xFFBFD3EA),
  );
}

/// Blueprint: chalk on a drawing office's sheet. A grid in the pencil's ink,
/// a chalk line in a steadier hand running long past square corners, as a
/// draughtsman's lines cross, and dashed fills. Larger choices: a 22
/// checkbox and a 52 by 28 switch.
SketchThemeData blueprintStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.chalk,
  paper: SketchPaper.grid(
    gap: 24,
    lineColor: colors.pencil.withValues(alpha: 0.2),
  ),
  effects: const SketchEffects(
    wobble: 0.5,
    overshoot: 1.6,
    hatch: SketchHatch(pattern: SketchHatchPattern.dashed),
  ),
  metrics: const SketchMetrics(
    checkSide: 22,
    switchSize: Size(52, 28),
    tagHeight: 26,
  ),
);

/// Blueprint's colours, part of what it is: white chalk on blueprint blue in
/// dark mode, blue lines on a whiteprint in light mode, a yellow pencil for the
/// accent in dark mode.
SketchColors blueprintPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFFFD45C) : const Color(0xFF1F5FBF),
    onAccent: night ? const Color(0xFF1A1A1A) : const Color(0xFFFFFFFF),
  ).copyWith(
    paper: night ? const Color(0xFF12386B) : const Color(0xFFEEF3FA),
    surface: night ? const Color(0xFF164280) : const Color(0xFFF6F9FD),
    raised: night ? const Color(0xFF1A4A8E) : const Color(0xFFFFFFFF),
    sunk: night ? const Color(0xFF10305C) : const Color(0xFFE6EDF7),
    hairline: night ? const Color(0xFF3D67A3) : const Color(0xFFC3D3EA),
    pencil: night ? const Color(0xFFE8F1FF) : const Color(0xFF2A5CA8),
    text: night ? const Color(0xFFF4F8FF) : const Color(0xFF0F2C5C),
    textMuted: night ? const Color(0xFFC2D3EE) : const Color(0xFF3B5A8C),
    disabledLine: night ? const Color(0xFF87A2CC) : const Color(0xFF7B93BB),
    disabledFill: night ? const Color(0xFF1C4278) : const Color(0xFFE1E8F2),
  );
}

/// Charcoal: a stick of charcoal in a loose hand. Soft broad lines a little
/// steadier than the pencil's, the emphasis drawn close, and an open hatch
/// that lets the paper through.
SketchThemeData charcoalStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.charcoal,
  effects: const SketchEffects(
    wobble: 0.8,
    overshoot: 0.6,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch.sparse,
  ),
);

/// Charcoal's black on toned paper with a red chalk for the accent; in dark
/// mode white chalk on black paper.
SketchColors charcoalPalette(Brightness brightness) {
  final own = sketchPalette(brightness);
  return brightness == Brightness.dark
      ? own.copyWith(
          paper: const Color(0xFF1B1A19),
          surface: const Color(0xFF242321),
          raised: const Color(0xFF302E2B),
          sunk: const Color(0xFF131211),
          pencil: const Color(0xFFE9E4DA),
          text: const Color(0xFFF4F0E8),
          textMuted: const Color(0xFFBDB5A8),
          accent: const Color(0xFFE8A07C),
          onAccent: const Color(0xFF231108),
        )
      : own.copyWith(
          paper: const Color(0xFFD9CDB8),
          surface: const Color(0xFFE4DAC8),
          raised: const Color(0xFFEFE8DA),
          sunk: const Color(0xFFCDC0A9),
          pencil: const Color(0xFF2A2622),
          text: const Color(0xFF1E1A17),
          textMuted: const Color(0xFF4F463C),
          accent: const Color(0xFF7A2E1D),
          onAccent: const Color(0xFFFBF4E8),
        );
}

/// Screen print: a poster pulled in a few inks. A broad, even line in the ink
/// of the words, flat fills, keys in a second ink, round corners, and a
/// raised part's shadow solid and a little out of register.
SketchThemeData screenPrintStyle(SketchColors colors) {
  // The second ink, and the words on it.
  const yellow = Color(0xFFF6C445);
  final words = colors.brightness == Brightness.dark
      ? colors.onAccent
      : colors.text;
  return SketchThemeData(
    colors: colors,
    textTheme: SketchTextTheme.from(
      colors,
      handTypeface: SketchTextTheme.shantellSans,
    ),
    pen: const SketchPen(weight: 1.8),
    effects: const SketchEffects(
      wobble: 0.5,
      overshoot: 0,
      secondPass: SketchSecondPass.off,
      hatch: SketchHatch.flat,
    ),
    shapes: SketchShapes.scheme.copyWith(
      corners: const RawCornerScale(
        extraSmall: 5,
        small: 10,
        medium: 14,
        large: 18,
        extraLarge: 22,
      ),
    ),
    shadow: SketchShadow(
      offset: const Offset(3, 5),
      color: Color.alphaBlend(
        colors.pencil.withValues(alpha: 0.24),
        colors.paper,
      ),
    ),
    buttonStyle: SketchStyle.from(
      backgroundColor: yellow,
      foregroundColor: words,
    ),
    chipStyle: SketchStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? yellow : null,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? words : null,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? words : null,
      ),
    ),
  );
}

/// Screen print's cobalt on cream, pale cobalt on navy in dark mode.
SketchColors screenPrintPalette(Brightness brightness) =>
    brightness == Brightness.dark
    ? _printed(
        brightness,
        ink: const Color(0xFF9DB0FF),
        text: const Color(0xFFE8ECFF),
        textMuted: const Color(0xFFB4BEEB),
        onInk: const Color(0xFF111A45),
        hairline: const Color(0xFF34407A),
        paper: const Color(0xFF12162B),
        surface: const Color(0xFF1A2040),
        raised: const Color(0xFF222A52),
        sunk: const Color(0xFF0D1021),
      )
    : _printed(
        brightness,
        ink: const Color(0xFF2848D8),
        text: const Color(0xFF1C2E8C),
        textMuted: const Color(0xFF46549E),
        hairline: const Color(0xFFC9D0F0),
      );

/// Screen print in a pine green.
SketchColors screenPrintPinePalette(Brightness brightness) =>
    brightness == Brightness.dark
    ? _printed(
        brightness,
        ink: const Color(0xFF8FDDB6),
        text: const Color(0xFFE6F7EE),
        textMuted: const Color(0xFFADD3C0),
        onInk: const Color(0xFF0C2A1D),
        hairline: const Color(0xFF2C5443),
        paper: const Color(0xFF0F1C17),
        surface: const Color(0xFF16291F),
        raised: const Color(0xFF1E372B),
        sunk: const Color(0xFF0A1410),
      )
    : _printed(
        brightness,
        ink: const Color(0xFF1B6B52),
        text: const Color(0xFF123F31),
        textMuted: const Color(0xFF41685A),
        hairline: const Color(0xFFBFDCD0),
      );

/// Screen print in violet.
SketchColors screenPrintVioletPalette(Brightness brightness) =>
    brightness == Brightness.dark
    ? _printed(
        brightness,
        ink: const Color(0xFFC3A8FF),
        text: const Color(0xFFF1EBFF),
        textMuted: const Color(0xFFC6B8EA),
        onInk: const Color(0xFF22104D),
        hairline: const Color(0xFF463A78),
        paper: const Color(0xFF18122B),
        surface: const Color(0xFF221A3D),
        raised: const Color(0xFF2D2350),
        sunk: const Color(0xFF110C20),
      )
    : _printed(
        brightness,
        ink: const Color(0xFF6A35C9),
        text: const Color(0xFF3F1C86),
        textMuted: const Color(0xFF65509B),
        hairline: const Color(0xFFD9CBF3),
      );

/// Screen print's palettes: its first ink, over the same yellow.
const screenPrintPalettes = <SketchPresetPalette>[
  SketchPresetPalette(
    id: 'screen_print',
    name: 'Cobalt',
    colors: screenPrintPalette,
  ),
  SketchPresetPalette(
    id: 'screen_print_pine',
    name: 'Pine',
    colors: screenPrintPinePalette,
  ),
  SketchPresetPalette(
    id: 'screen_print_violet',
    name: 'Violet',
    colors: screenPrintVioletPalette,
  ),
];

/// One ink for the lines and the accent, its darker cut for the words, on
/// cream unless a paper is given.
SketchColors _printed(
  Brightness brightness, {
  required Color ink,
  required Color text,
  required Color textMuted,
  required Color hairline,
  Color onInk = const Color(0xFFFFFFFF),
  Color paper = const Color(0xFFFBF8F0),
  Color surface = const Color(0xFFFFFEFA),
  Color raised = const Color(0xFFFFFFFF),
  Color sunk = const Color(0xFFF1EDE0),
}) => SketchColors.from(brightness: brightness, accent: ink, onAccent: onInk)
    .copyWith(
      paper: paper,
      surface: surface,
      raised: raised,
      sunk: sunk,
      hairline: hairline,
      pencil: ink,
      text: text,
      textMuted: textMuted,
      disabledLine: Color.alphaBlend(ink.withValues(alpha: 0.4), paper),
      disabledText: Color.alphaBlend(textMuted.withValues(alpha: 0.8), paper),
      disabledFill: sunk,
    );
