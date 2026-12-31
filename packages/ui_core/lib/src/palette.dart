/// Colours of a design system: palettes to choose from ([RawNamedPalette]),
/// readable colours ([RawPalette]), and lighter and darker versions of a colour
/// ([RawNeutralTones], [RawHct]).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'internal/hct.dart';

/// A palette of a design system that people can choose in an app, with a name
/// and some colours to show in the list.
///
/// ui_core has no palette picker; build one from [label] and [swatchesFor].
///
/// ```dart
/// const RawNamedPalette(
///   id: 'harbour',
///   label: 'Harbour',
///   swatches: [Color(0xFF1F5F8B), Color(0xFFF4F1EA)],
///   darkSwatches: [Color(0xFF7FB3D9), Color(0xFF14171A)],
/// )
/// ```
///
/// {@category Colour}
@immutable
class RawNamedPalette with Diagnosticable {
  /// A palette called [label].
  const RawNamedPalette({
    required this.id,
    required this.label,
    required this.swatches,
    required this.darkSwatches,
  });

  /// What an app saves to remember the choice, such as 'harbour'.
  final String id;

  /// The name to show, such as 'Harbour'.
  final String label;

  /// One to four colours to show in light mode, the most important first.
  final List<Color> swatches;

  /// The colours to show in dark mode, as many as [swatches].
  final List<Color> darkSwatches;

  /// The colours to show for [brightness].
  List<Color> swatchesFor(Brightness brightness) {
    assert(
      swatches.isNotEmpty && swatches.length <= 4,
      'a palette shows one to four swatches',
    );
    assert(
      darkSwatches.length == swatches.length,
      'as many swatches in dark mode as in light mode',
    );
    return brightness == Brightness.dark ? darkSwatches : swatches;
  }

  @override
  bool operator ==(Object other) =>
      other is RawNamedPalette &&
      other.id == id &&
      other.label == label &&
      listEquals(other.swatches, swatches) &&
      listEquals(other.darkSwatches, darkSwatches);

  @override
  int get hashCode => Object.hash(
    id,
    label,
    Object.hashAll(swatches),
    Object.hashAll(darkSwatches),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('id', id))
      ..add(StringProperty('label', label))
      ..add(IterableProperty<Color>('swatches', swatches))
      ..add(IterableProperty<Color>('darkSwatches', darkSwatches));
  }
}

/// Finds colours that are easy to read on a background.
///
/// You give the contrast ratio you want; ui_core has no default.
///
/// ```dart
/// final words = RawPalette.readableTone(brand, on: [page, panel], ratio: 3);
/// final button = RawPalette.accentFill(
///   brand,
///   brightness: Brightness.dark,
///   ratio: 3,
/// );
/// final foreground = RawPalette.mostReadable(
///   [page, const Color(0xFF111111)],
///   on: [brand],
/// );
/// ```
///
/// {@category Colour}
abstract final class RawPalette {
  /// The contrast ratio of WCAG 2 between two colours, from 1 to 21. A
  /// transparent [foreground] is first blended with [background], which counts
  /// as opaque.
  static double contrastRatio(Color foreground, Color background) {
    final ground = background.withValues(alpha: 1);
    final seen = Color.alphaBlend(foreground, ground);
    final a = seen.computeLuminance();
    final b = ground.computeLuminance();
    return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
  }

  /// Returns [color], made darker or lighter only as far as needed to have a
  /// contrast of [ratio] on every colour in [on].
  ///
  /// If that isn't possible, it returns the version that is easiest to read.
  /// The alpha stays the same.
  ///
  /// ```dart
  /// // A navy accent for words on a dark page and its raised panel.
  /// final accent = RawPalette.readableTone(
  ///   const Color(0xFF1F3A68),
  ///   on: const [Color(0xFF121212), Color(0xFF1E1E1E)],
  ///   ratio: 3,
  /// );
  /// ```
  static Color readableTone(
    Color color, {
    required Iterable<Color> on,
    required double ratio,
  }) {
    assert(ratio >= 1, 'a contrast ratio is 1 or more');
    final grounds = on.toList(growable: false);
    if (grounds.isEmpty || _worst(color, grounds) >= ratio) return color;
    final source = Hct.fromInt(color.withValues(alpha: 1).toARGB32());
    Color at(double tone) =>
        Color(Hct.from(source.hue, source.chroma, tone).toInt())
            .withValues(alpha: color.a);
    bool reads(double tone) => _worst(at(tone), grounds) >= ratio;

    // The first tone that reads, walking from the colour's own toward
    // [end] a tone at a time, then narrowed to a hundredth of one.
    double? toward(double end) {
      final step = end < source.tone ? -1.0 : 1.0;
      var fails = source.tone;
      while ((end - fails) * step > 0) {
        final next = (end - fails).abs() < 1 ? end : fails + step;
        if (reads(next)) {
          var good = next;
          for (var i = 0; i < 7; i++) {
            final mid = (fails + good) / 2;
            if (reads(mid)) {
              good = mid;
            } else {
              fails = mid;
            }
          }
          return good;
        }
        fails = next;
      }
      return null;
    }

    final darker = toward(0);
    final lighter = toward(100);
    if (darker == null && lighter == null) {
      var best = source.tone;
      var bestWorst = _worst(at(best), grounds);
      for (var tone = 0.0; tone <= 100; tone += 0.5) {
        final worst = _worst(at(tone), grounds);
        if (worst > bestWorst) {
          best = tone;
          bestWorst = worst;
        }
      }
      return at(best);
    }
    if (darker == null) return at(lighter!);
    if (lighter == null) return at(darker);
    final down = source.tone - darker;
    final up = lighter - source.tone;
    if (down != up) return at(down < up ? darker : lighter);
    final a = at(darker);
    final b = at(lighter);
    return _worst(a, grounds) >= _worst(b, grounds) ? a : b;
  }

  /// Returns the background and the foreground colour for a button in the
  /// colour [accent], with a contrast of at least [ratio] between them.
  ///
  /// [rule] says what may change. The foreground is [lightForeground] (white)
  /// or [darkForeground] (nearly black), which must be opaque.
  ///
  /// ```dart
  /// final stop = RawPalette.accentFill(
  ///   const Color(0xFFC9A227),
  ///   brightness: Brightness.light,
  ///   rule: RawAccentRule.named,
  ///   ratio: 3,
  /// );
  /// // stop.fill is the gold itself and stop.foreground near black.
  /// ```
  static RawAccentFill accentFill(
    Color accent, {
    required Brightness brightness,
    RawAccentRule rule = RawAccentRule.scheme,
    Color? lightForeground,
    Color? darkForeground,
    @Deprecated('Use lightForeground. This was renamed in ui_core 3.1.0.')
    Color? lightInk,
    @Deprecated('Use darkForeground. This was renamed in ui_core 3.1.0.')
    Color? darkInk,
    required double ratio,
  }) {
    assert(ratio >= 1, 'a contrast ratio is 1 or more');
    assert(
      lightForeground == null || lightInk == null,
      'lightInk is the old name of lightForeground: give one',
    );
    assert(
      darkForeground == null || darkInk == null,
      'darkInk is the old name of darkForeground: give one',
    );
    final light = lightForeground ?? lightInk ?? const Color(0xFFFFFFFF);
    final dark = darkForeground ?? darkInk ?? const Color(0xFF111111);
    assert(light.a == 1 && dark.a == 1, 'the foregrounds are opaque');
    final named = accent.withValues(alpha: 1);
    final (preferred, other) = brightness == Brightness.light
        ? (light, dark)
        : (dark, light);
    switch (rule) {
      case RawAccentRule.scheme:
        return RawAccentFill(
          fill: readableTone(named, on: [preferred], ratio: ratio),
          foreground: preferred,
        );
      case RawAccentRule.named:
        if (contrastRatio(preferred, named) >= ratio) {
          return RawAccentFill(fill: named, foreground: preferred);
        }
        if (contrastRatio(other, named) >= ratio) {
          return RawAccentFill(fill: named, foreground: other);
        }
        final tone = Hct.fromInt(named.toARGB32()).tone;
        double moved(Color c) => (Hct.fromInt(c.toARGB32()).tone - tone).abs();
        final forPreferred = readableTone(named, on: [preferred], ratio: ratio);
        final forOther = readableTone(named, on: [other], ratio: ratio);
        return moved(forOther) < moved(forPreferred)
            ? RawAccentFill(fill: forOther, foreground: other)
            : RawAccentFill(fill: forPreferred, foreground: preferred);
    }
  }

  /// Returns the one of [candidates] with the best contrast on the colours in
  /// [on]. It can still be too low.
  ///
  /// ```dart
  /// RawPalette.mostReadable(
  ///   const [Color(0xFFFFFFFF), Color(0xFF111111)],
  ///   on: const [Color(0xFF2563EB)],
  /// )
  /// ```
  static Color mostReadable(
    Iterable<Color> candidates, {
    required Iterable<Color> on,
  }) {
    final grounds = on.toList(growable: false);
    final inks = candidates.toList(growable: false);
    assert(inks.isNotEmpty, 'mostReadable needs a candidate');
    if (grounds.isEmpty) return inks.first;
    var best = inks.first;
    var bestWorst = _worst(best, grounds);
    for (final ink in inks.skip(1)) {
      final worst = _worst(ink, grounds);
      if (worst > bestWorst) {
        best = ink;
        bestWorst = worst;
      }
    }
    return best;
  }

  /// Returns the colour of the series at [index] in a chart, or of a slice in a
  /// pie: one of [colors] in their order, which starts again after the last.
  ///
  /// A colour that is nearly the same as one before it is made darker or
  /// lighter, only as far as needed, so that no two in a chart look alike: also
  /// when there are more series than colours, or an app's accent is like another
  /// of [colors]. On every colour in [on] it keeps a contrast of [ratio], or its
  /// own if that is lower.
  ///
  /// ```dart
  /// final second = RawPalette.seriesColor(
  ///   [accent, blue, green],
  ///   1,
  ///   on: [page],
  ///   ratio: 3,
  /// );
  /// ```
  static Color seriesColor(
    List<Color> colors,
    int index, {
    required Iterable<Color> on,
    required double ratio,
  }) {
    assert(colors.isNotEmpty, 'seriesColor needs a colour');
    final key = _SeriesKey([...colors], [...on], ratio);
    // A chart asks for each colour in every frame that it paints. While a theme
    // changes there are new ones all the time.
    final found = _series.remove(key) ?? [];
    _series[key] = found;
    if (_series.length > 32) _series.remove(_series.keys.first);
    for (var i = found.length; i <= index; i++) {
      found.add(_unlike(colors[i % colors.length], found, key.on, ratio));
    }
    return found[index];
  }

  // The colours found, the ones asked for last at the end.
  static final Map<_SeriesKey, List<Color>> _series = {};

  // [color], or the tone of it nearest to its own that is unlike all in
  // [others]. If there is none it is the one that is most unlike them.
  static Color _unlike(
    Color color,
    List<Color> others,
    List<Color> grounds,
    double ratio,
  ) {
    double apart(Color from) => others.fold(
      double.infinity,
      (least, other) => math.min(least, _difference(from, other)),
    );
    if (apart(color) >= _alike) return color;
    final needed = grounds.isEmpty
        ? 1.0
        : math.min(ratio, _worst(color, grounds));
    final own = RawHct.fromColor(color);
    var best = color;
    var most = -1.0;
    for (var step = 1; step < 100; step++) {
      for (final tone in [own.tone - step, own.tone + step]) {
        if (tone < 0 || tone > 100) continue;
        final next = own.withTone(tone).toColor().withValues(alpha: color.a);
        if (grounds.isNotEmpty && _worst(next, grounds) < needed) continue;
        final distance = apart(next);
        if (distance >= _alike) return next;
        if (distance > most) {
          best = next;
          most = distance;
        }
      }
    }
    return best;
  }

  // Colours nearer to each other than this in OKLab look alike in a chart.
  static const double _alike = 0.1;

  // How far two colours are from each other in OKLab, where black and white are
  // 1 apart.
  static double _difference(Color a, Color b) {
    final (al, aa, ab) = _okLab(a);
    final (bl, ba, bb) = _okLab(b);
    return math.sqrt(
      math.pow(al - bl, 2) + math.pow(aa - ba, 2) + math.pow(ab - bb, 2),
    );
  }

  static (double, double, double) _okLab(Color color) {
    double linear(double v) => v <= 0.04045
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    final r = linear(color.r), g = linear(color.g), b = linear(color.b);
    double root(double v) => math.pow(v, 1 / 3).toDouble();
    final l = root(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m = root(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s = root(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    return (
      0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
      1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
      0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
    );
  }

  /// The colour of text at [t] between [a] and [b], while the background
  /// changes from [onA] to [onB].
  ///
  /// If text and background change from light to dark or back, [Color.lerp]
  /// would make the text invisible half way. This changes from [a] to [b] at
  /// once instead.
  ///
  /// [page] is the colour behind [onA] and [onB] if they are transparent; null
  /// takes them as opaque.
  ///
  /// ```dart
  /// final fill = Color.lerp(card, brand, t)!;
  /// final label = RawPalette.lerpForeground(
  ///   text,
  ///   onBrand,
  ///   t,
  ///   onA: card,
  ///   onB: brand,
  /// );
  /// ```
  static Color lerpForeground(
    Color a,
    Color b,
    double t, {
    required Color onA,
    required Color onB,
    Color? page,
  }) {
    if (t <= 0 || a == b) return a;
    if (t >= 1) return b;
    Color seen(Color color) => page == null
        ? color.withValues(alpha: 1)
        : Color.alphaBlend(color, page.withValues(alpha: 1));
    double above(Color color, Color ground) =>
        Color.alphaBlend(color, ground).computeLuminance() -
        ground.computeLuminance();
    if (above(a, seen(onA)) * above(b, seen(onB)) >= 0) {
      return Color.lerp(a, b, t)!;
    }
    final now = seen(Color.lerp(onA, onB, t)!);
    return contrastRatio(b, now) >= contrastRatio(a, now) ? b : a;
  }

  // How [color] reads on the ground it reads worst on.
  static double _worst(Color color, List<Color> grounds) =>
      grounds.map((g) => contrastRatio(color, g)).reduce(math.min);
}

// What the colours of a chart's series are made from.
class _SeriesKey {
  _SeriesKey(this.colors, this.on, this.ratio);

  final List<Color> colors;
  final List<Color> on;
  final double ratio;

  @override
  bool operator ==(Object other) =>
      other is _SeriesKey &&
      listEquals(other.colors, colors) &&
      listEquals(other.on, on) &&
      other.ratio == ratio;

  @override
  late final int hashCode = Object.hash(
    Object.hashAll(colors),
    Object.hashAll(on),
    ratio,
  );
}

/// What [RawPalette.accentFill] can change.
///
/// {@category Colour}
enum RawAccentRule {
  /// The foreground is light in light mode and dark in dark mode, and the
  /// accent is made darker or lighter to fit.
  scheme,

  /// The accent stays as it is if a light or a dark foreground can be read on
  /// it. Otherwise it changes as little as needed.
  named,
}

/// The colours of a filled button, from [RawPalette.accentFill].
///
/// {@category Colour}
@immutable
class RawAccentFill with Diagnosticable {
  /// A [fill] with its [foreground]. Give either [foreground] or [ink], its old
  /// name.
  const RawAccentFill({
    required this.fill,
    Color? foreground,
    @Deprecated('Use foreground. This was renamed in ui_core 3.1.0.')
    Color? ink,
  }) : assert(
         (foreground == null) != (ink == null),
         'give foreground (ink is its old name), not both',
       ),
       foreground = foreground ?? ink ?? const Color(0x00000000);

  /// The background colour.
  final Color fill;

  /// The colour of the label and the icon.
  final Color foreground;

  /// The old name of [foreground].
  @Deprecated('Use foreground. This was renamed in ui_core 3.1.0.')
  Color get ink => foreground;

  @override
  bool operator ==(Object other) =>
      other is RawAccentFill &&
      other.fill == fill &&
      other.foreground == foreground;

  @override
  int get hashCode => Object.hash(fill, foreground);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('foreground', foreground));
  }
}

/// Lighter and darker versions of a neutral colour such as cream, for pages,
/// surfaces and lines.
///
/// Light tones are as colourful as the given colour, dark ones less, so that a
/// cream doesn't become brown.
///
/// ```dart
/// final cream = RawNeutralTones.of(const Color(0xFFFFF4EC));
/// final darkPage = cream.tone(6);
/// final darkPanel = cream.tone(12);
/// ```
///
/// {@category Colour}
@immutable
class RawNeutralTones with Diagnosticable {
  /// The tones of [neutral], which counts as opaque. [darkChroma] is how
  /// colourful the dark tones can be; 0 is grey.
  factory RawNeutralTones.of(Color neutral, {double darkChroma = 6}) {
    assert(darkChroma >= 0, 'darkChroma is a chroma, 0 or more');
    final hct = Hct.fromInt(neutral.withValues(alpha: 1).toARGB32());
    // sRGB's greys carry a little colour of their own in HCT (white's
    // chroma is about 2.9, toward blue): a neutral within one chroma step of
    // the grey of its tone, hue and chroma together, is a grey and gives
    // greys. A cream of lower chroma than white's lies the far side of it.
    final grey = Hct.fromInt(ColorUtils.argbFromLstar(hct.tone));
    return RawNeutralTones._(
      hct.hue,
      hct.chroma,
      hct.tone,
      darkChroma,
      grey: _apart(hct, grey) <= 1,
    );
  }

  const RawNeutralTones._(
    this.hue,
    this.chroma,
    this.ownTone,
    this.darkChroma, {
    required bool grey,
    // A private field set from a named parameter, which an initializing
    // formal cannot be.
    // ignore: prefer_initializing_formals
  }) : _grey = grey;

  /// The hue of the colour, in degrees.
  final double hue;

  /// How colourful the colour is.
  final double chroma;

  /// The tone of the colour, from 0 (black) to 100 (white).
  final double ownTone;

  /// How colourful the tones up to 40 can be.
  final double darkChroma;

  final bool _grey;

  /// The colour at [tone], from 0 (black) to 100 (white).
  Color tone(double tone) {
    final t = tone.clamp(0.0, 100.0);
    if (_grey) return Color(ColorUtils.argbFromLstar(t));
    final dark = math.min(chroma, darkChroma);
    final c = t >= 60
        ? chroma
        : t <= 40
        ? dark
        : dark + (chroma - dark) * (t - 40) / 20;
    return Color(Hct.from(hue, c, t).toInt());
  }

  @override
  bool operator ==(Object other) =>
      other is RawNeutralTones &&
      other.hue == hue &&
      other.chroma == chroma &&
      other.ownTone == ownTone &&
      other.darkChroma == darkChroma;

  @override
  int get hashCode => Object.hash(hue, chroma, ownTone, darkChroma);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('hue', hue))
      ..add(DoubleProperty('chroma', chroma))
      ..add(DoubleProperty('ownTone', ownTone))
      ..add(DoubleProperty('darkChroma', darkChroma));
  }
}

/// A colour as hue, chroma and tone (HCT), as Material's `ColorScheme.fromSeed`
/// uses them.
///
/// Use it to make a colour lighter or darker without changing its hue. If the
/// screen can't show a colour that strong, its chroma becomes lower and stays
/// so.
///
/// ```dart
/// final brand = RawHct.fromColor(const Color(0xFF2E7D32));
/// final edge = brand.withTone(brand.tone - 12).toColor();
/// ```
///
/// {@category Colour}
@immutable
class RawHct with Diagnosticable {
  const RawHct._(this.hue, this.chroma, this.tone, this._argb);

  /// The values of [color], without its alpha.
  factory RawHct.fromColor(Color color) =>
      RawHct._of(Hct.fromInt(color.withValues(alpha: 1).toARGB32()));

  factory RawHct._of(Hct hct) =>
      RawHct._(hct.hue, hct.chroma, hct.tone, hct.toInt());

  /// The hue in degrees, from 0 to 360.
  final double hue;

  /// How colourful it is; 0 is grey.
  final double chroma;

  /// How light it is, from 0 (black) to 100 (white).
  final double tone;

  final int _argb;

  /// The colour, which is opaque.
  Color toColor() => Color(_argb);

  /// The same colour, lighter or darker. The chroma can become lower.
  RawHct withTone(double tone) => RawHct._of(Hct.from(hue, chroma, tone));

  /// The same colour, more or less colourful, up to what the screen can show.
  RawHct withChroma(double chroma) => RawHct._of(Hct.from(hue, chroma, tone));

  @override
  bool operator ==(Object other) => other is RawHct && other._argb == _argb;

  @override
  int get hashCode => _argb.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('hue', hue))
      ..add(DoubleProperty('chroma', chroma))
      ..add(DoubleProperty('tone', tone));
  }
}

// The distance between two colours' hue and chroma, as a point on the
// colour wheel (chroma along the hue's direction).
double _apart(Hct a, Hct b) {
  final ah = a.hue * math.pi / 180, bh = b.hue * math.pi / 180;
  final dx = a.chroma * math.cos(ah) - b.chroma * math.cos(bh);
  final dy = a.chroma * math.sin(ah) - b.chroma * math.sin(bh);
  return math.sqrt(dx * dx + dy * dy);
}
