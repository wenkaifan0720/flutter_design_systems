import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';
import 'component_themes.dart';
import 'components/page_motion.dart' show fluent2PageTransitions;
import 'fonts.dart';
import 'parts/presets.g.dart';
import 'knobs.dart';
import 'parts/platform_words.dart';
import 'tokens.dart';

export 'colors.dart';
export 'component_themes.dart';
export 'knobs.dart';
export 'tokens.dart';

/// Design tokens and theme assembly: the only styling vocabulary a Fluent 2
/// page may use.
///
/// Fluent 2 is a look in the Fluent 2 family, and its values are Fluent 2's,
/// read from `@fluentui/tokens` 1.0.0-alpha.25: the global scales (spacing,
/// stroke widths, durations, curves, the type ramp) are this file's consts
/// under Fluent's own names (`spacingHorizontalM` is [Fluent2Spacing.m],
/// `durationFaster` [Fluent2Motion.faster]); the radii are the theme's, as a
/// Fluent theme's radius tokens are (`borderRadiusMedium` is
/// [Fluent2ThemeData.radiusMedium]); the colours are the alias tokens
/// of one preset in one appearance, generated as [Fluent2Colors]
/// (`parts/presets.g.dart`), carried by [Fluent2ThemeData.colors] and read by the
/// name the Fluent React component's styles read (`t.colors.neutralBackground1`).
///
/// The default theme is [Fluent2ThemeData.lapis], Fluent's own web light and
/// dark (`webLightTheme` and `webDarkTheme`).
/// [Fluent2ThemeData.from] makes one from a brand colour;
/// [Fluent2ThemeData.copyWith] changes any part of one, and [Fluent2Theme]
/// puts one in scope.

/// The spacing scale, Fluent's `spacingHorizontal*` and `spacingVertical*`
/// (one scale, both axes): 2, 4, 6, 8, 10, 12, 16, 20, 24, 32; and the two
/// layout steps above it pages use (40, 48).
abstract final class Fluent2Spacing {
  /// Fluent's `spacingHorizontalNone` and `spacingVerticalNone`: 0.
  static const double none = 0;

  /// Fluent's `spacingHorizontalXXS` and `spacingVerticalXXS`: 2.
  static const double xxs = 2;

  /// Fluent's `spacingHorizontalXS` and `spacingVerticalXS`: 4.
  static const double xs = 4;

  /// Fluent's `spacingHorizontalSNudge` and `spacingVerticalSNudge`: 6.
  static const double sNudge = 6;

  /// Fluent's `spacingHorizontalS` and `spacingVerticalS`: 8.
  static const double s = 8;

  /// Fluent's `spacingHorizontalMNudge` and `spacingVerticalMNudge`: 10.
  static const double mNudge = 10;

  /// Fluent's `spacingHorizontalM` and `spacingVerticalM`: 12.
  static const double m = 12;

  /// Fluent's `spacingHorizontalL` and `spacingVerticalL`: 16.
  static const double l = 16;

  /// Fluent's `spacingHorizontalXL` and `spacingVerticalXL`: 20.
  static const double xl = 20;

  /// Fluent's `spacingHorizontalXXL` and `spacingVerticalXXL`: 24.
  static const double xxl = 24;

  /// Fluent's `spacingHorizontalXXXL` and `spacingVerticalXXXL`: 32.
  static const double xxxl = 32;

  /// A layout step: a section's gap on the desktop.
  static const double x40 = 40;

  /// A layout step: a page's foot space on the desktop.
  static const double x48 = 48;
}

/// Fluent's `borderRadius*` tokens at their own values. The parts draw the
/// theme's corners ([Fluent2ThemeData.shapeScheme], read as
/// [Fluent2ThemeData.radiusSmall] to [Fluent2ThemeData.radius2XLarge]), which
/// an app can change within Fluent's bands; a part of an app's own reads them
/// there, so it follows. [none], [circular] and the steps past 12 are not
/// opened.
abstract final class Fluent2Radius {
  /// Fluent's `borderRadiusNone`: 0.
  static const double none = 0;

  /// Fluent's `borderRadius3XLarge`: 16.
  static const double x3Large = 16;

  /// Fluent's `borderRadius4XLarge`: 24.
  static const double x4Large = 24;

  /// Fluent's `borderRadius5XLarge`: 32.
  static const double x5Large = 32;

  /// Fluent's `borderRadius6XLarge`: 40.
  static const double x6Large = 40;

  /// Fluent's `borderRadiusCircular`: a pill's ends or a disc.
  static const double circular = 10000;
}

/// Stroke widths, Fluent's `strokeWidth*`.
abstract final class Fluent2Stroke {
  /// Fluent's `strokeWidthThin`: 1.
  static const double thin = 1;

  /// Fluent's `strokeWidthThick`: 2.
  static const double thick = 2;

  /// Fluent's `strokeWidthThicker`: 3.
  static const double thicker = 3;

  /// Fluent's `strokeWidthThickest`: 4.
  static const double thickest = 4;
}

/// Glyph sizes: the designs Fluent UI System Icons draws (12, 16, 20, 24,
/// 28, 32, 48); a control's glyph is 20 at its medium size.
abstract final class Fluent2IconSize {
  /// The 12 glyph design.
  static const double i12 = 12;

  /// The 16 glyph design.
  static const double i16 = 16;

  /// The 20 glyph design.
  static const double i20 = 20;

  /// The 24 glyph design.
  static const double i24 = 24;

  /// The 28 glyph design.
  static const double i28 = 28;

  /// The 32 glyph design.
  static const double i32 = 32;

  /// The 48 glyph design.
  static const double i48 = 48;
}

/// Motion, Fluent's `duration*` and `curve*` tokens.
abstract final class Fluent2Motion {
  /// Fluent's `durationUltraFast`: 50 ms.
  static const Duration ultraFast = Duration(milliseconds: 50);

  /// Fluent's `durationFaster`: 100 ms.
  static const Duration faster = Duration(milliseconds: 100);

  /// Fluent's `durationFast`: 150 ms.
  static const Duration fast = Duration(milliseconds: 150);

  /// Fluent's `durationNormal`: 200 ms.
  static const Duration normal = Duration(milliseconds: 200);

  /// Fluent's `durationGentle`: 250 ms.
  static const Duration gentle = Duration(milliseconds: 250);

  /// Fluent's `durationSlow`: 300 ms.
  static const Duration slow = Duration(milliseconds: 300);

  /// Fluent's `durationSlower`: 400 ms.
  static const Duration slower = Duration(milliseconds: 400);

  /// Fluent's `durationUltraSlow`: 500 ms.
  static const Duration ultraSlow = Duration(milliseconds: 500);

  /// Fluent's `curveAccelerateMax`.
  static const Curve accelerateMax = Cubic(0.9, 0.1, 1, 0.2);

  /// Fluent's `curveAccelerateMid`.
  static const Curve accelerateMid = Cubic(1, 0, 1, 1);

  /// Fluent's `curveAccelerateMin`.
  static const Curve accelerateMin = Cubic(0.8, 0, 0.78, 1);

  /// Fluent's `curveDecelerateMax`.
  static const Curve decelerateMax = Cubic(0.1, 0.9, 0.2, 1);

  /// Fluent's `curveDecelerateMid`.
  static const Curve decelerateMid = Cubic(0, 0, 0, 1);

  /// Fluent's `curveDecelerateMin`.
  static const Curve decelerateMin = Cubic(0.33, 0, 0.1, 1);

  /// Fluent's `curveEasyEaseMax`.
  static const Curve easyEaseMax = Cubic(0.8, 0, 0.2, 1);

  /// Fluent's `curveEasyEase`.
  static const Curve easyEase = Cubic(0.33, 0, 0.67, 1);

  /// Fluent's `curveLinear`.
  static const Curve linear = Curves.linear;

  /// Whether a part at [context] moves: unless the reader has asked for
  /// reduced motion, on any platform (ui_core's `rawReduceMotionOf`:
  /// Android's Remove animations and the web's prefers-reduced-motion through
  /// `MediaQuery.disableAnimationsOf`, iOS's Reduce Motion through the
  /// platform's accessibility features). Off, every state change is a cut.
  ///
  /// iOS's switch reaches [context] as a build, not as
  /// `didChangeDependencies`: a part that runs a loop starts and stops it in
  /// `build`.
  static bool on(BuildContext context) => !rawReduceMotionOf(context);

  /// [duration] at [context], or none when motion is off.
  static Duration of(BuildContext context, Duration duration) =>
      on(context) ? duration : Duration.zero;

  /// The damping ratio (ζ) of the springs ui_core's routes move Fluent 2's
  /// surfaces on (the dialog, the sheets): 1, critically damped, as Fluent's
  /// decelerating curves never overshoot.
  static const double springDamping = 1;

  /// A spring's stiffness (k) that settles within 2% of rest in [gentle]
  /// (250 ms), as the dialog's and the sheets' rise did: ω = 6 / 0.25 s,
  /// k = ω². Its start is as quick as `decelerateMid`'s.
  static const double springGentle = 576;
}

/// Responsive layout invariants shared by Fluent 2 apps.
abstract final class Fluent2Layout {
  /// The width from which the app is the desktop one (Fluent's `xl`
  /// breakpoint, 1024): the nav pane replaces the tab bar, the gutter grows
  /// to 24, a sheet becomes a centred dialog or a side drawer, and a
  /// pushed page's bar becomes a breadcrumb over its title.
  static const double wide = 1024;

  /// Fluent's `medium` breakpoint, 640: for an app's own layout between a
  /// phone and the desktop (two form columns, a wider sheet), where the
  /// shell's nav pane stands folded to its rail instead of the tab bar. The
  /// page gutter stays 16 below [wide], so a tablet's screens keep a phone's
  /// one margin.
  static const double medium = 640;

  /// Fluent's own tap-target minimums: 24 by 24 for a finger and a pointer
  /// alike, its smallest control (WCAG 2.2's 2.5.8 minimum). Fluent React
  /// draws its controls at their own sizes (24, 32 and 40 tall) under a
  /// finger too, so `Fluent2Host` declares these unless the theme's
  /// `tapTargets` sets others.
  ///
  /// An app that wants larger targets raises the base for the whole app or
  /// one subtree, and the parts grow to it (a surface under a finger, a row's
  /// height, every control's target). The whole app, Material's 48 by 48
  /// under a finger:
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(
  ///   tapTargets: const RawTapTargets(touch: Size.square(48)),
  /// )
  /// ```
  ///
  /// One subtree, inside `Fluent2Host`, 40 by 40:
  ///
  /// ```dart
  /// RawTapTargetScope(
  ///   targets: RawTapTargets.of(context).copyWith(touch: const Size.square(40)),
  ///   child: settings,
  /// )
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(
    touch: Size.square(24),
    pointer: Size.square(24),
  );

  /// The minimum touch target at [context]: the one the nearest `RawTapTargetScope`
  /// declares (`Fluent2Host`'s: Fluent's 24 by 24, [tapTargets], unless the
  /// app raises it). A control a finger reaches stands at least that big, and
  /// a row a finger or a pointer picks at least that tall ([rowOf]). A
  /// control's own target is ui_core's `RawTapTargetPadding`, at the minimums
  /// `Fluent2Host` declares.
  static double hitTargetOf(BuildContext context) =>
      RawTapTargets.of(context).sizeFor(RawInput.touch).height;

  /// A control's surface height (or a side) at [context]: Fluent's own [own]
  /// under a finger too, raised to the minimum touch target ([hitTargetOf]) only where
  /// an app raises the base past it, so controls that share a row still show
  /// one top and one bottom. Under a pointer [own].
  static double controlExtent(BuildContext context, double own) =>
      padded(context) ? math.max(own, hitTargetOf(context)) : own;

  /// The same as [controlExtent].
  @Deprecated(
    'Use controlExtent. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  static double touchFace(BuildContext context, double own) =>
      controlExtent(context, own);

  /// A pressable row's least height at [context]: [own] (40 unless given, a
  /// list row's), raised to the minimum touch target ([hitTargetOf]) where an app
  /// raises it past that, under a finger and a pointer alike.
  static double rowOf(BuildContext context, [double own = 40]) =>
      math.max(own, hitTargetOf(context));

  /// The least size of a control's tap target at [context]: the base
  /// the nearest `RawTapTargetScope` declares (Fluent2Host's: Fluent's 24 for
  /// a finger and a pointer, unless the app raises it) for what [padded] says
  /// reaches it here, so the target and the surface read the same platform.
  static Size minTapTargetOf(BuildContext context) =>
      RawTapTargets.of(context)
          .sizeFor(padded(context) ? RawInput.touch : RawInput.pointer);

  /// The same as [minTapTargetOf].
  @Deprecated(
    'Use minTapTargetOf. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  static Size tapFloorOf(BuildContext context) => minTapTargetOf(context);

  /// Whether a touch reaches the controls at [context] (Android, iOS and
  /// Fuchsia, where Material pads its tap targets): there a press stands at
  /// least [hitTargetOf] square, its surface at its own size ([controlExtent]) and
  /// centred.
  static bool padded(BuildContext context) =>
      switch (Theme.of(context).platform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => true,
        _ => false,
      };

  /// The nav pane's width on the desktop (Fluent's `NavDrawer`, 260).
  static const double navPane = 260;

  /// Whether the window is the desktop one.
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wide;

  /// Whether a select, a date field or a menu opens as a list anchored to
  /// its surface (a popover) at [context]: from a tablet's width up ([medium],
  /// as Fluent's iPad and desktop apps open their pickers), and wherever a
  /// pointer reaches it (Fluent's web dropdown, at any window width), the
  /// list starting on the field's leading edge at least as wide as it.
  /// Under a finger on a phone it opens as a sheet (Fluent's mobile
  /// pickers). Either way its rows stand as tall as the hand needs: a
  /// finger's under a finger ([padded]), a pointer's under a pointer.
  static bool popsOver(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= medium || !padded(context);

  /// The page gutter at [context]: 16 on a phone, 24 on the desktop.
  static double gutter(BuildContext context) =>
      isWide(context) ? Fluent2Spacing.xxl : Fluent2Spacing.l;

  /// The gap between cards and sections: 12 on a phone, 16 on the desktop.
  static double gap(BuildContext context) =>
      isWide(context) ? Fluent2Spacing.l : Fluent2Spacing.m;
}

/// The recipe of Fluent's acrylic, the material of what floats over the page
/// (the tab bar, the nav pane, a menu, a popover, a tooltip's pane): a blur
/// of what lies behind, a luminosity layer that steadies it, a tint, and a
/// fine noise, as Fluent's in-app acrylic layers them. Drawn by
/// `Fluent2Acrylic`: one `BackdropFilter` under the fills, so a list of rows
/// never pays for it.
@immutable
final class Fluent2AcrylicRecipe with Diagnosticable {
  /// An acrylic from its layers.
  const Fluent2AcrylicRecipe({
    required this.tint,
    required this.tintOpacity,
    required this.luminosity,
    required this.luminosityOpacity,
    required this.blur,
    required this.noiseOpacity,
    required this.fallback,
  });

  /// The tint layer's colour.
  final Color tint;

  /// How much of [tint] lies over the luminosity layer, 0..1.
  final double tintOpacity;

  /// The luminosity layer's colour: the steady background the blur reads on.
  final Color luminosity;

  /// How opaque the luminosity layer is, 0..1.
  final double luminosityOpacity;

  /// The blur's Gaussian sigma (a 30 px CSS blur radius halved).
  final double blur;

  /// The noise's opacity, 0..1.
  final double noiseOpacity;

  /// The opaque colour the material stands in as where nothing blurs (a
  /// media background, a test's still frame).
  final Color fallback;

  /// The two fills laid over the blur, as one colour: the luminosity layer
  /// with the tint over it.
  Color get fill => Color.alphaBlend(
    tint.withValues(alpha: tintOpacity),
    luminosity.withValues(alpha: luminosityOpacity),
  );

  /// This with the named layers changed.
  Fluent2AcrylicRecipe copyWith({
    Color? tint,
    double? tintOpacity,
    Color? luminosity,
    double? luminosityOpacity,
    double? blur,
    double? noiseOpacity,
    Color? fallback,
  }) => Fluent2AcrylicRecipe(
    tint: tint ?? this.tint,
    tintOpacity: tintOpacity ?? this.tintOpacity,
    luminosity: luminosity ?? this.luminosity,
    luminosityOpacity: luminosityOpacity ?? this.luminosityOpacity,
    blur: blur ?? this.blur,
    noiseOpacity: noiseOpacity ?? this.noiseOpacity,
    fallback: fallback ?? this.fallback,
  );

  /// Between [a] and [b], layer by layer.
  static Fluent2AcrylicRecipe lerp(
    Fluent2AcrylicRecipe a,
    Fluent2AcrylicRecipe b,
    double t,
  ) => identical(a, b)
      ? a
      : Fluent2AcrylicRecipe(
          tint: Color.lerp(a.tint, b.tint, t)!,
          tintOpacity: lerpDouble(a.tintOpacity, b.tintOpacity, t)!,
          luminosity: Color.lerp(a.luminosity, b.luminosity, t)!,
          luminosityOpacity: lerpDouble(
            a.luminosityOpacity,
            b.luminosityOpacity,
            t,
          )!,
          blur: lerpDouble(a.blur, b.blur, t)!,
          noiseOpacity: lerpDouble(a.noiseOpacity, b.noiseOpacity, t)!,
          fallback: Color.lerp(a.fallback, b.fallback, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is Fluent2AcrylicRecipe &&
      other.tint == tint &&
      other.tintOpacity == tintOpacity &&
      other.luminosity == luminosity &&
      other.luminosityOpacity == luminosityOpacity &&
      other.blur == blur &&
      other.noiseOpacity == noiseOpacity &&
      other.fallback == fallback;

  @override
  int get hashCode => Object.hash(
    tint,
    tintOpacity,
    luminosity,
    luminosityOpacity,
    blur,
    noiseOpacity,
    fallback,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('tint', tint));
    properties.add(DoubleProperty('tintOpacity', tintOpacity));
    properties.add(ColorProperty('luminosity', luminosity));
    properties.add(DoubleProperty('luminosityOpacity', luminosityOpacity));
    properties.add(DoubleProperty('blur', blur));
    properties.add(DoubleProperty('noiseOpacity', noiseOpacity));
    properties.add(ColorProperty('fallback', fallback));
  }
}

/// Fluent's elevations, each an ambient shadow all round and a key shadow
/// cast down, as `shadow2` to `shadow64` lay them.
@immutable
final class Fluent2Shadows with Diagnosticable {
  /// The six elevations.
  const Fluent2Shadows({
    required this.shadow2,
    required this.shadow4,
    required this.shadow8,
    required this.shadow16,
    required this.shadow28,
    required this.shadow64,
  });

  /// A card at rest, a selected chip.
  final List<BoxShadow> shadow2;

  /// A card, a raised button.
  final List<BoxShadow> shadow4;

  /// A hovered card, a tab bar, a nav pane over content.
  final List<BoxShadow> shadow8;

  /// A menu, a popover, a tooltip, a toast.
  final List<BoxShadow> shadow16;

  /// A side drawer, a bottom sheet.
  final List<BoxShadow> shadow28;

  /// A dialog.
  final List<BoxShadow> shadow64;

  /// No shadow at any elevation: a flat page, where strokes and backgrounds
  /// alone set what floats apart.
  static const Fluent2Shadows flat = Fluent2Shadows(
    shadow2: <BoxShadow>[],
    shadow4: <BoxShadow>[],
    shadow8: <BoxShadow>[],
    shadow16: <BoxShadow>[],
    shadow28: <BoxShadow>[],
    shadow64: <BoxShadow>[],
  );

  /// Fluent's `createShadowTokens(ambient, key)`: `0 0 2px ambient, 0 1px
  /// 2px key` up to `0 0 8px ambient, 0 32px 64px key`, as Flutter draws a
  /// CSS shadow.
  factory Fluent2Shadows.of(Color ambient, Color key) {
    List<BoxShadow> pair(double ambientBlur, double y, double keyBlur) => [
      fluent2CssShadow(color: ambient, blur: ambientBlur),
      fluent2CssShadow(color: key, y: y, blur: keyBlur),
    ];
    return Fluent2Shadows(
      shadow2: pair(2, 1, 2),
      shadow4: pair(2, 2, 4),
      shadow8: pair(2, 4, 8),
      shadow16: pair(2, 8, 16),
      shadow28: pair(8, 14, 28),
      shadow64: pair(8, 32, 64),
    );
  }

  List<List<BoxShadow>> get _all => [
    shadow2,
    shadow4,
    shadow8,
    shadow16,
    shadow28,
    shadow64,
  ];

  /// Between [a] and [b], elevation by elevation.
  static Fluent2Shadows lerp(Fluent2Shadows a, Fluent2Shadows b, double t) {
    // At its ends, an end as given: lists of different lengths would
    // otherwise carry the shorter's spent shadows.
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    List<BoxShadow> l(List<BoxShadow> x, List<BoxShadow> y) =>
        BoxShadow.lerpList(x, y, t)!;
    return Fluent2Shadows(
      shadow2: l(a.shadow2, b.shadow2),
      shadow4: l(a.shadow4, b.shadow4),
      shadow8: l(a.shadow8, b.shadow8),
      shadow16: l(a.shadow16, b.shadow16),
      shadow28: l(a.shadow28, b.shadow28),
      shadow64: l(a.shadow64, b.shadow64),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Fluent2Shadows) return false;
    final x = _all, y = other._all;
    for (var i = 0; i < x.length; i++) {
      if (!listEquals(x[i], y[i])) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll([for (final l in _all) ...l]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BoxShadow>('shadow2', shadow2))
      ..add(IterableProperty<BoxShadow>('shadow4', shadow4))
      ..add(IterableProperty<BoxShadow>('shadow8', shadow8))
      ..add(IterableProperty<BoxShadow>('shadow16', shadow16))
      ..add(IterableProperty<BoxShadow>('shadow28', shadow28))
      ..add(IterableProperty<BoxShadow>('shadow64', shadow64));
  }
}

/// A CSS `box-shadow` as Flutter draws one: CSS blurs a shadow to a
/// standard deviation of half its blur radius, Flutter's radius maps to
/// `0.57735 r + 0.5`. Plumbing of the components.
BoxShadow fluent2CssShadow({
  required Color color,
  double x = 0,
  double y = 0,
  double blur = 0,
  double spread = 0,
}) => BoxShadow(
  offset: Offset(x, y),
  blurRadius: blur <= 0 ? 0 : math.max(0, (blur / 2 - 0.5) / 0.57735),
  spreadRadius: spread,
  color: color,
);

/// The tone a badge, a message bar, a field's validation or a toast wears:
/// Fluent's informative (the neutral grey), brand, success, warning (an
/// amber), danger (Fluent's error, a red) and severe (an orange, between
/// the two).
enum Fluent2Tone {
  /// Fluent's informative tone, a neutral grey.
  informative,

  /// The brand colour.
  brand,

  /// Fluent's success green.
  success,

  /// Fluent's warning amber.
  warning,

  /// Fluent's danger red (its `error`).
  danger,

  /// Fluent's severe warning, an orange: stronger than a warning, short of
  /// an error.
  severe,
}

/// One tone's colours: a word or glyph text colour ([foreground], chosen to read on its
/// [tint] and on the page's surfaces), the solid fill ([solid]) with the text colour set on it
/// ([onSolid]), the subtle tint ([tint]) and its border ([border]).
@immutable
final class Fluent2ToneColors with Diagnosticable {
  /// A tone's five colours.
  const Fluent2ToneColors({
    Color? foreground,
    @Deprecated(
      'Use foreground. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    Color? ink,
    required this.solid,
    required this.onSolid,
    required this.tint,
    required this.border,
  }) : assert(
         (foreground ?? ink) != null,
         'Fluent2ToneColors needs foreground.',
       ),
       foreground = foreground ?? ink ?? const Color(0x00000000);

  /// The tone's text colour for words and glyphs, chosen to read on its [tint] and on
  /// the page's surfaces.
  final Color foreground;

  /// The same as [foreground].
  @Deprecated('Use foreground. This was deprecated in fluent2_design_ui 4.1.0.')
  Color get ink => foreground;

  /// The tone's solid fill.
  final Color solid;

  /// The text colour set on [solid].
  final Color onSolid;

  /// The tone's subtle tint, a message bar's or a subtle badge's fill.
  final Color tint;

  /// The edge round [tint].
  final Color border;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('solid', solid))
      ..add(ColorProperty('onSolid', onSolid))
      ..add(ColorProperty('tint', tint))
      ..add(ColorProperty('border', border));
  }
}

/// Fluent 2's theme: one preset in one appearance, as Material's `ThemeData`
/// is Material's. Every colour is a Fluent alias in [colors] (ui_core's
/// roles below are named views of them), the page's background ([background]),
/// the acrylic ([acrylic]), the elevations ([shadows],
/// [brandShadows]), the type ramp ([caption2] to [display], Fluent's own
/// names, from [typeRamp]), the component themes ([components]), Fluent's
/// token sets ([strokes], [spacing], [motion]), and the [density],
/// [typeface], [monoTypeface], [iconFill], [tapTargets], [solidAcrylic] and [tintedBackground]
/// settings. Each token set defaults to Fluent's own values
/// ([Fluent2Stroke], [Fluent2Spacing], [Fluent2Motion]) and takes any an app
/// gives; a component theme sets one kind of part, and a part's `style`
/// sets one part.
///
/// Built from Fluent's default ([Fluent2ThemeData.lapis]) or from your brand
/// ([Fluent2ThemeData.from]) and changed with [copyWith]; [lerp] blends two,
/// as [AnimatedFluent2Theme] does. [Fluent2Theme] puts one in scope.
///
/// ```dart
/// final theme = Fluent2ThemeData.lapis(Brightness.dark).copyWith(
///   density: Fluent2Density.compact,
/// );
/// ```
@immutable
final class Fluent2ThemeData with Diagnosticable {
  /// A theme from every field, as `ThemeData` takes one: the colours
  /// ([colors], [sharedColors], the 16-shade [brandVariants] and the page's
  /// [background]) are required; the rest default to Fluent's own for
  /// [brightness]: the acrylic, the neutral and brand elevations (from the
  /// colours' shadow text colours), the web flavour, Selawik, Fluent's corners and
  /// empty component themes. Every value is drawn as given.
  /// [Fluent2ThemeData.lapis] and [Fluent2ThemeData.from] build one for you.
  ///
  /// ```dart
  /// final base = Fluent2ThemeData.lapis();
  /// final theme = Fluent2ThemeData(
  ///   id: 'ink',
  ///   brightness: Brightness.light,
  ///   colors: base.colors,
  ///   sharedColors: base.sharedColors,
  ///   brandVariants: base.brandVariants,
  ///   background: const Color(0xFFFFFFFF),
  ///   shadows: Fluent2Shadows.flat,
  /// );
  /// ```
  Fluent2ThemeData({
    required String id,
    required Brightness brightness,
    required Fluent2Colors colors,
    required Fluent2SharedColors sharedColors,
    required List<Color> brandVariants,
    required Color background,
    Fluent2AcrylicRecipe? acrylic,
    Fluent2Shadows? shadows,
    Fluent2Shadows? brandShadows,
    Fluent2ComponentThemes components = const Fluent2ComponentThemes(),
    Fluent2Density density = Fluent2Density.standard,
    Fluent2Typeface typeface = Fluent2Typeface.look,
    bool solidAcrylic = false,
    bool? tintedBackground,
    @Deprecated(
      'Use tintedBackground. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    bool? tintedGround,
    List<String> fontFamilyFallback = const [],
    Fluent2Flavor flavor = Fluent2Flavor.web,
    RawShapeScheme shapeScheme = defaultShapeScheme,
    Fluent2TypeRamp? typeRamp,
    Fluent2Typeface? monoTypeface,
    Fluent2Strokes strokes = Fluent2Strokes.standard,
    Fluent2SpacingRamp spacing = Fluent2SpacingRamp.standard,
    Fluent2MotionTokens motion = Fluent2MotionTokens.standard,
    Fluent2IconFill iconFill = Fluent2IconFill.interactive,
    RawTapTargets? tapTargets,
  }) : this._(
         id: id,
         brightness: brightness,
         colors: colors,
         sharedColors: sharedColors,
         brandVariants: brandVariants,
         background: background,
         acrylic:
             acrylic ??
             (brightness == Brightness.dark ? _acrylicDark : _acrylicLight),
         shadows:
             shadows ??
             Fluent2Shadows.of(
               colors.neutralShadowAmbient,
               colors.neutralShadowKey,
             ),
         brandShadows:
             brandShadows ??
             Fluent2Shadows.of(
               colors.brandShadowAmbient,
               colors.brandShadowKey,
             ),
         components: components,
         density: density,
         typeface: typeface,
         solidAcrylic: solidAcrylic,
         tintedBackground: tintedBackground ?? tintedGround ?? false,
         fontFamilyFallback: fontFamilyFallback,
         flavor: flavor,
         shapeScheme: shapeScheme,
         typeRamp: typeRamp,
         monoTypeface: monoTypeface,
         strokes: strokes,
         spacing: spacing,
         motion: motion,
         iconFill: iconFill,
         tapTargets: tapTargets,
       );

  Fluent2ThemeData._({
    required this.id,
    required this.brightness,
    required this.colors,
    required this.sharedColors,
    required this.brandVariants,
    required this.background,
    required this.acrylic,
    required this.shadows,
    required this.brandShadows,
    this.components = const Fluent2ComponentThemes(),
    this.density = Fluent2Density.standard,
    this.typeface = Fluent2Typeface.look,
    this.solidAcrylic = false,
    this.tintedBackground = false,
    this.fontFamilyFallback = const [],
    this.flavor = Fluent2Flavor.web,
    Color? webGround,
    this.shapeScheme = defaultShapeScheme,
    Fluent2TypeRamp? typeRamp,
    this.monoTypeface,
    this.strokes = Fluent2Strokes.standard,
    this.spacing = Fluent2SpacingRamp.standard,
    this.motion = Fluent2MotionTokens.standard,
    this.iconFill = Fluent2IconFill.interactive,
    this.tapTargets,
  }) : assert(brandVariants.length == 16, 'a brand ramp of sixteen shades'),
       _webGround =
           webGround ??
           (tintedBackground && flavor == Fluent2Flavor.web
               ? _neutralGround(brightness, colors)
               : background),
       // A private field takes the public name of its parameter.
       // ignore: prefer_initializing_formals
       _typeRamp = typeRamp;

  /// The `lapis` preset: Fluent's own web light and dark, the familiar web blue (#0F6CBD).
  /// [flavor] picks which Fluent 2 it draws (the web's unless given).
  factory Fluent2ThemeData.lapis([
    Brightness brightness = Brightness.light,
    Fluent2Flavor flavor = Fluent2Flavor.web,
  ]) => _preset('lapis', brightness, flavor: flavor);

  /// The theme's name: `lapis` for Fluent 2's own, what [Fluent2ThemeData.from]
  /// was given for an app's.
  final String id;

  /// Which appearance this theme is.
  final Brightness brightness;

  /// Every Fluent alias colour of this preset and appearance, by Fluent's
  /// name: `t.colors.neutralBackground1`, `t.colors.brandBackgroundHover`,
  /// `t.colors.statusDangerForeground1`.
  final Fluent2Colors colors;

  /// Fluent's shared palette in this appearance (the avatars', badges' and
  /// tags' named hues).
  final Fluent2SharedColors sharedColors;

  /// The brand ramp, shades 10 to 160 ([brand] reads one by its number).
  final List<Color> brandVariants;

  /// The background the page stands on. On the web, Fluent's neutral layer:
  /// `neutralBackground3` (#F5F5F5) in light mode, `neutralBackground2` (#1F1F1F)
  /// in dark mode; with [tintedBackground], faintly tinted by the brand. On Windows
  /// ([Fluent2Flavor.windows]), Mica's solid fallback,
  /// `SolidBackgroundFillColorBase` (#F3F3F3 in light mode, #202020 in dark mode).
  ///
  /// A Windows app that turns on Mica for its window itself (through a
  /// window plugin) gives the theme a transparent background, as a Material app
  /// gives its scaffold one, and the layers stand on the Mica:
  ///
  /// ```dart
  /// theme.copyWith(background: const Color(0x00000000))
  /// ```
  final Color background;

  /// The web flavour's background for this palette: what [copyWith] restores
  /// when a Windows theme turns back to [Fluent2Flavor.web].
  final Color _webGround;

  /// Which Fluent 2 the parts draw: [Fluent2Flavor.web] (the default) or
  /// [Fluent2Flavor.windows], Windows 11's controls. Set it where the theme
  /// is made ([Fluent2ThemeData.lapis], [from]) or with [copyWith]; the flavour's background,
  /// typeface and corners come with it unless set.
  final Fluent2Flavor flavor;

  /// The acrylic of what floats over the page.
  final Fluent2AcrylicRecipe acrylic;

  /// The neutral elevations (`shadow2` .. `shadow64`).
  final Fluent2Shadows shadows;

  /// The brand elevations (`shadow2Brand` .. `shadow64Brand`): a primary
  /// button raised, a selected card.
  final Fluent2Shadows brandShadows;

  /// The component themes, one per part, each empty unless set; every part
  /// also reads its own through the getters below ([primaryButtonTheme],
  /// [checkboxTheme], ...).
  final Fluent2ComponentThemes components;

  /// How compact the controls stand; [Fluent2Density.standard] unless set.
  final Fluent2Density density;

  /// The typeface and size scale of the type ramp; Selawik at Fluent's sizes
  /// unless set.
  final Fluent2Typeface typeface;

  /// Families every text style falls back on, after [typeface]'s typeface, for
  /// the glyphs it lacks, as Material's `ThemeData.fontFamilyFallback`
  /// reaches every style: each step of the ramp ([caption2] to [display]),
  /// and so the host's default words and every part's. On the web a surface
  /// loaded at run time (a Noto Sans JP subset, so Japanese shows Japanese
  /// forms rather than the engine's Chinese ones) is only drawn where a
  /// style names it. Empty by default.
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(fontFamilyFallback: const ['NotoSansJP'])
  /// ```
  final List<String> fontFamilyFallback;

  /// Whether what floats (the tab bar, a pinned top bar, the nav pane, a
  /// menu) stands on its acrylic's opaque fallback instead of blurring the
  /// page behind: Fluent's own reduce-transparency fallback, for a device
  /// that should not pay for the blur or a reader who needs a steady background
  /// under the text. False unless set; the recipe itself stays Fluent's.
  final bool solidAcrylic;

  /// Whether the web flavour's page background is tinted by the brand, as Windows
  /// tints Mica by the wallpaper: in light mode the brand's palest shade at 30% over
  /// `neutralBackground3`, in dark mode its deepest shade but one at 30% over
  /// `neutralBackground2`. On a tinted background the parts lay Fluent's greys
  /// (a well, a rail, a disabled fill, a stroke, a rule) as steps of text colour over
  /// whatever stands under them, and the brand tint a step deeper, so they
  /// show on the page as on a card. False unless set: Fluent's own untinted
  /// background and its tokens as Fluent React draws them. Windows keeps Mica's
  /// fallback either way.
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(tintedBackground: true)
  /// ```
  final bool tintedBackground;

  /// The same as [tintedBackground].
  @Deprecated(
    'Use tintedBackground. This was deprecated in fluent2_design_ui 4.1.0.',
  )
  bool get tintedGround => tintedBackground;

  /// The type ramp every part sets its text in, by Fluent's names
  /// ([caption2] to [display] read it): Fluent's own in [typeface] unless
  /// given, so a new typeface brings its ramp along. A step that names no
  /// colour is coloured in the theme's `neutralForeground1`; [fontFamilyFallback]
  /// reaches every step.
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(
  ///   typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 1.125),
  /// )
  /// ```
  late final Fluent2TypeRamp typeRamp =
      _typeRamp ?? Fluent2TypeRamp.from(typeface);
  final Fluent2TypeRamp? _typeRamp;

  /// The surface figures are set in where a part sets them apart (a table's
  /// numbers, a chart's values, a stat, a date): [figures] reads it. None
  /// unless given: figures stand in the ramp's own surface, tabular.
  final Fluent2Typeface? monoTypeface;

  /// The stroke widths the parts draw their edges with, Fluent's
  /// `strokeWidth*` ([Fluent2Strokes.standard] unless given).
  final Fluent2Strokes strokes;

  /// The gaps and paddings the parts lay out with, Fluent's `spacing*`
  /// ([Fluent2SpacingRamp.standard] unless given). [density] still moves a
  /// control's own padding on top.
  final Fluent2SpacingRamp spacing;

  /// The durations and curves the parts move with, Fluent's `duration*`
  /// and `curve*` ([Fluent2MotionTokens.standard] unless given;
  /// [Fluent2MotionTokens.none] cuts). Reduce Motion cuts whatever is set.
  final Fluent2MotionTokens motion;

  /// When a part draws a Fluent icon's filled twin:
  /// [Fluent2IconFill.interactive] (Fluent's own) unless given.
  final Fluent2IconFill iconFill;

  /// The tap-target minimums [Fluent2Host] declares for what it holds:
  /// Fluent's own, 24 by 24 for a finger and a pointer
  /// ([Fluent2Layout.tapTargets]), unless given. An app that wants larger
  /// targets raises them here (or in a `RawTapTargetScope` round a subtree):
  /// under a finger the surfaces, rows and targets grow to the minimum touch target.
  /// The input is the host's reading of the platform unless this names one.
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(
  ///   tapTargets: const RawTapTargets(touch: Size.square(48)),
  /// )
  /// ```
  final RawTapTargets? tapTargets;

  /// [step] set for figures: tabular, and in [monoTypeface] when the theme
  /// names one.
  TextStyle figures(TextStyle step) {
    final tabular = step.tabular;
    final mono = monoTypeface;
    if (mono == null) return tabular;
    final size = step.fontSize ?? 14;
    final face = mono.style(
      size,
      (step.height ?? 1) * size,
      step.fontWeight?.value ?? 400,
      step.color,
    );
    return tabular.copyWith(
      fontFamily: face.fontFamily,
      fontFamilyFallback: [
        ...?face.fontFamilyFallback,
        ...?step.fontFamilyFallback,
      ],
    );
  }

  /// The corners, Fluent's `borderRadius*` ramp: [RawCorner.extraSmall] is
  /// `borderRadiusSmall` (2: a check box, a tag, a skeleton line),
  /// [RawCorner.small] `borderRadiusMedium` (4: buttons, fields, cards,
  /// menus, rows), [RawCorner.medium] `borderRadiusLarge` (6),
  /// [RawCorner.large] `borderRadiusXLarge` (8: a dialog, a toast, a
  /// flyout) and [RawCorner.extraLarge] `borderRadius2XLarge` (12), as a
  /// Fluent theme sets its radius tokens. The parts read them through
  /// [radiusSmall] to [radius2XLarge]. Any scheme is drawn as given, its
  /// corner style and every radius included: Fluent's own is round, 2 to 12
  /// ([defaultShapeScheme]); Windows 11 rounds a control 4 and what floats 8
  /// ([windowsShapeScheme]). A change of corners eases across with the
  /// theme ([lerp]).
  ///
  /// ```dart
  /// final rounder = Fluent2ThemeData.lapis().copyWith(
  ///   shapeScheme: Fluent2ThemeData.defaultShapeScheme.copyWith(
  ///     corners: Fluent2ThemeData.defaultShapeScheme.corners.scaled(2),
  ///   ),
  /// );
  /// ```
  final RawShapeScheme shapeScheme;

  /// Windows 11's corners ([Fluent2Flavor.windows]): WinUI's
  /// `ControlCornerRadius` (4) on what stands in the page, its
  /// `OverlayCornerRadius` (8) on what floats over it (a dialog, a menu, a
  /// flyout, a teaching tip), and 2 for the small marks (a slider's track, a
  /// selection indicator): 2, 4, 4, 8 and 8.
  static const RawShapeScheme windowsShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 2,
      small: 4,
      medium: 4,
      large: 8,
      extraLarge: 8,
    ),
  );

  /// Fluent's own corners: round, 2, 4, 6, 8 and 12.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 2,
      small: 4,
      medium: 6,
      large: 8,
      extraLarge: 12,
    ),
  );

  /// Fluent's `borderRadiusSmall` in this theme, 2 by default: a check box,
  /// a tag, a skeleton line ([RawCorner.extraSmall]).
  double get radiusSmall => shapeScheme.corners.extraSmall;

  /// Fluent's `borderRadiusMedium` in this theme, 4 by default: a button, a
  /// field, a card, a menu, a row's plate ([RawCorner.small]).
  double get radiusMedium => shapeScheme.corners.small;

  /// Fluent's `borderRadiusLarge` in this theme, 6 by default
  /// ([RawCorner.medium]).
  double get radiusLarge => shapeScheme.corners.medium;

  /// Fluent's `borderRadiusXLarge` in this theme, 8 by default: a dialog, a
  /// toast, a flyout ([RawCorner.large]).
  double get radiusXLarge => shapeScheme.corners.large;

  /// Fluent's `borderRadius2XLarge` in this theme, 12 by default
  /// ([RawCorner.extraLarge]).
  double get radius2XLarge => shapeScheme.corners.extraLarge;

  /// Fluent's `caption2`, 10/14 regular.
  late final TextStyle caption2 = _ramp(typeRamp.caption2);

  /// `caption2Strong`, 10/14 semibold.
  late final TextStyle caption2Strong = _ramp(typeRamp.caption2Strong);

  /// `caption1`, 12/16 regular: a timestamp, a hint, a tab bar's label.
  late final TextStyle caption1 = _ramp(typeRamp.caption1);

  /// `caption1Strong`, 12/16 semibold: a badge, a small button.
  late final TextStyle caption1Strong = _ramp(typeRamp.caption1Strong);

  /// `caption1Stronger`, 12/16 bold.
  late final TextStyle caption1Stronger = _ramp(typeRamp.caption1Stronger);

  /// `body1`, 14/20 regular: the running text of every control and row.
  late final TextStyle body1 = _ramp(typeRamp.body1);

  /// `body1Strong`, 14/20 semibold: a button, a row's title, a label.
  late final TextStyle body1Strong = _ramp(typeRamp.body1Strong);

  /// `body1Stronger`, 14/20 bold.
  late final TextStyle body1Stronger = _ramp(typeRamp.body1Stronger);

  /// `body2`, 16/22 regular: a large control, a reading paragraph.
  late final TextStyle body2 = _ramp(typeRamp.body2);

  /// `subtitle2`, 16/22 semibold: a card's title, a dialog's section.
  late final TextStyle subtitle2 = _ramp(typeRamp.subtitle2);

  /// `subtitle2Stronger`, 16/22 bold.
  late final TextStyle subtitle2Stronger = _ramp(typeRamp.subtitle2Stronger);

  /// `subtitle1`, 20/28 semibold: a dialog's title, a drawer's title, a
  /// phone page's title.
  late final TextStyle subtitle1 = _ramp(typeRamp.subtitle1);

  /// `title3`, 24/32 semibold: a section's title on the desktop.
  late final TextStyle title3 = _ramp(typeRamp.title3);

  /// `title2`, 28/36 semibold: a page's title on the desktop.
  late final TextStyle title2 = _ramp(typeRamp.title2);

  /// `title1`, 32/40 semibold: a hero's title.
  late final TextStyle title1 = _ramp(typeRamp.title1);

  /// `largeTitle`, 40/52 semibold: a lead figure.
  late final TextStyle largeTitle = _ramp(typeRamp.largeTitle);

  /// `display`, 68/92 semibold: the one display figure of a page.
  late final TextStyle display = _ramp(typeRamp.display);

  TextStyle _ramp(TextStyle given) {
    final step = given.color == null
        ? given.copyWith(color: colors.neutralForeground1)
        : given;
    return fontFamilyFallback.isEmpty
        ? step
        : _fallingBackOn(step, fontFamilyFallback);
  }

  /// [step] falling back on [families] after its own fallbacks. TextStyle
  /// would look for a fallback in the package of a typeface a package bundles,
  /// so the step is built again with its surface named whole and no package:
  /// a typeface of the app's own (its own [Fluent2Typeface.style]) keeps
  /// all it sets.
  static TextStyle _fallingBackOn(TextStyle step, List<String> families) =>
      TextStyle(
        inherit: step.inherit,
        color: step.color,
        backgroundColor: step.backgroundColor,
        fontSize: step.fontSize,
        fontWeight: step.fontWeight,
        fontStyle: step.fontStyle,
        letterSpacing: step.letterSpacing,
        wordSpacing: step.wordSpacing,
        textBaseline: step.textBaseline,
        height: step.height,
        leadingDistribution: step.leadingDistribution,
        locale: step.locale,
        foreground: step.foreground,
        background: step.background,
        shadows: step.shadows,
        fontFeatures: step.fontFeatures,
        fontVariations: step.fontVariations,
        decoration: step.decoration,
        decorationColor: step.decorationColor,
        decorationStyle: step.decorationStyle,
        decorationThickness: step.decorationThickness,
        debugLabel: step.debugLabel,
        fontFamily: step.fontFamily,
        fontFamilyFallback: [...?step.fontFamilyFallback, ...families],
        overflow: step.overflow,
      );

  /// A primary button's theme.
  Fluent2Style get primaryButtonTheme => components.primaryButton;

  /// A secondary button's theme (the default appearance).
  Fluent2Style get secondaryButtonTheme => components.secondaryButton;

  /// An outline button's theme.
  Fluent2Style get outlineButtonTheme => components.outlineButton;

  /// A subtle button's theme.
  Fluent2Style get subtleButtonTheme => components.subtleButton;

  /// A transparent button's theme.
  Fluent2Style get transparentButtonTheme => components.transparentButton;

  /// An icon button's theme.
  Fluent2Style get iconButtonTheme => components.iconButton;

  /// A check box's theme.
  Fluent2Style get checkboxTheme => components.checkbox;

  /// A radio's theme.
  Fluent2Style get radioTheme => components.radio;

  /// A switch's theme.
  Fluent2Style get switchTheme => components.switchTheme;

  /// A field frame's theme.
  Fluent2Style get textFieldTheme => components.textField;

  /// A tag's and an interaction tag's theme.
  Fluent2Style get tagTheme => components.tag;

  /// A slider's theme.
  Fluent2Style get sliderTheme => components.slider;

  /// The segmented strip's theme.
  Fluent2Style get segmentedButtonTheme => components.segmentedButton;

  /// A tab bar's theme.
  Fluent2Style get tabListTheme => components.tabList;

  /// A card's theme.
  Fluent2Style get cardTheme => components.card;

  /// A list row's theme.
  Fluent2Style get listItemTheme => components.listItem;

  /// A dialog's theme.
  Fluent2Style get dialogTheme => components.dialog;

  /// A bottom sheet's theme.
  Fluent2Style get bottomSheetTheme => components.bottomSheet;

  /// A menu's theme.
  Fluent2Style get menuTheme => components.menu;

  /// A toast's theme.
  Fluent2Style get toastTheme => components.toast;

  /// A tooltip's theme.
  Fluent2Style get tooltipTheme => components.tooltip;

  /// A badge's theme.
  Fluent2Style get badgeTheme => components.badge;

  /// An avatar's theme.
  Fluent2Style get avatarTheme => components.avatar;

  /// Whether this is the dark appearance.
  bool get isDark => brightness == Brightness.dark;

  /// The brand ramp's shade [shade] (10, 20, .. 160).
  Color brand(int shade) {
    assert(shade % 10 == 0 && shade >= 10 && shade <= 160, 'a ramp shade');
    return brandVariants[shade ~/ 10 - 1];
  }

  // --- ui_core's roles, as views of Fluent's aliases ---------------------------

  /// A card's, a list's, a field's surface: `neutralBackground1`.
  Color get surface => colors.neutralBackground1;

  /// An inset background (a filled field, a well, a code line):
  /// `neutralBackground3`.
  Color get surfaceAlt => colors.neutralBackground3;

  /// The inverted plane (a tooltip, an inverted toast):
  /// `neutralBackgroundInverted`.
  Color get surfaceInverse => colors.neutralBackgroundInverted;

  /// A divider, a card's edge: `neutralStroke2`.
  Color get border => colors.neutralStroke2;

  /// A control's outline: `neutralStroke1`.
  Color get borderStrong => colors.neutralStroke1;

  /// The edge an input and a toggle are read by: `neutralStrokeAccessible`.
  Color get edge => colors.neutralStrokeAccessible;

  /// The first text colour: `neutralForeground1`.
  Color get textPrimary => colors.neutralForeground1;

  /// The second text colour: `neutralForeground2`.
  Color get textSecondary => colors.neutralForeground2;

  /// The third text colour, a caption's: `neutralForeground3`.
  Color get textTertiary => colors.neutralForeground3;

  /// The fourth text colour, the quietest word: `neutralForeground4`.
  Color get textQuiet => colors.neutralForeground4;

  /// The text colour of a disabled control: `neutralForegroundDisabled`.
  Color get textDisabled => colors.neutralForegroundDisabled;

  /// Words on [surfaceInverse]: `neutralForegroundInverted`.
  Color get textInverse => colors.neutralForegroundInverted;

  /// The brand fill: a primary button, a checked box: `brandBackground`.
  Color get accent => colors.brandBackground;

  /// Words on [accent]: `neutralForegroundOnBrand`.
  Color get onAccent => colors.neutralForegroundOnBrand;

  /// The brand's tint: a selected row, an informative tint:
  /// `brandBackground2`.
  Color get accentSubtle => colors.brandBackground2;

  /// Brand words and glyphs on the surfaces: `brandForeground1`.
  Color get accentText => colors.brandForeground1;

  /// A link's text colour: `brandForegroundLink`.
  Color get link => colors.brandForegroundLink;

  /// The focus ring's outer stroke: `strokeFocus2`.
  Color get focus => colors.strokeFocus2;

  /// The scrim under a dialog or a drawer: `backgroundOverlay`.
  Color get overlay => colors.backgroundOverlay;

  /// Success's text colour.
  Color get success => tone(Fluent2Tone.success).foreground;

  /// Words on success's solid.
  Color get onSuccess => tone(Fluent2Tone.success).onSolid;

  /// Success's tint.
  Color get successSubtle => tone(Fluent2Tone.success).tint;

  /// Warning's text colour.
  Color get warning => tone(Fluent2Tone.warning).foreground;

  /// Warning's tint.
  Color get warningSubtle => tone(Fluent2Tone.warning).tint;

  /// Danger's text colour (Fluent's error).
  Color get danger => tone(Fluent2Tone.danger).foreground;

  /// Words on danger's solid.
  Color get onDanger => tone(Fluent2Tone.danger).onSolid;

  /// Danger's tint.
  Color get dangerSubtle => tone(Fluent2Tone.danger).tint;

  /// One tone's colours, from Fluent's status tokens (danger, success), its
  /// marigold for warning (Windows' caution amber), its orange warning
  /// tokens for severe, its brand and its neutral informative. The text colour is
  /// the status `Foreground1` (warning's the marigold that reads on the page, its
  /// `Foreground2` in light mode and `Foreground3` in dark mode; severe's the orange
  /// `Foreground1` in light mode and `Foreground3` in dark mode), the solid its
  /// `Background3`, the tint its `Background1` and the border its
  /// `Border1`; warning's solid carries the page text colour, as Fluent's warning
  /// badge does. Danger, severe and warning stand apart as red, orange and
  /// amber, in light and dark mode, so a reader tells them by colour.
  Fluent2ToneColors tone(Fluent2Tone tone) => switch (tone) {
    Fluent2Tone.informative => Fluent2ToneColors(
      foreground: colors.neutralForeground3,
      solid: colors.neutralBackground5,
      onSolid: colors.neutralForeground1,
      // Fluent's `neutralBackground3`; on a tinted ground by day its step
      // from white laid over the ground (4% ink), so a neutral message bar
      // stays a filled bar there rather than an empty frame.
      tint:
          tintedBackground &&
              flavor == Fluent2Flavor.web &&
              brightness == Brightness.light
          ? const Color(0x0A000000)
          : colors.neutralBackground3,
      border: colors.neutralStroke1,
    ),
    Fluent2Tone.brand => Fluent2ToneColors(
      foreground: colors.brandForeground1,
      solid: colors.brandBackground,
      onSolid: colors.neutralForegroundOnBrand,
      tint: colors.brandBackground2,
      border: colors.brandStroke2,
    ),
    Fluent2Tone.success => Fluent2ToneColors(
      foreground: colors.statusSuccessForeground1,
      solid: colors.statusSuccessBackground3,
      onSolid: colors.neutralForegroundOnBrand,
      tint: colors.statusSuccessBackground1,
      border: colors.statusSuccessBorder1,
    ),
    Fluent2Tone.warning => Fluent2ToneColors(
      foreground: brightness == Brightness.dark
          ? sharedColors.paletteMarigoldForeground3
          : sharedColors.paletteMarigoldForeground2,
      solid: sharedColors.paletteMarigoldBackground3,
      onSolid: const Color(0xFF242424),
      tint: sharedColors.paletteMarigoldBackground1,
      border: sharedColors.paletteMarigoldBorder1,
    ),
    Fluent2Tone.danger => Fluent2ToneColors(
      foreground: colors.statusDangerForeground1,
      solid: colors.statusDangerBackground3,
      onSolid: colors.neutralForegroundOnBrand,
      tint: colors.statusDangerBackground1,
      border: colors.statusDangerBorder1,
    ),
    Fluent2Tone.severe => Fluent2ToneColors(
      foreground: brightness == Brightness.dark
          ? colors.statusWarningForeground3
          : colors.statusWarningForeground2,
      solid: sharedColors.paletteDarkOrangeBackground3,
      onSolid: colors.neutralForegroundOnBrand,
      tint: colors.statusWarningBackground1,
      border: colors.statusWarningBorder1,
    ),
  };

  // --- presets ----------------------------------------------------------------

  static Fluent2ThemeData _preset(
    String id,
    Brightness brightness, {
    Fluent2Flavor flavor = Fluent2Flavor.web,
  }) {
    final dark = brightness == Brightness.dark;
    if (flavor == Fluent2Flavor.windows) {
      final made = (dark ? _windowsDark : _windowsLight)[id];
      if (made != null) return made;
      return (dark ? _windowsDark : _windowsLight)[id] = _preset(
        id,
        brightness,
      ).copyWith(flavor: flavor);
    }
    final cached = (dark ? _dark : _light)[id];
    if (cached != null) return cached;
    final built = switch (id) {
      'lapis' => _build(
        id,
        brightness,
        dark ? fluent2Dark : fluent2Light,
        fluent2Ramp,
      ),
      _ => throw ArgumentError.value(
        id,
        'id',
        "not one of Fluent 2's palettes",
      ),
    };
    return (dark ? _dark : _light)[id] = built;
  }

  static final Map<String, Fluent2ThemeData> _light = {};
  static final Map<String, Fluent2ThemeData> _dark = {};
  static final Map<String, Fluent2ThemeData> _windowsLight = {};
  static final Map<String, Fluent2ThemeData> _windowsDark = {};

  /// Mica's solid fallback in [brightness]: WinUI's
  /// `SolidBackgroundFillColorBase`, #F3F3F3 in light mode and #202020 in dark mode.
  static Color _micaFallback(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF202020)
      : const Color(0xFFF3F3F3);

  /// [flavor]'s own background for this palette, tinted by the brand on the web
  /// where [tinted].
  Color _groundOf(Fluent2Flavor flavor, bool tinted) =>
      flavor == Fluent2Flavor.windows
      ? _micaFallback(brightness)
      : tinted
      ? _ground(brightness, colors, brandVariants)
      : _webGround;

  static Fluent2Typeface _typefaceOf(Fluent2Flavor flavor) =>
      flavor == Fluent2Flavor.windows
      ? Fluent2Typeface.windows
      : Fluent2Typeface.look;

  static RawShapeScheme _shapeSchemeOf(Fluent2Flavor flavor) =>
      flavor == Fluent2Flavor.windows ? windowsShapeScheme : defaultShapeScheme;

  /// The bundled surface: Selawik, the open stand-in for Fluent's system surface
  /// (metric compatible), in its regular, semibold and bold files.
  static const String face = fluent2FontPackage == null
      ? 'Selawik'
      : 'packages/$fluent2FontPackage/Selawik';

  /// A Fluent type style in the bundled typeface: [size] on a [line] px line at
  /// [weight], in [color], set with even leading so a line centres in its
  /// box as CSS centres it.
  static TextStyle type(double size, double line, int weight, Color color) =>
      Fluent2Typeface.look.style(size, line, weight, color);

  /// The tinted page's background ([tintedBackground]): the neutral layer under the
  /// brand ramp's palest (light) or deepest (dark) shade at [tint].
  static Color _ground(
    Brightness brightness,
    Fluent2Colors c,
    List<Color> ramp, [
    double tint = 0.3,
  ]) => brightness == Brightness.dark
      ? Color.alphaBlend(ramp[1].withValues(alpha: tint), c.neutralBackground2)
      : Color.alphaBlend(
          ramp[15].withValues(alpha: tint),
          c.neutralBackground3,
        );

  /// Fluent's untinted neutral layer: `neutralBackground3` in light mode,
  /// `neutralBackground2` in dark mode.
  static Color _neutralGround(Brightness brightness, Fluent2Colors c) =>
      brightness == Brightness.dark
      ? c.neutralBackground2
      : c.neutralBackground3;

  static Fluent2ThemeData _build(
    String id,
    Brightness brightness,
    Fluent2Colors c,
    List<Color> ramp,
  ) {
    final dark = brightness == Brightness.dark;
    return Fluent2ThemeData._(
      id: id,
      brightness: brightness,
      colors: c,
      sharedColors: dark ? fluent2SharedDark : fluent2SharedLight,
      brandVariants: ramp,
      background: _neutralGround(brightness, c),
      acrylic: dark ? _acrylicDark : _acrylicLight,
      shadows: Fluent2Shadows.of(c.neutralShadowAmbient, c.neutralShadowKey),
      brandShadows: Fluent2Shadows.of(c.brandShadowAmbient, c.brandShadowKey),
    );
  }

  /// The acrylic, light: a #FCFCFC luminosity layer at 85% with no
  /// tint over it, blurred 30 px, 2% noise; #F9F9F9 where nothing blurs.
  static const Fluent2AcrylicRecipe _acrylicLight = Fluent2AcrylicRecipe(
    tint: Color(0xFFFCFCFC),
    tintOpacity: 0,
    luminosity: Color(0xFFFCFCFC),
    luminosityOpacity: 0.85,
    blur: 15,
    noiseOpacity: 0.02,
    fallback: Color(0xFFF9F9F9),
  );

  /// The acrylic, dark: #2C2C2C at 96% luminosity with the same
  /// tint at 15% over it, blurred 30 px, 2% noise; #2C2C2C where nothing
  /// blurs.
  static const Fluent2AcrylicRecipe _acrylicDark = Fluent2AcrylicRecipe(
    tint: Color(0xFF2C2C2C),
    tintOpacity: 0.15,
    luminosity: Color(0xFF2C2C2C),
    luminosityOpacity: 0.96,
    blur: 15,
    noiseOpacity: 0.02,
    fallback: Color(0xFF2C2C2C),
  );

  // --- a theme from a brand colour -------------------------------------------

  /// A Fluent 2 theme from one [brand] colour, as Fluent's theme designer
  /// makes one (`createLightTheme` / `createDarkTheme`) and as
  /// `ColorScheme.fromSeed` does for Material: a 16-shade ramp with [brand]
  /// at shade 80 (eased to black below it and to white above), every brand
  /// alias set from the shade Fluent's own `lapis` theme sets it from in
  /// [brightness] (`brandForeground1` from shade 80 in light mode and 100 in
  /// dark mode, `brandBackground` from 80 and 70, ...), the neutrals and
  /// statuses Fluent's own. The shades are used as the ramp gives them:
  /// pass `colors:` through [copyWith] to set any alias yourself.
  ///
  /// The density, the typeface, the font fallback, the corners, the
  /// component themes and the [flavor] ride along as `copyWith` takes them.
  ///
  /// ```dart
  /// final theme = Fluent2ThemeData.from(
  ///   brand: const Color(0xFF8A3FFC),
  ///   brightness: Brightness.dark,
  /// );
  /// ```
  factory Fluent2ThemeData.from({
    required Color brand,
    Brightness brightness = Brightness.light,
    String id = 'custom',
    Fluent2Density? density,
    Fluent2Typeface? typeface,
    Fluent2ComponentThemes? components,
    List<String>? fontFamilyFallback,
    RawShapeScheme? shapeScheme,
    Fluent2Flavor? flavor,
    Fluent2TypeRamp? typeRamp,
    bool? tintedBackground,
    @Deprecated(
      'Use tintedBackground. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    bool? tintedGround,
  }) {
    final dark = brightness == Brightness.dark;
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    final seed = brand.withValues(alpha: 1);
    final ramp = [
      for (var i = 0; i < 16; i++)
        i < 7
            ? Color.lerp(black, seed, (i + 1) / 8)!
            : i == 7
            ? seed
            : Color.lerp(seed, white, (i - 7) / 9)!,
    ];
    final base = dark ? fluent2Dark : fluent2Light;
    final own = base.toMap();
    // Where Fluent's own theme takes each brand alias from: its shade.
    final shade = <String, int>{
      for (final MapEntry(:key, :value) in own.entries)
        if (key.contains('rand') && fluent2Ramp.contains(value))
          key: fluent2Ramp.indexOf(value),
    };
    final m = {
      ...own,
      for (final MapEntry(:key, :value) in shade.entries) key: ramp[value],
    };
    return _build(id, brightness, Fluent2Colors.fromMap(m), ramp).copyWith(
      density: density,
      typeface: typeface,
      components: components,
      fontFamilyFallback: fontFamilyFallback,
      shapeScheme: shapeScheme,
      flavor: flavor,
      typeRamp: typeRamp,
      tintedBackground: tintedBackground ?? tintedGround,
    );
  }

  // --- ThemeData's shape -------------------------------------------------------

  /// This with the named parts changed: the colours ([colors],
  /// [sharedColors], [brandVariants], [background]), the materials
  /// ([acrylic], [solidAcrylic]), the background's tint ([tintedBackground]), the
  /// elevations ([shadows],
  /// [brandShadows]), the settings ([density], [typeface],
  /// [fontFamilyFallback]), and the component themes whole ([components]) or
  /// one by one. The type ramp follows the first text colour of [colors], [typeface]
  /// and [fontFamilyFallback].
  ///
  /// A new [flavor] brings its own background, typeface and corners where this
  /// theme still has the old flavour's, unless they are given too; a background,
  /// a typeface or corners set before stay. [tintedBackground] moves the background
  /// the same way: a theme still on its own background takes the new one.
  Fluent2ThemeData copyWith({
    Fluent2Flavor? flavor,
    Fluent2AcrylicRecipe? acrylic,
    Fluent2Shadows? shadows,
    Fluent2Shadows? brandShadows,
    Fluent2Colors? colors,
    Fluent2SharedColors? sharedColors,
    List<Color>? brandVariants,
    Color? background,
    Fluent2Density? density,
    Fluent2Typeface? typeface,
    List<String>? fontFamilyFallback,
    bool? solidAcrylic,
    bool? tintedBackground,
    @Deprecated(
      'Use tintedBackground. This was deprecated in fluent2_design_ui 4.1.0.',
    )
    bool? tintedGround,
    RawShapeScheme? shapeScheme,
    Fluent2TypeRamp? typeRamp,
    Fluent2Typeface? monoTypeface,
    Fluent2Strokes? strokes,
    Fluent2SpacingRamp? spacing,
    Fluent2MotionTokens? motion,
    Fluent2IconFill? iconFill,
    RawTapTargets? tapTargets,
    Fluent2ComponentThemes? components,
    Fluent2Style? primaryButtonTheme,
    Fluent2Style? secondaryButtonTheme,
    Fluent2Style? outlineButtonTheme,
    Fluent2Style? subtleButtonTheme,
    Fluent2Style? transparentButtonTheme,
    Fluent2Style? iconButtonTheme,
    Fluent2Style? checkboxTheme,
    Fluent2Style? radioTheme,
    Fluent2Style? switchTheme,
    Fluent2Style? textFieldTheme,
    Fluent2Style? tagTheme,
    Fluent2Style? sliderTheme,
    Fluent2Style? segmentedButtonTheme,
    Fluent2Style? tabListTheme,
    Fluent2Style? cardTheme,
    Fluent2Style? listItemTheme,
    Fluent2Style? dialogTheme,
    Fluent2Style? bottomSheetTheme,
    Fluent2Style? menuTheme,
    Fluent2Style? toastTheme,
    Fluent2Style? tooltipTheme,
    Fluent2Style? badgeTheme,
    Fluent2Style? avatarTheme,
  }) {
    assert(
      brandVariants == null || brandVariants.length == 16,
      'a brand ramp of sixteen shades',
    );
    final was = this.flavor;
    final now = flavor ?? was;
    // What still stands at the old flavour's default moves to the new one's.
    T moved<T>(T? given, T current, T Function(Fluent2Flavor) own) =>
        given ?? (now != was && current == own(was) ? own(now) : current);
    final wasTinted = this.tintedBackground;
    final nowTinted = tintedBackground ?? tintedGround ?? wasTinted;
    final ground =
        background ??
        ((now != was || nowTinted != wasTinted) &&
                this.background == _groundOf(was, wasTinted)
            ? _groundOf(now, nowTinted)
            : this.background);
    return Fluent2ThemeData._(
      id: id,
      brightness: brightness,
      colors: colors ?? this.colors,
      sharedColors: sharedColors ?? this.sharedColors,
      brandVariants: brandVariants ?? this.brandVariants,
      background: ground,
      webGround: _webGround,
      flavor: now,
      acrylic: acrylic ?? this.acrylic,
      shadows: shadows ?? this.shadows,
      brandShadows: brandShadows ?? this.brandShadows,
      solidAcrylic: solidAcrylic ?? this.solidAcrylic,
      tintedBackground: nowTinted,
      components: (components ?? this.components).copyWith(
        primaryButton: primaryButtonTheme,
        secondaryButton: secondaryButtonTheme,
        outlineButton: outlineButtonTheme,
        subtleButton: subtleButtonTheme,
        transparentButton: transparentButtonTheme,
        iconButton: iconButtonTheme,
        checkbox: checkboxTheme,
        radio: radioTheme,
        switchTheme: switchTheme,
        textField: textFieldTheme,
        tag: tagTheme,
        slider: sliderTheme,
        segmentedButton: segmentedButtonTheme,
        tabList: tabListTheme,
        card: cardTheme,
        listItem: listItemTheme,
        dialog: dialogTheme,
        bottomSheet: bottomSheetTheme,
        menu: menuTheme,
        toast: toastTheme,
        tooltip: tooltipTheme,
        badge: badgeTheme,
        avatar: avatarTheme,
      ),
      density: density ?? this.density,
      typeface: moved(typeface, this.typeface, _typefaceOf),
      fontFamilyFallback: fontFamilyFallback ?? this.fontFamilyFallback,
      shapeScheme: moved(shapeScheme, this.shapeScheme, _shapeSchemeOf),
      typeRamp: typeRamp ?? _typeRamp,
      monoTypeface: monoTypeface ?? this.monoTypeface,
      strokes: strokes ?? this.strokes,
      spacing: spacing ?? this.spacing,
      motion: motion ?? this.motion,
      iconFill: iconFill ?? this.iconFill,
      tapTargets: tapTargets ?? this.tapTargets,
    );
  }

  /// Between this and [other], as `ThemeData.lerp`: the colours, the shared
  /// palette, the ramp, the material, the elevations, the component themes
  /// and the density blend; the preset id, the appearance, the typeface,
  /// [fontFamilyFallback], [solidAcrylic], [tintedBackground] and the [flavor] change at the
  /// middle. [AnimatedFluent2Theme] animates with it.
  Fluent2ThemeData lerp(Fluent2ThemeData? other, double t) {
    if (other == null || identical(this, other) || t == 0) return this;
    if (t == 1) return other;
    final near = t < .5 ? this : other;
    return Fluent2ThemeData._(
      id: near.id,
      brightness: near.brightness,
      colors: Fluent2Colors.lerp(colors, other.colors, t),
      sharedColors: Fluent2SharedColors.lerp(
        sharedColors,
        other.sharedColors,
        t,
      ),
      brandVariants: [
        for (var i = 0; i < brandVariants.length; i++)
          Color.lerp(brandVariants[i], other.brandVariants[i], t)!,
      ],
      background: Color.lerp(background, other.background, t)!,
      webGround: Color.lerp(_webGround, other._webGround, t),
      flavor: near.flavor,
      acrylic: Fluent2AcrylicRecipe.lerp(acrylic, other.acrylic, t),
      shadows: Fluent2Shadows.lerp(shadows, other.shadows, t),
      brandShadows: Fluent2Shadows.lerp(brandShadows, other.brandShadows, t),
      components: Fluent2ComponentThemes.lerp(components, other.components, t),
      density: Fluent2Density.lerp(density, other.density, t),
      typeface: Fluent2Typeface.lerp(typeface, other.typeface, t),
      solidAcrylic: near.solidAcrylic,
      tintedBackground: near.tintedBackground,
      fontFamilyFallback: near.fontFamilyFallback,
      shapeScheme: RawShapeScheme.lerp(shapeScheme, other.shapeScheme, t),
      typeRamp: _typeRamp == null && other._typeRamp == null
          ? null
          : Fluent2TypeRamp.lerp(typeRamp, other.typeRamp, t),
      monoTypeface: near.monoTypeface,
      strokes: Fluent2Strokes.lerp(strokes, other.strokes, t),
      spacing: Fluent2SpacingRamp.lerp(spacing, other.spacing, t),
      motion: Fluent2MotionTokens.lerp(motion, other.motion, t),
      iconFill: near.iconFill,
      tapTargets: near.tapTargets,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Fluent2ThemeData &&
          other.id == id &&
          other.brightness == brightness &&
          other.colors == colors &&
          other.sharedColors == sharedColors &&
          listEquals(other.brandVariants, brandVariants) &&
          other.background == background &&
          other.acrylic == acrylic &&
          other.shadows == shadows &&
          other.brandShadows == brandShadows &&
          other.components == components &&
          other.density == density &&
          other.typeface == typeface &&
          other.solidAcrylic == solidAcrylic &&
          other.tintedBackground == tintedBackground &&
          listEquals(other.fontFamilyFallback, fontFamilyFallback) &&
          other.shapeScheme == shapeScheme &&
          other.flavor == flavor &&
          other._webGround == _webGround &&
          other._typeRamp == _typeRamp &&
          other.monoTypeface == monoTypeface &&
          other.strokes == strokes &&
          other.spacing == spacing &&
          other.motion == motion &&
          other.iconFill == iconFill &&
          other.tapTargets == tapTargets;

  @override
  int get hashCode => Object.hashAll([
    id,
    brightness,
    colors,
    sharedColors,
    Object.hashAll(brandVariants),
    background,
    acrylic,
    shadows,
    brandShadows,
    components,
    density,
    typeface,
    solidAcrylic,
    tintedBackground,
    Object.hashAll(fontFamilyFallback),
    shapeScheme,
    flavor,
    _webGround,
    _typeRamp,
    monoTypeface,
    strokes,
    spacing,
    motion,
    iconFill,
    tapTargets,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('id', id));
    properties.add(EnumProperty<Brightness>('brightness', brightness));
    properties.add(
      EnumProperty<Fluent2Flavor>(
        'flavor',
        flavor,
        defaultValue: Fluent2Flavor.web,
      ),
    );
    properties.add(ColorProperty('brand', brand(80)));
    properties.add(ColorProperty('background', background));
    properties.add(
      DiagnosticsProperty<Fluent2AcrylicRecipe>('acrylic', acrylic),
    );
    properties.add(
      FlagProperty(
        'solidAcrylic',
        value: solidAcrylic,
        ifTrue: 'solid acrylic',
      ),
    );
    properties.add(
      FlagProperty(
        'tintedBackground',
        value: tintedBackground,
        ifTrue: 'tinted ground',
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2ComponentThemes>(
        'components',
        components,
        defaultValue: const Fluent2ComponentThemes(),
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2Density>(
        'density',
        density,
        defaultValue: Fluent2Density.standard,
      ),
    );
    properties.add(
      DiagnosticsProperty<RawShapeScheme>(
        'shapeScheme',
        shapeScheme,
        defaultValue: _shapeSchemeOf(flavor),
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2Typeface>(
        'typeface',
        typeface,
        defaultValue: _typefaceOf(flavor),
      ),
    );
    properties.add(
      IterableProperty<String>(
        'fontFamilyFallback',
        fontFamilyFallback,
        defaultValue: const <String>[],
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2TypeRamp>(
        'typeRamp',
        _typeRamp,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2Typeface>(
        'monoTypeface',
        monoTypeface,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2Strokes>(
        'strokes',
        strokes,
        defaultValue: Fluent2Strokes.standard,
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2SpacingRamp>(
        'spacing',
        spacing,
        defaultValue: Fluent2SpacingRamp.standard,
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2MotionTokens>(
        'motion',
        motion,
        defaultValue: Fluent2MotionTokens.standard,
      ),
    );
    properties.add(
      EnumProperty<Fluent2IconFill>(
        'iconFill',
        iconFill,
        defaultValue: Fluent2IconFill.interactive,
      ),
    );
    properties.add(
      DiagnosticsProperty<RawTapTargets>(
        'tapTargets',
        tapTargets,
        defaultValue: null,
      ),
    );
    properties.add(DiagnosticsProperty<Fluent2Colors>('colors', colors));
    properties.add(
      DiagnosticsProperty<Fluent2SharedColors>('sharedColors', sharedColors),
    );
    properties.add(IterableProperty<Color>('brandVariants', brandVariants));
    properties.add(DiagnosticsProperty<Fluent2Shadows>('shadows', shadows));
    properties.add(
      DiagnosticsProperty<Fluent2Shadows>('brandShadows', brandShadows),
    );
  }
}

class _Fluent2Scope extends InheritedTheme {
  const _Fluent2Scope({
    required this.data,
    required this.dark,
    required super.child,
  });

  final Fluent2ThemeData data;
  final Fluent2ThemeData dark;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _Fluent2Scope(data: data, dark: dark, child: child);

  @override
  bool updateShouldNotify(_Fluent2Scope oldWidget) =>
      data != oldWidget.data || dark != oldWidget.dark;
}

/// Puts Fluent 2 in scope for everything under it, as Material's `Theme`
/// does. It is the whole install: put one in any app's `builder:`, under a
/// `MaterialApp`, a `CupertinoApp` or a `WidgetsApp`, and every look
/// installs the same way (`<Look>Theme(data: <Look>ThemeData...)`).
/// Under it, Flutter's own text field reads Fluent's caret, selection and
/// handles, with no text colour, splash or highlight; the default text style is
/// Fluent's `body1` and the default icon its first text colour at 20.
///
/// An `InheritedTheme`, so what a route or an overlay captures keeps the
/// Fluent 2 it was raised in. A nested one restyles a part of the tree.
/// `Fluent2Host` puts one at the root and paints the page's background.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => Fluent2Theme(
///     data: Fluent2ThemeData.lapis(MediaQuery.platformBrightnessOf(context)),
///     child: child!,
///   ),
///   home: const InboxPage(),
/// )
/// ```
class Fluent2Theme extends StatelessWidget {
  /// Scopes [data] over [child]; [darkData] is the theme a media background (chrome
  /// over a full-bleed photograph or video) draws in.
  const Fluent2Theme({
    super.key,
    required this.data,
    this.darkData,
    required this.child,
  });

  /// The theme for what is under it.
  final Fluent2ThemeData data;

  /// The dark theme of the same preset, for a media background; null is [data]
  /// when it is dark, else the dark of [data]'s preset (the default
  /// preset's when [data] was not built from one).
  final Fluent2ThemeData? darkData;

  /// What it styles.
  final Widget child;

  /// The theme in scope at [context]: the nearest [Fluent2Theme], else the
  /// default preset's light theme, as `Theme.of` falls back to Material's.
  /// What builds above the app's theme (a text selection's handles and menu
  /// in the root overlay, when the theme stands under `home:` rather than in
  /// the app's builder) so still draws. `context.fluent2Theme` is the same.
  static Fluent2ThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback.light;

  /// The theme in scope at [context], or null.
  static Fluent2ThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Fluent2Scope>()?.data;

  /// The dark theme of the preset in scope at [context]: what a media
  /// background draws its chrome in. With no theme above, the default preset's.
  static Fluent2ThemeData darkOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Fluent2Scope>()?.dark ??
      _fallback.dark;

  /// The default preset's themes, made once: what [of] and [darkOf] give
  /// with no theme above.
  static final ({Fluent2ThemeData light, Fluent2ThemeData dark}) _fallback = (
    light: Fluent2ThemeData.lapis(),
    dark: Fluent2ThemeData.lapis(Brightness.dark),
  );

  static Fluent2ThemeData _darkFor(Fluent2ThemeData data) {
    if (data.isDark) return data;
    return Fluent2ThemeData.lapis(Brightness.dark, data.flavor);
  }

  @override
  Widget build(BuildContext context) {
    Widget under = child;
    // The machinery under the look (a field's editable and its selection, a
    // calendar's dates, a sheet's route) needs Material's and Cupertino's
    // words, which an app may not give: under a CupertinoApp or a
    // WidgetsApp, or in a language it gives none for (flutter_localizations'
    // are another library's when the look runs on material_ui). It gets
    // them from the look (platform_words.dart) rather than a throw. The
    // override brings its locale's direction with it; the app's own stands,
    // so a right-to-left app stays right to left.
    final direction = Directionality.maybeOf(context);
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : [
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              fluent2MaterialWords,
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              fluent2CupertinoWords,
          ];
    if (missing.isNotEmpty) {
      under = Localizations.override(
        context: context,
        delegates: missing,
        child: direction == null
            ? under
            : Directionality(textDirection: direction, child: under),
      );
    }
    // Behaviour follows the platform of the Material theme round the look: the
    final platform = Theme.of(context).platform;
    return _Fluent2Scope(
      data: data,
      dark: darkData ?? _darkFor(data),
      child: Theme(
        data: _materialThemeFor(data, platform),
        child: DefaultTextStyle(
          style: data.body1,
          child: IconTheme(
            data: IconThemeData(color: data.textPrimary, size: 20),
            child: under,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Fluent2ThemeData>('data', data));
    properties.add(
      DiagnosticsProperty<Fluent2ThemeData>(
        'darkData',
        darkData,
        defaultValue: null,
      ),
    );
  }
}

/// Animates to a new [data] over [duration] (200 ms, as Material's
/// `AnimatedTheme`): the colours and the density blend through
/// [Fluent2ThemeData.lerp].
///
/// ```dart
/// AnimatedFluent2Theme(
///   data: Fluent2ThemeData.lapis(dark ? Brightness.dark : Brightness.light),
///   child: page,
/// )
/// ```
class AnimatedFluent2Theme extends ImplicitlyAnimatedWidget {
  /// Animates [child]'s theme to [data].
  const AnimatedFluent2Theme({
    super.key,
    required this.data,
    this.darkData,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to arrive at.
  final Fluent2ThemeData data;

  /// The media background's theme, as [Fluent2Theme.darkData]; not animated.
  final Fluent2ThemeData? darkData;

  /// What it styles.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedFluent2Theme> createState() =>
      _AnimatedFluent2ThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Fluent2ThemeData>('data', data));
  }
}

class _AnimatedFluent2ThemeState
    extends AnimatedWidgetBaseState<AnimatedFluent2Theme> {
  Fluent2ThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => Fluent2ThemeDataTween(begin: value as Fluent2ThemeData),
    ) as Fluent2ThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) => Fluent2Theme(
    data: _data!.evaluate(animation),
    darkData: widget.darkData,
    child: widget.child,
  );
}

/// A tween between two Fluent 2 themes, through [Fluent2ThemeData.lerp].
class Fluent2ThemeDataTween extends Tween<Fluent2ThemeData> {
  /// From [begin] to [end].
  Fluent2ThemeDataTween({super.begin, super.end});

  @override
  Fluent2ThemeData lerp(double t) => begin!.lerp(end, t);
}

/// The Material theme per Fluent 2 theme and platform, built once: a host
/// runs again on every navigation (the router's builder). The presets are
/// one instance per id and appearance, so this stays small.
final Map<TargetPlatform, Expando<ThemeData>> _materialThemes = {
  for (final p in TargetPlatform.values) p: Expando<ThemeData>('fluent2'),
};

ThemeData _materialThemeFor(Fluent2ThemeData t, TargetPlatform platform) =>
    _materialThemes[platform]![t] ??= _fluent2MaterialTheme(t, platform);

/// Every platform's page motion under a [Fluent2Theme], so none falls back to
/// Material's zoom or a slide a window wide: Fluent 2's own
/// ([Fluent2PageTransitionsBuilder]) everywhere, on iOS with ui_core's swipe
/// back from the screen's leading edge round it.
const _fluent2PageTransitions = PageTransitionsTheme(
  builders: fluent2PageTransitions,
);

/// The thin Material `ThemeData` the platform primitives under a
/// [Fluent2Theme] still read: a `Scaffold`'s background, a `TextField`'s
/// selection tint and cursor, a sheet's route, every page route's motion. No
/// token lives here; Fluent 2 components read [Fluent2ThemeData] through
/// `context.fluent2Theme`. Private: an app never sees a Material type in
/// Fluent 2's API.
ThemeData _fluent2MaterialTheme(Fluent2ThemeData t, TargetPlatform platform) =>
    ThemeData(
      useMaterial3: true,
      brightness: t.brightness,
      platform: platform,
      pageTransitionsTheme: _fluent2PageTransitions,
      // Material's own density (compact on a desktop) would move a
      // decorated field's words; Fluent 2's density is its own setting.
      visualDensity: VisualDensity.standard,
      fontFamily: t.typeface.family,
      package: t.typeface.package,
      fontFamilyFallback: t.fontFamilyFallback.isEmpty
          ? null
          : t.fontFamilyFallback,
      scaffoldBackgroundColor: t.background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: ColorScheme(
        brightness: t.brightness,
        primary: t.accent,
        onPrimary: t.onAccent,
        secondary: t.surfaceInverse,
        onSecondary: t.textInverse,
        error: t.danger,
        onError: t.onDanger,
        surface: t.surface,
        onSurface: t.textPrimary,
        outline: t.borderStrong,
        outlineVariant: t.border,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.textPrimary,
        selectionColor: t.colors.brandBackground2Pressed.withValues(alpha: 0.6),
        selectionHandleColor: t.accent,
      ),
      dividerTheme: DividerThemeData(color: t.border, thickness: 1),
    );

/// The theme in scope, read as `context.fluent2Theme`.
extension Fluent2ThemeContext on BuildContext {
  /// The Fluent 2 theme in scope: `Fluent2Theme.of(this)`, as in
  /// `context.fluent2Theme.colors.neutralBackground1`.
  Fluent2ThemeData get fluent2Theme => Fluent2Theme.of(this);
}

/// Steps along Fluent's type ramp that stay on it.
extension Fluent2TextStyle on TextStyle {
  /// Recolour a ramp step: `t.body1.c(t.textSecondary)`.
  TextStyle c(Color color) => copyWith(color: color);

  /// The regular cut (400).
  TextStyle get regular => copyWith(fontWeight: FontWeight.w400);

  /// The strong cut (Fluent's semibold, 600).
  TextStyle get strong => copyWith(fontWeight: FontWeight.w600);

  /// The stronger cut (Fluent's bold, 700).
  TextStyle get stronger => copyWith(fontWeight: FontWeight.w700);

  /// Figures of one width (Selawik's digits are already tabular; the
  /// feature is set so a fallback surface lines up too).
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// Set for figures in [theme]: tabular, in its
  /// [Fluent2ThemeData.monoTypeface] when it names one.
  TextStyle figuresIn(Fluent2ThemeData theme) => theme.figures(this);

  /// Set on a line [px] tall: `t.caption1.line(20)`.
  TextStyle line(double px) => copyWith(height: px / fontSize!);
}
