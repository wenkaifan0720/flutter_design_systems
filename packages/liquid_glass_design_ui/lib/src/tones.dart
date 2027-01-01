import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import 'change.dart';
import 'fonts.dart';
import 'laws.dart';
import 'on_glass.dart';
import 'run.dart';
import 'sizes.dart';
import 'tone.dart' show GlassWords;

/// The system's blue, which marks what is chosen or on.
const blue = Tones(
  Color(0xff0088ff),
  Color(0xff0091ff),
  Color(0xff1e6ef4),
  Color(0xff5cb8ff),
);

/// A colour for light and for dark, and both for those who ask for more contrast.
class Tones {
  /// Creates it.
  const Tones(this.light, this.dark, this.strongLight, this.strongDark);

  /// The four colours.
  final Color light, dark, strongLight, strongDark;

  /// What it is between them, each from 0 to 1.
  Color at(double dark, double strong) => Color.lerp(
    Color.lerp(light, this.dark, dark),
    Color.lerp(strongLight, strongDark, dark),
    strong,
  )!;
}

/// Black in light mode, white in dark mode: the ink of words and signs on glass.
const fullInk = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// The ink of a Mac's words off glass: macOS's label, which is 85 % of black or white; all of it with more contrast.
const macInk = Tones(
  Color(0xD8000000),
  Color(0xD8FFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// The ink of words and signs on a page, a card and a control at [context]: [macInk] with a Mac's sizes ([GlassSizes]), else [fullInk], which
/// a column of glass has at any size.
Tones pageInk(BuildContext context) =>
    GlassSizes.isDesktopOf(context) && !OnGlass.of(context) ? macInk : fullInk;

/// [ink] as words that take it from the page have it on glass: [macInk] turns into [fullInk], and any other colour, an app's own, stays.
Color? inkOnGlass(Color? ink) =>
    ink == macInk.light || ink == macInk.dark ? ink!.withValues(alpha: 1) : ink;

/// The trough of a Mac's segments on a page, and the hairlines between two that aren't chosen, which stay [macLineEdge] from its upper and
/// lower edge.
const macTrough = Tones(
      Color(0x12000000),
      Color(0x12FFFFFF),
      Color(0x1C000000),
      Color(0x1CFFFFFF),
    ),
    macLine = Tones(
      Color(0x3B000000),
      Color(0x41FFFFFF),
      Color(0x66000000),
      Color(0x70FFFFFF),
    );

/// See [macLine].
const macLineEdge = 5.0;

/// An app's accent, as each of Apple's system colours is one: a colour in light mode and one in dark mode, each with its own for people who ask for
/// more contrast. [GlassApp], [GlassHost] and [GlassScope] take one, and the parts given no colour of their own wear it: words in the accent,
/// a chosen row, a slider's line, the chosen tab, the keyboard's ring.
///
/// [GlassAccent.blue] is the system's, and the default. An app's own is its four tones, or one colour with [GlassAccent.from]:
///
/// ```dart
/// GlassApp(accent: GlassAccent.from(const Color(0xFF6155F5)), home: const Home())
/// ```
///
/// Words in the accent lie on the page and on rows, and white words lie on it, so an accent reads as the system's blue does when each tone
/// stands out from white in light mode and from black in dark mode, and the tones for more contrast still more. Under white words with more contrast
/// light mode's tone for more contrast serves in dark mode too.
@immutable
class GlassAccent with Diagnosticable {
  /// An accent of four tones.
  const GlassAccent({
    required this.light,
    required this.dark,
    required this.highContrastLight,
    required this.highContrastDark,
  });

  /// An accent of one [color], in light and dark mode as it is. For more contrast it is the tone of its own hue nearest it that reads well on
  /// the rows under it: white in light mode, black and #1C1C1E in dark mode.
  factory GlassAccent.from(Color color) => GlassAccent(
    light: color,
    dark: color,
    highContrastLight: RawPalette.readableTone(
      color,
      on: const [Color(0xFFFFFFFF)],
      ratio: 4.5,
    ),
    highContrastDark: RawPalette.readableTone(
      color,
      on: const [Color(0xFF000000), Color(0xFF1C1C1E)],
      ratio: 4.5,
    ),
  );

  /// The system's blue: #0088FF in light mode and #0091FF in dark mode; #1E6EF4 and #5CB8FF for more contrast. With a Mac's sizes the parts draw
  /// a Mac's, #007AFF in both modes.
  static const blue = GlassAccent(
    light: Color(0xFF0088FF),
    dark: Color(0xFF0091FF),
    highContrastLight: Color(0xFF1E6EF4),
    highContrastDark: Color(0xFF5CB8FF),
  );

  /// Its colour in light mode.
  final Color light;

  /// Its colour in dark mode.
  final Color dark;

  /// Its colour in light mode for more contrast.
  final Color highContrastLight;

  /// Its colour in dark mode for more contrast.
  final Color highContrastDark;

  @override
  bool operator ==(Object other) =>
      other is GlassAccent &&
      other.light == light &&
      other.dark == dark &&
      other.highContrastLight == highContrastLight &&
      other.highContrastDark == highContrastDark;

  @override
  int get hashCode =>
      Object.hash(light, dark, highContrastLight, highContrastDark);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('light', light))
      ..add(ColorProperty('dark', dark))
      ..add(ColorProperty('highContrastLight', highContrastLight))
      ..add(ColorProperty('highContrastDark', highContrastDark));
  }
}

/// What the eye gets of glass of a [tint] in light or dark mode: the tint over the glass's own shade, as it is over a white page in the light and a
/// black one in the dark.
Color dyedGlass(Color tint, Brightness glass) => Color.alphaBlend(
  tint,
  glass == Brightness.dark ? const Color(0xFF202020) : const Color(0xFFFEFEFE),
);

/// Light or dark, for the words on glass of a [tint] in light or dark mode. On an opaque one they are white up to a lightness of [white], and
/// black on a lighter colour. A tint that lets light through leaves them black or white, whichever reads better on the glass it makes.
Brightness wordsOn(Color tint, Brightness glass, {double white = .3}) {
  final (seen, most) = tint.a < 1
      // Where black and white read alike.
      ? (dyedGlass(tint, glass), .179)
      : (tint, white);
  return seen.computeLuminance() > most ? Brightness.light : Brightness.dark;
}

/// An opaque [tint] under [words] for someone who asks for more contrast: the tone of its hue nearest its own on which they read well. One
/// that lets light through stays, for [wordsOn] goes by what reads on it.
Color strongTint(Color tint, Color words) =>
    tint.a < 1 ? tint : RawPalette.readableTone(tint, on: [words], ratio: 4.5);

/// What [GlassAccent.blue] is with a Mac's sizes: a Mac's own blue is deeper than an iPhone's, and one in light and dark mode.
const macBlue = GlassAccent(
  light: Color(0xFF007AFF),
  dark: Color(0xFF007AFF),
  highContrastLight: Color(0xFF1E6EF4),
  highContrastDark: Color(0xFF5CB8FF),
);

/// A Mac's own blue for a link, deeper than [macBlue] in light mode and lighter in dark mode. With more contrast in dark mode it is an iPhone's.
const macLink = Tones(
  Color(0xFF0068DA),
  Color(0xFF419CFF),
  Color(0xFF0068DA),
  Color(0xFF5CB8FF),
);

/// An accent's tones as the parts ease between them.
extension AccentTones on GlassAccent {
  /// Its four tones.
  Tones get tones => Tones(light, dark, highContrastLight, highContrastDark);

  /// Its colour for [brightness], the one for more contrast when [highContrast].
  Color resolve(Brightness brightness, {bool highContrast = false}) =>
      switch (brightness) {
        Brightness.light => highContrast ? highContrastLight : light,
        Brightness.dark => highContrast ? highContrastDark : dark,
      };

  /// As a fill under white words: with more contrast light mode's deeper tone in dark mode too, which keeps them readable where dark mode's lighter
  /// one would not (white words hardly show on the system's blue of dark mode for more contrast).
  Tones get underWhite =>
      Tones(light, dark, highContrastLight, highContrastLight);

  /// As a Mac fills a chosen row of a table or a list: [underWhite] deeper, in dark mode more so. Fitted to what AppKit makes
  /// of eight accents of an app's own, and right for a Mac's own blue too.
  Tones get chosenRow => Tones(
    _deeper(light, .938, .056),
    _deeper(dark, .903, .083),
    _deeper(highContrastLight, .938, .056),
    _deeper(highContrastLight, .903, .083),
  );
}

Color _deeper(Color c, double by, double less) => Color.from(
  alpha: c.a,
  red: math.max(c.r * by - less, 0),
  green: math.max(c.g * by - less, 0),
  blue: math.max(c.b * by - less, 0),
);

/// Goes from light to dark, and to more contrast, along with the glass.
class TonesChange extends StatelessWidget {
  /// Creates it.
  const TonesChange({
    super.key,
    required this.brightness,
    this.still = false,
    required this.builder,
  });

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// Whether they are there at once, if they change in this build.
  final bool still;

  /// Builds what shows the tones; both go from 0 to 1.
  final Widget Function(BuildContext context, double dark, double strong)
  builder;

  @override
  Widget build(BuildContext context) {
    // Much of what it builds measures its words.
    Fonts.follow(context);
    // What lies on a style's large pane is as light or dark as the pane, in the tones for more contrast.
    final look = lookOf(context, GlassKind.regular, brightness),
        words = GlassWords.of(context),
        pane = words?.panel ?? false,
        dark = pane
            ? (words!.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
                  Brightness.dark
            : look.dark,
        seconds = still || Moves.of(context) == Moves.none
            ? 0.0
            : GlassChange.duration;
    return Eased(
      to: dark ? 1 : 0,
      seconds: seconds,
      curve: GlassChange.curve(dark: dark),
      builder: (context, dark, _) => Eased(
        to: look.contrast || pane ? 1 : 0,
        seconds: seconds,
        curve: Curves.easeInOut,
        builder: (context, strong, _) => builder(context, dark, strong),
      ),
    );
  }
}
