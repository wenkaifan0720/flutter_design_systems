/// Text styles, font loading and variable font axes for Material Expressive.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'components/content.dart' show ExpressiveTextRole;
import 'fonts.dart';
import 'internal/tokens/keys.g.dart';

export 'internal/tokens/keys.g.dart' show ExpressiveTypeKey;
import 'internal/tokens/token_types.g.dart';
import 'internal/tokens/typography_tokens.g.dart';
import 'internal/type/language_height.g.dart';

/// How tall a language's script runs: the category of a locale's
/// language.
///
/// Every category wears the tokens' line heights exactly, as Compose's
/// `MaterialExpressiveTheme` lays out every locale (`ExpressiveTypeScaleTokens` has
/// one line height per style, whatever the script). The category is
/// informational: a caller may read it, the type scale does not vary by it.
enum ExpressiveLanguageHeight {
  /// Latin, Greek, Cyrillic and the like.
  englishLike,

  /// Chinese, Japanese and Korean.
  dense,

  /// Scripts that run taller than Latin (Arabic and Hebrew, the Indic and
  /// South-East Asian scripts, Vietnamese's stacked diacritics).
  tall;

  /// The category of [locale]'s language.
  static ExpressiveLanguageHeight of(Locale locale) {
    final language = locale.languageCode;
    if (ExpressiveLanguageHeightTokens.denseLanguages.contains(language)) {
      return dense;
    }
    if (ExpressiveLanguageHeightTokens.tallLanguages.contains(language)) {
      return tall;
    }
    return englishLike;
  }

  /// A style's line height [token] in this category: the token, always.
  double lineHeight(ExpressiveSp token) => token;
}

/// The type scale of one theme: the 30 styles by [ExpressiveTypeKey]
/// ([of]) and by name.
///
/// A brand's typeface replaces the typefaces ([display], [text]): the typefaces
/// Expressive bundles ([robotoFlex], [jost]) come from where it bundles
/// them, an app's own from the app's assets or the `package` it names.
/// Roboto Flex draws Latin, Greek and Cyrillic; the typefaces an app ships for
/// the scripts it lacks (Japanese, Arabic) are a typeface's `fallback`:
///
/// ```dart
/// final type = const ExpressiveTextTheme().copyWith(
///   text: const RawTypeface(family: 'Inter'),
/// );
/// const world = ExpressiveTextTheme(
///   text: RawTypeface(
///     family: ExpressiveTextTheme.family,
///     fallback: ['NotoSansJP', 'NotoSansArabic'],
///     capHeight: 0.711,
///   ),
/// );
/// ```
@immutable
class ExpressiveTextTheme with Diagnosticable {
  /// A type scale of the given [languageHeight].
  const ExpressiveTextTheme({
    this.languageHeight = ExpressiveLanguageHeight.englishLike,
    this.display = robotoFlex,
    this.text = robotoFlex,
    this.overrides = const <ExpressiveTextRole, TextStyle>{},
  });

  /// The typeface of the display and headline styles: Roboto Flex
  /// ([robotoFlex]) unless the app gives its own. A typeface's `fallback` names
  /// the families that draw a letter it has no glyph for (the app's
  /// `'NotoSansJP'`, `'NotoSansArabic'`), and its `capHeight` the height of
  /// its capitals, by which every part centres its labels; a family
  /// ui_core's `RawCapCenter.knownCapHeights` lists needs none. A typeface
  /// Expressive bundles (`'RobotoFlex'`, `'Jost'`) named with no `package`
  /// comes from this package.
  ///
  /// ```dart
  /// const ExpressiveTextTheme(display: ExpressiveTextTheme.jost, text: RawTypeface(family: 'Inter', package: 'brand_fonts'))
  /// ```
  final RawTypeface display;

  /// The typeface of the title, body and label styles, as [display] is for the
  /// display and headline ones. The Material theme [ExpressiveHost] lays
  /// under the look's parts takes its `fallback`, as Material's
  /// `ThemeData.fontFamilyFallback` does: on the web a typeface the app loads
  /// at run time draws only where a style names it.
  final RawTypeface text;

  /// Styles laid over a role's three sizes (and their emphasized forms), as
  /// Material's `TextTheme` styles are given one by one: a heavier display
  /// (`FontWeight.w700`), tracked labels (`letterSpacing: 1.2`), an italic
  /// body. A `fontWeight` turns the variable font's weight axis too, a
  /// `fontSize` its optical size, unless the style gives its own
  /// `fontVariations`. The typeface itself comes from [display] and [text].
  /// Empty, the scale is Material's.
  final Map<ExpressiveTextRole, TextStyle> overrides;

  /// This scale with the supplied settings replaced.
  ExpressiveTextTheme copyWith({
    ExpressiveLanguageHeight? languageHeight,
    RawTypeface? display,
    RawTypeface? text,
    Map<ExpressiveTextRole, TextStyle>? overrides,
  }) => ExpressiveTextTheme(
    languageHeight: languageHeight ?? this.languageHeight,
    display: display ?? this.display,
    text: text ?? this.text,
    overrides: overrides ?? this.overrides,
  );

  /// The bundled variable Roboto Flex's family (declared in pubspec.yaml), in
  /// [expressiveFontPackage].
  static const String family = 'RobotoFlex';

  /// Roboto Flex, the typeface Expressive bundles and draws by default, its
  /// capitals at 0.711 of its size.
  static const RawTypeface robotoFlex = RawTypeface(
    family: family,
    package: expressiveFontPackage,
    capHeight: 0.711,
  );

  /// Jost, the geometric typeface Expressive bundles beside Roboto Flex (static
  /// weights 400, 500 and 600), centred as Roboto Flex is.
  static const RawTypeface jost = RawTypeface(
    family: 'Jost',
    package: expressiveFontPackage,
    capHeight: 0.711,
  );

  /// The typefaces Expressive bundles, which come from [expressiveFontPackage].
  static const Set<String> _bundled = <String>{family, 'Jost'};

  /// [typeface] as a style names it: a typeface Expressive bundles named with no
  /// package comes from Expressive's.
  static RawTypeface _resolved(RawTypeface typeface) =>
      typeface.package == null && _bundled.contains(typeface.family)
      ? RawTypeface(
          family: typeface.family,
          package: expressiveFontPackage,
          fallback: typeface.fallback,
          capHeight: typeface.capHeight,
        )
      : typeface;

  /// The typefaces in use, as the theme's `RawTypefaceScope` lists them: what
  /// centres each label by its own capitals.
  List<RawTypeface> get typefaces {
    final shown = _resolved(display);
    final body = _resolved(text);
    return shown == body ? [shown] : [shown, body];
  }

  /// The language-height category the line heights follow.
  final ExpressiveLanguageHeight languageHeight;

  /// This scale in [locale]'s language-height category.
  ExpressiveTextTheme forLocale(Locale locale) =>
      copyWith(languageHeight: ExpressiveLanguageHeight.of(locale));

  /// The style of [key].
  TextStyle of(ExpressiveTypeKey key) =>
      (_styles[this] ??= <ExpressiveTypeKey, TextStyle>{}).putIfAbsent(
        key,
        () => _build(key),
      );

  // Animation frames must not be kept alive by a process-wide value-keyed cache.
  static final _styles = Expando<Map<ExpressiveTypeKey, TextStyle>>();

  /// The nearest scale: font families and the locale do not interpolate.
  static ExpressiveTextTheme lerp(
    ExpressiveTextTheme a,
    ExpressiveTextTheme b,
    double t,
  ) => t < .5 ? a : b;

  TextStyle _build(ExpressiveTypeKey key) {
    final token = ExpressiveTypographyTokens.of(key);
    final double size = token.fontSize;
    final isDisplay =
        key.name.startsWith('display') || key.name.startsWith('headline');
    final weight = token.fontWeight;
    final face = _resolved(isDisplay ? display : text);
    final base = TextStyle(
      // The typeface under the name its package registers it by, rather than
      // through `package`, which would prefix the fallback families too:
      // those are the app's own.
      fontFamily: face.fontFamily,
      fontFamilyFallback: face.fallback.isEmpty ? null : face.fallback,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: token.letterSpacing,
      height: languageHeight.lineHeight(token.lineHeight) / token.fontSize,
      leadingDistribution: TextLeadingDistribution.even,
      fontVariations: <FontVariation>[
        FontVariation.weight(weight.value.toDouble()),
        FontVariation.opticalSize(size),
      ],
    );
    final over = overrides.isEmpty
        ? null
        : overrides[ExpressiveTextRole.values.firstWhere(
            (role) => key.name.startsWith(role.name),
          )];
    if (over == null) return base;
    final merged = base.merge(over);
    if (over.fontVariations != null) return merged;
    return merged.copyWith(
      fontVariations: <FontVariation>[
        FontVariation.weight((over.fontWeight ?? weight).value.toDouble()),
        FontVariation.opticalSize(merged.fontSize ?? size),
      ],
    );
  }

  /// Display, large.
  TextStyle get displayLarge => of(ExpressiveTypeKey.displayLarge);

  /// Display, medium.
  TextStyle get displayMedium => of(ExpressiveTypeKey.displayMedium);

  /// Display, small.
  TextStyle get displaySmall => of(ExpressiveTypeKey.displaySmall);

  /// Headline, large.
  TextStyle get headlineLarge => of(ExpressiveTypeKey.headlineLarge);

  /// Headline, medium.
  TextStyle get headlineMedium => of(ExpressiveTypeKey.headlineMedium);

  /// Headline, small.
  TextStyle get headlineSmall => of(ExpressiveTypeKey.headlineSmall);

  /// Title, large.
  TextStyle get titleLarge => of(ExpressiveTypeKey.titleLarge);

  /// Title, medium.
  TextStyle get titleMedium => of(ExpressiveTypeKey.titleMedium);

  /// Title, small.
  TextStyle get titleSmall => of(ExpressiveTypeKey.titleSmall);

  /// Body, large.
  TextStyle get bodyLarge => of(ExpressiveTypeKey.bodyLarge);

  /// Body, medium.
  TextStyle get bodyMedium => of(ExpressiveTypeKey.bodyMedium);

  /// Body, small.
  TextStyle get bodySmall => of(ExpressiveTypeKey.bodySmall);

  /// Label, large.
  TextStyle get labelLarge => of(ExpressiveTypeKey.labelLarge);

  /// Label, medium.
  TextStyle get labelMedium => of(ExpressiveTypeKey.labelMedium);

  /// Label, small.
  TextStyle get labelSmall => of(ExpressiveTypeKey.labelSmall);

  /// Display, large, emphasized.
  TextStyle get displayLargeEmphasized =>
      of(ExpressiveTypeKey.displayLargeEmphasized);

  /// Display, medium, emphasized.
  TextStyle get displayMediumEmphasized =>
      of(ExpressiveTypeKey.displayMediumEmphasized);

  /// Display, small, emphasized.
  TextStyle get displaySmallEmphasized =>
      of(ExpressiveTypeKey.displaySmallEmphasized);

  /// Headline, large, emphasized.
  TextStyle get headlineLargeEmphasized =>
      of(ExpressiveTypeKey.headlineLargeEmphasized);

  /// Headline, medium, emphasized.
  TextStyle get headlineMediumEmphasized =>
      of(ExpressiveTypeKey.headlineMediumEmphasized);

  /// Headline, small, emphasized.
  TextStyle get headlineSmallEmphasized =>
      of(ExpressiveTypeKey.headlineSmallEmphasized);

  /// Title, large, emphasized.
  TextStyle get titleLargeEmphasized =>
      of(ExpressiveTypeKey.titleLargeEmphasized);

  /// Title, medium, emphasized.
  TextStyle get titleMediumEmphasized =>
      of(ExpressiveTypeKey.titleMediumEmphasized);

  /// Title, small, emphasized.
  TextStyle get titleSmallEmphasized =>
      of(ExpressiveTypeKey.titleSmallEmphasized);

  /// Body, large, emphasized.
  TextStyle get bodyLargeEmphasized =>
      of(ExpressiveTypeKey.bodyLargeEmphasized);

  /// Body, medium, emphasized.
  TextStyle get bodyMediumEmphasized =>
      of(ExpressiveTypeKey.bodyMediumEmphasized);

  /// Body, small, emphasized.
  TextStyle get bodySmallEmphasized =>
      of(ExpressiveTypeKey.bodySmallEmphasized);

  /// Label, large, emphasized.
  TextStyle get labelLargeEmphasized =>
      of(ExpressiveTypeKey.labelLargeEmphasized);

  /// Label, medium, emphasized.
  TextStyle get labelMediumEmphasized =>
      of(ExpressiveTypeKey.labelMediumEmphasized);

  /// Label, small, emphasized.
  TextStyle get labelSmallEmphasized =>
      of(ExpressiveTypeKey.labelSmallEmphasized);

  @override
  bool operator ==(Object other) =>
      other is ExpressiveTextTheme &&
      other.languageHeight == languageHeight &&
      other.display == display &&
      other.text == text &&
      mapEquals(other.overrides, overrides);

  @override
  int get hashCode => Object.hash(
    languageHeight,
    display,
    text,
    Object.hashAllUnordered(
      overrides.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'display',
          display,
          defaultValue: robotoFlex,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'text',
          text,
          defaultValue: robotoFlex,
        ),
      )
      ..add(
        EnumProperty<ExpressiveLanguageHeight>(
          'languageHeight',
          languageHeight,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<ExpressiveTextRole, TextStyle>>(
          'overrides',
          overrides,
          defaultValue: const <ExpressiveTextRole, TextStyle>{},
        ),
      );
  }
}
