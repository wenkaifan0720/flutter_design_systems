/// Sketch's theme: the colours, fonts, sizes, motion and shapes, and the
/// [SketchTheme] that an app puts in its `builder`.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'effects.dart';
import 'icons.dart' show SketchGlyph;
import 'parts/fonts.dart';
import 'paper.dart';
import 'pen.dart';
import 'shadow.dart';

/// The style of a component, as `ButtonStyle` is in Material. For each
/// property, a component's own `style` comes first, then its style in
/// [SketchThemeData], then Sketch's default.
///
/// A component uses `backgroundColor`, `foregroundColor`, `iconColor`,
/// `sideColor`, `overlayColor`, `side`, `shape`, `borderRadius`, `corners`,
/// `padding`, the sizes, `textStyle`, `iconSize`, `mouseCursor`, `shadows`,
/// `motion`, `backgroundBuilder` and `foregroundBuilder`, unless its `style`
/// says otherwise.
///
/// ```dart
/// final wide = SketchStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
///
/// {@category Theme}
typedef SketchStyle = RawStyle;

/// How much space the controls take: [RawDensity.standard] (buttons 44 high),
/// [RawDensity.comfortable] (40) or [RawDensity.compact] (36). The tap targets
/// stay as large.
///
/// {@category Theme}
typedef SketchDensity = RawDensity;

/// Sketch's colours. [accent] is for the main button, the focus and what is
/// chosen, and [pencil] for outlines.
///
/// [SketchColors.light] and [SketchColors.dark] are Sketch's own. For your own
/// palette, change one of them with [copyWith].
///
/// ```dart
/// final dark = SketchColors.dark.copyWith(accent: const Color(0xFF6FD1C4), onAccent: const Color(0xFF07211E));
/// ```
///
/// {@category Theme}
@immutable
class SketchColors with Diagnosticable {
  /// A palette with every colour given.
  const SketchColors({
    required this.brightness,
    required this.paper,
    required this.surface,
    required this.raised,
    required this.sunk,
    required this.hairline,
    required this.pencil,
    required this.text,
    required this.textMuted,
    required this.disabledLine,
    required this.disabledText,
    required this.disabledFill,
    required this.scrim,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.info,
  });

  /// Light or dark.
  final Brightness brightness;

  /// The background of a page.
  final Color paper;

  /// The background of a card, a sidebar or a bar.
  final Color surface;

  /// The background of a menu and of a switch's thumb.
  final Color raised;

  /// The background of a field and of a segmented button.
  final Color sunk;

  /// The line between rows and below tabs.
  final Color hairline;

  /// The colour of outlines.
  final Color pencil;

  /// The colour of text.
  final Color text;

  /// The colour of secondary text, such as the second line of a row.
  final Color textMuted;

  /// The outline of a disabled control.
  final Color disabledLine;

  /// The text and icons of a disabled control.
  final Color disabledText;

  /// The background of a disabled control.
  final Color disabledFill;

  /// The colour over a page behind a dialog or a sheet.
  final Color scrim;

  /// The accent colour: the main button, the focus and what is chosen.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// The colour of success.
  final Color success;

  /// The colour of a warning.
  final Color warning;

  /// The colour of an error, and of an action that destroys something.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// The colour of information.
  final Color info;

  /// [accent] while it is pressed.
  Color get accentPressed => brightness == Brightness.light
      ? Color.lerp(accent, const Color(0xFF000000), 0.38)!
      : Color.lerp(accent, onAccent, 0.28)!;

  /// [danger] while it is pressed.
  Color get dangerPressed => brightness == Brightness.light
      ? Color.lerp(danger, const Color(0xFF000000), 0.3)!
      : Color.lerp(danger, onDanger, 0.28)!;

  /// [accent] while it is hovered.
  Color get accentHovered => mix(accentPressed, 0.5, accent);

  /// [danger] while it is hovered.
  Color get dangerHovered => mix(dangerPressed, 0.5, danger);

  /// The colour over a control while it is hovered. Its contrast is low on
  /// purpose, as its outline stays.
  Color get hoverOverlay => pencil.withValues(alpha: 0.07);

  /// The colour over a control while it is pressed.
  Color get pressOverlay => pencil.withValues(alpha: 0.14);

  /// The colour of [tone] over [under], with [share] of it from 0 to 1, as
  /// `color-mix` in CSS.
  static Color mix(Color tone, double share, Color under) =>
      Color.lerp(under, tone, share)!;

  /// The colours for light mode: warm paper, grey outlines and a blue accent.
  ///
  /// ```dart
  /// SketchThemeData(colors: SketchColors.light.copyWith(accent: const Color(0xFF0F766E)))
  /// ```
  static const SketchColors light = _day;

  /// The colours for dark mode: dark paper, light outlines and a light blue
  /// accent.
  ///
  /// ```dart
  /// SketchThemeData(colors: SketchColors.dark.copyWith(accent: const Color(0xFF6FD1C4), onAccent: const Color(0xFF07211E)))
  /// ```
  static const SketchColors dark = _night;

  /// Sketch's colours for [brightness] with your own [accent].
  ///
  /// [onAccent] is the text on it; null uses white or almost black, whichever
  /// has the higher contrast.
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

  /// A copy with the given colours replaced.
  SketchColors copyWith({
    Brightness? brightness,
    Color? paper,
    Color? surface,
    Color? raised,
    Color? sunk,
    Color? hairline,
    Color? pencil,
    Color? text,
    Color? textMuted,
    Color? disabledLine,
    Color? disabledText,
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
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    disabledLine: disabledLine ?? this.disabledLine,
    disabledText: disabledText ?? this.disabledText,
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

  /// The colours at [t] between [a] and [b].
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

/// Sketch's text styles, in two fonts. [display], [headline], [title],
/// [section], [label] and [labelSmall] use the handwritten [handTypeface];
/// [body], [bodySmall], [strong] and [figure] use [typeface].
///
/// ```dart
/// Text('Shelf', style: SketchTheme.of(context).textTheme.headline)
/// ```
///
/// {@category Theme}
@immutable
class SketchTextTheme with Diagnosticable {
  /// Text styles with each one given; [SketchTextTheme.from] makes them all.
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

  /// The handwritten font for titles and labels: Caveat Bold, which comes with
  /// the package. Letters it doesn't have use [shantellSans], then Noto Sans
  /// Arabic.
  static const RawTypeface caveat = RawTypeface(
    family: sketchHandFamily,
    package: sketchFontPackage,
    fallback: [_shantellName, _arabicName],
    capHeight: sketchHandCapHeightFactor,
  );

  /// The font for longer text and numbers: Shantell Sans, which comes with the
  /// package. Arabic uses Noto Sans Arabic.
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

  /// Sketch's text styles in the colours of [colors], in [caveat] and
  /// [shantellSans] or in your own fonts.
  ///
  /// [typeface] replaces only the font for longer text, and [handTypeface] the
  /// one for titles and labels. [fontFamilyFallback] is for languages that
  /// neither font has, such as Chinese or Thai.
  ///
  /// [handSizeAdjust] multiplies the size of titles and labels. Null means
  /// 1.325 for Caveat, whose letters are small, and 1 for your own
  /// [handTypeface].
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
      fontFamilyFallback: rawWithKeySigns(
        hand.fallback.isEmpty ? null : hand.fallback,
      ),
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
      fontFamilyFallback: rawWithKeySigns(
        text.fallback.isEmpty ? null : text.fallback,
      ),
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

  /// The largest text, as one line on an overview page.
  final TextStyle display;

  /// The title of a page.
  final TextStyle headline;

  /// The title of a card, a dialog or an app bar.
  final TextStyle title;

  /// The title of a section, in [SketchColors.textMuted].
  final TextStyle section;

  /// The label of a button, a tab or a field.
  final TextStyle label;

  /// Small labels, such as in a tag or a navigation bar.
  final TextStyle labelSmall;

  /// Text to read.
  final TextStyle body;

  /// Smaller text, such as a help text, in [SketchColors.textMuted].
  final TextStyle bodySmall;

  /// Bold text.
  final TextStyle strong;

  /// Numbers, all of the same width, so that they line up in a column.
  final TextStyle figure;

  /// The font of titles and labels.
  final RawTypeface handTypeface;

  /// The font of longer text and numbers.
  final RawTypeface typeface;

  /// The height of a capital letter in [handTypeface] as a share of the font
  /// size, for `RawCapCenter`; 0.7 if the font doesn't say.
  double get handCapHeightFactor =>
      handTypeface.capHeight ?? sketchTextCapHeightFactor;

  /// The height of a capital letter in [typeface] as a share of the font size,
  /// for `RawCapCenter`; 0.7 if the font doesn't say.
  double get textCapHeightFactor =>
      typeface.capHeight ?? sketchTextCapHeightFactor;

  /// Both fonts, for a `RawTypefaceScope`.
  List<RawTypeface> get typefaces => [handTypeface, typeface];

  /// The text styles at [t] between [a] and [b].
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

  /// These styles with the text colours of [to] in place of those of [from].
  /// Other colours, the sizes and the fonts stay.
  SketchTextTheme _recoloured(SketchColors from, SketchColors to) {
    TextStyle on(TextStyle style, {bool quiet = false}) =>
        switch (style.color) {
          final c when c == from.text && !(quiet && c == from.textMuted) =>
            style.copyWith(color: to.text),
          final c when c == from.textMuted => style.copyWith(
            color: to.textMuted,
          ),
          _ => style,
        };
    return SketchTextTheme(
      display: on(display),
      headline: on(headline),
      title: on(title),
      section: on(section, quiet: true),
      label: on(label),
      labelSmall: on(labelSmall),
      body: on(body),
      bodySmall: on(bodySmall, quiet: true),
      strong: on(strong),
      figure: on(figure),
      handTypeface: handTypeface,
      typeface: typeface,
    );
  }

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

/// Sketch's spacing, in steps of 4. [pageMargin] is the margin of a page.
///
/// {@category Theme}
abstract final class SketchSpacing {
  /// 4: between an icon and its text.
  static const double tight = 4;

  /// 8: between a label and its field.
  static const double small = 8;

  /// 12: between buttons side by side.
  static const double medium = 12;

  /// 16: round the rows of a group, and the margin of a page on a phone.
  static const double regular = 16;

  /// 24: between the fields of a form, and the margin of a page on a tablet.
  static const double large = 24;

  /// 32: between columns, and the margin of a page on a desktop.
  static const double huge = 32;

  /// 48: between the sections of a page.
  static const double section = 48;

  /// The margin of a page in a window of [width]: 16 below 600, 24 below 1024,
  /// otherwise 32.
  static double pageMargin(double width) => width < 600
      ? regular
      : width < 1024
      ? large
      : huge;
}

/// The sizes of Sketch's components, for [SketchThemeData.metrics].
///
/// ```dart
/// SketchThemeData.light().copyWith(metrics: SketchMetrics.standard.copyWith(buttonHeight: 52))
/// ```
///
/// {@category Theme}
@immutable
class SketchMetrics with Diagnosticable {
  /// Sketch's sizes, unless you give others.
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
    this.stateLayerSize = 40,
  });

  /// Sketch's own sizes.
  static const SketchMetrics standard = SketchMetrics();

  /// The sizes of the theme at [context].
  static SketchMetrics of(BuildContext context) =>
      SketchTheme.of(context).metrics;

  /// The height of a button at the standard density.
  final double buttonHeight;

  /// The height of a small button at the standard density.
  final double smallButtonHeight;

  /// The height of a field at the standard density.
  final double fieldHeight;

  /// The height of a tag.
  final double tagHeight;

  /// The width and height of a checkbox and a radio button.
  final double checkSide;

  /// The size of a switch.
  final Size switchSize;

  /// The width and height of a switch's thumb.
  final double switchThumb;

  /// The width and height of a slider's thumb.
  final double sliderThumb;

  /// The height of a segmented button.
  final double segmentedHeight;

  /// The smallest space above and below the label of a control. With large
  /// text, the control grows.
  final double labelInset;

  /// The height of a chip at the standard density.
  final double chipHeight;

  /// The height of a tab.
  final double tabHeight;

  /// The width and height of the background that a small control, such as a
  /// checkbox, gets when it is hovered or pressed.
  final double stateLayerSize;

  /// A copy with the given sizes replaced.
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
    stateLayerSize: stateLayerSize ?? this.stateLayerSize,
  );

  /// The sizes at [t] between [a] and [b].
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

  /// The most a line can wobble at [SketchEffects.wobble] 1, in pixels.
  static const double maxWobble = 2.4;

  /// How much a line wobbles at [SketchEffects.wobble] 1, as a share of the
  /// shorter side.
  static const double wobbleShare = 0.04;

  /// The most a line can run past a square corner at [SketchEffects.overshoot]
  /// 1, in pixels.
  static const double overshoot = 3.4;

  /// How much the outline of something of [size] wobbles, in pixels. [share]
  /// multiplies it, as [SketchEffects.line] does.
  static double wobble(Size size, [double share = 1]) {
    final short = size.shortestSide;
    final least = math.min(0.9, 0.08 * short);
    return math.min(maxWobble, math.max(wobbleShare * short, least)) * share;
  }

  /// How far the outline of something of [size] runs past its corners, in
  /// pixels. [share] multiplies it, as [SketchEffects.past] does.
  static double overshootFor(Size size, [double share = 1]) =>
      math.min(overshoot, 0.12 * size.shortestSide) * share;
}

/// How things move in Sketch, for [SketchThemeData.motion]. Each is a
/// `RawMotion`, such as a spring, and [off] stops them all.
///
/// If the user asks for less motion, nothing moves, whatever is set here.
///
/// ```dart
/// SketchThemeData.light().copyWith(motion: SketchMotion.off)
/// ```
///
/// {@category Theme}
@immutable
class SketchMotion with Diagnosticable {
  /// Sketch's motion, unless you give another.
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

  /// No motion: every change is immediate.
  static const SketchMotion off = SketchMotion(
    press: RawMotion.none,
    release: RawMotion.none,
    state: RawMotion.none,
    scribble: RawMotion.none,
    panel: RawMotion.none,
    sheet: RawMotion.none,
    theme: RawMotion.none,
  );

  /// The motion of the theme at [context].
  static SketchMotion of(BuildContext context) =>
      SketchTheme.of(context).motion;

  /// A button that is pressed.
  final RawMotion press;

  /// A button that is released.
  final RawMotion release;

  /// A change of state, such as hover, or a switch.
  final RawMotion state;

  /// The line that appears below a label with keyboard focus.
  final RawMotion scribble;

  /// A dialog, a menu or a toast that opens or closes.
  final RawMotion panel;

  /// A sheet that opens or closes.
  final RawMotion sheet;

  /// A change of the theme in an [AnimatedSketchTheme]. Between light and dark
  /// it is immediate.
  final RawMotion theme;

  /// [motion] as a spring that takes about as long.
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

  /// [press] as a spring.
  ({double dampingRatio, double stiffness}) get pressSpring => springOf(press);

  /// [release] as a spring.
  ({double dampingRatio, double stiffness}) get releaseSpring =>
      springOf(release);

  /// [state] as a spring.
  ({double dampingRatio, double stiffness}) get stateSpring => springOf(state);

  /// [scribble] as a spring.
  ({double dampingRatio, double stiffness}) get scribbleSpring =>
      springOf(scribble);

  /// [panel] as a spring.
  ({double dampingRatio, double stiffness}) get panelSpring => springOf(panel);

  /// [sheet] as a spring.
  ({double dampingRatio, double stiffness}) get sheetSpring => springOf(sheet);

  /// [theme] as a spring.
  ({double dampingRatio, double stiffness}) get themeSpring => springOf(theme);

  /// A copy with the given values replaced.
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

/// Sketch's shapes: square corners and an outline 1.5 wide. An app can use any
/// other [RawShapeScheme]; the table shows what Sketch's own themes use.
///
/// | Value | Default | Range |
/// |---|---|---|
/// | extraSmall (tags, checkboxes) | 0 | 0 to 6 |
/// | small (buttons, fields, chips) | 0 | 0 to 8 |
/// | medium (cards, segmented buttons) | 0 | 0 to 12 |
/// | large (dialogs, menus) | 0 | 0 to 16 |
/// | extraLarge (sheets) | 0 | 0 to 16 |
/// | full (radio buttons, switches) | half the shorter side | fixed |
/// | stroke | 1.5 | 1.2 to 2 |
/// | depth | 0 | 0 |
///
/// [SketchThemeData.effects] sets how much the lines wobble and run past the
/// corners.
///
/// {@category Theme}
abstract final class SketchShapes {
  /// Sketch's own shapes: square corners, an outline 1.5 wide and no depth.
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

  /// The smallest and largest values that Sketch's own themes use, for example
  /// for a slider. They limit nothing.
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

/// Sketch's theme: the colours, the text styles, the density, the shapes, and a
/// style for each component.
///
/// [SketchThemeData.light] and [SketchThemeData.dark] are Sketch's own.
/// [SketchThemeData.from] changes the accent colour and the fonts.
///
/// ```dart
/// SketchTheme(data: SketchThemeData.light(), child: child)
/// ```
///
/// {@category Theme}
@immutable
class SketchThemeData with Diagnosticable {
  /// A theme with the given values; what isn't given is Sketch's own.
  SketchThemeData({
    required this.colors,
    SketchTextTheme? textTheme,
    this._density,
    this.device,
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
    this.swapStyle,
    this.animatedRowsStyle,
    this.counterStyle,
    this.arrivingTextStyle,
    this.followEndStyle,
    this.workMarkStyle,
    this.codeBlockStyle,
    this.soundBarsStyle,
    this.confirmStyle,
    this.mentionsStyle,
    this.imageViewerStyle,
    this.boardStyle,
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
  }) : textTheme = textTheme ?? SketchTextTheme.from(colors);

  /// Sketch's theme for light mode.
  factory SketchThemeData.light({RawDensity? density, SketchDevice? device}) =>
      SketchThemeData(
        colors: SketchColors.light,
        density: density,
        device: device,
      );

  /// Sketch's theme for dark mode.
  factory SketchThemeData.dark({RawDensity? density, SketchDevice? device}) =>
      SketchThemeData(
        colors: SketchColors.dark,
        density: density,
        device: device,
      );

  /// Sketch's own theme for [brightness].
  factory SketchThemeData.of(
    Brightness brightness, {
    RawDensity? density,
    SketchDevice? device,
  }) => brightness == Brightness.light
      ? SketchThemeData.light(density: density, device: device)
      : SketchThemeData.dark(density: density, device: device);

  /// Sketch with your own [accent] and fonts.
  ///
  /// [onAccent] is the text on the accent; null uses white or almost black,
  /// whichever has the higher contrast. [typeface] is the font for longer text
  /// and [handTypeface] the one for titles and labels; each replaces only its
  /// own. [fontFamilyFallback] is for languages that neither has.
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
    SketchDevice? device,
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
      device: device,
    );
  }

  /// The colours.
  final SketchColors colors;

  /// The text styles.
  final SketchTextTheme textTheme;

  /// How much space the controls take. By default [RawDensity.compact] on a
  /// desktop and [RawDensity.standard] on a phone.
  RawDensity get density =>
      _density ?? device?.density ?? RawDensity.adaptivePlatformDensity;
  final RawDensity? _density;

  /// The device that the components are made for: [SketchDevice.desktop] or
  /// [SketchDevice.mobile]. When null, it is the one that the app runs on.
  final SketchDevice? device;

  /// The corners and the width of the outlines.
  final RawShapeScheme shapes;

  /// How strong the hand-drawn effects are; [SketchEffects.full] by default.
  final SketchEffects effects;

  /// The background of a [SketchScreen], such as lined or squared paper; plain
  /// by default.
  final SketchPaper paper;

  /// The pen that draws the outlines; a pencil by default.
  final SketchPen pen;

  /// The shadow of cards, dialogs, menus and toasts; null draws none.
  final SketchShadow? shadow;

  /// The sizes of the components.
  final SketchMetrics metrics;

  /// How the components move.
  final SketchMotion motion;

  /// The icons in the components, such as the close button or a check;
  /// [SketchGlyph.pencil] by default. Use `glyphs.merge` to replace some of
  /// them.
  ///
  /// ```dart
  /// SketchThemeData.light().copyWith(glyphs: SketchGlyph.pencil.merge(RawGlyphs.icons({RawGlyph.close: myClose})))
  /// ```
  final RawGlyphs glyphs;

  /// Values of your own in the theme; read them with [extension].
  final RawThemeExtensions extensions;

  /// The extension of type [T], or null.
  /// `SketchTheme.of(context).extension<Brand>()` finds a `Brand`.
  T? extension<T>() => extensions.get<T>();

  /// The style of every [SketchButton]. [SketchButtonGroup] and
  /// [SketchSplitButton] use it too.
  final SketchStyle? buttonStyle;

  /// The style of every [SketchButton.primary] and [SketchSplitButton.primary].
  final SketchStyle? primaryButtonStyle;

  /// The style of every [SketchButton.text]. [SketchLink] uses it too.
  final SketchStyle? textButtonStyle;

  /// The style of every [SketchIconButton].
  final SketchStyle? iconButtonStyle;

  /// The style of every [SketchTextField], and of all other components with a
  /// field, such as [SketchSelect] or [SketchDatePicker].
  final SketchStyle? textFieldStyle;

  /// The style of every [SketchCheckbox] and [SketchSwitch].
  final SketchStyle? toggleStyle;

  /// The style of every [SketchSegmentedButton].
  final SketchStyle? segmentedStyle;

  /// The style of every [SketchChip].
  final SketchStyle? chipStyle;

  /// The style of every [SketchTabBar].
  final SketchStyle? tabStyle;

  /// The style of every [SketchListTile] and [SketchSwitchListTile].
  final SketchStyle? listTileStyle;

  /// The style of every [SketchCard].
  final SketchStyle? cardStyle;

  /// The style of every [SketchAppBar].
  final SketchStyle? appBarStyle;

  /// The style of every [SketchNavigationBar], [SketchNavigationRail] and
  /// [SketchSideNavigation]. [SketchScaffold] uses it too.
  final SketchStyle? navigationStyle;

  /// The style of every [SketchDialog] and [SketchSheet].
  final SketchStyle? dialogStyle;

  /// The style of every toast.
  final SketchStyle? toastStyle;

  /// The style of every [SketchTag]. The tags in a [SketchTagInput] use it too.
  final SketchStyle? tagStyle;

  /// The style of every [SketchSlider] and [SketchRangeSlider].
  final SketchStyle? sliderStyle;

  /// The style of every [SketchProgressBar].
  final SketchStyle? progressStyle;

  /// The style of every [SketchButtonGroup]; it overrides [buttonStyle].
  final SketchStyle? buttonGroupStyle;

  /// The style of every [SketchSplitButton]; it overrides [buttonStyle] or
  /// [primaryButtonStyle].
  final SketchStyle? splitButtonStyle;

  /// The style of every [SketchLink]; it overrides [textButtonStyle].
  final SketchStyle? linkStyle;

  /// The style of every [SketchKbd].
  final SketchStyle? kbdStyle;

  /// The style of every [SketchCheckbox]; it overrides [toggleStyle].
  final SketchStyle? checkboxStyle;

  /// The style of every [SketchSwitch]; it overrides [toggleStyle].
  final SketchStyle? switchStyle;

  /// The style of the radio buttons in every [SketchRadioGroup].
  final SketchStyle? radioStyle;

  /// The style of every [SketchPaletteSwatch].
  final SketchStyle? swatchStyle;

  /// The style of the field of every [SketchSelect]; it overrides
  /// [textFieldStyle]. The list has [menuStyle].
  final SketchStyle? selectStyle;

  /// The style of the field of every [SketchCombobox]; it overrides
  /// [textFieldStyle]. The list has [menuStyle].
  final SketchStyle? comboboxStyle;

  /// The style of the field of every [SketchTagInput]; it overrides
  /// [textFieldStyle]. The tags have [tagStyle] and the list [menuStyle].
  final SketchStyle? tagInputStyle;

  /// The style of every [SketchNumberField]; it overrides [textFieldStyle].
  final SketchStyle? numberFieldStyle;

  /// The style of every [SketchOtpField]; it overrides [textFieldStyle].
  final SketchStyle? otpFieldStyle;

  /// The style of every [SketchInputGroup]; it overrides [textFieldStyle].
  final SketchStyle? inputGroupStyle;

  /// The style of every [SketchFileUpload].
  final SketchStyle? fileUploadStyle;

  /// The style of the field of every [SketchDatePicker] and
  /// [SketchDateRangePicker]; it overrides [textFieldStyle].
  final SketchStyle? datePickerStyle;

  /// The style of every [SketchTimeField] and [SketchDateTimePicker]; it
  /// overrides [textFieldStyle].
  final SketchStyle? timeFieldStyle;

  /// The style of every [SketchCalendar], also in the date pickers.
  final SketchStyle? calendarStyle;

  /// The style of every [SketchWheelPicker].
  final SketchStyle? wheelPickerStyle;

  /// The style of every [SketchColorPicker].
  final SketchStyle? colorPickerStyle;

  /// The style of every [SketchRating].
  final SketchStyle? ratingStyle;

  /// The style of every menu and list that opens, such as [SketchMenu],
  /// [SketchContextMenu] or the list of a [SketchSelect].
  final SketchStyle? menuStyle;

  /// The style of every [SketchPopover] and [SketchHoverCard]. The other panels
  /// that open, such as in [SketchTour], use it too.
  final SketchStyle? popoverStyle;

  /// The style of every [SketchTooltip].
  final SketchStyle? tooltipStyle;

  /// The style of every [SketchSectionHeader].
  final SketchStyle? sectionHeaderStyle;

  /// The style of every [SketchDivider].
  final SketchStyle? dividerStyle;

  /// The style of every [SketchListGroup].
  final SketchStyle? listGroupStyle;

  /// The style of every [SketchStat].
  final SketchStyle? statStyle;

  /// The style of every [SketchSpinner].
  final SketchStyle? spinnerStyle;

  /// The style of every [SketchTimeline].
  final SketchStyle? timelineStyle;

  /// The style of every [SketchSwap].
  final SketchStyle? swapStyle;

  /// The style of every [SketchAnimatedRows].
  final SketchStyle? animatedRowsStyle;

  /// The style of every [SketchCounter].
  final SketchStyle? counterStyle;

  /// The style of every [SketchArrivingText].
  final SketchStyle? arrivingTextStyle;

  /// The style of every [SketchFollowEnd].
  final SketchStyle? followEndStyle;

  /// The style of every [SketchWorkMark].
  final SketchStyle? workMarkStyle;

  /// The style of every [SketchCodeBlock].
  final SketchStyle? codeBlockStyle;

  /// The style of every [SketchSoundBars].
  final SketchStyle? soundBarsStyle;

  /// The style of every [SketchSlideToConfirm] and [SketchHoldToConfirm].
  final SketchStyle? confirmStyle;

  /// The style of the list in every [SketchMentions].
  final SketchStyle? mentionsStyle;

  /// The style of the image viewer that [showSketchImageViewer] opens.
  final SketchStyle? imageViewerStyle;

  /// The style of the cards in every [SketchBoard].
  final SketchStyle? boardStyle;

  /// The style of every [SketchAvatar] and [SketchAvatarGroup].
  final SketchStyle? avatarStyle;

  /// The style of every [SketchBadge].
  final SketchStyle? badgeStyle;

  /// The style of every [SketchMedia] and [SketchThumbnail].
  final SketchStyle? mediaStyle;

  /// The style of every [SketchStatusView].
  final SketchStyle? statusViewStyle;

  /// The style of every [SketchDescriptionList].
  final SketchStyle? descriptionListStyle;

  /// The style of every [SketchSkeleton].
  final SketchStyle? skeletonStyle;

  /// The style of every [SketchMeter].
  final SketchStyle? meterStyle;

  /// The style of every [SketchBanner].
  final SketchStyle? bannerStyle;

  /// The style of every [SketchDisclosure].
  final SketchStyle? disclosureStyle;

  /// The style of every [SketchTable].
  final SketchStyle? tableStyle;

  /// The style of every [SketchDataTable].
  final SketchStyle? dataTableStyle;

  /// The style of every [SketchTree].
  final SketchStyle? treeStyle;

  /// The style of every [SketchReorderableList].
  final SketchStyle? reorderableListStyle;

  /// The style of the actions in every [SketchSwipeRow].
  final SketchStyle? swipeActionsStyle;

  /// The style of every [SketchCarousel].
  final SketchStyle? carouselStyle;

  /// The style of every [SketchScrollArea].
  final SketchStyle? scrollAreaStyle;

  /// The style of every [SketchSplitView].
  final SketchStyle? splitViewStyle;

  /// The style of every [SketchPullToRefresh].
  final SketchStyle? refreshIndicatorStyle;

  /// The style of every [SketchScaffold]; it overrides [navigationStyle].
  final SketchStyle? scaffoldStyle;

  /// The style of every [SketchScreen].
  final SketchStyle? screenStyle;

  /// The style of every [SketchBreadcrumb].
  final SketchStyle? breadcrumbStyle;

  /// The style of every [SketchPagination].
  final SketchStyle? paginationStyle;

  /// The style of every [SketchStepProgress].
  final SketchStyle? stepProgressStyle;

  /// The style of every [SketchPageDots].
  final SketchStyle? pageDotsStyle;

  /// The style of every [SketchMenuBar].
  final SketchStyle? menuBarStyle;

  /// The style of every [SketchCommandPalette].
  final SketchStyle? commandPaletteStyle;

  /// The style of every [SketchSheet], and of the sheets that
  /// [showSketchBottomSheet] and [showSketchSideSheet] open; it overrides
  /// [dialogStyle].
  final SketchStyle? sheetStyle;

  /// The style of every sheet that [showSketchActionSheet] opens.
  final SketchStyle? actionSheetStyle;

  /// The style of every chart.
  final SketchStyle? chartStyle;

  /// The width of the outlines.
  double get stroke => shapes.stroke ?? 1.5;

  /// The height of a button at this [density].
  double get controlHeight => density.height(metrics.buttonHeight, least: 36);

  /// The height of a field at this [density].
  double get fieldHeight => density.height(metrics.fieldHeight, least: 40);

  /// The corners of a component of [size]: [base], replaced by those in
  /// [override], in the sizes of [shapes]. A full corner is half the shorter
  /// side.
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

  /// A copy with the given values replaced. New [colors] without a [textTheme]
  /// change only the colours of the text styles.
  SketchThemeData copyWith({
    SketchColors? colors,
    SketchTextTheme? textTheme,
    RawDensity? density,
    SketchDevice? device,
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
    SketchStyle? swapStyle,
    SketchStyle? animatedRowsStyle,
    SketchStyle? counterStyle,
    SketchStyle? arrivingTextStyle,
    SketchStyle? followEndStyle,
    SketchStyle? workMarkStyle,
    SketchStyle? codeBlockStyle,
    SketchStyle? soundBarsStyle,
    SketchStyle? confirmStyle,
    SketchStyle? mentionsStyle,
    SketchStyle? imageViewerStyle,
    SketchStyle? boardStyle,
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
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : this.textTheme._recoloured(this.colors, colors)),
    density: density ?? _density,
    device: device ?? this.device,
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
    swapStyle: swapStyle ?? this.swapStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    mentionsStyle: mentionsStyle ?? this.mentionsStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
    boardStyle: boardStyle ?? this.boardStyle,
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

  /// The theme at [t] between [a] and [b]. The styles and the motion change in
  /// the middle.
  static SketchThemeData lerp(SketchThemeData a, SketchThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    // A shadow lerps to null only where [near]'s is null: copyWith keeps it.
    return near.copyWith(
      colors: SketchColors.lerp(a.colors, b.colors, t),
      textTheme: SketchTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: a._density == null && b._density == null
          ? null
          : RawDensity.lerp(a.density, b.density, t),
      device: (t < 0.5 ? a : b).device,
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
    _density,
    device,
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
    swapStyle,
    animatedRowsStyle,
    counterStyle,
    arrivingTextStyle,
    followEndStyle,
    workMarkStyle,
    codeBlockStyle,
    soundBarsStyle,
    confirmStyle,
    mentionsStyle,
    imageViewerStyle,
    boardStyle,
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

/// Gives Sketch's theme to [child], with its text, icons and selection colours.
/// Put it once in the `builder` of the app.
///
/// ```dart
/// SketchTheme(data: SketchThemeData.dark(), child: page)
/// ```
///
/// {@category Theme}
class SketchTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const SketchTheme({super.key, required this.data, required this.child});

  /// The theme.
  final SketchThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  /// The smallest tap targets: 40 by 40 for a finger and 24 by 24 for a mouse.
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final SketchThemeData _fallback = SketchThemeData.light();

  /// The theme above [context]; Sketch's light theme when there is none.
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
    return _InheritedSketchTheme(
      theme: this,
      child: RawSpacingScope(
        spacing: RawSpacing.fallback,
        child: RawTapTargetScope(
          // What is made for a finger is as large to press with a mouse.
          targets: data.device == SketchDevice.mobile
              ? tapTargets.copyWith(pointer: tapTargets.touch)
              : tapTargets,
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SketchThemeData>('data', data));
  }
}

class _InheritedSketchTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedSketchTheme({required this.theme, required super.child});

  final SketchTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SketchTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedSketchTheme old) =>
      theme.data != old.theme.data;
}

/// A [SketchTheme] that changes to new [data] gradually. Between light and
/// dark, or if the user asks for less motion, the change is immediate.
///
/// ```dart
/// AnimatedSketchTheme(data: dark ? SketchThemeData.dark() : SketchThemeData.light(), child: page)
/// ```
///
/// {@category Theme}
class AnimatedSketchTheme extends StatefulWidget {
  /// Changes to [data] when it is replaced.
  const AnimatedSketchTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to change to.
  final SketchThemeData data;

  /// The widgets that use the theme.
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
    // Light to dark turns on one frame: a lerp of the paper and the ink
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

/// Sketch's theme from a [BuildContext].
///
/// {@category Theme}
extension SketchThemeContext on BuildContext {
  /// The theme for this context, as [SketchTheme.of].
  SketchThemeData get sketchTheme => SketchTheme.of(this);
}
