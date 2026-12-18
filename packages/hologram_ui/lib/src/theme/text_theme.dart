import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'colors.dart';

/// The package that bundles Sora.
const String hologramFontPackage = 'hologram_ui';

/// Sora's family name.
const String hologramFontFamily = 'Sora';

/// Loads Sora, the typeface Hologram bundles, under the family the text
/// theme names, and the Lucide icon font its parts draw their glyphs from
/// ([HologramThemeData.lucide]).
///
/// An app needs no call: Flutter registers a package's fonts as it starts.
/// `flutter_test` doesn't, and draws text in its test font until a test loads
/// them; nor does a host that leaves the package's fonts out of its font
/// manifest to load them on demand.
///
/// ```dart
/// setUpAll(hologramLoadFonts);
/// ```
///
/// A font file that can't be loaded is reported by name, and the rest still
/// load: an app that waits for this before `runApp` always starts.
Future<void> hologramLoadFonts() => rawLoadFonts({
  'packages/$hologramFontPackage/$hologramFontFamily': [
    'packages/$hologramFontPackage/assets/fonts/Sora.ttf',
  ],
  // The family Lucide's icons name, as Flutter registers a package's font.
  'packages/lucide_icons_flutter/Lucide': const [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ],
});

/// [hologramLoadFonts] under the name it had before 5.0.0.
///
/// `dart fix --apply` renames it.
@Deprecated('Use hologramLoadFonts. This was deprecated in hologram_ui 5.0.0.')
Future<void> loadHologramFonts() => hologramLoadFonts();

/// Hologram's type: Sora, a geometric sans drawn for screens, solid and
/// crisp above the light in every preset.
///
/// Words are never part of the projection: they carry no raster, no bloom
/// and no flicker, so they read at every size and in every effect.
///
/// ```dart
/// Text('Today', style: HologramTheme.of(context).textTheme.title)
/// ```
///
/// {@category Text}
@immutable
class HologramTextTheme with Diagnosticable {
  /// Every style given.
  const HologramTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.secondary,
    required this.label,
    required this.labelSmall,
    required this.caption,
    required this.figure,
    this.typeface = sora,
  });

  /// Sora, bundled: its capitals 0.73 of its size (its OS/2 cap height, 730,
  /// over its 1000 units per em).
  static const RawTypeface sora = RawTypeface(
    family: hologramFontFamily,
    package: hologramFontPackage,
    capHeight: 0.73,
  );

  /// Hologram's type in [colors]' inks, set in [typeface] (Sora when null).
  ///
  /// An app's typeface gives its `capHeight` so labels centre on their
  /// capitals.
  factory HologramTextTheme.from(
    HologramColors colors, {
    RawTypeface? typeface,
  }) {
    final type = typeface ?? sora;
    final own = type == sora;
    TextStyle face(
      double size,
      double line, {
      FontWeight weight = FontWeight.w400,
      double tracking = 0,
      Color? color,
      List<FontFeature>? features,
    }) => TextStyle(
      inherit: false,
      fontFamily: own ? hologramFontFamily : type.family,
      package: own ? hologramFontPackage : type.package,
      fontFamilyFallback: type.fallback,
      fontSize: size,
      height: line / size,
      fontWeight: weight,
      fontVariations: own
          ? [FontVariation.weight(weight.value.toDouble())]
          : null,
      letterSpacing: tracking * size,
      color: color ?? colors.ink,
      fontFeatures: features,
      textBaseline: TextBaseline.alphabetic,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
    const figures = [FontFeature.tabularFigures()];
    return HologramTextTheme(
      typeface: type,
      display: face(34, 42, weight: FontWeight.w300, tracking: -0.02),
      headline: face(26, 34, weight: FontWeight.w300, tracking: -0.015),
      title: face(20, 28, weight: FontWeight.w500, tracking: -0.01),
      heading: face(16, 22, weight: FontWeight.w600),
      body: face(15, 22),
      bodyStrong: face(15, 22, weight: FontWeight.w600),
      secondary: face(13.5, 19, color: colors.inkMuted),
      label: face(14, 20, weight: FontWeight.w500, tracking: 0.005),
      labelSmall: face(12.5, 16, weight: FontWeight.w500, tracking: 0.01),
      caption: face(12, 16, color: colors.inkMuted, tracking: 0.01),
      figure: face(
        32,
        38,
        weight: FontWeight.w300,
        tracking: -0.02,
        features: figures,
      ),
    );
  }

  /// The face every style is set in.
  final RawTypeface typeface;

  /// The largest words: a launch screen, an empty state's figure.
  final TextStyle display;

  /// A page's name at the top of a large screen.
  final TextStyle headline;

  /// A page's, a dialog's or a card's title.
  final TextStyle title;

  /// A section's name, a row's first line.
  final TextStyle heading;

  /// Reading text.
  final TextStyle body;

  /// Reading text, emphasised.
  final TextStyle bodyStrong;

  /// A row's second line, a description.
  final TextStyle secondary;

  /// A control's words: a button, a tab, a field's label.
  final TextStyle label;

  /// A chip's, a badge's words.
  final TextStyle labelSmall;

  /// A hint, a timestamp, a counter.
  final TextStyle caption;

  /// A number shown large: a stat, a timer.
  final TextStyle figure;

  /// Between [a] and [b].
  static HologramTextTheme lerp(
    HologramTextTheme a,
    HologramTextTheme b,
    double t,
  ) {
    if (identical(a, b)) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return HologramTextTheme(
      typeface: t < 0.5 ? a.typeface : b.typeface,
      display: s(a.display, b.display),
      headline: s(a.headline, b.headline),
      title: s(a.title, b.title),
      heading: s(a.heading, b.heading),
      body: s(a.body, b.body),
      bodyStrong: s(a.bodyStrong, b.bodyStrong),
      secondary: s(a.secondary, b.secondary),
      label: s(a.label, b.label),
      labelSmall: s(a.labelSmall, b.labelSmall),
      caption: s(a.caption, b.caption),
      figure: s(a.figure, b.figure),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HologramTextTheme &&
      other.typeface == typeface &&
      other.display == display &&
      other.headline == headline &&
      other.title == title &&
      other.heading == heading &&
      other.body == body &&
      other.bodyStrong == bodyStrong &&
      other.secondary == secondary &&
      other.label == label &&
      other.labelSmall == labelSmall &&
      other.caption == caption &&
      other.figure == figure;

  @override
  int get hashCode => Object.hash(
    typeface,
    display,
    headline,
    title,
    heading,
    body,
    bodyStrong,
    secondary,
    label,
    labelSmall,
    caption,
    figure,
  );
}
