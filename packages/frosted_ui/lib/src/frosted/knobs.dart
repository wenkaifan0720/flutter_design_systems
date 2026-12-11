// The theme-wide knobs: the stroke widths, density and the controls' heights. Each is the look's own by default, so a theme that sets none
// draws Frosted as it was designed.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The widths every rim and rule is drawn at, in logical pixels: [hairline]
/// for the rules inside a part (a list's dividers, a key's hairlines),
/// [regular] for a part's glass edge, [heavy] for the focus light. Glass is
/// edged by a line of light, never a heavy stroke.
abstract final class FrostedStrokes {
  /// A rule inside a part: 1.
  static const double hairline = 1;

  /// A part's glass edge: 1.
  static const double regular = 1;

  /// The focus light's band: 2.
  static const double heavy = 2;
}

/// How compact the controls stand, as Material's `VisualDensity`: each step
/// of [vertical] takes 4 from a control's height (a key, a chip, a segment,
/// a toggle) and from a row's (a list's, a setting's, a form's, a menu's
/// option), and each step of [horizontal] 2 from its padding at either side,
/// -4 (tightest) to 4 (roomiest) as Flutter's are, or any step past them. A field's well moves with
/// the controls ([FrostedControlHeights]). As Flutter names them, [comfortable] is one step tighter than
/// [standard] and [compact] two. `FrostedHost.density` sets it for both
/// appearances. The touch target does not move: the base (40), whatever
/// the density, so a compact surface stands in the same target with space
/// around it.
///
/// ```dart
/// final theme = FrostedThemeData.opal().copyWith(
///   density: FrostedDensity.compact,
/// );
/// ```
@immutable
class FrostedDensity with Diagnosticable {
  /// Steps from the look's own: -4 to 4 are Flutter's, and a step past them
  /// is taken as given (a height keeps 16, a padding 4 or less as it was).
  const FrostedDensity({this.horizontal = 0, this.vertical = 0});

  /// The look's own.
  static const FrostedDensity standard = FrostedDensity();

  /// One step in: 4 off a control's height.
  static const FrostedDensity comfortable = FrostedDensity(
    horizontal: -1,
    vertical: -1,
  );

  /// Two steps in: 8 off a control's height, 4 off each side's padding.
  static const FrostedDensity compact = FrostedDensity(
    horizontal: -2,
    vertical: -2,
  );

  /// The platform's own, as Flutter's `VisualDensity.adaptivePlatformDensity`:
  /// [compact] on a desktop (macOS, Windows, Linux), [standard] on a phone or
  /// a tablet.
  static FrostedDensity get adaptivePlatformDensity =>
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux => compact,
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.fuchsia => standard,
      };

  /// The horizontal step.
  final double horizontal;

  /// The vertical step.
  final double vertical;

  /// What it adds to a control's height: 4 a step.
  double get heightDelta => vertical * 4;

  /// What it adds to a control's padding at either side: 2 a step.
  double get paddingDelta => horizontal * 2;

  /// [height] at this density, at least [least].
  double height(double height, {double least = 16}) =>
      math.max(least, height + heightDelta);

  /// [padding] at this density, its sides at least [least].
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

  /// This with either axis changed.
  FrostedDensity copyWith({double? horizontal, double? vertical}) =>
      FrostedDensity(
        horizontal: horizontal ?? this.horizontal,
        vertical: vertical ?? this.vertical,
      );

  /// Between [a] and [b].
  static FrostedDensity lerp(FrostedDensity a, FrostedDensity b, double t) =>
      identical(a, b)
      ? a
      : FrostedDensity(
          horizontal: lerpDouble(a.horizontal, b.horizontal, t)!,
          vertical: lerpDouble(a.vertical, b.vertical, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is FrostedDensity &&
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

/// The heights Frosted's controls stand at: one scale every control takes a
/// step of, so a field, a select and a button in one row stand as tall as
/// one another. [medium] is a control's own height (a button, an icon
/// button, a text field, a select, a date or time field, a combobox, the
/// segmented strip; a menu's or a select list's row, never under the touch
/// target), [small] a small one's (a small button or icon button, a chip),
/// [large] a large one's (a wide button, a large icon button). The density
/// moves every step together, 4 a step ([atDensity]); the touch target
/// round a control never moves. Every control keeps its capsule.
///
/// ```dart
/// final theme = FrostedThemeData(
///   controlHeights: const FrostedControlHeights(medium: 40),
/// );
/// ```
@immutable
class FrostedControlHeights with Diagnosticable {
  /// The steps at standard density.
  const FrostedControlHeights({
    this.small = 32,
    this.medium = 44,
    this.large = 48,
  });

  /// The look's own: 32, 44 and 48 at standard density.
  static const FrostedControlHeights look = FrostedControlHeights();

  /// A small control's height: a small button or icon button, a chip.
  final double small;

  /// A control's height: a button, an icon button, a field, a select, a date
  /// or time field, the segmented strip, a menu's row.
  final double medium;

  /// A large control's height: a wide button, a large icon button.
  final double large;

  /// These steps at [density], each at least 16: compact, on a desktop, takes
  /// 8 off each (24, 36 and 40 for the look's own).
  FrostedControlHeights atDensity(FrostedDensity density) =>
      density.vertical == 0
      ? this
      : FrostedControlHeights(
          small: density.height(small),
          medium: density.height(medium),
          large: density.height(large),
        );

  /// This scale with the named steps changed.
  FrostedControlHeights copyWith({
    double? small,
    double? medium,
    double? large,
  }) => FrostedControlHeights(
    small: small ?? this.small,
    medium: medium ?? this.medium,
    large: large ?? this.large,
  );

  /// Between [a] and [b].
  static FrostedControlHeights lerp(
    FrostedControlHeights a,
    FrostedControlHeights b,
    double t,
  ) => identical(a, b)
      ? a
      : FrostedControlHeights(
          small: lerpDouble(a.small, b.small, t)!,
          medium: lerpDouble(a.medium, b.medium, t)!,
          large: lerpDouble(a.large, b.large, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is FrostedControlHeights &&
      other.small == small &&
      other.medium == medium &&
      other.large == large;

  @override
  int get hashCode => Object.hash(small, medium, large);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('small', small, defaultValue: 32))
      ..add(DoubleProperty('medium', medium, defaultValue: 44))
      ..add(DoubleProperty('large', large, defaultValue: 48));
  }
}
