/// Terminal's theme: the palette and its roles, the font and the cell grid,
/// the weight of the box lines, every part's style and the motion, as one
/// immutable [TermThemeData] under a [TermTheme].
library;

import 'package:flutter/foundation.dart';
// One line, so a tool that copies this file into an app and reads its
// imports a line at a time keeps it whole.
// dart format off
import 'package:material_ui/material_ui.dart' show ColorScheme, DefaultMaterialLocalizations, MaterialLocalizations, MaterialTapTargetSize, NoSplash, PageTransitionsTheme, TextSelectionThemeData, TextTheme, Theme, VisualDensity;
// dart format on
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'components/route.dart';
import 'fonts.dart';
import 'grid.dart';
import 'palette.dart';
import 'style.dart';
import 'box_set.dart';
import 'brackets.dart';
import 'crt.dart';
import 'glyphs.dart';
import 'cursor.dart';
import 'progress_glyphs.dart';
import 'component_themes.dart';

/// One of the sixteen ANSI slots of a [TermPalette]: which one is the
/// accent ([TermThemeData.from]'s `accentSlot`).
enum TermAnsi {
  /// ANSI 0.
  black,

  /// ANSI 1.
  red,

  /// ANSI 2.
  green,

  /// ANSI 3.
  yellow,

  /// ANSI 4.
  blue,

  /// ANSI 5.
  magenta,

  /// ANSI 6.
  cyan,

  /// ANSI 7.
  white,

  /// ANSI 8.
  brightBlack,

  /// ANSI 9.
  brightRed,

  /// ANSI 10.
  brightGreen,

  /// ANSI 11.
  brightYellow,

  /// ANSI 12.
  brightBlue,

  /// ANSI 13.
  brightMagenta,

  /// ANSI 14.
  brightCyan,

  /// ANSI 15.
  brightWhite;

  /// This slot's colour in [palette].
  Color of(TermPalette palette) => switch (this) {
    black => palette.black,
    red => palette.red,
    green => palette.green,
    yellow => palette.yellow,
    blue => palette.blue,
    magenta => palette.magenta,
    cyan => palette.cyan,
    white => palette.white,
    brightBlack => palette.brightBlack,
    brightRed => palette.brightRed,
    brightGreen => palette.brightGreen,
    brightYellow => palette.brightYellow,
    brightBlue => palette.brightBlue,
    brightMagenta => palette.brightMagenta,
    brightCyan => palette.brightCyan,
    brightWhite => palette.brightWhite,
  };
}

/// How Terminal looks: a [palette] and the roles drawn from it, the [font]
/// and the cell [grid], the [box] drawing every frame and rule is drawn in, and a
/// style for each part.
///
/// [TermThemeData.dark] (the dark palette, Terminal's default) and
/// [TermThemeData.light] (paper) are its own, [TermThemeData.defaultPalette]
/// in dark mode and in light mode; [TermThemeData.fromPalette] takes an app's own
/// palette in light and dark mode, its first swatch the accent;
/// [TermThemeData.from] takes any [TermPalette], which ANSI slot is the accent or a brand colour for
/// it, a font and a box set, each as given. Read the
/// theme in force with [TermTheme.of].
///
/// A part's style sits in two layers, as Material's buttons do: the theme's
/// slot for that part in [components] ([TermComponentThemes.button],
/// [TermComponentThemes.pane], ...) restyles every one of them, and the
/// part's own `style:` restyles one. [copyWith] takes each slot by its flat
/// name (`buttonStyle:`) too.
///
/// ```dart
/// final theme = TermThemeData.from(
///   TermPalette.night,
///   accent: const Color(0xFF34C77B),
/// ).copyWith(
///   filledButtonStyle: TermStyle(
///     textStyle: WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w700)),
///   ),
/// );
/// ```
@immutable
class TermThemeData with Diagnosticable {
  /// A theme with every role given; the part styles are optional.
  const TermThemeData.raw({
    required this.brightness,
    required this.palette,
    required this.background,
    required this.surface,
    required this.foreground,
    required this.dim,
    required this.rule,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.danger,
    required this.warning,
    required this.info,
    Color? dimOnShade,
    Color? dimOnFill,
    this.tapTargets,
    TermGrid grid = const TermGrid(),
    TermFont font = TermFont.jetBrainsMono,
    @Deprecated('Use font. This was deprecated in terminal_ui 4.1.0.')
    TermFace? face,
    this.box = TermBoxSet.light,
    this.brackets = TermBracketSet.standard,
    this.cursor = TermCursor.block,
    this.spinner = TermSpinnerFrames.braille,
    this.bars = TermBarGlyphs.blocks,
    this.crt = TermCrt.off,
    this.glyphs = TermGlyphs.standard,
    this.motion = TermMotion.standard,
    this.extensions = RawThemeExtensions.empty,
    this.components = const TermComponentThemes(),
  }) : font = face ?? font,
       // The public names read past the fields: grid reads the face, the
       // two dim inks fall back to dim.
       // ignore: prefer_initializing_formals
       _grid = grid,
       // ignore: prefer_initializing_formals
       _dimOnShade = dimOnShade,
       // ignore: prefer_initializing_formals
       _dimOnFill = dimOnFill;

  /// The roles drawn from [palette] for [brightness]: the accent is the
  /// ANSI [accentSlot] (cyan by default) or a brand [accent], as given;
  /// success green, danger red, warning yellow, info blue; dim text is
  /// bright black; a frame's line is most of the way from the background to
  /// dim. The text on the accent are the background's colour or the
  /// text's, whichever stands out more on it.
  factory TermThemeData.from(
    TermPalette palette, {
    Brightness brightness = Brightness.dark,
    TermAnsi accentSlot = TermAnsi.cyan,
    Color? accent,
    TermGrid grid = const TermGrid(),
    TermFont font = TermFont.jetBrainsMono,
    @Deprecated('Use font. This was deprecated in terminal_ui 4.1.0.')
    TermFont? face,
    TermBoxSet box = TermBoxSet.light,
    TermBracketSet brackets = TermBracketSet.standard,
  }) {
    final dark = brightness == Brightness.dark;
    final bg = palette.background;
    final Color surface;
    final Color rule;
    // Terminal's own screens carry their dim words on a shade and on a
    // turned-off fill, a step toward the words; another palette's are its
    // dim words as given.
    Color? dimOnShade;
    Color? dimOnFill;
    if (palette == TermPalette.night) {
      surface = const Color(0xFF171A1F);
      rule = const Color(0xFF626A76);
      dimOnShade = const Color(0xFF9097A2);
      dimOnFill = const Color(0xFF979EA9);
    } else if (palette == TermPalette.paper) {
      surface = const Color(0xFFEDE9DF);
      rule = const Color(0xFF8A8476);
      dimOnShade = const Color(0xFF55575D);
      dimOnFill = const Color(0xFF515358);
    } else {
      // Another palette: the surface a step off the ground toward the
      // words, the rule most of the way toward the dim words.
      surface = _surfaceOf(palette, dark: dark);
      rule = Color.lerp(bg, palette.brightBlack, 0.7)!;
    }
    final ink = accent ?? accentSlot.of(palette);
    // The words on the accent: the palette's ground or its words, whichever
    // stands out more on it.
    final onAccent =
        RawPalette.contrastRatio(bg, ink) >=
            RawPalette.contrastRatio(palette.foreground, ink)
        ? bg
        : palette.foreground;
    return TermThemeData.raw(
      brightness: brightness,
      palette: palette,
      background: bg,
      surface: surface,
      foreground: palette.foreground,
      dim: palette.brightBlack,
      rule: rule,
      accent: ink,
      onAccent: onAccent,
      success: palette.green,
      danger: palette.red,
      warning: palette.yellow,
      info: palette.blue,
      dimOnShade: dimOnShade,
      dimOnFill: dimOnFill,
      grid: grid,
      font: face ?? font,
      box: box,
      brackets: brackets,
    );
  }

  /// The dark palette: Terminal's default.
  factory TermThemeData.dark({
    TermAnsi accentSlot = TermAnsi.cyan,
    Color? accent,
    TermGrid grid = const TermGrid(),
    TermFont font = TermFont.jetBrainsMono,
    @Deprecated('Use font. This was deprecated in terminal_ui 4.1.0.')
    TermFont? face,
    TermBoxSet box = TermBoxSet.light,
    TermBracketSet brackets = TermBracketSet.standard,
  }) => TermThemeData.from(
    TermPalette.night,
    accentSlot: accentSlot,
    accent: accent,
    grid: grid,
    font: face ?? font,
    box: box,
    brackets: brackets,
  );

  /// The paper palette: dark text on a warm light background.
  factory TermThemeData.light({
    TermAnsi accentSlot = TermAnsi.cyan,
    Color? accent,
    TermGrid grid = const TermGrid(),
    TermFont font = TermFont.jetBrainsMono,
    @Deprecated('Use font. This was deprecated in terminal_ui 4.1.0.')
    TermFont? face,
    TermBoxSet box = TermBoxSet.light,
    TermBracketSet brackets = TermBracketSet.standard,
  }) => TermThemeData.from(
    TermPalette.paper,
    brightness: Brightness.light,
    accentSlot: accentSlot,
    accent: accent,
    grid: grid,
    font: face ?? font,
    box: box,
    brackets: brackets,
  );

  /// Terminal's own palette, `standard`, in light and dark mode: the paper and
  /// night screens with a cyan accent, as [TermThemeData.light] and
  /// [TermThemeData.dark] draw them, the default of `TermHost` and
  /// `TermApp`. A palette picker offers it beside the app's own, each drawn
  /// by `TermPaletteSwatch`; its swatches are its accent and its screen.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'standard',
    label: 'standard',
    swatches: [Color(0xFF0B6870), Color(0xFFF6F3EB)],
    darkSwatches: [Color(0xFF6CCFD8), Color(0xFF0E1013)],
  );

  /// The theme of [palette] in [brightness]: [defaultPalette] is
  /// [TermThemeData.light] in light mode and [TermThemeData.dark] in dark mode; an
  /// app's own is [TermThemeData.from] Terminal's own palette for the
  /// brightness with its first swatch the accent (in light mode from
  /// [RawNamedPalette.swatches], in dark mode from
  /// [RawNamedPalette.darkSwatches]), as given.
  ///
  /// ```dart
  /// const forest = RawNamedPalette(
  ///   id: 'forest',
  ///   label: 'forest',
  ///   swatches: [Color(0xFF1F6B3A), Color(0xFFF6F3EB)],
  ///   darkSwatches: [Color(0xFF8BD6A4), Color(0xFF0E1013)],
  /// );
  /// final theme = TermThemeData.fromPalette(forest, Brightness.dark);
  /// ```
  factory TermThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness,
  ) {
    if (palette == defaultPalette) return TermThemeData.of(brightness);
    final swatches = palette.swatchesFor(brightness);
    return TermThemeData.from(
      brightness == Brightness.dark ? TermPalette.night : TermPalette.paper,
      brightness: brightness,
      accent: swatches.first,
    );
  }

  // The surface of a palette Terminal didn't design: a step off the ground
  // toward the words.
  static Color _surfaceOf(TermPalette palette, {required bool dark}) =>
      Color.lerp(palette.background, palette.foreground, dark ? 0.05 : 0.06)!;

  /// Terminal's own theme for [brightness]: [TermThemeData.light] or
  /// [TermThemeData.dark].
  factory TermThemeData.of(Brightness brightness) =>
      brightness == Brightness.dark
      ? TermThemeData.dark()
      : TermThemeData.light();

  /// Whether this is a dark or a light theme.
  final Brightness brightness;

  /// The sixteen colours the roles are drawn from, for an app's own text
  /// (a log's levels, a diff's lines).
  final TermPalette palette;

  /// The screen.
  final Color background;

  /// What floats over the screen: a dialog, a menu, the palette, a toast,
  /// and a field whose list is up.
  final Color surface;

  /// The text.
  final Color foreground;

  /// Secondary text: a time, a count, a hint.
  final Color dim;

  /// The box lines of a frame, a rule and a bracket at rest.
  final Color rule;

  /// Focus, the one primary action, the caret, links and what is live.
  final Color accent;

  /// Text on an [accent] fill.
  final Color onAccent;

  /// Secondary text on a row's shade (a chosen row in a pane without the
  /// keyboard, a picture before it loads); [dim] unless set.
  Color get dimOnShade => _dimOnShade ?? dim;
  final Color? _dimOnShade;

  /// The text of a turned-off filled button, on its faded fill; [dim]
  /// unless set.
  Color get dimOnFill => _dimOnFill ?? dim;
  final Color? _dimOnFill;

  /// The tap areas every control reaches to, used as given; null: Terminal's
  /// own, two lines for a finger and one for a pointer, each rounded up to
  /// whole cells.
  final RawTapTargets? tapTargets;

  /// Passed, done, on.
  final Color success;

  /// Failed, destructive, an error.
  final Color danger;

  /// Running, waiting, a warning.
  final Color warning;

  /// Information and a neutral highlight.
  final Color info;

  final TermGrid _grid;

  /// The cell grid at the reader's normal text size, its cell as wide as
  /// the [font]'s advance; [TermTheme] grows it with their text scale
  /// ([TermGridContext.termGrid]).
  TermGrid get grid => _grid.forFont(font);

  /// The monospace font every word is set in, with its advance.
  final TermFont font;

  /// The same as [font].
  @Deprecated('Use font. This was deprecated in terminal_ui 4.1.0.')
  TermFace get face => font;

  /// The box drawing every frame and rule is drawn in: its weight, single,
  /// doubled or dashed lines, square or rounded corners, or characters.
  final TermBoxSet box;

  /// The width of a single box line, in logical pixels at the normal text
  /// size ([box]'s weight); a double line is two of them.
  double get strokeWidth => box.weight;

  /// The brackets each kind of control stands in: `[ ]` for a button, `( )`
  /// for a radio, or any pair of the app's own.
  final TermBracketSet brackets;

  /// The cursor every caret and the keyboard's focus on a control are drawn
  /// as: a blinking block by default.
  final TermCursor cursor;

  /// The cursor's colour: [TermCursor.color], or the [accent].
  Color get cursorColor => cursor.color ?? accent;

  /// The frames [TermSpinner] steps through: braille by default.
  final TermSpinnerFrames spinner;

  /// What progress bars and meters are drawn in: painted blocks by default.
  final TermBarGlyphs bars;

  /// A cathode-ray screen's look over the whole app ([TermHost] and
  /// [TermApp] draw it): off by default.
  final TermCrt crt;

  /// The characters the parts draw by role: a check, a cross, a chevron, a
  /// disclosure's state ([TermGlyphs]).
  final TermGlyphs glyphs;

  /// How the parts move: a press, a focus doubling a line, a menu's reveal,
  /// a screen's fade, the caret's blink ([TermMotion]). Reduce Motion still
  /// stills them.
  final TermMotion motion;

  /// An app's own tokens on the theme, found by type
  /// (`theme.extension<BrandGlow>()`) and lerped with it.
  final RawThemeExtensions extensions;

  /// The one of [extensions] of type [T], or null.
  T? extension<T>() => extensions.get<T>();

  /// Every part's style under its own `style:`, as `ThemeData` holds
  /// Material's component themes; empty: Terminal's own throughout.
  final TermComponentThemes components;

  /// The base text: the [font], the size and the line of the grid, in
  /// [foreground]. Every style in Terminal is this one, changed only in
  /// weight and colour; [displayStyle] alone doubles it.
  TextStyle get textStyle => TextStyle(
    fontFamily: font.family,
    fontFamilyFallback: font.fallback,
    package: font.package,
    fontSize: grid.fontSize,
    height: grid.heightFactor,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: foreground,
    decoration: TextDecoration.none,
  );

  /// Bold text: titles, names, what a row is.
  TextStyle get boldStyle => textStyle.copyWith(fontWeight: FontWeight.w700);

  /// Dim text: secondary lines, times and counts.
  TextStyle get dimStyle => textStyle.copyWith(color: dim);

  /// A double-size line, as a VT100 draws one (DECDHL): twice as wide and
  /// twice as tall, so it still takes whole cells. For the one figure or
  /// title a screen leads with.
  TextStyle get displayStyle => textStyle.copyWith(
    fontSize: grid.fontSize * 2,
    fontWeight: FontWeight.w700,
  );

  /// This theme with the given fields changed.
  TermThemeData copyWith({
    Brightness? brightness,
    TermPalette? palette,
    Color? background,
    Color? surface,
    Color? foreground,
    Color? dim,
    Color? rule,
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? danger,
    Color? warning,
    Color? info,
    Color? dimOnShade,
    Color? dimOnFill,
    RawTapTargets? tapTargets,
    TermGrid? grid,
    TermFont? font,
    @Deprecated('Use font. This was deprecated in terminal_ui 4.1.0.')
    TermFace? face,
    TermBoxSet? box,
    TermBracketSet? brackets,
    TermCursor? cursor,
    TermSpinnerFrames? spinner,
    TermBarGlyphs? bars,
    TermCrt? crt,
    TermGlyphs? glyphs,
    TermMotion? motion,
    RawThemeExtensions? extensions,
    TermStyle? buttonStyle,
    TermStyle? filledButtonStyle,
    TermStyle? destructiveButtonStyle,
    TermStyle? iconButtonStyle,
    TermStyle? linkStyle,
    TermStyle? toggleGroupStyle,
    TermStyle? splitButtonStyle,
    TermStyle? chipStyle,
    TermStyle? tagStyle,
    TermStyle? badgeStyle,
    TermStyle? keyStyle,
    TermStyle? textFieldStyle,
    TermStyle? selectStyle,
    TermStyle? checkboxStyle,
    TermStyle? radioStyle,
    TermStyle? switchStyle,
    TermStyle? sliderStyle,
    TermStyle? ratingStyle,
    TermStyle? otpFieldStyle,
    TermStyle? calendarStyle,
    TermStyle? colorPickerStyle,
    TermStyle? topBarStyle,
    TermStyle? tabBarStyle,
    TermStyle? navigationBarStyle,
    TermStyle? sideBarStyle,
    TermStyle? statusLineStyle,
    TermStyle? breadcrumbStyle,
    TermStyle? paginationStyle,
    TermStyle? stepsStyle,
    TermStyle? menuBarStyle,
    TermStyle? paneStyle,
    TermStyle? listTileStyle,
    TermStyle? sectionHeaderStyle,
    TermStyle? disclosureStyle,
    TermStyle? tableStyle,
    TermStyle? treeStyle,
    TermStyle? timelineStyle,
    TermStyle? avatarStyle,
    TermStyle? dividerStyle,
    TermStyle? scrollbarStyle,
    TermStyle? splitViewStyle,
    TermStyle? descriptionListStyle,
    TermStyle? emptyStateStyle,
    TermStyle? mediaStyle,
    TermStyle? menuStyle,
    TermStyle? dialogStyle,
    TermStyle? sheetStyle,
    TermStyle? popoverStyle,
    TermStyle? tooltipStyle,
    TermStyle? buttonGroupStyle,
    TermStyle? caretStyle,
    TermStyle? contextMenuStyle,
    TermStyle? toastStyle,
    TermStyle? bannerStyle,
    TermStyle? progressStyle,
    TermStyle? spinnerStyle,
    TermStyle? meterStyle,
    TermStyle? skeletonStyle,
    TermStyle? chartStyle,
    TermComponentThemes? components,
  }) => TermThemeData.raw(
    brightness: brightness ?? this.brightness,
    palette: palette ?? this.palette,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    foreground: foreground ?? this.foreground,
    dim: dim ?? this.dim,
    rule: rule ?? this.rule,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    success: success ?? this.success,
    danger: danger ?? this.danger,
    warning: warning ?? this.warning,
    info: info ?? this.info,
    dimOnShade: dimOnShade ?? _dimOnShade,
    dimOnFill: dimOnFill ?? _dimOnFill,
    tapTargets: tapTargets ?? this.tapTargets,
    grid: grid ?? _grid,
    font: font ?? face ?? this.font,
    box: box ?? this.box,
    brackets: brackets ?? this.brackets,
    cursor: cursor ?? this.cursor,
    spinner: spinner ?? this.spinner,
    bars: bars ?? this.bars,
    crt: crt ?? this.crt,
    glyphs: glyphs ?? this.glyphs,
    motion: motion ?? this.motion,
    extensions: extensions ?? this.extensions,
    components: (components ?? this.components).copyWith(
      button: buttonStyle,
      filledButton: filledButtonStyle,
      destructiveButton: destructiveButtonStyle,
      iconButton: iconButtonStyle,
      link: linkStyle,
      toggleGroup: toggleGroupStyle,
      splitButton: splitButtonStyle,
      chip: chipStyle,
      tag: tagStyle,
      badge: badgeStyle,
      key: keyStyle,
      textField: textFieldStyle,
      select: selectStyle,
      checkbox: checkboxStyle,
      radio: radioStyle,
      switchTheme: switchStyle,
      slider: sliderStyle,
      rating: ratingStyle,
      otpField: otpFieldStyle,
      calendar: calendarStyle,
      colorPicker: colorPickerStyle,
      topBar: topBarStyle,
      tabBar: tabBarStyle,
      navigationBar: navigationBarStyle,
      sideBar: sideBarStyle,
      statusLine: statusLineStyle,
      breadcrumb: breadcrumbStyle,
      pagination: paginationStyle,
      steps: stepsStyle,
      menuBar: menuBarStyle,
      pane: paneStyle,
      listTile: listTileStyle,
      sectionHeader: sectionHeaderStyle,
      disclosure: disclosureStyle,
      table: tableStyle,
      tree: treeStyle,
      timeline: timelineStyle,
      avatar: avatarStyle,
      divider: dividerStyle,
      scrollbar: scrollbarStyle,
      splitView: splitViewStyle,
      descriptionList: descriptionListStyle,
      emptyState: emptyStateStyle,
      media: mediaStyle,
      menu: menuStyle,
      dialog: dialogStyle,
      sheet: sheetStyle,
      popover: popoverStyle,
      tooltip: tooltipStyle,
      buttonGroup: buttonGroupStyle,
      caret: caretStyle,
      contextMenu: contextMenuStyle,
      toast: toastStyle,
      banner: bannerStyle,
      progress: progressStyle,
      spinner: spinnerStyle,
      meter: meterStyle,
      skeleton: skeletonStyle,
      chart: chartStyle,
    ),
  );

  /// The theme [t] of the way from [a] to [b]: colours blend, the grid
  /// moves, the brightness, the font and the box set change half way, the
  /// part styles blend slot by slot.
  static TermThemeData lerp(TermThemeData a, TermThemeData b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return TermThemeData.raw(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      palette: TermPalette.lerp(a.palette, b.palette, t),
      background: c(a.background, b.background),
      surface: c(a.surface, b.surface),
      foreground: c(a.foreground, b.foreground),
      dim: c(a.dim, b.dim),
      rule: c(a.rule, b.rule),
      accent: c(a.accent, b.accent),
      onAccent: c(a.onAccent, b.onAccent),
      success: c(a.success, b.success),
      danger: c(a.danger, b.danger),
      warning: c(a.warning, b.warning),
      info: c(a.info, b.info),
      dimOnShade: c(a.dimOnShade, b.dimOnShade),
      dimOnFill: c(a.dimOnFill, b.dimOnFill),
      tapTargets: t < 0.5 ? a.tapTargets : b.tapTargets,
      grid: TermGrid.lerp(a._grid, b._grid, t),
      font: t < 0.5 ? a.font : b.font,
      box: t < 0.5 ? a.box : b.box,
      brackets: t < 0.5 ? a.brackets : b.brackets,
      cursor: t < 0.5 ? a.cursor : b.cursor,
      spinner: t < 0.5 ? a.spinner : b.spinner,
      bars: t < 0.5 ? a.bars : b.bars,
      crt: TermCrt.lerp(a.crt, b.crt, t),
      glyphs: t < 0.5 ? a.glyphs : b.glyphs,
      motion: t < 0.5 ? a.motion : b.motion,
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      components: TermComponentThemes.lerp(a.components, b.components, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TermThemeData &&
      other.brightness == brightness &&
      other.palette == palette &&
      other.background == background &&
      other.surface == surface &&
      other.foreground == foreground &&
      other.dim == dim &&
      other.rule == rule &&
      other.accent == accent &&
      other.onAccent == onAccent &&
      other.success == success &&
      other.danger == danger &&
      other.warning == warning &&
      other.info == info &&
      other.dimOnShade == dimOnShade &&
      other.dimOnFill == dimOnFill &&
      other.tapTargets == tapTargets &&
      other._grid == _grid &&
      other.font == font &&
      other.box == box &&
      other.brackets == brackets &&
      other.cursor == cursor &&
      other.spinner == spinner &&
      other.bars == bars &&
      other.crt == crt &&
      other.glyphs == glyphs &&
      other.motion == motion &&
      other.extensions == extensions &&
      other.components == components;

  @override
  int get hashCode => Object.hashAll([
    brightness,
    palette,
    background,
    surface,
    foreground,
    dim,
    rule,
    accent,
    onAccent,
    success,
    danger,
    warning,
    info,
    dimOnShade,
    dimOnFill,
    tapTargets,
    _grid,
    font,
    box,
    brackets,
    cursor,
    spinner,
    bars,
    crt,
    glyphs,
    motion,
    extensions,
    components,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(DiagnosticsProperty<TermPalette>('palette', palette))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('dim', dim))
      ..add(ColorProperty('rule', rule))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('onAccent', onAccent))
      ..add(ColorProperty('success', success))
      ..add(ColorProperty('danger', danger))
      ..add(ColorProperty('warning', warning))
      ..add(ColorProperty('info', info))
      ..add(ColorProperty('dimOnShade', dimOnShade))
      ..add(ColorProperty('dimOnFill', dimOnFill))
      ..add(
        DiagnosticsProperty<RawTapTargets>(
          'tapTargets',
          tapTargets,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<TermGrid>('grid', grid))
      ..add(
        DiagnosticsProperty<TermFont>(
          'font',
          font,
          defaultValue: TermFont.jetBrainsMono,
        ),
      )
      ..add(
        DiagnosticsProperty<TermBoxSet>(
          'box',
          box,
          defaultValue: TermBoxSet.light,
        ),
      )
      ..add(
        DiagnosticsProperty<TermBracketSet>(
          'brackets',
          brackets,
          defaultValue: TermBracketSet.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<TermCursor>(
          'cursor',
          cursor,
          defaultValue: TermCursor.block,
        ),
      )
      ..add(
        DiagnosticsProperty<TermSpinnerFrames>(
          'spinner',
          spinner,
          defaultValue: TermSpinnerFrames.braille,
        ),
      )
      ..add(
        DiagnosticsProperty<TermBarGlyphs>(
          'bars',
          bars,
          defaultValue: TermBarGlyphs.blocks,
        ),
      )
      ..add(DiagnosticsProperty<TermCrt>('crt', crt, defaultValue: TermCrt.off))
      ..add(
        DiagnosticsProperty<TermGlyphs>(
          'glyphs',
          glyphs,
          defaultValue: TermGlyphs.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<TermMotion>(
          'motion',
          motion,
          defaultValue: TermMotion.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<RawThemeExtensions>(
          'extensions',
          extensions,
          defaultValue: RawThemeExtensions.empty,
        ),
      )
      ..add(
        DiagnosticsProperty<TermComponentThemes>(
          'components',
          components,
          defaultValue: const TermComponentThemes(),
        ),
      );
  }
}

/// Terminal's motion: springs for what eases (a press, a frame doubling as
/// it takes focus, a switch's thumb), steps for what ticks (the caret's
/// blink, the spinner's frames), and for structure, no travel at all: a
/// screen changes in a cut or a very short fade, and a menu opens where it
/// stays, under its field. On [TermThemeData.motion]; Reduce Motion still
/// critically damps every spring and turns fades into cuts.
///
/// ```dart
/// TermThemeData.dark().copyWith(
///   motion: TermMotion.standard.copyWith(screen: Duration.zero),
/// )
/// ```
@immutable
class TermMotion with Diagnosticable {
  /// Terminal's motion, each token replaceable.
  const TermMotion({
    this.press = (dampingRatio: 1, stiffness: 2200),
    this.move = (dampingRatio: 0.9, stiffness: 1600),
    this.reveal = (dampingRatio: 1, stiffness: 2200),
    this.screen = const Duration(milliseconds: 120),
    this.surface = (dampingRatio: 1, stiffness: 5900),
    this.caretHalfPeriod = const Duration(milliseconds: 530),
  });

  /// Terminal's own.
  static const TermMotion standard = TermMotion();

  /// A press filling in and letting go: quick, no bounce; it settles in
  /// about 140 ms (to within 1%), under the 150 ms a control used many
  /// times a day may take.
  final ({double dampingRatio, double stiffness}) press;

  /// A frame's line doubling as it takes focus, a thumb or an indicator
  /// moving between cells: a short glide that settles without a bounce,
  /// in about 130 ms (to within 1%).
  final ({double dampingRatio, double stiffness}) move;

  /// A menu opening under its field: a short reveal from its top line, the
  /// menu already where it stays; no bounce.
  final ({double dampingRatio, double stiffness}) reveal;

  /// A screen, a dialog or a toast coming up: a very short fade in place.
  final Duration screen;

  /// A dialog, a sheet or a side sheet coming up and going, on ui_core's
  /// route spring: critically damped, it settles in about [screen]'s 120 ms
  /// (to within `rawSpringTolerance`), a very short fade in place.
  final ({double dampingRatio, double stiffness}) surface;

  /// Half the caret's blink: on for this long, then off for as long, as a
  /// terminal's cursor does. A [TermCursor]'s own `blink` wins.
  final Duration caretHalfPeriod;

  /// This motion with the given tokens replaced.
  TermMotion copyWith({
    ({double dampingRatio, double stiffness})? press,
    ({double dampingRatio, double stiffness})? move,
    ({double dampingRatio, double stiffness})? reveal,
    Duration? screen,
    ({double dampingRatio, double stiffness})? surface,
    Duration? caretHalfPeriod,
  }) => TermMotion(
    press: press ?? this.press,
    move: move ?? this.move,
    reveal: reveal ?? this.reveal,
    screen: screen ?? this.screen,
    surface: surface ?? this.surface,
    caretHalfPeriod: caretHalfPeriod ?? this.caretHalfPeriod,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TermMotion &&
          other.press == press &&
          other.move == move &&
          other.reveal == reveal &&
          other.screen == screen &&
          other.surface == surface &&
          other.caretHalfPeriod == caretHalfPeriod;

  @override
  int get hashCode =>
      Object.hash(press, move, reveal, screen, surface, caretHalfPeriod);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = standard;
    properties
      ..add(DiagnosticsProperty('press', press, defaultValue: d.press))
      ..add(DiagnosticsProperty('move', move, defaultValue: d.move))
      ..add(DiagnosticsProperty('reveal', reveal, defaultValue: d.reveal))
      ..add(DiagnosticsProperty('screen', screen, defaultValue: d.screen))
      ..add(DiagnosticsProperty('surface', surface, defaultValue: d.surface))
      ..add(
        DiagnosticsProperty(
          'caretHalfPeriod',
          caretHalfPeriod,
          defaultValue: d.caretHalfPeriod,
        ),
      );
  }
}

class _TermScope extends InheritedTheme {
  const _TermScope({
    required this.data,
    required this.fonts,
    required super.child,
  });

  final TermThemeData data;

  // How many times the platform's fonts have changed under this theme.
  final int fonts;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _TermScope(data: data, fonts: fonts, child: child);

  @override
  bool updateShouldNotify(_TermScope oldWidget) =>
      oldWidget.data != data || oldWidget.fonts != fonts;
}

// The theme's scope, given again when the platform's fonts change (the web
// fetches a script's face once a word needs it), so what measured words in
// the face before it came (TermGrid.widthOf) measures them again.
class _TermFonts extends StatefulWidget {
  const _TermFonts({required this.data, required this.child});

  final TermThemeData data;
  final Widget child;

  @override
  State<_TermFonts> createState() => _TermFontsState();
}

class _TermFontsState extends State<_TermFonts> {
  var _fonts = 0;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_changed);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() => _fonts++);

  @override
  Widget build(BuildContext context) =>
      _TermScope(data: widget.data, fonts: _fonts, child: widget.child);
}

/// Puts Terminal's look over [child]: its theme, the grid grown by the
/// reader's text scale, its minimum tap targets (two lines for a finger, one for a
/// pointer), its text's default style, and the Material theme under its
/// text fields pinned so no platform density moves them. When the
/// platform's fonts change (the web fetches a script's font once a word
/// needs it), what reads the theme builds again, so a part sized on
/// [TermGrid.widthOf] is sized on the font that came.
///
/// Put it in an app's `builder:`, so routes and overlays stand inside it.
///
/// One inside another of the other brightness (a night pane on a paper
/// page) paints its own background under [child], so its text never stand
/// on the other's background. That background is a box: put such a [TermTheme]
/// inside an `Expanded` or a `Positioned`, not around one.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) =>
///       TermTheme(data: TermThemeData.dark(), child: child!),
///   home: const Home(),
/// )
/// ```
class TermTheme extends StatelessWidget {
  /// Terminal's look, [data], over [child].
  const TermTheme({super.key, required this.data, required this.child});

  /// The theme.
  final TermThemeData data;

  /// What wears it.
  final Widget child;

  static final TermThemeData _fallbackDark = TermThemeData.dark();

  /// The theme in force at [context]; Terminal's dark preset when no
  /// [TermTheme] is above, as `Theme.of` gives Material's default.
  static TermThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallbackDark;

  /// The theme in force at [context], or null when no [TermTheme] is above.
  static TermThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TermScope>()?.data;

  @override
  Widget build(BuildContext context) {
    // The text scale alone: a resize or a keyboard rebuilds none of it.
    final scaler = MediaQuery.maybeTextScalerOf(context);
    final around = maybeOf(context);
    final base = data.grid.fontSize;
    // The reader's text scale at the one size Terminal sets, applied to
    // everything below as one factor, so a word, its cell and its line
    // grow together and the lattice holds.
    final factor = scaler == null ? 1.0 : scaler.scale(base) / base;
    final dark = data.brightness == Brightness.dark;
    final words = data.textStyle;
    // The app's own Material theme, changed only where Terminal must be:
    // its colours, its words on the grid, no ink, Terminal's screen change.
    // Its other component themes stand.
    final ambient = Theme.of(context);
    final material = ambient.copyWith(
      brightness: data.brightness,
      colorScheme: (dark ? const ColorScheme.dark() : const ColorScheme.light())
          .copyWith(
            primary: data.accent,
            onPrimary: data.onAccent,
            secondary: data.accent,
            onSecondary: data.onAccent,
            error: data.danger,
            onError: data.background,
            surface: data.background,
            onSurface: data.foreground,
          ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      scaffoldBackgroundColor: data.background,
      // A route pushed from under it changes screens as a terminal does: a
      // cut, then the new screen faded up in place.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: termPageTransitions,
      ),
      canvasColor: data.background,
      // Every Material text slot is the grid's words, so a Material surface
      // inside (a text field's, a route's) keeps the face and the cell.
      textTheme: TextTheme(
        displayLarge: words,
        displayMedium: words,
        displaySmall: words,
        headlineLarge: words,
        headlineMedium: words,
        headlineSmall: words,
        titleLarge: words,
        titleMedium: words,
        titleSmall: words,
        bodyLarge: words,
        bodyMedium: words,
        bodySmall: words,
        labelLarge: words,
        labelMedium: words,
        labelSmall: words,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: data.cursorColor,
        selectionColor: data.accent.withValues(alpha: 0.35),
        selectionHandleColor: data.accent,
      ),
    );
    Widget under = child;
    // The text field underneath is Material's: under an app that gives no
    // Material words (a WidgetsApp, or Material from another library), it
    // takes English ones.
    if (Localizations.maybeLocaleOf(context) != null &&
        Localizations.of<MaterialLocalizations>(
              context,
              MaterialLocalizations,
            ) ==
            null) {
      // Localizations sets the direction from the locale; the direction
      // the app gave (an explicit Directionality) stands under it again.
      final direction = Directionality.maybeOf(context);
      under = Localizations.override(
        context: context,
        delegates: const [DefaultMaterialLocalizations.delegate],
        child: direction == null
            ? under
            : Directionality(textDirection: direction, child: under),
      );
    }
    Widget result = _TermFonts(
      data: data,
      child: Theme(
        data: material,
        child: RawTapTargetScope(
          targets:
              data.tapTargets ??
              RawTapTargets(
                touch: Size.square(data.grid.lines(2)),
                pointer: Size.square(data.grid.lines(1)),
              ),
          child: RawSpacingScope(
            spacing: const RawSpacing(grid: 3),
            child: DefaultTextStyle(
              style: data.textStyle,
              child: DefaultSelectionStyle(
                cursorColor: data.cursorColor,
                selectionColor: data.accent.withValues(alpha: 0.35),
                // Words of one brightness on the other's ground would not
                // read: a theme that crosses over brings its own ground.
                child: around != null && around.brightness != data.brightness
                    ? ColoredBox(color: data.background, child: under)
                    : under,
              ),
            ),
          ),
        ),
      ),
    );
    if (scaler != null && factor != 1) {
      final scaled = result;
      result = Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(factor)),
          child: scaled,
        ),
      );
    }
    return result;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<TermThemeData>('data', data));
  }
}

/// A [TermTheme] that blends to a new [data] over [duration] (a preset
/// switch, light to dark), as Material's `AnimatedTheme` does. The font and
/// the box set change half way; under Reduce Motion it cuts.
///
/// ```dart
/// AnimatedTermTheme(
///   data: dark ? TermThemeData.dark() : TermThemeData.light(),
///   child: child,
/// )
/// ```
class AnimatedTermTheme extends ImplicitlyAnimatedWidget {
  /// [data] over [child], blended from the last one.
  const AnimatedTermTheme({
    super.key,
    required this.data,
    required this.child,
    super.duration = const Duration(milliseconds: 200),
    super.curve = Curves.linear,
    super.onEnd,
  });

  /// The theme it blends to.
  final TermThemeData data;

  /// What wears it.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedTermTheme> createState() =>
      _AnimatedTermThemeState();
}

class _AnimatedTermThemeState
    extends AnimatedWidgetBaseState<AnimatedTermTheme> {
  _TermThemeTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => _TermThemeTween(begin: value as TermThemeData),
    ) as _TermThemeTween?;
  }

  @override
  Widget build(BuildContext context) {
    final still = RawMotionPolicy.of(context).reduceMotion;
    return TermTheme(
      data: still ? widget.data : _data!.evaluate(animation),
      child: widget.child,
    );
  }
}

class _TermThemeTween extends Tween<TermThemeData> {
  _TermThemeTween({super.begin});

  @override
  TermThemeData lerp(double t) => TermThemeData.lerp(begin!, end!, t);
}

/// The theme and the grid at a [BuildContext].
extension TermGridContext on BuildContext {
  /// The theme in force ([TermTheme.of]).
  TermThemeData get termTheme => TermTheme.of(this);

  /// The theme's glyphs: `TermTheme.of(context).glyphs`.
  TermGlyphs get termGlyphs => TermTheme.of(this).glyphs;

  /// The cell grid in force: the theme's, grown by the reader's text scale.
  TermGrid get termGrid => TermGrid.of(this, TermTheme.of(this).grid);

  /// The motion policy in force (Reduce Motion critically damps every
  /// spring and stops what blinks).
  RawMotionPolicy get termMotion => RawMotionPolicy.of(this);
}
