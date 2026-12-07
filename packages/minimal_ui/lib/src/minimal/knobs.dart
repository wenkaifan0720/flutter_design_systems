/// The theme-wide knobs beside the shapes: the density and the typeface.
/// Each defaults to the look's own, so a theme that sets none draws Minimal
/// as it was designed.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:ui_core/ui_core.dart';

import 'helpers/cap_label.dart';
import 'helpers/fonts.dart';

/// How compact the controls stand, in Flutter's `VisualDensity` steps and
/// names: each step of [vertical] takes 2 from a control's height and each
/// step of [horizontal] 1 from its padding at either side, from -4 (tightest)
/// to 4 (roomiest). Half Material's reading, because Minimal's controls start
/// dense: [compact], a desktop's default, is a 28 px control and a 32 px
/// dense row. Minimal's own type, so the look's API names no Material class.
///
/// The tap target does not move: ui_core's minimum tap target in force (40 at a
/// finger, 24 at a pointer), whatever the density, so a compact surface stands
/// in the same target with space around it. A list row that presses is its
/// own target, so it never stands under the minimum tap target; a looser density still
/// grows it.
///
/// ```dart
/// final theme = MinimalThemeData.standard().copyWith(
///   density: MinimalDensity.compact,
/// );
/// ```
@immutable
class MinimalDensity with Diagnosticable {
  /// Steps from the look's own: negative tighter, positive roomier, any
  /// step drawn as given.
  const MinimalDensity({this.horizontal = 0, this.vertical = 0});

  /// The look's own: 32 px controls, 44 px rows. A touch platform's default.
  static const MinimalDensity standard = MinimalDensity();

  /// One step in: 30 px controls, 34 px dense rows.
  static const MinimalDensity comfortable = MinimalDensity(
    horizontal: -1,
    vertical: -1,
  );

  /// Two steps in: 28 px controls, 32 px dense rows. A desktop's default.
  static const MinimalDensity compact = MinimalDensity(
    horizontal: -2,
    vertical: -2,
  );

  /// The density for [platform], as Flutter names it: [compact] on macOS,
  /// Windows and Linux (and a web build opened on one), [standard] on touch.
  static MinimalDensity defaultDensityForPlatform(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => standard,
        TargetPlatform.linux ||
        TargetPlatform.macOS ||
        TargetPlatform.windows => compact,
      };

  /// The density for the platform the app runs on: what a theme that sets
  /// none takes.
  static MinimalDensity get adaptivePlatformDensity =>
      defaultDensityForPlatform(defaultTargetPlatform);

  /// The horizontal step.
  final double horizontal;

  /// The vertical step.
  final double vertical;

  /// This density with the given steps replaced, as
  /// `VisualDensity.copyWith`.
  MinimalDensity copyWith({double? horizontal, double? vertical}) =>
      MinimalDensity(
        horizontal: horizontal ?? this.horizontal,
        vertical: vertical ?? this.vertical,
      );

  /// What it adds to a control's height: 2 a step.
  double get heightDelta => vertical * 2;

  /// What it adds to a control's padding at either side: 1 a step.
  double get paddingDelta => horizontal;

  /// [height] at this density, at least [least].
  double height(double height, {double least = 20}) =>
      vertical == 0 ? height : math.max(least, height + heightDelta);

  /// [padding] at this density, its sides at least [least].
  EdgeInsets padding(EdgeInsets padding, {double least = 4}) {
    if (horizontal == 0) return padding;
    double side(double v) => math.max(math.min(least, v), v + paddingDelta);
    return EdgeInsets.fromLTRB(
      side(padding.left),
      padding.top,
      side(padding.right),
      padding.bottom,
    );
  }

  /// Between [a] and [b].
  static MinimalDensity lerp(MinimalDensity a, MinimalDensity b, double t) =>
      identical(a, b)
      ? a
      : MinimalDensity(
          horizontal: lerpDouble(a.horizontal, b.horizontal, t)!,
          vertical: lerpDouble(a.vertical, b.vertical, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is MinimalDensity &&
      other.horizontal == horizontal &&
      other.vertical == vertical;

  @override
  int get hashCode => Object.hash(horizontal, vertical);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('horizontal', horizontal, defaultValue: 0))
      ..add(DoubleProperty('vertical', vertical, defaultValue: 0));
  }
}

/// How a [MinimalCard] sets itself off the page: the theme's
/// [MinimalThemeData.cardTreatment] for every card, a card's `treatment` for
/// one.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(cardTreatment: MinimalCardTreatment.raised)
/// ```
enum MinimalCardTreatment {
  /// The card fill inside a hairline border: Minimal's own.
  outlined,

  /// The quiet panel: the muted fill inside the border, a well for a strip of
  /// figures or an aside rather than a sheet of paper.
  flat,

  /// The card fill on the theme's smallest shadow, no border.
  raised,

  /// The accent's subtle tint, no border.
  tinted,

  /// The sunken fill inside the border: set into the page.
  inset,
}

/// How a [MinimalListSection] divides its rows: the theme's
/// [MinimalThemeData.dividers] for every section, a section's `dividers`
/// for one. [MinimalDividers.rules] is Minimal's own, a hairline under every
/// row but the last; [MinimalDividers.none] draws no line and lets a gap
/// between the rows divide them.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(dividers: const MinimalDividers.none(gap: 8))
/// ```
@immutable
class MinimalDividers with Diagnosticable {
  /// A hairline under every row but the last, [indent] in from the rows'
  /// sides: `EdgeInsetsDirectional.only(start: 52)` starts the rules at the
  /// rows' words, past a leading glyph.
  const MinimalDividers.rules({this.indent = EdgeInsets.zero})
    : ruled = true,
      gap = 0;

  /// No line: the rows stand [gap] apart, their rhythm dividing them.
  const MinimalDividers.none({this.gap = 0})
    : assert(gap >= 0),
      ruled = false,
      indent = EdgeInsets.zero;

  /// Minimal's own: [MinimalDividers.rules] edge to edge.
  static const MinimalDividers standard = MinimalDividers.rules();

  /// Whether a hairline divides the rows.
  final bool ruled;

  /// How far the rules stand in from the rows' sides, when [ruled].
  final EdgeInsetsGeometry indent;

  /// The space between two rows, when not [ruled].
  final double gap;

  @override
  bool operator ==(Object other) =>
      other is MinimalDividers &&
      other.ruled == ruled &&
      other.indent == indent &&
      other.gap == gap;

  @override
  int get hashCode => Object.hash(ruled, indent, gap);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('ruled', value: ruled, ifTrue: 'rules', ifFalse: 'none'),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'indent',
          indent,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: 0));
  }
}

/// The two faces the type is set in, each a ui_core [RawTypeface] (its
/// family, the package that bundles it, the faces a glyph it lacks is
/// looked for in, and its cap height): [sans] for every word (the look's
/// Geist) and [mono] for figures, stamps and code (the look's Geist Mono,
/// tabular). Every one-line label centres its capitals by its typeface's cap
/// height, so an app's typeface sits as the look's does. The look's typefaces are
/// the default; an app's own fonts work when it declares them in its pubspec
/// and loads them before the first frame.
///
/// ```dart
/// final theme = MinimalThemeData.standard().copyWith(
///   typeface: MinimalTypeface.app(sans: 'Inter', mono: 'JetBrainsMono'),
/// );
/// ```
@immutable
class MinimalTypeface with Diagnosticable {
  /// The look's typefaces unless named.
  const MinimalTypeface({this.sans = geist, this.mono = geistMono});

  /// The app's own typefaces by family, from its own assets (no package), each
  /// drawing what it lacks from [fallback]. Their cap heights are read from
  /// ui_core's table of known typefaces; give [RawTypeface]s to the main
  /// constructor to state them ([RawTypeface.fromAsset] reads them).
  MinimalTypeface.app({
    required String sans,
    required String mono,
    List<String> fallback = const [],
  }) : sans = RawTypeface(family: sans, fallback: fallback),
       mono = RawTypeface(family: mono, fallback: fallback);

  /// Geist, the look's typeface for words.
  static const RawTypeface geist = RawTypeface(
    family: 'Geist',
    package: minimalFontPackage,
    capHeight: minimalCapHeight,
  );

  /// Geist Mono, the look's typeface for figures.
  static const RawTypeface geistMono = RawTypeface(
    family: 'GeistMono',
    package: minimalFontPackage,
    capHeight: minimalCapHeight,
  );

  /// The look's: Geist and Geist Mono.
  static const MinimalTypeface look = MinimalTypeface();

  /// The typeface every word is set in.
  final RawTypeface sans;

  /// The typeface figures, stamps and code are set in: it should have tabular
  /// figures.
  final RawTypeface mono;

  /// This with the named typefaces changed.
  MinimalTypeface copyWith({RawTypeface? sans, RawTypeface? mono}) =>
      MinimalTypeface(sans: sans ?? this.sans, mono: mono ?? this.mono);

  /// Both typefaces drawing a glyph they lack from [fallback], in order, before
  /// the platform's own (a Noto Sans JP for Japanese, say): every style's
  /// `fontFamilyFallback`, as Material's `ThemeData.fontFamilyFallback`.
  MinimalTypeface withFallback(List<String> fallback) => MinimalTypeface(
    sans: RawTypeface(
      family: sans.family,
      package: sans.package,
      fallback: fallback,
      capHeight: sans.capHeight,
    ),
    mono: RawTypeface(
      family: mono.family,
      package: mono.package,
      fallback: fallback,
      capHeight: mono.capHeight,
    ),
  );

  /// Between [a] and [b]: the typefaces change at the middle.
  static MinimalTypeface lerp(MinimalTypeface a, MinimalTypeface b, double t) =>
      t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is MinimalTypeface && other.sans == sans && other.mono == mono;

  @override
  int get hashCode => Object.hash(sans, mono);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('sans', sans, defaultValue: geist))
      ..add(
        DiagnosticsProperty<RawTypeface>('mono', mono, defaultValue: geistMono),
      );
  }
}
