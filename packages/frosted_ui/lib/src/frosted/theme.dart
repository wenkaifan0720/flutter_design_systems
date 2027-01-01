import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/gestures.dart'
    show GestureVelocityTrackerBuilder, MultitouchDragStrategy;
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import 'baked_tokens.dart';
import 'component_themes.dart';
import 'device.dart';
import 'fonts.dart';
import 'glyphs.dart';

import 'knobs.dart';
import 'materials.dart';
import 'merge.dart';
import 'parts/cap.dart';
import 'parts/stretch.dart';

export 'package:ui_core/ui_core.dart' show RawNamedPalette;

export 'component_themes.dart';
export 'fonts.dart' show frostedFontFamily, frostedLoadFonts;
export 'knobs.dart';

/// The distances: multiples of 4, and 2, 6, 10 and 14 for rows, chips and
/// cards.
abstract final class FrostedSpacing {
  /// A step of 2.
  static const double s2 = 2;

  /// A step of 4.
  static const double s4 = 4;

  /// A step of 6.
  static const double s6 = 6;

  /// A step of 8.
  static const double s8 = 8;

  /// A step of 10.
  static const double s10 = 10;

  /// A step of 12.
  static const double s12 = 12;

  /// A step of 14.
  static const double s14 = 14;

  /// A step of 16.
  static const double s16 = 16;

  /// A step of 20.
  static const double s20 = 20;

  /// A step of 24.
  static const double s24 = 24;

  /// A step of 28.
  static const double s28 = 28;

  /// A step of 32.
  static const double s32 = 32;

  /// A step of 40.
  static const double s40 = 40;

  /// A step of 48.
  static const double s48 = 48;

  /// A step of 56.
  static const double s56 = 56;

  /// A step of 64.
  static const double s64 = 64;
}

/// The corner radii, and the shapes of the theme's steps: [extraSmall],
/// [small], [medium], [large] and [full].
///
/// A card has 18 on a phone and 20 on a desktop, a panel inside a card 10 or
/// 12, a text field 12, a sheet 22, a menu and a toast 16. A button and a chip
/// are round. A theme with another [FrostedThemeData.shapeScheme] changes them
/// all.
abstract final class FrostedCorners {
  /// A corner of 2.
  static const double r2 = 2;

  /// A corner of 6.
  static const double r6 = 6;

  /// A corner of 9.
  static const double r9 = 9;

  /// A corner of 10.
  static const double r10 = 10;

  /// A corner of 11.
  static const double r11 = 11;

  /// A corner of 12.
  static const double r12 = 12;

  /// A corner of 14.
  static const double r14 = 14;

  /// A corner of 16.
  static const double r16 = 16;

  /// A corner of 17.
  static const double r17 = 17;

  /// A corner of 18.
  static const double r18 = 18;

  /// A corner of 20.
  static const double r20 = 20;

  /// A corner of 22.
  static const double r22 = 22;

  /// Round ends, whatever the height.
  static const double rFull = 999;

  /// The shape of a panel inside a card, and of a picture: [r10].
  static const OutlinedBorder extraSmall = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(r10)),
  );

  /// The shape of a text field and of an option: [r12].
  static const OutlinedBorder small = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(r12)),
  );

  /// The shape of a card: [r18].
  static const OutlinedBorder medium = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(r18)),
  );

  /// The shape of a dialog and a sheet: [r22].
  static const OutlinedBorder large = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(r22)),
  );

  /// The shape of what is always round, such as a button, a chip or a tab.
  static const OutlinedBorder full = StadiumBorder();
}

/// The sizes of icons: 12 in a small mark, 14 in a chip, 16 in a link or at the
/// end of a row, 18 in a button, 20 in text and tabs, 24 for a large icon and
/// 32 for the check mark of a finished task.
abstract final class FrostedIconSize {
  /// An icon of 12.
  static const double i12 = 12;

  /// An icon of 14.
  static const double i14 = 14;

  /// An icon of 16.
  static const double i16 = 16;

  /// An icon of 18.
  static const double i18 = 18;

  /// An icon of 20.
  static const double i20 = 20;

  /// An icon of 24.
  static const double i24 = 24;

  /// An icon of 32.
  static const double i32 = 32;
}

/// The durations of animations, and their curve. [fast] is for a control that
/// changes its state, [base] for what moves in a page or appears over it, and
/// [slow] for a number that counts up.
///
/// Read them with [of], which returns [still] under Reduce Motion.
///
/// ```dart
/// final motion = FrostedMotion.of(context);
/// AnimatedOpacity(opacity: shown ? 1 : 0, duration: motion.base, curve: motion.curve, child: child);
/// ```
@immutable
class FrostedMotion with Diagnosticable {
  /// Durations and a curve; those of [look] by default.
  const FrostedMotion({
    this.fast = const Duration(milliseconds: 120),
    this.base = const Duration(milliseconds: 200),
    this.slow = const Duration(milliseconds: 320),
    this.curve = Curves.easeOutCubic,
  });

  /// The default: 120, 200 and 320 ms.
  static const FrostedMotion look = FrostedMotion();

  /// No animation, as under Reduce Motion.
  static const FrostedMotion still = FrostedMotion(
    fast: Duration.zero,
    base: Duration.zero,
    slow: Duration.zero,
  );

  /// For a control that changes its state, such as a switch.
  final Duration fast;

  /// For what moves in a page or appears over it, such as a menu or a sheet.
  final Duration base;

  /// For a number that counts up to its value.
  final Duration slow;

  /// The curve of all three.
  final Curve curve;

  /// Whether anything moves; false for [still].
  bool get moves => fast > Duration.zero || base > Duration.zero;

  /// The durations of the theme, or [still] under Reduce Motion.
  ///
  /// Read them in `build` or when the animation starts: a change of iOS's
  /// setting rebuilds the widget, but doesn't call `didChangeDependencies`. In
  /// a test, turn Reduce Motion on with
  /// `FakeAccessibilityFeatures(disableAnimations: true)`, or `reduceMotion:
  /// true` for iOS.
  static FrostedMotion of(BuildContext context) => rawReduceMotionOf(context)
      ? still
      : FrostedTheme.maybeOf(context)?.motion ?? look;

  /// A copy with the given values.
  FrostedMotion copyWith({
    Duration? fast,
    Duration? base,
    Duration? slow,
    Curve? curve,
  }) => FrostedMotion(
    fast: fast ?? this.fast,
    base: base ?? this.base,
    slow: slow ?? this.slow,
    curve: curve ?? this.curve,
  );

  /// Between [a] and [b]. The curve changes half way.
  static FrostedMotion lerp(FrostedMotion a, FrostedMotion b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    Duration d(Duration x, Duration y) => Duration(
      microseconds: lerpDouble(x.inMicroseconds, y.inMicroseconds, t)!.round(),
    );
    return FrostedMotion(
      fast: d(a.fast, b.fast),
      base: d(a.base, b.base),
      slow: d(a.slow, b.slow),
      curve: t < .5 ? a.curve : b.curve,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FrostedMotion &&
      other.fast == fast &&
      other.base == base &&
      other.slow == slow &&
      other.curve == curve;

  @override
  int get hashCode => Object.hash(fast, base, slow, curve);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Duration>('fast', fast))
      ..add(DiagnosticsProperty<Duration>('base', base))
      ..add(DiagnosticsProperty<Duration>('slow', slow))
      ..add(DiagnosticsProperty<Curve>('curve', curve));
  }
}

/// The paddings that Frosted's components use.
abstract final class FrostedInsets {
  /// 6 on every side.
  static const EdgeInsets all6 = EdgeInsets.all(FrostedSpacing.s6);

  /// 8 on every side.
  static const EdgeInsets all8 = EdgeInsets.all(FrostedSpacing.s8);

  /// 10 on every side.
  static const EdgeInsets all10 = EdgeInsets.all(FrostedSpacing.s10);

  /// 12 on every side.
  static const EdgeInsets all12 = EdgeInsets.all(FrostedSpacing.s12);

  /// 16 on every side.
  static const EdgeInsets all16 = EdgeInsets.all(FrostedSpacing.s16);

  /// 20 on every side.
  static const EdgeInsets all20 = EdgeInsets.all(FrostedSpacing.s20);

  /// 10 at the start and the end.
  static const EdgeInsets horizontal10 = EdgeInsets.symmetric(
    horizontal: FrostedSpacing.s10,
  );

  /// 14 at the start and the end.
  static const EdgeInsets horizontal14 = EdgeInsets.symmetric(
    horizontal: FrostedSpacing.s14,
  );

  /// 16 at the start and the end.
  static const EdgeInsets horizontal16 = EdgeInsets.symmetric(
    horizontal: FrostedSpacing.s16,
  );

  /// 20 at the start and the end.
  static const EdgeInsets horizontal20 = EdgeInsets.symmetric(
    horizontal: FrostedSpacing.s20,
  );

  /// 6 above and below.
  static const EdgeInsets vertical6 = EdgeInsets.symmetric(
    vertical: FrostedSpacing.s6,
  );

  /// 8 above and below.
  static const EdgeInsets vertical8 = EdgeInsets.symmetric(
    vertical: FrostedSpacing.s8,
  );

  /// The padding of a card on a phone: 16.
  static const EdgeInsets tile = EdgeInsets.all(FrostedSpacing.s16);

  /// The padding of a card on a desktop: 20.
  static const EdgeInsets tileWide = EdgeInsets.all(FrostedSpacing.s20);

  /// The space round the content of a page on a phone: 16 at the sides and 20
  /// at the bottom. The top bar has its own space at the top.
  static const EdgeInsets screen = EdgeInsets.fromLTRB(
    FrostedSpacing.s16,
    0,
    FrostedSpacing.s16,
    FrostedSpacing.s20,
  );

  /// The space round the content of a page on a desktop: 32 at the sides and 40
  /// at the bottom. The top bar has its own space at the top.
  static const EdgeInsets screenWide = EdgeInsets.fromLTRB(
    FrostedSpacing.s32,
    0,
    FrostedSpacing.s32,
    FrostedSpacing.s40,
  );
}

/// The widths of a window at which the layout changes, and the distances that
/// depend on them.
abstract final class FrostedBreakpoints {
  /// The width from which the layout is that of a desktop: a sidebar instead of
  /// the bar at the bottom, wider margins, larger cards and numbers, and
  /// dialogs instead of sheets.
  static const double wide = 1024;

  /// The width from which a window is no longer a phone's. The app keeps its
  /// bar at the bottom, now only as wide as its tabs, and a sheet becomes a
  /// dialog.
  static const double medium = 600;

  /// The smallest tap target on this platform: that for a finger on Android,
  /// iOS and Fuchsia, and that for a mouse on a desktop. It comes from a
  /// `RawTapTargetScope` of your app or else from
  /// [FrostedThemeData.tapTargets].
  static double hitTargetOf(BuildContext context) =>
      (RawTapTargets.maybeOf(context) ?? _targetsOf(context))
          .sizeOn(RawPlatformScope.of(context))
          .height;

  /// The smallest tap target for a finger, on every platform. A message field
  /// and a search field have this height with a mouse too.
  static double touchTargetOf(BuildContext context) =>
      (RawTapTargets.maybeOf(context) ?? _targetsOf(context))
          .touch
          .shortestSide;

  static RawTapTargets _targetsOf(BuildContext context) =>
      FrostedTheme.maybeOf(context)?.tapTargetsAtDensity ??
      FrostedThemeData.defaultTapTargets;

  /// The width of the sidebar on a desktop.
  static const double sidebar = 240;

  /// The number of columns of a page on a desktop.
  static const int columns = 12;

  /// Whether the window has the layout of a desktop.
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wide;

  /// Whether the window is a phone's: narrower than [medium].
  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < medium;

  /// The margin at the sides of a page: 16, or 32 on a desktop.
  static double gutter(BuildContext context) =>
      isWide(context) ? FrostedSpacing.s32 : FrostedSpacing.s16;

  /// The distance between cards: 10, or 16 on a desktop.
  static double gap(BuildContext context) =>
      isWide(context) ? FrostedSpacing.s16 : FrostedSpacing.s10;

  /// The padding of a card: 16, or 20 on a desktop.
  static double pad(BuildContext context) =>
      isWide(context) ? FrostedSpacing.s20 : FrostedSpacing.s16;

  /// The corner radius of a card: 18, or 20 on a desktop, changed by the
  /// theme's shapes ([FrostedThemeData.corner]).
  static double tileRadius(BuildContext context) => FrostedTheme.of(context)
      .corner(
        RawCorner.large,
        isWide(context) ? FrostedCorners.r20 : FrostedCorners.r18,
      );

  /// The corner radius of a panel inside a card: 10, or 12 on a desktop,
  /// changed by the theme's shapes ([FrostedThemeData.corner]).
  static double innerRadius(BuildContext context) => FrostedTheme.of(context)
      .corner(
        RawCorner.small,
        isWide(context) ? FrostedCorners.r12 : FrostedCorners.r10,
      );
}

/// Which way money moved. It sets the colour and the sign of an amount.
enum FrostedMoneyFlow {
  /// An amount that didn't move, such as a balance: in the text colour, without
  /// a sign.
  balance,

  /// Money spent: in the text colour, with a minus.
  outflow,

  /// Money received: in green, with a plus.
  inflow,

  /// Money moved between the owner's own accounts: in the secondary text
  /// colour, without a sign.
  transfer,
}

/// What a chip, a note or a toast is about. Each has a text colour on a pale
/// background of the same colour.
enum FrostedTone {
  /// Nothing special: grey.
  quiet,

  /// Information: blue.
  info,

  /// Success: green.
  success,

  /// A warning: amber.
  warning,

  /// An error or a loss: red.
  danger,
}

/// The colours of one hue, for a category or a series in a chart: a gradient of
/// two colours ([a] and [b]), text colours that can be read on it, and pale
/// backgrounds.
@immutable
final class FrostedHue {
  /// A hue from its colours.
  const FrostedHue({
    required this.a,
    required this.b,
    required this.foreground,
    required this.foregroundDeep,
    required this.tint,
    required this.tintSolid,
    required this.edge,
    this.foregroundQuiet,
    this.foregroundNote,
  });

  /// A pastel hue at [degrees] on the colour wheel, for a palette that names no
  /// hues of its own.
  factory FrostedHue.turned(
    double degrees,
    double saturation, {
    required bool dark,
  }) {
    Color hsl(double h, double s, double l) =>
        HSLColor.fromAHSL(1, h % 360, s, l).toColor();
    final a = hsl(degrees, saturation * 0.78, 0.74);
    final b = hsl(degrees + 15, saturation * 0.72, 0.72);
    final tint = a.withValues(alpha: 0.2);
    return FrostedHue(
      a: a,
      b: b,
      foreground: hsl(degrees, saturation, dark ? 0.8 : 0.36),
      foregroundDeep: hsl(degrees, saturation, 0.24),
      tint: tint,
      tintSolid: a.withValues(alpha: 0.26),
      edge: a.withValues(alpha: 0.34),
    );
  }

  /// This hue for a dark background: its text is [a] mixed with 45% of
  /// [toward], the text colour of the page.
  FrostedHue onDark({required Color toward}) => FrostedHue(
    a: a,
    b: b,
    foreground: Color.lerp(a, toward, 0.45)!,
    foregroundDeep: foregroundDeep,
    tint: tint,
    tintSolid: tintSolid,
    edge: edge,
  );

  /// This hue as Frosted's dark mode has it: its text is [a] mixed with 35% of
  /// [toward], the text colour of the page, and its pale backgrounds are
  /// stronger by [glow].
  FrostedHue lit({required Color toward, double glow = 1.35}) {
    Color up(Color c, double by) {
      final base = c.computeLuminance() < 0.1
          ? const Color(0xFFFFFFFF).withValues(alpha: c.a)
          : c;
      return base.withValues(alpha: math.min(1, base.a * by));
    }

    final fill = up(tint, glow);
    final solid = up(tintSolid, glow);
    return FrostedHue(
      a: a,
      b: b,
      foreground: Color.lerp(a, toward, 0.35)!,
      foregroundDeep: foregroundDeep,
      tint: fill,
      tintSolid: solid,
      edge: up(edge, 1 + (glow - 1) / 2),
    );
  }

  /// The first colour of the gradient.
  final Color a;

  /// The second colour of the gradient.
  final Color b;

  /// The colour of text on [tint].
  final Color foreground;

  /// The colour of text on the gradient itself.
  final Color foregroundDeep;

  /// The pale background.
  final Color tint;

  /// A stronger background, for an avatar or the dot of a legend.
  final Color tintSolid;

  /// The thin line round a surface in this hue.
  final Color edge;

  /// The colour of secondary text on [tint]; null uses [foreground] at 72%.
  /// Read [quiet].
  final Color? foregroundQuiet;

  /// The colour of a note on [tint]; null uses [foreground] at 80%. Read
  /// [note].
  final Color? foregroundNote;

  /// The gradient from left to right, for a bar.
  LinearGradient get band => RawLinearGradient(colors: [a, b]);

  /// The gradient from the top left to the bottom right, for a dot.
  LinearGradient get dot => RawLinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [a, b],
  );

  /// The colour of secondary text on [tint]: [foregroundQuiet], or [foreground]
  /// at 72%.
  Color get quiet =>
      foregroundQuiet ?? foreground.withValues(alpha: foreground.a * .72);

  /// The colour of a note on [tint]: [foregroundNote], or [foreground] at 80%.
  Color get note =>
      foregroundNote ?? foreground.withValues(alpha: foreground.a * .8);

  /// This hue with another text colour.
  FrostedHue inked(Color foreground) => FrostedHue(
    a: a,
    b: b,
    foreground: foreground,
    foregroundDeep: foregroundDeep,
    tint: tint,
    tintSolid: tintSolid,
    edge: edge,
  );

  /// A copy with the given values.
  FrostedHue copyWith({
    Color? a,
    Color? b,
    Color? foreground,
    Color? foregroundDeep,
    Color? tint,
    Color? tintSolid,
    Color? edge,
    Color? foregroundQuiet,
    Color? foregroundNote,
  }) => FrostedHue(
    a: a ?? this.a,
    b: b ?? this.b,
    foreground: foreground ?? this.foreground,
    foregroundDeep: foregroundDeep ?? this.foregroundDeep,
    tint: tint ?? this.tint,
    tintSolid: tintSolid ?? this.tintSolid,
    edge: edge ?? this.edge,
    foregroundQuiet: foregroundQuiet ?? this.foregroundQuiet,
    foregroundNote: foregroundNote ?? this.foregroundNote,
  );

  /// Between [a] and [b], value by value.
  static FrostedHue lerp(FrostedHue a, FrostedHue b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedHue(
      a: Color.lerp(a.a, b.a, t)!,
      b: Color.lerp(a.b, b.b, t)!,
      foreground: Color.lerp(a.foreground, b.foreground, t)!,
      foregroundDeep: Color.lerp(a.foregroundDeep, b.foregroundDeep, t)!,
      tint: Color.lerp(a.tint, b.tint, t)!,
      tintSolid: Color.lerp(a.tintSolid, b.tintSolid, t)!,
      edge: Color.lerp(a.edge, b.edge, t)!,
      foregroundQuiet: a.foregroundQuiet == null && b.foregroundQuiet == null
          ? null
          : Color.lerp(a.quiet, b.quiet, t),
      foregroundNote: a.foregroundNote == null && b.foregroundNote == null
          ? null
          : Color.lerp(a.note, b.note, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedHue &&
          other.a == a &&
          other.b == b &&
          other.foreground == foreground &&
          other.foregroundDeep == foregroundDeep &&
          other.tint == tint &&
          other.tintSolid == tintSolid &&
          other.edge == edge &&
          other.foregroundQuiet == foregroundQuiet &&
          other.foregroundNote == foregroundNote;

  @override
  int get hashCode => Object.hashAll([
    a,
    b,
    foreground,
    foregroundDeep,
    tint,
    tintSolid,
    edge,
    foregroundQuiet,
    foregroundNote,
  ]);
}

/// The named hues of the theme. [categories] has eight for categories and
/// series, [objects] six for things to tell apart, and there are six more:
/// [emerald], [slate], [turquoise], [lavender], [iris] and [silver].
@immutable
final class FrostedHues {
  /// Hues by their names.
  const FrostedHues({
    required this.periwinkle,
    required this.orchid,
    required this.coral,
    required this.apricot,
    required this.lemon,
    required this.mint,
    required this.teal,
    required this.sky,
    required this.cyan,
    required this.seafoam,
    required this.sunset,
    required this.lagoon,
    required this.azure,
    required this.lime,
    required this.emerald,
    required this.slate,
    required this.turquoise,
    required this.lavender,
    required this.iris,
    required this.silver,
  });

  /// Periwinkle, the first of the [categories].
  final FrostedHue periwinkle;

  /// Orchid, the second of the [categories].
  final FrostedHue orchid;

  /// Coral, the third of the [categories].
  final FrostedHue coral;

  /// Apricot, the fourth of the [categories].
  final FrostedHue apricot;

  /// Lemon, the fifth of the [categories].
  final FrostedHue lemon;

  /// Mint, the sixth of the [categories].
  final FrostedHue mint;

  /// Teal, the seventh of the [categories].
  final FrostedHue teal;

  /// Sky, the eighth of the [categories].
  final FrostedHue sky;

  /// Cyan to cornflower, the first of the [objects].
  final FrostedHue cyan;

  /// Seafoam to aqua, the second of the [objects].
  final FrostedHue seafoam;

  /// Amber to rose, the third of the [objects].
  final FrostedHue sunset;

  /// Teal to lavender, the fourth of the [objects].
  final FrostedHue lagoon;

  /// Azure, the fifth of the [objects]. In Frosted's own themes it is the same
  /// as [cyan]; a theme made from a colour has another hue here.
  final FrostedHue azure;

  /// Lime to mint, the sixth of the [objects].
  final FrostedHue lime;

  /// Emerald: green to jade, for money received.
  final FrostedHue emerald;

  /// Slate: a grey violet, for money that is neither received nor spent.
  final FrostedHue slate;

  /// Turquoise to sky.
  final FrostedHue turquoise;

  /// Lavender to lilac.
  final FrostedHue lavender;

  /// Iris: lavender to rose, for a credit card without a brand of its own.
  final FrostedHue iris;

  /// Silver: a pale grey.
  final FrostedHue silver;

  /// Eight hues for categories, in the order of the colour wheel: periwinkle,
  /// orchid, coral, apricot, lemon, mint, teal and sky.
  List<FrostedHue> get categories => [
    periwinkle,
    orchid,
    coral,
    apricot,
    lemon,
    mint,
    teal,
    sky,
  ];

  /// Six hues for things to tell apart, such as accounts or projects: cyan,
  /// seafoam, sunset, lagoon, azure and lime.
  List<FrostedHue> get objects => [cyan, seafoam, sunset, lagoon, azure, lime];

  /// Every hue for Frosted's dark mode ([FrostedHue.lit]).
  FrostedHues lit({required Color toward}) {
    FrostedHue d(FrostedHue h) => h.lit(toward: toward);
    return FrostedHues(
      periwinkle: d(periwinkle),
      orchid: d(orchid),
      coral: d(coral),
      apricot: d(apricot),
      lemon: d(lemon),
      mint: d(mint),
      teal: d(teal),
      sky: d(sky),
      cyan: d(cyan),
      seafoam: d(seafoam),
      sunset: d(sunset),
      lagoon: d(lagoon),
      azure: d(azure),
      lime: d(lime),
      emerald: d(emerald),
      slate: d(slate),
      turquoise: d(turquoise),
      lavender: d(lavender),
      iris: d(iris),
      silver: d(silver),
    );
  }

  /// Every hue for a dark background ([FrostedHue.onDark]).
  FrostedHues onDark({required Color toward}) {
    FrostedHue d(FrostedHue h) => h.onDark(toward: toward);
    return FrostedHues(
      periwinkle: d(periwinkle),
      orchid: d(orchid),
      coral: d(coral),
      apricot: d(apricot),
      lemon: d(lemon),
      mint: d(mint),
      teal: d(teal),
      sky: d(sky),
      cyan: d(cyan),
      seafoam: d(seafoam),
      sunset: d(sunset),
      lagoon: d(lagoon),
      azure: d(azure),
      lime: d(lime),
      emerald: d(emerald),
      slate: d(slate),
      turquoise: d(turquoise),
      lavender: d(lavender),
      iris: d(iris),
      silver: d(silver),
    );
  }

  /// A copy with the given values.
  FrostedHues copyWith({
    FrostedHue? periwinkle,
    FrostedHue? orchid,
    FrostedHue? coral,
    FrostedHue? apricot,
    FrostedHue? lemon,
    FrostedHue? mint,
    FrostedHue? teal,
    FrostedHue? sky,
    FrostedHue? cyan,
    FrostedHue? seafoam,
    FrostedHue? sunset,
    FrostedHue? lagoon,
    FrostedHue? azure,
    FrostedHue? lime,
    FrostedHue? emerald,
    FrostedHue? slate,
    FrostedHue? turquoise,
    FrostedHue? lavender,
    FrostedHue? iris,
    FrostedHue? silver,
  }) => FrostedHues(
    periwinkle: periwinkle ?? this.periwinkle,
    orchid: orchid ?? this.orchid,
    coral: coral ?? this.coral,
    apricot: apricot ?? this.apricot,
    lemon: lemon ?? this.lemon,
    mint: mint ?? this.mint,
    teal: teal ?? this.teal,
    sky: sky ?? this.sky,
    cyan: cyan ?? this.cyan,
    seafoam: seafoam ?? this.seafoam,
    sunset: sunset ?? this.sunset,
    lagoon: lagoon ?? this.lagoon,
    azure: azure ?? this.azure,
    lime: lime ?? this.lime,
    emerald: emerald ?? this.emerald,
    slate: slate ?? this.slate,
    turquoise: turquoise ?? this.turquoise,
    lavender: lavender ?? this.lavender,
    iris: iris ?? this.iris,
    silver: silver ?? this.silver,
  );

  /// Between [a] and [b], value by value.
  static FrostedHues lerp(FrostedHues a, FrostedHues b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedHues(
      periwinkle: FrostedHue.lerp(a.periwinkle, b.periwinkle, t),
      orchid: FrostedHue.lerp(a.orchid, b.orchid, t),
      coral: FrostedHue.lerp(a.coral, b.coral, t),
      apricot: FrostedHue.lerp(a.apricot, b.apricot, t),
      lemon: FrostedHue.lerp(a.lemon, b.lemon, t),
      mint: FrostedHue.lerp(a.mint, b.mint, t),
      teal: FrostedHue.lerp(a.teal, b.teal, t),
      sky: FrostedHue.lerp(a.sky, b.sky, t),
      cyan: FrostedHue.lerp(a.cyan, b.cyan, t),
      seafoam: FrostedHue.lerp(a.seafoam, b.seafoam, t),
      sunset: FrostedHue.lerp(a.sunset, b.sunset, t),
      lagoon: FrostedHue.lerp(a.lagoon, b.lagoon, t),
      azure: FrostedHue.lerp(a.azure, b.azure, t),
      lime: FrostedHue.lerp(a.lime, b.lime, t),
      emerald: FrostedHue.lerp(a.emerald, b.emerald, t),
      slate: FrostedHue.lerp(a.slate, b.slate, t),
      turquoise: FrostedHue.lerp(a.turquoise, b.turquoise, t),
      lavender: FrostedHue.lerp(a.lavender, b.lavender, t),
      iris: FrostedHue.lerp(a.iris, b.iris, t),
      silver: FrostedHue.lerp(a.silver, b.silver, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedHues &&
          other.periwinkle == periwinkle &&
          other.orchid == orchid &&
          other.coral == coral &&
          other.apricot == apricot &&
          other.lemon == lemon &&
          other.mint == mint &&
          other.teal == teal &&
          other.sky == sky &&
          other.cyan == cyan &&
          other.seafoam == seafoam &&
          other.sunset == sunset &&
          other.lagoon == lagoon &&
          other.azure == azure &&
          other.lime == lime &&
          other.emerald == emerald &&
          other.slate == slate &&
          other.turquoise == turquoise &&
          other.lavender == lavender &&
          other.iris == iris &&
          other.silver == silver;

  @override
  int get hashCode => Object.hashAll([
    periwinkle,
    orchid,
    coral,
    apricot,
    lemon,
    mint,
    teal,
    sky,
    cyan,
    seafoam,
    sunset,
    lagoon,
    azure,
    lime,
    emerald,
    slate,
    turquoise,
    lavender,
    iris,
    silver,
  ]);
}

/// The three soft patches of colour behind the content, at the top of a page.
@immutable
final class FrostedLights {
  /// Three patches of colour at this [strength].
  const FrostedLights({
    required this.lilac,
    required this.rose,
    required this.peach,
    required this.strength,
  });

  /// The first one, at the left.
  final Color lilac;

  /// The second one, in the middle.
  final Color rose;

  /// The third one, at the right and further down.
  final Color peach;

  /// How strong they are, from 0 to 1.
  final double strength;

  /// The opacity of each at its centre, before [strength]: [lilac], [rose],
  /// [peach].
  static const List<double> peaks = [0.85, 0.78, 0.75];

  /// The opacity of each at its centre in [FrostedBackdrop.dawn], before
  /// [strength] and [backdropBoost]: [lilac], [rose], [peach].
  static const List<double> backdropShares = [0.95, 0.85, 0.85];

  /// How much stronger than [strength] the backdrop draws them, in light and in
  /// dark mode.
  static double backdropBoost({
    bool? dark,
    @Deprecated('Use dark. This was deprecated after frosted_ui 5.6.0.')
    bool? night,
  }) {
    assert(dark != null || night != null, 'backdropBoost needs `dark`');
    return dark ?? night! ? 1.1 : 1.35;
  }

  /// How much of one patch reaches the centre of another.
  static const double _crossing = 0.25;

  /// The colours of the page where the patches are strongest, over
  /// [background]. Text has to be readable on these. Set [dark] for the
  /// backdrop of dark mode.
  List<Color> peaksOver(
    Color background, {
    bool dark = false,
    @Deprecated('Use dark. This was deprecated after frosted_ui 5.6.0.')
    bool? night,
  }) {
    final inDark = night ?? dark;
    final washes = [lilac, rose, peach];
    Color at(int i, double share) {
      final w = washes[i];
      final most = math.max(
        peaks[i],
        backdropShares[i] * backdropBoost(dark: inDark),
      );
      return w.withValues(alpha: math.min(1.0, w.a * most * strength) * share);
    }

    return [
      for (var i = 0; i < 3; i++) ...[
        Color.alphaBlend(at(i, 1), background),
        for (var j = 0; j < 3; j++)
          if (j != i)
            Color.alphaBlend(
              at(j, _crossing),
              Color.alphaBlend(at(i, 1), background),
            ),
      ],
    ];
  }

  /// A copy with the given values.
  FrostedLights copyWith({
    Color? lilac,
    Color? rose,
    Color? peach,
    double? strength,
  }) => FrostedLights(
    lilac: lilac ?? this.lilac,
    rose: rose ?? this.rose,
    peach: peach ?? this.peach,
    strength: strength ?? this.strength,
  );

  /// Between [a] and [b], value by value.
  static FrostedLights lerp(FrostedLights a, FrostedLights b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedLights(
      lilac: Color.lerp(a.lilac, b.lilac, t)!,
      rose: Color.lerp(a.rose, b.rose, t)!,
      peach: Color.lerp(a.peach, b.peach, t)!,
      strength: lerpDouble(a.strength, b.strength, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedLights &&
          other.lilac == lilac &&
          other.rose == rose &&
          other.peach == peach &&
          other.strength == strength;

  @override
  int get hashCode => Object.hashAll([lilac, rose, peach, strength]);
}

/// The colours of the charts.
@immutable
final class FrostedChartColors {
  /// Colours for the charts.
  const FrostedChartColors({
    required this.line,
    required this.grid,
    required this.areaFrom,
    required this.areaTo,
    required this.label,
    required this.pace,
    required this.endDot,
    required this.endRing,
  });

  /// The gradient of a line, from left to right, at 0, 0.55 and 1.
  final List<Color> line;

  /// The grid lines.
  final Color grid;

  /// The area below a line, at the line. It fades to [areaTo].
  final Color areaFrom;

  /// The area below a line, at the bottom.
  final Color areaTo;

  /// The labels in a chart.
  final Color label;

  /// The dashed line for the expected values.
  final Color pace;

  /// The dot at the end of a line.
  final Color endDot;

  /// The ring round that dot.
  final Color endRing;

  /// The gradient of a line, from [line].
  LinearGradient get lineGradient =>
      RawLinearGradient(colors: line, stops: const [0, 0.55, 1]);

  /// The gradient of the area below a line, from the top to the bottom.
  LinearGradient get area => RawLinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [areaFrom, areaTo],
  );

  /// A copy with the given values.
  FrostedChartColors copyWith({
    List<Color>? line,
    Color? grid,
    Color? areaFrom,
    Color? areaTo,
    Color? label,
    Color? pace,
    Color? endDot,
    Color? endRing,
  }) => FrostedChartColors(
    line: line ?? this.line,
    grid: grid ?? this.grid,
    areaFrom: areaFrom ?? this.areaFrom,
    areaTo: areaTo ?? this.areaTo,
    label: label ?? this.label,
    pace: pace ?? this.pace,
    endDot: endDot ?? this.endDot,
    endRing: endRing ?? this.endRing,
  );

  /// Between [a] and [b], value by value.
  static FrostedChartColors lerp(
    FrostedChartColors a,
    FrostedChartColors b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedChartColors(
      line: _lerpColors(a.line, b.line, t),
      grid: Color.lerp(a.grid, b.grid, t)!,
      areaFrom: Color.lerp(a.areaFrom, b.areaFrom, t)!,
      areaTo: Color.lerp(a.areaTo, b.areaTo, t)!,
      label: Color.lerp(a.label, b.label, t)!,
      pace: Color.lerp(a.pace, b.pace, t)!,
      endDot: Color.lerp(a.endDot, b.endDot, t)!,
      endRing: Color.lerp(a.endRing, b.endRing, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedChartColors &&
          listEquals(other.line, line) &&
          other.grid == grid &&
          other.areaFrom == areaFrom &&
          other.areaTo == areaTo &&
          other.label == label &&
          other.pace == pace &&
          other.endDot == endDot &&
          other.endRing == endRing;

  @override
  int get hashCode => Object.hashAll([
    ...line,
    grid,
    areaFrom,
    areaTo,
    label,
    pace,
    endDot,
    endRing,
  ]);
}

/// The small lights, lines and shadows on Frosted's finer drawings: charts,
/// meters, statements and bank cards. [light] is for light mode and [dark] for
/// dark mode.
@immutable
final class FrostedSheens {
  /// Lights, lines and shadows by their names.
  const FrostedSheens({
    required this.bandSheen,
    required this.bandLight,
    required this.bandShade,
    required this.leaveFill,
    required this.arriveSheen,
    required this.arriveRing,
    required this.tubeSheen,
    required this.tubeLight,
    required this.tubeRing,
    required this.rule,
    required this.beadRing,
    required this.stripRule,
    required this.stripTick,
    required this.struck,
    required this.halo,
    required this.merchantCard,
    required this.bead,
    required this.cardSheen,
    required this.specular,
    required this.debitSpecular,
    required this.paneSpecular,
    required this.paneHaze,
    required this.newGoalFill,
    required this.newGoalRing,
    required this.ghostEdge,
    required this.debitFrom,
    required this.debitTo,
    required this.debitShade,
    required this.frozenShade,
    required this.frostStreak,
    required this.frostHaze,
    required this.frostTint,
    required this.frostGlow,
    required this.frostRing,
    required this.frostMarkFill,
    required this.frostMarkRing,
    required this.frostMarkShade,
    required this.pillFill,
    required this.pillRing,
    required this.pillEdge,
  });

  /// A copy for a dark page with other colours, each at the opacity it has
  /// here: [halo] from [background], [merchantCard] from [glass], [bead] from
  /// [bead], and [struck] from [text].
  FrostedSheens on({
    required Color background,
    required Color glass,
    required Color bead,
    required Color text,
  }) {
    return FrostedSheens(
      bandSheen: bandSheen,
      bandLight: bandLight,
      bandShade: bandShade,
      leaveFill: leaveFill,
      arriveSheen: arriveSheen,
      arriveRing: arriveRing,
      tubeSheen: tubeSheen,
      tubeLight: tubeLight,
      tubeRing: tubeRing,
      rule: rule,
      beadRing: beadRing,
      stripRule: stripRule,
      stripTick: stripTick,
      struck: text.withValues(alpha: struck.a),
      halo: background.withValues(alpha: halo.a),
      merchantCard: glass.withValues(alpha: merchantCard.a),
      bead: bead,
      cardSheen: cardSheen,
      specular: specular,
      debitSpecular: debitSpecular,
      paneSpecular: paneSpecular,
      paneHaze: paneHaze,
      newGoalFill: newGoalFill,
      newGoalRing: newGoalRing,
      ghostEdge: ghostEdge,
      debitFrom: debitFrom,
      debitTo: debitTo,
      debitShade: debitShade,
      frozenShade: frozenShade,
      frostStreak: frostStreak,
      frostHaze: frostHaze,
      frostTint: frostTint,
      frostGlow: frostGlow,
      frostRing: frostRing,
      frostMarkFill: frostMarkFill,
      frostMarkRing: frostMarkRing,
      frostMarkShade: frostMarkShade,
      pillFill: pillFill,
      pillRing: pillRing,
      pillEdge: pillEdge,
    );
  }

  /// The light on the upper half of a bar in a money chart.
  final Color bandSheen;

  /// The light line at the top of such a bar.
  final Color bandLight;

  /// The dark line at the bottom of such a bar.
  final Color bandShade;

  /// The background of a bar for money that leaves.
  final Color leaveFill;

  /// The light on a bar for money that arrives.
  final Color arriveSheen;

  /// The line round a bar for money that arrives.
  final Color arriveRing;

  /// The light on the filled range of a meter.
  final Color tubeSheen;

  /// The light line at the top of a meter.
  final Color tubeLight;

  /// The line round the track of a meter.
  final Color tubeRing;

  /// The line of a statement.
  final Color rule;

  /// The ring round the due date of a statement.
  final Color beadRing;

  /// The line of a strip of days.
  final Color stripRule;

  /// The marks of the days on that strip.
  final Color stripTick;

  /// The line through a balance that no longer counts.
  final Color struck;

  /// The soft ring round the check mark of a finished task.
  final Color halo;

  /// The background of a merchant's card on a desktop.
  final Color merchantCard;

  /// The background of a point in a statement, and of the current day on the
  /// strip.
  final Color bead;

  /// The light line at the top of a bank card.
  final Color cardSheen;

  /// The band of light across a credit card.
  final Color specular;

  /// The band of light across a debit card.
  final Color debitSpecular;

  /// The band of light across a wide panel.
  final Color paneSpecular;

  /// The light in the top start corner of a panel.
  final Color paneHaze;

  /// The background of the empty card for a new goal.
  final Color newGoalFill;

  /// The line round the empty card for a new goal.
  final Color newGoalRing;

  /// The outer line round the empty card for a new goal.
  final Color ghostEdge;

  /// The first colour of a debit card, in the top start corner.
  final Color debitFrom;

  /// The last colour of a debit card, in the bottom end corner.
  final Color debitTo;

  /// The shadow of a debit card.
  final Color debitShade;

  /// The shadow of a frozen card.
  final Color frozenShade;

  /// The streaks on a frozen card.
  final Color frostStreak;

  /// The haze on a frozen card.
  final Color frostHaze;

  /// The gradient on a frozen card, in three colours.
  final List<Color> frostTint;

  /// The glow inside the border of a frozen card.
  final Color frostGlow;

  /// The line round a frozen card.
  final Color frostRing;

  /// The background of the snowflake on a frozen card.
  final Color frostMarkFill;

  /// The line round the snowflake on a frozen card.
  final Color frostMarkRing;

  /// The shadow of the snowflake on a frozen card.
  final Color frostMarkShade;

  /// The background of the small label on a bank card.
  final Color pillFill;

  /// The light line inside that label.
  final Color pillRing;

  /// The thin line round that label.
  final Color pillEdge;

  /// The old name of [light].
  @Deprecated(
    'Use FrostedSheens.light. This was deprecated after frosted_ui 5.6.0.',
  )
  static const FrostedSheens day = light;

  /// The old name of [dark].
  @Deprecated(
    'Use FrostedSheens.dark. This was deprecated after frosted_ui 5.6.0.',
  )
  static const FrostedSheens night = dark;

  /// Those of light mode.
  static const FrostedSheens light = FrostedSheens(
    bandSheen: Color(0x66FFFFFF),
    bandLight: Color(0x73FFFFFF),
    bandShade: Color(0x0D15152D),
    leaveFill: Color(0xB3FFFFFF),
    arriveSheen: Color(0x99FFFFFF),
    arriveRing: Color(0xE6FFFFFF),
    tubeSheen: Color(0x73FFFFFF),
    tubeLight: Color(0x80FFFFFF),
    tubeRing: Color(0x0B15152D),
    rule: Color(0x2415152D),
    beadRing: Color(0x4D15152D),
    stripRule: Color(0x1A15152D),
    stripTick: Color(0x1F15152D),
    struck: Color(0x6615152D),
    halo: Color(0xB8FFFFFF),
    merchantCard: Color(0x80FFFFFF),
    bead: Color(0xFFFFFFFF),
    cardSheen: Color(0xE6FFFFFF),
    specular: Color(0x8CFFFFFF),
    debitSpecular: Color(0x99FFFFFF),
    paneSpecular: Color(0x6BFFFFFF),
    paneHaze: Color(0x8CFFFFFF),
    newGoalFill: Color(0x5CFFFFFF),
    newGoalRing: Color(0xB3FFFFFF),
    ghostEdge: Color(0x1415152D),
    debitFrom: Color(0xF5DCECFA),
    debitTo: Color(0xE6ECF1FC),
    debitShade: Color(0x731E508C),
    frozenShade: Color(0x73285A96),
    frostStreak: Color(0x4DFFFFFF),
    frostHaze: Color(0x80FFFFFF),
    frostTint: [Color(0xBDF8FBFF), Color(0x99D6E5F8), Color(0xB8ECF2FC)],
    frostGlow: Color(0x668CB4EB),
    frostRing: Color(0xCCFFFFFF),
    frostMarkFill: Color(0xE0FFFFFF),
    frostMarkRing: Color(0x4D78AAE6),
    frostMarkShade: Color(0x80285A96),
    pillFill: Color(0x8CFFFFFF),
    pillRing: Color(0xCCFFFFFF),
    pillEdge: Color(0x0D15152D),
  );

  /// Those of dark mode.
  static const FrostedSheens dark = FrostedSheens(
    bandSheen: Color(0x38FFFFFF),
    bandLight: Color(0x4DFFFFFF),
    bandShade: Color(0x4D000000),
    leaveFill: Color(0x1AFFFFFF),
    arriveSheen: Color(0x47FFFFFF),
    arriveRing: Color(0x73FFFFFF),
    tubeSheen: Color(0x38FFFFFF),
    tubeLight: Color(0x42FFFFFF),
    tubeRing: Color(0x12FFFFFF),
    rule: Color(0x29FFFFFF),
    beadRing: Color(0x5CFFFFFF),
    stripRule: Color(0x1FFFFFFF),
    stripTick: Color(0x24FFFFFF),
    struck: Color(0x73F3F2FA),
    halo: Color(0xB80E0D15),
    merchantCard: Color(0x80262532),
    bead: Color(0xFF363542),
    cardSheen: Color(0x38FFFFFF),
    specular: Color(0x17FFFFFF),
    debitSpecular: Color(0x1AFFFFFF),
    paneSpecular: Color(0x0FFFFFFF),
    paneHaze: Color(0x14FFFFFF),
    newGoalFill: Color(0x0AFFFFFF),
    newGoalRing: Color(0x24FFFFFF),
    ghostEdge: Color(0x14FFFFFF),
    debitFrom: Color(0xEB243A5C),
    debitTo: Color(0xE61A243A),
    debitShade: Color(0x80000000),
    frozenShade: Color(0x80000000),
    frostStreak: Color(0x1AFFFFFF),
    frostHaze: Color(0x0FFFFFFF),
    frostTint: [Color(0xB31C2A40), Color(0x8C22324D), Color(0xA61A2638)],
    frostGlow: Color(0x4778AAE6),
    frostRing: Color(0x38FFFFFF),
    frostMarkFill: Color(0xE62A3A55),
    frostMarkRing: Color(0x5978AAE6),
    frostMarkShade: Color(0x80000000),
    pillFill: Color(0x14FFFFFF),
    pillRing: Color(0x29FFFFFF),
    pillEdge: Color(0x33000000),
  );

  /// A copy with the given values.
  FrostedSheens copyWith({
    Color? bandSheen,
    Color? bandLight,
    Color? bandShade,
    Color? leaveFill,
    Color? arriveSheen,
    Color? arriveRing,
    Color? tubeSheen,
    Color? tubeLight,
    Color? tubeRing,
    Color? rule,
    Color? beadRing,
    Color? stripRule,
    Color? stripTick,
    Color? struck,
    Color? halo,
    Color? merchantCard,
    Color? bead,
    Color? cardSheen,
    Color? specular,
    Color? debitSpecular,
    Color? paneSpecular,
    Color? paneHaze,
    Color? newGoalFill,
    Color? newGoalRing,
    Color? ghostEdge,
    Color? debitFrom,
    Color? debitTo,
    Color? debitShade,
    Color? frozenShade,
    Color? frostStreak,
    Color? frostHaze,
    List<Color>? frostTint,
    Color? frostGlow,
    Color? frostRing,
    Color? frostMarkFill,
    Color? frostMarkRing,
    Color? frostMarkShade,
    Color? pillFill,
    Color? pillRing,
    Color? pillEdge,
  }) => FrostedSheens(
    bandSheen: bandSheen ?? this.bandSheen,
    bandLight: bandLight ?? this.bandLight,
    bandShade: bandShade ?? this.bandShade,
    leaveFill: leaveFill ?? this.leaveFill,
    arriveSheen: arriveSheen ?? this.arriveSheen,
    arriveRing: arriveRing ?? this.arriveRing,
    tubeSheen: tubeSheen ?? this.tubeSheen,
    tubeLight: tubeLight ?? this.tubeLight,
    tubeRing: tubeRing ?? this.tubeRing,
    rule: rule ?? this.rule,
    beadRing: beadRing ?? this.beadRing,
    stripRule: stripRule ?? this.stripRule,
    stripTick: stripTick ?? this.stripTick,
    struck: struck ?? this.struck,
    halo: halo ?? this.halo,
    merchantCard: merchantCard ?? this.merchantCard,
    bead: bead ?? this.bead,
    cardSheen: cardSheen ?? this.cardSheen,
    specular: specular ?? this.specular,
    debitSpecular: debitSpecular ?? this.debitSpecular,
    paneSpecular: paneSpecular ?? this.paneSpecular,
    paneHaze: paneHaze ?? this.paneHaze,
    newGoalFill: newGoalFill ?? this.newGoalFill,
    newGoalRing: newGoalRing ?? this.newGoalRing,
    ghostEdge: ghostEdge ?? this.ghostEdge,
    debitFrom: debitFrom ?? this.debitFrom,
    debitTo: debitTo ?? this.debitTo,
    debitShade: debitShade ?? this.debitShade,
    frozenShade: frozenShade ?? this.frozenShade,
    frostStreak: frostStreak ?? this.frostStreak,
    frostHaze: frostHaze ?? this.frostHaze,
    frostTint: frostTint ?? this.frostTint,
    frostGlow: frostGlow ?? this.frostGlow,
    frostRing: frostRing ?? this.frostRing,
    frostMarkFill: frostMarkFill ?? this.frostMarkFill,
    frostMarkRing: frostMarkRing ?? this.frostMarkRing,
    frostMarkShade: frostMarkShade ?? this.frostMarkShade,
    pillFill: pillFill ?? this.pillFill,
    pillRing: pillRing ?? this.pillRing,
    pillEdge: pillEdge ?? this.pillEdge,
  );

  /// Between [a] and [b], value by value.
  static FrostedSheens lerp(FrostedSheens a, FrostedSheens b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedSheens(
      bandSheen: Color.lerp(a.bandSheen, b.bandSheen, t)!,
      bandLight: Color.lerp(a.bandLight, b.bandLight, t)!,
      bandShade: Color.lerp(a.bandShade, b.bandShade, t)!,
      leaveFill: Color.lerp(a.leaveFill, b.leaveFill, t)!,
      arriveSheen: Color.lerp(a.arriveSheen, b.arriveSheen, t)!,
      arriveRing: Color.lerp(a.arriveRing, b.arriveRing, t)!,
      tubeSheen: Color.lerp(a.tubeSheen, b.tubeSheen, t)!,
      tubeLight: Color.lerp(a.tubeLight, b.tubeLight, t)!,
      tubeRing: Color.lerp(a.tubeRing, b.tubeRing, t)!,
      rule: Color.lerp(a.rule, b.rule, t)!,
      beadRing: Color.lerp(a.beadRing, b.beadRing, t)!,
      stripRule: Color.lerp(a.stripRule, b.stripRule, t)!,
      stripTick: Color.lerp(a.stripTick, b.stripTick, t)!,
      struck: Color.lerp(a.struck, b.struck, t)!,
      halo: Color.lerp(a.halo, b.halo, t)!,
      merchantCard: Color.lerp(a.merchantCard, b.merchantCard, t)!,
      bead: Color.lerp(a.bead, b.bead, t)!,
      cardSheen: Color.lerp(a.cardSheen, b.cardSheen, t)!,
      specular: Color.lerp(a.specular, b.specular, t)!,
      debitSpecular: Color.lerp(a.debitSpecular, b.debitSpecular, t)!,
      paneSpecular: Color.lerp(a.paneSpecular, b.paneSpecular, t)!,
      paneHaze: Color.lerp(a.paneHaze, b.paneHaze, t)!,
      newGoalFill: Color.lerp(a.newGoalFill, b.newGoalFill, t)!,
      newGoalRing: Color.lerp(a.newGoalRing, b.newGoalRing, t)!,
      ghostEdge: Color.lerp(a.ghostEdge, b.ghostEdge, t)!,
      debitFrom: Color.lerp(a.debitFrom, b.debitFrom, t)!,
      debitTo: Color.lerp(a.debitTo, b.debitTo, t)!,
      debitShade: Color.lerp(a.debitShade, b.debitShade, t)!,
      frozenShade: Color.lerp(a.frozenShade, b.frozenShade, t)!,
      frostStreak: Color.lerp(a.frostStreak, b.frostStreak, t)!,
      frostHaze: Color.lerp(a.frostHaze, b.frostHaze, t)!,
      frostTint: _lerpColors(a.frostTint, b.frostTint, t),
      frostGlow: Color.lerp(a.frostGlow, b.frostGlow, t)!,
      frostRing: Color.lerp(a.frostRing, b.frostRing, t)!,
      frostMarkFill: Color.lerp(a.frostMarkFill, b.frostMarkFill, t)!,
      frostMarkRing: Color.lerp(a.frostMarkRing, b.frostMarkRing, t)!,
      frostMarkShade: Color.lerp(a.frostMarkShade, b.frostMarkShade, t)!,
      pillFill: Color.lerp(a.pillFill, b.pillFill, t)!,
      pillRing: Color.lerp(a.pillRing, b.pillRing, t)!,
      pillEdge: Color.lerp(a.pillEdge, b.pillEdge, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedSheens &&
          other.bandSheen == bandSheen &&
          other.bandLight == bandLight &&
          other.bandShade == bandShade &&
          other.leaveFill == leaveFill &&
          other.arriveSheen == arriveSheen &&
          other.arriveRing == arriveRing &&
          other.tubeSheen == tubeSheen &&
          other.tubeLight == tubeLight &&
          other.tubeRing == tubeRing &&
          other.rule == rule &&
          other.beadRing == beadRing &&
          other.stripRule == stripRule &&
          other.stripTick == stripTick &&
          other.struck == struck &&
          other.halo == halo &&
          other.merchantCard == merchantCard &&
          other.bead == bead &&
          other.cardSheen == cardSheen &&
          other.specular == specular &&
          other.debitSpecular == debitSpecular &&
          other.paneSpecular == paneSpecular &&
          other.paneHaze == paneHaze &&
          other.newGoalFill == newGoalFill &&
          other.newGoalRing == newGoalRing &&
          other.ghostEdge == ghostEdge &&
          other.debitFrom == debitFrom &&
          other.debitTo == debitTo &&
          other.debitShade == debitShade &&
          other.frozenShade == frozenShade &&
          other.frostStreak == frostStreak &&
          other.frostHaze == frostHaze &&
          listEquals(other.frostTint, frostTint) &&
          other.frostGlow == frostGlow &&
          other.frostRing == frostRing &&
          other.frostMarkFill == frostMarkFill &&
          other.frostMarkRing == frostMarkRing &&
          other.frostMarkShade == frostMarkShade &&
          other.pillFill == pillFill &&
          other.pillRing == pillRing &&
          other.pillEdge == pillEdge;

  @override
  int get hashCode => Object.hashAll([
    bandSheen,
    bandLight,
    bandShade,
    leaveFill,
    arriveSheen,
    arriveRing,
    tubeSheen,
    tubeLight,
    tubeRing,
    rule,
    beadRing,
    stripRule,
    stripTick,
    struck,
    halo,
    merchantCard,
    bead,
    cardSheen,
    specular,
    debitSpecular,
    paneSpecular,
    paneHaze,
    newGoalFill,
    newGoalRing,
    ghostEdge,
    debitFrom,
    debitTo,
    debitShade,
    frozenShade,
    frostStreak,
    frostHaze,
    ...frostTint,
    frostGlow,
    frostRing,
    frostMarkFill,
    frostMarkRing,
    frostMarkShade,
    pillFill,
    pillRing,
    pillEdge,
  ]);
}

/// A CSS `box-shadow` in Flutter: CSS blurs with half the blur radius as the
/// standard deviation, and Flutter with `0.57735 r + 0.5`.
BoxShadow _css(double y, double blur, double spread, Color color) => BoxShadow(
  offset: Offset(0, y),
  blurRadius: blur <= 0 ? 0 : math.max(0, (blur / 2 - 0.5) / 0.57735),
  spreadRadius: spread,
  color: color,
);

/// The theme of Frosted: colours, glass, text styles, shadows, shapes and the
/// styles of all components.
///
/// [FrostedThemeData.opal] is the default, and [FrostedThemeData.from] makes
/// one from a colour. Change single values with [copyWith]. A [FrostedTheme]
/// gives it to the widgets below.
@immutable
class FrostedThemeData with Diagnosticable {
  /// A theme from its groups of values.
  const FrostedThemeData._({
    required this.id,
    required this.brightness,
    required this.colorScheme,
    required this.textTheme,
    required this.shadows,
    required this.glass,
    required this.pearl,
    required this.toast,
    required this.hues,
    required this.lights,
    required this.charts,
    required this.sheens,
    this._density,
    this.device,
    this.typeface = defaultTypeface,
    this.displayTypeface = defaultDisplayTypeface,
    required this.components,
    required this.backdrop,
    required this.opaqueMaterials,
    this.merges = const FrostedMerges(),
    this.fontFamilyFallback = const [],
    this.shapeScheme = defaultShapeScheme,
    this.glyphs = FrostedGlyphs.roles,
    this.motion = FrostedMotion.look,
    this.tapTargets = defaultTapTargets,
    this.extensions = RawThemeExtensions.empty,
    this._materials,
    this.thickness = FrostedGlassThickness.regular,
    this.grain = FrostedGrain.none,
    this.rim = FrostedRim.look,
    this.controlHeights = FrostedControlHeights.look,
  });

  /// A theme from every single value.
  factory FrostedThemeData._raw({
    required String id,
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceAlt,
    required Color surfaceInverse,
    required Color borderStrong,
    required Color textPrimary,
    required Color textSecondary,
    required Color textTertiary,
    required Color textInverse,
    required Color accent,
    required Color onAccent,
    required Color accentSubtle,
    required Color success,
    required Color onSuccess,
    required Color successSubtle,
    required Color warning,
    required Color warningSubtle,
    required Color danger,
    required Color onDanger,
    required Color dangerSubtle,
    required Color overlay,
    required Color accentText,
    required Color hairline,
    required Color wash,
    required Color glass,
    required Color glassHi,
    required Color glassEdge,
    required Color glassRim,
    required Color well,
    required Color wellEdge,
    required Color plane,
    required Color actTop,
    required Color actBottom,
    required Color actSheen,
    required Color onAct,
    required Color ringInner,
    required Color ringOuter,
    required Color moneyIn,
    required Color moneyInTint,
    required Color over,
    required Color overTint,
    required Color cold,
    required Color coldTint,
    required Color coldEdge,
    required FrostedHues hues,
    required FrostedLights lights,
    required List<Color> rimStops,
    required Color pearlFrom,
    required Color pearlTo,
    required Color pearlBlush,
    required List<Color> pearlRim,
    required List<Color> pearlGlow,
    required Color pearlInk,
    required Color pearlInkQuiet,
    required Color utilFrom,
    required Color utilTo,
    required Color utilTrack,
    required List<Color> avatarStops,
    required FrostedChartColors charts,
    required FrostedSheens sheens,
    required Color topFrost,
    required Color barFill,
    required Color barFade,
    required Color sideFill,
    required Color sideEdge,
    required Color navCurrent,
    required Color sheetTop,
    required Color sheetBottom,
    required Color sheetEdge,
    required Color grabber,
    required Color menuFill,
    required Color menuEdge,
    required Color toastTop,
    required Color toastBottom,
    required Color onToast,
    required Color toastSheen,
    required Color toastMarkFill,
    required Color toastMarkInk,
    required Color toastAction,
    required Color unreadDot,
    required Color trackFill,
    required Color trackEdge,
    required Color meterTrack,
    required Color paceTick,
    required Color paceRing,
    required Color toggleTrack,
    required Color knob,
    Color? controlEdge,
    Color? onChosen,
    Color? onUnreadDot,
    required List<BoxShadow> lift,
    required List<BoxShadow> barShadow,
    required List<BoxShadow> sheetShadow,
    required List<BoxShadow> dialogShadow,
    required List<BoxShadow> menuShadow,
    required List<BoxShadow> toastShadow,
    required List<BoxShadow> actShadow,
    required List<BoxShadow> raisedShadow,
    required List<BoxShadow> pearlShadow,
    required List<BoxShadow> ticketShadow,
    required List<BoxShadow> knobShadow,
    required TextStyle giant,
    required TextStyle display,
    required TextStyle figure,
    required TextStyle figureSmall,
    required TextStyle stat,
    required TextStyle hero,
    required TextStyle h1,
    required TextStyle h2,
    required TextStyle h3,
    required TextStyle bodyLarge,
    required TextStyle body,
    required TextStyle bodySmall,
    required TextStyle amount,
    required TextStyle amountSmall,
    required TextStyle caption,
    required TextStyle note,
    required TextStyle label,
    required TextStyle labelSmall,
    required TextStyle link,
    required TextStyle tab,
    required TextStyle eyebrow,
    required TextStyle mono,
    required TextStyle monoSmall,
    required TextStyle monogram,
    required TextStyle wordmark,
    FrostedDensity? density,
    FrostedDevice? device,
    FrostedComponentThemes components = const FrostedComponentThemes(),
    FrostedBackdrop backdrop = const FrostedBackdrop.dawn(),
    bool opaqueMaterials = false,
  }) => FrostedThemeData._(
    id: id,
    brightness: brightness,
    colorScheme: FrostedColorScheme(
      background: background,
      surface: surface,
      surfaceAlt: surfaceAlt,
      surfaceInverse: surfaceInverse,
      border: hairline,
      borderStrong: borderStrong,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textTertiary: textTertiary,
      textInverse: textInverse,
      accent: accent,
      onAccent: onAccent,
      accentSubtle: accentSubtle,
      accentText: accentText,
      success: success,
      onSuccess: onSuccess,
      successSubtle: successSubtle,
      warning: warning,
      warningSubtle: warningSubtle,
      danger: danger,
      onDanger: onDanger,
      dangerSubtle: dangerSubtle,
      overlay: overlay,
      buttonTop: actTop,
      buttonBottom: actBottom,
      buttonSheen: actSheen,
      onButton: onAct,
      ringInner: ringInner,
      ringOuter: ringOuter,
      moneyIn: moneyIn,
      moneyInTint: moneyInTint,
      over: over,
      overTint: overTint,
      cold: cold,
      coldTint: coldTint,
      coldEdge: coldEdge,
      unreadDot: unreadDot,
      meterTrack: meterTrack,
      paceTick: paceTick,
      paceTickRing: paceRing,
      toggleTrack: toggleTrack,
      toggleKnob: knob,
      controlEdge: controlEdge,
      onChosen: onChosen,
      onUnreadDot: onUnreadDot,
    ),
    textTheme: FrostedTextTheme(
      displayLarge: giant,
      displayMedium: display,
      displaySmall: figure,
      headlineLarge: figureSmall,
      headlineMedium: hero,
      headlineSmall: h1,
      titleLarge: h2,
      titleMedium: body,
      titleSmall: h3,
      bodyLarge: bodyLarge,
      bodyMedium: bodySmall,
      bodySmall: note,
      labelLarge: label,
      labelMedium: caption,
      labelSmall: labelSmall,
      overline: eyebrow,
      stat: stat,
      amount: amount,
      amountSmall: amountSmall,
      link: link,
      tab: tab,
      mono: mono,
      monoSmall: monoSmall,
      monogram: monogram,
      wordmark: wordmark,
    ),
    shadows: FrostedShadows(
      tile: lift,
      bar: barShadow,
      sheet: sheetShadow,
      dialog: dialogShadow,
      menu: menuShadow,
      toast: toastShadow,
      button: actShadow,
      raised: raisedShadow,
      pearl: pearlShadow,
      ticket: ticketShadow,
      toggleKnob: knobShadow,
    ),
    glass: FrostedGlassColors(
      fill: glass,
      fillHigh: glassHi,
      edge: glassEdge,
      rim: glassRim,
      spectrumStops: rimStops,
      tint: wash,
      well: well,
      wellEdge: wellEdge,
      plane: plane,
      topFrost: topFrost,
      bar: barFill,
      barFade: barFade,
      sidebar: sideFill,
      sidebarEdge: sideEdge,
      navCurrent: navCurrent,
      sheetTop: sheetTop,
      sheetBottom: sheetBottom,
      sheetEdge: sheetEdge,
      grabber: grabber,
      menu: menuFill,
      menuEdge: menuEdge,
      track: trackFill,
      trackEdge: trackEdge,
    ),
    pearl: FrostedPearlColors(
      from: pearlFrom,
      to: pearlTo,
      blush: pearlBlush,
      rim: pearlRim,
      glow: pearlGlow,
      text: pearlInk,
      textSecondary: pearlInkQuiet,
      usageFrom: utilFrom,
      usageTo: utilTo,
      usageTrack: utilTrack,
      avatar: avatarStops,
    ),
    toast: FrostedToastColors(
      top: toastTop,
      bottom: toastBottom,
      text: onToast,
      sheen: toastSheen,
      mark: toastMarkFill,
      onMark: toastMarkInk,
      action: toastAction,
    ),
    hues: hues,
    lights: lights,
    charts: charts,
    sheens: sheens,
    density: density,
    device: device,
    components: components,
    backdrop: backdrop,
    opaqueMaterials: opaqueMaterials,
  );

  /// A theme from the tokens of a palette, for light or dark mode.
  ///
  /// Buttons have the palette's accent, the glass its `surface` at 62%, and the
  /// text its text colours. The hues are turned round the colour wheel from the
  /// accent, and the charts run from the accent to `danger`. In dark mode the
  /// hues, the patches of colour and the lights are those for a dark page.
  ///
  /// The fonts are Frosted's own, whatever the palette names.
  static const double _dayStrong = 0x24 / 0xFF;
  static const double _dayLine = 0x12 / 0xFF;
  static const double _daySheetEdge = 0x0D / 0xFF;
  static const double _dayMenuEdge = 0x0F / 0xFF;
  static const double _dayTrackEdge = 0x0A / 0xFF;
  // A knob's shade in light mode: one soft shade under it, falling below, as
  // faint as a field's inner shade.
  static const double _dayKnob = 0.07;

  factory FrostedThemeData._fromTokens(
    String id,
    FrostedTokens tokens,
    Brightness brightness, {
    RawAccentFill? seeded,
  }) {
    final dark = brightness == Brightness.dark;
    final c = dark ? tokens.dark : tokens.light;
    const white = Color(0xFFFFFFFF);
    Color a(Color color, double alpha) => color.withValues(alpha: alpha);
    // The palette's own line, unless the ink at Opal's strength for that
    // line is lighter over white drawn once and drawn twice (a rule two
    // borders share): a line only ever gets lighter.
    Color thin(Color own, double strength) {
      final opal = a(c.textPrimary, strength);
      double once(Color line) =>
          Color.alphaBlend(line, white).computeLuminance();
      double twice(Color line) => Color.alphaBlend(
        line,
        Color.alphaBlend(line, white),
      ).computeLuminance();
      return once(opal) > once(own) && twice(opal) > twice(own) ? opal : own;
    }

    TextStyle type(
      FrostedTokenType t,
      Color color, {
      required double size,
      required double line,
      int? weight,
      double? trackingEm,
      bool display = false,
      bool tabular = false,
    }) => _type(
      face: display ? displayFontFamily : textFontFamily,
      size: size,
      line: line,
      weight: weight ?? t.weight,
      trackingEm: trackingEm ?? t.letterSpacing / t.size,
      color: color,
      tabular: tabular,
    );

    final accent = HSLColor.fromColor(c.accent);
    // The information blue turns from the accent, at least half saturated:
    // a muted accent (Jade's sage) gave a blue that read as grey.
    Color turned(double degrees) => accent
        .withHue(degrees % 360)
        .withSaturation(math.max(accent.saturation, 0.55))
        .toColor();
    // Dark mode's light: a hue at the saturated middle of its lightness, so
    // a wash glows on a dark canvas instead of hazing it (a grey stays grey).
    Color glow(Color color, double lightness) {
      final h = HSLColor.fromColor(color);
      final s = h.saturation < 0.1
          ? h.saturation
          : h.saturation.clamp(0.45, 0.7);
      return h.withSaturation(s).withLightness(lightness).toColor();
    }

    // The page's washes in light and dark mode. In dark mode each glows at the
    // saturated middle of its lightness, at half strength.
    FrostedLights lightsOf(FrostedTokenColors k, {required bool dark}) {
      if (dark) {
        return FrostedLights(
          lilac: glow(k.accent, 0.6),
          rose: glow(k.danger, 0.53),
          peach: glow(k.warning, 0.55),
          strength: 0.5,
        );
      }
      return FrostedLights(
        lilac: Color.lerp(k.accent, white, 0.6)!,
        rose: Color.lerp(k.danger, white, 0.6)!,
        peach: Color.lerp(k.warning, white, 0.6)!,
        strength: 0.6,
      );
    }

    // A hue of the spectrum: light mode's pastel, turned on the light set; in
    // dark mode the same pastel lit from within.
    FrostedHue hue(double degrees) {
      final day = FrostedHue.turned(
        degrees,
        accent.saturation.clamp(0.35, 0.8),
        dark: false,
      );
      return dark ? day.lit(toward: c.textPrimary) : day;
    }

    final cold = turned(212);
    final accentText = c.accentText;
    // The act: the record's accent and its words. A seeded theme
    // ([FrostedThemeData.from]) names its act's fill and words apart from
    // the accent its light and spectrum turn from.
    final act = seeded?.fill ?? c.accent;
    final onAct = seeded?.foreground ?? c.onAccent;
    final categories = [for (var i = 0; i < 8; i++) hue(accent.hue + i * 45)];
    final objects = [
      for (var i = 0; i < 6; i++) hue(accent.hue + 120 + i * 60),
    ];
    final moneyInTint = a(c.success, dark ? 0.18 : 0.13);
    final overTint = a(c.danger, dark ? 0.18 : 0.12);
    final coldTint = a(cold, 0.16);

    // A warning keeps 40° of hue from the danger, turned toward amber: a
    // palette's burnt orange beside its brick red read as one tone.
    double hueGap(Color x, Color y) {
      final d = (RawHct.fromColor(x).hue - RawHct.fromColor(y).hue).abs();
      return d > 180 ? 360 - d : d;
    }

    var warm = c.warning;
    Color warnTintOf(Color w) => a(w, dark ? 0.18 : 0.2);
    for (var i = 0; i < 30 && hueGap(warm, c.danger) < 40; i++) {
      final h = HSLColor.fromColor(warm);
      warm = h.withHue((h.hue + 2) % 360).toColor();
    }
    final warnTint = warnTintOf(warm);
    FrostedHue night(FrostedHue h) => dark ? h.lit(toward: c.textPrimary) : h;
    final moneyIn = night(
      FrostedHue(
        a: Color.lerp(c.success, white, 0.35)!,
        b: Color.lerp(c.success, white, 0.45)!,
        foreground: c.success,
        foregroundDeep: Color.lerp(c.success, c.textPrimary, 0.4)!,
        tint: a(c.success, 0.13),
        tintSolid: a(c.success, 0.16),
        edge: a(c.success, 0.3),
      ),
    );
    final move = night(
      FrostedHue(
        a: Color.lerp(c.textTertiary, white, 0.3)!,
        b: c.textTertiary,
        foreground: c.textSecondary,
        foregroundDeep: c.textPrimary,
        tint: a(c.textPrimary, 0.045),
        tintSolid: a(c.textPrimary, 0.05),
        edge: a(c.textPrimary, 0.08),
      ),
    );
    final signature = hue(accent.hue);
    final md = [for (final s in c.shadowMd) s.shadow];
    final lg = [for (final s in c.shadowLg) s.shadow];
    final pale = [
      for (final i in [0, 2, 3, 5, 7]) categories[i].a,
    ];
    // The act's top: the act eased 10% toward white.
    final actTop = Color.lerp(act, white, 0.1)!;
    // A shadow is the ink's own shade in light mode and black in dark mode.
    const black = Color(0xFF000000);
    final shade = dark ? black : Color.lerp(c.textPrimary, c.accent, 0.3)!;
    // Dark glass: the tile a step toward the well, so it holds the washes
    // behind it as light mode's does, rimmed along the top in white.
    final glassBase = dark
        ? Color.lerp(c.surface, c.surfaceAlt, 0.4)!
        : c.surface;
    final glass = a(glassBase, 0.62);
    final glassHi = a(glassBase, 0.78);
    final lights = lightsOf(c, dark: dark);
    final secondary = c.textSecondary;
    final tertiary = c.textTertiary;
    // The status inks stand apart from each other and from the quiet ink, so
    // a tag, a note or an amount says which it is by its colour.
    final [
      coldInk,
      moneyInWords,
      warnInk,
      overWords,
    ] = FrostedThemeData._spreadTones(secondary, [
      cold,
      c.success,
      warm,
      c.danger,
    ]);
    final sheetBottom = Color.lerp(c.surface, c.background, 0.3)!;
    // The card's pearl: the accent's palest tint in light mode; in dark mode a
    // smoked pearl, the well deepened toward the accent, so the page's own pale
    // words read on it as they do on the glass.
    final pearlFrom = dark
        ? a(Color.lerp(c.surfaceAlt, c.accent, 0.18)!, 0.92)
        : Color.lerp(c.accentSubtle, white, 0.5)!;
    final pearlTo = dark
        ? a(Color.lerp(c.surface, c.accent, 0.1)!, 0.88)
        : Color.lerp(c.accentSubtle, white, 0.7)!;
    final pearlBlush = dark
        ? a(glow(c.danger, 0.6), 0.28)
        : a(Color.lerp(c.danger, white, 0.6)!, 0.55);
    final sheens = dark
        ? FrostedSheens.dark.on(
            background: c.background,
            glass: glassBase,
            bead: c.surfaceAlt,
            text: c.textPrimary,
          )
        : FrostedSheens.light;
    // Dark mode's toast: a raised dark glass, so the act stays the one light
    // face on the page.
    final toastTop = dark
        ? Color.lerp(c.surfaceAlt, white, 0.03)!
        : Color.lerp(c.surfaceInverse, white, 0.08)!;
    final toastBottom = dark
        ? Color.lerp(c.surface, c.surfaceAlt, 0.5)!
        : c.surfaceInverse;
    final onToast = dark ? c.textPrimary : c.textInverse;
    final display = tokens.display;
    return FrostedThemeData._raw(
      id: id,
      brightness: brightness,
      background: c.background,
      surface: c.surface,
      surfaceAlt: c.surfaceAlt,
      surfaceInverse: c.surfaceInverse,
      // In light mode no line on glass is darker than Opal's own (the ink at
      // Opal's strengths): a palette's opaque greys would stand as dark edges
      // on light glass, so each takes the lighter of the two. In dark mode its
      // own lines, which are light.
      borderStrong: dark ? c.borderStrong : thin(c.borderStrong, _dayStrong),
      textPrimary: c.textPrimary,
      textSecondary: secondary,
      textTertiary: tertiary,
      textInverse: c.textInverse,
      accent: act,
      onAccent: onAct,
      accentSubtle: c.accentSubtle,
      success: c.success,
      onSuccess: c.onSuccess,
      successSubtle: c.successSubtle,
      // The warning's ink eased to read on its own tint, as over's is.
      warning: warnInk,
      warningSubtle: warnTint,
      danger: c.danger,
      onDanger: c.onDanger,
      dangerSubtle: c.dangerSubtle,
      overlay: c.overlay,
      accentText: accentText,
      hairline: dark ? a(c.border, 0.6) : thin(a(c.border, 0.6), _dayLine),
      wash: a(c.textPrimary, 0.045),
      glass: glass,
      glassHi: glassHi,
      // In light mode a pane's edge is the lit hairline, never a dark line.
      glassEdge: dark ? c.border : _Source.litEdge,
      glassRim: a(white, dark ? 0.18 : 0.9),
      well: a(glassBase, 0.82),
      wellEdge: dark ? c.border : _Source.litEdge,
      plane: c.surface,
      actTop: actTop,
      actBottom: act,
      actSheen: a(white, 0.14),
      onAct: onAct,
      ringInner: c.surface,
      ringOuter: a(act, 0.7),
      moneyIn: moneyInWords,
      moneyInTint: moneyInTint,
      // On its chip's tint, and bare on the page under its washes (a
      // field's error).
      over: overWords,
      overTint: overTint,
      cold: coldInk,
      coldTint: coldTint,
      coldEdge: a(cold, 0.34),
      hues: FrostedHues(
        periwinkle: categories[0],
        orchid: categories[1],
        coral: categories[2],
        apricot: categories[3],
        lemon: categories[4],
        mint: categories[5],
        teal: categories[6],
        sky: categories[7],
        cyan: objects[0],
        seafoam: objects[1],
        sunset: objects[2],
        lagoon: objects[3],
        azure: objects[4],
        lime: objects[5],
        emerald: moneyIn,
        slate: move,
        turquoise: objects[3],
        lavender: objects[0],
        iris: signature,
        silver: move,
      ),
      lights: lights,
      rimStops: pale,
      pearlFrom: pearlFrom,
      pearlTo: pearlTo,
      pearlBlush: pearlBlush,
      pearlRim: dark ? _Night.pearlRim : _Source.pearlRim,
      pearlGlow: dark
          ? [glow(c.accent, 0.45), glow(c.danger, 0.4), glow(c.warning, 0.4)]
          : [
              Color.lerp(c.accent, white, 0.6)!,
              Color.lerp(c.danger, white, 0.65)!,
              Color.lerp(c.warning, white, 0.65)!,
            ],
      pearlInk: c.textPrimary,
      pearlInkQuiet: secondary,
      utilFrom: categories[0].a,
      utilTo: categories[1].b,
      utilTrack: a(c.textPrimary, dark ? 0.12 : 0.08),
      avatarStops: dark
          ? [
              Color.lerp(c.surfaceAlt, glow(c.accent, 0.6), 0.3)!,
              Color.lerp(c.surfaceAlt, glow(c.danger, 0.53), 0.3)!,
              Color.lerp(c.surfaceAlt, glow(c.warning, 0.55), 0.3)!,
            ]
          : [
              Color.lerp(c.accent, white, 0.82)!,
              Color.lerp(c.danger, white, 0.82)!,
              Color.lerp(c.warning, white, 0.82)!,
            ],
      sheens: sheens,
      charts: FrostedChartColors(
        line: [c.accent, Color.lerp(c.accent, c.danger, 0.5)!, c.danger],
        grid: a(c.border, 0.5),
        areaFrom: a(c.accent, dark ? 0.2 : 0.16),
        areaTo: a(c.accent, 0),
        label: accentText,
        pace: a(c.textPrimary, 0.4),
        endDot: c.danger,
        endRing: c.surface,
      ),
      topFrost: a(c.background, 0.5),
      barFill: a(c.surface, dark ? 0.86 : 0.74),
      barFade: c.background,
      sideFill: a(c.surface, 0.5),
      sideEdge: dark ? c.border : _Source.litEdge,
      navCurrent: dark ? a(c.textPrimary, 0.12) : a(c.surface, 0.8),
      sheetTop: c.surface,
      sheetBottom: sheetBottom,
      sheetEdge: dark ? c.border : thin(c.border, _daySheetEdge),
      grabber: dark ? c.borderStrong : thin(c.borderStrong, _dayStrong),
      menuFill: c.surface,
      menuEdge: dark ? c.border : thin(c.border, _dayMenuEdge),
      toastTop: toastTop,
      toastBottom: toastBottom,
      onToast: onToast,
      toastSheen: a(white, dark ? 0.14 : 0.1),
      toastMarkFill: a(c.success, 0.2),
      toastMarkInk: Color.lerp(c.success, onToast, 0.3)!,
      toastAction: a(onToast, dark ? 0.1 : 0.12),
      unreadDot: c.danger,
      trackFill: dark ? a(white, 0.08) : a(c.surface, 0.92),
      trackEdge: dark
          ? a(c.border, 0.5)
          : thin(a(c.border, 0.5), _dayTrackEdge),
      meterTrack: dark ? a(white, 0.12) : a(c.surface, 0.7),
      paceTick: a(c.textPrimary, dark ? 0.8 : 0.78),
      paceRing: dark ? a(c.background, 0.9) : a(c.surface, 0.92),
      toggleTrack: a(c.textPrimary, dark ? 0.18 : 0.13),
      knob: dark ? Color.lerp(c.surfaceAlt, white, 0.06)! : c.surface,
      lift: md,
      barShadow: md,
      sheetShadow: lg,
      dialogShadow: lg,
      menuShadow: lg,
      toastShadow: lg,
      actShadow: [
        _css(8, 18, -12, a(dark ? black : c.accent, dark ? 0.5 : 0.7)),
      ],
      raisedShadow: [_css(2, 6, -2, a(shade, dark ? 0.4 : 0.18))],
      pearlShadow: [_css(18, 36, -22, a(shade, dark ? 0.6 : 0.4))],
      ticketShadow: [_css(6, 16, -12, a(shade, dark ? 0.5 : 0.45))],
      // In light mode a knob stands off its track on a broad faint shade, no
      // line round it: its foot never reads as a dark edge on the glass.
      knobShadow: dark
          ? [
              _css(1, 3, 0, a(black, 0.22)),
              BoxShadow(color: a(black, 0.06), spreadRadius: 0.5),
            ]
          : [_css(2, 6, -1, a(c.textPrimary, _dayKnob))],
      giant: type(
        display,
        c.textPrimary,
        size: 96,
        line: 83,
        trackingEm: -0.035,
        display: true,
      ),
      display: type(
        display,
        c.textPrimary,
        size: 64,
        line: 55,
        trackingEm: -0.035,
        display: true,
      ),
      figure: type(
        display,
        c.textPrimary,
        size: 40,
        line: 34,
        trackingEm: -0.03,
        display: true,
      ),
      figureSmall: type(
        display,
        c.textPrimary,
        size: 28,
        line: 24,
        trackingEm: -0.025,
        display: true,
      ),
      stat: type(
        display,
        c.textPrimary,
        size: 20,
        line: 22,
        trackingEm: -0.02,
        display: true,
        tabular: true,
      ),
      hero: type(tokens.hero, c.textPrimary, size: 28, line: 31, display: true),
      h1: type(tokens.h1, c.textPrimary, size: 20, line: 22, display: true),
      h2: type(tokens.h2, c.textPrimary, size: 16, line: 20, display: true),
      h3: type(tokens.h3, c.textPrimary, size: 14, line: 14, display: true),
      bodyLarge: type(tokens.bodyLarge, c.textPrimary, size: 16, line: 22),
      body: type(tokens.body, c.textPrimary, size: 16, line: 20, weight: 500),
      bodySmall: type(tokens.bodySmall, secondary, size: 14, line: 19),
      amount: type(
        tokens.body,
        c.textPrimary,
        size: 16,
        line: 20,
        weight: 500,
        trackingEm: -0.005,
        display: true,
        tabular: true,
      ),
      amountSmall: type(
        tokens.body,
        c.textPrimary,
        size: 14,
        line: 16,
        weight: 500,
        trackingEm: -0.005,
        display: true,
        tabular: true,
      ),
      caption: type(tokens.caption, tertiary, size: 12, line: 16, weight: 500),
      note: type(tokens.caption, tertiary, size: 12, line: 17, weight: 400),
      label: type(tokens.label, c.textPrimary, size: 14, line: 14, weight: 600),
      labelSmall: type(
        tokens.label,
        secondary,
        size: 12,
        line: 12,
        weight: 500,
      ),
      link: type(tokens.label, secondary, size: 14, line: 14, weight: 500),
      tab: type(tokens.caption, tertiary, size: 12, line: 12, weight: 500),
      eyebrow: type(
        tokens.caption,
        tertiary,
        size: 12,
        line: 16,
        weight: 500,
        trackingEm: 0.04,
      ),
      mono: type(
        tokens.mono,
        c.textPrimary,
        size: 14,
        line: 14,
        weight: 500,
        trackingEm: 0.04,
        display: true,
        tabular: true,
      ),
      monoSmall: type(
        tokens.mono,
        secondary,
        size: 12,
        line: 12,
        weight: 500,
        trackingEm: 0.04,
        display: true,
        tabular: true,
      ),
      monogram: type(
        tokens.h3,
        c.textPrimary,
        size: 14,
        line: 14,
        weight: 600,
        trackingEm: -0.01,
        display: true,
      ),
      wordmark: type(
        tokens.h2,
        c.textPrimary,
        size: 24,
        line: 24,
        weight: 600,
        trackingEm: -0.04,
        display: true,
      ),
    );
  }

  /// [FrostedThemeData.opal] in this [brightness], with the values you give.
  ///
  /// ```dart
  /// FrostedTheme(data: FrostedThemeData(density: FrostedDensity.compact), child: app)
  /// ```
  factory FrostedThemeData({
    Brightness brightness = Brightness.light,
    String? id,
    FrostedColorScheme? colorScheme,
    FrostedTextTheme? textTheme,
    FrostedShadows? shadows,
    FrostedGlassColors? glass,
    FrostedPearlColors? pearl,
    FrostedToastColors? toast,
    FrostedHues? hues,
    FrostedLights? lights,
    FrostedChartColors? charts,
    FrostedSheens? sheens,
    FrostedDensity? density,
    FrostedDevice? device,
    RawTypeface? typeface,
    RawTypeface? displayTypeface,
    FrostedComponentThemes? components,
    FrostedBackdrop? backdrop,
    bool? opaqueMaterials,
    List<String>? fontFamilyFallback,
    RawShapeScheme? shapeScheme,
    RawGlyphs? glyphs,
    FrostedMotion? motion,
    RawTapTargets? tapTargets,
    Iterable<RawThemeExtension<dynamic>>? extensions,
    FrostedMaterials? materials,
    FrostedGlassThickness? thickness,
    FrostedGrain? grain,
    FrostedRim? rim,
    FrostedControlHeights? controlHeights,
  }) => _preset('opal', brightness).copyWith(
    id: id,
    colorScheme: colorScheme,
    textTheme: textTheme,
    shadows: shadows,
    glass: glass,
    pearl: pearl,
    toast: toast,
    hues: hues,
    lights: lights,
    charts: charts,
    sheens: sheens,
    density: density,
    device: device,
    typeface: typeface,
    displayTypeface: displayTypeface,
    components: components,
    backdrop: backdrop,
    opaqueMaterials: opaqueMaterials,
    fontFamilyFallback: fontFamilyFallback,
    shapeScheme: shapeScheme,
    glyphs: glyphs,
    motion: motion,
    tapTargets: tapTargets,
    extensions: extensions,
    materials: materials,
    thickness: thickness,
    grain: grain,
    rim: rim,
    controlHeights: controlHeights,
  );

  /// The default theme: a pale page with three soft patches of colour behind
  /// it, surfaces of glass, and dark buttons.
  factory FrostedThemeData.opal([Brightness brightness = Brightness.light]) =>
      _preset('opal', brightness);

  /// A theme from one colour, as Material's `ColorScheme.fromSeed`.
  ///
  /// [accent] is the colour of the buttons and of controls that are on. The
  /// hues, the patches of colour and the charts are made from it. [success],
  /// [danger] and [warning] have defaults. The colours are used as you give
  /// them, and the label of a button is white or dark, whichever is easier to
  /// read.
  ///
  /// The text styles are those of [FrostedThemeData.opal].
  ///
  /// ```dart
  /// final theme = FrostedThemeData.from(accent: const Color(0xFF0A7CFF));
  /// ```
  factory FrostedThemeData.from({
    required Color accent,
    Brightness brightness = Brightness.light,
    Color? success,
    Color? danger,
    Color? warning,
    String id = 'custom',
    List<String> fontFamilyFallback = const [],
  }) {
    const base = frostedPlatinumTokens;
    const white = Color(0xFFFFFFFF);
    // The words on a fill: white or light mode's ink, whichever reads better.
    final darkInk = base.light.textPrimary.withValues(alpha: 1);
    Color on(Color fill) =>
        contrast(white, fill) >= contrast(darkInk, fill) ? white : darkInk;
    // The act's fill and words, as Material pairs a primary and its
    // on-primary: the accent as given.
    RawAccentFill seed(bool dark) =>
        RawAccentFill(fill: accent, foreground: on(accent));
    FrostedTokenColors dress(FrostedTokenColors c, bool dark) {
      Color subtle(Color ink) =>
          Color.alphaBlend(ink.withValues(alpha: dark ? .2 : .1), c.surface);
      // The named colours as given: the accent the light and the spectrum
      // turn from, the act's fill and its words the pair `seed` gives.
      final good = success;
      final bad = danger;
      final careful = warning;
      return c.copyWith(
        accent: accent,
        onAccent: seed(dark).foreground,
        accentSubtle: subtle(accent),
        accentText: accent,
        success: good,
        onSuccess: good == null ? null : on(good),
        successSubtle: good == null ? null : subtle(good),
        danger: bad,
        onDanger: bad == null ? null : on(bad),
        dangerSubtle: bad == null ? null : subtle(bad),
        warning: careful,
        warningSubtle: careful == null ? null : subtle(careful),
      );
    }

    final dressed = FrostedThemeData._fromTokens(
      id,
      FrostedTokens(
        light: dress(base.light, false),
        dark: dress(base.dark, true),
        giant: base.giant,
        hero: base.hero,
        display: base.display,
        h1: base.h1,
        h2: base.h2,
        h3: base.h3,
        bodyLarge: base.bodyLarge,
        body: base.body,
        bodySmall: base.bodySmall,
        caption: base.caption,
        label: base.label,
        mono: base.mono,
        shape: base.shape,
      ),
      brightness,
      seeded: seed(brightness == Brightness.dark),
    );
    // Colour only: Opal's type (the look's own scale and tracking; the base
    // set's tracking widened every label), in the dressed inks.
    return dressed.copyWith(
      textTheme: _preset(
        'opal',
        brightness,
      ).textTheme._inkedAs(dressed.textTheme),
      fontFamilyFallback: fontFamilyFallback,
    );
  }

  /// This theme in dark mode: itself when it is dark, or else the dark mode of
  /// its own theme, or of Opal for one from [FrostedThemeData.from]. A
  /// full-screen picture or video uses it when [FrostedTheme] has no dark
  /// theme.
  FrostedThemeData get darkTwin {
    if (isDark) return this;
    return _twins[this] ??= _preset(id, Brightness.dark).copyWith(
      density: _density,
      device: device,
      typeface: typeface,
      displayTypeface: displayTypeface,
      components: components,
      backdrop: backdrop,
      opaqueMaterials: opaqueMaterials,
      merges: merges,
      fontFamilyFallback: fontFamilyFallback,
      shapeScheme: shapeScheme,
      glyphs: glyphs,
      motion: motion,
      tapTargets: tapTargets,
      extensions: extensions.values,
      thickness: thickness,
      grain: grain,
      rim: rim,
    );
  }

  static final Expando<FrostedThemeData> _twins = Expando<FrostedThemeData>(
    'frosted dark',
  );

  /// This theme in light mode: itself when it is light, or else the light mode
  /// of its own theme, or of Opal for one from [FrostedThemeData.from]. Text on
  /// a light backdrop uses it in dark mode ([FrostedPageForeground]) when
  /// [FrostedTheme] has no light theme.
  FrostedThemeData get lightTwin {
    if (!isDark) return this;
    return _lightTwins[this] ??= _preset(id, Brightness.light).copyWith(
      density: _density,
      device: device,
      typeface: typeface,
      displayTypeface: displayTypeface,
      components: components,
      backdrop: backdrop,
      opaqueMaterials: opaqueMaterials,
      merges: merges,
      fontFamilyFallback: fontFamilyFallback,
      shapeScheme: shapeScheme,
      glyphs: glyphs,
      motion: motion,
      tapTargets: tapTargets,
      extensions: extensions.values,
      thickness: thickness,
      grain: grain,
      rim: rim,
    );
  }

  static final Expando<FrostedThemeData> _lightTwins =
      Expando<FrostedThemeData>('frosted light');

  /// This theme with the text colours of [other], for text directly on a
  /// backdrop of the other brightness.
  FrostedThemeData _pagedAs(FrostedThemeData other) {
    final hit = _paged[this];
    if (hit != null && identical(hit.$1, other)) return hit.$2;
    final o = other.colorScheme;
    final paged = copyWith(
      colorScheme: colorScheme.copyWith(
        textPrimary: o.textPrimary,
        textSecondary: o.textSecondary,
        textTertiary: o.textTertiary,
        accentText: o.accentText,
        moneyIn: o.moneyIn,
        over: o.over,
        cold: o.cold,
        warning: o.warning,
        moneyInTint: o.moneyInTint,
        overTint: o.overTint,
        warningSubtle: o.warningSubtle,
        coldTint: o.coldTint,
      ),
      textTheme: textTheme._inkedAs(other.textTheme),
      hues: other.hues,
    );
    _paged[this] = (other, paged);
    return paged;
  }

  static final Expando<(FrostedThemeData, FrostedThemeData)> _paged =
      Expando<(FrostedThemeData, FrostedThemeData)>('frosted page ink');

  // The theme [id] names in [brightness], one instance for each; opal's for
  // an id it doesn't know.
  static FrostedThemeData _preset(String id, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (id) {
      _ => dark ? _frostedDark : _frostedLight,
    };
  }

  static final FrostedThemeData _frostedLight = _opal(Brightness.light);
  static final FrostedThemeData _frostedDark = _opal(Brightness.dark);

  /// The font of titles and numbers: Bricolage Grotesque, which comes with the
  /// package.
  static const String displayFontFamily = frostedFontPackage == null
      ? 'BricolageGrotesque'
      : 'packages/$frostedFontPackage/BricolageGrotesque';

  /// The font of all other text: DM Sans, which comes with the package.
  static const String textFontFamily = frostedFontPackage == null
      ? 'DMSans'
      : 'packages/$frostedFontPackage/DMSans';

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// A text style in one of the two fonts, with the font's own axes for weight
  /// and optical size. Chrome sets the optical size by itself, and Flutter
  /// doesn't.
  static TextStyle _type({
    required String face,
    required double size,
    required double line,
    required int weight,
    required Color color,
    double trackingEm = 0,
    bool tabular = false,
  }) {
    final display = face == FrostedThemeData.displayFontFamily;
    final opsz = display ? size.clamp(12.0, 96.0) : size.clamp(9.0, 40.0);
    return TextStyle(
      fontFamily: face,
      // A glyph the display face lacks comes from the text face, then the
      // platform's own fonts (Noto on the web): Arabic, Hebrew, Chinese,
      // Japanese, Devanagari and Thai never show as boxes.
      fontFamilyFallback: rawWithKeySigns(
        display ? const [textFontFamily] : null,
      ),
      fontSize: size,
      fontWeight: FontWeight(weight),
      fontVariations: [
        FontVariation.weight(weight.toDouble()),
        FontVariation.opticalSize(opsz),
      ],
      height: line / size,
      letterSpacing: trackingEm * size,
      fontFeatures: tabular ? _tabular : null,
      leadingDistribution: TextLeadingDistribution.even,
      color: color,
    );
  }

  // --- opal --------------------------------------------------------------------

  /// Opal: the values of `_Source` in light mode and those of `_Night` in dark
  /// mode.

  static FrostedThemeData _opal(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final ink = dark ? _Night.ink : _Source.ink;
    final lights = dark
        ? const FrostedLights(
            lilac: _Night.lightLilac,
            rose: _Night.lightRose,
            peach: _Night.lightPeach,
            strength: _Night.lightStrength,
          )
        : const FrostedLights(
            lilac: _Source.lightLilac,
            rose: _Source.lightRose,
            peach: _Source.lightPeach,
            strength: 1,
          );
    final ink2 = dark ? _Night.ink2 : _Source.ink2;
    final ink3 = dark ? _Night.ink3 : _Source.ink3;
    final cold = dark ? _Night.cold : _Source.cold;
    final moneyIn = dark ? _Night.moneyIn : _Source.moneyIn;
    final warn = dark ? _Night.warn : _Source.warn;
    final over = dark ? _Night.over : _Source.over;
    // White words or light mode's ink on a tone's fill, whichever reads
    // better.
    Color on(Color fill) =>
        contrast(_Source.white, fill) >= contrast(_Source.ink, fill)
        ? _Source.white
        : _Source.ink;
    final white = dark ? _Night.plane : _Source.white;
    TextStyle type({
      required double size,
      required double line,
      required int weight,
      double trackingEm = 0,
      Color? color,
      bool display = false,
      bool tabular = false,
    }) => _type(
      face: display ? displayFontFamily : textFontFamily,
      size: size,
      line: line,
      weight: weight,
      trackingEm: trackingEm,
      color: color ?? ink,
      tabular: tabular,
    );
    Color a(Color c, double alpha) => c.withValues(alpha: alpha);
    return FrostedThemeData._raw(
      id: 'opal',
      brightness: brightness,
      background: dark ? _Night.canvas : _Source.canvas,
      surface: dark ? _Night.surface : _Source.surface,
      surfaceAlt: dark ? _Night.surfaceAlt : _Source.surfaceAlt,
      surfaceInverse: dark ? _Night.actBottom : _Source.inkBottom,
      borderStrong: dark ? _Night.borderStrong : _Source.borderStrong,
      textPrimary: ink,
      textSecondary: ink2,
      textTertiary: ink3,
      textInverse: dark ? _Source.ink : _Source.white,
      accent: ink,
      onAccent: dark ? _Source.ink : _Source.white,
      accentSubtle: dark ? _Night.wash : _Source.wash,
      success: moneyIn,
      onSuccess: on(moneyIn),
      successSubtle: dark ? _Night.moneyInTint : _Source.moneyInTint,
      warning: warn,
      warningSubtle: dark ? _Night.warnTint : _Source.warnTint,
      danger: over,
      onDanger: on(over),
      dangerSubtle: dark ? _Night.overTint : _Source.overTint,
      overlay: dark ? _Night.scrim : _Source.scrim,
      accentText: ink,
      hairline: dark ? _Night.line : _Source.line,
      wash: dark ? _Night.wash : _Source.wash,
      glass: dark ? _Night.glass : _Source.glass,
      glassHi: dark ? _Night.glassHi : _Source.glassHi,
      // In light mode a pane's edge is the lit hairline, never a dark line.
      glassEdge: dark ? _Night.edge : _Source.litEdge,
      glassRim: dark ? _Night.rim : _Source.rim,
      well: dark ? _Night.well : _Source.well,
      wellEdge: dark ? _Night.wellEdge : _Source.litEdge,
      plane: white,
      actTop: dark ? _Night.actTop : _Source.inkTop,
      actBottom: dark ? _Night.actBottom : _Source.inkBottom,
      actSheen: dark ? _Night.actSheen : _Source.inkSheen,
      onAct: dark ? _Source.ink : _Source.white,
      ringInner: white,
      ringOuter: dark ? _Night.ringOuter : _Source.ringOuter,
      moneyIn: moneyIn,
      moneyInTint: dark ? _Night.moneyInTint : _Source.moneyInTint,
      over: over,
      overTint: dark ? _Night.overTint : _Source.overTint,
      cold: cold,
      coldTint: dark ? _Night.coldTint : _Source.coldTint,
      coldEdge: dark ? _Night.coldEdge : _Source.coldEdge,
      hues: _settledHues(
        dark ? _Night.hues : _Source.hues,
        dark ? _Night.hueInks : _Source.hueInks,
      ),
      lights: lights,
      rimStops: _Source.rimStops,
      pearlFrom: dark ? _Night.pearlFrom : _Source.pearlFrom,
      pearlTo: dark ? _Night.pearlTo : _Source.pearlTo,
      pearlBlush: dark ? _Night.pearlBlush : _Source.pearlBlush,
      pearlRim: dark ? _Night.pearlRim : _Source.pearlRim,
      pearlGlow: dark ? _Night.pearlGlow : _Source.pearlGlow,
      pearlInk: ink,
      pearlInkQuiet: dark ? _Night.pearlInkQuiet : _Source.pearlInkQuiet,
      utilFrom: _Source.utilFrom,
      utilTo: _Source.utilTo,
      utilTrack: dark ? _Night.utilTrack : _Source.utilTrack,
      avatarStops: dark ? _Night.avatarStops : _Source.avatarStops,
      charts: dark ? _Night.charts : _Source.charts,
      sheens: dark ? FrostedSheens.dark : FrostedSheens.light,
      topFrost: dark ? _Night.topFrost : _Source.topFrost,
      barFill: dark ? _Night.barFill : _Source.barFill,
      barFade: dark ? _Night.canvas : _Source.canvas,
      sideFill: dark ? _Night.sideFill : _Source.sideFill,
      sideEdge: dark ? _Night.line : _Source.litEdge,
      navCurrent: dark ? _Night.navCurrent : _Source.navCurrent,
      sheetTop: dark ? _Night.sheetTop : _Source.sheetTop,
      sheetBottom: dark ? _Night.sheetBottom : _Source.sheetBottom,
      sheetEdge: dark ? _Night.sheetEdge : _Source.sheetEdge,
      grabber: dark ? _Night.grabber : _Source.grabber,
      menuFill: dark ? _Night.menuFill : _Source.menuFill,
      menuEdge: dark ? _Night.menuEdge : _Source.menuEdge,
      toastTop: dark ? _Night.toastTop : _Source.toastTop,
      toastBottom: dark ? _Night.toastBottom : _Source.toastBottom,
      onToast: dark ? _Night.ink : _Source.white,
      toastSheen: dark ? _Night.toastSheen : _Source.toastSheen,
      toastMarkFill: dark ? _Night.moneyInTint : _Source.toastMarkFill,
      toastMarkInk: dark ? _Night.toastMarkInk : _Source.toastMarkInk,
      toastAction: dark ? _Night.toastAction : _Source.toastAction,
      unreadDot: _Source.unreadDot,
      trackFill: dark ? _Night.trackFill : _Source.trackFill,
      trackEdge: dark ? _Night.trackEdge : _Source.trackEdge,
      meterTrack: dark ? _Night.meterTrack : _Source.meterTrack,
      paceTick: dark ? _Night.paceTick : _Source.paceTick,
      paceRing: dark ? _Night.paceRing : _Source.paceRing,
      toggleTrack: dark ? _Night.toggleTrack : _Source.toggleTrack,
      knob: white,
      controlEdge: dark ? _Night.controlEdge : _Source.controlEdge,
      onChosen: dark ? _Night.onChosen : null,
      onUnreadDot: _Source.ink,
      lift: [_css(10, 28, -20, dark ? _Night.liftShade : _Source.liftShade)],
      barShadow: [_css(14, 32, -18, dark ? _Night.barShade : _Source.barShade)],
      sheetShadow: [
        _css(-18, 48, -24, dark ? _Night.sheetShade : _Source.sheetShade),
      ],
      dialogShadow: [
        _css(18, 48, -24, dark ? _Night.sheetShade : _Source.sheetShade),
      ],
      menuShadow: [
        _css(22, 44, -18, dark ? _Night.barShade : _Source.barShade),
      ],
      toastShadow: [
        _css(18, 40, -18, dark ? _Night.toastShade : _Source.toastShade),
      ],
      actShadow: [_css(8, 18, -12, dark ? _Night.actShade : _Source.actShade)],
      raisedShadow: [
        _css(2, 6, -2, dark ? _Night.raisedShade : _Source.raisedShade),
      ],
      pearlShadow: [
        _css(18, 36, -22, dark ? _Night.pearlShade : _Source.pearlShade),
      ],
      ticketShadow: [
        _css(6, 16, -12, dark ? _Night.ticketShade : _Source.ticketShade),
      ],
      knobShadow: dark
          ? [
              _css(1, 3, 0, a(_Night.knobShade, 0.22)),
              BoxShadow(color: a(_Night.knobShade, 0.06), spreadRadius: 0.5),
            ]
          : [_css(2, 6, -1, a(_Source.inkDeep, _dayKnob))],
      giant: type(
        size: 96,
        line: 83,
        weight: 500,
        trackingEm: -0.035,
        display: true,
      ),
      display: type(
        size: 64,
        line: 55,
        weight: 500,
        trackingEm: -0.035,
        display: true,
      ),
      figure: type(
        size: 40,
        line: 34,
        weight: 500,
        trackingEm: -0.03,
        display: true,
      ),
      figureSmall: type(
        size: 28,
        line: 24,
        weight: 500,
        trackingEm: -0.025,
        display: true,
      ),
      stat: type(
        size: 20,
        line: 22,
        weight: 500,
        trackingEm: -0.02,
        display: true,
        tabular: true,
      ),
      hero: type(
        size: 28,
        line: 31,
        weight: 500,
        trackingEm: -0.03,
        display: true,
      ),
      h1: type(
        size: 20,
        line: 22,
        weight: 600,
        trackingEm: -0.02,
        display: true,
      ),
      h2: type(
        size: 16,
        line: 20,
        weight: 600,
        trackingEm: -0.01,
        display: true,
      ),
      h3: type(
        size: 14,
        line: 14,
        weight: 600,
        trackingEm: -0.01,
        display: true,
      ),
      bodyLarge: type(size: 16, line: 22, weight: 400),
      body: type(size: 16, line: 20, weight: 500),
      bodySmall: type(size: 14, line: 19, weight: 400, color: ink2),
      amount: type(
        size: 16,
        line: 20,
        weight: 500,
        trackingEm: -0.005,
        display: true,
        tabular: true,
      ),
      amountSmall: type(
        size: 14,
        line: 16,
        weight: 500,
        trackingEm: -0.005,
        display: true,
        tabular: true,
      ),
      caption: type(size: 12, line: 16, weight: 500, color: ink3),
      note: type(size: 12, line: 17, weight: 400, color: ink3),
      label: type(size: 14, line: 14, weight: 600),
      labelSmall: type(size: 12, line: 12, weight: 500, color: ink2),
      link: type(size: 14, line: 14, weight: 500, color: ink2),
      tab: type(size: 12, line: 12, weight: 500, color: ink3),
      eyebrow: type(
        size: 12,
        line: 16,
        weight: 500,
        trackingEm: 0.04,
        color: ink3,
      ),
      mono: type(
        size: 14,
        line: 14,
        weight: 500,
        trackingEm: 0.04,
        display: true,
        tabular: true,
      ),
      monoSmall: type(
        size: 12,
        line: 12,
        weight: 500,
        trackingEm: 0.04,
        color: ink2,
        display: true,
        tabular: true,
      ),
      monogram: type(
        size: 14,
        line: 14,
        weight: 600,
        trackingEm: -0.01,
        display: true,
      ),
      wordmark: type(
        size: 24,
        line: 24,
        weight: 600,
        trackingEm: -0.04,
        display: true,
      ),
    );
  }

  /// The name of the theme: `opal`, or the one given to
  /// [FrostedThemeData.from].
  final String id;

  /// Whether this is the light or the dark theme.
  final Brightness brightness;

  /// The colours: the page, text, buttons, success and error, money and
  /// controls.
  final FrostedColorScheme colorScheme;

  /// The text styles: those of Material's `TextTheme`, and more for numbers,
  /// amounts, links, tabs and the name of the app.
  final FrostedTextTheme textTheme;

  /// The shadows.
  final FrostedShadows shadows;

  /// The colours of the glass: cards, text fields, bars, the sidebar, sheets
  /// and menus.
  final FrostedGlassColors glass;

  /// The colours of a pale credit card and of an avatar.
  final FrostedPearlColors pearl;

  /// The colours of a toast.
  final FrostedToastColors toast;

  /// The hues for categories, charts and things to tell apart.
  final FrostedHues hues;

  /// The three soft patches of colour behind the content.
  final FrostedLights lights;

  /// The colours of the charts.
  final FrostedChartColors charts;

  /// The small lights and lines on charts, meters and bank cards.
  final FrostedSheens sheens;

  // Type scale: complete styles with family, size, weight, height and colour
  // baked in. The display face is Bricolage Grotesque, the text face DM Sans.

  // The knobs: each the look's own unless the app sets it, as Material's
  // ThemeData carries its shape, density and component themes.

  /// The heights of controls, 32, 44 and 48 at [FrostedDensity.standard]. Read
  /// them with `controlHeights.atDensity(density)`, because [density] changes
  /// all three.
  final FrostedControlHeights controlHeights;

  /// How close the controls are. Tap targets for a finger keep their size. By
  /// default it is compact on macOS, Windows and Linux, and standard elsewhere
  /// ([FrostedDensity.adaptivePlatformDensity]).
  FrostedDensity get density =>
      _density ?? device?.density ?? FrostedDensity.adaptivePlatformDensity;

  final FrostedDensity? _density;

  /// The device that the components are made for: [FrostedDevice.desktop] or
  /// [FrostedDevice.mobile]. When null, it is the one that the app runs on.
  final FrostedDevice? device;

  /// The font of all text but titles and numbers, with the height of its
  /// capitals, by which labels are centred. Change it with [copyWith], which
  /// changes [textTheme] too.
  ///
  /// ```dart
  /// FrostedThemeData.opal().copyWith(typeface: const RawTypeface(family: 'Inter', capHeight: 0.728))
  /// ```
  final RawTypeface typeface;

  /// The font of titles and numbers, with the height of its capitals. Change it
  /// with [copyWith], which changes [textTheme] too.
  ///
  /// ```dart
  /// FrostedThemeData.opal().copyWith(displayTypeface: const RawTypeface(family: 'Fraunces', capHeight: 0.7))
  /// ```
  final RawTypeface displayTypeface;

  /// DM Sans, the default of [typeface].
  static const RawTypeface defaultTypeface = RawTypeface(
    family: 'DMSans',
    package: frostedFontPackage,
    capHeight: frostedSansCap,
  );

  /// Bricolage Grotesque, the default of [displayTypeface].
  static const RawTypeface defaultDisplayTypeface = RawTypeface(
    family: 'BricolageGrotesque',
    package: frostedFontPackage,
    capHeight: frostedDisplayCap,
  );

  /// The icons that the components draw themselves, such as an arrow, a cross
  /// or a check mark. The default is [FrostedGlyphs.roles]; replace single ones
  /// with its `merge`.
  ///
  /// ```dart
  /// FrostedThemeData.opal().copyWith(glyphs: FrostedGlyphs.roles.merge(const RawGlyphs.icons({RawGlyph.close: IconData(0xe5cd, fontFamily: 'MaterialIcons')})))
  /// ```
  final RawGlyphs glyphs;

  /// The durations of animations: [FrostedMotion.look] by default, or
  /// [FrostedMotion.still] for none. Read them with [FrostedMotion.of], which
  /// follows Reduce Motion.
  final FrostedMotion motion;

  /// The smallest tap targets, for a finger and for a mouse. A
  /// `RawTapTargetScope` of your app comes before them. By default they are 40
  /// for both, and at a compact [density] as small as the control for a mouse
  /// ([tapTargetsAtDensity]).
  final RawTapTargets tapTargets;

  /// The default tap targets: 40 for a finger and for a mouse.
  static const RawTapTargets defaultTapTargets = RawTapTargets(
    pointer: Size.square(40),
  );

  /// The tap targets that are used. They are [tapTargets], but with
  /// [defaultTapTargets] and a compact [density] a mouse has 24 instead of 40,
  /// so that a button and a field next to each other have the same height. A
  /// finger always has 40.
  ///
  /// ```dart
  /// FrostedThemeData(density: FrostedDensity.compact).tapTargetsAtDensity.pointer // Size(24, 24)
  /// ```
  RawTapTargets get tapTargetsAtDensity =>
      tapTargets == defaultTapTargets &&
          density.vertical <= FrostedDensity.compact.vertical
      ? tapTargets.copyWith(pointer: RawTapTargets.fallback.pointer)
      : tapTargets;

  /// Your app's own values in the theme, one of each type. Read them with
  /// [extension].
  final RawThemeExtensions extensions;

  /// The one of [extensions] with the type [T], or null:
  /// `FrostedTheme.of(context).extension<BrandColors>()`.
  T? extension<T>() => extensions.get<T>();

  final FrostedMaterials? _materials;

  /// How strong all glass is: its blur and its tint together. With [materials]
  /// of your own it does nothing.
  final FrostedGlassThickness thickness;

  /// The grain on all glass; none by default.
  final FrostedGrain grain;

  /// The light line round all glass: its width, its strength and the direction
  /// of the light.
  final FrostedRim rim;

  /// The style of each component, for the whole app. The `style` of a widget
  /// comes before it.
  final FrostedComponentThemes components;

  /// What is behind every page and shows through the glass: soft patches of
  /// colour by default, or a night sky, a picture or a plain colour.
  final FrostedBackdrop backdrop;

  /// Whether all glass is opaque, for people who find transparency hard to
  /// read. [FrostedHost] turns it on when the platform asks for high contrast.
  final bool opaqueMaterials;

  /// How a component on glass relates to that glass ([FrostedMerge]): by
  /// default it is a surface of its own on top. A [FrostedMergeScope] and
  /// [FrostedGlass.merge] come before this.
  ///
  /// ```dart
  /// FrostedThemeData.opal().copyWith(
  ///   merges: const FrostedMerges(byKind: {FrostedButton: FrostedMerge.separate}),
  /// )
  /// ```
  final FrostedMerges merges;

  /// The fonts for characters that Frosted's fonts lack, for all text styles;
  /// none by default.
  ///
  /// On the web a font loaded while the app runs is used only when it is named
  /// here, as a Japanese one for Japanese characters.
  ///
  /// ```dart
  /// FrostedThemeData(fontFamilyFallback: const ['NotoSansJP'])
  /// ```
  final List<String> fontFamilyFallback;

  /// The corner radii of all components, in steps. Each component uses the step
  /// nearest its own corners, and changes by as much as that step does:
  ///
  /// - [RawCorner.extraSmall] for small marks,
  /// - [RawCorner.small] for panels in a card, pictures and the rows of a menu,
  /// - [RawCorner.medium] for text fields, options and pickers,
  /// - [RawCorner.large] for cards, menus and toasts,
  /// - [RawCorner.extraLarge] for sheets, dialogs and the bar at the bottom.
  ///
  /// A button, a chip, a tab and a switch always have round ends.
  ///
  /// ```dart
  /// FrostedThemeData.opal().copyWith(shapeScheme: FrostedThemeData.defaultShapeScheme.copyWith(corners: FrostedThemeData.defaultShapeScheme.corners.scaled(1.25)))
  /// ```
  final RawShapeScheme shapeScheme;

  /// The default steps: 6, 10, 12, 18 and 22.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 6,
      small: 10,
      medium: 12,
      large: 18,
      extraLarge: 22,
    ),
  );

  /// The corner radius for a widget of your own that follows [shapeScheme]:
  /// [own], changed by as much as the theme's [step] differs from the default.
  /// Never less than 0.
  ///
  /// ```dart
  /// context.frostedTheme.corner(RawCorner.medium, 14)
  /// ```
  double corner(RawCorner step, double own) {
    if (step == RawCorner.none || step == RawCorner.full) return own;
    final moved =
        shapeScheme.corners.radius(step) -
        defaultShapeScheme.corners.radius(step);
    return math.max(0, own + moved);
  }

  /// The glass: the blur, the tint, the light line and the shadow of each kind.
  /// Unless you give your own, they are made from the theme's colours
  /// ([FrostedMaterials.derive]) and its [thickness].
  FrostedMaterials get materials =>
      _materials ??
      (_derivedMaterials[this] ??= thickness.apply(
        frostedMaterialsOf(
          dark: isDark,
          background: colorScheme.background,
          textPrimary: colorScheme.textPrimary,
          textSecondary: colorScheme.textSecondary,
          textTertiary: colorScheme.textTertiary,
          glassFill: glass.fill,
        ),
      ));

  static final Expando<FrostedMaterials> _derivedMaterials =
      Expando<FrostedMaterials>('frosted materials');

  /// The colour of a control's border where only that shows it: a switch that
  /// is off, an empty checkbox, the border of a field. It is
  /// [FrostedColorScheme.controlEdge], or a mix of the strong line and the
  /// faintest text colour.
  Color get controlEdge => _controlEdgeOf(colorScheme);

  /// The text colour on the background of a selected tab or link:
  /// [FrostedColorScheme.onChosen], or that of the page.
  Color get onChosen => _onChosenOf(colorScheme);

  /// The text colour on the dot for something unread:
  /// [FrostedColorScheme.onUnreadDot], or whichever of `onDanger`, white and
  /// the dark text colour is easiest to read.
  Color get onUnreadDot => _onUnreadDotOf(colorScheme);

  /// Whether this is a dark theme.
  bool get isDark => brightness == Brightness.dark;

  /// The hue for the category at this [index]. After the last one it starts
  /// again.
  FrostedHue hue(int index) {
    final categories = hues.categories;
    return categories[index % categories.length];
  }

  /// The text colour of an amount with this [flow].
  Color flowColor(FrostedMoneyFlow flow) => switch (flow) {
    FrostedMoneyFlow.inflow => colorScheme.moneyIn,
    FrostedMoneyFlow.transfer => colorScheme.textSecondary,
    _ => colorScheme.textPrimary,
  };

  /// The text colour of this [tone].
  Color toneTextColor(FrostedTone tone) => switch (tone) {
    FrostedTone.quiet => colorScheme.textSecondary,
    FrostedTone.success => colorScheme.moneyIn,
    FrostedTone.danger => colorScheme.over,
    FrostedTone.warning => colorScheme.warning,
    FrostedTone.info => colorScheme.cold,
  };

  /// The background of this [tone].
  Color toneTint(FrostedTone tone) => switch (tone) {
    FrostedTone.quiet => glass.tint,
    FrostedTone.success => colorScheme.moneyInTint,
    FrostedTone.danger => colorScheme.overTint,
    FrostedTone.warning => colorScheme.warningSubtle,
    FrostedTone.info => colorScheme.coldTint,
  };

  /// The colours of [inks], changed as little as possible until each can be
  /// told from the others and from [quiet]: first in brightness and saturation,
  /// and last in hue.
  static List<Color> _spreadTones(
    Color quiet,
    List<Color> inks, {
    double apart = 25,
  }) {
    double distance(Color a, Color b) {
      final x = RawHct.fromColor(a);
      final y = RawHct.fromColor(b);
      final xr = x.hue * math.pi / 180;
      final yr = y.hue * math.pi / 180;
      final dt = x.tone - y.tone;
      final da = x.chroma * math.cos(xr) - y.chroma * math.cos(yr);
      final db = x.chroma * math.sin(xr) - y.chroma * math.sin(yr);
      return math.sqrt(dt * dt + da * da + db * db);
    }

    bool spread(List<Color> set) {
      final all = [quiet, ...set];
      for (var i = 0; i < all.length; i++) {
        for (var j = i + 1; j < all.length; j++) {
          if (distance(all[i], all[j]) < apart) return false;
        }
      }
      return true;
    }

    final from = [for (final ink in inks) RawHct.fromColor(ink)];
    final to = [
      for (final ink in inks)
        RawHct.fromColor(
          RawHct.fromColor(ink).withTone(50).withChroma(200).toColor(),
        ),
    ];
    Color inkAt(int i, double t) => t == 0
        ? inks[i]
        : from[i]
              .withTone(lerpDouble(from[i].tone, to[i].tone, t)!)
              .withChroma(lerpDouble(from[i].chroma, to[i].chroma, t)!)
              .toColor();
    List<Color> at(double t) => [
      for (var i = 0; i < inks.length; i++) inkAt(i, t),
    ];
    var step = 0;
    while (step < 10 && !spread(at(step / 10))) {
      step++;
    }
    // Then as a reader tells two colours apart (CIEDE2000 10 or more, with
    // 15° of hue between them under 15): an ink still too near the quiet ink
    // or an ink before it eases on alone, a tenth of the way at a time.
    final steps = List<int>.filled(inks.length, step);
    final set = at(step / 10);
    for (var round = 0; round < 10; round++) {
      final all = [quiet, ...set];
      final near = <int>{
        for (var i = 0; i < all.length; i++)
          for (var j = i + 1; j < all.length; j++)
            if (!_toldApart(all[i], all[j])) j - 1,
      }..removeWhere((k) => steps[k] >= 10);
      if (near.isEmpty) break;
      for (final k in near) {
        set[k] = inkAt(k, ++steps[k] / 10);
      }
    }
    // An ink easing could not part turns its hue, 5° at a time up to 25°,
    // whichever way first parts it from the quiet ink and every other.
    for (var k = 0; k < set.length; k++) {
      bool clear(Color ink) => [
        quiet,
        for (var i = 0; i < set.length; i++)
          if (i != k) set[i],
      ].every((other) => _toldApart(ink, other));
      if (clear(set[k])) continue;
      final hsl = HSLColor.fromColor(set[k]);
      for (final turn in const [5, -5, 10, -10, 15, -15, 20, -20, 25, -25]) {
        final turned = hsl.withHue((hsl.hue + turn) % 360).toColor();
        if (clear(turned)) {
          set[k] = turned;
          break;
        }
      }
    }
    return set;
  }

  // CIE Lab (D65) of [c].
  static List<double> _lab(Color c) {
    double lin(double v) =>
        v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
    final r = lin(c.r), g = lin(c.g), b = lin(c.b);
    final x = (.4124564 * r + .3575761 * g + .1804375 * b) / .95047;
    final y = .2126729 * r + .7151522 * g + .072175 * b;
    final z = (.0193339 * r + .119192 * g + .9503041 * b) / 1.08883;
    double f(double t) => t > 216 / 24389
        ? math.pow(t, 1 / 3).toDouble()
        : (24389 / 27 * t + 16) / 116;
    return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
  }

  // The hue angle of a Lab colour's a and b, in degrees.
  static double _labHue(double a, double b) {
    if (a == 0 && b == 0) return 0;
    final h = math.atan2(b, a) * 180 / math.pi;
    return h < 0 ? h + 360 : h;
  }

  // Whether [p] and [q] stand apart as a reader sees them: a CIEDE2000
  // difference of 10 or more, and 15° of hue between them under 15.
  static bool _toldApart(Color p, Color q) {
    const rad = math.pi / 180;
    final [l1, a1, b1] = _lab(p);
    final [l2, a2, b2] = _lab(q);
    final c7 = math.pow(
      (math.sqrt(a1 * a1 + b1 * b1) + math.sqrt(a2 * a2 + b2 * b2)) / 2,
      7,
    );
    final g = .5 * (1 - math.sqrt(c7 / (c7 + math.pow(25, 7))));
    final a1p = (1 + g) * a1, a2p = (1 + g) * a2;
    final c1 = math.sqrt(a1p * a1p + b1 * b1);
    final c2 = math.sqrt(a2p * a2p + b2 * b2);
    final h1 = _labHue(a1p, b1), h2 = _labHue(a2p, b2);
    var dh = 0.0;
    if (c1 * c2 != 0) {
      dh = h2 - h1;
      if (dh > 180) dh -= 360;
      if (dh < -180) dh += 360;
    }
    final dH = 2 * math.sqrt(c1 * c2) * math.sin(dh * rad / 2);
    final lb = (l1 + l2) / 2, cb = (c1 + c2) / 2;
    var hb = h1 + h2;
    if (c1 * c2 != 0) {
      if ((h1 - h2).abs() > 180) hb += hb < 360 ? 360 : -360;
      hb /= 2;
    }
    final t =
        1 -
        .17 * math.cos((hb - 30) * rad) +
        .24 * math.cos(2 * hb * rad) +
        .32 * math.cos((3 * hb + 6) * rad) -
        .2 * math.cos((4 * hb - 63) * rad);
    final sl =
        1 + .015 * math.pow(lb - 50, 2) / math.sqrt(20 + math.pow(lb - 50, 2));
    final sc = 1 + .045 * cb;
    final sh = 1 + .015 * cb * t;
    final cb7 = math.pow(cb, 7);
    final rt =
        -2 *
        math.sqrt(cb7 / (cb7 + math.pow(25, 7))) *
        math.sin(60 * math.exp(-math.pow((hb - 275) / 25, 2)) * rad);
    final dl = (l2 - l1) / sl, dc = (c2 - c1) / sc, dhh = dH / sh;
    final de = math.sqrt(dl * dl + dc * dc + dhh * dhh + rt * dc * dhh);
    if (de < 10) return false;
    if (de >= 15) return true;
    final [_, pa, pb] = _lab(p);
    final [_, qa, qb] = _lab(q);
    final gap = (_labHue(pa, pb) - _labHue(qa, qb)).abs();
    return math.min(gap, 360 - gap) >= 15;
  }

  /// The contrast of [foreground] on [background], from 1 to 21, as WCAG
  /// defines it. A translucent text colour is first mixed with the background,
  /// which has to be opaque.
  static double contrast(Color foreground, Color background) =>
      RawPalette.contrastRatio(foreground, background);

  /// A copy with the given values, as Material's `ThemeData.copyWith`. A new
  /// [typeface] or [displayTypeface] changes the font of every text style,
  /// unless you give a [textTheme] too.
  ///
  /// ```dart
  /// final theme = FrostedThemeData.opal().copyWith(
  ///   colorScheme: FrostedThemeData.opal().colorScheme.copyWith(accent: const Color(0xFF3A5BD9)),
  ///   density: FrostedDensity.compact,
  /// );
  /// ```
  FrostedThemeData copyWith({
    String? id,
    Brightness? brightness,
    FrostedColorScheme? colorScheme,
    FrostedTextTheme? textTheme,
    FrostedShadows? shadows,
    FrostedGlassColors? glass,
    FrostedPearlColors? pearl,
    FrostedToastColors? toast,
    FrostedHues? hues,
    FrostedLights? lights,
    FrostedChartColors? charts,
    FrostedSheens? sheens,
    FrostedDensity? density,
    FrostedDevice? device,
    RawTypeface? typeface,
    RawTypeface? displayTypeface,
    FrostedComponentThemes? components,
    FrostedBackdrop? backdrop,
    bool? opaqueMaterials,
    FrostedMerges? merges,
    List<String>? fontFamilyFallback,
    RawShapeScheme? shapeScheme,
    RawGlyphs? glyphs,
    FrostedMotion? motion,
    RawTapTargets? tapTargets,
    Iterable<RawThemeExtension<dynamic>>? extensions,
    FrostedMaterials? materials,
    FrostedGlassThickness? thickness,
    FrostedGrain? grain,
    FrostedRim? rim,
    FrostedControlHeights? controlHeights,
  }) {
    final (fromText, fromDisplay) = (this.typeface, this.displayTypeface);
    final (toText, toDisplay) = (
      typeface ?? fromText,
      displayTypeface ?? fromDisplay,
    );
    final retyped = toText != fromText || toDisplay != fromDisplay;
    final was = this.fontFamilyFallback;
    final fallback = fontFamilyFallback ?? was;
    var text =
        textTheme ??
        (retyped
            ? this.textTheme._map(
                (style) =>
                    _retyped(style, fromText, fromDisplay, toText, toDisplay),
              )
            : this.textTheme);
    // Every style ends on the theme's fallback: its own faces first (the
    // display face's falls back on the text face), the theme's after, in
    // place of the ones it had.
    if (textTheme != null || retyped || !listEquals(fallback, was)) {
      text = text._map((style) => _fallingBack(style, was, fallback));
    }
    return FrostedThemeData._(
      id: id ?? this.id,
      brightness: brightness ?? this.brightness,
      colorScheme: colorScheme ?? this.colorScheme,
      textTheme: text,
      shadows: shadows ?? this.shadows,
      glass: glass ?? this.glass,
      pearl: pearl ?? this.pearl,
      toast: toast ?? this.toast,
      hues: hues ?? this.hues,
      lights: lights ?? this.lights,
      charts: charts ?? this.charts,
      sheens: sheens ?? this.sheens,
      density: density ?? _density,
      device: device ?? this.device,
      typeface: toText,
      displayTypeface: toDisplay,
      components: components ?? this.components,
      backdrop: backdrop ?? this.backdrop,
      opaqueMaterials: opaqueMaterials ?? this.opaqueMaterials,
      merges: merges ?? this.merges,
      fontFamilyFallback: fallback,
      shapeScheme: shapeScheme ?? this.shapeScheme,
      glyphs: glyphs ?? this.glyphs,
      motion: motion ?? this.motion,
      tapTargets: tapTargets ?? this.tapTargets,
      extensions: extensions == null
          ? this.extensions
          : RawThemeExtensions(extensions),
      materials: materials ?? _materials,
      thickness: thickness ?? this.thickness,
      grain: grain ?? this.grain,
      rim: rim ?? this.rim,
      controlHeights: controlHeights ?? this.controlHeights,
    );
  }

  /// The [style] with [to] as its other fonts, instead of [was].
  static TextStyle _fallingBack(
    TextStyle style,
    List<String> was,
    List<String> to,
  ) {
    final own = [
      for (final f in style.fontFamilyFallback ?? const <String>[])
        if (!was.contains(f) && !to.contains(f) && f != rawKeySignsFamily) f,
    ];
    final all = [...own, ...to];
    return style.copyWith(
      fontFamilyFallback: rawWithKeySigns(all.isEmpty ? null : all),
    );
  }

  /// A theme between this one and [other], as Material's `ThemeData.lerp`, for
  /// [AnimatedFrostedTheme]. The id and the brightness change half way.
  FrostedThemeData lerp(FrostedThemeData? other, double t) {
    if (other == null || identical(this, other) || t == 0) return this;
    if (t == 1) return other;
    final a = this, b = other;
    return FrostedThemeData._(
      id: t < .5 ? a.id : b.id,
      brightness: t < .5 ? a.brightness : b.brightness,
      colorScheme: FrostedColorScheme.lerp(a.colorScheme, b.colorScheme, t),
      textTheme: FrostedTextTheme.lerp(a.textTheme, b.textTheme, t),
      shadows: FrostedShadows.lerp(a.shadows, b.shadows, t),
      glass: FrostedGlassColors.lerp(a.glass, b.glass, t),
      pearl: FrostedPearlColors.lerp(a.pearl, b.pearl, t),
      toast: FrostedToastColors.lerp(a.toast, b.toast, t),
      hues: FrostedHues.lerp(a.hues, b.hues, t),
      lights: FrostedLights.lerp(a.lights, b.lights, t),
      charts: FrostedChartColors.lerp(a.charts, b.charts, t),
      sheens: FrostedSheens.lerp(a.sheens, b.sheens, t),
      density: a._density == null && b._density == null
          ? null
          : FrostedDensity.lerp(a.density, b.density, t),
      device: t < .5 ? a.device : b.device,
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      displayTypeface: RawTypeface.lerp(
        a.displayTypeface,
        b.displayTypeface,
        t,
      ),
      components: FrostedComponentThemes.lerp(a.components, b.components, t),
      backdrop: t < .5 ? a.backdrop : b.backdrop,
      opaqueMaterials: t < .5 ? a.opaqueMaterials : b.opaqueMaterials,
      merges: t < .5 ? a.merges : b.merges,
      fontFamilyFallback: t < .5 ? a.fontFamilyFallback : b.fontFamilyFallback,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      motion: FrostedMotion.lerp(a.motion, b.motion, t),
      tapTargets: RawTapTargets.lerp(a.tapTargets, b.tapTargets, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      materials: a._materials == null && b._materials == null
          ? null
          : FrostedMaterials.lerp(a.materials, b.materials, t),
      thickness: t < .5 ? a.thickness : b.thickness,
      grain: FrostedGrain.lerp(a.grain, b.grain, t),
      rim: FrostedRim.lerp(a.rim, b.rim, t),
      controlHeights: FrostedControlHeights.lerp(
        a.controlHeights,
        b.controlHeights,
        t,
      ),
    );
  }

  List<Object?> get _values => [
    id,
    brightness,
    colorScheme,
    textTheme,
    shadows,
    glass,
    pearl,
    toast,
    hues,
    lights,
    charts,
    sheens,
    _density,
    device,
    typeface,
    displayTypeface,
    components,
    backdrop,
    opaqueMaterials,
    merges,
    fontFamilyFallback,
    shapeScheme,
    glyphs,
    motion,
    tapTargets,
    extensions,
    _materials,
    thickness,
    grain,
    rim,
    controlHeights,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedThemeData && _deepEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values.map(_deepHash));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('id', id))
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(DiagnosticsProperty<FrostedColorScheme>('colorScheme', colorScheme))
      ..add(DiagnosticsProperty<FrostedTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<FrostedShadows>('shadows', shadows))
      ..add(DiagnosticsProperty<FrostedGlassColors>('glass', glass))
      ..add(DiagnosticsProperty<FrostedPearlColors>('pearl', pearl))
      ..add(DiagnosticsProperty<FrostedToastColors>('toast', toast))
      ..add(
        DiagnosticsProperty<FrostedHues>(
          'hues',
          hues,
          level: DiagnosticLevel.debug,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedLights>(
          'lights',
          lights,
          level: DiagnosticLevel.debug,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedChartColors>(
          'charts',
          charts,
          level: DiagnosticLevel.debug,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedSheens>(
          'sheens',
          sheens,
          level: DiagnosticLevel.debug,
        ),
      )
      ..add(DiagnosticsProperty<FrostedDensity>('density', density))
      ..add(EnumProperty<FrostedDevice>('device', device, defaultValue: null))
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface))
      ..add(
        DiagnosticsProperty<RawTypeface>('displayTypeface', displayTypeface),
      )
      ..add(DiagnosticsProperty<RawGlyphs>('glyphs', glyphs))
      ..add(DiagnosticsProperty<FrostedMotion>('motion', motion))
      ..add(DiagnosticsProperty<RawTapTargets>('tapTargets', tapTargets))
      ..add(DiagnosticsProperty<RawThemeExtensions>('extensions', extensions))
      ..add(
        DiagnosticsProperty<FrostedMaterials>(
          'materials',
          _materials,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<FrostedGlassThickness>('thickness', thickness))
      ..add(DiagnosticsProperty<FrostedGrain>('grain', grain))
      ..add(DiagnosticsProperty<FrostedRim>('rim', rim))
      ..add(
        DiagnosticsProperty<FrostedControlHeights>(
          'controlHeights',
          controlHeights,
          defaultValue: FrostedControlHeights.look,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedComponentThemes>('components', components),
      )
      ..add(DiagnosticsProperty<FrostedBackdrop>('backdrop', backdrop))
      ..add(
        FlagProperty(
          'opaqueMaterials',
          value: opaqueMaterials,
          ifTrue: 'opaque materials',
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedMerges>(
          'merges',
          merges,
          defaultValue: const FrostedMerges(),
        ),
      )
      ..add(
        IterableProperty<String>(
          'fontFamilyFallback',
          fontFamilyFallback,
          defaultValue: const <String>[],
        ),
      )
      ..add(
        DiagnosticsProperty<RawShapeScheme>(
          'shapeScheme',
          shapeScheme,
          defaultValue: defaultShapeScheme,
        ),
      );
  }

  /// The [style] in the new fonts: [toDisplay] when it had [fromDisplay], or
  /// else [toText].
  static TextStyle _retyped(
    TextStyle style,
    RawTypeface fromText,
    RawTypeface fromDisplay,
    RawTypeface toText,
    RawTypeface toDisplay,
  ) {
    final display = style.fontFamily == fromDisplay.fontFamily;
    final family = display ? toDisplay.fontFamily : toText.fontFamily;
    final size = style.fontSize;
    return style.copyWith(
      fontFamily: family,
      fontFamilyFallback: rawWithKeySigns(
        display
            ? [?toText.fontFamily, ...toDisplay.fallback]
            : (toText.fallback.isEmpty ? null : toText.fallback),
      ),
      fontVariations: style.fontVariations == null || size == null
          ? style.fontVariations
          : [
              for (final v in style.fontVariations!)
                v.axis == 'opsz'
                    ? FontVariation.opticalSize(
                        display
                            ? size.clamp(12.0, 96.0)
                            : size.clamp(9.0, 40.0),
                      )
                    : v,
            ],
    );
  }
}

/// The colours of a theme: the page, text, buttons, success and error, money
/// and controls.
///
/// Change single ones with [copyWith], and give the result to
/// [FrostedThemeData.copyWith].
@immutable
class FrostedColorScheme with Diagnosticable {
  /// Colours by their names.
  const FrostedColorScheme({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceInverse,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textInverse,
    required this.accent,
    required this.onAccent,
    required this.accentSubtle,
    required this.accentText,
    required this.success,
    required this.onSuccess,
    required this.successSubtle,
    required this.warning,
    required this.warningSubtle,
    required this.danger,
    required this.onDanger,
    required this.dangerSubtle,
    required this.overlay,
    required this.buttonTop,
    required this.buttonBottom,
    required this.buttonSheen,
    required this.onButton,
    required this.ringInner,
    required this.ringOuter,
    required this.moneyIn,
    required this.moneyInTint,
    required this.over,
    required this.overTint,
    required this.cold,
    required this.coldTint,
    required this.coldEdge,
    required this.unreadDot,
    required this.meterTrack,
    required this.paceTick,
    required this.paceTickRing,
    required this.toggleTrack,
    required this.toggleKnob,
    this.controlEdge,
    this.onChosen,
    this.onUnreadDot,
  });

  /// The page, below the patches of colour.
  final Color background;

  /// The colour of a glass card as you see it, but opaque, for places where
  /// glass can't be drawn.
  final Color surface;

  /// A second surface, for what is inside a card.
  final Color surfaceAlt;

  /// A dark surface in light mode and a light one in dark mode, as for a toast.
  final Color surfaceInverse;

  /// The line between rows and along the sidebar.
  final Color border;

  /// A stronger line, as the handle of a sheet.
  final Color borderStrong;

  /// The most important text, as the title of a row or a number.
  final Color textPrimary;

  /// Secondary text, as the second line of a row, a label or a link.
  final Color textSecondary;

  /// The faintest text, as a caption, a note, a tab that isn't selected or the
  /// label of an axis.
  final Color textTertiary;

  /// Text on [surfaceInverse].
  final Color textInverse;

  /// The accent colour, for buttons and for controls that are on. In Opal it is
  /// the text colour.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// A pale background in the accent colour.
  final Color accentSubtle;

  /// Text in the accent colour.
  final Color accentText;

  /// The colour for success, as a goal that is reached.
  final Color success;

  /// Text and icons on [success].
  final Color onSuccess;

  /// A pale background for success.
  final Color successSubtle;

  /// The colour for a warning.
  final Color warning;

  /// A pale background for a warning.
  final Color warningSubtle;

  /// The colour for an error and for actions that destroy something.
  final Color danger;

  /// Text and icons on [danger].
  final Color onDanger;

  /// A pale background for an error.
  final Color dangerSubtle;

  /// What covers the page behind a sheet, a dialog or a menu.
  final Color overlay;

  /// The colour of a button at the top. It runs to [buttonBottom].
  final Color buttonTop;

  /// The colour of a button at the bottom.
  final Color buttonBottom;

  /// The light line at the top of a button.
  final Color buttonSheen;

  /// Text and icons on a button.
  final Color onButton;

  /// The inner ring of the keyboard focus, in the colour of a surface.
  final Color ringInner;

  /// The outer ring of the keyboard focus.
  final Color ringOuter;

  /// Money received, or a change for the better.
  final Color moneyIn;

  /// A pale background for money received.
  final Color moneyInTint;

  /// Text for what is wrong or over a budget.
  final Color over;

  /// A pale background for what is wrong or over a budget.
  final Color overTint;

  /// Text for information, and for a frozen card.
  final Color cold;

  /// A pale background for information, and for a frozen card.
  final Color coldTint;

  /// The line round information, and round a frozen card.
  final Color coldEdge;

  /// The dot for something unread.
  final Color unreadDot;

  /// The track of a meter.
  final Color meterTrack;

  /// The mark for the expected value on a bar.
  final Color paceTick;

  /// The ring round that mark.
  final Color paceTickRing;

  /// The track of a switch that is off.
  final Color toggleTrack;

  /// The knob of a switch.
  final Color toggleKnob;

  /// The border of a control where only that shows it, as an empty checkbox or
  /// a switch that is off. Null uses a mix of [borderStrong] and
  /// [textTertiary].
  final Color? controlEdge;

  /// The text on the background of a selected tab or link; null uses
  /// [textPrimary].
  final Color? onChosen;

  /// The number on the dot for something unread; null uses whichever of
  /// [onDanger], white and the dark text colour is easiest to read.
  final Color? onUnreadDot;

  /// The gradient of a button, from [buttonTop] to [buttonBottom].
  LinearGradient get buttonFill => RawLinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [buttonTop, buttonBottom],
  );

  /// A copy with the given values.
  FrostedColorScheme copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceInverse,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textInverse,
    Color? accent,
    Color? onAccent,
    Color? accentSubtle,
    Color? accentText,
    Color? success,
    Color? onSuccess,
    Color? successSubtle,
    Color? warning,
    Color? warningSubtle,
    Color? danger,
    Color? onDanger,
    Color? dangerSubtle,
    Color? overlay,
    Color? buttonTop,
    Color? buttonBottom,
    Color? buttonSheen,
    Color? onButton,
    Color? ringInner,
    Color? ringOuter,
    Color? moneyIn,
    Color? moneyInTint,
    Color? over,
    Color? overTint,
    Color? cold,
    Color? coldTint,
    Color? coldEdge,
    Color? unreadDot,
    Color? meterTrack,
    Color? paceTick,
    Color? paceTickRing,
    Color? toggleTrack,
    Color? toggleKnob,
    Color? controlEdge,
    Color? onChosen,
    Color? onUnreadDot,
  }) => FrostedColorScheme(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceAlt: surfaceAlt ?? this.surfaceAlt,
    surfaceInverse: surfaceInverse ?? this.surfaceInverse,
    border: border ?? this.border,
    borderStrong: borderStrong ?? this.borderStrong,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary,
    textInverse: textInverse ?? this.textInverse,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentSubtle: accentSubtle ?? this.accentSubtle,
    accentText: accentText ?? this.accentText,
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successSubtle: successSubtle ?? this.successSubtle,
    warning: warning ?? this.warning,
    warningSubtle: warningSubtle ?? this.warningSubtle,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    dangerSubtle: dangerSubtle ?? this.dangerSubtle,
    overlay: overlay ?? this.overlay,
    buttonTop: buttonTop ?? this.buttonTop,
    buttonBottom: buttonBottom ?? this.buttonBottom,
    buttonSheen: buttonSheen ?? this.buttonSheen,
    onButton: onButton ?? this.onButton,
    ringInner: ringInner ?? this.ringInner,
    ringOuter: ringOuter ?? this.ringOuter,
    moneyIn: moneyIn ?? this.moneyIn,
    moneyInTint: moneyInTint ?? this.moneyInTint,
    over: over ?? this.over,
    overTint: overTint ?? this.overTint,
    cold: cold ?? this.cold,
    coldTint: coldTint ?? this.coldTint,
    coldEdge: coldEdge ?? this.coldEdge,
    unreadDot: unreadDot ?? this.unreadDot,
    meterTrack: meterTrack ?? this.meterTrack,
    paceTick: paceTick ?? this.paceTick,
    paceTickRing: paceTickRing ?? this.paceTickRing,
    toggleTrack: toggleTrack ?? this.toggleTrack,
    toggleKnob: toggleKnob ?? this.toggleKnob,
    controlEdge: controlEdge ?? this.controlEdge,
    onChosen: onChosen ?? this.onChosen,
    onUnreadDot: onUnreadDot ?? this.onUnreadDot,
  );

  /// Between [a] and [b].
  static FrostedColorScheme lerp(
    FrostedColorScheme a,
    FrostedColorScheme b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedColorScheme(
      background: Color.lerp(a.background, b.background, t)!,
      surface: Color.lerp(a.surface, b.surface, t)!,
      surfaceAlt: Color.lerp(a.surfaceAlt, b.surfaceAlt, t)!,
      surfaceInverse: Color.lerp(a.surfaceInverse, b.surfaceInverse, t)!,
      border: Color.lerp(a.border, b.border, t)!,
      borderStrong: Color.lerp(a.borderStrong, b.borderStrong, t)!,
      textPrimary: Color.lerp(a.textPrimary, b.textPrimary, t)!,
      textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
      textTertiary: Color.lerp(a.textTertiary, b.textTertiary, t)!,
      textInverse: Color.lerp(a.textInverse, b.textInverse, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
      onAccent: Color.lerp(a.onAccent, b.onAccent, t)!,
      accentSubtle: Color.lerp(a.accentSubtle, b.accentSubtle, t)!,
      accentText: Color.lerp(a.accentText, b.accentText, t)!,
      success: Color.lerp(a.success, b.success, t)!,
      onSuccess: Color.lerp(a.onSuccess, b.onSuccess, t)!,
      successSubtle: Color.lerp(a.successSubtle, b.successSubtle, t)!,
      warning: Color.lerp(a.warning, b.warning, t)!,
      warningSubtle: Color.lerp(a.warningSubtle, b.warningSubtle, t)!,
      danger: Color.lerp(a.danger, b.danger, t)!,
      onDanger: Color.lerp(a.onDanger, b.onDanger, t)!,
      dangerSubtle: Color.lerp(a.dangerSubtle, b.dangerSubtle, t)!,
      overlay: Color.lerp(a.overlay, b.overlay, t)!,
      buttonTop: Color.lerp(a.buttonTop, b.buttonTop, t)!,
      buttonBottom: Color.lerp(a.buttonBottom, b.buttonBottom, t)!,
      buttonSheen: Color.lerp(a.buttonSheen, b.buttonSheen, t)!,
      onButton: Color.lerp(a.onButton, b.onButton, t)!,
      ringInner: Color.lerp(a.ringInner, b.ringInner, t)!,
      ringOuter: Color.lerp(a.ringOuter, b.ringOuter, t)!,
      moneyIn: Color.lerp(a.moneyIn, b.moneyIn, t)!,
      moneyInTint: Color.lerp(a.moneyInTint, b.moneyInTint, t)!,
      over: Color.lerp(a.over, b.over, t)!,
      overTint: Color.lerp(a.overTint, b.overTint, t)!,
      cold: Color.lerp(a.cold, b.cold, t)!,
      coldTint: Color.lerp(a.coldTint, b.coldTint, t)!,
      coldEdge: Color.lerp(a.coldEdge, b.coldEdge, t)!,
      unreadDot: Color.lerp(a.unreadDot, b.unreadDot, t)!,
      meterTrack: Color.lerp(a.meterTrack, b.meterTrack, t)!,
      paceTick: Color.lerp(a.paceTick, b.paceTick, t)!,
      paceTickRing: Color.lerp(a.paceTickRing, b.paceTickRing, t)!,
      toggleTrack: Color.lerp(a.toggleTrack, b.toggleTrack, t)!,
      toggleKnob: Color.lerp(a.toggleKnob, b.toggleKnob, t)!,
      controlEdge: a.controlEdge == null && b.controlEdge == null
          ? null
          : Color.lerp(_controlEdgeOf(a), _controlEdgeOf(b), t),
      onChosen: a.onChosen == null && b.onChosen == null
          ? null
          : Color.lerp(_onChosenOf(a), _onChosenOf(b), t),
      onUnreadDot: a.onUnreadDot == null && b.onUnreadDot == null
          ? null
          : Color.lerp(_onUnreadDotOf(a), _onUnreadDotOf(b), t),
    );
  }

  List<Object?> get _values => [
    background,
    surface,
    surfaceAlt,
    surfaceInverse,
    border,
    borderStrong,
    textPrimary,
    textSecondary,
    textTertiary,
    textInverse,
    accent,
    onAccent,
    accentSubtle,
    accentText,
    success,
    onSuccess,
    successSubtle,
    warning,
    warningSubtle,
    danger,
    onDanger,
    dangerSubtle,
    overlay,
    buttonTop,
    buttonBottom,
    buttonSheen,
    onButton,
    ringInner,
    ringOuter,
    moneyIn,
    moneyInTint,
    over,
    overTint,
    cold,
    coldTint,
    coldEdge,
    unreadDot,
    meterTrack,
    paceTick,
    paceTickRing,
    toggleTrack,
    toggleKnob,
    controlEdge,
    onChosen,
    onUnreadDot,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedColorScheme && _deepEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values.map(_deepHash));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('surfaceAlt', surfaceAlt))
      ..add(ColorProperty('surfaceInverse', surfaceInverse))
      ..add(ColorProperty('border', border))
      ..add(ColorProperty('borderStrong', borderStrong))
      ..add(ColorProperty('textPrimary', textPrimary))
      ..add(ColorProperty('textSecondary', textSecondary))
      ..add(ColorProperty('textTertiary', textTertiary))
      ..add(ColorProperty('textInverse', textInverse))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('onAccent', onAccent))
      ..add(ColorProperty('accentSubtle', accentSubtle))
      ..add(ColorProperty('accentText', accentText))
      ..add(ColorProperty('success', success))
      ..add(ColorProperty('onSuccess', onSuccess))
      ..add(ColorProperty('successSubtle', successSubtle))
      ..add(ColorProperty('warning', warning))
      ..add(ColorProperty('warningSubtle', warningSubtle))
      ..add(ColorProperty('danger', danger))
      ..add(ColorProperty('onDanger', onDanger))
      ..add(ColorProperty('dangerSubtle', dangerSubtle))
      ..add(ColorProperty('overlay', overlay))
      ..add(ColorProperty('buttonTop', buttonTop))
      ..add(ColorProperty('buttonBottom', buttonBottom))
      ..add(ColorProperty('buttonSheen', buttonSheen))
      ..add(ColorProperty('onButton', onButton))
      ..add(ColorProperty('ringInner', ringInner))
      ..add(ColorProperty('ringOuter', ringOuter))
      ..add(ColorProperty('moneyIn', moneyIn))
      ..add(ColorProperty('moneyInTint', moneyInTint))
      ..add(ColorProperty('over', over))
      ..add(ColorProperty('overTint', overTint))
      ..add(ColorProperty('cold', cold))
      ..add(ColorProperty('coldTint', coldTint))
      ..add(ColorProperty('coldEdge', coldEdge))
      ..add(ColorProperty('unreadDot', unreadDot))
      ..add(ColorProperty('meterTrack', meterTrack))
      ..add(ColorProperty('paceTick', paceTick))
      ..add(ColorProperty('paceTickRing', paceTickRing))
      ..add(ColorProperty('toggleTrack', toggleTrack))
      ..add(ColorProperty('toggleKnob', toggleKnob))
      ..add(ColorProperty('controlEdge', controlEdge, defaultValue: null))
      ..add(ColorProperty('onChosen', onChosen, defaultValue: null))
      ..add(ColorProperty('onUnreadDot', onUnreadDot, defaultValue: null));
  }
}

/// The text styles of a theme: those of Material's `TextTheme`, and more for
/// numbers, amounts, links, tabs and the name of the app.
///
/// Change single ones with [copyWith], and give the result to
/// [FrostedThemeData.copyWith].
@immutable
class FrostedTextTheme with Diagnosticable {
  /// Text styles by their names.
  const FrostedTextTheme({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
    required this.overline,
    required this.stat,
    required this.amount,
    required this.amountSmall,
    required this.link,
    required this.tab,
    required this.mono,
    required this.monoSmall,
    required this.monogram,
    required this.wordmark,
  });

  /// The one large number of a page on a desktop: 96.
  final TextStyle displayLarge;

  /// The one large number of a page on a phone: 64.
  final TextStyle displayMedium;

  /// A number in a card: 40.
  final TextStyle displaySmall;

  /// A smaller number: 28.
  final TextStyle headlineLarge;

  /// The title of a page on a desktop: 28.
  final TextStyle headlineMedium;

  /// The title of a page on a phone, and of a sheet: 20, semibold.
  final TextStyle headlineSmall;

  /// The title of a card: 16, semibold.
  final TextStyle titleLarge;

  /// The title of a row, an option or a setting: 16.
  final TextStyle titleMedium;

  /// A small title: 14, semibold.
  final TextStyle titleSmall;

  /// Text to read: 16.
  final TextStyle bodyLarge;

  /// The second line of a row, or a label beside a value: 14.
  final TextStyle bodyMedium;

  /// A note, as the help text of a field: 12.
  final TextStyle bodySmall;

  /// The label of a button: 14, semibold.
  final TextStyle labelLarge;

  /// A caption, as above a number or a field: 12.
  final TextStyle labelMedium;

  /// The label of a chip or a legend: 12.
  final TextStyle labelSmall;

  /// A small heading with more space between its letters: 12.
  final TextStyle overline;

  /// A number in a panel, with all digits of equal width: 20.
  final TextStyle stat;

  /// An amount in a row, with all digits of equal width: 16.
  final TextStyle amount;

  /// A smaller amount, with all digits of equal width: 14.
  final TextStyle amountSmall;

  /// A link, or an item of the sidebar: 14.
  final TextStyle link;

  /// The label of a tab, below its icon: 12.
  final TextStyle tab;

  /// Numbers to compare or copy, such as that of a card: 14, with all digits of
  /// equal width.
  final TextStyle mono;

  /// The same, smaller: 12.
  final TextStyle monoSmall;

  /// The letters of an avatar: 14, semibold.
  final TextStyle monogram;

  /// The name of the app in the sidebar: 24, semibold.
  final TextStyle wordmark;

  /// These styles with the colours of [inks].
  FrostedTextTheme _inkedAs(FrostedTextTheme inks) {
    TextStyle ink(TextStyle own, TextStyle other) =>
        own.copyWith(color: other.color);
    return FrostedTextTheme(
      displayLarge: ink(displayLarge, inks.displayLarge),
      displayMedium: ink(displayMedium, inks.displayMedium),
      displaySmall: ink(displaySmall, inks.displaySmall),
      headlineLarge: ink(headlineLarge, inks.headlineLarge),
      headlineMedium: ink(headlineMedium, inks.headlineMedium),
      headlineSmall: ink(headlineSmall, inks.headlineSmall),
      titleLarge: ink(titleLarge, inks.titleLarge),
      titleMedium: ink(titleMedium, inks.titleMedium),
      titleSmall: ink(titleSmall, inks.titleSmall),
      bodyLarge: ink(bodyLarge, inks.bodyLarge),
      bodyMedium: ink(bodyMedium, inks.bodyMedium),
      bodySmall: ink(bodySmall, inks.bodySmall),
      labelLarge: ink(labelLarge, inks.labelLarge),
      labelMedium: ink(labelMedium, inks.labelMedium),
      labelSmall: ink(labelSmall, inks.labelSmall),
      overline: ink(overline, inks.overline),
      stat: ink(stat, inks.stat),
      amount: ink(amount, inks.amount),
      amountSmall: ink(amountSmall, inks.amountSmall),
      link: ink(link, inks.link),
      tab: ink(tab, inks.tab),
      mono: ink(mono, inks.mono),
      monoSmall: ink(monoSmall, inks.monoSmall),
      monogram: ink(monogram, inks.monogram),
      wordmark: ink(wordmark, inks.wordmark),
    );
  }

  FrostedTextTheme _map(TextStyle Function(TextStyle style) f) =>
      FrostedTextTheme(
        displayLarge: f(displayLarge),
        displayMedium: f(displayMedium),
        displaySmall: f(displaySmall),
        headlineLarge: f(headlineLarge),
        headlineMedium: f(headlineMedium),
        headlineSmall: f(headlineSmall),
        titleLarge: f(titleLarge),
        titleMedium: f(titleMedium),
        titleSmall: f(titleSmall),
        bodyLarge: f(bodyLarge),
        bodyMedium: f(bodyMedium),
        bodySmall: f(bodySmall),
        labelLarge: f(labelLarge),
        labelMedium: f(labelMedium),
        labelSmall: f(labelSmall),
        overline: f(overline),
        stat: f(stat),
        amount: f(amount),
        amountSmall: f(amountSmall),
        link: f(link),
        tab: f(tab),
        mono: f(mono),
        monoSmall: f(monoSmall),
        monogram: f(monogram),
        wordmark: f(wordmark),
      );

  /// A copy with the given values.
  FrostedTextTheme copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? overline,
    TextStyle? stat,
    TextStyle? amount,
    TextStyle? amountSmall,
    TextStyle? link,
    TextStyle? tab,
    TextStyle? mono,
    TextStyle? monoSmall,
    TextStyle? monogram,
    TextStyle? wordmark,
  }) => FrostedTextTheme(
    displayLarge: displayLarge ?? this.displayLarge,
    displayMedium: displayMedium ?? this.displayMedium,
    displaySmall: displaySmall ?? this.displaySmall,
    headlineLarge: headlineLarge ?? this.headlineLarge,
    headlineMedium: headlineMedium ?? this.headlineMedium,
    headlineSmall: headlineSmall ?? this.headlineSmall,
    titleLarge: titleLarge ?? this.titleLarge,
    titleMedium: titleMedium ?? this.titleMedium,
    titleSmall: titleSmall ?? this.titleSmall,
    bodyLarge: bodyLarge ?? this.bodyLarge,
    bodyMedium: bodyMedium ?? this.bodyMedium,
    bodySmall: bodySmall ?? this.bodySmall,
    labelLarge: labelLarge ?? this.labelLarge,
    labelMedium: labelMedium ?? this.labelMedium,
    labelSmall: labelSmall ?? this.labelSmall,
    overline: overline ?? this.overline,
    stat: stat ?? this.stat,
    amount: amount ?? this.amount,
    amountSmall: amountSmall ?? this.amountSmall,
    link: link ?? this.link,
    tab: tab ?? this.tab,
    mono: mono ?? this.mono,
    monoSmall: monoSmall ?? this.monoSmall,
    monogram: monogram ?? this.monogram,
    wordmark: wordmark ?? this.wordmark,
  );

  /// Between [a] and [b].
  static FrostedTextTheme lerp(
    FrostedTextTheme a,
    FrostedTextTheme b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedTextTheme(
      displayLarge: TextStyle.lerp(a.displayLarge, b.displayLarge, t)!,
      displayMedium: TextStyle.lerp(a.displayMedium, b.displayMedium, t)!,
      displaySmall: TextStyle.lerp(a.displaySmall, b.displaySmall, t)!,
      headlineLarge: TextStyle.lerp(a.headlineLarge, b.headlineLarge, t)!,
      headlineMedium: TextStyle.lerp(a.headlineMedium, b.headlineMedium, t)!,
      headlineSmall: TextStyle.lerp(a.headlineSmall, b.headlineSmall, t)!,
      titleLarge: TextStyle.lerp(a.titleLarge, b.titleLarge, t)!,
      titleMedium: TextStyle.lerp(a.titleMedium, b.titleMedium, t)!,
      titleSmall: TextStyle.lerp(a.titleSmall, b.titleSmall, t)!,
      bodyLarge: TextStyle.lerp(a.bodyLarge, b.bodyLarge, t)!,
      bodyMedium: TextStyle.lerp(a.bodyMedium, b.bodyMedium, t)!,
      bodySmall: TextStyle.lerp(a.bodySmall, b.bodySmall, t)!,
      labelLarge: TextStyle.lerp(a.labelLarge, b.labelLarge, t)!,
      labelMedium: TextStyle.lerp(a.labelMedium, b.labelMedium, t)!,
      labelSmall: TextStyle.lerp(a.labelSmall, b.labelSmall, t)!,
      overline: TextStyle.lerp(a.overline, b.overline, t)!,
      stat: TextStyle.lerp(a.stat, b.stat, t)!,
      amount: TextStyle.lerp(a.amount, b.amount, t)!,
      amountSmall: TextStyle.lerp(a.amountSmall, b.amountSmall, t)!,
      link: TextStyle.lerp(a.link, b.link, t)!,
      tab: TextStyle.lerp(a.tab, b.tab, t)!,
      mono: TextStyle.lerp(a.mono, b.mono, t)!,
      monoSmall: TextStyle.lerp(a.monoSmall, b.monoSmall, t)!,
      monogram: TextStyle.lerp(a.monogram, b.monogram, t)!,
      wordmark: TextStyle.lerp(a.wordmark, b.wordmark, t)!,
    );
  }

  List<Object?> get _values => [
    displayLarge,
    displayMedium,
    displaySmall,
    headlineLarge,
    headlineMedium,
    headlineSmall,
    titleLarge,
    titleMedium,
    titleSmall,
    bodyLarge,
    bodyMedium,
    bodySmall,
    labelLarge,
    labelMedium,
    labelSmall,
    overline,
    stat,
    amount,
    amountSmall,
    link,
    tab,
    mono,
    monoSmall,
    monogram,
    wordmark,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedTextTheme && _deepEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values.map(_deepHash));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('displayLarge', displayLarge))
      ..add(DiagnosticsProperty<TextStyle>('displayMedium', displayMedium))
      ..add(DiagnosticsProperty<TextStyle>('displaySmall', displaySmall))
      ..add(DiagnosticsProperty<TextStyle>('headlineLarge', headlineLarge))
      ..add(DiagnosticsProperty<TextStyle>('headlineMedium', headlineMedium))
      ..add(DiagnosticsProperty<TextStyle>('headlineSmall', headlineSmall))
      ..add(DiagnosticsProperty<TextStyle>('titleLarge', titleLarge))
      ..add(DiagnosticsProperty<TextStyle>('titleMedium', titleMedium))
      ..add(DiagnosticsProperty<TextStyle>('titleSmall', titleSmall))
      ..add(DiagnosticsProperty<TextStyle>('bodyLarge', bodyLarge))
      ..add(DiagnosticsProperty<TextStyle>('bodyMedium', bodyMedium))
      ..add(DiagnosticsProperty<TextStyle>('bodySmall', bodySmall))
      ..add(DiagnosticsProperty<TextStyle>('labelLarge', labelLarge))
      ..add(DiagnosticsProperty<TextStyle>('labelMedium', labelMedium))
      ..add(DiagnosticsProperty<TextStyle>('labelSmall', labelSmall))
      ..add(DiagnosticsProperty<TextStyle>('overline', overline))
      ..add(DiagnosticsProperty<TextStyle>('stat', stat))
      ..add(DiagnosticsProperty<TextStyle>('amount', amount))
      ..add(DiagnosticsProperty<TextStyle>('amountSmall', amountSmall))
      ..add(DiagnosticsProperty<TextStyle>('link', link))
      ..add(DiagnosticsProperty<TextStyle>('tab', tab))
      ..add(DiagnosticsProperty<TextStyle>('mono', mono))
      ..add(DiagnosticsProperty<TextStyle>('monoSmall', monoSmall))
      ..add(DiagnosticsProperty<TextStyle>('monogram', monogram))
      ..add(DiagnosticsProperty<TextStyle>('wordmark', wordmark));
  }
}

/// The shadows of a theme.
///
/// Change single ones with [copyWith], and give the result to
/// [FrostedThemeData.copyWith].
@immutable
class FrostedShadows with Diagnosticable {
  /// Shadows by their names.
  const FrostedShadows({
    required this.tile,
    required this.bar,
    required this.sheet,
    required this.dialog,
    required this.menu,
    required this.toast,
    required this.button,
    required this.raised,
    required this.pearl,
    required this.ticket,
    required this.toggleKnob,
  });

  /// The shadow of a card.
  final List<BoxShadow> tile;

  /// The shadow of the bar at the bottom.
  final List<BoxShadow> bar;

  /// The shadow of a sheet on a phone.
  final List<BoxShadow> sheet;

  /// The shadow of a dialog.
  final List<BoxShadow> dialog;

  /// The shadow of a menu.
  final List<BoxShadow> menu;

  /// The shadow of a toast.
  final List<BoxShadow> toast;

  /// The shadow of a button.
  final List<BoxShadow> button;

  /// The shadow of a small light surface, as a selected segment.
  final List<BoxShadow> raised;

  /// The shadow of a credit card.
  final List<BoxShadow> pearl;

  /// The shadow of a date in a rent chart.
  final List<BoxShadow> ticket;

  /// The shadow of a switch's knob.
  final List<BoxShadow> toggleKnob;

  /// A copy with the given values.
  FrostedShadows copyWith({
    List<BoxShadow>? tile,
    List<BoxShadow>? bar,
    List<BoxShadow>? sheet,
    List<BoxShadow>? dialog,
    List<BoxShadow>? menu,
    List<BoxShadow>? toast,
    List<BoxShadow>? button,
    List<BoxShadow>? raised,
    List<BoxShadow>? pearl,
    List<BoxShadow>? ticket,
    List<BoxShadow>? toggleKnob,
  }) => FrostedShadows(
    tile: tile ?? this.tile,
    bar: bar ?? this.bar,
    sheet: sheet ?? this.sheet,
    dialog: dialog ?? this.dialog,
    menu: menu ?? this.menu,
    toast: toast ?? this.toast,
    button: button ?? this.button,
    raised: raised ?? this.raised,
    pearl: pearl ?? this.pearl,
    ticket: ticket ?? this.ticket,
    toggleKnob: toggleKnob ?? this.toggleKnob,
  );

  /// Between [a] and [b].
  static FrostedShadows lerp(FrostedShadows a, FrostedShadows b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedShadows(
      tile: BoxShadow.lerpList(a.tile, b.tile, t)!,
      bar: BoxShadow.lerpList(a.bar, b.bar, t)!,
      sheet: BoxShadow.lerpList(a.sheet, b.sheet, t)!,
      dialog: BoxShadow.lerpList(a.dialog, b.dialog, t)!,
      menu: BoxShadow.lerpList(a.menu, b.menu, t)!,
      toast: BoxShadow.lerpList(a.toast, b.toast, t)!,
      button: BoxShadow.lerpList(a.button, b.button, t)!,
      raised: BoxShadow.lerpList(a.raised, b.raised, t)!,
      pearl: BoxShadow.lerpList(a.pearl, b.pearl, t)!,
      ticket: BoxShadow.lerpList(a.ticket, b.ticket, t)!,
      toggleKnob: BoxShadow.lerpList(a.toggleKnob, b.toggleKnob, t)!,
    );
  }

  List<Object?> get _values => [
    tile,
    bar,
    sheet,
    dialog,
    menu,
    toast,
    button,
    raised,
    pearl,
    ticket,
    toggleKnob,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedShadows && _deepEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values.map(_deepHash));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BoxShadow>('tile', tile))
      ..add(IterableProperty<BoxShadow>('bar', bar))
      ..add(IterableProperty<BoxShadow>('sheet', sheet))
      ..add(IterableProperty<BoxShadow>('dialog', dialog))
      ..add(IterableProperty<BoxShadow>('menu', menu))
      ..add(IterableProperty<BoxShadow>('toast', toast))
      ..add(IterableProperty<BoxShadow>('button', button))
      ..add(IterableProperty<BoxShadow>('raised', raised))
      ..add(IterableProperty<BoxShadow>('pearl', pearl))
      ..add(IterableProperty<BoxShadow>('ticket', ticket))
      ..add(IterableProperty<BoxShadow>('toggleKnob', toggleKnob));
  }
}

/// The colours of the glass: cards, text fields, bars, the sidebar, sheets and
/// menus.
///
/// Change single ones with [copyWith], and give the result to
/// [FrostedThemeData.copyWith].
@immutable
class FrostedGlassColors with Diagnosticable {
  /// Colours of the glass by their names.
  const FrostedGlassColors({
    required this.fill,
    required this.fillHigh,
    required this.edge,
    required this.rim,
    required this.spectrumStops,
    required this.tint,
    required this.well,
    required this.wellEdge,
    required this.plane,
    required this.topFrost,
    required this.bar,
    required this.barFade,
    required this.sidebar,
    required this.sidebarEdge,
    required this.navCurrent,
    required this.sheetTop,
    required this.sheetBottom,
    required this.sheetEdge,
    required this.grabber,
    required this.menu,
    required this.menuEdge,
    required this.track,
    required this.trackEdge,
  });

  /// The glass of a card, over the blurred page.
  final Color fill;

  /// A less transparent glass, for a round button, a search field or a glass
  /// button.
  final Color fillHigh;

  /// The thin line round a card.
  final Color edge;

  /// The light line at the top of a card.
  final Color rim;

  /// The five colours of the line along the top of a large card. Use
  /// [spectrumRim].
  final List<Color> spectrumStops;

  /// A pale background, for a chip, a date, the track of a segmented control or
  /// a selected option.
  final Color tint;

  /// The background of a text field.
  final Color well;

  /// The thin line round a text field.
  final Color wellEdge;

  /// An opaque surface on glass, as a selected segment.
  final Color plane;

  /// The background of the top bar on a phone. It fades out at the bottom.
  final Color topFrost;

  /// The bar at the bottom, over the blurred page.
  final Color bar;

  /// The colour to which the page fades below the bar at the bottom.
  final Color barFade;

  /// A background for a side column of your own, without blur. Frosted's
  /// sidebar uses [FrostedMaterial.bar] instead.
  final Color sidebar;

  /// The line along the sidebar.
  final Color sidebarEdge;

  /// The background of the selected item in the sidebar.
  final Color navCurrent;

  /// A sheet at the top. It runs to [sheetBottom].
  final Color sheetTop;

  /// A sheet at the bottom.
  final Color sheetBottom;

  /// The line round a sheet.
  final Color sheetEdge;

  /// The handle of a sheet on a phone.
  final Color grabber;

  /// The background of a menu.
  final Color menu;

  /// The line round a menu.
  final Color menuEdge;

  /// The track of a bar with several colours.
  final Color track;

  /// The thin line round that track.
  final Color trackEdge;

  /// The gradient of the line along the top of a large card. It fades out at
  /// both ends.
  LinearGradient get spectrumRim => RawLinearGradient(
    colors: [
      spectrumStops[0].withValues(alpha: 0),
      spectrumStops[0],
      spectrumStops[1],
      spectrumStops[2],
      spectrumStops[3],
      spectrumStops[4].withValues(alpha: 0),
    ],
    stops: const [0.04, 0.18, 0.38, 0.56, 0.76, 0.96],
  );

  /// The gradient of a sheet, from [sheetTop] to [sheetBottom].
  LinearGradient get sheetGradient => RawLinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [sheetTop, sheetBottom],
  );

  /// A copy with the given values.
  FrostedGlassColors copyWith({
    Color? fill,
    Color? fillHigh,
    Color? edge,
    Color? rim,
    List<Color>? spectrumStops,
    Color? tint,
    Color? well,
    Color? wellEdge,
    Color? plane,
    Color? topFrost,
    Color? bar,
    Color? barFade,
    Color? sidebar,
    Color? sidebarEdge,
    Color? navCurrent,
    Color? sheetTop,
    Color? sheetBottom,
    Color? sheetEdge,
    Color? grabber,
    Color? menu,
    Color? menuEdge,
    Color? track,
    Color? trackEdge,
  }) => FrostedGlassColors(
    fill: fill ?? this.fill,
    fillHigh: fillHigh ?? this.fillHigh,
    edge: edge ?? this.edge,
    rim: rim ?? this.rim,
    spectrumStops: spectrumStops ?? this.spectrumStops,
    tint: tint ?? this.tint,
    well: well ?? this.well,
    wellEdge: wellEdge ?? this.wellEdge,
    plane: plane ?? this.plane,
    topFrost: topFrost ?? this.topFrost,
    bar: bar ?? this.bar,
    barFade: barFade ?? this.barFade,
    sidebar: sidebar ?? this.sidebar,
    sidebarEdge: sidebarEdge ?? this.sidebarEdge,
    navCurrent: navCurrent ?? this.navCurrent,
    sheetTop: sheetTop ?? this.sheetTop,
    sheetBottom: sheetBottom ?? this.sheetBottom,
    sheetEdge: sheetEdge ?? this.sheetEdge,
    grabber: grabber ?? this.grabber,
    menu: menu ?? this.menu,
    menuEdge: menuEdge ?? this.menuEdge,
    track: track ?? this.track,
    trackEdge: trackEdge ?? this.trackEdge,
  );

  /// Between [a] and [b].
  static FrostedGlassColors lerp(
    FrostedGlassColors a,
    FrostedGlassColors b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedGlassColors(
      fill: Color.lerp(a.fill, b.fill, t)!,
      fillHigh: Color.lerp(a.fillHigh, b.fillHigh, t)!,
      edge: Color.lerp(a.edge, b.edge, t)!,
      rim: Color.lerp(a.rim, b.rim, t)!,
      spectrumStops: _lerpColors(a.spectrumStops, b.spectrumStops, t),
      tint: Color.lerp(a.tint, b.tint, t)!,
      well: Color.lerp(a.well, b.well, t)!,
      wellEdge: Color.lerp(a.wellEdge, b.wellEdge, t)!,
      plane: Color.lerp(a.plane, b.plane, t)!,
      topFrost: Color.lerp(a.topFrost, b.topFrost, t)!,
      bar: Color.lerp(a.bar, b.bar, t)!,
      barFade: Color.lerp(a.barFade, b.barFade, t)!,
      sidebar: Color.lerp(a.sidebar, b.sidebar, t)!,
      sidebarEdge: Color.lerp(a.sidebarEdge, b.sidebarEdge, t)!,
      navCurrent: Color.lerp(a.navCurrent, b.navCurrent, t)!,
      sheetTop: Color.lerp(a.sheetTop, b.sheetTop, t)!,
      sheetBottom: Color.lerp(a.sheetBottom, b.sheetBottom, t)!,
      sheetEdge: Color.lerp(a.sheetEdge, b.sheetEdge, t)!,
      grabber: Color.lerp(a.grabber, b.grabber, t)!,
      menu: Color.lerp(a.menu, b.menu, t)!,
      menuEdge: Color.lerp(a.menuEdge, b.menuEdge, t)!,
      track: Color.lerp(a.track, b.track, t)!,
      trackEdge: Color.lerp(a.trackEdge, b.trackEdge, t)!,
    );
  }

  List<Object?> get _values => [
    fill,
    fillHigh,
    edge,
    rim,
    spectrumStops,
    tint,
    well,
    wellEdge,
    plane,
    topFrost,
    bar,
    barFade,
    sidebar,
    sidebarEdge,
    navCurrent,
    sheetTop,
    sheetBottom,
    sheetEdge,
    grabber,
    menu,
    menuEdge,
    track,
    trackEdge,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedGlassColors && _deepEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values.map(_deepHash));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('fillHigh', fillHigh))
      ..add(ColorProperty('edge', edge))
      ..add(ColorProperty('rim', rim))
      ..add(IterableProperty<Color>('spectrumStops', spectrumStops))
      ..add(ColorProperty('tint', tint))
      ..add(ColorProperty('well', well))
      ..add(ColorProperty('wellEdge', wellEdge))
      ..add(ColorProperty('plane', plane))
      ..add(ColorProperty('topFrost', topFrost))
      ..add(ColorProperty('bar', bar))
      ..add(ColorProperty('barFade', barFade))
      ..add(ColorProperty('sidebar', sidebar))
      ..add(ColorProperty('sidebarEdge', sidebarEdge))
      ..add(ColorProperty('navCurrent', navCurrent))
      ..add(ColorProperty('sheetTop', sheetTop))
      ..add(ColorProperty('sheetBottom', sheetBottom))
      ..add(ColorProperty('sheetEdge', sheetEdge))
      ..add(ColorProperty('grabber', grabber))
      ..add(ColorProperty('menu', menu))
      ..add(ColorProperty('menuEdge', menuEdge))
      ..add(ColorProperty('track', track))
      ..add(ColorProperty('trackEdge', trackEdge));
  }
}

/// The colours of a pale credit card and of an avatar.
///
/// Change single ones with [copyWith], and give the result to
/// [FrostedThemeData.copyWith].
@immutable
class FrostedPearlColors with Diagnosticable {
  /// Colours of the card and the avatar by their names.
  const FrostedPearlColors({
    required this.from,
    required this.to,
    required this.blush,
    required this.rim,
    required this.glow,
    required this.text,
    required this.textSecondary,
    required this.usageFrom,
    required this.usageTo,
    required this.usageTrack,
    required this.avatar,
  });

  /// The first colour of the card. It runs to [to].
  final Color from;

  /// The last colour of the card.
  final Color to;

  /// The tint in the rings on the card.
  final Color blush;

  /// The five colours of the line round the card.
  final List<Color> rim;

  /// The three colours of the glow below the card.
  final List<Color> glow;

  /// The text on the card.
  final Color text;

  /// Secondary text on the card.
  final Color textSecondary;

  /// The first colour of the bar for how much of the credit is used. It runs to
  /// [usageTo].
  final Color usageFrom;

  /// The last colour of that bar.
  final Color usageTo;

  /// The track of that bar.
  final Color usageTrack;

  /// The three colours of an avatar, from the top left to the bottom right.
  final List<Color> avatar;

  /// The gradient of the card.
  LinearGradient get base => RawLinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [from, to],
  );

  /// The gradient of the line round the card.
  LinearGradient get rimGradient => RawLinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: rim,
    stops: const [0, 0.35, 0.6, 0.82, 1],
  );

  /// The gradient of an avatar.
  LinearGradient get avatarGradient => RawLinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: avatar,
    stops: const [0, 0.55, 1],
  );

  /// The gradient of the bar for how much of the credit is used.
  LinearGradient get usage => RawLinearGradient(colors: [usageFrom, usageTo]);

  /// A copy with the given values.
  FrostedPearlColors copyWith({
    Color? from,
    Color? to,
    Color? blush,
    List<Color>? rim,
    List<Color>? glow,
    Color? text,
    Color? textSecondary,
    Color? usageFrom,
    Color? usageTo,
    Color? usageTrack,
    List<Color>? avatar,
  }) => FrostedPearlColors(
    from: from ?? this.from,
    to: to ?? this.to,
    blush: blush ?? this.blush,
    rim: rim ?? this.rim,
    glow: glow ?? this.glow,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    usageFrom: usageFrom ?? this.usageFrom,
    usageTo: usageTo ?? this.usageTo,
    usageTrack: usageTrack ?? this.usageTrack,
    avatar: avatar ?? this.avatar,
  );

  /// Between [a] and [b].
  static FrostedPearlColors lerp(
    FrostedPearlColors a,
    FrostedPearlColors b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedPearlColors(
      from: Color.lerp(a.from, b.from, t)!,
      to: Color.lerp(a.to, b.to, t)!,
      blush: Color.lerp(a.blush, b.blush, t)!,
      rim: _lerpColors(a.rim, b.rim, t),
      glow: _lerpColors(a.glow, b.glow, t),
      text: Color.lerp(a.text, b.text, t)!,
      textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
      usageFrom: Color.lerp(a.usageFrom, b.usageFrom, t)!,
      usageTo: Color.lerp(a.usageTo, b.usageTo, t)!,
      usageTrack: Color.lerp(a.usageTrack, b.usageTrack, t)!,
      avatar: _lerpColors(a.avatar, b.avatar, t),
    );
  }

  List<Object?> get _values => [
    from,
    to,
    blush,
    rim,
    glow,
    text,
    textSecondary,
    usageFrom,
    usageTo,
    usageTrack,
    avatar,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedPearlColors && _deepEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values.map(_deepHash));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('from', from))
      ..add(ColorProperty('to', to))
      ..add(ColorProperty('blush', blush))
      ..add(IterableProperty<Color>('rim', rim))
      ..add(IterableProperty<Color>('glow', glow))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('textSecondary', textSecondary))
      ..add(ColorProperty('usageFrom', usageFrom))
      ..add(ColorProperty('usageTo', usageTo))
      ..add(ColorProperty('usageTrack', usageTrack))
      ..add(IterableProperty<Color>('avatar', avatar));
  }
}

/// The colours of a toast.
///
/// Change single ones with [copyWith], and give the result to
/// [FrostedThemeData.copyWith].
@immutable
class FrostedToastColors with Diagnosticable {
  /// Colours of a toast by their names.
  const FrostedToastColors({
    required this.top,
    required this.bottom,
    required this.text,
    required this.sheen,
    required this.mark,
    required this.onMark,
    required this.action,
  });

  /// The toast at the top. It runs to [bottom].
  final Color top;

  /// The toast at the bottom.
  final Color bottom;

  /// The text.
  final Color text;

  /// The light line at the top.
  final Color sheen;

  /// The background of the icon.
  final Color mark;

  /// The icon.
  final Color onMark;

  /// The background of the button.
  final Color action;

  /// The gradient of a toast.
  LinearGradient get slab => RawLinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [top, bottom],
  );

  /// A copy with the given values.
  FrostedToastColors copyWith({
    Color? top,
    Color? bottom,
    Color? text,
    Color? sheen,
    Color? mark,
    Color? onMark,
    Color? action,
  }) => FrostedToastColors(
    top: top ?? this.top,
    bottom: bottom ?? this.bottom,
    text: text ?? this.text,
    sheen: sheen ?? this.sheen,
    mark: mark ?? this.mark,
    onMark: onMark ?? this.onMark,
    action: action ?? this.action,
  );

  /// Between [a] and [b].
  static FrostedToastColors lerp(
    FrostedToastColors a,
    FrostedToastColors b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedToastColors(
      top: Color.lerp(a.top, b.top, t)!,
      bottom: Color.lerp(a.bottom, b.bottom, t)!,
      text: Color.lerp(a.text, b.text, t)!,
      sheen: Color.lerp(a.sheen, b.sheen, t)!,
      mark: Color.lerp(a.mark, b.mark, t)!,
      onMark: Color.lerp(a.onMark, b.onMark, t)!,
      action: Color.lerp(a.action, b.action, t)!,
    );
  }

  List<Object?> get _values => [top, bottom, text, sheen, mark, onMark, action];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedToastColors && _deepEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values.map(_deepHash));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('top', top))
      ..add(ColorProperty('bottom', bottom))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('sheen', sheen))
      ..add(ColorProperty('mark', mark))
      ..add(ColorProperty('onMark', onMark))
      ..add(ColorProperty('action', action));
  }
}

/// Gives a theme to the Frosted widgets below it, as Material's `Theme` does.
/// Read it with [FrostedTheme.of] or `context.frostedTheme`.
///
/// Put it in the `builder` of your app, above the navigator, so that every page
/// has it. Another one further down changes the theme there.
///
/// It also sets the text style, the icon colour, the scrollbar and the colours
/// of the cursor and the selection. Material's own theme stays as it is.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => FrostedTheme(
///     data: FrostedThemeData.opal(),
///     child: child!,
///   ),
///   home: home,
/// )
/// ```
class FrostedTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const FrostedTheme({
    super.key,
    required this.data,
    this.darkData,
    this.lightData,
    required this.child,
  });

  /// The theme.
  final FrostedThemeData data;

  /// The dark theme, for the controls on a full-screen picture or video; null
  /// uses [FrostedThemeData.darkTwin].
  final FrostedThemeData? darkData;

  /// The light theme, whose text colours are for text on a light backdrop in
  /// dark mode ([FrostedPageForeground]); null uses
  /// [FrostedThemeData.lightTwin].
  final FrostedThemeData? lightData;

  /// The widgets that use it.
  final Widget child;

  /// The theme at [context]. Without a [FrostedTheme] it is Opal, light or dark
  /// as the platform.
  ///
  /// Its text colours are for text on glass. For text directly on the page use
  /// [pageOf].
  static FrostedThemeData of(BuildContext context) =>
      maybeOf(context) ??
      FrostedThemeData._preset(
        'opal',
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light,
      );

  /// The theme at [context], or null without a [FrostedTheme].
  static FrostedThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FrostedScope>()?.theme.data;

  /// The theme for text directly on the page, such as a heading of your own.
  ///
  /// It differs from [of] only over a backdrop that needs the text colours of
  /// the other brightness, as a night sky in light mode. Text on a card uses
  /// [of].
  ///
  /// ```dart
  /// Text('Recent', style: FrostedTheme.pageOf(context).textTheme.titleMedium)
  /// ```
  static FrostedThemeData pageOf(BuildContext context) =>
      FrostedPageForegroundScope._over(context, of(context));

  /// The dark theme at [context].
  static FrostedThemeData darkOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_FrostedScope>()
        ?.theme;
    if (scope == null) return of(context).darkTwin;
    // An app that is always light may give its light theme for both.
    return switch (scope.darkData) {
      final given? when given.isDark => given,
      _ => scope.data.darkTwin,
    };
  }

  /// The light theme at [context].
  static FrostedThemeData lightOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_FrostedScope>()
        ?.theme;
    if (scope == null) return of(context).lightTwin;
    return switch (scope.lightData) {
      final given? when !given.isDark => given,
      _ => scope.data.lightTwin,
    };
  }

  @override
  Widget build(BuildContext context) => _FrostedScope(
    theme: this,
    child: _FrostedInstall(data: data, child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<FrostedThemeData>('data', data))
      ..add(
        DiagnosticsProperty<FrostedThemeData>(
          'darkData',
          darkData,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedThemeData>(
          'lightData',
          lightData,
          defaultValue: null,
        ),
      );
  }
}

/// The [FrostedTheme] for the widgets below, which [InheritedTheme.capture]
/// takes along to a route or an overlay.
class _FrostedScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _FrostedScope({required this.theme, required super.child});

  final FrostedTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) => FrostedTheme(
    data: theme.data,
    darkData: theme.darkData,
    lightData: theme.lightData,
    child: child,
  );

  @override
  bool updateShouldNotify(_FrostedScope oldWidget) =>
      theme.data != oldWidget.theme.data ||
      theme.darkData != oldWidget.theme.darkData ||
      theme.lightData != oldWidget.theme.lightData;
}

/// What [FrostedPageForeground] tells the widgets below it: the theme, the same
/// theme in text colours for the backdrop, and whether they are directly on the
/// backdrop. For Frosted's own components.
class FrostedPageForegroundScope extends InheritedWidget {
  const FrostedPageForegroundScope._({
    required this.base,
    required this.page,
    required this.background,
    required this.on,
    required super.child,
  });

  /// The theme.
  final FrostedThemeData base;

  /// The colour of the backdrop: its own, the middle of the night sky, or a
  /// grey as light as the picture.
  final Color background;

  /// [base] in text colours for the backdrop.
  final FrostedThemeData page;

  /// Whether the widgets here are directly on the backdrop.
  final bool on;

  /// Shows [child] with the text colours of [other] directly on the backdrop,
  /// and with those of [base] on any surface.
  static Widget pageOf(
    BuildContext context, {
    required FrostedThemeData base,
    required FrostedThemeData other,
    required Color background,
    required Widget child,
  }) {
    final page = base._pagedAs(other);
    final words = DefaultTextStyle.of(context);
    final glyphs = IconTheme.of(context);
    return FrostedPageForegroundScope._(
      base: base,
      page: page,
      background: background,
      on: true,
      child: _defaults(
        words,
        glyphs,
        (c) => _swap(c, base, page),
        IconTheme(
          key: _glyphsKey,
          data: glyphs.copyWith(
            color: glyphs.color == null
                ? null
                : _swap(glyphs.color!, base, page),
          ),
          child: child,
        ),
        key: _wordsKey,
      ),
    );
  }

  static const Key _wordsKey = ValueKey<String>('frosted page words');
  static const Key _glyphsKey = ValueKey<String>('frosted page glyphs');

  static Widget _defaults(
    DefaultTextStyle words,
    IconThemeData glyphs,
    Color Function(Color) ink,
    Widget child, {
    Key? key,
  }) {
    final color = words.style.color;
    return DefaultTextStyle(
      key: key,
      style: words.style.copyWith(color: color == null ? null : ink(color)),
      textAlign: words.textAlign,
      softWrap: words.softWrap,
      overflow: words.overflow,
      maxLines: words.maxLines,
      textWidthBasis: words.textWidthBasis,
      textHeightBehavior: words.textHeightBehavior,
      child: child,
    );
  }

  /// Shows [child] with the text colours of [base], below a page that has
  /// others.
  static Widget own({required FrostedThemeData base, required Widget child}) =>
      FrostedPageForegroundScope._(
        base: base,
        page: base,
        background: base.colorScheme.background,
        on: false,
        child: child,
      );

  /// The one at [context], or null.
  static FrostedPageForegroundScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedPageForegroundScope>();

  static FrostedThemeData _over(BuildContext context, FrostedThemeData data) {
    final scope = maybeOf(context);
    return scope != null && scope.on && identical(scope.base, data)
        ? scope.page
        : data;
  }

  /// Shows [child] with the theme's own text colours, for what is on a surface.
  /// Without a page that has others it changes nothing.
  static Widget onFill(BuildContext context, Widget child) {
    final scope = maybeOf(context);
    if (scope == null || !scope.on) return child;
    Color back(Color c) => _swap(c, scope.page, scope.base);
    var out = child;
    final glyphs = context
        .getElementForInheritedWidgetOfExactType<IconTheme>()
        ?.widget;
    if (glyphs is IconTheme && glyphs.key == _glyphsKey) {
      final color = glyphs.data.color;
      out = IconTheme(
        data: glyphs.data.copyWith(color: color == null ? null : back(color)),
        child: out,
      );
    }
    final words = context
        .getElementForInheritedWidgetOfExactType<DefaultTextStyle>()
        ?.widget;
    if (words is DefaultTextStyle && words.key == _wordsKey) {
      out = _defaults(words, IconTheme.of(context), back, out);
    }
    return FrostedPageForegroundScope._(
      base: scope.base,
      page: scope.page,
      background: scope.background,
      on: false,
      child: out,
    );
  }

  /// The [hue] for a widget at [context]: that of the other brightness when the
  /// widget is directly on a backdrop that needs it.
  static FrostedHue hueOf(BuildContext context, FrostedHue hue) {
    final scope = maybeOf(context);
    if (scope == null || !scope.on) return hue;
    final from = _hueList(scope.base.hues);
    final to = _hueList(scope.page.hues);
    for (var i = 0; i < from.length; i++) {
      if (identical(from[i], hue) || from[i] == hue) return to[i];
    }
    return hue;
  }

  static List<FrostedHue> _hueList(FrostedHues h) => [
    h.periwinkle,
    h.orchid,
    h.coral,
    h.apricot,
    h.lemon,
    h.mint,
    h.teal,
    h.sky,
    h.cyan,
    h.seafoam,
    h.sunset,
    h.lagoon,
    h.azure,
    h.lime,
    h.emerald,
    h.slate,
    h.turquoise,
    h.lavender,
    h.iris,
    h.silver,
  ];

  /// Whether text on a surface of [fill] and [gradients] is easier to read in
  /// the theme's own text colour than in the page's.
  bool carries(Color? fill, List<Gradient> gradients, {Color? tint}) {
    if (fill == null && gradients.isEmpty && tint == null) return false;
    var under = background;
    if (fill != null) under = Color.alphaBlend(fill, under);
    for (final g in gradients) {
      if (g.colors.isEmpty) continue;
      var (a, r, gr, b) = (0.0, 0.0, 0.0, 0.0);
      for (final c in g.colors) {
        a += c.a;
        r += c.r;
        gr += c.g;
        b += c.b;
      }
      final n = g.colors.length;
      under = Color.alphaBlend(
        Color.from(alpha: a / n, red: r / n, green: gr / n, blue: b / n),
        under,
      );
    }
    if (tint != null) under = Color.alphaBlend(tint, under);
    return FrostedThemeData.contrast(base.colorScheme.textPrimary, under) >=
        FrostedThemeData.contrast(page.colorScheme.textPrimary, under);
  }

  /// The [style] with the text colour for [context].
  static TextStyle reink(BuildContext context, TextStyle style) {
    final color = style.color;
    if (color == null) return style;
    final to = reinkColor(context, color);
    return to == color ? style : style.copyWith(color: to);
  }

  /// The [color] for an icon or a mark at [context].
  static Color reinkColor(BuildContext context, Color color) {
    final scope = maybeOf(context);
    if (scope == null || !scope.on) return color;
    return _swap(color, scope.base, scope.page);
  }

  /// The [color] of [to] for the same use as [color] has in [from].
  static Color _swap(Color color, FrostedThemeData from, FrostedThemeData to) {
    if (identical(from, to)) return color;
    final (f, t) = (from.colorScheme, to.colorScheme);
    for (final (a, b) in [
      (f.textPrimary, t.textPrimary),
      (f.textSecondary, t.textSecondary),
      (f.textTertiary, t.textTertiary),
      (f.accentText, t.accentText),
      (f.moneyIn, t.moneyIn),
      (f.over, t.over),
      (f.cold, t.cold),
      (f.warning, t.warning),
    ]) {
      if (color == a) return b;
    }
    // The chosen plate's word, where the plate stands in the page's ink.
    if (color == from.onChosen) return t.textPrimary;
    return color;
  }

  @override
  bool updateShouldNotify(FrostedPageForegroundScope oldWidget) =>
      !identical(base, oldWidget.base) ||
      !identical(page, oldWidget.page) ||
      background != oldWidget.background ||
      on != oldWidget.on;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'on',
          value: on,
          ifTrue: 'on the page',
          ifFalse: 'on a fill',
        ),
      )
      ..add(DiagnosticsProperty<FrostedThemeData>('base', base))
      ..add(DiagnosticsProperty<FrostedThemeData>('page', page))
      ..add(ColorProperty('background', background));
  }
}

class _FrostedInstall extends StatelessWidget {
  const _FrostedInstall({required this.data, required this.child});

  final FrostedThemeData data;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    var under = child;
    // Frosted's floors, unless the app declared its own.
    // What is made for a finger is as large to press with a mouse.
    final targets = RawTapTargets.maybeOf(context);
    final tall = data.device == FrostedDevice.mobile;
    if (targets == null || tall) {
      final own = targets ?? data.tapTargetsAtDensity;
      under = RawTapTargetScope(
        targets: tall ? own.copyWith(pointer: own.touch) : own,
        child: under,
      );
    }
    // The theme's faces, so every label centres its capitals by its own
    // face's cap height (ui_core's RawCapCenter); an app's scope below wins.
    under = RawTypefaceScope(
      typefaces: [data.typeface, data.displayTypeface],
      child: under,
    );
    // Frosted's 2-pt grid (iOS's values are 2-pt steps), unless the app
    // declared its own: ui_core's spacing check reads it.
    if (RawSpacing.maybeOf(context) == null) {
      under = RawSpacingScope(spacing: const RawSpacing(grid: 2), child: under);
    }
    return DefaultSelectionStyle(
      cursorColor: data.colorScheme.accent,
      selectionColor: data.colorScheme.accent.withValues(alpha: 0.3),
      child: ScrollConfiguration(
        behavior: FrostedScrollBehavior(
          thumb: data.colorScheme.textTertiary.withValues(alpha: .45),
          parent: ScrollConfiguration.of(context),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: data.colorScheme.textPrimary, size: 24),
          child: DefaultTextStyle.merge(
            style: data.textTheme.titleMedium,
            child: under,
          ),
        ),
      ),
    );
  }
}

/// Changes to a new theme with an animation of [duration], as Material's
/// `AnimatedTheme`.
///
/// ```dart
/// AnimatedFrostedTheme(
///   data: FrostedThemeData.opal(dark ? Brightness.dark : Brightness.light),
///   child: page,
/// )
/// ```
class AnimatedFrostedTheme extends ImplicitlyAnimatedWidget {
  /// Changes the theme of [child] to [data] with an animation.
  const AnimatedFrostedTheme({
    super.key,
    required this.data,
    this.darkData,
    this.lightData,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to change to.
  final FrostedThemeData data;

  /// The dark theme, as in [FrostedTheme.darkData].
  final FrostedThemeData? darkData;

  /// The light theme, as in [FrostedTheme.lightData].
  final FrostedThemeData? lightData;

  /// The widgets that use it.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedFrostedTheme> createState() =>
      _AnimatedFrostedThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<FrostedThemeData>('data', data));
  }
}

class _AnimatedFrostedThemeState
    extends AnimatedWidgetBaseState<AnimatedFrostedTheme> {
  FrostedThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => FrostedThemeDataTween(begin: value as FrostedThemeData),
    ) as FrostedThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) => FrostedTheme(
    data: _data!.evaluate(animation),
    darkData: widget.darkData,
    lightData: widget.lightData,
    child: widget.child,
  );
}

/// A tween between two themes, with [FrostedThemeData.lerp].
class FrostedThemeDataTween extends Tween<FrostedThemeData> {
  /// A tween from [begin] to [end].
  FrostedThemeDataTween({super.begin, super.end});

  @override
  FrostedThemeData lerp(double t) => begin!.lerp(end, t);
}

/// How lists scroll in Frosted: with a thin scrollbar on a desktop and the
/// stretch effect on Android. All else comes from [parent]. [FrostedTheme] sets
/// it.
class FrostedScrollBehavior extends ScrollBehavior {
  /// A scroll behaviour with a scrollbar in the colour [thumb].
  const FrostedScrollBehavior({
    required this.thumb,
    this.parent = const ScrollBehavior(),
  });

  /// The colour of the scrollbar.
  final Color thumb;

  /// The behaviour for all that this one doesn't change.
  final ScrollBehavior parent;

  @override
  Set<PointerDeviceKind> get dragDevices => parent.dragDevices;

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers =>
      parent.pointerAxisModifiers;

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      parent.getPlatform(context);

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      parent.getScrollPhysics(context);

  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      parent.velocityTrackerBuilder(context);

  @override
  MultitouchDragStrategy getMultitouchDragStrategy(BuildContext context) =>
      parent.getMultitouchDragStrategy(context);

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => RawScrollbar(
      controller: details.controller,
      thumbColor: thumb,
      thickness: 6,
      radius: const Radius.circular(3),
      child: child,
    ),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.android => FrostedStretch(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    ),
    _ => child,
  };

  @override
  bool shouldNotify(FrostedScrollBehavior oldDelegate) =>
      oldDelegate.thumb != thumb ||
      oldDelegate.parent.runtimeType != parent.runtimeType ||
      parent.shouldNotify(oldDelegate.parent);
}

/// Reads the theme from a `BuildContext`.
extension FrostedThemeContext on BuildContext {
  /// The theme at this context, as [FrostedTheme.of].
  FrostedThemeData get frostedTheme => FrostedTheme.of(this);
}

/// Changes to a text style of the theme.
extension FrostedTextStyle on TextStyle {
  /// This style in another [color].
  TextStyle c(Color color) => copyWith(color: color);

  /// This style in the weight 400.
  TextStyle get regular => _weighed(400);

  /// This style in the weight 500.
  TextStyle get medium => _weighed(500);

  /// This style in the weight 600, the strongest that Frosted uses.
  TextStyle get semibold => _weighed(600);

  /// This style with all digits of equal width, so that numbers line up.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// This style in the font of titles and numbers.
  TextStyle get display => _faced(FrostedThemeData.displayFontFamily);

  /// This style in the font of all other text.
  TextStyle get text => _faced(FrostedThemeData.textFontFamily);

  /// This style with lines [px] high.
  TextStyle line(double px) => copyWith(height: px / fontSize!);

  /// This style with [em] times its size between the letters.
  TextStyle tracked(double em) => copyWith(letterSpacing: em * fontSize!);

  /// This style in the size [px], with the line height as before and the
  /// optical size that fits.
  TextStyle at(double px) => copyWith(
    fontSize: px,
    height: height == null ? null : height! * fontSize! / px,
    letterSpacing: letterSpacing == null
        ? null
        : letterSpacing! * px / fontSize!,
    fontVariations: _variations(fontVariations, size: px),
  );

  TextStyle _weighed(int weight) => copyWith(
    fontWeight: FontWeight(weight),
    fontVariations: _variations(fontVariations, weight: weight.toDouble()),
  );

  TextStyle _faced(String face) => copyWith(
    fontFamily: face,
    // The text face first, then whatever the style fell back on (the
    // theme's [FrostedThemeData.fontFamilyFallback]).
    fontFamilyFallback: [
      FrostedThemeData.textFontFamily,
      ...?fontFamilyFallback?.where(
        (f) => f != FrostedThemeData.textFontFamily,
      ),
    ],
    fontVariations: _variations(fontVariations, size: fontSize, face: face),
  );

  /// The [variations] of the font with this weight and optical size.
  List<FontVariation>? _variations(
    List<FontVariation>? variations, {
    double? weight,
    double? size,
    String? face,
  }) {
    if (variations == null) return null;
    final display = (face ?? fontFamily) == FrostedThemeData.displayFontFamily;
    return [
      for (final v in variations)
        switch (v.axis) {
          'wght' when weight != null => FontVariation.weight(weight),
          'opsz' when size != null => FontVariation.opticalSize(
            display ? size.clamp(12.0, 96.0) : size.clamp(9.0, 40.0),
          ),
          _ => v,
        },
    ];
  }
}

/// The colours of Opal in light mode, by the names they have in the drawing.
///
/// [surface] is a glass card as it looks on the page, but opaque, for places
/// where glass can't be drawn. The accent colour is the text colour: a button,
/// a selected chip and a pressed option are dark with white text.
abstract final class _Source {
  static const Color canvas = Color(0xFFF3F3F7);
  static const Color surface = Color(0xFFFAFAFC);
  static const Color surfaceAlt = Color(0xFFF0F0F3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color glass = Color(0x9EFFFFFF);
  static const Color glassHi = Color(0xC7FFFFFF);
  static const Color ink = Color(0xFF15151D);
  static const Color ink2 = Color(0xFF474853);
  static const Color ink3 = Color(0xFF474853);
  static const Color inkDeep = Color(0xFF15152D);
  static const Color line = Color(0x1215152D);
  static const Color wash = Color(0x0B15152D);

  /// The light line round a card: white at 85%.
  static const Color litEdge = Color(0xD9FFFFFF);
  static const Color borderStrong = Color(0x2415152D);
  static const Color rim = Color(0xE6FFFFFF);
  static const Color well = Color(0xD1FFFFFF);
  static const Color moneyIn = Color(0xFF1E5337);
  static const Color moneyInTint = Color(0x2140A874);
  static const Color over = Color(0xFF7F2D30);
  static const Color overTint = Color(0x1FE26260);
  static const Color warn = Color(0xFF684415);
  static const Color warnTint = Color(0x33ECAA50);
  static const Color cold = Color(0xFF1D4E80);
  static const Color pearlInkQuiet = Color(0xFF474853);
  static const Color controlEdge = Color(0xFF5B6069);
  // Each hue's ink, and the quieter words on its pane (a share's, a note's),
  // as the look settles them on its tints, in the order of FrostedHues.
  static const List<(Color, Color?, Color?)> hueInks = [
    (Color(0xFF473F87), Color(0xB820145E), Color(0xCC2E246C)), // periwinkle
    (Color(0xFF6C336E), Color(0xB8420A47), Color(0xCC511A55)), // orchid
    (Color(0xFF7D3133), Color(0xB84D0D12), Color(0xCC5F1A1E)), // coral
    (Color(0xFF6E4419), Color(0xB83A1D00), Color(0xCC4F2B02)), // apricot
    (Color(0xFF664F0C), Color(0xB8322500), Color(0xCC463400)), // lemon
    (Color(0xFF23583F), Color(0xB8002B1A), Color(0xCC013D27)), // mint
    (Color(0xFF11555E), Color(0xB800282E), Color(0xCC003A41)), // teal
    (Color(0xFF1D4D7F), Color(0xB8002344), Color(0xCC00335F)), // sky
    (Color(0xFF0F5179), Color(0xB800253D), Color(0xCC003655)), // cyan
    (Color(0xFF13584F), Color(0xB8002A25), Color(0xCC003C35)), // seafoam
    (Color(0xFF7E392F), Color(0xB84C130C), Color(0xCC5E2119)), // sunset
    (Color(0xFF304B83), Color(0xB8002155), Color(0xCC113067)), // lagoon
    (Color(0xFF0F5179), Color(0xB800253D), Color(0xCC003655)), // azure
    (Color(0xFF345934), Color(0xB8082D0D), Color(0xCC193D1C)), // lime
    (Color(0xFF225238), Color(0xB8002816), Color(0xCC043922)), // emerald
    (Color(0xFF484953), Color(0xB81E1F28), Color(0xCC2D2E38)), // slate
    (Color(0xFF165268), Color(0xB8002734), Color(0xCC003849)), // turquoise
    (Color(0xFF494587), Color(0xB81F195B), Color(0xCC2E296A)), // lavender
    (Color(0xFF494589), Color(0xB81F195E), Color(0xCC2E296D)), // iris
    (Color(0xFF474852), Color(0xB81D1E27), Color(0xCC2C2E37)), // silver
  ];
  static const Color coldTint = Color(0x2978AAE6);
  static const Color coldEdge = Color(0x5778AAE6);
  static const Color inkTop = Color(0xFF2A2935);
  static const Color inkBottom = Color(0xFF15151D);
  static const Color inkSheen = Color(0x24FFFFFF);
  static const Color ringOuter = Color(0xB315151D);
  static const Color scrim = Color(0x4D1E1C32);
  static const Color topFrost = Color(0x80F3F3F7);
  static const Color barFill = Color(0xBDFFFFFF);
  static const Color sideFill = Color(0x80FFFFFF);
  static const Color navCurrent = Color(0xCCFFFFFF);
  static const Color sheetTop = Color(0xFFFFFFFF);
  static const Color sheetBottom = Color(0xFFF8F8FB);
  static const Color sheetEdge = Color(0x0D15152D);
  static const Color grabber = Color(0x2415152D);
  static const Color menuFill = Color(0xFFFDFDFE);
  static const Color menuEdge = Color(0x0F15152D);
  static const Color toastTop = Color(0xFF2A2935);
  static const Color toastBottom = Color(0xFF1B1A25);
  static const Color toastSheen = Color(0x1AFFFFFF);
  static const Color toastMarkFill = Color(0x336FCB98);
  static const Color toastMarkInk = Color(0xFF8FDDB0);
  static const Color toastAction = Color(0x1FFFFFFF);
  static const Color unreadDot = Color(0xFFE2707A);
  static const Color trackFill = Color(0xEBFFFFFF);
  static const Color trackEdge = Color(0x0A15152D);
  static const Color meterTrack = Color(0xB3FFFFFF);
  static const Color paceTick = Color(0xC715151D);
  static const Color paceRing = Color(0xEBFFFFFF);
  static const Color toggleTrack = Color(0x2115152D);
  static const Color liftShade = Color(0x422A2464);
  static const Color barShade = Color(0x5C2A2464);
  static const Color sheetShade = Color(0x662A2464);
  static const Color toastShade = Color(0xB315151D);
  static const Color actShade = Color(0xB315151D);
  static const Color raisedShade = Color(0x2E2A2464);
  static const Color pearlShade = Color(0x663C3082);
  static const Color ticketShade = Color(0x73342972);
  static const Color lightLilac = Color(0xFFC2BBF4);
  static const Color lightRose = Color(0xFFF3BFD8);
  static const Color lightPeach = Color(0xFFF5D6B4);
  static const List<Color> rimStops = [
    Color(0xFFA9AEF0),
    Color(0xFFE2A6CF),
    Color(0xFFF2B79D),
    Color(0xFF9FD8B4),
    Color(0xFF7EBEF0),
  ];
  static const Color pearlFrom = Color(0xEBEAE7FC);
  static const Color pearlTo = Color(0xDBF6F3FC);
  static const Color pearlBlush = Color(0x8CF4C4DE);
  static const List<Color> pearlRim = [
    Color(0xFFFFFFFF),
    Color(0xFFF2F2F2),
    Color(0xFFE8E8E8),
    Color(0xFFF2F2F2),
    Color(0xFFFFFFFF),
  ];
  static const List<Color> pearlGlow = [
    Color(0xFFC7C1F6),
    Color(0xFFF2C2DA),
    Color(0xFFF6DABA),
  ];
  static const Color utilFrom = Color(0xFF8D96EB);
  static const Color utilTo = Color(0xFFD486C5);
  static const Color utilTrack = Color(0x1415152D);
  static const List<Color> avatarStops = [
    Color(0xFFE6E2FB),
    Color(0xFFF8E1EC),
    Color(0xFFFBEBD9),
  ];
  static const FrostedChartColors charts = FrostedChartColors(
    line: [Color(0xFF747BD9), Color(0xFFA968BC), Color(0xFFD76A88)],
    grid: Color(0x1215152D),
    areaFrom: Color(0x298F86E0),
    areaTo: Color(0x008F86E0),
    label: Color(0xFF5E5BB8),
    pace: Color(0x6615152D),
    endDot: Color(0xFFD76A88),
    endRing: Color(0xFFFFFFFF),
  );
  static const FrostedHues hues = FrostedHues(
    periwinkle: FrostedHue(
      a: Color(0xFF8D96EB),
      b: Color(0xFFA08FE5),
      foreground: Color(0xFF4D4496),
      foregroundDeep: Color(0xFF342972),
      tint: Color(0x339792E9),
      tintSolid: Color(0x429792E9),
      edge: Color(0x579792E9),
    ),
    orchid: FrostedHue(
      a: Color(0xFFC58BD7),
      b: Color(0xFFD486C5),
      foreground: Color(0xFF79377B),
      foregroundDeep: Color(0xFF561A58),
      tint: Color(0x33CD88CE),
      tintSolid: Color(0x42CD88CE),
      edge: Color(0x57CD88CE),
    ),
    coral: FrostedHue(
      a: Color(0xFFEF8893),
      b: Color(0xFFEF8B7B),
      foreground: Color(0xFF99393B),
      foregroundDeep: Color(0xFF681119),
      tint: Color(0x33EF8987),
      tintSolid: Color(0x42EF8987),
      edge: Color(0x57EF8987),
    ),
    apricot: FrostedHue(
      a: Color(0xFFF6AA73),
      b: Color(0xFFEDB067),
      foreground: Color(0xFF8B551B),
      foregroundDeep: Color(0xFF5A2800),
      tint: Color(0x33F2AD6C),
      tintSolid: Color(0x42F2AD6C),
      edge: Color(0x57F2AD6C),
    ),
    lemon: FrostedHue(
      a: Color(0xFFF7D471),
      b: Color(0xFFDFDE78),
      foreground: Color(0xFF7B5F06),
      foregroundDeep: Color(0xFF4D3300),
      tint: Color(0x33ECD973),
      tintSolid: Color(0x42ECD973),
      edge: Color(0x57ECD973),
    ),
    mint: FrostedHue(
      a: Color(0xFF82CF98),
      b: Color(0xFF6BD1AD),
      foreground: Color(0xFF256D4C),
      foregroundDeep: Color(0xFF004527),
      tint: Color(0x3377D0A2),
      tintSolid: Color(0x4277D0A2),
      edge: Color(0x5777D0A2),
    ),
    teal: FrostedHue(
      a: Color(0xFF64CACD),
      b: Color(0xFF68C7DC),
      foreground: Color(0xFF026771),
      foregroundDeep: Color(0xFF00434C),
      tint: Color(0x3365C9D5),
      tintSolid: Color(0x4265C9D5),
      edge: Color(0x5765C9D5),
    ),
    sky: FrostedHue(
      a: Color(0xFF6AB2EB),
      b: Color(0xFF7FACF0),
      foreground: Color(0xFF165A98),
      foregroundDeep: Color(0xFF003773),
      tint: Color(0x3375AFEE),
      tintSolid: Color(0x4275AFEE),
      edge: Color(0x5775AFEE),
    ),
    cyan: FrostedHue(
      a: Color(0xFF60BFDF),
      b: Color(0xFF89B3F1),
      foreground: Color(0xFF005B8B),
      foregroundDeep: Color(0xFF003A5C),
      tint: Color(0x3373BAEA),
      tintSolid: Color(0x4273BAEA),
      edge: Color(0x5773BAEA),
    ),
    seafoam: FrostedHue(
      a: Color(0xFF7FD2B0),
      b: Color(0xFF6BD1D2),
      foreground: Color(0xFF0B665B),
      foregroundDeep: Color(0xFF00453C),
      tint: Color(0x3372D2C1),
      tintSolid: Color(0x4272D2C1),
      edge: Color(0x5772D2C1),
    ),
    sunset: FrostedHue(
      a: Color(0xFFEDB06D),
      b: Color(0xFFFDA0A3),
      foreground: Color(0xFF9C4438),
      foregroundDeep: Color(0xFF6A2718),
      tint: Color(0x33FAA684),
      tintSolid: Color(0x42FAA684),
      edge: Color(0x57FAA684),
    ),
    lagoon: FrostedHue(
      a: Color(0xFF57C5C6),
      b: Color(0xFFA7A9EF),
      foreground: Color(0xFF325392),
      foregroundDeep: Color(0xFF1C3564),
      tint: Color(0x3372BAEA),
      tintSolid: Color(0x4272BAEA),
      edge: Color(0x5772BAEA),
    ),
    azure: FrostedHue(
      a: Color(0xFF60BFDF),
      b: Color(0xFF89B3F1),
      foreground: Color(0xFF005B8B),
      foregroundDeep: Color(0xFF003A5C),
      tint: Color(0x3373BAEA),
      tintSolid: Color(0x4273BAEA),
      edge: Color(0x5773BAEA),
    ),
    lime: FrostedHue(
      a: Color(0xFFBBD786),
      b: Color(0xFF81E1B7),
      foreground: Color(0xFF3C6B3C),
      foregroundDeep: Color(0xFF214821),
      tint: Color(0x339EDE9D),
      tintSolid: Color(0x429EDE9D),
      edge: Color(0x579EDE9D),
    ),
    emerald: FrostedHue(
      a: Color(0xFF6FCB98),
      b: Color(0xFF57C2A0),
      foreground: Color(0xFF257B51),
      foregroundDeep: Color(0xFF0F5634),
      tint: Color(0x2140A874),
      tintSolid: Color(0x2940A874),
      edge: Color(0x4D40A874),
    ),
    slate: FrostedHue(
      a: Color(0xFFA3A3B4),
      b: Color(0xFF8E8EA3),
      foreground: Color(0xFF5C5D68),
      foregroundDeep: Color(0xFF15151D),
      tint: Color(0x0B15152D),
      tintSolid: Color(0x0D15152D),
      edge: Color(0x1415152D),
    ),
    turquoise: FrostedHue(
      a: Color(0xFF57C5C6),
      b: Color(0xFF7FB4EC),
      foreground: Color(0xFF0E5F78),
      foregroundDeep: Color(0xFF003C4E),
      tint: Color(0x3366BEDC),
      tintSolid: Color(0x4266BEDC),
      edge: Color(0x5766BEDC),
    ),
    lavender: FrostedHue(
      a: Color(0xFFA7A9EF),
      b: Color(0xFFC7A3E8),
      foreground: Color(0xFF4F4B97),
      foregroundDeep: Color(0xFF342972),
      tint: Color(0x33B4A8EE),
      tintSolid: Color(0x42B4A8EE),
      edge: Color(0x57B4A8EE),
    ),
    iris: FrostedHue(
      a: Color(0xFFA9AEF0),
      b: Color(0xFFE2A6CF),
      foreground: Color(0xFF4F4B97),
      foregroundDeep: Color(0xFF342972),
      tint: Color(0x29B2AAEC),
      tintSolid: Color(0x38B2AAEC),
      edge: Color(0x4DB2AAEC),
    ),
    silver: FrostedHue(
      a: Color(0xFFC3C5D3),
      b: Color(0xFFAEB0C2),
      foreground: Color(0xFF5C5D68),
      foregroundDeep: Color(0xFF15151D),
      tint: Color(0x0D15152D),
      tintSolid: Color(0x0F15152D),
      edge: Color(0x1A15152D),
    ),
  );
}

/// The colours of Opal in dark mode.
///
/// They aren't those of light mode turned round: the page is almost black with
/// patches of deep colour, the glass is dark with a light line at the top, the
/// hues are the same pastels on stronger backgrounds, and a button is the only
/// light surface. The theme's test checks them as it does those of light mode.
abstract final class _Night {
  static const Color canvas = Color(0xFF0E0D15);
  static const Color surface = Color(0xFF1D1C27);
  static const Color surfaceAlt = Color(0xFF2A2934);
  static const Color plane = Color(0xFF363542);
  static const Color glass = Color(0x9E262532);
  static const Color glassHi = Color(0xC72B2A38);
  static const Color ink = Color(0xFFF3F2FA);
  static const Color ink2 = Color(0xFFC4C2D3);
  static const Color ink3 = Color(0xFFBAB8CA);
  static const Color line = Color(0x14FFFFFF);
  static const Color wash = Color(0x0FFFFFFF);
  static const Color edge = Color(0x12FFFFFF);
  static const Color wellEdge = Color(0x1FFFFFFF);
  static const Color borderStrong = Color(0x38FFFFFF);
  static const Color rim = Color(0x2EFFFFFF);
  static const Color well = Color(0xD1262532);
  static const Color moneyIn = Color(0xFF8EDAAD);
  static const Color toastMarkInk = Color(0xFF6FCB98);
  static const Color moneyInTint = Color(0x2E6FCB98);
  static const Color over = Color(0xFFFDB5B5);
  static const Color overTint = Color(0x2EEE8285);
  static const Color warn = Color(0xFFF8C582);
  static const Color warnTint = Color(0x2EEBAE5C);
  static const Color cold = Color(0xFF9CC7F5);
  static const Color pearlInkQuiet = Color(0xFFF3F2FA);
  static const Color controlEdge = Color(0xFF9B9AA9);
  static const Color onChosen = Color(0xFFFFFFFF);
  // Each hue's ink, and the quieter words on its pane (a share's, a note's),
  // as the look settles them on its tints, in the order of FrostedHues.
  static const List<(Color, Color?, Color?)> hueInks = [
    (Color(0xFFD6D8F5), Color(0xFFDFE1FE), Color(0xFFDFE1FE)), // periwinkle
    (Color(0xFFECD8F0), Color(0xFFF4DFF7), Color(0xFFF4DFF7)), // orchid
    (Color(0xFFFDDADD), Color(0xFFFFE2E4), Color(0xFFFFE2E4)), // coral
    (Color(0xFFFFEADD), Color(0xFFFFEEE3), Color(0xFFFFEEE3)), // apricot
    (Color(0xFFF3F2FA), Color(0xFFFEFCFF), Color(0xFFFEFCFF)), // lemon
    (Color(0xFFE0EFE1), Color(0xFFE3F3E4), Color(0xFFE3F3E4)), // mint
    (Color(0xFFD6ECED), Color(0xFFDAF1F2), Color(0xFFDAF1F2)), // teal
    (Color(0xFFD0E2F4), Color(0xFFD7EAFC), Color(0xFFD7EAFC)), // sky
    (Color(0xFFD2E8F1), Color(0xFFD7EEF7), Color(0xFFD7EEF7)), // cyan
    (Color(0xFFE0F0E8), Color(0xFFE4F4EB), Color(0xFFE4F4EB)), // seafoam
    (Color(0xFFFDEAD9), Color(0xFFFFEEDE), Color(0xFFFFEEDE)), // sunset
    (Color(0xFFCEE9E9), Color(0xFFD4EFEF), Color(0xFFD4EFEF)), // lagoon
    (Color(0xFFD2E8F1), Color(0xFFD7EEF7), Color(0xFFD7EEF7)), // azure
    (Color(0xFFF3F2FA), Color(0xFFF7F6FE), Color(0xFFF7F6FE)), // lime
    (Color(0xFF9DD9BA), Color(0xFFA3E0C0), Color(0xCCC1FFDE)), // emerald
    (Color(0xFFBFBFCD), Color(0xFFD0D0DE), Color(0xCCEEEEFC)), // slate
    (Color(0xFFCEE9E9), Color(0xFFD3EFEE), Color(0xFFD3EFEE)), // turquoise
    (Color(0xFFE6E4F7), Color(0xFFECEAFD), Color(0xFFECEAFD)), // lavender
    (Color(0xFFDADBF6), Color(0xFFE1E1FD), Color(0xFFE1E1FD)), // iris
    (Color(0xFFD4D5E1), Color(0xFFD4D5E1), Color(0xCCF0F1FD)), // silver
  ];
  static const Color coldTint = Color(0x2978AAE6);
  static const Color coldEdge = Color(0x5778AAE6);
  static const Color actTop = Color(0xFFFFFFFF);
  static const Color actBottom = Color(0xFFE8E5F4);
  static const Color actSheen = Color(0xFFFFFFFF);
  static const Color ringOuter = Color(0xB3F3F2FA);
  static const Color scrim = Color(0x99050409);
  static const Color topFrost = Color(0x800E0D15);
  static const Color barFill = Color(0xD624232F);
  static const Color sideFill = Color(0x801D1C27);
  static const Color navCurrent = Color(0x1FFFFFFF);
  static const Color sheetTop = Color(0xFF252430);
  static const Color sheetBottom = Color(0xFF1D1C26);
  static const Color sheetEdge = Color(0x1AFFFFFF);
  static const Color grabber = Color(0x38FFFFFF);
  static const Color menuFill = Color(0xFF282733);
  static const Color menuEdge = Color(0x1AFFFFFF);
  static const Color toastTop = Color(0xFF2E2D3A);
  static const Color toastBottom = Color(0xFF23222D);
  static const Color toastSheen = Color(0x24FFFFFF);
  static const Color toastAction = Color(0x1AFFFFFF);
  static const Color trackFill = Color(0x14FFFFFF);
  static const Color trackEdge = Color(0x0FFFFFFF);
  static const Color meterTrack = Color(0x1FFFFFFF);
  static const Color paceTick = Color(0xCCF3F2FA);
  static const Color paceRing = Color(0xE60E0D15);
  static const Color toggleTrack = Color(0x2EFFFFFF);
  static const Color liftShade = Color(0x8C000000);
  static const Color barShade = Color(0x99000000);
  static const Color sheetShade = Color(0xA6000000);
  static const Color toastShade = Color(0x99000000);
  static const Color actShade = Color(0x80000000);
  static const Color raisedShade = Color(0x66000000);
  static const Color knobShade = Color(0xFF000000);
  static const Color pearlShade = Color(0x99000000);
  static const Color ticketShade = Color(0x80000000);
  static const Color lightLilac = Color(0xFF4F3CC3);
  static const Color lightRose = Color(0xFF9E3070);
  static const Color lightPeach = Color(0xFFAE682F);
  static const double lightStrength = 0.5;
  static const Color pearlFrom = Color(0xEB2E2A4A);
  static const Color pearlTo = Color(0xE01F1D33);
  static const Color pearlBlush = Color(0x47D66EAA);
  static const List<Color> pearlRim = [
    Color(0xFF9A9A9A),
    Color(0xFF6E6E6E),
    Color(0xFF555555),
    Color(0xFF6E6E6E),
    Color(0xFF8C8C8C),
  ];
  static const List<Color> pearlGlow = [
    Color(0xFF4D42A8),
    Color(0xFF8E3C6A),
    Color(0xFF9A6236),
  ];
  static const Color utilTrack = Color(0x1FFFFFFF);
  static const List<Color> avatarStops = [
    Color(0xFF3A3463),
    Color(0xFF4A3150),
    Color(0xFF4B3C33),
  ];
  static final FrostedHues hues = _Source.hues.lit(toward: ink);
  static const FrostedChartColors charts = FrostedChartColors(
    line: [Color(0xFF8F95E8), Color(0xFFBB82CF), Color(0xFFE88AA3)],
    grid: Color(0x14FFFFFF),
    areaFrom: Color(0x338F86E0),
    areaTo: Color(0x008F86E0),
    label: Color(0xFFB0ADF0),
    pace: Color(0x66F3F2FA),
    endDot: Color(0xFFE88AA3),
    endRing: Color(0xFF0E0D15),
  );
}

/// Two lists of colours, mixed one by one. Lists of different lengths change
/// half way.
List<Color> _lerpColors(List<Color> a, List<Color> b, double t) =>
    a.length == b.length
    ? [for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!]
    : (t < .5 ? a : b);

bool _deepEquals(List<Object?> a, List<Object?> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final x = a[i], y = b[i];
    if (x is List && y is List) {
      if (!listEquals(x, y)) return false;
    } else if (x != y) {
      return false;
    }
  }
  return true;
}

int _deepHash(Object? value) =>
    value is List ? Object.hashAll(value) : value.hashCode;

// [FrostedColorScheme.controlEdge], or where it is null the strong hairline
// three quarters of the way to the quiet ink, over the surface.
Color _controlEdgeOf(FrostedColorScheme c) {
  if (c.controlEdge case final edge?) return edge;
  final surface = c.surface.withValues(alpha: 1);
  return Color.lerp(
    Color.alphaBlend(c.borderStrong, surface),
    Color.alphaBlend(c.textTertiary, surface),
    .75,
  )!;
}

// [FrostedColorScheme.onChosen], or the page's ink where it is null.
Color _onChosenOf(FrostedColorScheme c) => c.onChosen ?? c.textPrimary;

// [FrostedColorScheme.onUnreadDot], or whichever of the danger's words,
// white, the page's ink and its ground reads best on the unread dot.
Color _onUnreadDotOf(FrostedColorScheme c) {
  if (c.onUnreadDot case final ink?) return ink;
  var best = c.onDanger;
  for (final ink in [const Color(0xFFFFFFFF), c.textPrimary, c.background]) {
    if (RawPalette.contrastRatio(ink, c.unreadDot) >
        RawPalette.contrastRatio(best, c.unreadDot)) {
      best = ink;
    }
  }
  return best;
}

/// The hues [h] with the text colours of [inks], in the order of [FrostedHues].
FrostedHues _settledHues(FrostedHues h, List<(Color, Color?, Color?)> inks) {
  var i = 0;
  FrostedHue d(FrostedHue hue) {
    final (ink, quiet, note) = inks[i++];
    return FrostedHue(
      a: hue.a,
      b: hue.b,
      foreground: ink,
      foregroundDeep: hue.foregroundDeep,
      tint: hue.tint,
      tintSolid: hue.tintSolid,
      edge: hue.edge,
      foregroundQuiet: quiet,
      foregroundNote: note,
    );
  }

  return FrostedHues(
    periwinkle: d(h.periwinkle),
    orchid: d(h.orchid),
    coral: d(h.coral),
    apricot: d(h.apricot),
    lemon: d(h.lemon),
    mint: d(h.mint),
    teal: d(h.teal),
    sky: d(h.sky),
    cyan: d(h.cyan),
    seafoam: d(h.seafoam),
    sunset: d(h.sunset),
    lagoon: d(h.lagoon),
    azure: d(h.azure),
    lime: d(h.lime),
    emerald: d(h.emerald),
    slate: d(h.slate),
    turquoise: d(h.turquoise),
    lavender: d(h.lavender),
    iris: d(h.iris),
    silver: d(h.silver),
  );
}
