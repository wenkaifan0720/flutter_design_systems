// The theme-wide knobs beside the shape scheme: density and the typeface. Each falls back to the look's
// own when null, so a theme that sets none draws Comic as it was designed.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'fonts.dart';

/// How compact the controls stand, as Material's `VisualDensity`: each step of [vertical] takes 4 from a control's
/// height and each step of [horizontal] 2 from its padding at either side, from -4 (tightest) to 4 (roomiest). The tap
/// target does not move: the floor in force ([ComicTapTarget.targetOf]) whatever the density, so a compact face stands
/// in the same target with room around it.
///
/// The presets run from the roomiest to the tightest: [standard] (the look's own, no step), [comfortable] (one step in)
/// and [compact] (two steps in). An app sets one on its host (`ComicHost(density: ComicDensity.compact, ...)`) or on a
/// theme it builds.
///
/// ```dart
/// final theme = ComicThemeData.offset().copyWith(density: ComicDensity.compact);
/// ```
@immutable
class ComicDensity with Diagnosticable {
  /// Steps from the look's own, each between -4 and 4.
  const ComicDensity({this.horizontal = 0, this.vertical = 0})
    : assert(horizontal >= -4 && horizontal <= 4),
      assert(vertical >= -4 && vertical <= 4);

  /// The look's own, and the roomiest preset.
  static const ComicDensity standard = ComicDensity();

  /// One step in: 4 off a control's height, 2 off each side's padding.
  static const ComicDensity comfortable = ComicDensity(
    horizontal: -1,
    vertical: -1,
  );

  /// Two steps in: 8 off a control's height, 4 off each side's padding.
  static const ComicDensity compact = ComicDensity(
    horizontal: -2,
    vertical: -2,
  );

  /// The horizontal step, from -4 to 4: each step adds 2 to a control's padding at either side.
  final double horizontal;

  /// The vertical step, from -4 to 4: each step adds 4 to a control's height.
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

  /// This with either density axis changed.
  ComicDensity copyWith({double? horizontal, double? vertical}) => ComicDensity(
    horizontal: horizontal ?? this.horizontal,
    vertical: vertical ?? this.vertical,
  );

  /// Between [a] and [b].
  static ComicDensity lerp(ComicDensity a, ComicDensity b, double t) =>
      identical(a, b)
      ? a
      : ComicDensity(
          horizontal: lerpDouble(a.horizontal, b.horizontal, t)!,
          vertical: lerpDouble(a.vertical, b.vertical, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is ComicDensity &&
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

/// The two faces the type is set in: [display] for heads, numerals and the balance (the look's Bangers), [text] for
/// everything read (the look's ShantellSans), each from [displayPackage] and [textPackage] (the package that bundles it,
/// null for the app's own fonts). The look's faces are the default; an app's own fonts work when it declares them in
/// its pubspec and loads them before the first frame. Each face's cap height ([displayCapHeight], [textCapHeight]) sets
/// its capitals on a control's middle: name it with the face. Sizes follow the platform's text scaling.
///
/// ```dart
/// final theme = ComicThemeData.offset().copyWith(
///   typeface: const ComicTypeface(display: 'ShantellSans', text: 'ShantellSans', displayCapHeight: 0.700),
/// );
/// ```
@immutable
class ComicTypeface with Diagnosticable {
  /// The look's faces unless named.
  const ComicTypeface({
    this.display = 'Bangers',
    this.text = 'ShantellSans',
    this.displayPackage = comicFontPackage,
    this.textPackage = comicFontPackage,
    this.displayCapHeight = 0.721,
    this.textCapHeight = 0.700,
  });

  /// The app's own faces, from its own assets: no package.
  const ComicTypeface.app({
    required this.display,
    required this.text,
    this.displayCapHeight = 0.7,
    this.textCapHeight = 0.7,
  }) : displayPackage = null,
       textPackage = null;

  /// The look's: Bangers over ShantellSans, at the look's sizes.
  static const ComicTypeface look = ComicTypeface();

  /// The display face's family.
  final String display;

  /// The text face's family.
  final String text;

  /// The package that bundles [display]; null for the app's own.
  final String? displayPackage;

  /// The package that bundles [text]; null for the app's own.
  final String? textPackage;

  /// The height of [display]'s capitals as a fraction of its size: the font's OS/2 `sCapHeight` over its
  /// `unitsPerEm` (Bangers 0.721). A control's one-line label is drawn with its capitals on its face's middle by it.
  final double displayCapHeight;

  /// The height of [text]'s capitals as a fraction of its size, as [displayCapHeight] (Shantell Sans 0.700).
  final double textCapHeight;

  /// This with the named parts changed.
  ComicTypeface copyWith({
    String? display,
    String? text,
    double? displayCapHeight,
    double? textCapHeight,
  }) => ComicTypeface(
    display: display ?? this.display,
    text: text ?? this.text,
    displayPackage: displayPackage,
    textPackage: textPackage,
    displayCapHeight: displayCapHeight ?? this.displayCapHeight,
    textCapHeight: textCapHeight ?? this.textCapHeight,
  );

  /// Between [a] and [b]: the faces change at the middle.
  static ComicTypeface lerp(ComicTypeface a, ComicTypeface b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    final faces = t < .5 ? a : b;
    return ComicTypeface(
      display: faces.display,
      text: faces.text,
      displayPackage: faces.displayPackage,
      textPackage: faces.textPackage,
      displayCapHeight: faces.displayCapHeight,
      textCapHeight: faces.textCapHeight,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicTypeface &&
      other.display == display &&
      other.text == text &&
      other.displayPackage == displayPackage &&
      other.textPackage == textPackage &&
      other.displayCapHeight == displayCapHeight &&
      other.textCapHeight == textCapHeight;

  @override
  int get hashCode => Object.hash(
    display,
    text,
    displayPackage,
    textPackage,
    displayCapHeight,
    textCapHeight,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('display', display));
    properties.add(StringProperty('text', text));
    properties.add(DoubleProperty('displayCapHeight', displayCapHeight));
    properties.add(DoubleProperty('textCapHeight', textCapHeight));
  }
}

/// Comic's spacing: the room between and around things, on a 4-point grid, so a page's gaps and insets agree. Parts
/// take theirs from here; the fine steps under the grid ([hair], [fine], [nib]) set a mark against its rim. A value
/// off the grid is an optical one, named where it is used, with its reason.
///
/// ```dart
/// Padding(padding: const EdgeInsets.all(ComicSpace.near), child: Text('Issue 12'))
/// ```
abstract final class ComicSpace {
  /// 1: a hairline's nudge.
  static const double hair = 1;

  /// 2: a mark's breath against its neighbour.
  static const double fine = 2;

  /// 3: a pen nib, the step between a rim and what it holds.
  static const double nib = 3;

  /// 4: words against their glyph, a tag's inset.
  static const double tight = 4;

  /// 8: a label over its field, chips beside each other.
  static const double close = 8;

  /// 12: a part's inset, items in a list.
  static const double near = 12;

  /// 16: a panel's inset, fields side by side.
  static const double gap = 16;

  /// 20: fields down a form.
  static const double wide = 20;

  /// 24: a raised panel's inset, a desktop page's top.
  static const double room = 24;

  /// 32: sections down a page, a desktop page's margin.
  static const double tier = 32;

  /// 40: around an empty state, columns apart.
  static const double spread = 40;
}
