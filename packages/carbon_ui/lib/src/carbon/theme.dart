/// Carbon's theme: its colours, text styles, spacing, sizes, animations, shapes
/// and the style of each component.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'icons.dart' show CarbonGlyph;
import 'parts/fonts.dart';

part 'colors.dart';

/// The style of a component, as its `style:` or for all of a kind in
/// [CarbonThemeData]. Each property can depend on the state, and null leaves
/// the default.
///
/// Components use `backgroundColor`, `foregroundColor`, `iconColor`,
/// `sideColor`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
/// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
/// `shadows` and `overlayColor`. Where one differs, its `style` says so.
///
/// ```dart
/// final wide = CarbonStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
///
/// {@category Theme}
typedef CarbonStyle = RawStyle;

/// How much room controls take: [RawDensity.standard], [RawDensity.comfortable]
/// or [RawDensity.compact]. Fields, tabs and segmented buttons are 48, 44 or 40
/// high.
///
/// When it isn't set, a [CarbonTheme] uses standard on a phone, a tablet or in
/// a window narrower than 600, and compact otherwise.
///
/// {@category Theme}
typedef CarbonDensity = RawDensity;

/// The colours of Carbon's layers by number, where 0 is the page, 1 a card on
/// it, and 2 a card on that one. `CarbonLayer.levelOf(context)` is the number
/// at a place.
///
/// ```dart
/// final plane = CarbonTheme.of(context).colors.layerAt(CarbonLayer.levelOf(context) + 1);
/// ```
///
/// {@category Theme}
extension CarbonLayering on CarbonColors {
  /// The background of layer [level], up to 3; 0 is the page.
  Color layerAt(int level) => switch (level) {
    <= 0 => background,
    1 => layer01,
    2 => layer02,
    _ => layer03,
  };

  /// The colour of [layerAt] while the mouse is over it.
  Color layerHoverAt(int level) => switch (level) {
    <= 0 => backgroundHover,
    1 => layerHover01,
    2 => layerHover02,
    _ => layerHover03,
  };

  /// The colour of [layerAt] while pressed.
  Color layerActiveAt(int level) => switch (level) {
    <= 0 => backgroundActive,
    1 => layerActive01,
    2 => layerActive02,
    _ => layerActive03,
  };

  /// The colour of [layerAt] when selected.
  Color layerSelectedAt(int level) => switch (level) {
    <= 0 => backgroundSelected,
    1 => layerSelected01,
    2 => layerSelected02,
    _ => layerSelected03,
  };

  /// The colour of [layerAt] when selected, while the mouse is over it.
  Color layerSelectedHoverAt(int level) => switch (level) {
    <= 0 => backgroundSelectedHover,
    1 => layerSelectedHover01,
    2 => layerSelectedHover02,
    _ => layerSelectedHover03,
  };

  /// A stronger grey on layer [level], such as for a small label.
  Color layerAccentAt(int level) => switch (level) {
    <= 1 => layerAccent01,
    2 => layerAccent02,
    _ => layerAccent03,
  };

  /// The background of a field that is on layer [level].
  Color fieldAt(int level) => switch (level) {
    <= 0 => field01,
    1 => field02,
    _ => field03,
  };

  /// The colour of [fieldAt] while the mouse is over it.
  Color fieldHoverAt(int level) => switch (level) {
    <= 0 => fieldHover01,
    1 => fieldHover02,
    _ => fieldHover03,
  };

  /// The colour of a thin line on layer [level].
  Color borderSubtleAt(int level) => switch (level) {
    <= 0 => borderSubtle00,
    1 => borderSubtle01,
    2 => borderSubtle02,
    _ => borderSubtle03,
  };

  /// The colour of a strong line, such as below a field or around a checkbox.
  /// [level] is the layer of the field itself: 1 for one on the page.
  Color borderStrongAt(int level) => switch (level) {
    <= 1 => borderStrong01,
    2 => borderStrong02,
    _ => borderStrong03,
  };

  /// The colour of a card's border on layer [level].
  Color borderTileAt(int level) => switch (level) {
    <= 1 => borderTile01,
    2 => borderTile02,
    _ => borderTile03,
  };

  /// The shadow of what floats over the page: a menu, a popover or a toast.
  List<BoxShadow> get dropShadow => [
    BoxShadow(color: shadow, blurRadius: 4.33, offset: const Offset(0, 2)),
  ];
}

// A brand's colours on [base]: Carbon's interactive tokens drawn from
// [primary] by the steps Carbon's own take from Blue 60 (hover a tenth to
// black, Blue 80 for a press, Blue 70 for a link's hover, Blue 20 for the
// highlight in light mode; Blue 50 for the interactive colour and Blue 40 for a
// link in dark mode).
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

/// Digits of equal width, so that numbers below each other align.
///
/// ```dart
/// Text('1,204', style: CarbonTheme.of(context).textTheme.bodyCompact01.tabular)
/// ```
///
/// {@category Theme}
extension CarbonFigures on TextStyle {
  /// This style with digits of equal width.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// The text styles, by Carbon's own names: `body-compact-01` is
/// [bodyCompact01]. They use IBM Plex Sans, and IBM Plex Mono for code.
///
/// On a phone, text of 14 is 16; see [touch].
///
/// ```dart
/// Text('Today', style: CarbonTheme.of(context).textTheme.heading04)
/// ```
///
/// {@category Theme}
@immutable
class CarbonTextTheme with Diagnosticable {
  /// A set of text styles. To change only the font or the colours use
  /// [CarbonTextTheme.from].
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

  /// IBM Plex Sans, with IBM Plex Sans Arabic for Arabic. It comes with the
  /// package.
  static const RawTypeface plexSans = RawTypeface(
    family: carbonTextFamily,
    package: carbonFontPackage,
    fallback: [_arabicName],
    capHeight: carbonTextCapHeightFactor,
  );

  /// IBM Plex Mono, for code. It comes with the package.
  static const RawTypeface plexMono = RawTypeface(
    family: carbonMonoFamily,
    package: carbonFontPackage,
    fallback: [_arabicName],
    capHeight: carbonTextCapHeightFactor,
  );

  static const String _arabicName = carbonFontPackage == null
      ? carbonArabicFamily
      : 'packages/$carbonFontPackage/$carbonArabicFamily';

  /// Carbon's text styles in [colors], with your own font as [typeface] and
  /// [monoTypeface]. [fontFamilyFallback] are the fonts for languages that
  /// these don't have, such as Chinese.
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
      fontFamilyFallback: rawWithKeySigns(
        f.fallback.isEmpty ? null : f.fallback,
      ),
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

  /// The label of a field, a tag or a caption: size 12.
  final TextStyle label01;

  /// A larger label: size 14.
  final TextStyle label02;

  /// The help text below a field: size 12.
  final TextStyle helperText01;

  /// A larger help text: size 14.
  final TextStyle helperText02;

  /// Legal text: size 12.
  final TextStyle legal01;

  /// Larger legal text: size 14.
  final TextStyle legal02;

  /// A button, a tab, a menu item or a field, on one line: size 14.
  final TextStyle bodyCompact01;

  /// The same on one line, in size 16.
  final TextStyle bodyCompact02;

  /// Text to read: size 14.
  final TextStyle body01;

  /// Text to read in size 16.
  final TextStyle body02;

  /// Code, in IBM Plex Mono: size 12.
  final TextStyle code01;

  /// Larger code: size 14.
  final TextStyle code02;

  /// The heading of a card or a section, on one line: size 14, semibold.
  final TextStyle headingCompact01;

  /// The same on one line, in size 16.
  final TextStyle headingCompact02;

  /// A small heading: size 14, semibold.
  final TextStyle heading01;

  /// A heading: size 16, semibold.
  final TextStyle heading02;

  /// The title of a dialog or a sheet: size 20.
  final TextStyle heading03;

  /// The title of a page: size 28.
  final TextStyle heading04;

  /// A large title: size 32.
  final TextStyle heading05;

  /// A very large, light title: size 42.
  final TextStyle heading06;

  /// The largest title, light: size 54.
  final TextStyle heading07;

  /// The font of all styles except code.
  final RawTypeface typeface;

  /// The font of code.
  final RawTypeface monoTypeface;

  /// The height of a capital letter as a share of the font size, for
  /// `RawCapCenter`.
  double get textCapHeightFactor =>
      typeface.capHeight ?? carbonTextCapHeightFactor;

  /// Both fonts, for a `RawTypefaceScope`.
  List<RawTypeface> get typefaces => [typeface, monoTypeface];

  /// The text styles of a phone: [bodyCompact01], [body01], [headingCompact01]
  /// and [heading01] in size 16. A [CarbonTheme] uses them there by itself.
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

  /// A copy with the given styles replaced.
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

  /// Between [a] and [b] at [t]. The font changes at once, halfway.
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

  /// These styles in the colours of [to] instead of [from]; a colour of your
  /// own stays.
  CarbonTextTheme _recoloured(CarbonColors from, CarbonColors to) {
    Color textPrimary(CarbonColors c) => c.textPrimary;
    Color textSecondary(CarbonColors c) => c.textSecondary;
    Color textHelper(CarbonColors c) => c.textHelper;
    // Its own colour first: two of them may be the same.
    TextStyle on(TextStyle style, Color Function(CarbonColors c) own) {
      for (final ink in [own, textPrimary, textSecondary, textHelper]) {
        if (style.color == ink(from)) return style.copyWith(color: ink(to));
      }
      return style;
    }

    return CarbonTextTheme(
      label01: on(label01, textSecondary),
      label02: on(label02, textSecondary),
      helperText01: on(helperText01, textHelper),
      helperText02: on(helperText02, textHelper),
      legal01: on(legal01, textPrimary),
      legal02: on(legal02, textPrimary),
      bodyCompact01: on(bodyCompact01, textPrimary),
      bodyCompact02: on(bodyCompact02, textPrimary),
      body01: on(body01, textPrimary),
      body02: on(body02, textPrimary),
      code01: on(code01, textPrimary),
      code02: on(code02, textPrimary),
      headingCompact01: on(headingCompact01, textPrimary),
      headingCompact02: on(headingCompact02, textPrimary),
      heading01: on(heading01, textPrimary),
      heading02: on(heading02, textPrimary),
      heading03: on(heading03, textPrimary),
      heading04: on(heading04, textPrimary),
      heading05: on(heading05, textPrimary),
      heading06: on(heading06, textPrimary),
      heading07: on(heading07, textPrimary),
      typeface: typeface,
      monoTypeface: monoTypeface,
    );
  }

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

/// Carbon's spacing, by its own names: `spacing-05` is [spacing05]. The steps
/// are 2, 4, 8, 12, 16, 24, 32, 40, 48, 64, 80, 96 and 160, as in
/// `@carbon/layout`. [pageMargin] is the space beside a page's content.
///
/// {@category Theme}
abstract final class CarbonSpacing {
  /// 2; Carbon's `spacing-01`.
  static const double spacing01 = 2;

  /// 4; Carbon's `spacing-02`.
  static const double spacing02 = 4;

  /// 8; Carbon's `spacing-03`.
  static const double spacing03 = 8;

  /// 12; Carbon's `spacing-04`.
  static const double spacing04 = 12;

  /// 16; Carbon's `spacing-05`.
  static const double spacing05 = 16;

  /// 24; Carbon's `spacing-06`.
  static const double spacing06 = 24;

  /// 32; Carbon's `spacing-07`.
  static const double spacing07 = 32;

  /// 40; Carbon's `spacing-08`.
  static const double spacing08 = 40;

  /// 48; Carbon's `spacing-09`.
  static const double spacing09 = 48;

  /// 64; Carbon's `spacing-10`.
  static const double spacing10 = 64;

  /// 80; Carbon's `spacing-11`.
  static const double spacing11 = 80;

  /// 96; Carbon's `spacing-12`.
  static const double spacing12 = 96;

  /// 160; Carbon's `spacing-13`.
  static const double spacing13 = 160;

  /// The space beside a page's content in a window of [width]: 16, and 32 from
  /// 672.
  static double pageMargin(double width) => width < 672 ? spacing05 : spacing07;
}

/// The sizes of components, which an app can replace in
/// [CarbonThemeData.metrics].
///
/// ```dart
/// CarbonThemeData.light().copyWith(metrics: CarbonMetrics.standard.copyWith(buttonHeight: 52))
/// ```
///
/// {@category Theme}
@immutable
class CarbonMetrics with Diagnosticable {
  /// Carbon's sizes, unless you give others.
  const CarbonMetrics({
    this.buttonHeight = 48,
    this.smallButtonHeight = 32,
    this.fieldHeight = 48,
    @Deprecated(
      'CarbonTag.size sets the height of a tag. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    this.tagHeight = 24,
    this.checkSide = 16,
    this.radioSide = 18,
    this.switchSize = const Size(48, 24),
    this.switchThumb = 18,
    this.sliderThumb = 14,
    this.segmentedHeight = 48,
    @Deprecated(
      'A button is as high as its label needs. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    this.labelInset = 6,
    @Deprecated(
      'A chip has a height of its own. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    this.chipHeight = 32,
    this.tabHeight = 48,
    this.stateLayerSize = 40,
  });

  /// The default sizes.
  static const CarbonMetrics standard = CarbonMetrics();

  /// The default sizes on a desktop, with a smaller [stateLayerSize].
  static const CarbonMetrics pointer = CarbonMetrics(stateLayerSize: 32);

  /// The sizes of the theme at [context].
  static CarbonMetrics of(BuildContext context) =>
      CarbonTheme.of(context).metrics;

  /// The height of a button, at every density.
  final double buttonHeight;

  /// The height of a small button.
  final double smallButtonHeight;

  /// The height of a field, at the standard density.
  final double fieldHeight;

  /// The height of a tag. No component uses it: [CarbonTag.size] sets the
  /// height.
  @Deprecated(
    'CarbonTag.size sets the height of a tag. This has no effect. '
    'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
  )
  final double tagHeight;

  /// The width and height of a checkbox.
  final double checkSide;

  /// The width and height of a radio button.
  final double radioSide;

  /// The size of a switch.
  final Size switchSize;

  /// The width and height of a switch's thumb.
  final double switchThumb;

  /// The width and height of a slider's thumb.
  final double sliderThumb;

  /// The height of a segmented button, at the standard density.
  final double segmentedHeight;

  /// The least space above and below a button's label. No component uses it.
  @Deprecated(
    'A button is as high as its label needs. This has no effect. '
    'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
  )
  final double labelInset;

  /// The height of a chip. No component uses it.
  @Deprecated(
    'A chip has a height of its own. This has no effect. '
    'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
  )
  final double chipHeight;

  /// The height of a tab, at the standard density.
  final double tabHeight;

  /// The width and height of the background that a checkbox, a radio button or
  /// a switch gets for hover and press.
  final double stateLayerSize;

  /// A copy with the given sizes replaced.
  CarbonMetrics copyWith({
    double? buttonHeight,
    double? smallButtonHeight,
    double? fieldHeight,
    @Deprecated(
      'CarbonTag.size sets the height of a tag. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    double? tagHeight,
    double? checkSide,
    double? radioSide,
    Size? switchSize,
    double? switchThumb,
    double? sliderThumb,
    double? segmentedHeight,
    @Deprecated(
      'A button is as high as its label needs. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    double? labelInset,
    @Deprecated(
      'A chip has a height of its own. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    double? chipHeight,
    double? tabHeight,
    double? stateLayerSize,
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
    stateLayerSize: stateLayerSize ?? this.stateLayerSize,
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

/// How components animate, which an app can replace in
/// [CarbonThemeData.motion]. [off] turns all of it off; when the device asks
/// for less motion, that happens by itself.
///
/// ```dart
/// CarbonThemeData.white().copyWith(motion: CarbonMotion.off)
/// ```
///
/// {@category Theme}
@immutable
class CarbonMotion with Diagnosticable {
  /// Carbon's animations, unless you give others.
  const CarbonMotion({
    this.press = const RawMotion.timed(duration: fast01, curve: standardCurve),
    @Deprecated(
      'Colours change with state. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    this.release = const RawMotion.timed(
      duration: fast01,
      curve: standardCurve,
    ),
    this.state = const RawMotion.timed(duration: fast01, curve: exitCurve),
    this.focus = RawMotion.none,
    this.panel = const RawMotion.timed(duration: fast02, curve: entranceCurve),
    @Deprecated(
      'Menus, lists and toasts close with panel. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    this.panelExit = const RawMotion.timed(duration: fast02, curve: exitCurve),
    this.sheet = const RawMotion.timed(
      duration: moderate02,
      curve: expressiveEntranceCurve,
    ),
    @Deprecated(
      'Dialogs and sheets close with sheet. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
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

  /// 70 ms; Carbon's `duration-fast-01`.
  static const Duration fast01 = Duration(milliseconds: 70);

  /// 110 ms; Carbon's `duration-fast-02`.
  static const Duration fast02 = Duration(milliseconds: 110);

  /// 150 ms; Carbon's `duration-moderate-01`.
  static const Duration moderate01 = Duration(milliseconds: 150);

  /// 240 ms; Carbon's `duration-moderate-02`.
  static const Duration moderate02 = Duration(milliseconds: 240);

  /// 400 ms; Carbon's `duration-slow-01`.
  static const Duration slow01 = Duration(milliseconds: 400);

  /// 700 ms; Carbon's `duration-slow-02`.
  static const Duration slow02 = Duration(milliseconds: 700);

  /// The curve for a change that stays in view.
  static const Curve standardCurve = Cubic(0.2, 0, 0.38, 0.9);

  /// The curve for something that appears.
  static const Curve entranceCurve = Cubic(0, 0, 0.38, 0.9);

  /// The curve for something that goes away.
  static const Curve exitCurve = Cubic(0.2, 0, 1, 0.9);

  /// A livelier curve for a change that stays in view.
  static const Curve expressiveStandardCurve = Cubic(0.4, 0.14, 0.3, 1);

  /// A livelier curve for something that appears.
  static const Curve expressiveEntranceCurve = Cubic(0, 0, 0.3, 1);

  /// A livelier curve for something that goes away.
  static const Curve expressiveExitCurve = Cubic(0.4, 0.14, 1, 1);

  /// The default animations.
  static const CarbonMotion standard = CarbonMotion();

  /// No animations.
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

  /// The animations of the theme at [context].
  static CarbonMotion of(BuildContext context) =>
      CarbonTheme.of(context).motion;

  /// What follows a finger, such as a slider's thumb.
  final RawMotion press;

  /// The colour of a button when it is let go. No component uses it: colours
  /// change with [state].
  @Deprecated(
    'Colours change with state. This has no effect. '
    'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
  )
  final RawMotion release;

  /// A change of state: the colours of a button, a switch, or the line of a
  /// tab.
  final RawMotion state;

  /// The focus border; it has no animation.
  final RawMotion focus;

  /// A menu, a list, a toast or a section that opens or closes.
  final RawMotion panel;

  /// A menu, a list or a toast that closes. No component uses it: they close
  /// with [panel].
  @Deprecated(
    'Menus, lists and toasts close with panel. This has no effect. '
    'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
  )
  final RawMotion panelExit;

  /// A dialog or a sheet that opens or closes.
  final RawMotion sheet;

  /// A dialog or a sheet that closes. No component uses it: they close with
  /// [sheet].
  @Deprecated(
    'Dialogs and sheets close with sheet. This has no effect. '
    'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
  )
  final RawMotion sheetExit;

  /// The change from one page to the next in a [CarbonPageRoute] or a
  /// [CarbonPage], and text that arrives in a [CarbonArrivingText].
  final RawMotion page;

  /// The change to another theme, in an [AnimatedCarbonTheme].
  final RawMotion theme;

  /// [motion] as a spring, which takes about as long as it.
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
  @Deprecated(
    'Colours change with state. Use stateSpring. '
    'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
  )
  ({double dampingRatio, double stiffness}) get releaseSpring =>
      springOf(release);

  /// [state] as a spring.
  ({double dampingRatio, double stiffness}) get stateSpring => springOf(state);

  /// [focus] as a spring.
  @Deprecated(
    'The focus has no animation. This has no effect. '
    'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
  )
  ({double dampingRatio, double stiffness}) get focusSpring => springOf(focus);

  /// [panel] as a spring.
  ({double dampingRatio, double stiffness}) get panelSpring => springOf(panel);

  /// [sheet] as a spring.
  ({double dampingRatio, double stiffness}) get sheetSpring => springOf(sheet);

  /// [theme] as a spring.
  ({double dampingRatio, double stiffness}) get themeSpring => springOf(theme);

  /// A copy with the given animations replaced.
  CarbonMotion copyWith({
    RawMotion? press,
    @Deprecated(
      'Colours change with state. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    RawMotion? release,
    RawMotion? state,
    RawMotion? focus,
    RawMotion? panel,
    @Deprecated(
      'Menus, lists and toasts close with panel. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
    RawMotion? panelExit,
    RawMotion? sheet,
    @Deprecated(
      'Dialogs and sheets close with sheet. This has no effect. '
      'This was deprecated in carbon_ui 5.11.0 and goes in 6.0.',
    )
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

/// Carbon's shapes: square corners and thin lines. For round corners give
/// [CarbonThemeData.shapes] a scheme of your own.
///
/// {@category Theme}
abstract final class CarbonShapes {
  /// The default shapes.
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

  /// How round Carbon's own themes can get. It is only information, such as for
  /// a slider: a scheme outside it works too.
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

/// The theme: colours, text styles, density, shapes, sizes, animations, and a
/// style for every kind of component.
///
/// [CarbonThemeData.light] and [CarbonThemeData.dark] are the defaults. For
/// your own accent colour or font use [CarbonThemeData.from].
///
/// ```dart
/// CarbonTheme(data: CarbonThemeData.light(), child: child)
/// ```
///
/// {@category Theme}
@immutable
class CarbonThemeData with Diagnosticable {
  /// A theme with [colors], and the defaults for the rest.
  CarbonThemeData({
    required this.colors,
    CarbonTextTheme? textTheme,
    CarbonTextTheme? touchTextTheme,
    this._density,
    this.device,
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
    this.boardStyle,
    this.imageViewerStyle,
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
  factory CarbonThemeData.white({RawDensity? density, CarbonDevice? device}) =>
      CarbonThemeData(
        colors: CarbonColors.white,
        density: density,
        device: device,
      );

  /// Carbon's Gray 10 theme, light with a grey page.
  factory CarbonThemeData.g10({RawDensity? density, CarbonDevice? device}) =>
      CarbonThemeData(
        colors: CarbonColors.g10,
        density: density,
        device: device,
      );

  /// Carbon's Gray 90 theme, dark grey.
  factory CarbonThemeData.g90({RawDensity? density, CarbonDevice? device}) =>
      CarbonThemeData(
        colors: CarbonColors.g90,
        density: density,
        device: device,
      );

  /// Carbon's Gray 100 theme, the default in dark mode.
  factory CarbonThemeData.g100({RawDensity? density, CarbonDevice? device}) =>
      CarbonThemeData(
        colors: CarbonColors.g100,
        density: density,
        device: device,
      );

  /// The default in light mode, [CarbonThemeData.white].
  factory CarbonThemeData.light({RawDensity? density, CarbonDevice? device}) =>
      CarbonThemeData.white(density: density, device: device);

  /// The default in dark mode, [CarbonThemeData.g100].
  factory CarbonThemeData.dark({RawDensity? density, CarbonDevice? device}) =>
      CarbonThemeData.g100(density: density, device: device);

  /// The default theme for [brightness].
  factory CarbonThemeData.of(
    Brightness brightness, {
    RawDensity? density,
    CarbonDevice? device,
  }) => brightness == Brightness.light
      ? CarbonThemeData.white(density: density, device: device)
      : CarbonThemeData.g100(density: density, device: device);

  /// Carbon's own colours for a palette picker, White in light mode and Gray
  /// 100 in dark mode. [CarbonThemeData.fromPalette] makes its theme.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'white',
    label: 'White and Gray 100',
    swatches: [Color(0xFF0F62FE), Color(0xFFF4F4F4), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFF4589FF), Color(0xFF262626), Color(0xFF161616)],
  );

  /// The theme of [palette]. The first of its colours is the accent colour, and
  /// the last one the page: with Carbon's own Gray 10 or Gray 90 as the page it
  /// is that theme, otherwise White or Gray 100.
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
    CarbonDevice? device,
  }) {
    if (palette == defaultPalette) {
      return CarbonThemeData.of(brightness, density: density, device: device);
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
      device: device,
    );
  }

  /// A theme with your own accent colour as [primary], and your own font as
  /// [typeface]. The greys stay Carbon's, or those of [base].
  ///
  /// [fontFamilyFallback] are the fonts for languages that these don't have,
  /// such as Chinese.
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
    CarbonDevice? device,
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
      device: device,
    );
  }

  /// The colours.
  final CarbonColors colors;

  /// The text styles of a desktop; under a [CarbonTheme], those of the current
  /// window.
  final CarbonTextTheme textTheme;

  /// The text styles of a phone; null in the constructor uses those of
  /// [textTheme] with 14 as 16.
  final CarbonTextTheme touchTextTheme;

  final RawDensity? _density;

  /// How much room controls take. When it isn't set, a [CarbonTheme] chooses;
  /// see [CarbonDensity].
  RawDensity get density =>
      _density ?? device?.density ?? RawDensity.adaptivePlatformDensity;

  /// Whether [density] was set by the app.
  bool get hasDensity => _density != null;

  /// The device that the components are made for: [CarbonDevice.desktop] or
  /// [CarbonDevice.mobile]. When null, a [CarbonTheme] goes by the
  /// device and by the width of the window.
  final CarbonDevice? device;

  /// The corners and the width of lines.
  final RawShapeScheme shapes;

  /// The sizes of components.
  final CarbonMetrics metrics;

  /// How components animate; [CarbonMotion.off] turns it off.
  final CarbonMotion motion;

  /// The icons that components use, such as the one for closing.
  ///
  /// ```dart
  /// CarbonThemeData.light().copyWith(glyphs: CarbonGlyph.standard.merge(RawGlyphs.icons({RawGlyph.close: myClose})))
  /// ```
  final RawGlyphs glyphs;

  /// Values of your own that the theme carries; [extension] reads them.
  final RawThemeExtensions extensions;

  /// The value of type [T] in [extensions], or null.
  T? extension<T>() => extensions.get<T>();

  /// The style of every [CarbonButton] and [CarbonButton.tertiary]; the other
  /// kinds have their own.
  final CarbonStyle? buttonStyle;

  /// The style of every [CarbonButton.primary].
  final CarbonStyle? primaryButtonStyle;

  /// The style of every [CarbonButton.text].
  final CarbonStyle? textButtonStyle;

  /// The style of every [CarbonIconButton].
  final CarbonStyle? iconButtonStyle;

  /// The style of every [CarbonTextField], and the base for the other fields.
  final CarbonStyle? textFieldStyle;

  /// The style of every [CarbonCheckbox] and [CarbonSwitch], under their own.
  final CarbonStyle? toggleStyle;

  /// The style of every [CarbonSegmentedButton].
  final CarbonStyle? segmentedStyle;

  /// The style of every [CarbonChip].
  final CarbonStyle? chipStyle;

  /// The style of every [CarbonTabBar].
  final CarbonStyle? tabStyle;

  /// The style of every [CarbonListTile].
  final CarbonStyle? listTileStyle;

  /// The style of every [CarbonCard].
  final CarbonStyle? cardStyle;

  /// The style of every [CarbonAppBar].
  final CarbonStyle? appBarStyle;

  /// The style of the navigation: the bar, the rail and the sidebar.
  final CarbonStyle? navigationStyle;

  /// The style of every [CarbonDialog], and the base for sheets.
  final CarbonStyle? dialogStyle;

  /// The style of every toast.
  final CarbonStyle? toastStyle;

  /// The style of every [CarbonTag].
  final CarbonStyle? tagStyle;

  /// The style of every [CarbonSlider] and [CarbonRangeSlider].
  final CarbonStyle? sliderStyle;

  /// The style of every [CarbonProgressBar].
  final CarbonStyle? progressStyle;

  /// The style of every [CarbonButtonGroup], over [buttonStyle].
  final CarbonStyle? buttonGroupStyle;

  /// The style of every [CarbonSplitButton], over that of the button it is.
  final CarbonStyle? splitButtonStyle;

  /// The style of every [CarbonLink].
  final CarbonStyle? linkStyle;

  /// The style of every [CarbonKbd].
  final CarbonStyle? kbdStyle;

  /// The style of every [CarbonCheckbox], over [toggleStyle].
  final CarbonStyle? checkboxStyle;

  /// The style of every [CarbonSwitch], over [toggleStyle].
  final CarbonStyle? switchStyle;

  /// The style of the radio buttons in every [CarbonRadioGroup].
  final CarbonStyle? radioStyle;

  /// The style of every [CarbonPaletteSwatch].
  final CarbonStyle? swatchStyle;

  /// The style of the field of every [CarbonSelect]; its list has [menuStyle].
  final CarbonStyle? selectStyle;

  /// The style of the field of every [CarbonCombobox]; its list has
  /// [menuStyle].
  final CarbonStyle? comboboxStyle;

  /// The style of the field of every [CarbonTagInput]; its tags have [tagStyle]
  /// and its list [menuStyle].
  final CarbonStyle? tagInputStyle;

  /// The style of every [CarbonNumberField].
  final CarbonStyle? numberFieldStyle;

  /// The style of every [CarbonOtpField].
  final CarbonStyle? otpFieldStyle;

  /// The style of every [CarbonInputGroup].
  final CarbonStyle? inputGroupStyle;

  /// The style of every [CarbonFileUpload].
  final CarbonStyle? fileUploadStyle;

  /// The style of the field of every [CarbonDatePicker] and
  /// [CarbonDateRangePicker]; the calendar has [calendarStyle].
  final CarbonStyle? datePickerStyle;

  /// The style of every [CarbonTimeField].
  final CarbonStyle? timeFieldStyle;

  /// The style of every [CarbonCalendar].
  final CarbonStyle? calendarStyle;

  /// The style of every [CarbonWheelPicker].
  final CarbonStyle? wheelPickerStyle;

  /// The style of every [CarbonColorPicker].
  final CarbonStyle? colorPickerStyle;

  /// The style of every [CarbonRating].
  final CarbonStyle? ratingStyle;

  /// The style of every [CarbonMenu] and [CarbonContextMenu], and of the lists
  /// that fields open.
  final CarbonStyle? menuStyle;

  /// The style of every [CarbonPopover] and [CarbonHoverCard].
  final CarbonStyle? popoverStyle;

  /// The style of every [CarbonTooltip].
  final CarbonStyle? tooltipStyle;

  /// The style of every [CarbonSectionHeader].
  final CarbonStyle? sectionHeaderStyle;

  /// The style of every [CarbonDivider].
  final CarbonStyle? dividerStyle;

  /// The style of every [CarbonListGroup].
  final CarbonStyle? listGroupStyle;

  /// The style of every [CarbonStat], over [cardStyle].
  final CarbonStyle? statStyle;

  /// The style of every [CarbonSpinner].
  final CarbonStyle? spinnerStyle;

  /// The style of every [CarbonTimeline].
  final CarbonStyle? timelineStyle;

  /// The style of every [CarbonSwap].
  final CarbonStyle? swapStyle;

  /// The style of every [CarbonAnimatedRows].
  final CarbonStyle? animatedRowsStyle;

  /// The style of every [CarbonCounter].
  final CarbonStyle? counterStyle;

  /// The style of every [CarbonArrivingText].
  final CarbonStyle? arrivingTextStyle;

  /// The style of every [CarbonFollowEnd].
  final CarbonStyle? followEndStyle;

  /// The style of every [CarbonWorkMark].
  final CarbonStyle? workMarkStyle;

  /// The style of every [CarbonCodeBlock].
  final CarbonStyle? codeBlockStyle;

  /// The style of every [CarbonSoundBars].
  final CarbonStyle? soundBarsStyle;

  /// The style of every [CarbonSlideToConfirm] and [CarbonHoldToConfirm].
  final CarbonStyle? confirmStyle;

  /// The style of the list of every [CarbonMentions], over [menuStyle].
  final CarbonStyle? mentionsStyle;

  /// The style of the cards of every [CarbonBoard], over [cardStyle].
  final CarbonStyle? boardStyle;

  /// The style of the panel of [showCarbonImageViewer].
  final CarbonStyle? imageViewerStyle;

  /// The style of every [CarbonAvatar] and [CarbonAvatarGroup].
  final CarbonStyle? avatarStyle;

  /// The style of every [CarbonBadge].
  final CarbonStyle? badgeStyle;

  /// The style of every [CarbonMedia] and [CarbonThumbnail].
  final CarbonStyle? mediaStyle;

  /// The style of every [CarbonStatusView].
  final CarbonStyle? statusViewStyle;

  /// The style of every [CarbonDescriptionList].
  final CarbonStyle? descriptionListStyle;

  /// The style of every [CarbonSkeleton].
  final CarbonStyle? skeletonStyle;

  /// The style of every [CarbonMeter].
  final CarbonStyle? meterStyle;

  /// The style of every [CarbonBanner].
  final CarbonStyle? bannerStyle;

  /// The style of every [CarbonDisclosure].
  final CarbonStyle? disclosureStyle;

  /// The style of every [CarbonTable] and [CarbonDataGrid].
  final CarbonStyle? tableStyle;

  /// The style of every [CarbonDataTable].
  final CarbonStyle? dataTableStyle;

  /// The style of every [CarbonTree].
  final CarbonStyle? treeStyle;

  /// The style of every [CarbonReorderableList].
  final CarbonStyle? reorderableListStyle;

  /// The style of the actions of every [CarbonSwipeRow].
  final CarbonStyle? swipeActionsStyle;

  /// The style of every [CarbonCarousel].
  final CarbonStyle? carouselStyle;

  /// The style of every [CarbonScrollArea].
  final CarbonStyle? scrollAreaStyle;

  /// The style of every [CarbonSplitView].
  final CarbonStyle? splitViewStyle;

  /// The style of every [CarbonPullToRefresh].
  final CarbonStyle? refreshIndicatorStyle;

  /// The style of every [CarbonScaffold], over [navigationStyle].
  final CarbonStyle? scaffoldStyle;

  /// The style of every [CarbonScreen].
  final CarbonStyle? screenStyle;

  /// The style of every [CarbonBreadcrumb].
  final CarbonStyle? breadcrumbStyle;

  /// The style of every [CarbonPagination].
  final CarbonStyle? paginationStyle;

  /// The style of every [CarbonStepProgress].
  final CarbonStyle? stepProgressStyle;

  /// The style of every [CarbonPageDots].
  final CarbonStyle? pageDotsStyle;

  /// The style of every [CarbonMenuBar].
  final CarbonStyle? menuBarStyle;

  /// The style of every [CarbonCommandPalette].
  final CarbonStyle? commandPaletteStyle;

  /// The style of every sheet, over [dialogStyle].
  final CarbonStyle? sheetStyle;

  /// The style of every [showCarbonActionSheet].
  final CarbonStyle? actionSheetStyle;

  /// The style of every chart.
  final CarbonStyle? chartStyle;

  /// The width of a border.
  double get stroke => shapes.stroke ?? 1;

  /// The height of a button.
  double get controlHeight => metrics.buttonHeight;

  /// The height of a field at the current density.
  double get fieldHeight => density.height(metrics.fieldHeight, least: 32);

  /// The corners of a component of [size]: [base], with [override] over them,
  /// by the scale in [shapes].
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

  /// A copy with the given values replaced. New [colors] also colour the texts,
  /// unless you give a [textTheme].
  CarbonThemeData copyWith({
    CarbonColors? colors,
    CarbonTextTheme? textTheme,
    CarbonTextTheme? touchTextTheme,
    RawDensity? density,
    CarbonDevice? device,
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
    CarbonStyle? swapStyle,
    CarbonStyle? animatedRowsStyle,
    CarbonStyle? counterStyle,
    CarbonStyle? arrivingTextStyle,
    CarbonStyle? followEndStyle,
    CarbonStyle? workMarkStyle,
    CarbonStyle? codeBlockStyle,
    CarbonStyle? soundBarsStyle,
    CarbonStyle? confirmStyle,
    CarbonStyle? mentionsStyle,
    CarbonStyle? boardStyle,
    CarbonStyle? imageViewerStyle,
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
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : this.textTheme._recoloured(this.colors, colors)),
    touchTextTheme:
        touchTextTheme ??
        (textTheme != null
            ? null
            : colors == null
            ? this.touchTextTheme
            : this.touchTextTheme._recoloured(this.colors, colors)),
    // A device names other sizes than those that [CarbonTheme.resolve] chose.
    density:
        density ??
        (device != null &&
                (identical(_density, CarbonTheme._tall) ||
                    identical(_density, CarbonTheme._low))
            ? null
            : _density),
    device: device ?? this.device,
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
    boardStyle: boardStyle ?? this.boardStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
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

  /// Between [a] and [b] at [t]. Animations, icons and the components' styles
  /// change at once, halfway.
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
      device: t < 0.5 ? a.device : b.device,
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
    device,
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
    boardStyle,
    imageViewerStyle,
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

/// Gives [child] the theme [data]. A [CarbonApp] has one already; use it for a
/// section of an app with another theme.
///
/// It doesn't change Material's or Cupertino's widgets.
///
/// ```dart
/// CarbonTheme(data: CarbonThemeData.dark(), child: page)
/// ```
///
/// {@category Theme}
class CarbonTheme extends StatelessWidget {
  /// [child] with the theme [data].
  const CarbonTheme({super.key, required this.data, required this.child});

  /// The theme.
  final CarbonThemeData data;

  /// What gets the theme.
  final Widget child;

  /// Carbon's minimum tap targets: none, a control is as large as it looks. With
  /// [CarbonDevice.mobile] they are 44 by 44. For other ones put a [RawTapTargetScope] below the theme:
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

  static const RawTapTargets _forFingers = RawTapTargets(
    touch: Size.square(44),
    pointer: Size.square(44),
  );

  // [RawDensity.standard] and [RawDensity.compact] as chosen here and not by the
  // app: equal to them and not identical, by which copyWith knows them.
  // ignore: prefer_const_constructors
  static final RawDensity _tall = RawDensity(
    horizontal: RawDensity.standard.horizontal,
    vertical: RawDensity.standard.vertical,
  );
  // ignore: prefer_const_constructors
  static final RawDensity _low = RawDensity(
    horizontal: RawDensity.compact.horizontal,
    vertical: RawDensity.compact.vertical,
  );

  static final CarbonThemeData _fallback = CarbonThemeData.light();

  /// The theme at [context], or the default light one when there is none.
  static CarbonThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme at [context], or null when there is none.
  static CarbonThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InheritedCarbonTheme>()?.data;

  /// [data] with the density and text styles for this device: a phone's on a
  /// touch platform or in a window narrower than 600, a desktop's otherwise. A
  /// density or a [CarbonThemeData.device] that the app set stays, and sets the
  /// text styles too.
  static CarbonThemeData resolve(CarbonThemeData data, BuildContext context) {
    final bool touch, chosen = data.hasDensity || data.device != null;
    if (chosen) {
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
      density: chosen
          ? null
          : touch
          ? _tall
          : _low,
      textTheme: touch ? data.touchTextTheme : data.textTheme,
      touchTextTheme: data.touchTextTheme,
      metrics: metrics,
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolved = resolve(data, context);
    final colors = resolved.colors;
    return _InheritedCarbonTheme(
      theme: this,
      data: resolved,
      child: RawSpacingScope(
        spacing: RawSpacing.fallback,
        child: RawTapTargetScope(
          // With a phone's components nothing is too small for a finger.
          targets: data.device == CarbonDevice.mobile
              ? _forFingers
              : tapTargets,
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CarbonThemeData>('data', data));
  }
}

class _InheritedCarbonTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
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

/// A [CarbonTheme] that animates to a new [data]. A change between light and
/// dark happens at once.
///
/// ```dart
/// AnimatedCarbonTheme(data: dark ? CarbonThemeData.dark() : CarbonThemeData.light(), child: page)
/// ```
///
/// {@category Theme}
class AnimatedCarbonTheme extends StatefulWidget {
  /// [child] with the theme [data].
  const AnimatedCarbonTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme.
  final CarbonThemeData data;

  /// What gets the theme.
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
    // Light to dark turns on one frame: a lerp of the ground and the ink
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

/// The theme as `context.carbonTheme`.
///
/// {@category Theme}
extension CarbonThemeContext on BuildContext {
  /// The theme at this context, as [CarbonTheme.of].
  CarbonThemeData get carbonTheme => CarbonTheme.of(this);
}
