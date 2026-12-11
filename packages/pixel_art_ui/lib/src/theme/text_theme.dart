import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/grid.dart';
import 'fonts.dart';

TextStyle _style(PixelFace face, int scale, {bool tight = false}) {
  final line = tight ? face.tightLine : face.line;
  return TextStyle(
    fontFamily: pixelRegisteredFamily(face.family),
    fontFamilyFallback: face.fallback,
    fontSize: face.em * scale * PixelGrid.defaultArtPixel,
    height: line / face.em,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0,
    fontFeatures: const [FontFeature.disable('kern')],
  );
}

/// Pixel's type: pixel faces at whole multiples of their pixels.
///
/// Each style is given at Pixel's art pixel of 2 logical pixels: the body is
/// the 10-pixel face at 20 (one font pixel an art pixel), a title the
/// 12-pixel face at 24. `PixelTheme.of` hands them out made for the view:
/// sized so a font pixel is a whole number of device pixels, and climbed to
/// the face and multiple nearest the reader's text size (the 10-pixel face
/// becomes the 12-pixel one at 130 %, the 10 at twice its pixels at 200 %).
/// A style in a typeface that is not a pixel face (an app's own body font)
/// scales as usual.
///
/// ```dart
/// Text('Due today', style: PixelTheme.of(context).textTheme.label)
/// ```
///
/// {@category Text}
@immutable
class PixelTextTheme with Diagnosticable {
  /// A text theme of the given styles.
  const PixelTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.caption,
  });

  /// Pixel's own: Fusion Pixel's 12-pixel face for display and titles, its
  /// 10-pixel face for the rest.
  factory PixelTextTheme.standard() => PixelTextTheme(
    display: _style(PixelFace.twelve, 2),
    headline: _style(PixelFace.ten, 2),
    title: _style(PixelFace.twelve, 1),
    body: _style(PixelFace.ten, 1),
    label: _style(PixelFace.ten, 1, tight: true),
    caption: _style(PixelFace.ten, 1, tight: true),
  );

  /// Every style in [family], an app's own typeface: Pixel's shapes and grid
  /// stay, its words read in a smooth face.
  factory PixelTextTheme.plain(String family, {String? package}) {
    TextStyle plain(double size, double line, [FontWeight? weight]) =>
        TextStyle(
          fontFamily: family,
          package: package,
          fontSize: size,
          fontWeight: weight,
          height: line / size,
          leadingDistribution: TextLeadingDistribution.even,
        );
    return PixelTextTheme(
      display: plain(36, 48, FontWeight.w700),
      headline: plain(28, 40, FontWeight.w700),
      title: plain(18, 28, FontWeight.w600),
      body: plain(15, 24),
      label: plain(14, 20, FontWeight.w500),
      caption: plain(13, 20),
    );
  }

  /// The largest words: a figure, a screen's one headline.
  final TextStyle display;

  /// A screen's title.
  final TextStyle headline;

  /// A window's or a section's title.
  final TextStyle title;

  /// Running text.
  final TextStyle body;

  /// Controls' words: buttons, tabs, fields.
  final TextStyle label;

  /// Small print: help, captions, counts.
  final TextStyle caption;

  /// A copy with the given styles.
  PixelTextTheme copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
  }) => PixelTextTheme(
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    body: body ?? this.body,
    label: label ?? this.label,
    caption: caption ?? this.caption,
  );

  /// Each style with [color], and with [fontFamilyFallback] as its fallback
  /// families, as Flutter's `TextTheme.apply` gives them: an app's faces for
  /// the scripts Pixel's faces do not draw, such as Chinese, Japanese or
  /// Korean. A pixel face falls back to its own Unifont grid first, then to
  /// these, then to the platform's fonts.
  ///
  /// ```dart
  /// PixelThemeData.day().copyWith(
  ///   textTheme: PixelTextTheme.standard().apply(
  ///     fontFamilyFallback: const ['Noto Sans JP'],
  ///   ),
  /// )
  /// ```
  PixelTextTheme apply({Color? color, List<String>? fontFamilyFallback}) {
    TextStyle one(TextStyle s) =>
        s.copyWith(color: color, fontFamilyFallback: fontFamilyFallback);
    return PixelTextTheme(
      display: one(display),
      headline: one(headline),
      title: one(title),
      body: one(body),
      label: one(label),
      caption: one(caption),
    );
  }

  /// The theme made for [grid] at [textScale] and [locale]: pixel faces at a
  /// whole number of device pixels a font pixel, climbed with the text size.
  PixelTextTheme resolve(PixelGrid grid, double textScale, {Locale? locale}) {
    final tall = pixelTallScript(locale);
    TextStyle one(TextStyle s) => _resolve(s, grid, textScale, locale, tall);
    return PixelTextTheme(
      display: one(display),
      headline: one(headline),
      title: one(title),
      body: one(body),
      label: one(label),
      caption: one(caption),
    );
  }

  static TextStyle _resolve(
    TextStyle s,
    PixelGrid grid,
    double textScale,
    Locale? locale,
    bool tall,
  ) {
    final face = PixelFace.ofFamily(s.fontFamily);
    if (face == null) {
      return s.copyWith(fontSize: (s.fontSize ?? 14) * textScale);
    }
    final pixels = ((s.fontSize ?? face.em * 2) / PixelGrid.defaultArtPixel)
        .round();
    final k = pixels ~/ face.em < 1 ? 1 : pixels ~/ face.em;
    final linePerK = (((s.height ?? face.line / face.em) * pixels) / k).round();
    final tight = linePerK < face.ascent + face.descent;
    // The face and multiple whose cap height is nearest this one's times the
    // scale, never smaller.
    var best = (face, k);
    if (textScale > 1.04) {
      final want = face.cap * k * textScale;
      var gap = double.infinity;
      for (final f in PixelFace.values) {
        for (var m = 1; m <= 8; m++) {
          final cap = f.cap * m;
          if (cap < face.cap * k) continue;
          final d = (cap - want).abs();
          if (d < gap - 1e-9) {
            gap = d;
            best = (f, m);
          }
        }
      }
    }
    final (f, m) = best;
    var line = tight ? f.tightLine : f.line;
    // Unifont's Arabic, Hebrew and Thai stand 16 of its pixels: their lines
    // take 18 (16 when tight), keeping the leading even.
    if (tall) line = tight ? 16 : 18;
    // The face's own Unifont grid first, then the style's own fallbacks (an
    // app's face for a script Pixel does not draw), less the grid of a face
    // the ladder left.
    final own = [
      for (final family in s.fontFamilyFallback ?? const <String>[])
        if (!_grids.contains(family)) family,
    ];
    return s.copyWith(
      fontFamily: pixelRegisteredFamily(f.family),
      fontFamilyFallback: [...f.fallback, ...own],
      fontSize: f.em * m * grid.unit,
      height: line / f.em,
      letterSpacing: 0,
    );
  }

  static final Set<String> _grids = {
    for (final face in PixelFace.values) ...face.fallback,
  };

  /// [a] until half way, then [b].
  static PixelTextTheme lerp(PixelTextTheme a, PixelTextTheme b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is PixelTextTheme &&
      other.display == display &&
      other.headline == headline &&
      other.title == title &&
      other.body == body &&
      other.label == label &&
      other.caption == caption;

  @override
  int get hashCode =>
      Object.hash(display, headline, title, body, label, caption);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('display', display))
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('label', label));
  }
}
