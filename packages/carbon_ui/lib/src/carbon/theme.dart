/// Carbon's theme: its background and planes, its text colours, its one surface, its
/// measures, its motion, its shapes (square, the radius open), and the
/// [CarbonTheme] every app installs once in its `builder:`.
library;

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart' show CarbonGlyph;
import 'parts/fonts.dart';
import 'page_transitions.dart';

part 'colors.dart';

/// How one part of Carbon looks, as Material's `ButtonStyle` is: every slot a
/// `WidgetStateProperty`, read from a part's `style:` first, then from its
/// component theme on [CarbonThemeData], then from the look's own default.
/// [RawStyle.backgroundColor] is the plane, [RawStyle.sideColor] a frame's or a rule's
/// colour, [RawStyle.foregroundColor] the text.
///
/// ```dart
/// final wide = CarbonStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
///
/// {@category Theme}
typedef CarbonStyle = RawStyle;

/// How tight Carbon's controls stand: ui_core's [RawDensity] under Carbon's
/// name. [RawDensity.standard] (a 48 px key, as on a phone),
/// [RawDensity.comfortable] (44) or [RawDensity.compact] (40, as at a desk
/// with a pointer). A control's tap target stays at the minimum whatever the
/// density. Left unset, [CarbonTheme] picks: standard on a touch platform
/// or a window under 600 wide, compact otherwise.
///
/// {@category Theme}
typedef CarbonDensity = RawDensity;

/// The tokens a part reads by where it stands, as Carbon's layering model
/// gives them: a part on the background takes layer 1's tokens, a part
/// inside it layer 2's, and so on. [CarbonLayer] counts the levels, as
/// Carbon's `<Layer>` does; a part reads its level with
/// `CarbonLayer.levelOf(context)`.
///
/// ```dart
/// final plane = CarbonTheme.of(context).colors.layerAt(CarbonLayer.levelOf(context) + 1);
/// ```
///
/// {@category Theme}
extension CarbonLayering on CarbonColors {
  /// The plane at [level]: the background at 0, then `layer-01` to
  /// `layer-03` (past 3, layer 3).
  Color layerAt(int level) => switch (level) {
    <= 0 => background,
    1 => layer01,
    2 => layer02,
    _ => layer03,
  };

  /// [layerAt] under a pointer.
  Color layerHoverAt(int level) => switch (level) {
    <= 0 => backgroundHover,
    1 => layerHover01,
    2 => layerHover02,
    _ => layerHover03,
  };

  /// [layerAt] pressed.
  Color layerActiveAt(int level) => switch (level) {
    <= 0 => backgroundActive,
    1 => layerActive01,
    2 => layerActive02,
    _ => layerActive03,
  };

  /// [layerAt] chosen.
  Color layerSelectedAt(int level) => switch (level) {
    <= 0 => backgroundSelected,
    1 => layerSelected01,
    2 => layerSelected02,
    _ => layerSelected03,
  };

  /// [layerAt] chosen and under a pointer.
  Color layerSelectedHoverAt(int level) => switch (level) {
    <= 0 => backgroundSelectedHover,
    1 => layerSelectedHover01,
    2 => layerSelectedHover02,
    _ => layerSelectedHover03,
  };

  /// The stronger grey of the layer at [level] (`layer-accent-0n`).
  Color layerAccentAt(int level) => switch (level) {
    <= 1 => layerAccent01,
    2 => layerAccent02,
    _ => layerAccent03,
  };

  /// A field standing on the plane at [level]: `field-01` on the
  /// background, `field-02` on layer 1, `field-03` above.
  Color fieldAt(int level) => switch (level) {
    <= 0 => field01,
    1 => field02,
    _ => field03,
  };

  /// [fieldAt] under a pointer.
  Color fieldHoverAt(int level) => switch (level) {
    <= 0 => fieldHover01,
    1 => fieldHover02,
    _ => fieldHover03,
  };

  /// A subtle divider on the plane at [level]: `border-subtle-00` on
  /// the background, `border-subtle-01` on layer 1, and so on.
  Color borderSubtleAt(int level) => switch (level) {
    <= 0 => borderSubtle00,
    1 => borderSubtle01,
    2 => borderSubtle02,
    _ => borderSubtle03,
  };

  /// A strong border (a field's bottom line, a checkbox) for a part whose
  /// plane is at [level] (1 for a field on the background).
  Color borderStrongAt(int level) => switch (level) {
    <= 1 => borderStrong01,
    2 => borderStrong02,
    _ => borderStrong03,
  };

  /// A tile's frame at [level].
  Color borderTileAt(int level) => switch (level) {
    <= 1 => borderTile01,
    2 => borderTile02,
    _ => borderTile03,
  };

  /// The one shadow Carbon casts, under what floats over the page (a menu,
  /// a popover, a toast): CSS `0 2px 6px $shadow`. A CSS blur of 6 is a
  /// Gaussian of sigma 3, which Flutter's [BoxShadow] takes as a blur
  /// radius of 4.33.
  List<BoxShadow> get dropShadow => [
    BoxShadow(color: shadow, blurRadius: 4.33, offset: const Offset(0, 2)),
  ];
}

// A brand's colours on [base]: Carbon's interactive tokens drawn from
// [primary] by the steps Carbon's own take from Blue 60 (hover a tenth to
// black, Blue 80 for a press, Blue 70 for a link's hover, Blue 20 for the
// highlight by day; Blue 50 for the interactive colour and Blue 40 for a
// link by night).
CarbonColors _carbonBrand(CarbonColors base, Color primary, Color? given) {
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);
  Color mix(Color c, Color to, double by) => Color.lerp(c, to, by)!;
  final day = base.brightness == Brightness.light;
  final hover = mix(primary, black, 0.1);
  final active = mix(primary, black, 0.4);
  final interactive = given ?? (day ? primary : mix(primary, white, 0.25));
  final link = day ? interactive : mix(primary, white, 0.42);
  final linkHover = day ? mix(primary, black, 0.2) : mix(primary, white, 0.58);
  return base.copyWith(
    interactive: interactive,
    borderInteractive: interactive,
    iconInteractive: day ? interactive : base.iconInteractive,
    focus: day ? interactive : base.focus,
    focusInverse: day ? base.focusInverse : interactive,
    linkPrimary: link,
    linkPrimaryHover: linkHover,
    linkInverse: day ? mix(primary, white, 0.42) : base.linkInverse,
    backgroundBrand: primary,
    highlight: day ? mix(primary, white, 0.8) : mix(primary, black, 0.55),
    buttonPrimary: primary,
    buttonPrimaryHover: hover,
    buttonPrimaryActive: active,
    buttonTertiary: day ? primary : base.buttonTertiary,
    buttonTertiaryHover: day ? hover : base.buttonTertiaryHover,
    buttonTertiaryActive: day ? active : base.buttonTertiaryActive,
  );
}

/// Tabular figures on a style, so a column of numbers aligns.
///
/// ```dart
/// Text('1,204', style: CarbonTheme.of(context).textTheme.bodyCompact01.tabular)
/// ```
///
/// {@category Theme}
extension CarbonFigures on TextStyle {
  /// This style with tabular figures.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// Carbon's type: IBM Plex Sans on Carbon's productive type tokens, each
/// named as Carbon names it (`body-compact-01` is [bodyCompact01]), with
/// its size, line height, weight and tracking from `@carbon/type`. Code is
/// set in IBM Plex Mono.
///
/// A phone sets the text you read and the keys' words at 16 ([touch]), so
/// a field's words never trigger a browser's zoom and a thumb's keys read at
/// arm's length; Carbon's web pages keep 14.
///
/// ```dart
/// Text('Today', style: CarbonTheme.of(context).textTheme.heading04)
/// ```
///
/// {@category Theme}
@immutable
class CarbonTextTheme with Diagnosticable {
  /// Every style given, set in [typeface] (code in [monoTypeface]).
  const CarbonTextTheme({
    required this.label01,
    required this.label02,
    required this.helperText01,
    required this.helperText02,
    required this.legal01,
    required this.legal02,
    required this.bodyCompact01,
    required this.bodyCompact02,
    required this.body01,
    required this.body02,
    required this.code01,
    required this.code02,
    required this.headingCompact01,
    required this.headingCompact02,
    required this.heading01,
    required this.heading02,
    required this.heading03,
    required this.heading04,
    required this.heading05,
    required this.heading06,
    required this.heading07,
    this.typeface = plexSans,
    this.monoTypeface = plexMono,
  });

  /// IBM Plex Sans, bundled, falling back to IBM Plex Sans Arabic for
  /// Arabic.
  static const RawTypeface plexSans = RawTypeface(
    family: carbonTextFamily,
    package: carbonFontPackage,
    fallback: [_arabicName],
    capHeight: carbonTextCapHeightFactor,
  );

  /// IBM Plex Mono, bundled, for code.
  static const RawTypeface plexMono = RawTypeface(
    family: carbonMonoFamily,
    package: carbonFontPackage,
    fallback: [_arabicName],
    capHeight: carbonTextCapHeightFactor,
  );

  static const String _arabicName = carbonFontPackage == null
      ? carbonArabicFamily
      : 'packages/$carbonFontPackage/$carbonArabicFamily';

  /// Carbon's productive tokens in [colors], set in [typeface] (IBM Plex
  /// Sans by default; any typeface: the scale and the weights carry the look)
  /// and code in [monoTypeface]. [fontFamilyFallback] (as a `TextStyle`
  /// names the surfaces) follows the surface's own fallbacks, for the scripts it
  /// does not draw (Chinese, Japanese...). [touch] sets the one-line and
  /// reading styles at 16, as [CarbonTextTheme.touch] does.
  ///
  /// ```dart
  /// CarbonTextTheme.from(CarbonColors.white, typeface: const RawTypeface(family: 'Inter', capHeight: 0.728))
  /// ```
  factory CarbonTextTheme.from(
    CarbonColors colors, {
    RawTypeface? typeface,
    RawTypeface? monoTypeface,
    List<String> fontFamilyFallback = const [],
    bool touch = false,
  }) {
    RawTypeface widen(RawTypeface own) => fontFamilyFallback.isEmpty
        ? own
        : RawTypeface(
            family: own.family,
            package: own.package,
            fallback: [...own.fallback, ...fontFamilyFallback],
            capHeight: own.capHeight,
          );
    final face = widen(typeface ?? plexSans);
    final mono = widen(monoTypeface ?? plexMono);
    TextStyle s(
      RawTypeface f,
      double size,
      double line,
      FontWeight w,
      double tracking,
      Color color,
    ) => TextStyle(
      fontFamily: f.fontFamily,
      fontFamilyFallback: f.fallback.isEmpty ? null : f.fallback,
      fontSize: size,
      height: line / size,
      fontWeight: w,
      letterSpacing: tracking,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
    final theme = CarbonTextTheme(
      label01: s(face, 12, 16, FontWeight.w400, 0.32, colors.textSecondary),
      label02: s(face, 14, 18, FontWeight.w400, 0.16, colors.textSecondary),
      helperText01: s(face, 12, 16, FontWeight.w400, 0.32, colors.textHelper),
      helperText02: s(face, 14, 18, FontWeight.w400, 0.16, colors.textHelper),
      legal01: s(face, 12, 16, FontWeight.w400, 0.32, colors.textPrimary),
      legal02: s(face, 14, 18, FontWeight.w400, 0.16, colors.textPrimary),
      bodyCompact01: s(face, 14, 18, FontWeight.w400, 0.16, colors.textPrimary),
      bodyCompact02: s(face, 16, 22, FontWeight.w400, 0, colors.textPrimary),
      body01: s(face, 14, 20, FontWeight.w400, 0.16, colors.textPrimary),
      body02: s(face, 16, 24, FontWeight.w400, 0, colors.textPrimary),
      code01: s(mono, 12, 16, FontWeight.w400, 0.32, colors.textPrimary),
      code02: s(mono, 14, 20, FontWeight.w400, 0.32, colors.textPrimary),
      headingCompact01: s(
        face,
        14,
        18,
        FontWeight.w600,
        0.16,
        colors.textPrimary,
      ),
      headingCompact02: s(face, 16, 22, FontWeight.w600, 0, colors.textPrimary),
      heading01: s(face, 14, 20, FontWeight.w600, 0.16, colors.textPrimary),
      heading02: s(face, 16, 24, FontWeight.w600, 0, colors.textPrimary),
      heading03: s(face, 20, 28, FontWeight.w400, 0, colors.textPrimary),
      heading04: s(face, 28, 36, FontWeight.w400, 0, colors.textPrimary),
      heading05: s(face, 32, 40, FontWeight.w400, 0, colors.textPrimary),
      heading06: s(face, 42, 50.358, FontWeight.w300, 0, colors.textPrimary),
      heading07: s(face, 54, 64.26, FontWeight.w300, 0, colors.textPrimary),
      typeface: face,
      monoTypeface: mono,
    );
    return touch ? theme.touch : theme;
  }

  /// A field's label, a tag's words, a caption (12/16). (`label-01`)
  final TextStyle label01;

  /// A larger label (14/18). (`label-02`)
  final TextStyle label02;

  /// Help under a field (12/16). (`helper-text-01`)
  final TextStyle helperText01;

  /// Larger help (14/18). (`helper-text-02`)
  final TextStyle helperText02;

  /// Legal words (12/16). (`legal-01`)
  final TextStyle legal01;

  /// Larger legal words (14/18). (`legal-02`)
  final TextStyle legal02;

  /// A key's, a tab's, a menu row's or a field's words: one line (14/18). (`body-compact-01`)
  final TextStyle bodyCompact01;

  /// One line at 16 (16/22). (`body-compact-02`)
  final TextStyle bodyCompact02;

  /// Words to read (14/20). (`body-01`)
  final TextStyle body01;

  /// Words to read at 16 (16/24). (`body-02`)
  final TextStyle body02;

  /// Code, in Plex Mono (12/16). (`code-01`)
  final TextStyle code01;

  /// Code at 14, in Plex Mono (14/20). (`code-02`)
  final TextStyle code02;

  /// A heading on one line: a tile's or a section's name (14/18, semibold). (`heading-compact-01`)
  final TextStyle headingCompact01;

  /// A heading on one line at 16 (16/22, semibold). (`heading-compact-02`)
  final TextStyle headingCompact02;

  /// A small heading (14/20, semibold). (`heading-01`)
  final TextStyle heading01;

  /// A heading (16/24, semibold). (`heading-02`)
  final TextStyle heading02;

  /// A modal's, a card's or a top bar's name (20/28). (`heading-03`)
  final TextStyle heading03;

  /// A page's name (28/36). (`heading-04`)
  final TextStyle heading04;

  /// A large page name (32/40). (`heading-05`)
  final TextStyle heading05;

  /// A display line (42/50, light). (`heading-06`)
  final TextStyle heading06;

  /// The largest display line (54/64, light). (`heading-07`)
  final TextStyle heading07;

  /// The surface every style but code is set in: its family, fallbacks and cap
  /// height.
  final RawTypeface typeface;

  /// The surface code is set in.
  final RawTypeface monoTypeface;

  /// The surface's capitals over its size, for `RawCapCenter`: its cap
  /// height, else IBM Plex Sans's.
  double get textCapHeightFactor =>
      typeface.capHeight ?? carbonTextCapHeightFactor;

  /// The surfaces [CarbonTheme] lists in its `RawTypefaceScope`, so a label
  /// centres by the capitals Carbon measured.
  List<RawTypeface> get typefaces => [typeface, monoTypeface];

  /// This scale at a phone's reading size: [bodyCompact01], [body01],
  /// [headingCompact01] and [heading01] at their 16 px steps
  /// ([bodyCompact02], [body02], [headingCompact02], [heading02]); the rest
  /// as they are.
  CarbonTextTheme get touch {
    TextStyle up(TextStyle s, TextStyle to) => s.copyWith(
      fontSize: to.fontSize,
      height: to.height,
      letterSpacing: to.letterSpacing,
    );
    return copyWith(
      bodyCompact01: up(bodyCompact01, bodyCompact02),
      body01: up(body01, body02),
      headingCompact01: up(headingCompact01, headingCompact02),
      heading01: up(heading01, heading02),
    );
  }

  /// This with the given styles replaced.
  CarbonTextTheme copyWith({
    TextStyle? label01,
    TextStyle? label02,
    TextStyle? helperText01,
    TextStyle? helperText02,
    TextStyle? legal01,
    TextStyle? legal02,
    TextStyle? bodyCompact01,
    TextStyle? bodyCompact02,
    TextStyle? body01,
    TextStyle? body02,
    TextStyle? code01,
    TextStyle? code02,
    TextStyle? headingCompact01,
    TextStyle? headingCompact02,
    TextStyle? heading01,
    TextStyle? heading02,
    TextStyle? heading03,
    TextStyle? heading04,
    TextStyle? heading05,
    TextStyle? heading06,
    TextStyle? heading07,
    RawTypeface? typeface,
    RawTypeface? monoTypeface,
  }) => CarbonTextTheme(
    label01: label01 ?? this.label01,
    label02: label02 ?? this.label02,
    helperText01: helperText01 ?? this.helperText01,
    helperText02: helperText02 ?? this.helperText02,
    legal01: legal01 ?? this.legal01,
    legal02: legal02 ?? this.legal02,
    bodyCompact01: bodyCompact01 ?? this.bodyCompact01,
    bodyCompact02: bodyCompact02 ?? this.bodyCompact02,
    body01: body01 ?? this.body01,
    body02: body02 ?? this.body02,
    code01: code01 ?? this.code01,
    code02: code02 ?? this.code02,
    headingCompact01: headingCompact01 ?? this.headingCompact01,
    headingCompact02: headingCompact02 ?? this.headingCompact02,
    heading01: heading01 ?? this.heading01,
    heading02: heading02 ?? this.heading02,
    heading03: heading03 ?? this.heading03,
    heading04: heading04 ?? this.heading04,
    heading05: heading05 ?? this.heading05,
    heading06: heading06 ?? this.heading06,
    heading07: heading07 ?? this.heading07,
    typeface: typeface ?? this.typeface,
    monoTypeface: monoTypeface ?? this.monoTypeface,
  );

  /// Between [a] and [b] at [t]; a surface does not blend.
  static CarbonTextTheme lerp(CarbonTextTheme a, CarbonTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle l(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return CarbonTextTheme(
      label01: l(a.label01, b.label01),
      label02: l(a.label02, b.label02),
      helperText01: l(a.helperText01, b.helperText01),
      helperText02: l(a.helperText02, b.helperText02),
      legal01: l(a.legal01, b.legal01),
      legal02: l(a.legal02, b.legal02),
      bodyCompact01: l(a.bodyCompact01, b.bodyCompact01),
      bodyCompact02: l(a.bodyCompact02, b.bodyCompact02),
      body01: l(a.body01, b.body01),
      body02: l(a.body02, b.body02),
      code01: l(a.code01, b.code01),
      code02: l(a.code02, b.code02),
      headingCompact01: l(a.headingCompact01, b.headingCompact01),
      headingCompact02: l(a.headingCompact02, b.headingCompact02),
      heading01: l(a.heading01, b.heading01),
      heading02: l(a.heading02, b.heading02),
      heading03: l(a.heading03, b.heading03),
      heading04: l(a.heading04, b.heading04),
      heading05: l(a.heading05, b.heading05),
      heading06: l(a.heading06, b.heading06),
      heading07: l(a.heading07, b.heading07),
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      monoTypeface: RawTypeface.lerp(a.monoTypeface, b.monoTypeface, t),
    );
  }

  List<Object> get _props => [
    label01,
    label02,
    helperText01,
    helperText02,
    legal01,
    legal02,
    bodyCompact01,
    bodyCompact02,
    body01,
    body02,
    code01,
    code02,
    headingCompact01,
    headingCompact02,
    heading01,
    heading02,
    heading03,
    heading04,
    heading05,
    heading06,
    heading07,
    typeface,
    monoTypeface,
  ];

  @override
  bool operator ==(Object other) =>
      other is CarbonTextTheme && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface))
      ..add(DiagnosticsProperty<RawTypeface>('monoTypeface', monoTypeface));
  }
}

/// Carbon's spacing scale, by Carbon's names (`spacing-05` is
/// [spacing05]): 2, 4, 8, 12, 16, 24, 32, 40, 48, 64, 80, 96 and 160, from
/// `@carbon/layout`. [pageMargin] gives a page's margin for its window.
///
/// {@category Theme}
abstract final class CarbonSpacing {
  /// 2 (`spacing-01`).
  static const double spacing01 = 2;

  /// 4 (`spacing-02`).
  static const double spacing02 = 4;

  /// 8 (`spacing-03`).
  static const double spacing03 = 8;

  /// 12 (`spacing-04`).
  static const double spacing04 = 12;

  /// 16 (`spacing-05`).
  static const double spacing05 = 16;

  /// 24 (`spacing-06`).
  static const double spacing06 = 24;

  /// 32 (`spacing-07`).
  static const double spacing07 = 32;

  /// 40 (`spacing-08`).
  static const double spacing08 = 40;

  /// 48 (`spacing-09`).
  static const double spacing09 = 48;

  /// 64 (`spacing-10`).
  static const double spacing10 = 64;

  /// 80 (`spacing-11`).
  static const double spacing11 = 80;

  /// 96 (`spacing-12`).
  static const double spacing12 = 96;

  /// 160 (`spacing-13`).
  static const double spacing13 = 160;

  /// A page's margin for a window [width] wide: 16 below Carbon's `md`
  /// breakpoint (672), 32 from it.
  static double pageMargin(double width) => width < 672 ? spacing05 : spacing07;
}

/// Carbon's measures: its parts' heights and sizes (@carbon/layout's
/// `sm` 32, `md` 40, `lg` 48), each replaceable on
/// [CarbonThemeData.metrics] ([standard] by default). A button stands at
/// Carbon's default `lg` (48) everywhere; a field, a content switcher
/// and a line tab stand at `lg` on a phone and come down to Carbon's
/// default `md` (40) at a desk through [CarbonThemeData.density].
///
/// ```dart
/// CarbonThemeData.light().copyWith(metrics: CarbonMetrics.standard.copyWith(buttonHeight: 52))
/// ```
///
/// {@category Theme}
@immutable
class CarbonMetrics with Diagnosticable {
  /// Carbon's measures, each replaceable.
  const CarbonMetrics({
    this.buttonHeight = 48,
    this.smallButtonHeight = 32,
    this.fieldHeight = 48,
    this.tagHeight = 24,
    this.checkSide = 16,
    this.radioSide = 18,
    this.switchSize = const Size(48, 24),
    this.switchThumb = 18,
    this.sliderThumb = 14,
    this.segmentedHeight = 48,
    this.labelInset = 6,
    this.chipHeight = 32,
    this.tabHeight = 48,
    double? stateLayerSize,
    @Deprecated('Use stateLayerSize. This was deprecated in carbon_ui 0.2.1.')
    double? stateWash,
  }) : stateLayerSize = stateLayerSize ?? stateWash ?? 40;

  /// Carbon's own measures: a phone's.
  static const CarbonMetrics standard = CarbonMetrics();

  /// Carbon's measures at a desk, where [CarbonTheme] reads a pointer: a
  /// small control's plate at 32. Fields, content switchers and line tabs
  /// come down to `md` through the density.
  static const CarbonMetrics pointer = CarbonMetrics(stateLayerSize: 32);

  /// The measures of the theme above [context].
  static CarbonMetrics of(BuildContext context) =>
      CarbonTheme.of(context).metrics;

  /// A button's height: Carbon's default `lg` (48), at every density.
  final double buttonHeight;

  /// A small button's: Carbon's `sm` (32), its target 40 all the same.
  final double smallButtonHeight;

  /// A field's at the standard density: `lg` (48); `md` (40) at a desk.
  final double fieldHeight;

  /// A tag's: Carbon's `md` (24).
  final double tagHeight;

  /// A checkbox's side: Carbon's 16.
  final double checkSide;

  /// A radio button's side: Carbon's 18.
  final double radioSide;

  /// A toggle's track: Carbon's 48 × 24.
  final Size switchSize;

  /// A toggle's knob: Carbon's 18.
  final double switchThumb;

  /// A slider's thumb: Carbon's 14, round (20 while dragged or focused).
  final double sliderThumb;

  /// A content switcher's height at the standard density: `lg` (48);
  /// `md` (40) at a desk.
  final double segmentedHeight;

  /// The least space above and below a key's words inside its plane, 6
  /// (the cap-centred words keep 4 at least): at twice the text the plane
  /// grows round the text instead of touching them.
  final double labelInset;

  /// A selectable or dismissible tag's height when it acts as a chip:
  /// Carbon's `lg` tag (32), its target 40.
  final double chipHeight;

  /// A tab's height at the standard density: 48; a line tab's `md` (40)
  /// at a desk. A contained tab stays at Carbon's `lg` (48).
  final double tabHeight;

  /// The plate round a small control under a pointer or a finger (40
  /// across; 32 at a desk), as Material's state layer.
  final double stateLayerSize;

  /// The same as [stateLayerSize].
  @Deprecated('Use stateLayerSize. This was deprecated in carbon_ui 0.2.1.')
  double get stateWash => stateLayerSize;

  /// A copy with the given measures replaced.
  CarbonMetrics copyWith({
    double? buttonHeight,
    double? smallButtonHeight,
    double? fieldHeight,
    double? tagHeight,
    double? checkSide,
    double? radioSide,
    Size? switchSize,
    double? switchThumb,
    double? sliderThumb,
    double? segmentedHeight,
    double? labelInset,
    double? chipHeight,
    double? tabHeight,
    double? stateLayerSize,
    @Deprecated('Use stateLayerSize. This was deprecated in carbon_ui 0.2.1.')
    double? stateWash,
  }) => CarbonMetrics(
    buttonHeight: buttonHeight ?? this.buttonHeight,
    smallButtonHeight: smallButtonHeight ?? this.smallButtonHeight,
    fieldHeight: fieldHeight ?? this.fieldHeight,
    tagHeight: tagHeight ?? this.tagHeight,
    checkSide: checkSide ?? this.checkSide,
    radioSide: radioSide ?? this.radioSide,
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
  static CarbonMetrics lerp(CarbonMetrics a, CarbonMetrics b, double t) {
    if (identical(a, b)) return a;
    double l(double x, double y) => x + (y - x) * t;
    return CarbonMetrics(
      buttonHeight: l(a.buttonHeight, b.buttonHeight),
      smallButtonHeight: l(a.smallButtonHeight, b.smallButtonHeight),
      fieldHeight: l(a.fieldHeight, b.fieldHeight),
      tagHeight: l(a.tagHeight, b.tagHeight),
      checkSide: l(a.checkSide, b.checkSide),
      radioSide: l(a.radioSide, b.radioSide),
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
    radioSide,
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
      other is CarbonMetrics && listEquals(other._props, _props);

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
        DoubleProperty('fieldHeight', fieldHeight, defaultValue: d.fieldHeight),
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
}

/// Carbon's motion, from `@carbon/motion`: productive (quick, plain)
/// for the parts you work in, expressive for a modal arriving. Durations are
/// Carbon's tokens (fast-01 70 ms, fast-02 110, moderate-01 150,
/// moderate-02 240, slow-01 400, slow-02 700) and the curves its easings.
/// Each is a `RawMotion` on [CarbonThemeData.motion] ([standard] by
/// default): a timed curve, a spring, or [RawMotion.none]; [off] stills them
/// all. Reduce Motion stills them whatever is given.
///
/// | Token | Time | Curve | For |
/// |---|---|---|---|
/// | [press], [release] | fast-01, 70 ms | standard, productive | a key's or a row's fill |
/// | [focus] | none | | Carbon draws its focus border at once |
/// | [state] | fast-01, 70 ms | exit, productive | a toggle's knob, a box's tick, a tab's line |
/// | [panel] / [panelExit] | fast-02, 110 ms | entrance / exit, productive | a menu, a list box, a toast, an accordion |
/// | [sheet] / [sheetExit] | moderate-02, 240 ms | entrance / exit, expressive | a modal, a side panel, a sheet |
/// | [page] | moderate-02, 240 ms | entrance, productive | a page pushed |
///
/// ```dart
/// CarbonThemeData.white().copyWith(motion: CarbonMotion.off)
/// ```
///
/// {@category Theme}
@immutable
class CarbonMotion with Diagnosticable {
  /// Carbon's motion, each replaceable by any `RawMotion`.
  const CarbonMotion({
    this.press = const RawMotion.timed(duration: fast01, curve: standardCurve),
    this.release = const RawMotion.timed(
      duration: fast01,
      curve: standardCurve,
    ),
    this.state = const RawMotion.timed(duration: fast01, curve: exitCurve),
    this.focus = RawMotion.none,
    this.panel = const RawMotion.timed(duration: fast02, curve: entranceCurve),
    this.panelExit = const RawMotion.timed(duration: fast02, curve: exitCurve),
    this.sheet = const RawMotion.timed(
      duration: moderate02,
      curve: expressiveEntranceCurve,
    ),
    this.sheetExit = const RawMotion.timed(
      duration: moderate02,
      curve: expressiveExitCurve,
    ),
    this.page = const RawMotion.timed(
      duration: moderate02,
      curve: entranceCurve,
    ),
    this.theme = const RawMotion.timed(
      duration: moderate01,
      curve: standardCurve,
    ),
  });

  /// `$duration-fast-01`: 70 ms.
  static const Duration fast01 = Duration(milliseconds: 70);

  /// `$duration-fast-02`: 110 ms.
  static const Duration fast02 = Duration(milliseconds: 110);

  /// `$duration-moderate-01`: 150 ms.
  static const Duration moderate01 = Duration(milliseconds: 150);

  /// `$duration-moderate-02`: 240 ms.
  static const Duration moderate02 = Duration(milliseconds: 240);

  /// `$duration-slow-01`: 400 ms.
  static const Duration slow01 = Duration(milliseconds: 400);

  /// `$duration-slow-02`: 700 ms.
  static const Duration slow02 = Duration(milliseconds: 700);

  /// `motion(standard, productive)`: cubic-bezier(0.2, 0, 0.38, 0.9).
  static const Curve standardCurve = Cubic(0.2, 0, 0.38, 0.9);

  /// `motion(entrance, productive)`: cubic-bezier(0, 0, 0.38, 0.9).
  static const Curve entranceCurve = Cubic(0, 0, 0.38, 0.9);

  /// `motion(exit, productive)`: cubic-bezier(0.2, 0, 1, 0.9).
  static const Curve exitCurve = Cubic(0.2, 0, 1, 0.9);

  /// `motion(standard, expressive)`: cubic-bezier(0.4, 0.14, 0.3, 1).
  static const Curve expressiveStandardCurve = Cubic(0.4, 0.14, 0.3, 1);

  /// `motion(entrance, expressive)`: cubic-bezier(0, 0, 0.3, 1).
  static const Curve expressiveEntranceCurve = Cubic(0, 0, 0.3, 1);

  /// `motion(exit, expressive)`: cubic-bezier(0.4, 0.14, 1, 1).
  static const Curve expressiveExitCurve = Cubic(0.4, 0.14, 1, 1);

  /// Carbon's own motion.
  static const CarbonMotion standard = CarbonMotion();

  /// No motion: every part lands where it goes at once.
  static const CarbonMotion off = CarbonMotion(
    press: RawMotion.none,
    release: RawMotion.none,
    state: RawMotion.none,
    focus: RawMotion.none,
    panel: RawMotion.none,
    panelExit: RawMotion.none,
    sheet: RawMotion.none,
    sheetExit: RawMotion.none,
    page: RawMotion.none,
    theme: RawMotion.none,
  );

  /// The motion of the theme above [context].
  static CarbonMotion of(BuildContext context) =>
      CarbonTheme.of(context).motion;

  /// A key's or a row's tone going down under a finger.
  final RawMotion press;

  /// A key's tone coming back.
  final RawMotion release;

  /// A state changing: a thumb sliding, a box ticking, a tab's rule moving
  /// to the new tab.
  final RawMotion state;

  /// The focus border appearing after a key: none, as Carbon draws it.
  final RawMotion focus;

  /// A menu, a select's list, a toast, a row expanding.
  final RawMotion panel;

  /// [panel] leaving.
  final RawMotion panelExit;

  /// A sheet, a side panel or a dialog arriving.
  final RawMotion sheet;

  /// [sheet] leaving.
  final RawMotion sheetExit;

  /// A page pushed: the new one slides 24 px from the end and fades in;
  /// popping runs it back.
  final RawMotion page;

  /// The theme changing (another palette), as [AnimatedCarbonTheme] runs it;
  /// day to night turns on one frame.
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

  /// [focus] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get focusSpring => springOf(focus);

  /// [panel] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get panelSpring => springOf(panel);

  /// [sheet] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get sheetSpring => springOf(sheet);

  /// [theme] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get themeSpring => springOf(theme);

  /// A copy with the given motion replaced.
  CarbonMotion copyWith({
    RawMotion? press,
    RawMotion? release,
    RawMotion? state,
    RawMotion? focus,
    RawMotion? panel,
    RawMotion? panelExit,
    RawMotion? sheet,
    RawMotion? sheetExit,
    RawMotion? page,
    RawMotion? theme,
  }) => CarbonMotion(
    press: press ?? this.press,
    release: release ?? this.release,
    state: state ?? this.state,
    focus: focus ?? this.focus,
    panel: panel ?? this.panel,
    panelExit: panelExit ?? this.panelExit,
    sheet: sheet ?? this.sheet,
    sheetExit: sheetExit ?? this.sheetExit,
    page: page ?? this.page,
    theme: theme ?? this.theme,
  );

  List<Object> get _props => [
    press,
    release,
    state,
    focus,
    panel,
    panelExit,
    sheet,
    sheetExit,
    page,
    theme,
  ];

  @override
  bool operator ==(Object other) =>
      other is CarbonMotion && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = standard;
    for (final (name, value, own) in [
      ('press', press, d.press),
      ('release', release, d.release),
      ('state', state, d.state),
      ('focus', focus, d.focus),
      ('panel', panel, d.panel),
      ('panelExit', panelExit, d.panelExit),
      ('sheet', sheet, d.sheet),
      ('sheetExit', sheetExit, d.sheetExit),
      ('page', page, d.page),
      ('theme', theme, d.theme),
    ]) {
      properties.add(
        DiagnosticsProperty<RawMotion>(name, value, defaultValue: own),
      );
    }
  }
}

/// Carbon's shapes on ui_core's scheme: square by default, the radius open.
/// Carbon's own presets keep to the ranges below; any scheme an app gives
/// is drawn as given.
///
/// | Constant | Default | Range | Why |
/// |---|---|---|---|
/// | corner style | round | round | a radius softens a plane; a bevel or a notch would read as a cut |
/// | extraSmall (tags, checkboxes) | 0 | 0 to 4 | a small part stays a square |
/// | small (keys, fields, chips) | 0 | 0 to 8 | square keys keep the grid's edges true |
/// | medium (cards, tiles) | 0 | 0 to 8 | |
/// | large (dialogs, menus) | 0 | 0 to 12 | |
/// | extraLarge (sheets) | 0 | 0 to 16 | |
/// | full | half the short side | fixed | a radio stays a circle |
/// | stroke | 1 | 1 to 2 | a rule is a hairline; past 2 it shouts |
/// | depth | 0 | 0 | planes, not shadows: only a menu and a toast float |
/// | corners | per corner | per corner | Carbon's own parts keep theirs symmetric |
///
/// {@category Theme}
abstract final class CarbonShapes {
  /// Carbon's scheme: square corners, a 1 px rule, no depth.
  static const RawShapeScheme scheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
      extraLarge: 0,
    ),
    stroke: 1,
    depth: 0,
  );

  /// The ranges Carbon's design keeps its own scheme in ([scheme]'s
  /// table), for docs, an editor's sliders and the presets' tests. Nothing
  /// applies them: any scheme is drawn as given, and `shapeRanges.describe`
  /// lists what lies outside them.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand(0, 4),
    small: RawBand(0, 8),
    medium: RawBand(0, 8),
    large: RawBand(0, 12),
    extraLarge: RawBand(0, 16),
    stroke: RawBand(1, 2),
    depth: RawBand(0, 0),
  );
}

/// Carbon's whole theme: its colour tokens, its type, the density, the
/// shapes, the measures, the motion, and a style for each part.
///
/// [CarbonThemeData.light] and [CarbonThemeData.dark] are Carbon's own text colours
/// (a blue one). An app's own palette is a [CarbonThemeData] on its own
/// [CarbonColors] (from [CarbonColors.light] or [CarbonColors.dark] with
/// `copyWith`); [CarbonThemeData.from] recolours the accent alone and sets
/// an app's own surfaces.
///
/// ```dart
/// CarbonTheme(data: CarbonThemeData.light(), child: child)
/// ```
///
/// {@category Theme}
@immutable
class CarbonThemeData with Diagnosticable {
  /// Every setting given, each drawn as given.
  CarbonThemeData({
    required this.colors,
    CarbonTextTheme? textTheme,
    CarbonTextTheme? touchTextTheme,
    this._density,
    this.shapes = CarbonShapes.scheme,
    this.metrics = CarbonMetrics.standard,
    this.motion = CarbonMotion.standard,
    this.glyphs = CarbonGlyph.standard,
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
  }) : textTheme = textTheme ?? CarbonTextTheme.from(colors),
       touchTextTheme =
           touchTextTheme ?? (textTheme ?? CarbonTextTheme.from(colors)).touch;

  /// Carbon's White theme, the default in light mode.
  factory CarbonThemeData.white({RawDensity? density}) =>
      CarbonThemeData(colors: CarbonColors.white, density: density);

  /// Carbon's Gray 10 theme, light.
  factory CarbonThemeData.g10({RawDensity? density}) =>
      CarbonThemeData(colors: CarbonColors.g10, density: density);

  /// Carbon's Gray 90 theme, dark.
  factory CarbonThemeData.g90({RawDensity? density}) =>
      CarbonThemeData(colors: CarbonColors.g90, density: density);

  /// Carbon's Gray 100 theme, the default in dark mode.
  factory CarbonThemeData.g100({RawDensity? density}) =>
      CarbonThemeData(colors: CarbonColors.g100, density: density);

  /// The default in light mode: [CarbonThemeData.white].
  factory CarbonThemeData.light({RawDensity? density}) =>
      CarbonThemeData.white(density: density);

  /// The default in dark mode: [CarbonThemeData.g100].
  factory CarbonThemeData.dark({RawDensity? density}) =>
      CarbonThemeData.g100(density: density);

  /// [brightness]'s default theme: White or Gray 100.
  factory CarbonThemeData.of(Brightness brightness, {RawDensity? density}) =>
      brightness == Brightness.light
      ? CarbonThemeData.white(density: density)
      : CarbonThemeData.g100(density: density);

  /// Carbon's own palette, White in light mode and Gray 100 in dark mode, as ui_core's
  /// [RawNamedPalette], for an app's palette picker beside its own: its
  /// swatches are the interactive colour, layer 1 and the background.
  /// [CarbonThemeData.fromPalette] gives its theme, as [CarbonThemeData.of]
  /// does.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'white',
    label: 'White and Gray 100',
    swatches: [Color(0xFF0F62FE), Color(0xFFF4F4F4), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFF4589FF), Color(0xFF262626), Color(0xFF161616)],
  );

  /// [palette]'s theme for [brightness]. [defaultPalette] is Carbon's White
  /// and Gray 100. An app's own palette gives its first swatch the primary
  /// key's fill, with the interactive tokens drawn from it as
  /// [CarbonColors.from] draws them, and its last the background, which names
  /// the Carbon theme under it: Gray 10 in light mode or Gray 90 in dark mode where
  /// the background is theirs, else White or Gray 100. The layers, the borders
  /// and the text stays that theme's.
  ///
  /// ```dart
  /// const purple = RawNamedPalette(
  ///   id: 'purple',
  ///   label: 'Purple',
  ///   swatches: [Color(0xFF8A3FFC), Color(0xFFFFFFFF), Color(0xFFF4F4F4)],
  ///   darkSwatches: [Color(0xFFA56EFF), Color(0xFF393939), Color(0xFF262626)],
  /// );
  /// final theme = CarbonThemeData.fromPalette(purple, Brightness.dark);
  /// ```
  factory CarbonThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    RawDensity? density,
  }) {
    if (palette == defaultPalette) {
      return CarbonThemeData.of(brightness, density: density);
    }
    final inks = palette.swatchesFor(brightness);
    final day = brightness == Brightness.light;
    final ground = inks.isEmpty ? null : inks.last;
    final base = day
        ? (ground == CarbonColors.g10.background
              ? CarbonColors.g10
              : CarbonColors.white)
        : (ground == CarbonColors.g90.background
              ? CarbonColors.g90
              : CarbonColors.g100);
    return CarbonThemeData(
      colors: inks.isEmpty
          ? base
          : CarbonColors.from(base: base, primary: inks.first),
      density: density,
    );
  }

  /// A brand's Carbon: Carbon's default theme for [brightness] (or [base])
  /// with [primary] as the primary key and the interactive tokens drawn from
  /// it ([CarbonColors.from]), set in the app's own [typeface] when given.
  /// [fontFamilyFallback] follows the surface, for the scripts it does not
  /// draw. The layers, the borders and the grid stay Carbon's whatever the
  /// surface.
  ///
  /// ```dart
  /// CarbonThemeData.from(brightness: Brightness.light, primary: const Color(0xFF8A3FFC), typeface: const RawTypeface(family: 'Inter', capHeight: 0.728))
  /// ```
  factory CarbonThemeData.from({
    Brightness brightness = Brightness.light,
    CarbonColors? base,
    Color? primary,
    Color? interactive,
    RawTypeface? typeface,
    RawTypeface? monoTypeface,
    List<String>? fontFamilyFallback,
    RawDensity? density,
  }) {
    final start = base ?? CarbonColors.of(brightness);
    final colors = primary == null
        ? (interactive == null
              ? start
              : start.copyWith(
                  interactive: interactive,
                  borderInteractive: interactive,
                ))
        : CarbonColors.from(
            base: start,
            primary: primary,
            interactive: interactive,
          );
    return CarbonThemeData(
      colors: colors,
      textTheme:
          typeface == null && monoTypeface == null && fontFamilyFallback == null
          ? null
          : CarbonTextTheme.from(
              colors,
              typeface: typeface,
              monoTypeface: monoTypeface,
              fontFamilyFallback: fontFamilyFallback ?? const [],
            ),
      density: density,
    );
  }

  /// Carbon's colour tokens: one of its four themes, or an app's own.
  final CarbonColors colors;

  /// The type a desk reads (body at 14/20). Under [CarbonTheme], a phone's
  /// theme carries [touchTextTheme] here.
  final CarbonTextTheme textTheme;

  /// The type a phone reads (body and keys at 16/24): [textTheme].touch
  /// unless given.
  final CarbonTextTheme touchTextTheme;

  final RawDensity? _density;

  /// How tight the controls stand. Left unset, [CarbonTheme] picks:
  /// [RawDensity.standard] (48 px keys) on a touch platform or in a window
  /// under 600 wide, [RawDensity.compact] (40) otherwise; outside a
  /// [CarbonTheme], the platform's.
  RawDensity get density => _density ?? RawDensity.adaptivePlatformDensity;

  /// Whether [density] was given, not picked by [CarbonTheme].
  bool get hasDensity => _density != null;

  /// The corner steps, the line's width and depth, as given
  /// ([CarbonShapes.shapeRanges] holds Carbon's own ranges).
  final RawShapeScheme shapes;

  /// The parts' heights and sizes ([CarbonMetrics.standard], Carbon's own,
  /// by default), each taken as given.
  final CarbonMetrics metrics;

  /// The springs the parts move on ([CarbonMotion.standard] by default;
  /// [CarbonMotion.off] stills them all).
  final CarbonMotion motion;

  /// The glyphs the parts draw by role (a close, the chevrons, a check, a
  /// field's search mark): Carbon's icons by default
  /// ([CarbonGlyph.standard]). `glyphs.merge` swaps a role.
  ///
  /// ```dart
  /// CarbonThemeData.light().copyWith(glyphs: CarbonGlyph.standard.merge(RawGlyphs.icons({RawGlyph.close: myClose})))
  /// ```
  final RawGlyphs glyphs;

  /// An app's own values riding on the theme, read with [extension].
  final RawThemeExtensions extensions;

  /// The extension of type [T] given in [extensions], or null:
  /// `CarbonTheme.of(context).extension<Brand>()` finds an app's `Brand`.
  T? extension<T>() => extensions.get<T>();

  /// [CarbonButton]: a square key on the tonal plane.
  final CarbonStyle? buttonStyle;

  /// [CarbonButton.primary]: the main action, filled with the text colour.
  final CarbonStyle? primaryButtonStyle;

  /// [CarbonButton.text]: words alone.
  final CarbonStyle? textButtonStyle;

  /// [CarbonIconButton].
  final CarbonStyle? iconButtonStyle;

  /// [CarbonTextField] and [CarbonSelect]'s box.
  final CarbonStyle? textFieldStyle;

  /// [CarbonCheckbox], [CarbonRadioGroup] and [CarbonSwitch].
  final CarbonStyle? toggleStyle;

  /// [CarbonSegmentedButton].
  final CarbonStyle? segmentedStyle;

  /// [CarbonChip].
  final CarbonStyle? chipStyle;

  /// [CarbonTabBar].
  final CarbonStyle? tabStyle;

  /// [CarbonListTile].
  final CarbonStyle? listTileStyle;

  /// [CarbonCard].
  final CarbonStyle? cardStyle;

  /// [CarbonAppBar].
  final CarbonStyle? appBarStyle;

  /// The bar, rail and side column of places.
  final CarbonStyle? navigationStyle;

  /// [CarbonDialog] and [CarbonSheet].
  final CarbonStyle? dialogStyle;

  /// A toast.
  final CarbonStyle? toastStyle;

  /// [CarbonTag].
  final CarbonStyle? tagStyle;

  /// [CarbonSlider].
  final CarbonStyle? sliderStyle;

  /// [CarbonProgressBar].
  final CarbonStyle? progressStyle;

  /// [CarbonButtonGroup], over [buttonStyle].
  final CarbonStyle? buttonGroupStyle;

  /// [CarbonSplitButton], over [primaryButtonStyle] (or [buttonStyle] for a plain one).
  final CarbonStyle? splitButtonStyle;

  /// [CarbonLink], over [textButtonStyle].
  final CarbonStyle? linkStyle;

  /// [CarbonKbd].
  final CarbonStyle? kbdStyle;

  /// [CarbonCheckbox], over [toggleStyle].
  final CarbonStyle? checkboxStyle;

  /// [CarbonSwitch], over [toggleStyle].
  final CarbonStyle? switchStyle;

  /// [CarbonRadioGroup]'s radios, over [toggleStyle].
  final CarbonStyle? radioStyle;

  /// [CarbonPaletteSwatch].
  final CarbonStyle? swatchStyle;

  /// [CarbonSelect]: its field and its list.
  final CarbonStyle? selectStyle;

  /// [CarbonCombobox]: its field and its list.
  final CarbonStyle? comboboxStyle;

  /// [CarbonTagInput]: its field, its tags and its list.
  final CarbonStyle? tagInputStyle;

  /// [CarbonNumberField].
  final CarbonStyle? numberFieldStyle;

  /// [CarbonOtpField]'s boxes.
  final CarbonStyle? otpFieldStyle;

  /// [CarbonInputGroup].
  final CarbonStyle? inputGroupStyle;

  /// [CarbonFileUpload].
  final CarbonStyle? fileUploadStyle;

  /// [CarbonDatePicker] and [CarbonDateRangePicker]: the field and the sheet of days it opens.
  final CarbonStyle? datePickerStyle;

  /// [CarbonTimeField].
  final CarbonStyle? timeFieldStyle;

  /// [CarbonCalendar] (and a date picker's days).
  final CarbonStyle? calendarStyle;

  /// [CarbonWheelPicker].
  final CarbonStyle? wheelPickerStyle;

  /// [CarbonColorPicker].
  final CarbonStyle? colorPickerStyle;

  /// [CarbonRating].
  final CarbonStyle? ratingStyle;

  /// [CarbonMenu], [CarbonContextMenu] and [CarbonMenuBar]'s menus.
  final CarbonStyle? menuStyle;

  /// [CarbonPopover] and [CarbonHoverCard].
  final CarbonStyle? popoverStyle;

  /// [CarbonTooltip].
  final CarbonStyle? tooltipStyle;

  /// [CarbonSectionHeader].
  final CarbonStyle? sectionHeaderStyle;

  /// [CarbonDivider].
  final CarbonStyle? dividerStyle;

  /// [CarbonListGroup].
  final CarbonStyle? listGroupStyle;

  /// [CarbonStat].
  final CarbonStyle? statStyle;

  /// [CarbonSpinner].
  final CarbonStyle? spinnerStyle;

  /// [CarbonTimeline].
  final CarbonStyle? timelineStyle;

  /// [CarbonAvatar] and [CarbonAvatarGroup].
  final CarbonStyle? avatarStyle;

  /// [CarbonBadge].
  final CarbonStyle? badgeStyle;

  /// [CarbonMedia].
  final CarbonStyle? mediaStyle;

  /// [CarbonStatusView].
  final CarbonStyle? statusViewStyle;

  /// [CarbonDescriptionList].
  final CarbonStyle? descriptionListStyle;

  /// [CarbonSkeleton].
  final CarbonStyle? skeletonStyle;

  /// [CarbonMeter].
  final CarbonStyle? meterStyle;

  /// [CarbonBanner].
  final CarbonStyle? bannerStyle;

  /// [CarbonDisclosure].
  final CarbonStyle? disclosureStyle;

  /// [CarbonTable].
  final CarbonStyle? tableStyle;

  /// [CarbonDataTable].
  final CarbonStyle? dataTableStyle;

  /// [CarbonTree].
  final CarbonStyle? treeStyle;

  /// [CarbonReorderableList].
  final CarbonStyle? reorderableListStyle;

  /// [CarbonSwipeRow]'s actions.
  final CarbonStyle? swipeActionsStyle;

  /// [CarbonCarousel].
  final CarbonStyle? carouselStyle;

  /// [CarbonScrollArea]'s bar.
  final CarbonStyle? scrollAreaStyle;

  /// [CarbonSplitView].
  final CarbonStyle? splitViewStyle;

  /// [CarbonPullToRefresh]'s mark.
  final CarbonStyle? refreshIndicatorStyle;

  /// [CarbonScaffold].
  final CarbonStyle? scaffoldStyle;

  /// [CarbonScreen].
  final CarbonStyle? screenStyle;

  /// [CarbonBreadcrumb].
  final CarbonStyle? breadcrumbStyle;

  /// [CarbonPagination].
  final CarbonStyle? paginationStyle;

  /// [CarbonStepProgress].
  final CarbonStyle? stepProgressStyle;

  /// [CarbonPageDots].
  final CarbonStyle? pageDotsStyle;

  /// [CarbonMenuBar].
  final CarbonStyle? menuBarStyle;

  /// [CarbonCommandPalette].
  final CarbonStyle? commandPaletteStyle;

  /// [CarbonSheet] and the sheets [showCarbonBottomSheet] and [showCarbonSideSheet] open, over [dialogStyle].
  final CarbonStyle? sheetStyle;

  /// [showCarbonActionSheet].
  final CarbonStyle? actionSheetStyle;

  /// The charts' frames and words.
  final CarbonStyle? chartStyle;

  /// The line's width.
  double get stroke => shapes.stroke ?? 1;

  /// A button's height: [CarbonMetrics.buttonHeight] (Carbon's `lg`, 48)
  /// at every density, as Carbon's default button.
  double get controlHeight => metrics.buttonHeight;

  /// A field's height at [density]: `lg` (48) at the standard density,
  /// `md` (40) at a desk's compact one.
  double get fieldHeight => density.height(metrics.fieldHeight, least: 32);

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
  CarbonThemeData copyWith({
    CarbonColors? colors,
    CarbonTextTheme? textTheme,
    CarbonTextTheme? touchTextTheme,
    RawDensity? density,
    RawShapeScheme? shapes,
    CarbonMetrics? metrics,
    CarbonMotion? motion,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    CarbonStyle? buttonStyle,
    CarbonStyle? primaryButtonStyle,
    CarbonStyle? textButtonStyle,
    CarbonStyle? iconButtonStyle,
    CarbonStyle? textFieldStyle,
    CarbonStyle? toggleStyle,
    CarbonStyle? segmentedStyle,
    CarbonStyle? chipStyle,
    CarbonStyle? tabStyle,
    CarbonStyle? listTileStyle,
    CarbonStyle? cardStyle,
    CarbonStyle? appBarStyle,
    CarbonStyle? navigationStyle,
    CarbonStyle? dialogStyle,
    CarbonStyle? toastStyle,
    CarbonStyle? tagStyle,
    CarbonStyle? sliderStyle,
    CarbonStyle? progressStyle,
    CarbonStyle? buttonGroupStyle,
    CarbonStyle? splitButtonStyle,
    CarbonStyle? linkStyle,
    CarbonStyle? kbdStyle,
    CarbonStyle? checkboxStyle,
    CarbonStyle? switchStyle,
    CarbonStyle? radioStyle,
    CarbonStyle? swatchStyle,
    CarbonStyle? selectStyle,
    CarbonStyle? comboboxStyle,
    CarbonStyle? tagInputStyle,
    CarbonStyle? numberFieldStyle,
    CarbonStyle? otpFieldStyle,
    CarbonStyle? inputGroupStyle,
    CarbonStyle? fileUploadStyle,
    CarbonStyle? datePickerStyle,
    CarbonStyle? timeFieldStyle,
    CarbonStyle? calendarStyle,
    CarbonStyle? wheelPickerStyle,
    CarbonStyle? colorPickerStyle,
    CarbonStyle? ratingStyle,
    CarbonStyle? menuStyle,
    CarbonStyle? popoverStyle,
    CarbonStyle? tooltipStyle,
    CarbonStyle? sectionHeaderStyle,
    CarbonStyle? dividerStyle,
    CarbonStyle? listGroupStyle,
    CarbonStyle? statStyle,
    CarbonStyle? spinnerStyle,
    CarbonStyle? timelineStyle,
    CarbonStyle? avatarStyle,
    CarbonStyle? badgeStyle,
    CarbonStyle? mediaStyle,
    CarbonStyle? statusViewStyle,
    CarbonStyle? descriptionListStyle,
    CarbonStyle? skeletonStyle,
    CarbonStyle? meterStyle,
    CarbonStyle? bannerStyle,
    CarbonStyle? disclosureStyle,
    CarbonStyle? tableStyle,
    CarbonStyle? dataTableStyle,
    CarbonStyle? treeStyle,
    CarbonStyle? reorderableListStyle,
    CarbonStyle? swipeActionsStyle,
    CarbonStyle? carouselStyle,
    CarbonStyle? scrollAreaStyle,
    CarbonStyle? splitViewStyle,
    CarbonStyle? refreshIndicatorStyle,
    CarbonStyle? scaffoldStyle,
    CarbonStyle? screenStyle,
    CarbonStyle? breadcrumbStyle,
    CarbonStyle? paginationStyle,
    CarbonStyle? stepProgressStyle,
    CarbonStyle? pageDotsStyle,
    CarbonStyle? menuBarStyle,
    CarbonStyle? commandPaletteStyle,
    CarbonStyle? sheetStyle,
    CarbonStyle? actionSheetStyle,
    CarbonStyle? chartStyle,
  }) => CarbonThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? (colors == null ? this.textTheme : null),
    touchTextTheme:
        touchTextTheme ??
        (colors == null && textTheme == null ? this.touchTextTheme : null),
    density: density ?? _density,
    shapes: shapes ?? this.shapes,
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

  /// Between [a] and [b] at [t]: the text colours, the type, the density, the
  /// shapes, the measures; the
  /// motion and each part's style are [a]'s to the middle, then [b]'s.
  static CarbonThemeData lerp(CarbonThemeData a, CarbonThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    // A shadow lerps to null only where [near]'s is null: copyWith keeps it.
    return near.copyWith(
      colors: CarbonColors.lerp(a.colors, b.colors, t),
      textTheme: CarbonTextTheme.lerp(a.textTheme, b.textTheme, t),
      touchTextTheme: CarbonTextTheme.lerp(
        a.touchTextTheme,
        b.touchTextTheme,
        t,
      ),
      density: a._density == null && b._density == null
          ? null
          : RawDensity.lerp(a.density, b.density, t),
      shapes: RawShapeScheme.lerp(a.shapes, b.shapes, t),
      metrics: CarbonMetrics.lerp(a.metrics, b.metrics, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
    );
  }

  List<Object?> get _props => [
    colors,
    textTheme,
    touchTextTheme,
    _density,
    shapes,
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
      other is CarbonThemeData && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<CarbonColors>('colors', colors))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapes', shapes))
      ..add(
        DiagnosticsProperty<CarbonMetrics>(
          'metrics',
          metrics,
          defaultValue: CarbonMetrics.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<CarbonMotion>(
          'motion',
          motion,
          defaultValue: CarbonMotion.standard,
        ),
      );
  }
}

/// Installs [data] for [child], as Material's `Theme` does, with ui_core's
/// spacing and minimum tap targets, the default words and icons, and a Material
/// theme under it (no splash, Carbon's page change) for any Material part
/// an app keeps.
///
/// ```dart
/// CarbonTheme(data: CarbonThemeData.dark(), child: page)
/// ```
///
/// {@category Theme}
class CarbonTheme extends StatelessWidget {
  /// Carbon in [data] for [child].
  const CarbonTheme({super.key, required this.data, required this.child});

  /// The theme.
  final CarbonThemeData data;

  /// What wears it.
  final Widget child;

  /// Carbon's minimum tap targets: none. Carbon's controls carry their own sizes (a
  /// small button 32, a field 40, a large one 48, a link its line), under a
  /// finger as under a pointer, laid out as Carbon lays them. An app that
  /// wants bigger targets raises them under its own [RawTapTargetScope]:
  ///
  /// ```dart
  /// RawTapTargetScope(
  ///   targets: const RawTapTargets(touch: Size.square(48)),
  ///   child: app,
  /// )
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(
    touch: Size.zero,
    pointer: Size.zero,
  );

  static final CarbonThemeData _fallback = CarbonThemeData.light();

  /// The theme above [context], or the look in light mode when there is none.
  static CarbonThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static CarbonThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InheritedCarbonTheme>()?.data;

  /// [data] as the window and the platform above [context] read it: a
  /// phone's (a touch platform, or a window under 600 wide) at
  /// [RawDensity.standard] with [CarbonThemeData.touchTextTheme], a desk's
  /// at [RawDensity.compact] with [CarbonThemeData.textTheme]. A density
  /// [data] gives is kept, and its type follows it (standard or roomier
  /// reads as a phone).
  static CarbonThemeData resolve(CarbonThemeData data, BuildContext context) {
    final bool touch;
    if (data.hasDensity) {
      touch = data.density.vertical >= 0;
    } else {
      final width = MediaQuery.maybeSizeOf(context)?.width;
      touch =
          RawInput.forPlatform(defaultTargetPlatform) == RawInput.touch ||
          (width != null && width < 600);
    }
    final metrics = !touch && data.metrics == CarbonMetrics.standard
        ? CarbonMetrics.pointer
        : data.metrics;
    return data.copyWith(
      density: data.hasDensity
          ? null
          : touch
          ? RawDensity.standard
          : RawDensity.compact,
      textTheme: touch ? data.touchTextTheme : data.textTheme,
      touchTextTheme: data.touchTextTheme,
      metrics: metrics,
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolved = resolve(data, context);
    final colors = resolved.colors;
    final bridge = _bridges[resolved] ??= _materialUnder(resolved);
    final outer = Theme.of(context).pageTransitionsTheme;
    final material =
        outer == const PageTransitionsTheme() ||
            outer == bridge.pageTransitionsTheme
        ? bridge
        : bridge.copyWith(pageTransitionsTheme: outer);
    Widget under = _InheritedCarbonTheme(
      theme: this,
      data: resolved,
      child: Theme(
        data: material,
        child: RawSpacingScope(
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: tapTargets,
            child: DefaultSelectionStyle(
              cursorColor: colors.interactive,
              selectionColor: colors.interactive.withValues(alpha: 0.26),
              child: IconTheme(
                data: IconThemeData(color: colors.textPrimary, size: 20),
                child: DefaultTextStyle(
                  style: resolved.textTheme.body01,
                  child: RawTypefaceScope.merge(
                    typefaces: resolved.textTheme.typefaces,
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

  static final Expando<ThemeData> _bridges = Expando('CarbonTheme bridges');

  static ThemeData _materialUnder(CarbonThemeData data) {
    final colors = data.colors;
    return ThemeData(
      brightness: colors.brightness,
      fontFamily: data.textTheme.body01.fontFamily,
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: carbonPageTransitions,
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.layer01,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.interactive,
        brightness: colors.brightness,
        primary: colors.interactive,
        onPrimary: colors.textOnColor,
        surface: colors.background,
        onSurface: colors.textPrimary,
        error: colors.supportError,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.interactive,
        selectionColor: colors.interactive.withValues(alpha: 0.26),
        selectionHandleColor: colors.interactive,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CarbonThemeData>('data', data));
  }
}

class _InheritedCarbonTheme extends InheritedTheme {
  const _InheritedCarbonTheme({
    required this.theme,
    required this.data,
    required super.child,
  });

  final CarbonTheme theme;

  // The theme as resolved for the window ([CarbonTheme.resolve]).
  final CarbonThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      CarbonTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedCarbonTheme old) => data != old.data;
}

/// [CarbonTheme] that moves to a new [data] (one palette to another, a new
/// density) on a calm spring, the page and every part on it on
/// the one timing; at once under Reduce Motion. Day to night, and night to
/// day, change on one frame: background and text colour cross on the way, and no frame
/// shows words on a background of their own grey.
///
/// ```dart
/// AnimatedCarbonTheme(data: night ? CarbonThemeData.dark() : CarbonThemeData.light(), child: page)
/// ```
///
/// {@category Theme}
class AnimatedCarbonTheme extends StatefulWidget {
  /// Moves to [data] whenever it changes.
  const AnimatedCarbonTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to arrive at.
  final CarbonThemeData data;

  /// What wears it.
  final Widget child;

  @override
  State<AnimatedCarbonTheme> createState() => _AnimatedCarbonThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CarbonThemeData>('data', data));
  }
}

class _AnimatedCarbonThemeState extends State<AnimatedCarbonTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late CarbonThemeData _from = widget.data;
  late CarbonThemeData _to = widget.data;

  @override
  void didUpdateWidget(AnimatedCarbonTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = CarbonThemeData.lerp(_from, _to, _t.value);
    final turns = widget.data.colors.brightness != _from.colors.brightness;
    _to = widget.data;
    // Day to night turns on one frame: a lerp of the ground and the ink
    // passes through frames where the words are the ground's own grey.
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
    builder: (context, child) => CarbonTheme(
      data: _t.value >= 1 ? _to : CarbonThemeData.lerp(_from, _to, _t.value),
      child: child!,
    ),
    child: widget.child,
  );
}

/// Reads Carbon's theme from a [BuildContext].
///
/// {@category Theme}
extension CarbonThemeContext on BuildContext {
  /// [CarbonTheme.of] this context.
  CarbonThemeData get carbonTheme => CarbonTheme.of(this);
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
