// Six ways to make Ledger an app's own, written with the look's public API
// only (README "Make it yours"). Each preset is a style (its corners,
// density, type, marks and depth, with no colours of its own) and its own
// colours in light and dark mode: `preset.theme(brightness)` draws it in its
// own colours, and `preset.style(theme)` lays the same style on any theme,
// such as a brand's (`LedgerThemeData.from(paper: ..., ink: ..., accent:
// brand)`). Copy the one nearest your book and change what you like; none
// is part of the package's API. Every one keeps Ledger's laws: paper and
// ink, rules where other looks draw boxes, corners within
// `LedgerThemeData.shapeRanges`.
import 'dart:math' as math;

import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A preset: its name, a line on what it is, its style and its own colours.
class LedgerPreset {
  /// A preset called [name].
  const LedgerPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.colors,
    this.palettes = const [],
  });

  /// A short id (`till`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// Its style laid on [theme]: everything but the colours.
  final LedgerThemeData Function(LedgerThemeData theme) style;

  /// Its own colours in light and dark mode.
  final LedgerThemeData Function(Brightness brightness) colors;

  /// The palettes drawn for it, its own first; empty where any palette suits
  /// it.
  final List<LedgerPresetPalette> palettes;

  /// The preset in its own colours.
  LedgerThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then five more.
const ledgerPresets = <LedgerPreset>[
  LedgerPreset(
    id: 'bank',
    name: 'Bank book',
    description:
        'The look as it ships: warm paper and ink, dot leaders, a round '
        'vermilion or green stamp pressed off square, punched tear lines.',
    style: bankBookStyle,
    colors: bankBookColors,
  ),
  LedgerPreset(
    id: 'accountant',
    name: "Accountant's ledger",
    description:
        'A bound ledger: feint-ruled buff paper with the red margin rule, '
        'the book\'s serif over mono figures, totals ruled and underlined '
        'twice, square corners on its buttons, segments, fields, tags and '
        'links, a step closer, small square choices, a box stamp.',
    style: accountantStyle,
    colors: accountantColors,
  ),
  LedgerPreset(
    id: 'till',
    name: 'Till roll',
    description:
        'A shop receipt: thermal paper in mono throughout, dash leaders, '
        'pinked tear lines, a worn square-set stamp, compact square buttons 36 '
        'tall, choices 16, flat slips.',
    style: tillRollStyle,
    colors: tillRollColors,
  ),
  LedgerPreset(
    id: 'banknote',
    name: 'Banknote',
    description:
        'An engraved note: laid paper, waved guilloche, an oval stamp, '
        'deckled tear lines, the roundest corners, roomy controls and '
        'choices 24 across, deeper shadows.',
    style: banknoteStyle,
    colors: banknoteColors,
  ),
  LedgerPreset(
    id: 'plain',
    name: 'Plain finance',
    description:
        'A finance tool: white paper, one sans face, no leaders or rules '
        'over totals, straight tear lines, a square-set stamp, taller '
        'rounded buttons, rounded segments, fields and links, choices 22 '
        'across, squared tags.',
    style: plainStyle,
    colors: plainColors,
  ),
  LedgerPreset(
    id: 'parcel',
    name: 'Parcel',
    description:
        'A parcel in brown paper: kraft pages and paler slips, typewritten '
        'labels, fields and buttons under serif headings, dash leaders, a worn box '
        'stamp, torn tear lines and squared corners.',
    style: parcelStyle,
    colors: parcelColors,
    palettes: parcelPalettes,
  ),
];

/// A palette drawn for one preset.
class LedgerPresetPalette {
  /// A palette called [name].
  const LedgerPresetPalette({
    required this.id,
    required this.name,
    required this.colors,
  });

  /// A short id (`parcel_manila`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// Its theme in light or dark mode, in the look's own style.
  final LedgerThemeData Function(Brightness brightness) colors;
}

/// The theme of the palette [id] among every preset's own.
LedgerThemeData ledgerPresetPalette(String id, Brightness brightness) =>
    [for (final preset in ledgerPresets) ...preset.palettes]
        .firstWhere((palette) => palette.id == id)
        .colors(brightness);

/// The book's style untouched.
LedgerThemeData bankBookStyle(LedgerThemeData theme) => theme;

/// The book's own colours.
LedgerThemeData bankBookColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? LedgerThemeData.dark()
    : LedgerThemeData.light();

/// The shadows [shadows] lighter or deeper by [k]: their spread of ink and
/// their reach.
List<BoxShadow> _depth(List<BoxShadow> shadows, double k) => [
  for (final s in shadows)
    BoxShadow(
      color: s.color.withValues(alpha: math.min(1, s.color.a * k)),
      offset: s.offset * k,
      blurRadius: s.blurRadius * k,
      spreadRadius: s.spreadRadius,
      blurStyle: s.blurStyle,
    ),
];

/// [theme]'s buttons, chips, tags, segments, boxed fields (the composer, the
/// search box) and the side bar's links with [corner] corners rather than
/// round ends.
LedgerComponentThemes _cornered(
  LedgerThemeData theme,
  RawCorner corner, {
  double? controls,
}) {
  final corners = LedgerStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(corner)),
  );
  return theme.components.copyWith(
    button: controls == null
        ? corners
        : corners.copyWith(
            fixedSize: WidgetStatePropertyAll(Size.fromHeight(controls)),
          ),
    chip: corners,
    toggleGroup: corners,
    segmentedControl: corners,
    textField: corners,
    tag: corners,
    navBar: corners,
  );
}

/// [style] set in [face], its size, weight and spacing kept. The family is
/// written as Flutter registers it, package and all: a style that keeps a
/// `package` beside it gets the name twice where two styles meet, and then no
/// font has it.
TextStyle _setIn(RawTypeface face, TextStyle style) => style.copyWith(
  fontFamily: face.package == null
      ? face.family
      : 'packages/${face.package}/${face.family}',
);

/// A checkbox's or a radio's box [side] across, its mark [mark]: the
/// choice's size, while its target keeps the 40 floor.
LedgerStyle _choice(double side, double mark) => LedgerStyle(
  fixedSize: WidgetStatePropertyAll(Size.square(side)),
  iconSize: WidgetStatePropertyAll(mark),
);

/// [theme]'s slips, sheets and keys at [k] of their depth.
LedgerThemeData _deepened(LedgerThemeData theme, double k) => theme.copyWith(
  paperShadow: _depth(theme.paperShadow, k),
  sheetShadow: _depth(theme.sheetShadow, k),
  dialogShadow: _depth(theme.dialogShadow, k),
  menuShadow: _depth(theme.menuShadow, k),
  primaryShadow: _depth(theme.primaryShadow, k),
  discShadow: _depth(theme.discShadow, k),
);

/// The accountant's ledger: feint-ruled paper with the red margin rule, the
/// book's serif over columns of mono figures, totals ruled twice over and
/// underlined twice, the squarest corners, squared buttons a step closer
/// (comfortable), small square choices and a box stamp.
LedgerThemeData accountantStyle(LedgerThemeData theme) => _deepened(
  theme.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 2,
        small: 2,
        medium: 2,
        large: 4,
        extraLarge: 8,
      ),
    ),
    density: LedgerDensity.comfortable,
    // The heads keep the book's serif; the figures are set in the mono, as a
    // bookkeeper's columns are.
    figure: _setIn(LedgerTypeface.plexMono, theme.figure),
    figureMedium: _setIn(LedgerTypeface.plexMono, theme.figureMedium),
    figureSmall: _setIn(LedgerTypeface.plexMono, theme.figureSmall),
    components: _cornered(
      theme,
      RawCorner.small,
    ).copyWith(checkbox: _choice(18, 12), radio: _choice(18, 12)),
    marks: const LedgerMarks(
      rules: LedgerRules(underlineTotals: true, margin: true),
      paper: LedgerPaper(grain: LedgerPaperGrain.feint, watermark: false),
      stamp: LedgerStamp(shape: LedgerStampShape.box, tilt: -3),
      slipEdge: LedgerSlipEdge.straight,
    ),
  ),
  .5,
);

/// Buff paper, a green-black ink and a ledger green.
LedgerThemeData accountantColors(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFF3F0DE),
  text: const Color(0xFF1C2A24),
  accent: const Color(0xFF2F6250),
  brightness: brightness,
);

/// The till roll: mono throughout, dash leaders, a single rule over a total,
/// pinked tear lines, a worn square-set stamp, compact controls (buttons 36
/// tall, choices 16, each target still 40), the smallest corners (its buttons
/// and chips too) and flat slips.
LedgerThemeData tillRollStyle(LedgerThemeData theme) => theme.copyWith(
  shapeScheme: const RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 2,
      small: 2,
      medium: 2,
      large: 4,
      extraLarge: 8,
    ),
  ),
  density: LedgerDensity.compact,
  components: _cornered(
    theme,
    RawCorner.extraSmall,
    controls: 36,
  ).copyWith(checkbox: _choice(16, 11), radio: _choice(16, 11)),
  typeface: const LedgerTypeface(
    sans: LedgerTypeface.plexMono,
    serif: LedgerTypeface.plexMono,
    mono: LedgerTypeface.plexMono,
  ),
  marks: const LedgerMarks(
    leader: LedgerLeader.dashes,
    rules: LedgerRules(totals: LedgerTotalRule.single),
    paper: LedgerPaper(watermark: false),
    stamp: LedgerStamp(wear: .45, tilt: 0),
    slipEdge: LedgerSlipEdge.pinked,
  ),
  paperShadow: const [],
  primaryShadow: const [],
  discShadow: const [],
);

/// Thermal paper, a soft black and the till's violet.
LedgerThemeData tillRollColors(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFFAFAF6),
  text: const Color(0xFF242424),
  accent: const Color(0xFF5A4A8C),
  brightness: brightness,
);

/// The banknote: laid paper, waved guilloche, an oval stamp, the roundest
/// corners the book allows, a step roomier controls and deeper shadows.
LedgerThemeData banknoteStyle(LedgerThemeData theme) => _deepened(
  theme.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 5,
        small: 10,
        medium: 12,
        large: 16,
        extraLarge: 16,
      ),
    ),
    // A step roomier than the book's own, its choices 24 across.
    density: const LedgerDensity(horizontal: 1, vertical: 1),
    components: theme.components.copyWith(
      checkbox: _choice(24, 17),
      radio: _choice(24, 17),
    ),
    marks: const LedgerMarks(
      paper: LedgerPaper(
        grain: LedgerPaperGrain.laid,
        guilloche: LedgerGuillocheForm.wave,
      ),
      stamp: LedgerStamp(shape: LedgerStampShape.oval),
      slipEdge: LedgerSlipEdge.deckle,
    ),
  ),
  1.6,
);

/// A grey-green note paper, an intaglio ink and an engraver's blue.
LedgerThemeData banknoteColors(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFEDEFE6),
  text: const Color(0xFF1D2733),
  accent: const Color(0xFF34508F),
  brightness: brightness,
);

/// Plain finance: one sans face (amounts keep the mono), no leaders, no
/// rule over a total, straight tear lines, a square-set stamp, plain paper
/// and taller buttons with rounded corners rather than round ends.
LedgerThemeData plainStyle(LedgerThemeData theme) {
  const tall = LedgerStyle(
    minimumSize: WidgetStatePropertyAll(Size(64, 52)),
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.medium)),
  );
  const rounded = LedgerStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.medium)),
  );
  return theme.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 4,
        small: 8,
        medium: 10,
        large: 12,
        extraLarge: 16,
      ),
    ),
    typeface: theme.typeface.copyWith(serif: LedgerTypeface.interTight),
    marks: const LedgerMarks(
      leader: LedgerLeader.none,
      rules: LedgerRules(totals: LedgerTotalRule.none),
      paper: LedgerPaper(watermark: false),
      stamp: LedgerStamp(tilt: 0),
      slipEdge: LedgerSlipEdge.straight,
    ),
    components: theme.components.copyWith(
      button: tall,
      chip: const LedgerStyle(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.small)),
      ),
      segmentedControl: rounded,
      textField: rounded,
      navBar: rounded,
      checkbox: _choice(22, 15),
      radio: _choice(22, 15),
      tag: const LedgerStyle(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.extraSmall)),
      ),
    ),
  );
}

/// White paper, a slate ink and a clear blue.
LedgerThemeData plainColors(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFFFFFFF),
  text: const Color(0xFF17212B),
  accent: const Color(0xFF2556C6),
  brightness: brightness,
);

/// Parcel: brown paper and a typed label. The heads keep the book's serif and
/// the reading words its sans; labels, fields and buttons are typewritten. Dash
/// leaders, one rule over a total, a worn box stamp, a torn tear line, the
/// squarest corners and square choices.
LedgerThemeData parcelStyle(LedgerThemeData theme) {
  TextStyle typed(TextStyle style) => _setIn(LedgerTypeface.plexMono, style);
  return theme.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 2,
        small: 3,
        medium: 4,
        large: 6,
        extraLarge: 8,
      ),
    ),
    label: typed(theme.label),
    meta: typed(theme.meta),
    button: typed(theme.button),
    buttonSmall: typed(theme.buttonSmall),
    navLink: typed(theme.navLink),
    tab: typed(theme.tab),
    pill: typed(theme.pill),
    tag: typed(theme.tag),
    search: typed(theme.search),
    components: _cornered(theme, RawCorner.small).copyWith(
      textField: LedgerStyle(
        corners: const WidgetStatePropertyAll(RawCorners.all(RawCorner.small)),
        textStyle: WidgetStatePropertyAll(typed(theme.body)),
      ),
    ),
    marks: const LedgerMarks(
      leader: LedgerLeader.dashes,
      rules: LedgerRules(totals: LedgerTotalRule.single),
      paper: LedgerPaper(watermark: false),
      stamp: LedgerStamp(shape: LedgerStampShape.box, wear: .5, tilt: -4),
      slipEdge: LedgerSlipEdge.torn,
    ),
  );
}

/// Parcel's kraft paper, brown ink and a red label.
LedgerThemeData parcelColors(Brightness brightness) => _wrapped(
  brightness,
  paper: const Color(0xFFD6BF98),
  slip: const Color(0xFFE6D5B4),
  ink: const Color(0xFF2B2016),
  label: const Color(0xFF8F2D22),
  darkPaper: const Color(0xFF211910),
  darkInk: const Color(0xFFF1E5CD),
  darkLabel: const Color(0xFFE8917B),
);

/// Parcel in a manila envelope's yellow, with a blue label.
LedgerThemeData parcelManilaColors(Brightness brightness) => _wrapped(
  brightness,
  paper: const Color(0xFFEBD28E),
  slip: const Color(0xFFF5E5B8),
  ink: const Color(0xFF2A2312),
  label: const Color(0xFF24457F),
  darkPaper: const Color(0xFF1D1A10),
  darkInk: const Color(0xFFF4EACB),
  darkLabel: const Color(0xFF9DBBF0),
);

/// Parcel in grey board, with a green label.
LedgerThemeData parcelBoardColors(Brightness brightness) => _wrapped(
  brightness,
  paper: const Color(0xFFC3C0B7),
  slip: const Color(0xFFD9D7CF),
  ink: const Color(0xFF20211F),
  label: const Color(0xFF1F5440),
  darkPaper: const Color(0xFF1A1B1A),
  darkInk: const Color(0xFFEAEAE4),
  darkLabel: const Color(0xFF8CCDB0),
);

/// Parcel's palettes: what it is wrapped in, and its label.
const parcelPalettes = <LedgerPresetPalette>[
  LedgerPresetPalette(id: 'parcel', name: 'Kraft', colors: parcelColors),
  LedgerPresetPalette(
    id: 'parcel_manila',
    name: 'Manila',
    colors: parcelManilaColors,
  ),
  LedgerPresetPalette(
    id: 'parcel_board',
    name: 'Grey board',
    colors: parcelBoardColors,
  ),
];

/// A book on [paper], its slips and sheets in the paler [slip].
LedgerThemeData _wrapped(
  Brightness brightness, {
  required Color paper,
  required Color slip,
  required Color ink,
  required Color label,
  required Color darkPaper,
  required Color darkInk,
  required Color darkLabel,
}) {
  final theme = LedgerThemeData.from(
    paper: paper,
    text: ink,
    accent: label,
    darkPaper: darkPaper,
    darkText: darkInk,
    darkAccent: darkLabel,
    brightness: brightness,
  );
  return brightness == Brightness.dark
      ? theme
      : theme.copyWith(surface: slip, selectedFill: slip, tabBarFill: slip);
}

/// An app's own parts over any theme, the way an app sets them once
/// (README "Make it yours"): its choices 28 across, its controls 40 tall with
/// 12 corners and a 2 px rule in the theme's ink. A text button keeps no
/// rule. The theme's colours, type and marks stay as they are.
LedgerThemeData appStyle(LedgerThemeData theme) {
  const choice = LedgerStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(28)),
  );
  final control = LedgerStyle(
    fixedSize: const WidgetStatePropertyAll(Size.fromHeight(40)),
    borderRadius: const WidgetStatePropertyAll(
      BorderRadius.all(Radius.circular(12)),
    ),
    side: WidgetStatePropertyAll(
      BorderSide(color: theme.textPrimary, width: 2),
    ),
  );
  return theme.copyWith(
    components: theme.components.copyWith(
      checkbox: choice,
      radio: choice,
      button: control,
      textButton: const LedgerStyle(
        side: WidgetStatePropertyAll(BorderSide.none),
      ),
      textField: control,
      chip: control,
      select: control,
    ),
  );
}
