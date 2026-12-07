/// Sketch's theme: its paper and colours, its two hands, its measures, its
/// motion, its pencil (the shape scheme and how rough the line runs), and
/// the [SketchTheme] every app installs once in its `builder:`.
library;

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'effects.dart';
import 'icons.dart' show SketchGlyph;
import 'parts/fonts.dart';
import 'page_transitions.dart';
import 'paper.dart';
import 'pen.dart';
import 'shadow.dart';

/// How one part of Sketch looks, as Material's `ButtonStyle` is: every slot a
/// `WidgetStateProperty`, read from a part's `style:` first, then from its
/// component theme on [SketchThemeData], then from the look's own default.
/// [RawStyle.backgroundColor] is the paper inside the line, [RawStyle.sideColor] the
/// line's colour, [RawStyle.foregroundColor] the text.
///
/// ```dart
/// final wide = SketchStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
///
/// {@category Theme}
typedef SketchStyle = RawStyle;

/// How tight Sketch's controls stand: ui_core's [RawDensity] under Sketch's
/// name. [RawDensity.standard] (a 44 px key), [RawDensity.comfortable] (40)
/// or [RawDensity.compact] (36). A control's tap target stays at the minimum
/// whatever the density.
///
/// {@category Theme}
typedef SketchDensity = RawDensity;

/// Sketch's paper and colours for one appearance.
///
/// In light mode: warm paper, a graphite pencil for every line, one accent colour (the
/// accent) for the main action, the focus scribble and what is chosen. In
/// dark mode: soft dark paper under a lamp, pale pencil lines, a light accent.
/// Night is designed, not inverted: its paper is warm grey, never black,
/// and its accents are re-mixed to read on it.
///
/// [SketchColors.light] and [SketchColors.dark] are Sketch's own colours (a
/// blue one); an app's own palette starts from either with [copyWith].
///
/// ```dart
/// final night = SketchColors.dark.copyWith(accent: const Color(0xFF6FD1C4), onAccent: const Color(0xFF07211E));
/// ```
///
/// {@category Theme}
@immutable
class SketchColors with Diagnosticable {
  /// Every colour given.
  const SketchColors({
    required this.brightness,
    required this.paper,
    required this.surface,
    required this.raised,
    required this.sunk,
    required this.hairline,
    required this.pencil,
    Color? text,
    @Deprecated('Use text. This was deprecated in sketch_ui 4.1.0.') Color? ink,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in sketch_ui 4.1.0.')
    Color? inkMuted,
    Color? disabledLine,
    @Deprecated('Use disabledLine. This was deprecated in sketch_ui 4.1.0.')
    Color? inkFaint,
    Color? disabledText,
    @Deprecated('Use disabledText. This was deprecated in sketch_ui 4.1.0.')
    Color? inkDisabled,
    required this.disabledFill,
    required this.scrim,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.info,
  }) : assert(
         disabledText != null || inkDisabled != null,
         'disabledText is required',
       ),
       disabledText = (disabledText ?? inkDisabled) as Color,
       assert(
         disabledLine != null || inkFaint != null,
         'disabledLine is required',
       ),
       disabledLine = (disabledLine ?? inkFaint) as Color,
       assert(textMuted != null || inkMuted != null, 'textMuted is required'),
       textMuted = (textMuted ?? inkMuted) as Color,
       assert(text != null || ink != null, 'text is required'),
       text = (text ?? ink) as Color;

  /// Light or dark.
  final Brightness brightness;

  /// The page's paper.
  final Color paper;

  /// A sheet laid on the paper: a card, a side column, a bar.
  final Color surface;

  /// The brightest sheet: a switch's thumb, a menu.
  final Color raised;

  /// Paper pressed in: a field's minimum, a segmented row's track.
  final Color sunk;

  /// The light hairline between rows and under tabs, drawn by hand: data
  /// stays neat.
  final Color hairline;

  /// The pencil: every drawn outline at rest.
  final Color pencil;

  /// The text.
  final Color text;

  /// The words.
  @Deprecated('Use text. This was deprecated in sketch_ui 4.1.0.')
  Color get ink => text;

  /// Words that step back: a row's second line, a section's name.
  final Color textMuted;

  /// Words that step back: a row's second line, a section's name.
  @Deprecated('Use textMuted. This was deprecated in sketch_ui 4.1.0.')
  Color get inkMuted => textMuted;

  /// The line of a part that is off: under its text, as faint as a
  /// pencil line held back.
  final Color disabledLine;

  /// The line of a part that is off: under its words, as faint as a
  /// pencil line held back.
  @Deprecated('Use disabledLine. This was deprecated in sketch_ui 4.1.0.')
  Color get inkFaint => disabledLine;

  /// Words and marks of a part that is off, on [disabledFill] and on every
  /// paper: the state told by the muted fill and the single faint line.
  final Color disabledText;

  /// Words and marks of a part that is off, on [disabledFill] and on every
  /// paper: the state told by the muted fill and the single faint line.
  @Deprecated('Use disabledText. This was deprecated in sketch_ui 4.1.0.')
  Color get inkDisabled => disabledText;

  /// The paper inside a part that is off.
  final Color disabledFill;

  /// What dims the page under a dialog or a sheet.
  final Color scrim;

  /// The one accent colour: the main action, the focus scribble, what is chosen.
  final Color accent;

  /// Text on the accent.
  final Color onAccent;

  /// Done, saved, read.
  final Color success;

  /// Needs a look.
  final Color warning;

  /// A loss, an error.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// A note, for information.
  final Color info;

  /// The accent under a finger: darker in light mode, toward [onAccent] in dark mode.
  Color get accentPressed => brightness == Brightness.light
      ? Color.lerp(accent, const Color(0xFF000000), 0.38)!
      : Color.lerp(accent, onAccent, 0.28)!;

  /// [danger] under a finger.
  Color get dangerPressed => brightness == Brightness.light
      ? Color.lerp(danger, const Color(0xFF000000), 0.3)!
      : Color.lerp(danger, onDanger, 0.28)!;

  /// The accent under a pointer: halfway to [accentPressed].
  Color get accentHovered => mix(accentPressed, 0.5, accent);

  /// [danger] under a pointer: halfway to [dangerPressed].
  Color get dangerHovered => mix(dangerPressed, 0.5, danger);

  /// The same as [hoverOverlay].
  @Deprecated('Use hoverOverlay. This was deprecated in sketch_ui 4.1.0.')
  Color get hoverWash => hoverOverlay;

  /// The faint graphite overlay under a pointer: under 3:1 on purpose, as a
  /// state layer is; the part's own line still marks it.
  Color get hoverOverlay => pencil.withValues(alpha: 0.07);

  /// The same as [pressOverlay].
  @Deprecated('Use pressOverlay. This was deprecated in sketch_ui 4.1.0.')
  Color get pressWash => pressOverlay;

  /// The deeper overlay under a finger.
  Color get pressOverlay => pencil.withValues(alpha: 0.14);

  /// [tone] mixed [share] over [under], as CSS's `color-mix`.
  static Color mix(Color tone, double share, Color under) =>
      Color.lerp(under, tone, share)!;

  /// Sketch's own colours in light mode: warm paper, a graphite pencil, a blue accent.
  /// An app's own palette starts here: [copyWith] the colours it changes.
  ///
  /// ```dart
  /// SketchThemeData(colors: SketchColors.light.copyWith(accent: const Color(0xFF0F766E)))
  /// ```
  static const SketchColors light = _day;

  /// Sketch's own colours in dark mode: soft dark paper, a pale pencil, a light
  /// blue accent.
  ///
  /// ```dart
  /// SketchThemeData(colors: SketchColors.dark.copyWith(accent: const Color(0xFF6FD1C4), onAccent: const Color(0xFF07211E)))
  /// ```
  static const SketchColors dark = _night;

  /// A brand's Sketch: the paper and pencil of the look, the accent colour in
  /// [accent] (text on it in [onAccent], else white or near-black, which
  /// reads better).
  ///
  /// ```dart
  /// SketchColors.from(brightness: Brightness.light, accent: const Color(0xFF0F766E))
  /// ```
  factory SketchColors.from({
    required Brightness brightness,
    Color? accent,
    Color? onAccent,
  }) {
    final base = brightness == Brightness.light ? light : dark;
    if (accent == null) return base;
    final on =
        onAccent ??
        (RawPalette.contrastRatio(const Color(0xFFFFFFFF), accent) >=
                RawPalette.contrastRatio(const Color(0xFF15161A), accent)
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF15161A));
    return base.copyWith(accent: accent, onAccent: on);
  }

  static const _day = SketchColors(
    brightness: Brightness.light,
    paper: Color(0xFFF6F4EE),
    surface: Color(0xFFFCFBF7),
    raised: Color(0xFFFFFFFF),
    sunk: Color(0xFFFBFAF6),
    hairline: Color(0xFFD9D5CB),
    pencil: Color(0xFF625E56),
    text: Color(0xFF202124),
    textMuted: Color(0xFF57544D),
    disabledLine: Color(0xFF9C978C),
    disabledText: Color(0xFF6A6762),
    disabledFill: Color(0xFFEBE8E1),
    scrim: Color(0x661E1C18),
    accent: Color(0xFF2453C0),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF23743E),
    warning: Color(0xFF965700),
    danger: Color(0xFFBF3128),
    onDanger: Color(0xFFFFFFFF),
    info: Color(0xFF0D6F86),
  );

  static const _night = SketchColors(
    brightness: Brightness.dark,
    paper: Color(0xFF1C1D20),
    surface: Color(0xFF222327),
    raised: Color(0xFF292A2F),
    sunk: Color(0xFF1F2023),
    hairline: Color(0xFF3A3B40),
    pencil: Color(0xFFB7B4AC),
    text: Color(0xFFECEBE6),
    textMuted: Color(0xFFAEACA4),
    disabledLine: Color(0xFF6E6D68),
    disabledText: Color(0xFF95948F),
    disabledFill: Color(0xFF2A2B2F),
    scrim: Color(0x99000000),
    accent: Color(0xFF94B5FF),
    onAccent: Color(0xFF0E1424),
    success: Color(0xFF7FD49A),
    warning: Color(0xFFF0C35A),
    danger: Color(0xFFFF8A7A),
    onDanger: Color(0xFF2A0905),
    info: Color(0xFF6FD2E6),
  );

  /// This with the colours given.
  SketchColors copyWith({
    Brightness? brightness,
    Color? paper,
    Color? surface,
    Color? raised,
    Color? sunk,
    Color? hairline,
    Color? pencil,
    Color? text,
    @Deprecated('Use text. This was deprecated in sketch_ui 4.1.0.') Color? ink,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in sketch_ui 4.1.0.')
    Color? inkMuted,
    Color? disabledLine,
    @Deprecated('Use disabledLine. This was deprecated in sketch_ui 4.1.0.')
    Color? inkFaint,
    Color? disabledText,
    @Deprecated('Use disabledText. This was deprecated in sketch_ui 4.1.0.')
    Color? inkDisabled,
    Color? disabledFill,
    Color? scrim,
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? info,
  }) => SketchColors(
    brightness: brightness ?? this.brightness,
    paper: paper ?? this.paper,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    sunk: sunk ?? this.sunk,
    hairline: hairline ?? this.hairline,
    pencil: pencil ?? this.pencil,
    text: text ?? ink ?? this.text,
    textMuted: textMuted ?? inkMuted ?? this.textMuted,
    disabledLine: disabledLine ?? inkFaint ?? this.disabledLine,
    disabledText: disabledText ?? inkDisabled ?? this.disabledText,
    disabledFill: disabledFill ?? this.disabledFill,
    scrim: scrim ?? this.scrim,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    info: info ?? this.info,
  );

  /// Between [a] and [b] at [t].
  static SketchColors lerp(SketchColors a, SketchColors b, double t) {
    if (identical(a, b)) return a;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return SketchColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      paper: l(a.paper, b.paper),
      surface: l(a.surface, b.surface),
      raised: l(a.raised, b.raised),
      sunk: l(a.sunk, b.sunk),
      hairline: l(a.hairline, b.hairline),
      pencil: l(a.pencil, b.pencil),
      text: l(a.text, b.text),
      textMuted: l(a.textMuted, b.textMuted),
      disabledLine: l(a.disabledLine, b.disabledLine),
      disabledText: l(a.disabledText, b.disabledText),
      disabledFill: l(a.disabledFill, b.disabledFill),
      scrim: l(a.scrim, b.scrim),
      accent: l(a.accent, b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      success: l(a.success, b.success),
      warning: l(a.warning, b.warning),
      danger: l(a.danger, b.danger),
      onDanger: l(a.onDanger, b.onDanger),
      info: l(a.info, b.info),
    );
  }

  List<Object> get _props => [
    brightness,
    paper,
    surface,
    raised,
    sunk,
    hairline,
    pencil,
    text,
    textMuted,
    disabledLine,
    disabledText,
    disabledFill,
    scrim,
    accent,
    onAccent,
    success,
    warning,
    danger,
    onDanger,
    info,
  ];

  @override
  bool operator ==(Object other) =>
      other is SketchColors && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('paper', paper))
      ..add(ColorProperty('pencil', pencil))
      ..add(ColorProperty('accent', accent));
  }
}

/// Sketch's type: two hands. [label], [title], [headline], [display],
/// [section] and [labelSmall] are the hand you scan ([handTypeface], Caveat
/// Bold); [body], [bodySmall], [strong] and [figure] the calm hand you read
/// ([typeface], Shantell Sans), [figure] with tabular numbers so columns
/// align.
///
/// ```dart
/// Text('Shelf', style: SketchTheme.of(context).textTheme.headline)
/// ```
///
/// {@category Theme}
@immutable
class SketchTextTheme with Diagnosticable {
  /// Every style given, set in [handTypeface] and [typeface].
  const SketchTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.section,
    required this.label,
    required this.labelSmall,
    required this.body,
    required this.bodySmall,
    required this.strong,
    required this.figure,
    this.handTypeface = caveat,
    this.typeface = shantellSans,
  });

  /// Sketch's hand for the text you scan: Caveat Bold, bundled, falling
  /// back to [shantellSans] and then Noto Sans Arabic for the letters it
  /// lacks.
  static const RawTypeface caveat = RawTypeface(
    family: sketchHandFamily,
    package: sketchFontPackage,
    fallback: [_shantellName, _arabicName],
    capHeight: sketchHandCapHeightFactor,
  );

  /// Sketch's hand for the text you read: Shantell Sans at its calm
  /// instance, bundled, falling back to Noto Sans Arabic.
  static const RawTypeface shantellSans = RawTypeface(
    family: sketchTextFamily,
    package: sketchFontPackage,
    fallback: [_arabicName],
    capHeight: sketchTextCapHeightFactor,
  );

  static const String _shantellName = sketchFontPackage == null
      ? sketchTextFamily
      : 'packages/$sketchFontPackage/$sketchTextFamily';
  static const String _arabicName = sketchFontPackage == null
      ? sketchArabicFamily
      : 'packages/$sketchFontPackage/$sketchArabicFamily';

  /// The look's two hands in [colors]: [caveat] and [shantellSans], or an
  /// app's own [typeface] for reading and [handTypeface] for scanning. Each
  /// is set apart: [typeface] alone changes the text to read and keeps
  /// Caveat on the labels, which are the look's hand (Caveat then falls back
  /// to the app's typeface). [fontFamilyFallback] (as a `TextStyle` names the
  /// surfaces) follows both hands after their own fallbacks, for the scripts
  /// neither draws (Chinese, Japanese, Thai...). A label is set
  /// [handSizeAdjust] times its nominal size: 1.325 for Caveat, whose
  /// x-height is small, 1 for another surface. A surface's capitals centre by its
  /// [RawTypeface.capHeight].
  ///
  /// ```dart
  /// SketchTextTheme.from(SketchColors.light, typeface: const RawTypeface(family: 'Inter', capHeight: 0.728))
  /// ```
  factory SketchTextTheme.from(
    SketchColors colors, {
    RawTypeface? typeface,
    RawTypeface? handTypeface,
    List<String> fontFamilyFallback = const [],
    double? handSizeAdjust,
  }) {
    final reading = typeface ?? shantellSans;
    // Caveat falls back to the reading face for what it lacks (Vietnamese's
    // stacked marks), then to what the reading face falls back to.
    final scanning =
        handTypeface ??
        (typeface == null
            ? caveat
            : RawTypeface(
                family: caveat.family,
                package: caveat.package,
                fallback: [?reading.fontFamily, ...reading.fallback],
                capHeight: caveat.capHeight,
              ));
    RawTypeface also(RawTypeface face) => fontFamilyFallback.isEmpty
        ? face
        : RawTypeface(
            family: face.family,
            package: face.package,
            fallback: [...face.fallback, ...fontFamilyFallback],
            capHeight: face.capHeight,
          );
    final text = also(reading);
    final hand = also(scanning);
    final adjust =
        handSizeAdjust ?? (handTypeface == null ? sketchHandSizeAdjust : 1.0);
    TextStyle scan(double size, double line, Color color) => TextStyle(
      fontFamily: hand.fontFamily,
      fontFamilyFallback: hand.fallback.isEmpty ? null : hand.fallback,
      fontSize: (size * adjust * 2).roundToDouble() / 2,
      height: line / (size * adjust),
      fontWeight: FontWeight.w700,
      letterSpacing: 0.1,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
    TextStyle read(
      double size,
      double line,
      Color color, [
      FontWeight w = FontWeight.w400,
    ]) => TextStyle(
      fontFamily: text.fontFamily,
      fontFamilyFallback: text.fallback.isEmpty ? null : text.fallback,
      fontSize: size,
      height: line / size,
      fontWeight: w,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
    return SketchTextTheme(
      display: scan(32, 48, colors.text),
      headline: scan(24, 36, colors.text),
      title: scan(20, 30, colors.text),
      section: scan(17, 26, colors.textMuted),
      label: scan(15, 24, colors.text),
      labelSmall: scan(12.5, 20, colors.text),
      body: read(16, 24, colors.text),
      bodySmall: read(14, 20, colors.textMuted),
      strong: read(16, 24, colors.text, FontWeight.w700),
      figure: read(
        16,
        24,
        colors.text,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      handTypeface: hand,
      typeface: text,
    );
  }

  /// An overview's one big line.
  final TextStyle display;

  /// A page's name.
  final TextStyle headline;

  /// A card's, a dialog's or a top bar's name.
  final TextStyle title;

  /// A section's name over a group of rows, in the muted text colour.
  final TextStyle section;

  /// A key's, a tab's, a place's or a field's text.
  final TextStyle label;

  /// A tag's or a phone bar's place's text.
  final TextStyle labelSmall;

  /// Words to read.
  final TextStyle body;

  /// A second line, help under a field, in the muted text colour.
  final TextStyle bodySmall;

  /// Words to read, bold.
  final TextStyle strong;

  /// Numbers, tabular, so columns align.
  final TextStyle figure;

  /// The hand the text you scan are set in ([caveat] by default): its
  /// family, fallbacks and cap height.
  final RawTypeface handTypeface;

  /// The hand the text you read are set in ([shantellSans] by default).
  final RawTypeface typeface;

  /// The scanning hand's capitals over its size, for `RawCapCenter`: its
  /// typeface's cap height, else 0.7.
  double get handCapHeightFactor =>
      handTypeface.capHeight ?? sketchTextCapHeightFactor;

  /// The reading hand's capitals over its size: its typeface's cap height,
  /// else 0.7.
  double get textCapHeightFactor =>
      typeface.capHeight ?? sketchTextCapHeightFactor;

  /// The two hands, each with the capitals it centres by: the surfaces
  /// [SketchTheme] lists in its `RawTypefaceScope`, so a label in either
  /// centres as Sketch measured it.
  List<RawTypeface> get typefaces => [handTypeface, typeface];

  /// Between [a] and [b] at [t]; a surface does not blend.
  static SketchTextTheme lerp(SketchTextTheme a, SketchTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle l(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return SketchTextTheme(
      display: l(a.display, b.display),
      headline: l(a.headline, b.headline),
      title: l(a.title, b.title),
      section: l(a.section, b.section),
      label: l(a.label, b.label),
      labelSmall: l(a.labelSmall, b.labelSmall),
      body: l(a.body, b.body),
      bodySmall: l(a.bodySmall, b.bodySmall),
      strong: l(a.strong, b.strong),
      figure: l(a.figure, b.figure),
      handTypeface: RawTypeface.lerp(a.handTypeface, b.handTypeface, t),
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
    );
  }

  List<Object> get _props => [
    display,
    headline,
    title,
    section,
    label,
    labelSmall,
    body,
    bodySmall,
    strong,
    figure,
    handTypeface,
    typeface,
  ];

  @override
  bool operator ==(Object other) =>
      other is SketchTextTheme && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('handTypeface', handTypeface))
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface));
  }
}

/// Sketch's spacing, on a 4 px grid: [tight] 4, [small] 8, [medium] 12,
/// [regular] 16, [large] 24, [huge] 32 and [section] 48.
///
/// Where Sketch's own pages use each: [tight] between a glyph and its text
/// and between the swatches of a palette; [small] between a field's label
/// and its box, and between the lines of a footer's keys when they wrap;
/// [medium] between keys side by side, such as a [SketchScreen.footer]'s;
/// [regular] round a group's rows and a phone's page margin; [large]
/// between a form's fields and over a page's body; [huge] under a scrolling
/// page's body and between columns side by side on a desk; [section]
/// between a page's sections. [pageMargin] gives a page's margin for its
/// window.
///
/// {@category Theme}
abstract final class SketchSpacing {
  /// 4.
  static const double tight = 4;

  /// 8.
  static const double small = 8;

  /// 12.
  static const double medium = 12;

  /// 16.
  static const double regular = 16;

  /// 24.
  static const double large = 24;

  /// 32.
  static const double huge = 32;

  /// 48.
  static const double section = 48;

  /// A page's margin for a window [width] wide: 16 on a phone, 24 on a
  /// tablet, 32 on a desk.
  static double pageMargin(double width) => width < 600
      ? regular
      : width < 1024
      ? large
      : huge;
}

/// Sketch's measures: its parts' heights and sizes, each replaceable on
/// [SketchThemeData.metrics] ([standard] by default), and the pencil's scale
/// (static: [SketchEffects.wobble] and [SketchEffects.overshoot] multiply it).
///
/// ```dart
/// SketchThemeData.light().copyWith(metrics: SketchMetrics.standard.copyWith(buttonHeight: 52))
/// ```
///
/// {@category Theme}
@immutable
class SketchMetrics with Diagnosticable {
  /// Sketch's measures, each replaceable.
  const SketchMetrics({
    this.buttonHeight = 44,
    this.smallButtonHeight = 36,
    this.fieldHeight = 48,
    this.tagHeight = 24,
    this.checkSide = 20,
    this.switchSize = const Size(50, 28),
    this.switchThumb = 20,
    this.sliderThumb = 18,
    this.segmentedHeight = 40,
    this.labelInset = 6,
    this.chipHeight = 36,
    this.tabHeight = 48,
    double stateLayerSize = 40,
    @Deprecated('Use stateLayerSize. This was deprecated in sketch_ui 4.1.0.')
    double? stateWash,
  }) : stateLayerSize = stateWash ?? stateLayerSize;

  /// Sketch's own measures.
  static const SketchMetrics standard = SketchMetrics();

  /// The measures of the theme above [context].
  static SketchMetrics of(BuildContext context) =>
      SketchTheme.of(context).metrics;

  /// A key's height at the standard density (44).
  final double buttonHeight;

  /// A small key's (36).
  final double smallButtonHeight;

  /// A field's (48).
  final double fieldHeight;

  /// A tag's (24).
  final double tagHeight;

  /// A checkbox's and a radio's side (20).
  final double checkSide;

  /// A switch's track (50 × 28).
  final Size switchSize;

  /// A switch's thumb (20).
  final double switchThumb;

  /// A slider's thumb (18).
  final double sliderThumb;

  /// A segmented row's height (40).
  final double segmentedHeight;

  /// The least space above and below a key's text inside its surface (a key,
  /// a segment, a chip, a tab, a picker's box), 6: at twice the text the surface
  /// grows round the text instead of touching them.
  final double labelInset;

  /// A chip's height at the standard density (36; its touch target is 48).
  final double chipHeight;

  /// A tab's height (48), as Material's: space for the text, the focus
  /// scribble under them and the chosen tab's double rule, apart.
  final double tabHeight;

  /// The overlay round a small control under a pointer or a finger (40
  /// across), as Material's state layer.
  final double stateLayerSize;

  /// The same as [stateLayerSize].
  @Deprecated('Use stateLayerSize. This was deprecated in sketch_ui 4.1.0.')
  double get stateWash => stateLayerSize;

  /// A copy with the given measures replaced.
  SketchMetrics copyWith({
    double? buttonHeight,
    double? smallButtonHeight,
    double? fieldHeight,
    double? tagHeight,
    double? checkSide,
    Size? switchSize,
    double? switchThumb,
    double? sliderThumb,
    double? segmentedHeight,
    double? labelInset,
    double? chipHeight,
    double? tabHeight,
    double? stateLayerSize,
    @Deprecated('Use stateLayerSize. This was deprecated in sketch_ui 4.1.0.')
    double? stateWash,
  }) => SketchMetrics(
    buttonHeight: buttonHeight ?? this.buttonHeight,
    smallButtonHeight: smallButtonHeight ?? this.smallButtonHeight,
    fieldHeight: fieldHeight ?? this.fieldHeight,
    tagHeight: tagHeight ?? this.tagHeight,
    checkSide: checkSide ?? this.checkSide,
    switchSize: switchSize ?? this.switchSize,
    switchThumb: switchThumb ?? this.switchThumb,
    sliderThumb: sliderThumb ?? this.sliderThumb,
    segmentedHeight: segmentedHeight ?? this.segmentedHeight,
    labelInset: labelInset ?? this.labelInset,
    chipHeight: chipHeight ?? this.chipHeight,
    tabHeight: tabHeight ?? this.tabHeight,
    stateLayerSize: stateLayerSize ?? stateWash ?? this.stateLayerSize,
  );

  /// Between [a] and [b] at [t].
  static SketchMetrics lerp(SketchMetrics a, SketchMetrics b, double t) {
    if (identical(a, b)) return a;
    double l(double x, double y) => x + (y - x) * t;
    return SketchMetrics(
      buttonHeight: l(a.buttonHeight, b.buttonHeight),
      smallButtonHeight: l(a.smallButtonHeight, b.smallButtonHeight),
      fieldHeight: l(a.fieldHeight, b.fieldHeight),
      tagHeight: l(a.tagHeight, b.tagHeight),
      checkSide: l(a.checkSide, b.checkSide),
      switchSize: Size.lerp(a.switchSize, b.switchSize, t)!,
      switchThumb: l(a.switchThumb, b.switchThumb),
      sliderThumb: l(a.sliderThumb, b.sliderThumb),
      segmentedHeight: l(a.segmentedHeight, b.segmentedHeight),
      labelInset: l(a.labelInset, b.labelInset),
      chipHeight: l(a.chipHeight, b.chipHeight),
      tabHeight: l(a.tabHeight, b.tabHeight),
      stateLayerSize: l(a.stateLayerSize, b.stateLayerSize),
    );
  }

  List<Object> get _props => [
    buttonHeight,
    smallButtonHeight,
    fieldHeight,
    tagHeight,
    checkSide,
    switchSize,
    switchThumb,
    sliderThumb,
    segmentedHeight,
    labelInset,
    chipHeight,
    tabHeight,
    stateLayerSize,
  ];

  @override
  bool operator ==(Object other) =>
      other is SketchMetrics && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = standard;
    properties
      ..add(
        DoubleProperty(
          'buttonHeight',
          buttonHeight,
          defaultValue: d.buttonHeight,
        ),
      )
      ..add(
        DoubleProperty(
          'smallButtonHeight',
          smallButtonHeight,
          defaultValue: d.smallButtonHeight,
        ),
      )
      ..add(
        DoubleProperty('fieldHeight', fieldHeight, defaultValue: d.fieldHeight),
      )
      ..add(DoubleProperty('tagHeight', tagHeight, defaultValue: d.tagHeight))
      ..add(DoubleProperty('checkSide', checkSide, defaultValue: d.checkSide))
      ..add(
        DiagnosticsProperty<Size>(
          'switchSize',
          switchSize,
          defaultValue: d.switchSize,
        ),
      )
      ..add(
        DoubleProperty('switchThumb', switchThumb, defaultValue: d.switchThumb),
      )
      ..add(
        DoubleProperty('sliderThumb', sliderThumb, defaultValue: d.sliderThumb),
      )
      ..add(
        DoubleProperty(
          'segmentedHeight',
          segmentedHeight,
          defaultValue: d.segmentedHeight,
        ),
      )
      ..add(
        DoubleProperty('labelInset', labelInset, defaultValue: d.labelInset),
      )
      ..add(
        DoubleProperty('chipHeight', chipHeight, defaultValue: d.chipHeight),
      )
      ..add(DoubleProperty('tabHeight', tabHeight, defaultValue: d.tabHeight))
      ..add(
        DoubleProperty(
          'stateLayerSize',
          stateLayerSize,
          defaultValue: d.stateLayerSize,
        ),
      );
  }

  /// The most a line wobbles at [SketchEffects.wobble] 1, in pixels.
  static const double maxWobble = 2.4;

  /// How much a line wobbles at [SketchEffects.wobble] 1, as a share of its
  /// part's short side: 4%, so a circle stays a circle and a small key a key
  /// ([wobble] lets the smallest parts a little more, so their lines still
  /// read as drawn).
  static const double wobbleShare = 0.04;

  /// How far a line runs past a square corner at [SketchEffects.overshoot]
  /// 1, at most.
  static const double overshoot = 3.4;

  /// The wobble for a part [size] at [share] of the look's
  /// ([SketchEffects.line]): [wobbleShare] of its short side, at most
  /// [maxWobble], times [share]; a small part (a checkbox, a key's cap, a
  /// dot) takes up to 0.9 px, never past 8% of its side, so its lines still
  /// read as drawn.
  static double wobble(Size size, [double share = 1]) {
    final short = size.shortestSide;
    final least = math.min(0.9, 0.08 * short);
    return math.min(maxWobble, math.max(wobbleShare * short, least)) * share;
  }

  /// The overshoot for a part [size] at [share] of the look's
  /// ([SketchEffects.past]): 12% of its short side at most, times [share].
  static double overshootFor(Size size, [double share = 1]) =>
      math.min(overshoot, 0.12 * size.shortestSide) * share;
}

/// Sketch's motion: critically damped springs, calm; nothing bounces. Each
/// is a `RawMotion` on [SketchThemeData.motion] ([standard] by default):
/// a spring, a timed curve, or [RawMotion.none]; [off] stills them all.
/// Reduce Motion stills them whatever is given.
///
/// ```dart
/// SketchThemeData.light().copyWith(motion: SketchMotion.off)
/// ```
///
/// {@category Theme}
@immutable
class SketchMotion with Diagnosticable {
  /// Sketch's springs, each replaceable by any `RawMotion`.
  const SketchMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 1800),
    this.release = const RawMotion.spring(dampingRatio: 1, stiffness: 1600),
    this.state = const RawMotion.spring(dampingRatio: 1, stiffness: 1600),
    this.scribble = const RawMotion.spring(dampingRatio: 1, stiffness: 900),
    this.panel = const RawMotion.spring(dampingRatio: 1, stiffness: 600),
    this.sheet = const RawMotion.spring(dampingRatio: 1, stiffness: 480),
    this.theme = const RawMotion.spring(dampingRatio: 1, stiffness: 400),
  });

  /// Sketch's own motion.
  static const SketchMotion standard = SketchMotion();

  /// No motion: every part lands where it goes at once.
  static const SketchMotion off = SketchMotion(
    press: RawMotion.none,
    release: RawMotion.none,
    state: RawMotion.none,
    scribble: RawMotion.none,
    panel: RawMotion.none,
    sheet: RawMotion.none,
    theme: RawMotion.none,
  );

  /// The motion of the theme above [context].
  static SketchMotion of(BuildContext context) =>
      SketchTheme.of(context).motion;

  /// A key going down under a finger: settled (within 2%) in about 140 ms.
  final RawMotion press;

  /// A key coming back: settled in about 150 ms.
  final RawMotion release;

  /// A state changing: an overlay, a fill, a line's colour, a thumb sliding;
  /// settled in about 150 ms, so a control answers as quickly as a key.
  final RawMotion state;

  /// The focus scribble drawn on from the text's start: about 150 ms.
  final RawMotion scribble;

  /// A dialog, a menu, a toast.
  final RawMotion panel;

  /// A sheet sliding up.
  final RawMotion sheet;

  /// The theme changing (another palette), as [AnimatedSketchTheme] runs it;
  /// light to dark turns on one frame.
  final RawMotion theme;

  /// [motion] as a spring: a spring as it is, a timed token as a critically
  /// damped spring that settles (to 1%) in its time, [RawMotion.none] as one
  /// stiff enough to land within a frame.
  static ({double dampingRatio, double stiffness}) springOf(RawMotion motion) =>
      switch (motion) {
        RawSpringMotion(:final dampingRatio, :final stiffness) => (
          dampingRatio: dampingRatio,
          stiffness: stiffness,
        ),
        RawTimedMotion(:final duration) => (
          dampingRatio: 1,
          stiffness: duration <= Duration.zero
              ? 1e6
              : math.pow(6.64 / (duration.inMicroseconds / 1e6), 2).toDouble(),
        ),
        _ => (dampingRatio: 1, stiffness: 1e6),
      };

  /// [press] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get pressSpring => springOf(press);

  /// [release] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get releaseSpring =>
      springOf(release);

  /// [state] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get stateSpring => springOf(state);

  /// [scribble] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get scribbleSpring =>
      springOf(scribble);

  /// [panel] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get panelSpring => springOf(panel);

  /// [sheet] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get sheetSpring => springOf(sheet);

  /// [theme] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get themeSpring => springOf(theme);

  /// A copy with the given motion replaced.
  SketchMotion copyWith({
    RawMotion? press,
    RawMotion? release,
    RawMotion? state,
    RawMotion? scribble,
    RawMotion? panel,
    RawMotion? sheet,
    RawMotion? theme,
  }) => SketchMotion(
    press: press ?? this.press,
    release: release ?? this.release,
    state: state ?? this.state,
    scribble: scribble ?? this.scribble,
    panel: panel ?? this.panel,
    sheet: sheet ?? this.sheet,
    theme: theme ?? this.theme,
  );

  List<Object> get _props => [
    press,
    release,
    state,
    scribble,
    panel,
    sheet,
    theme,
  ];

  @override
  bool operator ==(Object other) =>
      other is SketchMotion && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = standard;
    properties
      ..add(
        DiagnosticsProperty<RawMotion>('press', press, defaultValue: d.press),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'release',
          release,
          defaultValue: d.release,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('state', state, defaultValue: d.state),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'scribble',
          scribble,
          defaultValue: d.scribble,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('panel', panel, defaultValue: d.panel),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('sheet', sheet, defaultValue: d.sheet),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('theme', theme, defaultValue: d.theme),
      );
  }
}

/// Sketch's shapes on ui_core's scheme. The pencil draws round regular
/// shapes; the corner steps are square by default, and Sketch's own presets
/// keep to the ranges below (a radius above 0 draws the line as a loop
/// round a rounded box). Any scheme an app gives is drawn as given.
///
/// | Constant | Default | Range | Why |
/// |---|---|---|---|
/// | corner style | round | round | a pencil rounds; a bevel or notch reads as a cut, not a hand |
/// | extraSmall (tags, checkboxes) | 0 | 0 to 6 | a small part stays a box under its wobble |
/// | small (keys, fields, chips) | 0 | 0 to 8 | square corners carry the overshoot, the look's mark |
/// | medium (cards, segmented rows) | 0 | 0 to 12 | |
/// | large (dialogs, menus) | 0 | 0 to 16 | |
/// | extraLarge (sheets) | 0 | 0 to 16 | |
/// | full | half the short side | fixed | radios, switches and thumbs stay circles and pills |
/// | stroke | 1.5 | 1.2 to 2 | thinner reads as a hairline, thicker as a marker |
/// | depth | 0 | 0 | paper has no relief: no shadows, no lift |
/// | corners | per corner | per corner | a line goes round any corner; Sketch's own parts keep theirs symmetric |
///
/// [SketchThemeData.effects] scales the wobble and the overshoot from the
/// look's: at 1 the wobble is 4% of a part's short side, at most 2.4 px;
/// at 2 twice that.
///
/// {@category Theme}
abstract final class SketchShapes {
  /// Sketch's scheme: square corners, a 1.5 px line, no depth.
  static const RawShapeScheme scheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
      extraLarge: 0,
    ),
    stroke: 1.5,
    depth: 0,
  );

  /// The ranges Sketch's design keeps its own scheme in ([scheme]'s
  /// table), for docs, an editor's sliders and the presets' tests. Nothing
  /// applies them: any scheme is drawn as given, and `shapeRanges.describe`
  /// lists what lies outside them. A drawn line goes round any regular
  /// shape, square corners or round, so each corner may take its own step.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand(0, 6),
    small: RawBand(0, 8),
    medium: RawBand(0, 12),
    large: RawBand(0, 16),
    extraLarge: RawBand(0, 16),
    stroke: RawBand(1.2, 2),
    depth: RawBand(0, 0),
  );
}

/// Sketch's whole theme: the colours, the hands, the density, the pencil (the
/// shape scheme), the [effects] an app may turn down, the [paper] a page is
/// drawn on, the [pen] its lines are drawn with, a raised part's drawn
/// [shadow], and a style for each part.
///
/// [SketchThemeData.light] and [SketchThemeData.dark] are Sketch's own colours
/// (a blue one). An app's own palette is a [SketchThemeData] on its own
/// [SketchColors] (from [SketchColors.light] or [SketchColors.dark] with
/// `copyWith`); [SketchThemeData.from] recolours the accent alone and sets
/// an app's own surfaces.
///
/// ```dart
/// SketchTheme(data: SketchThemeData.light(), child: child)
/// ```
///
/// {@category Theme}
@immutable
class SketchThemeData with Diagnosticable {
  /// Every setting given, each drawn as given.
  SketchThemeData({
    required this.colors,
    SketchTextTheme? textTheme,
    RawDensity? density,
    this.shapes = SketchShapes.scheme,
    this.effects = SketchEffects.full,
    this.paper = SketchPaper.plain,
    this.pen = SketchPen.pencil,
    this.shadow,
    this.metrics = SketchMetrics.standard,
    this.motion = SketchMotion.standard,
    this.glyphs = SketchGlyph.pencil,
    this.extensions = RawThemeExtensions.empty,
    this.buttonStyle,
    this.primaryButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.toggleStyle,
    this.segmentedStyle,
    this.chipStyle,
    this.tabStyle,
    this.listTileStyle,
    this.cardStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.dialogStyle,
    this.toastStyle,
    this.tagStyle,
    this.sliderStyle,
    this.progressStyle,
    this.buttonGroupStyle,
    this.splitButtonStyle,
    this.linkStyle,
    this.kbdStyle,
    this.checkboxStyle,
    this.switchStyle,
    this.radioStyle,
    this.swatchStyle,
    this.selectStyle,
    this.comboboxStyle,
    this.tagInputStyle,
    this.numberFieldStyle,
    this.otpFieldStyle,
    this.inputGroupStyle,
    this.fileUploadStyle,
    this.datePickerStyle,
    this.timeFieldStyle,
    this.calendarStyle,
    this.wheelPickerStyle,
    this.colorPickerStyle,
    this.ratingStyle,
    this.menuStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.sectionHeaderStyle,
    this.dividerStyle,
    this.listGroupStyle,
    this.statStyle,
    this.spinnerStyle,
    this.timelineStyle,
    this.avatarStyle,
    this.badgeStyle,
    this.mediaStyle,
    this.statusViewStyle,
    this.descriptionListStyle,
    this.skeletonStyle,
    this.meterStyle,
    this.bannerStyle,
    this.disclosureStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.treeStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.carouselStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.refreshIndicatorStyle,
    this.scaffoldStyle,
    this.screenStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.sheetStyle,
    this.actionSheetStyle,
    this.chartStyle,
  }) : textTheme = textTheme ?? SketchTextTheme.from(colors),
       density = density ?? RawDensity.adaptivePlatformDensity;

  /// Sketch's own colours in light mode ([SketchColors.light]).
  factory SketchThemeData.light({RawDensity? density}) =>
      SketchThemeData(colors: SketchColors.light, density: density);

  /// Sketch's own colours in dark mode ([SketchColors.dark]).
  factory SketchThemeData.dark({RawDensity? density}) =>
      SketchThemeData(colors: SketchColors.dark, density: density);

  /// [brightness]'s theme in Sketch's own colours.
  factory SketchThemeData.of(Brightness brightness, {RawDensity? density}) =>
      brightness == Brightness.light
      ? SketchThemeData.light(density: density)
      : SketchThemeData.dark(density: density);

  /// A brand's Sketch: its accent colour in [accent], set in the app's own
  /// [typeface] (for reading) and [handTypeface] (for scanning) when given,
  /// each apart: [typeface] alone keeps the handwritten labels.
  /// [fontFamilyFallback] follows both hands, for the scripts they do not
  /// draw. The drawn lines, the second pass and the hatching stay the look's
  /// whatever the surfaces.
  ///
  /// ```dart
  /// SketchThemeData.from(brightness: Brightness.light, accent: const Color(0xFF0F766E), typeface: const RawTypeface(family: 'Inter', capHeight: 0.728))
  /// ```
  factory SketchThemeData.from({
    required Brightness brightness,
    Color? accent,
    Color? onAccent,
    RawTypeface? typeface,
    RawTypeface? handTypeface,
    List<String>? fontFamilyFallback,
    RawDensity? density,
  }) {
    final colors = SketchColors.from(
      brightness: brightness,
      accent: accent,
      onAccent: onAccent,
    );
    return SketchThemeData(
      colors: colors,
      textTheme:
          typeface == null && handTypeface == null && fontFamilyFallback == null
          ? null
          : SketchTextTheme.from(
              colors,
              typeface: typeface,
              handTypeface: handTypeface,
              fontFamilyFallback: fontFamilyFallback ?? const [],
            ),
      density: density,
    );
  }

  /// The colours.
  final SketchColors colors;

  /// The hands.
  final SketchTextTheme textTheme;

  /// How tight the controls stand.
  final RawDensity density;

  /// The corner steps, the line's width and depth, as given
  /// ([SketchShapes.shapeRanges] holds Sketch's own ranges).
  final RawShapeScheme shapes;

  /// The decorative layers, [SketchEffects.full] (the look as drawn) by
  /// default: [SketchEffects.quiet] and [SketchEffects.plain] turn them
  /// down, and each knob moves alone. No setting breaks a law.
  final SketchEffects effects;

  /// The sheet a page ([SketchScreen]) is drawn on: [SketchPaper.plain] (the
  /// look's) by default, or ruled, squared, dotted or an image.
  final SketchPaper paper;

  /// The tool every frame's line, second pass and rule is drawn with:
  /// [SketchPen.pencil] (the look's) by default.
  final SketchPen pen;

  /// The shadow a raised part (a card, a dialog, a sheet, a menu's panel, a
  /// toast) casts: its outline again, offset, filled or hatched. Null (the
  /// look's): paper lies flat.
  final SketchShadow? shadow;

  /// The parts' heights and sizes ([SketchMetrics.standard], Sketch's own,
  /// by default), each taken as given.
  final SketchMetrics metrics;

  /// The springs the parts move on ([SketchMotion.standard] by default;
  /// [SketchMotion.off] stills them all).
  final SketchMotion motion;

  /// The glyphs the parts draw by role (a close, the chevrons, a check, a
  /// field's search mark): Lucide's redrawn in pencil by default
  /// ([SketchGlyph.pencil]). `glyphs.merge` swaps a role.
  ///
  /// ```dart
  /// SketchThemeData.light().copyWith(glyphs: SketchGlyph.pencil.merge(RawGlyphs.icons({RawGlyph.close: myClose})))
  /// ```
  final RawGlyphs glyphs;

  /// An app's own values riding on the theme, read with [extension].
  final RawThemeExtensions extensions;

  /// The extension of type [T] given in [extensions], or null:
  /// `SketchTheme.of(context).extension<Brand>()` finds an app's `Brand`.
  T? extension<T>() => extensions.get<T>();

  /// [SketchButton]: a drawn key on the paper.
  final SketchStyle? buttonStyle;

  /// [SketchButton.primary]: the main action, filled with the colour.
  final SketchStyle? primaryButtonStyle;

  /// [SketchButton.text]: text alone.
  final SketchStyle? textButtonStyle;

  /// [SketchIconButton].
  final SketchStyle? iconButtonStyle;

  /// [SketchTextField] and [SketchSelect]'s box.
  final SketchStyle? textFieldStyle;

  /// [SketchCheckbox], [SketchRadioGroup] and [SketchSwitch].
  final SketchStyle? toggleStyle;

  /// [SketchSegmentedButton].
  final SketchStyle? segmentedStyle;

  /// [SketchChip].
  final SketchStyle? chipStyle;

  /// [SketchTabBar].
  final SketchStyle? tabStyle;

  /// [SketchListTile].
  final SketchStyle? listTileStyle;

  /// [SketchCard].
  final SketchStyle? cardStyle;

  /// [SketchAppBar].
  final SketchStyle? appBarStyle;

  /// The bar, rail and side column of places.
  final SketchStyle? navigationStyle;

  /// [SketchDialog] and [SketchSheet].
  final SketchStyle? dialogStyle;

  /// A toast.
  final SketchStyle? toastStyle;

  /// [SketchTag].
  final SketchStyle? tagStyle;

  /// [SketchSlider].
  final SketchStyle? sliderStyle;

  /// [SketchProgressBar].
  final SketchStyle? progressStyle;

  /// [SketchButtonGroup], over [buttonStyle].
  final SketchStyle? buttonGroupStyle;

  /// [SketchSplitButton], over [primaryButtonStyle] (or [buttonStyle] for a plain one).
  final SketchStyle? splitButtonStyle;

  /// [SketchLink], over [textButtonStyle].
  final SketchStyle? linkStyle;

  /// [SketchKbd].
  final SketchStyle? kbdStyle;

  /// [SketchCheckbox], over [toggleStyle].
  final SketchStyle? checkboxStyle;

  /// [SketchSwitch], over [toggleStyle].
  final SketchStyle? switchStyle;

  /// [SketchRadioGroup]'s radios, over [toggleStyle].
  final SketchStyle? radioStyle;

  /// [SketchPaletteSwatch].
  final SketchStyle? swatchStyle;

  /// [SketchSelect]: its field and its list.
  final SketchStyle? selectStyle;

  /// [SketchCombobox]: its field and its list.
  final SketchStyle? comboboxStyle;

  /// [SketchTagInput]: its field, its tags and its list.
  final SketchStyle? tagInputStyle;

  /// [SketchNumberField].
  final SketchStyle? numberFieldStyle;

  /// [SketchOtpField]'s boxes.
  final SketchStyle? otpFieldStyle;

  /// [SketchInputGroup].
  final SketchStyle? inputGroupStyle;

  /// [SketchFileUpload].
  final SketchStyle? fileUploadStyle;

  /// [SketchDatePicker] and [SketchDateRangePicker]: the field and the sheet of days it opens.
  final SketchStyle? datePickerStyle;

  /// [SketchTimeField].
  final SketchStyle? timeFieldStyle;

  /// [SketchCalendar] (and a date picker's days).
  final SketchStyle? calendarStyle;

  /// [SketchWheelPicker].
  final SketchStyle? wheelPickerStyle;

  /// [SketchColorPicker].
  final SketchStyle? colorPickerStyle;

  /// [SketchRating].
  final SketchStyle? ratingStyle;

  /// [SketchMenu], [SketchContextMenu] and [SketchMenuBar]'s menus.
  final SketchStyle? menuStyle;

  /// [SketchPopover] and [SketchHoverCard].
  final SketchStyle? popoverStyle;

  /// [SketchTooltip].
  final SketchStyle? tooltipStyle;

  /// [SketchSectionHeader].
  final SketchStyle? sectionHeaderStyle;

  /// [SketchDivider].
  final SketchStyle? dividerStyle;

  /// [SketchListGroup].
  final SketchStyle? listGroupStyle;

  /// [SketchStat].
  final SketchStyle? statStyle;

  /// [SketchSpinner].
  final SketchStyle? spinnerStyle;

  /// [SketchTimeline].
  final SketchStyle? timelineStyle;

  /// [SketchAvatar] and [SketchAvatarGroup].
  final SketchStyle? avatarStyle;

  /// [SketchBadge].
  final SketchStyle? badgeStyle;

  /// [SketchMedia].
  final SketchStyle? mediaStyle;

  /// [SketchStatusView].
  final SketchStyle? statusViewStyle;

  /// [SketchDescriptionList].
  final SketchStyle? descriptionListStyle;

  /// [SketchSkeleton].
  final SketchStyle? skeletonStyle;

  /// [SketchMeter].
  final SketchStyle? meterStyle;

  /// [SketchBanner].
  final SketchStyle? bannerStyle;

  /// [SketchDisclosure].
  final SketchStyle? disclosureStyle;

  /// [SketchTable].
  final SketchStyle? tableStyle;

  /// [SketchDataTable].
  final SketchStyle? dataTableStyle;

  /// [SketchTree].
  final SketchStyle? treeStyle;

  /// [SketchReorderableList].
  final SketchStyle? reorderableListStyle;

  /// [SketchSwipeRow]'s actions.
  final SketchStyle? swipeActionsStyle;

  /// [SketchCarousel].
  final SketchStyle? carouselStyle;

  /// [SketchScrollArea]'s bar.
  final SketchStyle? scrollAreaStyle;

  /// [SketchSplitView].
  final SketchStyle? splitViewStyle;

  /// [SketchPullToRefresh]'s mark.
  final SketchStyle? refreshIndicatorStyle;

  /// [SketchScaffold].
  final SketchStyle? scaffoldStyle;

  /// [SketchScreen].
  final SketchStyle? screenStyle;

  /// [SketchBreadcrumb].
  final SketchStyle? breadcrumbStyle;

  /// [SketchPagination].
  final SketchStyle? paginationStyle;

  /// [SketchStepProgress].
  final SketchStyle? stepProgressStyle;

  /// [SketchPageDots].
  final SketchStyle? pageDotsStyle;

  /// [SketchMenuBar].
  final SketchStyle? menuBarStyle;

  /// [SketchCommandPalette].
  final SketchStyle? commandPaletteStyle;

  /// [SketchSheet] and the sheets [showSketchBottomSheet] and [showSketchSideSheet] open, over [dialogStyle].
  final SketchStyle? sheetStyle;

  /// [showSketchActionSheet].
  final SketchStyle? actionSheetStyle;

  /// The charts' frames and text.
  final SketchStyle? chartStyle;

  /// The line's width.
  double get stroke => shapes.stroke ?? 1.5;

  /// A key's height at [density].
  double get controlHeight => density.height(metrics.buttonHeight, least: 36);

  /// A field's height at [density].
  double get fieldHeight => density.height(metrics.fieldHeight, least: 40);

  /// The radii a part [size] draws round: a style's corners ([override],
  /// [RawStyle.corners]) over the part's own ([base]), each corner as given,
  /// each step drawn through [shapes]' scale ([RawCornerScale.borderOf]); a
  /// `full` corner is half the shorter side. Start and end mirror in RTL, in
  /// the painter.
  BorderRadiusDirectional radiiFor(
    RawCorners base,
    Size size, {
    RawCorners? override,
  }) {
    final corners = override?.over(base) ?? base;
    final border = shapes.corners.borderOf(corners);
    final half = size.shortestSide / 2;
    final full = math.min(half, border.maxRadius ?? half);
    // borderOf's radii, start as left: a uniform border is symmetric.
    final at = border.borderRadius.resolve(TextDirection.ltr);
    Radius of(RawCorner? step, Radius given) => Radius.circular(
      step == RawCorner.full ? full : math.min(given.x, half),
    );
    return BorderRadiusDirectional.only(
      topStart: of(corners.topStart, at.topLeft),
      topEnd: of(corners.topEnd, at.topRight),
      bottomStart: of(corners.bottomStart, at.bottomLeft),
      bottomEnd: of(corners.bottomEnd, at.bottomRight),
    );
  }

  /// This with the settings given.
  SketchThemeData copyWith({
    SketchColors? colors,
    SketchTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme? shapes,
    SketchEffects? effects,
    SketchPaper? paper,
    SketchPen? pen,
    SketchShadow? shadow,
    SketchMetrics? metrics,
    SketchMotion? motion,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    SketchStyle? buttonStyle,
    SketchStyle? primaryButtonStyle,
    SketchStyle? textButtonStyle,
    SketchStyle? iconButtonStyle,
    SketchStyle? textFieldStyle,
    SketchStyle? toggleStyle,
    SketchStyle? segmentedStyle,
    SketchStyle? chipStyle,
    SketchStyle? tabStyle,
    SketchStyle? listTileStyle,
    SketchStyle? cardStyle,
    SketchStyle? appBarStyle,
    SketchStyle? navigationStyle,
    SketchStyle? dialogStyle,
    SketchStyle? toastStyle,
    SketchStyle? tagStyle,
    SketchStyle? sliderStyle,
    SketchStyle? progressStyle,
    SketchStyle? buttonGroupStyle,
    SketchStyle? splitButtonStyle,
    SketchStyle? linkStyle,
    SketchStyle? kbdStyle,
    SketchStyle? checkboxStyle,
    SketchStyle? switchStyle,
    SketchStyle? radioStyle,
    SketchStyle? swatchStyle,
    SketchStyle? selectStyle,
    SketchStyle? comboboxStyle,
    SketchStyle? tagInputStyle,
    SketchStyle? numberFieldStyle,
    SketchStyle? otpFieldStyle,
    SketchStyle? inputGroupStyle,
    SketchStyle? fileUploadStyle,
    SketchStyle? datePickerStyle,
    SketchStyle? timeFieldStyle,
    SketchStyle? calendarStyle,
    SketchStyle? wheelPickerStyle,
    SketchStyle? colorPickerStyle,
    SketchStyle? ratingStyle,
    SketchStyle? menuStyle,
    SketchStyle? popoverStyle,
    SketchStyle? tooltipStyle,
    SketchStyle? sectionHeaderStyle,
    SketchStyle? dividerStyle,
    SketchStyle? listGroupStyle,
    SketchStyle? statStyle,
    SketchStyle? spinnerStyle,
    SketchStyle? timelineStyle,
    SketchStyle? avatarStyle,
    SketchStyle? badgeStyle,
    SketchStyle? mediaStyle,
    SketchStyle? statusViewStyle,
    SketchStyle? descriptionListStyle,
    SketchStyle? skeletonStyle,
    SketchStyle? meterStyle,
    SketchStyle? bannerStyle,
    SketchStyle? disclosureStyle,
    SketchStyle? tableStyle,
    SketchStyle? dataTableStyle,
    SketchStyle? treeStyle,
    SketchStyle? reorderableListStyle,
    SketchStyle? swipeActionsStyle,
    SketchStyle? carouselStyle,
    SketchStyle? scrollAreaStyle,
    SketchStyle? splitViewStyle,
    SketchStyle? refreshIndicatorStyle,
    SketchStyle? scaffoldStyle,
    SketchStyle? screenStyle,
    SketchStyle? breadcrumbStyle,
    SketchStyle? paginationStyle,
    SketchStyle? stepProgressStyle,
    SketchStyle? pageDotsStyle,
    SketchStyle? menuBarStyle,
    SketchStyle? commandPaletteStyle,
    SketchStyle? sheetStyle,
    SketchStyle? actionSheetStyle,
    SketchStyle? chartStyle,
  }) => SketchThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? (colors == null ? this.textTheme : null),
    density: density ?? this.density,
    shapes: shapes ?? this.shapes,
    effects: effects ?? this.effects,
    paper: paper ?? this.paper,
    pen: pen ?? this.pen,
    shadow: shadow ?? this.shadow,
    metrics: metrics ?? this.metrics,
    motion: motion ?? this.motion,
    glyphs: glyphs ?? this.glyphs,
    extensions: extensions ?? this.extensions,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    toggleStyle: toggleStyle ?? this.toggleStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    tabStyle: tabStyle ?? this.tabStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    swatchStyle: swatchStyle ?? this.swatchStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    comboboxStyle: comboboxStyle ?? this.comboboxStyle,
    tagInputStyle: tagInputStyle ?? this.tagInputStyle,
    numberFieldStyle: numberFieldStyle ?? this.numberFieldStyle,
    otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
    inputGroupStyle: inputGroupStyle ?? this.inputGroupStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    timeFieldStyle: timeFieldStyle ?? this.timeFieldStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    listGroupStyle: listGroupStyle ?? this.listGroupStyle,
    statStyle: statStyle ?? this.statStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    screenStyle: screenStyle ?? this.screenStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
    chartStyle: chartStyle ?? this.chartStyle,
  );

  /// Between [a] and [b] at [t]: the colours, the hands, the density, the
  /// pencil, the effects, the paper, the pen, the shadow, the measures; the
  /// motion and each part's style are [a]'s to the middle, then [b]'s.
  static SketchThemeData lerp(SketchThemeData a, SketchThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    // A shadow lerps to null only where [near]'s is null: copyWith keeps it.
    return near.copyWith(
      colors: SketchColors.lerp(a.colors, b.colors, t),
      textTheme: SketchTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: RawDensity.lerp(a.density, b.density, t),
      shapes: RawShapeScheme.lerp(a.shapes, b.shapes, t),
      effects: SketchEffects.lerp(a.effects, b.effects, t),
      paper: SketchPaper.lerp(a.paper, b.paper, t),
      pen: SketchPen.lerp(a.pen, b.pen, t),
      shadow: SketchShadow.lerp(a.shadow, b.shadow, t),
      metrics: SketchMetrics.lerp(a.metrics, b.metrics, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
    );
  }

  List<Object?> get _props => [
    colors,
    textTheme,
    density,
    shapes,
    effects,
    paper,
    pen,
    shadow,
    metrics,
    motion,
    glyphs,
    extensions,
    buttonStyle,
    primaryButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    toggleStyle,
    segmentedStyle,
    chipStyle,
    tabStyle,
    listTileStyle,
    cardStyle,
    appBarStyle,
    navigationStyle,
    dialogStyle,
    toastStyle,
    tagStyle,
    sliderStyle,
    progressStyle,
    buttonGroupStyle,
    splitButtonStyle,
    linkStyle,
    kbdStyle,
    checkboxStyle,
    switchStyle,
    radioStyle,
    swatchStyle,
    selectStyle,
    comboboxStyle,
    tagInputStyle,
    numberFieldStyle,
    otpFieldStyle,
    inputGroupStyle,
    fileUploadStyle,
    datePickerStyle,
    timeFieldStyle,
    calendarStyle,
    wheelPickerStyle,
    colorPickerStyle,
    ratingStyle,
    menuStyle,
    popoverStyle,
    tooltipStyle,
    sectionHeaderStyle,
    dividerStyle,
    listGroupStyle,
    statStyle,
    spinnerStyle,
    timelineStyle,
    avatarStyle,
    badgeStyle,
    mediaStyle,
    statusViewStyle,
    descriptionListStyle,
    skeletonStyle,
    meterStyle,
    bannerStyle,
    disclosureStyle,
    tableStyle,
    dataTableStyle,
    treeStyle,
    reorderableListStyle,
    swipeActionsStyle,
    carouselStyle,
    scrollAreaStyle,
    splitViewStyle,
    refreshIndicatorStyle,
    scaffoldStyle,
    screenStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    pageDotsStyle,
    menuBarStyle,
    commandPaletteStyle,
    sheetStyle,
    actionSheetStyle,
    chartStyle,
  ];

  @override
  bool operator ==(Object other) =>
      other is SketchThemeData && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<SketchColors>('colors', colors))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapes', shapes))
      ..add(
        DiagnosticsProperty<SketchEffects>(
          'effects',
          effects,
          defaultValue: SketchEffects.full,
        ),
      )
      ..add(
        DiagnosticsProperty<SketchPaper>(
          'paper',
          paper,
          defaultValue: SketchPaper.plain,
        ),
      )
      ..add(
        DiagnosticsProperty<SketchPen>(
          'pen',
          pen,
          defaultValue: SketchPen.pencil,
        ),
      )
      ..add(
        DiagnosticsProperty<SketchShadow>('shadow', shadow, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<SketchMetrics>(
          'metrics',
          metrics,
          defaultValue: SketchMetrics.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<SketchMotion>(
          'motion',
          motion,
          defaultValue: SketchMotion.standard,
        ),
      );
  }
}

/// Installs [data] for [child], as Material's `Theme` does, with ui_core's
/// spacing and minimum tap targets, the default text and icons, and a Material
/// theme under it (no splash, Sketch's page change) for any Material part
/// an app keeps.
///
/// ```dart
/// SketchTheme(data: SketchThemeData.dark(), child: page)
/// ```
///
/// {@category Theme}
class SketchTheme extends StatelessWidget {
  /// Sketch in [data] for [child].
  const SketchTheme({super.key, required this.data, required this.child});

  /// The theme.
  final SketchThemeData data;

  /// What wears it.
  final Widget child;

  /// Sketch's minimum tap targets: 40 by 40 for a finger, 24 by 24 for a pointer, as
  /// ui_core's defaults.
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final SketchThemeData _fallback = SketchThemeData.light();

  /// The theme above [context], or the look in light mode when there is none.
  static SketchThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static SketchThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedSketchTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final bridge = _bridges[data] ??= _materialUnder(data);
    final outer = Theme.of(context).pageTransitionsTheme;
    final material =
        outer == const PageTransitionsTheme() ||
            outer == bridge.pageTransitionsTheme
        ? bridge
        : bridge.copyWith(pageTransitionsTheme: outer);
    Widget under = _InheritedSketchTheme(
      theme: this,
      child: Theme(
        data: material,
        child: RawSpacingScope(
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: tapTargets,
            child: DefaultSelectionStyle(
              cursorColor: colors.accent,
              selectionColor: colors.accent.withValues(alpha: 0.26),
              child: IconTheme(
                data: IconThemeData(color: colors.text, size: 20),
                child: DefaultTextStyle(
                  style: data.textTheme.body,
                  child: RawTypefaceScope.merge(
                    typefaces: data.textTheme.typefaces,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : <LocalizationsDelegate<Object?>>[
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              const _MaterialWords(),
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              const _CupertinoWords(),
          ];
    if (missing.isNotEmpty) {
      final direction = Directionality.maybeOf(context);
      under = Localizations.override(
        context: context,
        delegates: missing,
        child: direction == null
            ? under
            : Directionality(textDirection: direction, child: under),
      );
    }
    return under;
  }

  static final Expando<ThemeData> _bridges = Expando('SketchTheme bridges');

  static ThemeData _materialUnder(SketchThemeData data) {
    final colors = data.colors;
    return ThemeData(
      brightness: colors.brightness,
      fontFamily: data.textTheme.body.fontFamily,
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: sketchPageTransitions,
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      scaffoldBackgroundColor: colors.paper,
      canvasColor: colors.surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: colors.brightness,
        primary: colors.accent,
        onPrimary: colors.onAccent,
        surface: colors.surface,
        onSurface: colors.text,
        error: colors.danger,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accent,
        selectionColor: colors.accent.withValues(alpha: 0.26),
        selectionHandleColor: colors.accent,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SketchThemeData>('data', data));
  }
}

class _InheritedSketchTheme extends InheritedTheme {
  const _InheritedSketchTheme({required this.theme, required super.child});

  final SketchTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SketchTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedSketchTheme old) =>
      theme.data != old.theme.data;
}

/// [SketchTheme] that moves to a new [data] (one palette to another, a new
/// density or effects) on a calm spring, the page and every part on it on
/// the one timing; at once under Reduce Motion. Light to dark, and dark to
/// light, change on one frame: paper and colour cross on the way, and no frame
/// shows text on a paper of their own grey.
///
/// ```dart
/// AnimatedSketchTheme(data: night ? SketchThemeData.dark() : SketchThemeData.light(), child: page)
/// ```
///
/// {@category Theme}
class AnimatedSketchTheme extends StatefulWidget {
  /// Moves to [data] whenever it changes.
  const AnimatedSketchTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to arrive at.
  final SketchThemeData data;

  /// What wears it.
  final Widget child;

  @override
  State<AnimatedSketchTheme> createState() => _AnimatedSketchThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SketchThemeData>('data', data));
  }
}

class _AnimatedSketchThemeState extends State<AnimatedSketchTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late SketchThemeData _from = widget.data;
  late SketchThemeData _to = widget.data;

  @override
  void didUpdateWidget(AnimatedSketchTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = SketchThemeData.lerp(_from, _to, _t.value);
    final turns = widget.data.colors.brightness != _from.colors.brightness;
    _to = widget.data;
    // Day to night turns on one frame: a lerp of the paper and the ink
    // passes through frames where the words are the paper's own grey.
    if (turns || rawReduceMotionOf(context)) {
      _t
        ..stop()
        ..value = 1;
      _from = _to;
      return;
    }
    final s = _to.motion.themeSpring;
    _t
      ..value = 0
      ..springTo(
        1,
        rawSpring(dampingRatio: s.dampingRatio, stiffness: s.stiffness),
      );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => SketchTheme(
      data: _t.value >= 1 ? _to : SketchThemeData.lerp(_from, _to, _t.value),
      child: child!,
    ),
    child: widget.child,
  );
}

/// Reads Sketch's theme from a [BuildContext].
///
/// {@category Theme}
extension SketchThemeContext on BuildContext {
  /// [SketchTheme.of] this context.
  SketchThemeData get sketchTheme => SketchTheme.of(this);
}

class _MaterialWords extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_MaterialWords old) => false;
}

class _CupertinoWords extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_CupertinoWords old) => false;
}
