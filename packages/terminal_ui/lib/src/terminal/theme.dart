/// Terminal's theme.
library;

import 'package:flutter/foundation.dart';
// One line, so a tool that copies this file into an app and reads its
// imports a line at a time keeps it whole.
// dart format off
// dart format on
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'grid.dart';
import 'page_pattern.dart';
import 'palette.dart';
import 'style.dart';
import 'box_set.dart';
import 'brackets.dart';
import 'crt.dart';
import 'glyphs.dart';
import 'cursor.dart';
import 'progress_glyphs.dart';
import 'component_themes.dart';
import 'device.dart';

/// One of the sixteen colours of a [TermPalette], for the `accentSlot` of
/// [TermThemeData.from].
enum TermAnsi {
  /// Colour 0.
  black,

  /// Colour 1.
  red,

  /// Colour 2.
  green,

  /// Colour 3.
  yellow,

  /// Colour 4.
  blue,

  /// Colour 5.
  magenta,

  /// Colour 6.
  cyan,

  /// Colour 7.
  white,

  /// Colour 8.
  brightBlack,

  /// Colour 9.
  brightRed,

  /// Colour 10.
  brightGreen,

  /// Colour 11.
  brightYellow,

  /// Colour 12.
  brightBlue,

  /// Colour 13.
  brightMagenta,

  /// Colour 14.
  brightCyan,

  /// Colour 15.
  brightWhite;

  /// This colour in [palette].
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

/// Terminal's theme: its colours, font, grid, lines and the styles of its
/// components.
///
/// [TermThemeData.dark] and [TermThemeData.light] are Terminal's own.
/// [TermThemeData.fromPalette] makes one with an accent colour of your own, and
/// [TermThemeData.from] one with all sixteen colours. In a widget, read it with
/// `context.termTheme`.
///
/// ```dart
/// final theme = TermThemeData.from(
///   TermPalette.dark,
///   accent: const Color(0xFF34C77B),
/// ).copyWith(
///   filledButtonStyle: TermStyle(
///     textStyle: WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w700)),
///   ),
/// );
/// ```
@immutable
class TermThemeData with Diagnosticable {
  /// A theme with every colour given.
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
    this.device,
    TermGrid grid = const TermGrid(),
    this.font = TermFont.jetBrainsMono,
    this.box = TermBoxSet.light,
    this.brackets = TermBracketSet.standard,
    this.cursor = TermCursor.block,
    this.spinner = TermSpinnerFrames.braille,
    this.bars = TermBarGlyphs.blocks,
    this.crt = TermCrt.off,
    this.pagePattern = TermPagePattern.none,
    this.glyphs = TermGlyphs.standard,
    this.motion = TermMotion.standard,
    this.extensions = RawThemeExtensions.empty,
    this.components = const TermComponentThemes(),
  }) : // The public names read past the fields: grid reads the font, the
       // two dim inks fall back to dim.
       // ignore: prefer_initializing_formals
       _grid = grid,
       // ignore: prefer_initializing_formals
       _dimOnShade = dimOnShade,
       // ignore: prefer_initializing_formals
       _dimOnFill = dimOnFill;

  /// A theme with the colours of [palette].
  ///
  /// The accent colour is [accent], or the palette's colour [accentSlot]. Green
  /// stands for success, red for errors, yellow for warnings and blue for
  /// information.
  factory TermThemeData.from(
    TermPalette palette, {
    Brightness brightness = Brightness.dark,
    TermAnsi accentSlot = TermAnsi.cyan,
    Color? accent,
    TermGrid grid = const TermGrid(),
    TermFont font = TermFont.jetBrainsMono,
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
    if (palette == TermPalette.dark) {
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
      font: font,
      box: box,
      brackets: brackets,
    );
  }

  /// The dark theme.
  factory TermThemeData.dark({
    TermAnsi accentSlot = TermAnsi.cyan,
    Color? accent,
    TermGrid grid = const TermGrid(),
    TermFont font = TermFont.jetBrainsMono,
    TermBoxSet box = TermBoxSet.light,
    TermBracketSet brackets = TermBracketSet.standard,
  }) => TermThemeData.from(
    TermPalette.dark,
    accentSlot: accentSlot,
    accent: accent,
    grid: grid,
    font: font,
    box: box,
    brackets: brackets,
  );

  /// The light theme.
  factory TermThemeData.light({
    TermAnsi accentSlot = TermAnsi.cyan,
    Color? accent,
    TermGrid grid = const TermGrid(),
    TermFont font = TermFont.jetBrainsMono,
    TermBoxSet box = TermBoxSet.light,
    TermBracketSet brackets = TermBracketSet.standard,
  }) => TermThemeData.from(
    TermPalette.paper,
    brightness: Brightness.light,
    accentSlot: accentSlot,
    accent: accent,
    grid: grid,
    font: font,
    box: box,
    brackets: brackets,
  );

  /// Terminal's own palette, for a list of palettes to choose from.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'standard',
    label: 'standard',
    swatches: [Color(0xFF0B6870), Color(0xFFF6F3EB)],
    darkSwatches: [Color(0xFF6CCFD8), Color(0xFF0E1013)],
  );

  /// The theme with the first colour of [palette] as its accent colour.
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
      brightness == Brightness.dark ? TermPalette.dark : TermPalette.paper,
      brightness: brightness,
      accent: swatches.first,
    );
  }

  // The surface of a palette Terminal didn't design: a step off the ground
  // toward the words.
  static Color _surfaceOf(TermPalette palette, {required bool dark}) =>
      Color.lerp(palette.background, palette.foreground, dark ? 0.05 : 0.06)!;

  /// [TermThemeData.light] or [TermThemeData.dark].
  factory TermThemeData.of(Brightness brightness) =>
      brightness == Brightness.dark
      ? TermThemeData.dark()
      : TermThemeData.light();

  /// Whether it is a light or a dark theme.
  final Brightness brightness;

  /// The sixteen colours, for text of your own such as a log.
  final TermPalette palette;

  /// The background of a page.
  final Color background;

  /// The background of what is over the page, such as a dialog, a menu or a
  /// toast.
  final Color surface;

  /// The text.
  final Color foreground;

  /// Secondary text.
  final Color dim;

  /// Borders, lines and brackets.
  final Color rule;

  /// The accent colour: the main button, links, the cursor and the focus.
  final Color accent;

  /// Text on [accent].
  final Color onAccent;

  /// Secondary text on a row that is selected; [dim] if you give none.
  Color get dimOnShade => _dimOnShade ?? dim;
  final Color? _dimOnShade;

  /// The label of a disabled filled button; [dim] if you give none.
  Color get dimOnFill => _dimOnFill ?? dim;
  final Color? _dimOnFill;

  /// The least size of what can be pressed; null takes Terminal's, which is two
  /// lines for a finger and one for a mouse.
  final RawTapTargets? tapTargets;

  /// The device that the components are made for: [TermDevice.desktop] or
  /// [TermDevice.mobile]. When null, it is the one that the app runs on.
  final TermDevice? device;

  /// Success.
  final Color success;

  /// An error, or an action that deletes something.
  final Color danger;

  /// A warning, or something that is going on.
  final Color warning;

  /// Information.
  final Color info;

  final TermGrid _grid;

  /// The grid at the normal text size. In a widget, use `context.termGrid`.
  TermGrid get grid => _grid.forFont(font);

  /// The font of all text.
  final TermFont font;

  /// How borders and lines are drawn.
  final TermBoxSet box;

  /// How thick a line is at the normal text size.
  double get strokeWidth => box.weight;

  /// The brackets around controls.
  final TermBracketSet brackets;

  /// The cursor.
  final TermCursor cursor;

  /// The colour of the cursor.
  Color get cursorColor => cursor.color ?? accent;

  /// The characters of a [TermSpinner].
  final TermSpinnerFrames spinner;

  /// The characters of progress bars and meters.
  final TermBarGlyphs bars;

  /// The effects of an old screen over the whole app; none by default.
  final TermCrt crt;

  /// Bars across the background of a page; none by default.
  final TermPagePattern pagePattern;

  /// The characters that stand for icons.
  final TermGlyphs glyphs;

  /// The animations.
  final TermMotion motion;

  /// Values of your own, which you read by their type with [extension].
  final RawThemeExtensions extensions;

  /// The one of [extensions] with the type [T]; null if there is none.
  T? extension<T>() => extensions.get<T>();

  /// The styles of all components.
  final TermComponentThemes components;

  /// The text style of everything; the others only change its weight, colour or
  /// size.
  TextStyle get textStyle {
    // The family and its fallbacks as Flutter registers them, and no `package:`
    // on the styles: a style keeps its package under another (TextStyle.merge),
    // which would put it before an app's own family.
    final names = TextStyle(
      fontFamily: font.family,
      package: font.package,
      fontFamilyFallback: font.fallback,
    );
    return TextStyle(
      fontFamily: names.fontFamily,
      fontFamilyFallback: rawWithKeySigns(names.fontFamilyFallback),
      fontSize: grid.fontSize,
      height: grid.heightFactor,
      leadingDistribution: TextLeadingDistribution.even,
      letterSpacing: 0,
      fontWeight: FontWeight.w400,
      color: foreground,
      decoration: TextDecoration.none,
    );
  }

  /// Bold text, such as a title.
  TextStyle get boldStyle => textStyle.copyWith(fontWeight: FontWeight.w700);

  /// Secondary text.
  TextStyle get dimStyle => textStyle.copyWith(color: dim);

  /// Text of twice the size, for the main number or title of a page.
  TextStyle get displayStyle => textStyle.copyWith(
    fontSize: grid.fontSize * 2,
    fontWeight: FontWeight.w700,
  );

  /// A copy with the given values replaced.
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
    TermDevice? device,
    TermGrid? grid,
    TermFont? font,
    TermBoxSet? box,
    TermBracketSet? brackets,
    TermCursor? cursor,
    TermSpinnerFrames? spinner,
    TermBarGlyphs? bars,
    TermCrt? crt,
    TermPagePattern? pagePattern,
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
    TermStyle? animatedRowsStyle,
    TermStyle? arrivingTextStyle,
    TermStyle? codeBlockStyle,
    TermStyle? counterStyle,
    TermStyle? followEndStyle,
    TermStyle? soundBarsStyle,
    TermStyle? swapStyle,
    TermStyle? workMarkStyle,
    TermStyle? confirmStyle,
    TermStyle? mentionsStyle,
    TermStyle? imageViewerStyle,
    TermStyle? boardStyle,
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
    device: device ?? this.device,
    grid: grid ?? _grid,
    font: font ?? this.font,
    box: box ?? this.box,
    brackets: brackets ?? this.brackets,
    cursor: cursor ?? this.cursor,
    spinner: spinner ?? this.spinner,
    bars: bars ?? this.bars,
    crt: crt ?? this.crt,
    pagePattern: pagePattern ?? this.pagePattern,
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
      animatedRows: animatedRowsStyle,
      arrivingText: arrivingTextStyle,
      codeBlock: codeBlockStyle,
      counter: counterStyle,
      followEnd: followEndStyle,
      soundBars: soundBarsStyle,
      swap: swapStyle,
      workMark: workMarkStyle,
      confirm: confirmStyle,
      mentions: mentionsStyle,
      imageViewer: imageViewerStyle,
      board: boardStyle,
      chart: chartStyle,
    ),
  );

  /// Between [a] and [b] at [t].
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
      device: t < 0.5 ? a.device : b.device,
      grid: TermGrid.lerp(a._grid, b._grid, t),
      font: t < 0.5 ? a.font : b.font,
      box: t < 0.5 ? a.box : b.box,
      brackets: t < 0.5 ? a.brackets : b.brackets,
      cursor: t < 0.5 ? a.cursor : b.cursor,
      spinner: t < 0.5 ? a.spinner : b.spinner,
      bars: t < 0.5 ? a.bars : b.bars,
      crt: TermCrt.lerp(a.crt, b.crt, t),
      pagePattern: TermPagePattern.lerp(a.pagePattern, b.pagePattern, t),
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
      other.device == device &&
      other._grid == _grid &&
      other.font == font &&
      other.box == box &&
      other.brackets == brackets &&
      other.cursor == cursor &&
      other.spinner == spinner &&
      other.bars == bars &&
      other.crt == crt &&
      other.pagePattern == pagePattern &&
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
    device,
    _grid,
    font,
    box,
    brackets,
    cursor,
    spinner,
    bars,
    crt,
    pagePattern,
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
      ..add(EnumProperty<TermDevice>('device', device, defaultValue: null))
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
        DiagnosticsProperty<TermPagePattern>(
          'pagePattern',
          pagePattern,
          defaultValue: TermPagePattern.none,
        ),
      )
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

/// The animations of Terminal's components; it is [TermThemeData.motion].
///
/// They stop by themselves where the device asks for less motion.
///
/// ```dart
/// TermThemeData.dark().copyWith(
///   motion: TermMotion.standard.copyWith(screen: Duration.zero),
/// )
/// ```
@immutable
class TermMotion with Diagnosticable {
  /// Terminal's animations, with the given ones replaced.
  const TermMotion({
    this.press = (dampingRatio: 1, stiffness: 2200),
    this.move = (dampingRatio: 0.9, stiffness: 1600),
    this.reveal = (dampingRatio: 1, stiffness: 2200),
    this.screen = const Duration(milliseconds: 120),
    this.surface = (dampingRatio: 1, stiffness: 5900),
    this.caretHalfPeriod = const Duration(milliseconds: 530),
  });

  /// Terminal's animations.
  static const TermMotion standard = TermMotion();

  /// A press.
  final ({double dampingRatio, double stiffness}) press;

  /// A control that takes the focus, and what moves in a control, such as the
  /// knob of a switch.
  final ({double dampingRatio, double stiffness}) move;

  /// A menu that opens.
  final ({double dampingRatio, double stiffness}) reveal;

  /// How long a page, a dialog or a toast takes to appear.
  final Duration screen;

  /// A dialog or a sheet that opens or closes.
  final ({double dampingRatio, double stiffness}) surface;

  /// How long the cursor is on, and then off; a [TermCursor.blink] replaces it.
  final Duration caretHalfPeriod;

  /// A copy with the given values replaced.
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

class _TermScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _TermScope({required this.data, required super.child});

  final TermThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _TermScope(data: data, child: child);

  @override
  bool updateShouldNotify(_TermScope oldWidget) => oldWidget.data != data;
}

/// Gives its [child] a theme. [TermApp] and [TermHost] have one already.
///
/// Elsewhere put it into the app's `builder`, so that dialogs and other pages
/// have it too.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) =>
///       TermTheme(data: TermThemeData.dark(), child: child!),
///   home: const Home(),
/// )
/// ```
class TermTheme extends StatelessWidget {
  /// Gives [child] the theme [data].
  const TermTheme({super.key, required this.data, required this.child});

  /// The theme.
  final TermThemeData data;

  /// What gets the theme.
  final Widget child;

  static final TermThemeData _fallbackDark = TermThemeData.dark();

  /// The theme at [context]; Terminal's dark one if there is none.
  static TermThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallbackDark;

  /// The theme at [context]; null if there is none.
  static TermThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TermScope>()?.data;

  @override
  Widget build(BuildContext context) {
    final given = child;
    // The text scale alone: a resize or a keyboard rebuilds none of it.
    final scaler = MediaQuery.maybeTextScalerOf(context);
    final around = maybeOf(context);
    final base = data.grid.fontSize;
    // The reader's text scale at the one size Terminal sets, applied to
    // everything below as one factor, so a word, its cell and its line
    // grow together and the lattice holds.
    final factor = scaler == null ? 1.0 : scaler.scale(base) / base;
    final targets =
        data.tapTargets ??
        RawTapTargets(
          touch: Size.square(data.grid.lines(2)),
          pointer: Size.square(data.grid.lines(1)),
        );
    Widget result = _TermScope(
      data: data,
      child: RawTapTargetScope(
        // What is made for a finger is as large to press with a mouse.
        targets: data.device == TermDevice.mobile
            ? targets.copyWith(pointer: targets.touch)
            : targets,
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
                  ? ColoredBox(color: data.background, child: given)
                  : given,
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

/// A [TermTheme] that animates to a new [data].
///
/// ```dart
/// AnimatedTermTheme(
///   data: dark ? TermThemeData.dark() : TermThemeData.light(),
///   child: child,
/// )
/// ```
class AnimatedTermTheme extends ImplicitlyAnimatedWidget {
  /// Gives [child] the theme [data], with an animation when it changes.
  const AnimatedTermTheme({
    super.key,
    required this.data,
    required this.child,
    super.duration = const Duration(milliseconds: 200),
    super.curve = Curves.linear,
    super.onEnd,
  });

  /// The theme.
  final TermThemeData data;

  /// What gets the theme.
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

/// Short ways to the theme from a [BuildContext].
extension TermGridContext on BuildContext {
  /// The theme.
  TermThemeData get termTheme => TermTheme.of(this);

  /// The characters that stand for icons.
  TermGlyphs get termGlyphs => TermTheme.of(this).glyphs;

  /// The grid at the device's text size.
  TermGrid get termGrid => TermGrid.of(this, TermTheme.of(this).grid);

  /// Whether the device asks for less motion, and what that does to an
  /// animation.
  RawMotionPolicy get termMotion => RawMotionPolicy.of(this);
}
