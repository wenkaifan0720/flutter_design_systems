// The theme-wide knobs beside the shape scheme: density and the typeface. Each falls back to the look's
// own when null, so a theme that sets none draws Comic as it was designed.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:ui_core/ui_core.dart';

import 'fonts.dart';

/// How compact the controls stand, as Material's `VisualDensity`: each step of [vertical] takes 4 from a control's
/// height and each step of [horizontal] 2 from its padding at either side, from -4 (tightest) to 4 (roomiest). The tap
/// target does not move: the smallest target in force ([comicTargetOf]) whatever the density, so a compact part stands
/// in the same target with space around it.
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
  /// Steps from the look's own: any number, as given (the presets stay between -2 and 0).
  const ComicDensity({this.horizontal = 0, this.vertical = 0});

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

/// The two parts the type is set in, each a ui_core `RawTypeface`: [display] for heads, numerals and the balance (the
/// look's Bangers), [text] for everything read (the look's Shantell Sans). A part names its family, the package that
/// bundles it (null for the app's own fonts) and its cap height, which sets its capitals on a control's middle; the
/// theme puts both in a `RawTypefaceScope`. An app's own fonts work when it declares them in its pubspec and loads them
/// before the first frame (`RawTypeface.fromAsset` reads the cap height from the file). Sizes follow the platform's
/// text scaling.
///
/// ```dart
/// final theme = ComicThemeData.offset().copyWith(
///   typeface: const ComicTypeface(display: ComicTypeface.shantellSans, text: ComicTypeface.shantellSans),
/// );
/// ```
@immutable
class ComicTypeface with Diagnosticable {
  /// The look's typefaces unless named: [display] letters titles, buttons and tabs, [text] sets the rest.
  const ComicTypeface({this.display = bangers, this.text = shantellSans});

  /// Bangers, bundled with Comic: capitals 0.721 of its size (its OS/2 `sCapHeight` over `unitsPerEm`).
  static const RawTypeface bangers = RawTypeface(
    family: 'Bangers',
    package: comicFontPackage,
    capHeight: 0.721,
  );

  /// Shantell Sans, bundled with Comic: capitals 0.700 of its size.
  static const RawTypeface shantellSans = RawTypeface(
    family: 'ShantellSans',
    package: comicFontPackage,
    capHeight: 0.700,
  );

  /// The look's: Bangers over Shantell Sans.
  static const ComicTypeface look = ComicTypeface();

  /// The display typeface: titles, buttons, tabs and lettering. Its cap height centres a control's one-line label.
  final RawTypeface display;

  /// The text typeface: body, fields and rows; a glyph the display typeface lacks comes from it when both share a package.
  final RawTypeface text;

  /// [display] and [text], for a `RawTypefaceScope`: every label below centres by its own typeface's capitals.
  List<RawTypeface> get typefaces => [display, text];

  /// This with the named typefaces changed.
  ComicTypeface copyWith({RawTypeface? display, RawTypeface? text}) =>
      ComicTypeface(display: display ?? this.display, text: text ?? this.text);

  /// Between [a] and [b]: the typefaces change at the middle.
  static ComicTypeface lerp(ComicTypeface a, ComicTypeface b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return t < .5 ? a : b;
  }

  @override
  bool operator ==(Object other) =>
      other is ComicTypeface && other.display == display && other.text == text;

  @override
  int get hashCode => Object.hash(display, text);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('display', display))
      ..add(DiagnosticsProperty<RawTypeface>('text', text));
  }
}

/// Comic's spacing: the space between and around things, on a 4-point grid, so a page's gaps and insets agree. Parts
/// take theirs from here; the fine steps under the grid ([hair], [fine], [nib]) set a mark against its border. A value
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

  /// 3: a pen nib, the step between a border and what it holds.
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
