// The theme's two settings beside its colours: the density and the typeface.
// Each falls back to Fluent 2's own when unset, so a theme that sets none
// draws Fluent 2 as it was designed.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawDevice, RawPlatformScope;

import 'fonts.dart';
import 'parts/mobile_type.dart';

/// Which of Fluent's designs a theme shows: the one for the web, the default,
/// the one for Windows 11 or the one for phones.
///
/// It sets the background, borders, corners, font and sizes. What you set
/// yourself still wins. A window's width still chooses between a bar and a
/// sidebar, and a finger or a mouse how a component answers.
///
/// ```dart
/// Fluent2App(device: Fluent2Device.windows, home: const Text('Inbox'))
/// ```
enum Fluent2Device {
  /// Fluent 2 for the web, as in Fluent UI React.
  web,

  /// Fluent 2 for Windows 11, as in WinUI 3.
  windows,

  /// Fluent 2 for phones and tablets, as in Fluent UI Apple and Fluent UI
  /// Android: larger text and controls, in the phone's own font. iOS and
  /// Android have their own sizes; the platform at the theme picks them
  /// ([RawPlatformScope.of]), iOS's on a Mac.
  mobile;

  /// The design for the device at [context]: [mobile] on a phone or a tablet,
  /// also in its browser, [windows] in an app on Windows, and [web] elsewhere.
  ///
  /// [context] is rebuilt when the answer changes.
  ///
  /// ```dart
  /// class InboxApp extends StatelessWidget {
  ///   const InboxApp({super.key});
  ///
  ///   @override
  ///   Widget build(BuildContext context) => Fluent2App(
  ///     device: Fluent2Device.adaptive(context),
  ///     home: const Text('Inbox'),
  ///   );
  /// }
  /// ```
  static Fluent2Device adaptive(BuildContext context) {
    if (RawDevice.of(context) != RawDevice.desktop) return mobile;
    return !kIsWeb && RawPlatformScope.of(context) == TargetPlatform.windows
        ? windows
        : web;
  }

  /// [windows] on Windows, also in a browser, else [web].
  @Deprecated('Use Fluent2Device.adaptive(context). It goes in 6.0.')
  static Fluent2Device get adaptivePlatformFlavor =>
      defaultTargetPlatform == TargetPlatform.windows ? windows : web;
}

/// The old name of [Fluent2Device].
@Deprecated('Use Fluent2Device. It goes in 6.0.')
typedef Fluent2Flavor = Fluent2Device;

/// How compact the controls are, like Material's `VisualDensity`. Each step of
/// [vertical] changes a control's height by 4, and each step of [horizontal]
/// the padding at each side by 2. Tap targets don't change.
///
/// A theme is [standard] on every platform unless it sets another; see
/// [adaptivePlatformDensity].
///
/// ```dart
/// final theme = Fluent2ThemeData.lapis().copyWith(
///   density: Fluent2Density.compact,
/// );
/// ```
@immutable
class Fluent2Density with Diagnosticable {
  /// Steps from Fluent's own sizes, each between -4 (tightest) and 4
  /// (roomiest).
  const Fluent2Density({this.horizontal = 0, this.vertical = 0})
    : assert(horizontal >= -4 && horizontal <= 4),
      assert(vertical >= -4 && vertical <= 4);

  /// Fluent's own sizes.
  static const Fluent2Density standard = Fluent2Density();

  /// [compact] on macOS, Windows and Linux, [standard] on Android, iOS and
  /// Fuchsia. A theme only uses it if you set it.
  static Fluent2Density get adaptivePlatformDensity =>
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => compact,
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => standard,
      };

  /// One step tighter: controls 4 lower, with 2 less padding at each side. As
  /// with Flutter's `VisualDensity.comfortable`, this is tighter than
  /// [standard], not roomier; use positive steps for that.
  static const Fluent2Density comfortable = Fluent2Density(
    horizontal: -1,
    vertical: -1,
  );

  /// Two steps tighter: controls 8 lower, with 4 less padding at each side.
  static const Fluent2Density compact = Fluent2Density(
    horizontal: -2,
    vertical: -2,
  );

  /// The horizontal steps.
  final double horizontal;

  /// The vertical steps.
  final double vertical;

  /// What it adds to a control's height.
  double get heightDelta => vertical * 4;

  /// What it adds to a control's padding at each side.
  double get paddingDelta => horizontal * 2;

  /// [height] at this density, but never under [least].
  double height(double height, {double least = 16}) =>
      math.max(least, height + heightDelta);

  /// [padding] at this density, its sides never under [least].
  EdgeInsets padding(EdgeInsets padding, {double least = 4}) {
    if (horizontal == 0 && vertical == 0) return padding;
    double h(double v) => math.max(math.min(least, v), v + paddingDelta);
    double v(double x) => math.max(math.min(least / 2, x), x + vertical);
    return EdgeInsets.fromLTRB(
      h(padding.left),
      v(padding.top),
      h(padding.right),
      v(padding.bottom),
    );
  }

  /// Between [a] and [b].
  static Fluent2Density lerp(Fluent2Density a, Fluent2Density b, double t) =>
      identical(a, b)
      ? a
      : Fluent2Density(
          horizontal: lerpDouble(a.horizontal, b.horizontal, t)!,
          vertical: lerpDouble(a.vertical, b.vertical, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is Fluent2Density &&
      other.horizontal == horizontal &&
      other.vertical == vertical;

  @override
  int get hashCode => Object.hash(horizontal, vertical);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('horizontal', horizontal, defaultValue: 0));
    properties.add(DoubleProperty('vertical', vertical, defaultValue: 0));
  }
}

/// The font of all text: [family] from [package]. The default is the bundled
/// Fluent2 Text.
///
/// For a font of your own, use [Fluent2Typeface.app], declare the font in your
/// pubspec and load it before the first frame.
///
/// ```dart
/// final theme = Fluent2ThemeData.lapis().copyWith(
///   typeface: const Fluent2Typeface.app(family: 'Inter'),
/// );
/// ```
@immutable
class Fluent2Typeface with Diagnosticable {
  /// Fluent2 Text unless given.
  const Fluent2Typeface({
    this.family = 'Fluent2 Text',
    this.package = fluent2FontPackage,
  });

  /// A font from the app's own assets.
  const Fluent2Typeface.app({required this.family}) : package = null;

  /// The bundled Fluent2 Text.
  static const Fluent2Typeface look = Fluent2Typeface();

  /// Segoe UI Variable, the Windows 11 font, which comes with the system and
  /// isn't bundled. Where it is missing, Segoe UI is used, then Fluent2 Text.
  /// The default with [Fluent2Device.windows].
  static const Fluent2Typeface windows = _Fluent2WindowsTypeface();

  /// The phone's own font, which isn't bundled: San Francisco on iOS and
  /// macOS, Roboto elsewhere. Where it is missing, Fluent2 Text is used. The
  /// default with [Fluent2Device.mobile], whose theme follows a
  /// [RawPlatformScope] too.
  static Fluent2Typeface get mobile =>
      fluent2MobileTypeface(apple: fluent2IsApple(defaultTargetPlatform));

  /// The font family.
  final String family;

  /// The package that bundles [family]; null for the app's own fonts.
  final String? package;

  /// A text style in this font: [size], a line height of [line] pixels,
  /// [weight] and [color]. With a null [color] the theme's text colour applies.
  TextStyle style(double size, double line, int weight, Color? color) =>
      TextStyle(
        // Under its registered name and with no `package:`: a style keeps its
        // package under another (TextStyle.merge), which would put it before
        // an app's own family.
        fontFamily: package == null ? family : 'packages/$package/$family',
        fontSize: size,
        height: line / size,
        fontWeight: FontWeight(weight),
        letterSpacing: 0,
        leadingDistribution: TextLeadingDistribution.even,
        color: color,
      );

  /// A copy with another [family].
  Fluent2Typeface copyWith({String? family}) =>
      Fluent2Typeface(family: family ?? this.family, package: package);

  /// [a] in the first half, [b] in the second.
  static Fluent2Typeface lerp(Fluent2Typeface a, Fluent2Typeface b, double t) =>
      t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is Fluent2Typeface &&
      other.runtimeType == runtimeType &&
      other.family == family &&
      other.package == package;

  @override
  int get hashCode => Object.hash(family, package);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('family', family));
    properties.add(StringProperty('package', package, defaultValue: null));
  }
}

/// [Fluent2Typeface.windows].
final class _Fluent2WindowsTypeface extends Fluent2Typeface {
  const _Fluent2WindowsTypeface()
    : super(family: 'Segoe UI Variable Text', package: null);

  static const String _bundled = fluent2FontPackage == null
      ? 'Fluent2 Text'
      : 'packages/$fluent2FontPackage/Fluent2 Text';

  @override
  TextStyle style(double size, double line, int weight, Color? color) =>
      TextStyle(
        fontFamily: size <= 12
            ? 'Segoe UI Variable Small'
            : size < 20
            ? 'Segoe UI Variable Text'
            : 'Segoe UI Variable Display',
        fontFamilyFallback: const ['Segoe UI Variable', 'Segoe UI', _bundled],
        fontSize: size,
        height: line / size,
        fontWeight: FontWeight(weight),
        letterSpacing: 0,
        leadingDistribution: TextLeadingDistribution.even,
        color: color,
      );

  @override
  bool operator ==(Object other) => other is _Fluent2WindowsTypeface;

  @override
  int get hashCode => (_Fluent2WindowsTypeface).hashCode;
}
