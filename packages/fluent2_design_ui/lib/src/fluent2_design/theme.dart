import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';
import 'component_themes.dart';
import 'fonts.dart';
import 'knobs.dart';
import 'parts/high_contrast.dart';
import 'parts/mobile_type.dart';
import 'parts/presets.g.dart';
import 'tokens.dart';

export 'colors.dart';
export 'component_themes.dart';
export 'knobs.dart';
export 'tokens.dart';

/// Fluent's spacing scale (`spacingHorizontal*` and `spacingVertical*`), and
/// two larger steps for page layouts.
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

  /// A layout step: the space between sections on the desktop.
  static const double x40 = 40;

  /// A layout step: the space under a page on the desktop.
  static const double x48 = 48;
}

/// Fluent's fixed `borderRadius*` values. The corners a theme can change are on
/// it, from [Fluent2ThemeData.radiusSmall] to [Fluent2ThemeData.radius2XLarge];
/// use those for your own components.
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

  /// Fluent's `borderRadiusCircular`: fully round ends, or a circle.
  static const double circular = 10000;
}

/// Fluent's stroke widths (`strokeWidth*`).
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

/// The sizes Fluent's icons are drawn in. A medium control uses 20.
abstract final class Fluent2IconSize {
  /// An icon of 12.
  static const double i12 = 12;

  /// An icon of 16.
  static const double i16 = 16;

  /// An icon of 20.
  static const double i20 = 20;

  /// An icon of 24.
  static const double i24 = 24;

  /// An icon of 28.
  static const double i28 = 28;

  /// An icon of 32.
  static const double i32 = 32;

  /// An icon of 48.
  static const double i48 = 48;
}

/// Fluent's durations and curves (`duration*` and `curve*`).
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

  /// Whether animations run: false when the user has asked the system for
  /// reduced motion.
  ///
  /// Call it in `build`. On iOS a change of the setting rebuilds the widget but
  /// doesn't call `didChangeDependencies`.
  static bool on(BuildContext context) => !rawReduceMotionOf(context);

  /// [duration], or zero with reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      on(context) ? duration : Duration.zero;

  /// The damping ratio of the springs that move dialogs and sheets: 1, so they
  /// never overshoot.
  static const double springDamping = 1;

  /// The stiffness of a spring that settles in about [gentle] (250 ms).
  static const double springGentle = 576;
}

/// Breakpoints, tap targets and page spacing.
abstract final class Fluent2Layout {
  /// The window width from which the desktop layout is used (Fluent's `xl`
  /// breakpoint): the navigation pane instead of the tab bar, a page margin of
  /// 24, and centred dialogs or side drawers instead of bottom sheets.
  static const double wide = 1024;

  /// The window width from which [Fluent2AppShell] shows a rail of icons
  /// instead of the tab bar (Fluent's `medium` breakpoint). The page margin
  /// stays 16 below [wide].
  static const double medium = 640;

  /// Fluent's least tap target: 24 by 24, for touch and mouse alike.
  /// `Fluent2Host` uses it unless the theme's `tapTargets` sets another.
  ///
  /// For larger targets, raise it for the whole app, here to 48 by 48 for
  /// touch:
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(
  ///   tapTargets: const RawTapTargets(touch: Size.square(48)),
  /// )
  /// ```
  ///
  /// or for one part of the page, inside `Fluent2Host`:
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

  /// The least height of a touch target here: 24, or what the app or the
  /// nearest `RawTapTargetScope` sets.
  static double hitTargetOf(BuildContext context) =>
      RawTapTargets.of(context).sizeFor(RawInput.touch).height;

  /// The height of a control's surface: [own]. On a touch platform it grows to
  /// [hitTargetOf] where the app sets that higher.
  static double controlExtent(BuildContext context, double own) =>
      padded(context) ? math.max(own, hitTargetOf(context)) : own;

  /// The least height of a row that can be pressed: [own], or [hitTargetOf]
  /// where the app sets that higher.
  static double rowOf(BuildContext context, [double own = 40]) =>
      math.max(own, hitTargetOf(context));

  /// The least tap target of a control here, for touch or mouse as [padded]
  /// says.
  static Size minTapTargetOf(BuildContext context) =>
      RawTapTargets.of(context)
          .sizeFor(padded(context) ? RawInput.touch : RawInput.pointer);

  /// Whether the platform is a touch platform: Android, iOS or Fuchsia.
  static bool padded(BuildContext context) =>
      switch (RawPlatformScope.of(context)) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => true,
        _ => false,
      };

  /// The width of the desktop navigation pane.
  static const double navPane = 260;

  /// Whether the window is at least [wide].
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wide;

  /// Whether a select, a date field or a menu opens as a popover beside its
  /// field rather than as a bottom sheet: from a window width of [medium], and
  /// at every width on a desktop platform.
  static bool popsOver(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= medium || !padded(context);

  /// The page margin here: 16, or 24 from [wide].
  static double gutter(BuildContext context) =>
      isWide(context) ? Fluent2Spacing.xxl : Fluent2Spacing.l;

  /// The space between cards and sections here: 12, or 16 from [wide].
  static double gap(BuildContext context) =>
      isWide(context) ? Fluent2Spacing.l : Fluent2Spacing.m;
}

/// The settings of Fluent's acrylic, the blurred material behind bars and
/// menus. `Fluent2Acrylic` draws it.
@immutable
final class Fluent2AcrylicRecipe with Diagnosticable {
  /// Acrylic from its settings.
  const Fluent2AcrylicRecipe({
    required this.tint,
    required this.tintOpacity,
    required this.luminosity,
    required this.luminosityOpacity,
    required this.blur,
    required this.noiseOpacity,
    required this.fallback,
  });

  /// The tint's colour.
  final Color tint;

  /// The opacity of [tint], 0 to 1.
  final double tintOpacity;

  /// The colour of the layer between the blur and the tint, which keeps text
  /// readable.
  final Color luminosity;

  /// The opacity of [luminosity], 0 to 1.
  final double luminosityOpacity;

  /// The blur's sigma, half the blur radius in CSS.
  final double blur;

  /// The opacity of the noise, 0 to 1.
  final double noiseOpacity;

  /// The solid colour used where nothing blurs.
  final Color fallback;

  /// The luminosity layer and the tint as one colour.
  Color get fill => Color.alphaBlend(
    tint.withValues(alpha: tintOpacity),
    luminosity.withValues(alpha: luminosityOpacity),
  );

  /// A copy with the given settings replaced.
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

  /// Between [a] and [b].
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

/// Fluent's shadows, from the lowest (`shadow2`) to the highest (`shadow64`).
@immutable
final class Fluent2Shadows with Diagnosticable {
  /// The six shadows.
  const Fluent2Shadows({
    required this.shadow2,
    required this.shadow4,
    required this.shadow8,
    required this.shadow16,
    required this.shadow28,
    required this.shadow64,
  });

  /// The lowest, for a disabled card or a chat bubble.
  final List<BoxShadow> shadow2;

  /// For a card.
  final List<BoxShadow> shadow4;

  /// For a hovered card, a toast and a tooltip.
  final List<BoxShadow> shadow8;

  /// For a menu and a popover.
  final List<BoxShadow> shadow16;

  /// For a bottom sheet.
  final List<BoxShadow> shadow28;

  /// For a dialog and a side drawer.
  final List<BoxShadow> shadow64;

  /// No shadows at all. Floating components get a border instead.
  static const Fluent2Shadows flat = Fluent2Shadows(
    shadow2: <BoxShadow>[],
    shadow4: <BoxShadow>[],
    shadow8: <BoxShadow>[],
    shadow16: <BoxShadow>[],
    shadow28: <BoxShadow>[],
    shadow64: <BoxShadow>[],
  );

  /// Fluent's shadows from its two shadow colours: [ambient] all around and
  /// [key] below.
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

  /// Between [a] and [b].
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

/// A CSS `box-shadow` as a Flutter shadow. [blur] is the blur radius in CSS.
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

/// What a badge, a message bar, a field's message or a toast says by its
/// colour.
enum Fluent2Tone {
  /// Neutral grey, for information.
  informative,

  /// The brand colour.
  brand,

  /// Green, for success.
  success,

  /// Amber, for a warning.
  warning,

  /// Red, for an error or something destructive.
  danger,

  /// Orange, for a serious warning that isn't an error yet.
  severe,
}

/// The colours of one [Fluent2Tone].
@immutable
final class Fluent2ToneColors with Diagnosticable {
  /// The five colours of a tone.
  const Fluent2ToneColors({
    required this.foreground,
    required this.solid,
    required this.onSolid,
    required this.tint,
    required this.border,
  });

  /// For text and icons, on [tint] or on the page.
  final Color foreground;

  /// The solid background.
  final Color solid;

  /// For text on [solid].
  final Color onSolid;

  /// The pale background of a message bar or a subtle badge.
  final Color tint;

  /// The border around [tint].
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

/// The theme: colours, text styles, corners, spacing, motion and the styles of
/// all components.
///
/// Start from Fluent's own ([Fluent2ThemeData.lapis]) or from your brand colour
/// ([Fluent2ThemeData.from]), and change it with [copyWith]. [Fluent2Theme]
/// gives it to the widgets below.
///
/// ```dart
/// final theme = Fluent2ThemeData.lapis(Brightness.dark).copyWith(
///   density: Fluent2Density.compact,
/// );
/// ```
@immutable
final class Fluent2ThemeData with Diagnosticable {
  /// A theme from every value. Usually [Fluent2ThemeData.lapis] or
  /// [Fluent2ThemeData.from] is easier.
  ///
  /// What isn't given is Fluent's own for [brightness]. [brandVariants] needs
  /// 16 shades.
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
    List<String> fontFamilyFallback = const [],
    Fluent2Device? device,
    @Deprecated('Use device. It goes in 6.0.') Fluent2Device? flavor,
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
         tintedBackground: tintedBackground ?? false,
         fontFamilyFallback: fontFamilyFallback,
         device: device ?? flavor ?? Fluent2Device.web,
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
    this.device = Fluent2Device.web,
    Color? webGround,
    bool? apple,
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
           (tintedBackground && device == Fluent2Device.web
               ? _neutralGround(brightness, colors)
               : background),
       // ignore: prefer_initializing_formals
       _apple = apple,
       // A private field takes the public name of its parameter.
       // ignore: prefer_initializing_formals
       _typeRamp = typeRamp;

  // The same theme with iOS's or Android's sizes.
  Fluent2ThemeData._on(Fluent2ThemeData t, {required bool apple})
    : this._(
        id: t.id,
        brightness: t.brightness,
        colors: t.colors,
        sharedColors: t.sharedColors,
        brandVariants: t.brandVariants,
        background: t.background,
        webGround: t._webGround,
        acrylic: t.acrylic,
        shadows: t.shadows,
        brandShadows: t.brandShadows,
        components: t.components,
        density: t.density,
        typeface: t.typeface == Fluent2Typeface.mobile
            ? fluent2MobileTypeface(apple: apple)
            : t.typeface,
        solidAcrylic: t.solidAcrylic,
        tintedBackground: t.tintedBackground,
        fontFamilyFallback: t.fontFamilyFallback,
        device: t.device,
        apple: apple,
        shapeScheme: t.shapeScheme,
        typeRamp: t._typeRamp,
        monoTypeface: t.monoTypeface,
        strokes: t.strokes,
        spacing: t.spacing,
        motion: t.motion,
        iconFill: t.iconFill,
        tapTargets: t.tapTargets,
      );

  /// Fluent's own theme, in its web blue. [device] chooses between the web's,
  /// the Windows and the phone's version.
  factory Fluent2ThemeData.lapis([
    Brightness brightness = Brightness.light,
    Fluent2Device device = Fluent2Device.web,
  ]) => _preset('lapis', brightness, device: device);

  /// The theme's name: `lapis` for Fluent's own.
  final String id;

  /// Whether the theme is light or dark.
  final Brightness brightness;

  /// All colours, by Fluent's token names, such as
  /// `t.colors.neutralBackground1`.
  final Fluent2Colors colors;

  /// Fluent's named colours for avatars, badges and tags.
  final Fluent2SharedColors sharedColors;

  /// The 16 shades of the brand colour, dark to light. [brand] gives one by its
  /// number.
  final List<Color> brandVariants;

  /// The colour behind the page.
  ///
  /// For Mica on Windows, turn it on for the window with a plugin and make this
  /// transparent:
  ///
  /// ```dart
  /// theme.copyWith(background: const Color(0x00000000))
  /// ```
  final Color background;

  /// The web version's page colour, for [copyWith] when the theme goes back to
  /// [Fluent2Device.web].
  final Color _webGround;

  /// Which Fluent 2 the components follow: the web's (the default), Windows
  /// 11's or the phone's. Changing it also changes the page colour, the font and the corners,
  /// unless you have set those.
  final Fluent2Device device;

  /// The old name of [device].
  @Deprecated('Use device. It goes in 6.0.')
  Fluent2Device get flavor => device;

  /// Whether a phone's design has iOS's sizes; null until [forPlatform].
  final bool? _apple;

  /// Whether [Fluent2Device.mobile] has iOS's sizes, not Android's.
  @internal
  bool get onApple => _apple ?? fluent2IsApple(defaultTargetPlatform);

  /// This theme with the sizes of [platform] where [device] is
  /// [Fluent2Device.mobile]. [Fluent2Theme] asks for it.
  @internal
  Fluent2ThemeData forPlatform(TargetPlatform platform) {
    if (device != Fluent2Device.mobile) return this;
    final apple = fluent2IsApple(platform);
    if (_apple == apple) return this;
    return apple ? _onIos : _onAndroid;
  }

  late final Fluent2ThemeData _onIos = Fluent2ThemeData._on(this, apple: true);
  late final Fluent2ThemeData _onAndroid = Fluent2ThemeData._on(
    this,
    apple: false,
  );

  /// The acrylic of bars and other floating surfaces.
  final Fluent2AcrylicRecipe acrylic;

  /// The neutral shadows.
  final Fluent2Shadows shadows;

  /// The brand-coloured shadows, used by the floating action button.
  final Fluent2Shadows brandShadows;

  /// The styles of the components, each empty unless set.
  final Fluent2ComponentThemes components;

  /// How compact the controls are; [Fluent2Density.standard] by default.
  final Fluent2Density density;

  /// The font of all text; Fluent2 Text by default, Segoe UI Variable with
  /// [Fluent2Device.windows] and the phone's own with [Fluent2Device.mobile].
  final Fluent2Typeface typeface;

  /// Fonts for characters that [typeface] lacks, for every text style. Empty by
  /// default.
  ///
  /// On the web, a font loaded at run time is only used when it is named here.
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(fontFamilyFallback: const ['NotoSansJP'])
  /// ```
  final List<String> fontFamilyFallback;

  /// Whether bars and other floating surfaces are solid instead of blurred, for
  /// slow devices or people who prefer less transparency. False by default.
  final bool solidAcrylic;

  /// Whether the page colour is tinted with the brand colour. False by default.
  /// No effect with [Fluent2Device.windows].
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(tintedBackground: true)
  /// ```
  final bool tintedBackground;

  /// The text styles, from [caption2] to [display]; Fluent's own in [typeface]
  /// unless given. A style without a colour gets `neutralForeground1`.
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(
  ///   typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 1.125),
  /// )
  /// ```
  late final Fluent2TypeRamp typeRamp =
      _typeRamp ??
      (device == Fluent2Device.mobile
          ? fluent2MobileRamp(typeface, apple: onApple)
          : Fluent2TypeRamp.from(typeface));
  final Fluent2TypeRamp? _typeRamp;

  /// The font for numbers in tables, charts, stats and dates. When null they
  /// use the text font with digits of equal width.
  final Fluent2Typeface? monoTypeface;

  /// The widths of borders and lines.
  final Fluent2Strokes strokes;

  /// The spaces inside and between components. [density] is added to a
  /// control's own padding.
  final Fluent2SpacingRamp spacing;

  /// The durations and curves of the animations. [Fluent2MotionTokens.none]
  /// turns them off; the system's reduced motion does so in any case.
  final Fluent2MotionTokens motion;

  /// When icons are drawn filled; [Fluent2IconFill.interactive] by default.
  final Fluent2IconFill iconFill;

  /// The least tap target of controls; 24 by 24 when null
  /// ([Fluent2Layout.tapTargets]). A larger one also makes rows and, on touch
  /// platforms, control surfaces grow.
  ///
  /// ```dart
  /// Fluent2ThemeData.lapis().copyWith(
  ///   tapTargets: const RawTapTargets(touch: Size.square(48)),
  /// )
  /// ```
  final RawTapTargets? tapTargets;

  /// [step] for numbers: digits of equal width, in [monoTypeface] when the
  /// theme has one.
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

  /// The corner radii. Fluent's own are 2, 4, 6, 8 and 12
  /// ([defaultShapeScheme]); on Windows a control has 4 and a floating surface
  /// 8 ([windowsShapeScheme]). The components read them as [radiusSmall] to
  /// [radius2XLarge].
  ///
  /// ```dart
  /// final rounder = Fluent2ThemeData.lapis().copyWith(
  ///   shapeScheme: Fluent2ThemeData.defaultShapeScheme.copyWith(
  ///     corners: Fluent2ThemeData.defaultShapeScheme.corners.scaled(2),
  ///   ),
  /// );
  /// ```
  final RawShapeScheme shapeScheme;

  /// The corners of Windows 11: 4 for controls, 8 for floating surfaces and 2
  /// for small marks.
  static const RawShapeScheme windowsShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 2,
      small: 4,
      medium: 4,
      large: 8,
      extraLarge: 8,
    ),
  );

  /// Fluent's own corners: 2, 4, 6, 8 and 12.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 2,
      small: 4,
      medium: 6,
      large: 8,
      extraLarge: 12,
    ),
  );

  /// Fluent's `borderRadiusSmall`, 2 by default: a check box or a tag.
  double get radiusSmall => shapeScheme.corners.extraSmall;

  /// Fluent's `borderRadiusMedium`, 4 by default: a button, a field or a card.
  double get radiusMedium => shapeScheme.corners.small;

  /// Fluent's `borderRadiusLarge`, 6 by default.
  double get radiusLarge => shapeScheme.corners.medium;

  /// Fluent's `borderRadiusXLarge`, 8 by default: a dialog or a sheet.
  double get radiusXLarge => shapeScheme.corners.large;

  /// Fluent's `borderRadius2XLarge`, 12 by default.
  double get radius2XLarge => shapeScheme.corners.extraLarge;

  /// Fluent's `caption2`: 10/14 regular.
  late final TextStyle caption2 = _ramp(typeRamp.caption2);

  /// `caption2Strong`: 10/14 semibold.
  late final TextStyle caption2Strong = _ramp(typeRamp.caption2Strong);

  /// `caption1`: 12/16 regular, for hints and times.
  late final TextStyle caption1 = _ramp(typeRamp.caption1);

  /// `caption1Strong`: 12/16 semibold.
  late final TextStyle caption1Strong = _ramp(typeRamp.caption1Strong);

  /// `caption1Stronger`: 12/16 bold.
  late final TextStyle caption1Stronger = _ramp(typeRamp.caption1Stronger);

  /// `body1`: 14/20 regular, the text of controls and rows.
  late final TextStyle body1 = _ramp(typeRamp.body1);

  /// `body1Strong`: 14/20 semibold, for button labels and row titles.
  late final TextStyle body1Strong = _ramp(typeRamp.body1Strong);

  /// `body1Stronger`: 14/20 bold.
  late final TextStyle body1Stronger = _ramp(typeRamp.body1Stronger);

  /// `body2`: 16/22 regular, for large controls and longer text.
  late final TextStyle body2 = _ramp(typeRamp.body2);

  /// `subtitle2`: 16/22 semibold, for a card's title.
  late final TextStyle subtitle2 = _ramp(typeRamp.subtitle2);

  /// `subtitle2Stronger`: 16/22 bold.
  late final TextStyle subtitle2Stronger = _ramp(typeRamp.subtitle2Stronger);

  /// `subtitle1`: 20/28 semibold, for a dialog's title.
  late final TextStyle subtitle1 = _ramp(typeRamp.subtitle1);

  /// `title3`: 24/32 semibold.
  late final TextStyle title3 = _ramp(typeRamp.title3);

  /// `title2`: 28/36 semibold, for a page's title on the desktop.
  late final TextStyle title2 = _ramp(typeRamp.title2);

  /// `title1`: 32/40 semibold.
  late final TextStyle title1 = _ramp(typeRamp.title1);

  /// `largeTitle`: 40/52 semibold.
  late final TextStyle largeTitle = _ramp(typeRamp.largeTitle);

  /// `display`: 68/92 semibold, for one large number or heading.
  late final TextStyle display = _ramp(typeRamp.display);

  /// For code: 13/20 regular in [monoTypeface], or in the bundled Cascadia Mono
  /// when that is null.
  late final TextStyle code = _ramp(
    (monoTypeface ?? const Fluent2Typeface(family: fluent2CodeFamily)).style(
      13,
      20,
      400,
      null,
    ),
  );

  TextStyle _ramp(TextStyle given) {
    final step = given.color == null
        ? given.copyWith(color: colors.neutralForeground1)
        : given;
    final families = rawWithKeySigns(fontFamilyFallback)!;
    return families.isEmpty ? step : _fallingBackOn(step, families);
  }

  /// [step] with [families] after its own fallback fonts. It is built anew
  /// because `TextStyle.copyWith` would look for them in the font's package.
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

  /// The style of a primary button.
  Fluent2Style get primaryButtonTheme => components.primaryButton;

  /// The style of a secondary button, the default kind.
  Fluent2Style get secondaryButtonTheme => components.secondaryButton;

  /// The style of an outline button.
  Fluent2Style get outlineButtonTheme => components.outlineButton;

  /// The style of a subtle button.
  Fluent2Style get subtleButtonTheme => components.subtleButton;

  /// The style of a transparent button.
  Fluent2Style get transparentButtonTheme => components.transparentButton;

  /// The style of an icon button.
  Fluent2Style get iconButtonTheme => components.iconButton;

  /// The style of a check box.
  Fluent2Style get checkboxTheme => components.checkbox;

  /// The style of a radio button.
  Fluent2Style get radioTheme => components.radio;

  /// The style of a switch.
  Fluent2Style get switchTheme => components.switchTheme;

  /// The style of a field.
  Fluent2Style get textFieldTheme => components.textField;

  /// The style of a tag.
  Fluent2Style get tagTheme => components.tag;

  /// The style of a slider.
  Fluent2Style get sliderTheme => components.slider;

  /// The style of a segmented control.
  Fluent2Style get segmentedButtonTheme => components.segmentedButton;

  /// The style of the tabs in a tab list.
  Fluent2Style get tabListTheme => components.tabList;

  /// The style of a card.
  Fluent2Style get cardTheme => components.card;

  /// The style of a list row.
  Fluent2Style get listItemTheme => components.listItem;

  /// The style of a dialog.
  Fluent2Style get dialogTheme => components.dialog;

  /// The style of a bottom sheet.
  Fluent2Style get bottomSheetTheme => components.bottomSheet;

  /// The style of a menu.
  Fluent2Style get menuTheme => components.menu;

  /// The style of a toast.
  Fluent2Style get toastTheme => components.toast;

  /// The style of a tooltip.
  Fluent2Style get tooltipTheme => components.tooltip;

  /// The style of a badge.
  Fluent2Style get badgeTheme => components.badge;

  /// The style of an avatar.
  Fluent2Style get avatarTheme => components.avatar;

  /// Whether the theme is dark.
  bool get isDark => brightness == Brightness.dark;

  /// One shade of the brand colour: 10 (darkest), 20 and so on to 160
  /// (lightest).
  Color brand(int shade) {
    assert(shade % 10 == 0 && shade >= 10 && shade <= 160, 'a ramp shade');
    return brandVariants[shade ~/ 10 - 1];
  }

  // --- ui_core's roles, as views of Fluent's aliases ---------------------------

  /// The background of cards, lists and fields: `neutralBackground1`.
  Color get surface => colors.neutralBackground1;

  /// The background of recessed areas and filled fields: `neutralBackground3`.
  Color get surfaceAlt => colors.neutralBackground3;

  /// The inverted background: `neutralBackgroundInverted`.
  Color get surfaceInverse => colors.neutralBackgroundInverted;

  /// Dividers and card borders: `neutralStroke2`.
  Color get border => colors.neutralStroke2;

  /// A control's border: `neutralStroke1`.
  Color get borderStrong => colors.neutralStroke1;

  /// The stronger border of fields, check boxes and switches:
  /// `neutralStrokeAccessible`.
  Color get edge => colors.neutralStrokeAccessible;

  /// The main text colour: `neutralForeground1`.
  Color get textPrimary => colors.neutralForeground1;

  /// The second text colour: `neutralForeground2`.
  Color get textSecondary => colors.neutralForeground2;

  /// The third text colour, for captions: `neutralForeground3`.
  Color get textTertiary => colors.neutralForeground3;

  /// The fourth and faintest text colour: `neutralForeground4`.
  Color get textQuiet => colors.neutralForeground4;

  /// The text colour of a disabled control: `neutralForegroundDisabled`.
  Color get textDisabled => colors.neutralForegroundDisabled;

  /// The text colour on [surfaceInverse]: `neutralForegroundInverted`.
  Color get textInverse => colors.neutralForegroundInverted;

  /// The brand colour as a background, as on a primary button:
  /// `brandBackground`.
  Color get accent => colors.brandBackground;

  /// The text colour on [accent]: `neutralForegroundOnBrand`.
  Color get onAccent => colors.neutralForegroundOnBrand;

  /// The pale brand colour, as behind a selected row: `brandBackground2`.
  Color get accentSubtle => colors.brandBackground2;

  /// The brand colour for text and icons: `brandForeground1`.
  Color get accentText => colors.brandForeground1;

  /// A link's colour: `brandForegroundLink`.
  Color get link => colors.brandForegroundLink;

  /// The outer line of the focus ring: `strokeFocus2`.
  Color get focus => colors.strokeFocus2;

  /// The dimming behind a dialog or a drawer: `backgroundOverlay`.
  Color get overlay => colors.backgroundOverlay;

  /// The text colour for success.
  Color get success => tone(Fluent2Tone.success).foreground;

  /// The text colour on a solid success background.
  Color get onSuccess => tone(Fluent2Tone.success).onSolid;

  /// The pale background for success.
  Color get successSubtle => tone(Fluent2Tone.success).tint;

  /// The text colour for a warning.
  Color get warning => tone(Fluent2Tone.warning).foreground;

  /// The pale background for a warning.
  Color get warningSubtle => tone(Fluent2Tone.warning).tint;

  /// The text colour for an error.
  Color get danger => tone(Fluent2Tone.danger).foreground;

  /// The text colour on a solid error background.
  Color get onDanger => tone(Fluent2Tone.danger).onSolid;

  /// The pale background for an error.
  Color get dangerSubtle => tone(Fluent2Tone.danger).tint;

  /// The colours of a tone: for text, a solid background, a pale one and its
  /// border.
  Fluent2ToneColors tone(Fluent2Tone tone) => switch (tone) {
    Fluent2Tone.informative => Fluent2ToneColors(
      foreground: colors.neutralForeground3,
      solid: colors.neutralBackground5,
      onSolid: colors.neutralForeground1,
      // Fluent's `neutralBackground3`; on a tinted ground in light mode its
      // step from white laid over the ground (4% ink), so a neutral message bar
      // stays a filled bar there rather than an empty frame.
      tint:
          tintedBackground &&
              device == Fluent2Device.web &&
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
    Fluent2Device device = Fluent2Device.web,
  }) {
    final dark = brightness == Brightness.dark;
    if (_presets[(id, brightness, device)] case final made?) return made;
    if (device != Fluent2Device.web) {
      return _presets[(id, brightness, device)] = _preset(
        id,
        brightness,
      ).copyWith(device: device);
    }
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
    return _presets[(id, brightness, device)] = built;
  }

  static final Map<(String, Brightness, Fluent2Device), Fluent2ThemeData>
  _presets = {};

  /// The page colour of the Windows version.
  static Color _micaFallback(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF202020)
      : const Color(0xFFF3F3F3);

  /// The page colour of [device], tinted with the brand colour when [tinted],
  /// but never on Windows.
  Color _groundOf(Fluent2Device device, bool tinted) =>
      device == Fluent2Device.windows
      ? _micaFallback(brightness)
      : tinted
      ? _ground(brightness, colors, brandVariants)
      : _webGround;

  static Fluent2Typeface _typefaceOf(Fluent2Device device) => switch (device) {
    Fluent2Device.web => Fluent2Typeface.look,
    Fluent2Device.windows => Fluent2Typeface.windows,
    Fluent2Device.mobile => Fluent2Typeface.mobile,
  };

  static RawShapeScheme _shapeSchemeOf(Fluent2Device device) =>
      device == Fluent2Device.windows ? windowsShapeScheme : defaultShapeScheme;

  /// The family name of the bundled Fluent2 Text.
  static const String face = fluent2FontPackage == null
      ? 'Fluent2 Text'
      : 'packages/$fluent2FontPackage/Fluent2 Text';

  /// A text style in the bundled font: [size], a line height of [line] pixels,
  /// [weight] and [color].
  static TextStyle type(double size, double line, int weight, Color color) =>
      Fluent2Typeface.look.style(size, line, weight, color);

  /// The page colour with [tintedBackground]: neutral, with [tint] of the
  /// lightest (light mode) or second darkest (dark mode) brand shade over it.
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

  /// The page colour without a tint.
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

  /// The acrylic in light mode.
  static const Fluent2AcrylicRecipe _acrylicLight = Fluent2AcrylicRecipe(
    tint: Color(0xFFFCFCFC),
    tintOpacity: 0,
    luminosity: Color(0xFFFCFCFC),
    luminosityOpacity: 0.85,
    blur: 15,
    noiseOpacity: 0.02,
    fallback: Color(0xFFF9F9F9),
  );

  /// The acrylic in dark mode.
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

  /// A theme from one [brand] colour, like `ColorScheme.fromSeed` for Material.
  /// It makes 16 shades with [brand] in the middle and uses them wherever
  /// Fluent uses its own blue; greys and status colours stay Fluent's.
  ///
  /// The colours aren't checked for contrast. To set single ones, pass `colors`
  /// to [copyWith].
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
    Fluent2Device? device,
    @Deprecated('Use device. It goes in 6.0.') Fluent2Device? flavor,
    Fluent2TypeRamp? typeRamp,
    bool? tintedBackground,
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
      device: device ?? flavor,
      typeRamp: typeRamp,
      tintedBackground: tintedBackground,
    );
  }

  /// This theme in high contrast: white on black, also in light mode, without
  /// shadows or transparency. Font, sizes, corners and density stay; your
  /// [components] styles are left out.
  ///
  /// [Fluent2Theme] switches to it by itself when the system asks for more
  /// contrast. You can offer it as a theme of its own too:
  ///
  /// ```dart
  /// Fluent2App(light: Fluent2ThemeData.lapis().highContrast, home: home)
  /// ```
  late final Fluent2ThemeData highContrast = Fluent2ThemeData._(
    id: id,
    brightness: Brightness.dark,
    colors: fluent2ContrastColors,
    sharedColors: fluent2ContrastShared,
    brandVariants: _contrastRamp,
    background: fluent2ContrastPage,
    device: device,
    apple: _apple,
    acrylic: _acrylicDark.copyWith(fallback: fluent2ContrastPage),
    shadows: Fluent2Shadows.flat,
    brandShadows: Fluent2Shadows.flat,
    solidAcrylic: true,
    components: _contrastComponents,
    density: density,
    typeface: typeface,
    fontFamilyFallback: fontFamilyFallback,
    shapeScheme: shapeScheme,
    typeRamp: _typeRamp,
    monoTypeface: monoTypeface,
    strokes: strokes,
    spacing: spacing,
    motion: motion,
    iconFill: iconFill,
    tapTargets: tapTargets,
  );

  static final List<Color> _contrastRamp = List.unmodifiable(
    List.filled(16, fluent2ContrastBright),
  );

  static const Fluent2ComponentThemes _contrastComponents =
      Fluent2ComponentThemes(
        badge: Fluent2Style(
          backgroundColor: WidgetStatePropertyAll(fluent2ContrastInk),
          foregroundColor: WidgetStatePropertyAll(fluent2ContrastPage),
        ),
        // A sheet stands on black like its page, so a line says where it
        // begins.
        bottomSheet: Fluent2Style(
          sideColor: WidgetStatePropertyAll(fluent2ContrastInk),
        ),
      );

  // --- ThemeData's shape -------------------------------------------------------

  /// A copy with the given values replaced. Component styles can be replaced
  /// all at once ([components]) or one by one.
  ///
  /// A new [device] or [tintedBackground] also changes the page colour, and a
  /// new [device] the font and the corners, unless you have set those.
  Fluent2ThemeData copyWith({
    Fluent2Device? device,
    @Deprecated('Use device. It goes in 6.0.') Fluent2Device? flavor,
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
    final was = this.device;
    final now = device ?? flavor ?? was;
    // What still stands at the old device's default moves to the new one's.
    T moved<T>(T? given, T current, T Function(Fluent2Device) own) =>
        given ?? (now != was && current == own(was) ? own(now) : current);
    final wasTinted = this.tintedBackground;
    final nowTinted = tintedBackground ?? wasTinted;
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
      device: now,
      apple: _apple,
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

  /// Between this theme and [other]. Colours, sizes, shadows and component
  /// styles blend; what can't blend, such as the font and the device, changes
  /// at the middle.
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
      device: near.device,
      apple: near._apple,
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
          other.device == device &&
          other._apple == _apple &&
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
    device,
    _apple,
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
      EnumProperty<Fluent2Device>(
        'device',
        device,
        defaultValue: Fluent2Device.web,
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
        defaultValue: _shapeSchemeOf(device),
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2Typeface>(
        'typeface',
        typeface,
        defaultValue: _typefaceOf(device),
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

class _Fluent2Scope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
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

/// Gives Fluent 2's theme to the widgets below, like Material's `Theme`. Put
/// one in the `builder` of any app; `Fluent2Host` already has one.
///
/// It also sets the default text style, icon size and selection colours. It
/// doesn't change Material widgets.
///
/// When the system asks for more contrast it uses
/// [Fluent2ThemeData.highContrast]. To prevent that, put a [MediaQuery] with
/// `highContrast: false` above it.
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
  /// Gives [data] to [child].
  const Fluent2Theme({
    super.key,
    required this.data,
    this.darkData,
    required this.child,
  });

  /// The theme.
  final Fluent2ThemeData data;

  /// The dark theme for controls over a photo or a video
  /// ([Fluent2MediaBackground]). When null, [data] if it is dark, or else
  /// Fluent's own dark theme, so give your own if you have changed the colours.
  final Fluent2ThemeData? darkData;

  /// The widgets that use the theme.
  final Widget child;

  /// The nearest theme, or Fluent's own light theme when there is none. The
  /// same as `context.fluent2Theme`.
  static Fluent2ThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback.light;

  /// The nearest theme, or null.
  static Fluent2ThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Fluent2Scope>()?.data;

  /// The dark theme for controls over a photo or a video; see [darkData].
  static Fluent2ThemeData darkOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Fluent2Scope>()?.dark ??
      _fallback.dark;

  /// What [of] and [darkOf] give when there is no theme.
  static final ({Fluent2ThemeData light, Fluent2ThemeData dark}) _fallback = (
    light: Fluent2ThemeData.lapis(),
    dark: Fluent2ThemeData.lapis(Brightness.dark),
  );

  static Fluent2ThemeData _darkFor(Fluent2ThemeData data) {
    if (data.isDark) return data;
    return Fluent2ThemeData.lapis(Brightness.dark, data.device);
  }

  @override
  Widget build(BuildContext context) {
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final platform = RawPlatformScope.of(context);
    final own = this.data.forPlatform(platform);
    final data = contrast ? own.highContrast : own;
    final dark = (darkData ?? _darkFor(own)).forPlatform(platform);
    return _Fluent2Scope(
      data: data,
      dark: contrast ? dark.highContrast : dark,
      child: DefaultSelectionStyle(
        cursorColor: data.textPrimary,
        selectionColor: data.colors.brandBackground2Pressed.withValues(
          alpha: 0.6,
        ),
        child: DefaultTextStyle(
          style: data.body1,
          child: IconTheme(
            data: IconThemeData(color: data.textPrimary, size: 20),
            child: child,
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

/// A [Fluent2Theme] that animates to a new [data], over 200 ms by default.
///
/// ```dart
/// AnimatedFluent2Theme(
///   data: Fluent2ThemeData.lapis(dark ? Brightness.dark : Brightness.light),
///   child: page,
/// )
/// ```
class AnimatedFluent2Theme extends ImplicitlyAnimatedWidget {
  /// Animates to [data] whenever it changes.
  const AnimatedFluent2Theme({
    super.key,
    required this.data,
    this.darkData,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme.
  final Fluent2ThemeData data;

  /// The dark theme, as [Fluent2Theme.darkData]; it isn't animated.
  final Fluent2ThemeData? darkData;

  /// The widgets that use the theme.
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

/// A tween between two themes, with [Fluent2ThemeData.lerp].
class Fluent2ThemeDataTween extends Tween<Fluent2ThemeData> {
  /// From [begin] to [end].
  Fluent2ThemeDataTween({super.begin, super.end});

  @override
  Fluent2ThemeData lerp(double t) => begin!.lerp(end, t);
}

/// Reads the theme as `context.fluent2Theme`.
extension Fluent2ThemeContext on BuildContext {
  /// The nearest theme, as in `context.fluent2Theme.colors.neutralBackground1`.
  Fluent2ThemeData get fluent2Theme => Fluent2Theme.of(this);
}

/// Short changes to a text style.
extension Fluent2TextStyle on TextStyle {
  /// In another colour: `t.body1.c(t.textSecondary)`.
  TextStyle c(Color color) => copyWith(color: color);

  /// In regular weight (400).
  TextStyle get regular => copyWith(fontWeight: FontWeight.w400);

  /// In semibold (600).
  TextStyle get strong => copyWith(fontWeight: FontWeight.w600);

  /// In bold (700).
  TextStyle get stronger => copyWith(fontWeight: FontWeight.w700);

  /// With digits of equal width.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// For numbers: digits of equal width, in [Fluent2ThemeData.monoTypeface]
  /// when [theme] has one.
  TextStyle figuresIn(Fluent2ThemeData theme) => theme.figures(this);

  /// With a line height of [px] pixels: `t.caption1.line(20)`.
  TextStyle line(double px) => copyWith(height: px / fontSize!);
}
