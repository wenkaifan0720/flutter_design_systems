/// Typefaces as a design system's theme holds them: a family, the package
/// that bundles it, its fallbacks and its cap height, so a label in it
/// centres its capitals ([RawCapCenter]) without a number of the design
/// system's.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:flutter/widgets.dart';

import 'cap_center.dart';

/// A typeface: [family] (null: the platform's own), the [package] that
/// bundles it, its [fallback] families and its [capHeight].
///
/// A design system's theme holds its typefaces as these (a body typeface, a
/// display typeface); an app gives its own the same way. [apply] puts the
/// typeface on a [TextStyle]; [RawTypefaceScope] tells every [RawCapCenter]
/// below it each typeface's cap height, so an app's typeface centres by its
/// own capitals, not the design system's.
///
/// ```dart
/// const RawTypeface(
///   family: 'Inter',
///   capHeight: 0.728,
/// ).apply(const TextStyle(fontSize: 14))
/// ```
///
/// {@category Styles & themes}
@immutable
class RawTypeface with Diagnosticable {
  /// A typeface of [family], bundled by [package] when given.
  const RawTypeface({
    this.family,
    this.package,
    this.fallback = const [],
    this.capHeight,
  });

  /// The family as the font's pubspec entry names it; null: the platform's
  /// own font.
  final String? family;

  /// The package that bundles the family's files; null: the app's own
  /// assets.
  final String? package;

  /// Families to draw a character [family] lacks, in order.
  final List<String> fallback;

  /// The height of its capitals as a fraction of its font size
  /// ([RawCapCenter.capHeightFactor]); null: [RawCapCenter.knownCapHeights]
  /// when it lists the family. [fromAsset] reads it from the font file.
  final double? capHeight;

  /// The family as a [TextStyle] names it: `packages/<package>/<family>`
  /// for a packaged font; null for the platform's.
  String? get fontFamily => switch ((family, package)) {
    (null, _) => null,
    (final family?, null) => family,
    (final family?, final package?) => 'packages/$package/$family',
  };

  /// [style] in this typeface: its family and fallbacks; the rest as it was.
  /// The platform's font (no [family]) leaves the style's family as it was.
  ///
  /// A style that names a package (a design system's packaged font) takes this
  /// typeface's own: [TextStyle.copyWith] would keep the style's package and
  /// prefix the new family and fallbacks with it, so the result is a new style
  /// that carries every other field.
  TextStyle apply(TextStyle style) => fontFamily == null && fallback.isEmpty
      ? style
      : TextStyle(
          inherit: style.inherit,
          color: style.color,
          backgroundColor: style.backgroundColor,
          fontSize: style.fontSize,
          fontWeight: style.fontWeight,
          fontStyle: style.fontStyle,
          letterSpacing: style.letterSpacing,
          wordSpacing: style.wordSpacing,
          textBaseline: style.textBaseline,
          height: style.height,
          leadingDistribution: style.leadingDistribution,
          locale: style.locale,
          foreground: style.foreground,
          background: style.background,
          shadows: style.shadows,
          fontFeatures: style.fontFeatures,
          fontVariations: style.fontVariations,
          decoration: style.decoration,
          decorationColor: style.decorationColor,
          decorationStyle: style.decorationStyle,
          decorationThickness: style.decorationThickness,
          debugLabel: style.debugLabel,
          // Each already as a style names it, its package's prefix included.
          fontFamily: fontFamily ?? style.fontFamily,
          fontFamilyFallback: fallback.isEmpty
              ? style.fontFamilyFallback
              : fallback,
          overflow: style.overflow,
        );

  /// The typeface of [family] whose file is [asset], its [capHeight] read
  /// from the file's own tables ([RawCapCenter.capHeightFactorOf]); null
  /// where the file declares none.
  ///
  /// ```dart
  /// final face = await RawTypeface.fromAsset(
  ///   'assets/fonts/Mine-Regular.ttf',
  ///   family: 'Mine',
  /// );
  /// ```
  static Future<RawTypeface> fromAsset(
    String asset, {
    required String family,
    String? package,
    List<String> fallback = const [],
    AssetBundle? bundle,
  }) async {
    final bytes = await (bundle ?? rootBundle).load(asset);
    return RawTypeface(
      family: family,
      package: package,
      fallback: fallback,
      capHeight: RawCapCenter.capHeightFactorOf(bytes),
    );
  }

  /// [a] before half way, [b] from there: a typeface does not blend.
  static RawTypeface lerp(RawTypeface a, RawTypeface b, double t) =>
      t < .5 ? a : b;

  /// Whether a [TextStyle.fontFamily] of [fontFamily] names this typeface: its
  /// own [fontFamily], or its bare [family] (a style that named it with no
  /// package).
  bool names(String? fontFamily) =>
      fontFamily == this.fontFamily ||
      (fontFamily != null && fontFamily == family);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawTypeface &&
          other.family == family &&
          other.package == package &&
          listEquals(other.fallback, fallback) &&
          other.capHeight == capHeight;

  @override
  int get hashCode =>
      Object.hash(family, package, Object.hashAll(fallback), capHeight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('family', family, defaultValue: null))
      ..add(StringProperty('package', package, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'fallback',
          fallback,
          defaultValue: const <String>[],
        ),
      )
      ..add(DoubleProperty('capHeight', capHeight, defaultValue: null));
  }
}

/// The typefaces in use below it, so each [RawCapCenter] finds its label's
/// cap height by the label's own family.
///
/// A design system's theme puts its typefaces here; an app adds its own with
/// [merge], over the design system's. A typeface the scope does not list
/// centres by [RawCapCenter.knownCapHeights], then by the factor its
/// [RawCapCenter] was given, then by the platform font's.
///
/// ```dart
/// RawTypefaceScope(
///   typefaces: const [RawTypeface(family: 'Mine', capHeight: 0.7)],
///   child: const Text('Save', style: TextStyle(fontFamily: 'Mine')),
/// )
/// ```
///
/// {@category Styles & themes}
class RawTypefaceScope extends InheritedWidget {
  /// The [typefaces] in use below it.
  const RawTypefaceScope({
    super.key,
    required this.typefaces,
    required super.child,
  });

  /// The typefaces in use below it; for a family, the first that names it
  /// wins.
  final List<RawTypeface> typefaces;

  /// [typefaces] over the enclosing scope's: an app's typefaces over its
  /// design system's.
  ///
  /// ```dart
  /// RawTypefaceScope.merge(
  ///   typefaces: const [RawTypeface(family: 'Mine', capHeight: 0.7)],
  ///   child: const Text('Save'),
  /// )
  /// ```
  static Widget merge({
    Key? key,
    required List<RawTypeface> typefaces,
    required Widget child,
  }) => Builder(
    key: key,
    builder: (context) => RawTypefaceScope(
      typefaces: [...typefaces, ...?maybeOf(context)?.typefaces],
      child: child,
    ),
  );

  /// The nearest scope, or null.
  static RawTypefaceScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawTypefaceScope>();

  /// The cap height the nearest scope gives [fontFamily] (a
  /// [TextStyle.fontFamily]: `packages/<package>/<family>` or the bare
  /// family); null when it lists no such typeface, or the typeface has no cap
  /// height.
  static double? capHeightOf(BuildContext context, String? fontFamily) =>
      capHeightIn(maybeOf(context)?.typefaces ?? const [], fontFamily);

  /// The cap height the first typeface of [typefaces] that names [fontFamily]
  /// gives; null when none does, or it gives none.
  static double? capHeightIn(List<RawTypeface> typefaces, String? fontFamily) {
    for (final face in typefaces) {
      if (face.names(fontFamily) && face.capHeight != null) {
        return face.capHeight;
      }
    }
    return null;
  }

  @override
  bool updateShouldNotify(RawTypefaceScope oldWidget) =>
      !listEquals(oldWidget.typefaces, typefaces);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<RawTypeface>('typefaces', typefaces));
  }
}
